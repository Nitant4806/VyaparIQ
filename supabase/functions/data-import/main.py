"""
VyaparIQ Data Import Edge Function
Processes CSV/XLSX files and imports business data
"""
import os
import json
import pandas as pd
import numpy as np
from datetime import datetime
from typing import Dict, List, Any, Optional
from supabase import create_client, Client
from pydantic import BaseModel, Field
import uuid
import io


class ImportRequest(BaseModel):
    business_id: str
    import_id: str
    file_path: str
    import_type: str
    column_mapping: Dict[str, str] = Field(default_factory=dict)
    date_format: str = "%Y-%m-%d"
    header_row: int = 0


class ImportResult(BaseModel):
    success: bool
    import_id: str
    row_count: int = 0
    success_count: int = 0
    error_count: int = 0
    warning_count: int = 0
    errors: List[Dict[str, Any]] = Field(default_factory=list)
    warnings: List[Dict[str, Any]] = Field(default_factory=list)
    preview: List[Dict[str, Any]] = Field(default_factory=list)


def get_supabase_client() -> Client:
    url = os.environ.get("SUPABASE_URL")
    key = os.environ.get("SUPABASE_SERVICE_ROLE_KEY")
    if not url or not key:
        raise ValueError("Missing Supabase credentials")
    return create_client(url, key)


def download_file(supabase: Client, bucket: str, path: str) -> bytes:
    """Download file from Supabase Storage"""
    response = supabase.storage.from_(bucket).download(path)
    if isinstance(response, dict) and response.get("error"):
        raise Exception(f"Failed to download file: {response['error']}")
    return response


def parse_file(content: bytes, file_path: str, header_row: int = 0) -> pd.DataFrame:
    """Parse CSV or Excel file into DataFrame"""
    file_ext = file_path.split(".")[-1].lower()
    
    if file_ext == "csv":
        return pd.read_csv(io.BytesIO(content), header=header_row, encoding="utf-8-sig")
    elif file_ext in ["xlsx", "xls"]:
        return pd.read_excel(io.BytesIO(content), header=header_row, engine="openpyxl")
    else:
        raise ValueError(f"Unsupported file format: {file_ext}")


def validate_sales_transaction(row: pd.Series, row_idx: int, business_id: str) -> Dict[str, Any]:
    """Validate a sales transaction row"""
    errors = []
    warnings = []
    
    # Required fields
    required = ["transaction_reference", "transaction_date", "gross_amount_paise"]
    for field in required:
        if pd.isna(row.get(field)) or row.get(field) == "":
            errors.append(f"Missing required field: {field}")
    
    # Validate date
    if "transaction_date" in row and not pd.isna(row["transaction_date"]):
        try:
            pd.to_datetime(row["transaction_date"])
        except Exception:
            errors.append("Invalid transaction_date format")
    
    # Validate amounts
    for amount_field in ["gross_amount_paise", "discount_paise", "refund_paise"]:
        if amount_field in row and not pd.isna(row[amount_field]):
            try:
                val = int(row[amount_field])
                if val < 0:
                    errors.append(f"{amount_field} cannot be negative")
            except Exception:
                errors.append(f"Invalid {amount_field} format")
    
    # Validate quantity
    if "quantity" in row and not pd.isna(row["quantity"]):
        try:
            qty = int(row["quantity"])
            if qty <= 0:
                errors.append("Quantity must be positive")
        except Exception:
            errors.append("Invalid quantity format")
    
    return {"errors": errors, "warnings": warnings}


def validate_product_row(row: pd.Series, row_idx: int) -> Dict[str, Any]:
    """Validate a product row"""
    errors = []
    warnings = []
    
    if pd.isna(row.get("product_name")) or row.get("product_name") == "":
        errors.append("Missing required field: product_name")
    
    for price_field in ["selling_price_paise", "unit_cost_paise"]:
        if price_field in row and not pd.isna(row[price_field]):
            try:
                val = int(row[price_field])
                if val < 0:
                    warnings.append(f"{price_field} is negative")
            except Exception:
                errors.append(f"Invalid {price_field} format")
    
    return {"errors": errors, "warnings": warnings}


