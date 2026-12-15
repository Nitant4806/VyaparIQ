"""
VyaparIQ PDF Generation Edge Function
Generates professional PDF reports from report content
"""
import os
import json
import base64
from datetime import datetime
from typing import Dict, List, Any, Optional
from supabase import create_client, Client
from pydantic import BaseModel, Field
from fpdf import FPDF
import io


class PDFRequest(BaseModel):
    report_id: str
    report_content: Dict[str, Any]
    business_name: str
    business_logo_path: Optional[str] = None
    period_start: str
    period_end: str
    report_name: str


class PDFResponse(BaseModel):
    success: bool
    pdf_path: Optional[str] = None
    error: Optional[str] = None


class VyaparPDF(FPDF):
    """Custom PDF class with VyaparIQ branding"""

    @staticmethod
    def _safe(text: Any) -> str:
        s = "" if text is None else str(text)
        s = s.replace("₹", "Rs.").replace("\u2014", "-").replace("\u2013", "-")
        return s.encode("latin-1", "replace").decode("latin-1")
    
    def __init__(self):
        super().__init__(orientation="P", unit="mm", format="A4")
        self.set_auto_page_break(auto=True, margin=25)
        
        # Colors
        self.navy = (20, 35, 59)      # #14233B
        self.teal = (22, 166, 161)    # #16A6A1
        self.white = (255, 255, 255)
        self.light_gray = (245, 247, 250)  # #F5F7FA
        self.dark_gray = (71, 85, 105)     # #475569
        self.success = (27, 155, 105)      # #1B9B69
        self.warning = (232, 162, 58)      # #E8A23A
        self.danger = (217, 83, 79)        # #D9534F
    
    def header(self):
        if self.page_no() == 1:
            return  # Cover page handles its own header
        
        # Header on subsequent pages
        self.set_fill_color(*self.navy)
        self.rect(0, 0, 210, 15, "F")
        
        self.set_text_color(*self.white)
        self.set_font("Helvetica", "B", 10)
        self.set_xy(10, 4)
        self.cell(0, 7, "VyaparIQ - Intelligence for Every Business", align="L")
        
        self.set_font("Helvetica", "", 8)
        self.set_xy(10, 10)
        self.cell(0, 5, f"Page {self.page_no()}", align="L")
        
        self.ln(20)
    
    def footer(self):
        self.set_y(-20)
        self.set_draw_color(*self.navy)
        self.set_line_width(0.3)
        self.line(10, self.get_y(), 200, self.get_y())
        self.ln(3)
        
        self.set_text_color(*self.dark_gray)
        self.set_font("Helvetica", "", 7)
        self.cell(0, 5, "VyaparIQ - Confidential Business Report", align="C")
        self.ln(4)
        self.cell(0, 5, f"Generated on {datetime.now().strftime('%d %b %Y %H:%M')}", align="C")
    
    def add_cover_page(self, business_name: str, report_name: str, period_start: str, period_end: str, logo_path: Optional[str] = None):
        self.add_page()
        
        # Background
        self.set_fill_color(*self.navy)
        self.rect(0, 0, 210, 297, "F")
        
        # Logo area
        self.ln(40)
        if logo_path:
            try:
                self.image(logo_path, x=85, y=self.get_y(), w=40)
                self.ln(50)
            except Exception:
                pass
        else:
            # Text logo
            self.set_text_color(*self.white)
            self.set_font("Helvetica", "B", 48)
            self.cell(0, 25, "VIQ", align="C", new_x="LMARGIN", new_y="NEXT")
            self.ln(10)
        
        # Business name
        self.set_font("Helvetica", "B", 28)
        self.set_text_color(*self.white)
        self.multi_cell(0, 14, self._safe(business_name), align="C")
        self.ln(10)
        
        # Report name
        self.set_font("Helvetica", "", 16)
        self.set_text_color(255, 255, 255, 180)
        self.cell(0, 10, self._safe(report_name), align="C", new_x="LMARGIN", new_y="NEXT")
        self.ln(5)
        
        # Period
        self.set_font("Helvetica", "", 14)
        period_text = self._safe(f"{period_start} to {period_end}")
        self.cell(0, 10, period_text, align="C", new_x="LMARGIN", new_y="NEXT")
        self.ln(30)
        
        # Tagline
        self.set_font("Helvetica", "I", 12)
        self.set_text_color(255, 255, 255, 150)
        self.cell(0, 10, "Intelligence for Every Business", align="C", new_x="LMARGIN", new_y="NEXT")
        self.ln(40)
        
        # Confidential notice
        self.set_font("Helvetica", "", 9)
        self.set_text_color(255, 255, 255, 120)
        self.multi_cell(0, 6, "CONFIDENTIAL - This report contains proprietary business information.\nFor authorized recipients only.", align="C")
    
    def add_section_title(self, title: str):
        self.ln(5)
        self.set_font("Helvetica", "B", 14)
        self.set_text_color(*self.navy)
        self.cell(0, 10, title, new_x="LMARGIN", new_y="NEXT")
        self.set_draw_color(*self.teal)
        self.set_line_width(0.6)
        self.line(10, self.get_y(), 60, self.get_y())
        self.ln(5)
    
    def add_kpi_grid(self, kpis: List[Dict[str, Any]]):
        """Add KPI cards in a 2xN grid"""
        if not kpis:
            return
        
        col_width = 90
        row_height = 35
        x_start = 10
        y_start = self.get_y()
        
        for i, kpi in enumerate(kpis):
            col = i % 2
            row = i // 2
            
            x = x_start + col * (col_width + 10)
            y = y_start + row * (row_height + 8)
            
            # Check if we need a new page
            if y + row_height > 270:
                self.add_page()
                y_start = self.get_y()
                y = y_start + row * (row_height + 8)
            
            self.set_xy(x, y)
            
            # Card background
            self.set_fill_color(*self.light_gray)
            self.set_draw_color(225, 229, 235)  # border color
            self.rounded_rect(x, y, col_width, row_height, 3, "FD")
            
            # KPI content
            self.set_xy(x + 5, y + 4)
            self.set_font("Helvetica", "", 8)
            self.set_text_color(*self.dark_gray)
            label = self._safe(kpi.get("label", ""))
            self.cell(col_width - 10, 5, label, align="L")
            
            self.set_xy(x + 5, y + 12)
            self.set_font("Helvetica", "B", 18)
            self.set_text_color(*self.navy)
            value = self._safe(kpi.get("value", ""))
            self.cell(col_width - 10, 10, value, align="L")
            
            # Comparison/Growth (accepts both snake_case from Dart JSON and camelCase)
            comp_val = kpi.get("comparison_value") or kpi.get("comparisonValue")
            comp_lbl = kpi.get("comparison_label") or kpi.get("comparisonLabel") or "previous period"
            growth = kpi.get("growth_percent") if kpi.get("growth_percent") is not None else kpi.get("growthPercent")
            if comp_val or growth is not None:
                self.set_xy(x + 5, y + 24)
                self.set_font("Helvetica", "", 7)
                
                if growth is not None:
                    trend = kpi.get("trend", "neutral")
                    color = self.success if trend == "up" else (self.danger if trend == "down" else self.dark_gray)
                    self.set_text_color(*color)
                    prefix = "+" if growth >= 0 else ""
                    growth_text = self._safe(f"{prefix}{growth:.1f}% vs {comp_lbl}")
                    self.cell(col_width - 10, 4, growth_text, align="L")
                elif comp_val:
                    self.set_text_color(*self.dark_gray)
                    comp_text = self._safe(f"vs {comp_val} ({comp_lbl})")
                    self.cell(col_width - 10, 4, comp_text, align="L")
        
        # Move cursor past the grid
        max_row = (len(kpis) - 1) // 2
        self.set_y(y_start + max_row * (row_height + 8) + row_height + 10)
    
    def add_chart_placeholder(self, chart: Dict[str, Any]):
        """Add a placeholder for chart (in production, render actual chart)"""
        self.ln(3)
        
        # Chart box
        box_height = 80
        if self.get_y() + box_height > 270:
            self.add_page()
        
        y = self.get_y()
        self.set_fill_color(*self.light_gray)
        self.set_draw_color(225, 229, 235)
        self.rounded_rect(10, y, 190, box_height, 3, "FD")
        
        # Chart title
        self.set_xy(15, y + 5)
        self.set_font("Helvetica", "B", 11)
        self.set_text_color(*self.navy)
        self.cell(180, 7, chart.get("title", "Chart"), align="L")
        
        # Chart type indicator
        self.set_xy(15, y + 15)
        self.set_font("Helvetica", "", 9)
        self.set_text_color(*self.dark_gray)
        chart_type = chart.get("type", "line").capitalize()
        self.cell(180, 6, f"[{chart_type} Chart - Data visualization would appear here]", align="L")
        
        # Data points summary
        series = chart.get("series", [])
        if series:
            self.set_xy(15, y + 25)
            self.set_font("Helvetica", "", 8)
            data_summary = f"Series: {len(series)} | Points: {sum(len(s.get('data', [])) for s in series)}"
            self.cell(180, 5, data_summary, align="L")
        
        self.set_y(y + box_height + 5)
    
    def add_insights(self, insights: List[Dict[str, Any]]):
        if not insights:
            return
        
        self.add_section_title("Key Insights")
        
        for insight in insights:
            if self.get_y() > 250:
                self.add_page()
            
            # Insight box
            y = self.get_y()
            self.set_fill_color(230, 245, 250)  # Light blue background
            self.set_draw_color(*self.teal)
            self.rounded_rect(10, y, 190, 25, 3, "FD")
            
            # Icon indicator
            self.set_xy(14, y + 4)
            self.set_font("Helvetica", "B", 10)
            self.set_text_color(*self.teal)
            self.cell(180, 6, self._safe(insight.get("title", "Insight")), align="L")
            
            self.set_xy(14, y + 12)
            self.set_font("Helvetica", "", 9)
            self.set_text_color(*self.dark_gray)
            desc = self._safe(insight.get("description", ""))
            self.multi_cell(180, 5, desc, align="L")
            
            self.set_y(y + 30)
        
        self.ln(5)
    
    def add_recommendations(self, recommendations: List[Dict[str, Any]]):
        if not recommendations:
            return
        
        self.add_section_title("Recommendations")
        
        for i, rec in enumerate(recommendations):
            if self.get_y() > 240:
                self.add_page()
            
            # Priority color
            priority = rec.get("priority", "medium")
            priority_colors = {
                "critical": self.danger,
                "high": self.warning,
                "medium": self.teal,
                "low": self.success,
            }
            p_color = priority_colors.get(priority, self.dark_gray)
            
            y = self.get_y()
            box_height = 35
            
            # Background
            self.set_fill_color(*self.light_gray)
            self.set_draw_color(*p_color)
            self.set_line_width(0.5)
            self.rounded_rect(10, y, 190, box_height, 3, "FD")
            
            # Priority badge
            self.set_xy(14, y + 4)
            self.set_fill_color(*p_color)
            self.set_text_color(*self.white)
            self.set_font("Helvetica", "B", 7)
            self.cell(20, 5, f"  {priority.upper()}  ", fill=True, border=0, border_radius=2)
            
            # Title
            self.set_xy(38, y + 4)
            self.set_font("Helvetica", "B", 10)
            self.set_text_color(*self.navy)
            self.cell(150, 6, self._safe(rec.get("title", "Recommendation")), align="L")
            
            # Description
            self.set_xy(14, y + 12)
            self.set_font("Helvetica", "", 9)
            self.set_text_color(*self.dark_gray)
            desc = self._safe(rec.get("description", ""))
            self.multi_cell(180, 5, desc, align="L")
            
            # Success metric and dates (accepts both snake_case and camelCase)
            self.set_xy(14, y + 26)
            self.set_font("Helvetica", "", 7)
            self.set_text_color(*self.dark_gray)
            meta_parts = []
            success_metric = rec.get("success_metric") or rec.get("successMetric")
            start_date = rec.get("start_date") or rec.get("startDate")
            end_date = rec.get("end_date") or rec.get("endDate")
            if success_metric:
                meta_parts.append(f"Metric: {success_metric}")
            if start_date:
                meta_parts.append(f"Start: {start_date}")
            if end_date:
                meta_parts.append(f"End: {end_date}")
            if meta_parts:
                self.cell(180, 4, self._safe(" | ".join(meta_parts)), align="L")
            
            self.set_y(y + box_height + 5)
        
        self.ln(5)
    
    def add_methodology(self, methodology: str, limitations: str):
        if not methodology and not limitations:
            return
        
        if self.get_y() > 220:
            self.add_page()
        
        self.add_section_title("Methodology & Limitations")
        
        if methodology:
            self.set_font("Helvetica", "B", 10)
            self.set_text_color(*self.navy)
            self.cell(0, 7, "Methodology:", new_x="LMARGIN", new_y="NEXT")
            self.set_font("Helvetica", "", 9)
            self.set_text_color(*self.dark_gray)
            self.multi_cell(0, 5, methodology)
            self.ln(3)
        
        if limitations:
            self.set_font("Helvetica", "B", 10)
            self.set_text_color(*self.navy)
            self.cell(0, 7, "Data Limitations:", new_x="LMARGIN", new_y="NEXT")
            self.set_font("Helvetica", "", 9)
            self.set_text_color(*self.dark_gray)
            self.multi_cell(0, 5, limitations)
            self.ln(3)


