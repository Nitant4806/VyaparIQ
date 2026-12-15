"""Automated tests for report draft/review/publish, versioning, recommendations & PDF export."""
from __future__ import annotations

import pytest

from backend.app.recommendations.engine import generate_deterministic_recommendations
from backend.app.reports.pdf_generator import generate_report_pdf_bytes
from backend.app.reports.workflow import ReportWorkflowService
from backend.app.security.auth import ActorContext, AuthorizationError

ADMIN = ActorContext(user_id="admin-1", role="admin", account_status="active")
OWNER_A = ActorContext(
    user_id="owner-a", role="shopkeeper", account_status="active", authorized_business_ids=frozenset({"biz-a"})
)
OWNER_B = ActorContext(
    user_id="owner-b", role="shopkeeper", account_status="active", authorized_business_ids=frozenset({"biz-b"})
)


def test_report_lifecycle_versioning_and_owner_visibility():
    wf = ReportWorkflowService()
    draft = wf.create_draft(
        ADMIN,
        business_id="biz-a",
        title="October Performance",
        report_type="monthly",
        period_start="2026-10-01",
        period_end="2026-10-31",
        report_content={"executive_summary": "Initial draft"},
    )

    # Draft must be invisible to Owner A
    assert wf.list_visible_reports(OWNER_A, "biz-a") == []

    # Reviewed still invisible to Owner A
    reviewed = wf.mark_reviewed(ADMIN, draft.id, {"executive_summary": "Reviewed Oct summary"})
    assert reviewed.report_status == "reviewed"
    assert reviewed.current_version == 2
    assert wf.list_visible_reports(OWNER_A, "biz-a") == []

    # Shopkeeper cannot publish
    with pytest.raises(AuthorizationError):
        wf.publish(OWNER_A, draft.id)

    published = wf.publish(ADMIN, draft.id)
    assert published.report_status == "published"
    assert len(wf.list_visible_reports(OWNER_A, "biz-a")) == 1

    # Owner B still blocked from reading Owner A's published report
    with pytest.raises(AuthorizationError):
        wf.list_visible_reports(OWNER_B, "biz-a")

    # Revising published report preserves version history
    revised = wf.revise_published(ADMIN, draft.id, {"executive_summary": "Corrected Oct summary"}, "Fixed tax row")
    assert revised.current_version == 3
    versions = wf.get_versions(ADMIN, draft.id)
    assert [v.version_number for v in versions] == [1, 2, 3]


def test_deterministic_recommendations_and_zero_cost_pdf_output():
    recs = generate_deterministic_recommendations({
        "has_data": True,
        "gross_sales_paise": 100000,
        "discounts_paise": 12000,
        "net_revenue_paise": 88000,
        "orders": 40,
        "revenue_growth_percent": -12.5,
        "busy_hours": {"available": True, "hourly_revenue_paise": {13: 50000, 20: 38000}},
    })
    assert len(recs) == 3
    assert all("supporting_metric" in r and "limitation" in r for r in recs)

    pdf_bytes = generate_report_pdf_bytes(
        business_name="Keshav Kathiyawadi",
        report_title="October 2026 Business Performance",
        period_start="2026-10-01",
        period_end="2026-10-31",
        executive_summary="Total net revenue reached Rs 880 across 40 verified orders.",
        kpis=[{"label": "Net Revenue", "value": "Rs 880.00"}, {"label": "Orders", "value": "40"}],
        recommendations=[r["suggested_action"] for r in recs],
    )
    assert pdf_bytes.startswith(b"%PDF-1.4")
    assert b"Keshav Kathiyawadi" in pdf_bytes