def validate_expense_row(row: pd.Series, row_idx: int) -> Dict[str, Any]:
    """Validate an expense row"""
    errors = []
    warnings = []
    
    required = ["expense_category", "expense_date", "amount_paise"]
    for field in required:
        if pd.isna(row.get(field)) or row.get(field) == "":
            errors.append(f"Missing required field: {field}")
    
    if "expense_date" in row and not pd.isna(row["expense_date"]):
        try:
            pd.to_datetime(row["expense_date"])
        except Exception:
            errors.append("Invalid expense_date format")
    
    if "amount_paise" in row and not pd.isna(row["amount_paise"]):
        try:
            val = int(row["amount_paise"])
            if val < 0:
                errors.append("amount_paise cannot be negative")
        except Exception:
            errors.append("Invalid amount_paise format")
    
    return {"errors": errors, "warnings": warnings}


def validate_sales_item_row(row: pd.Series, row_idx: int, business_id: str) -> Dict[str, Any]:
    """Validate a sales line item row."""
    errors = []
    warnings = []
    if pd.isna(row.get("product_name")) or str(row.get("product_name")).strip() == "":
        errors.append("Missing required field: product_name")
    try:
        qty = int(row.get("quantity", 0))
        if qty <= 0:
            errors.append("Quantity must be positive")
    except Exception:
        errors.append("Invalid quantity format")
    try:
        price = int(row.get("unit_price_paise", 0))
        if price < 0:
            errors.append("unit_price_paise cannot be negative")
    except Exception:
        errors.append("Invalid unit_price_paise format")
    return {"errors": errors, "warnings": warnings}


def validate_daily_summary_row(row: pd.Series, row_idx: int, business_id: str) -> Dict[str, Any]:
    """Validate a daily summary row."""
    errors = []
    warnings = []
    if pd.isna(row.get("summary_date")) or str(row.get("summary_date")).strip() == "":
        errors.append("Missing required field: summary_date")
    else:
        try:
            pd.to_datetime(row["summary_date"])
        except Exception:
            errors.append("Invalid summary_date format")
    for field in ("total_sales_paise", "total_orders", "net_sales_paise"):
        if field in row and not pd.isna(row[field]):
            try:
                int(row[field])
            except Exception:
                errors.append(f"Invalid {field} format")
    return {"errors": errors, "warnings": warnings}


def apply_column_mapping(row: pd.Series, column_mapping: Dict[str, str]) -> pd.Series:
    """Apply source -> destination column mapping before validation"""
    if not column_mapping:
        return row
    mapped = {}
    normalized_mapping = {
        k.strip().lower().replace(" ", "_"): v for k, v in column_mapping.items()
    }
    for col in row.index:
        dest_col = column_mapping.get(col) or normalized_mapping.get(col)
        if dest_col:
            mapped[dest_col] = row[col]
        elif col not in mapped:
            mapped[col] = row[col]
    return pd.Series(mapped)