def get_supabase_client() -> Client:
    url = os.environ.get("SUPABASE_URL")
    key = os.environ.get("SUPABASE_SERVICE_ROLE_KEY")
    if not url or not key:
        raise ValueError("Missing Supabase credentials")
    return create_client(url, key)


def download_logo(supabase: Client, logo_path: str) -> Optional[bytes]:
    """Download logo from storage"""
    try:
        response = supabase.storage.from_("business-logos").download(logo_path)
        if isinstance(response, dict) and response.get("error"):
            return None
        return response
    except Exception:
        return None


def generate_pdf(request: PDFRequest) -> PDFResponse:
    """Generate PDF report"""
    supabase = get_supabase_client()
    
    try:
        pdf = VyaparPDF()
        
        # Parse dates
        period_start = datetime.fromisoformat(request.period_start).strftime("%d %b %Y")
        period_end = datetime.fromisoformat(request.period_end).strftime("%d %b %Y")
        
        # Download logo if provided
        logo_bytes = None
        logo_temp_path = None
        if request.business_logo_path:
            logo_bytes = download_logo(supabase, request.business_logo_path)
            if logo_bytes:
                # Save to temp file for fpdf
                import tempfile
                with tempfile.NamedTemporaryFile(delete=False, suffix=".png") as tmp:
                    tmp.write(logo_bytes)
                    logo_temp_path = tmp.name
        
        # Cover page
        pdf.add_cover_page(
            business_name=request.business_name,
            report_name=request.report_name,
            period_start=period_start,
            period_end=period_end,
            logo_path=logo_temp_path
        )
        
        # Executive Summary
        content = request.report_content
        exec_summary = content.get("executive_summary") or content.get("executiveSummary")
        if exec_summary:
            pdf.add_page()
            pdf.add_section_title("Executive Summary")
            pdf.set_font("Helvetica", "", 10)
            pdf.set_text_color(*pdf.dark_gray)
            pdf.multi_cell(0, 6, pdf._safe(exec_summary))
            pdf.ln(5)
        
        # KPIs
        if content.get("kpis"):
            pdf.add_page()
            pdf.add_section_title("Key Performance Indicators")
            pdf.add_kpi_grid(content["kpis"])
        
        # Charts
        if content.get("charts"):
            pdf.add_page()
            pdf.add_section_title("Charts & Visualizations")
            for chart in content["charts"]:
                pdf.add_chart_placeholder(chart)
        
        # Insights
        if content.get("insights"):
            pdf.add_page()
            pdf.add_insights(content["insights"])
        
        # Recommendations
        if content.get("recommendations"):
            if pdf.get_y() > 200:
                pdf.add_page()
            pdf.add_recommendations(content["recommendations"])
        
        # Methodology & Limitations
        limitations = content.get("data_limitations") or content.get("dataLimitations") or ""
        methodology = content.get("methodology") or ""
        if methodology or limitations:
            pdf.add_page()
            pdf.add_methodology(pdf._safe(methodology), pdf._safe(limitations))
        
        # Generate PDF bytes
        pdf_bytes = pdf.output(dest="S").encode("latin-1")
        
        # Upload to storage
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        file_name = f"{request.report_id}/report_{timestamp}.pdf"
        
        upload_response = supabase.storage.from_("reports").upload(
            file_name,
            pdf_bytes,
            file_options={"content-type": "application/pdf", "upsert": "true"}
        )
        
        if hasattr(upload_response, "error") and upload_response.error:
            raise Exception(f"Upload failed: {upload_response.error}")
        
        # Get signed URL (valid for 1 hour)
        signed_url_response = supabase.storage.from_("reports").create_signed_url(file_name, 3600)
        
        if hasattr(signed_url_response, "error") and signed_url_response.error:
            raise Exception(f"Signed URL failed: {signed_url_response.error}")
        
        return PDFResponse(
            success=True,
            pdf_path=file_name,
        )
        
    except Exception as e:
        return PDFResponse(success=False, error=str(e))
    finally:
        # Clean up temp logo file
        if logo_temp_path and os.path.exists(logo_temp_path):
            os.unlink(logo_temp_path)


def main(req):
    """Entry point for Edge Function"""
    try:
        body = req.json()
        request = PDFRequest(**body)
        result = generate_pdf(request)
        return {"statusCode": 200, "body": result.model_dump()}
    except Exception as e:
        return {"statusCode": 500, "body": {"success": False, "error": str(e)}}


if __name__ == "__main__":
    import sys
    if len(sys.argv) > 1:
        with open(sys.argv[1]) as f:
            body = json.load(f)
        request = PDFRequest(**body)
        result = generate_pdf(request)
        print(json.dumps(result.model_dump(), indent=2))