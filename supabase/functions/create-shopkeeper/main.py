"""
VyaparIQ Create Shopkeeper & Business Edge Function
Creates a shopkeeper user via Supabase Admin API without logging out the Admin,
creates the business, membership, and initial subscription.
"""
import os
import json
import secrets
from datetime import date, timedelta
from typing import Optional
from supabase import create_client, Client
from pydantic import BaseModel


class CreateShopkeeperRequest(BaseModel):
    business_name: str
    category: str
    owner_name: str
    owner_email: str
    owner_phone: Optional[str] = None
    address: Optional[str] = None
    city: Optional[str] = None
    state: Optional[str] = None
    plan_name: str = "starter"
    price_paise: int = 99900


def get_supabase_client() -> Client:
    url = os.environ.get("SUPABASE_URL")
    key = os.environ.get("SUPABASE_SERVICE_ROLE_KEY")
    if not url or not key:
        raise ValueError("Missing Supabase credentials")
    return create_client(url, key)


def create_business_with_owner(req_data: CreateShopkeeperRequest) -> dict:
    supabase = get_supabase_client()

    # Create auth user with a cryptographically random password (never logged)
    temp_password = secrets.token_urlsafe(20)
    auth_res = supabase.auth.admin.create_user({
        "email": req_data.owner_email,
        "password": temp_password,
        "email_confirm": True,
        "user_metadata": {
            "full_name": req_data.owner_name,
            "phone": req_data.owner_phone,
        },
    })
    owner_id = auth_res.user.id

    # Create public.users record with shopkeeper role
    supabase.table("users").upsert({
        "id": owner_id,
        "full_name": req_data.owner_name,
        "phone": req_data.owner_phone,
        "role": "shopkeeper",
        "account_status": "active",
    }).execute()

    # Create business
    biz_res = supabase.table("businesses").insert({
        "business_name": req_data.business_name,
        "category": req_data.category,
        "owner_id": owner_id,
        "address": req_data.address,
        "city": req_data.city,
        "state": req_data.state,
        "status": "active",
    }).execute()
    business = biz_res.data[0]
    business_id = business["id"]

    # Create business membership
    supabase.table("business_memberships").insert({
        "user_id": owner_id,
        "business_id": business_id,
        "role": "owner",
        "status": "active",
    }).execute()

    # Create initial subscription
    today = date.today()
    supabase.table("subscriptions").insert({
        "business_id": business_id,
        "plan_name": req_data.plan_name,
        "start_date": today.isoformat(),
        "end_date": (today + timedelta(days=30)).isoformat(),
        "price_paise": req_data.price_paise,
        "payment_status": "pending",
        "subscription_status": "active",
    }).execute()

    # Send onboarding notification
    supabase.table("notifications").insert({
        "user_id": owner_id,
        "business_id": business_id,
        "title": "Welcome to VyaparIQ",
        "message": f"Your business {req_data.business_name} is ready. Reset your password via email to set your own credentials.",
        "notification_type": "subscription_update",
    }).execute()

    return {"success": True, "business": business, "owner_id": owner_id}


def verify_admin_caller(supabase: Client, req) -> str:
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
    try:
        supabase = get_supabase_client()
        verify_admin_caller(supabase, req)
        body = req.json()
        request = CreateShopkeeperRequest(**body)
        result = create_business_with_owner(request)
        return {"statusCode": 200, "body": result}
    except PermissionError as e:
        return {"statusCode": 403, "body": {"success": False, "error": str(e)}}
    except Exception as e:
        return {"statusCode": 500, "body": {"success": False, "error": str(e)}}