def transform_row(row: pd.Series, import_type: str, column_mapping: Dict[str, str], business_id: str, import_id: str) -> Dict[str, Any]:
    """Transform a DataFrame row to database record"""
    mapped = apply_column_mapping(row, column_mapping).to_dict()
    
    # Common fields
    record: Dict[str, Any] = {
        "business_id": business_id,
        "created_at": datetime.utcnow().isoformat(),
    }
    if import_type in ("sales_transactions", "expenses"):
        record["source_import_id"] = import_id
    
    if import_type == "sales_transactions":
        record.update({
            "transaction_reference": str(mapped.get("transaction_reference", "")),
            "transaction_date": pd.to_datetime(mapped.get("transaction_date")).date().isoformat() if not pd.isna(mapped.get("transaction_date")) else None,
            "transaction_time": str(mapped.get("transaction_time")) if not pd.isna(mapped.get("transaction_time")) else None,
            "gross_amount_paise": int(mapped.get("gross_amount_paise", 0)),
            "discount_paise": int(mapped.get("discount_paise", 0)),
            "refund_paise": int(mapped.get("refund_paise", 0)),
            "payment_method": str(mapped.get("payment_method")) if not pd.isna(mapped.get("payment_method")) else None,
        })
    elif import_type == "sales_items":
        record.update({
            "business_id": business_id,
            "transaction_id": str(mapped.get("transaction_id", "")),
            "product_id": str(mapped.get("product_id")) if not pd.isna(mapped.get("product_id")) else None,
            "product_name": str(mapped.get("product_name", "")),
            "category": str(mapped.get("category")) if not pd.isna(mapped.get("category")) else None,
            "quantity": int(mapped.get("quantity", 0)),
            "unit_price_paise": int(mapped.get("unit_price_paise", 0)),
            "discount_paise": int(mapped.get("discount_paise", 0)),
        })
    elif import_type == "products":
        record.update({
            "product_name": str(mapped.get("product_name", "")),
            "category": str(mapped.get("category")) if not pd.isna(mapped.get("category")) else None,
            "selling_price_paise": int(mapped.get("selling_price_paise")) if not pd.isna(mapped.get("selling_price_paise")) else None,
            "unit_cost_paise": int(mapped.get("unit_cost_paise")) if not pd.isna(mapped.get("unit_cost_paise")) else None,
            "status": str(mapped.get("status", "active")),
        })
    elif import_type == "expenses":
        record.update({
            "expense_category": str(mapped.get("expense_category", "")),
            "expense_date": pd.to_datetime(mapped.get("expense_date")).date().isoformat() if not pd.isna(mapped.get("expense_date")) else None,
            "amount_paise": int(mapped.get("amount_paise", 0)),
            "description": str(mapped.get("description")) if not pd.isna(mapped.get("description")) else None,
        })
    elif import_type == "daily_summary":
        record.update({
            "summary_date": pd.to_datetime(mapped.get("summary_date")).date().isoformat() if not pd.isna(mapped.get("summary_date")) else None,
            "total_sales_paise": int(mapped.get("total_sales_paise", 0)),
            "total_orders": int(mapped.get("total_orders", 0)),
            "total_discounts_paise": int(mapped.get("total_discounts_paise", 0)),
            "total_refunds_paise": int(mapped.get("total_refunds_paise", 0)),
            "net_sales_paise": int(mapped.get("net_sales_paise", 0)),
            "total_customers": int(mapped.get("total_customers")) if not pd.isna(mapped.get("total_customers")) else None,
            "data_completeness": str(mapped.get("data_completeness", "complete")),
            "calculated_at": datetime.utcnow().isoformat(),
        })
    
    return record


def process_import(request: ImportRequest) -> ImportResult:
    """Main import processing function"""
    supabase = get_supabase_client()
    result = ImportResult(success=False, import_id=request.import_id)
    
    try:
        # Update import status to processing
        supabase.table("data_imports").update({
            "status": "processing",
            "import_metadata": {"column_mapping": request.column_mapping}
        }).eq("id", request.import_id).execute()
        
        # Download file
        file_content = download_file(supabase, "business-data", request.file_path)
        
        # Parse file
        df = parse_file(file_content, request.file_path, request.header_row)
        result.row_count = len(df)
        
        # Clean column names
        df.columns = df.columns.str.strip().str.lower().str.replace(" ", "_")
        
        # Select validator based on import type
        validators = {
            "sales_transactions": validate_sales_transaction,
            "sales_items": validate_sales_item_row,
            "products": lambda r, i, b: validate_product_row(r, i),
            "expenses": lambda r, i, b: validate_expense_row(r, i),
            "daily_summary": validate_daily_summary_row,
        }
        
        validator = validators.get(request.import_type, lambda r, i, b: {"errors": ["Unknown import type"], "warnings": []})
        
        # Validate and transform rows
        valid_records = []
        preview_records = []
        
        for idx, row in df.iterrows():
            mapped_row = apply_column_mapping(row, request.column_mapping)
            validation = validator(mapped_row, idx, request.business_id)
            
            if validation["errors"]:
                result.error_count += 1
                safe_data = {
                    str(k): (None if pd.isna(v) else v.item() if hasattr(v, "item") else str(v) if not isinstance(v, (int, float, bool, str)) else v)
                    for k, v in row.to_dict().items()
                }
                result.errors.append({
                    "row": int(idx) + 1,
                    "errors": validation["errors"],
                    "data": safe_data,
                })
            else:
                if validation["warnings"]:
                    result.warning_count += 1
                    result.warnings.append({
                        "row": int(idx) + 1,
                        "warnings": validation["warnings"]
                    })
                
                transformed = transform_row(row, request.import_type, request.column_mapping, request.business_id, request.import_id)
                valid_records.append(transformed)
                
                # Add to preview (first 20)
                if len(preview_records) < 20:
                    preview_records.append(transformed)
        
        result.success_count = len(valid_records)
        result.preview = preview_records
        
        if valid_records:
            # Insert valid records (using idempotent upsert where unique keys exist)
            table_map = {
                "sales_transactions": "sales_transactions",
                "sales_items": "sales_items",
                "products": "products",
                "expenses": "expenses",
                "daily_summary": "daily_summaries",
            }
            conflict_map = {
                "sales_transactions": "business_id,transaction_reference",
                "daily_summaries": "business_id,summary_date",
            }
            
            table = table_map.get(request.import_type)
            if table:
                batch_size = 500
                conflict_cols = conflict_map.get(table)
                for i in range(0, len(valid_records), batch_size):
                    batch = valid_records[i:i + batch_size]
                    if conflict_cols:
                        response = supabase.table(table).upsert(batch, on_conflict=conflict_cols).execute()
                    else:
                        response = supabase.table(table).insert(batch).execute()
                    if hasattr(response, "error") and response.error:
                        raise Exception(f"Batch insert failed: {response.error}")
        
        # Update import record
        final_status = "completed" if result.error_count == 0 else ("partial" if result.success_count > 0 else "failed")
        supabase.table("data_imports").update({
            "status": final_status,
            "row_count": result.row_count,
            "success_count": result.success_count,
            "error_count": result.error_count,
            "warning_count": result.warning_count,
        }).eq("id", request.import_id).execute()
        
        # If sales transactions imported, trigger daily summary recalculation for all imported dates
        if request.import_type == "sales_transactions" and result.success_count > 0:
            supabase.functions.invoke("daily-summary", invoke_options={
                "body": {"business_id": request.business_id, "recalculate_all": True}
            })
        
        result.success = True
        
    except Exception as e:
        result.errors.append({"row": 0, "errors": [str(e)], "data": {}})
        result.error_count = 1
        
        supabase.table("data_imports").update({
            "status": "failed",
            "error_count": 1,
        }).eq("id", request.import_id).execute()
    
    return result


def _verify_admin(supabase: Client, req) -> str:
    auth_header = (getattr(req, "headers", None) or {}).get("authorization") or ""
    if not auth_header.lower().startswith("bearer "):
        raise PermissionError("Missing Bearer token")
    token = auth_header.split(" ", 1)[1].strip()
    user_res = supabase.auth.get_user(token)
    caller = getattr(user_res, "user", None)
    if caller is None:
        raise PermissionError("Invalid caller session")
    profile = supabase.table("users").select("role,account_status").eq("id", caller.id).single().execute()
    data = getattr(profile, "data", None) or {}
    if data.get("role") != "admin" or data.get("account_status") != "active":
        raise PermissionError("Active Super Admin privileges required")
    return caller.id


def main(req):
    """Entry point for Edge Function"""
    try:
        body = req.json()
        action = body.get("action", "import")
        supabase = get_supabase_client()
        _verify_admin(supabase, req)

        if action == "headers":
            file_path = body["file_path"]
            content = download_file(supabase, "business-data", file_path)
            df = parse_file(content, file_path, body.get("header_row", 0))
            return {"statusCode": 200, "body": {"headers": [str(c) for c in df.columns]}}

        if action == "preview":
            file_path = body["file_path"]
            rows_limit = int(body.get("rows", 20))
            content = download_file(supabase, "business-data", file_path)
            df = parse_file(content, file_path, body.get("header_row", 0))
            preview_df = df.head(rows_limit).fillna("")
            return {
                "statusCode": 200,
                "body": {
                    "headers": [str(c) for c in df.columns],
                    "rows": preview_df.to_dict("records"),
                    "total_rows": len(df),
                    "suggested_mapping": {},
                    "errors": [],
                    "warnings": [],
                },
            }

        # Lookup import record if business_id/file_path/import_type omitted
        if "import_id" in body and not all(k in body for k in ("business_id", "file_path", "import_type")):
            imp = supabase.table("data_imports").select("*").eq("id", body["import_id"]).single().execute()
            if imp.data:
                body.setdefault("business_id", imp.data["business_id"])
                body.setdefault("file_path", imp.data["file_path"])
                body.setdefault("import_type", imp.data["import_type"])

        request = ImportRequest(**body)
        result = process_import(request)
        return {"statusCode": 200, "body": result.model_dump()}
    except PermissionError as e:
        return {"statusCode": 403, "body": {"success": False, "error": str(e)}}
    except Exception as e:
        return {"statusCode": 500, "body": {"success": False, "error": str(e)}}


if __name__ == "__main__":
    # For local testing
    import sys
    if len(sys.argv) > 1:
        with open(sys.argv[1]) as f:
            body = json.load(f)
        request = ImportRequest(**body)
        result = process_import(request)
        print(json.dumps(result.model_dump(), indent=2))