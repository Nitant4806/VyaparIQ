"""Zero-cost PDF report generator producing valid A4 PDF bytes locally."""
from __future__ import annotations

from datetime import datetime
from typing import Any, Dict, List


def _escape_pdf_text(text: str) -> str:
    safe = text.encode("latin-1", "replace").decode("latin-1")
    return safe.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")


def generate_report_pdf_bytes(
    *,
    business_name: str,
    report_title: str,
    period_start: str,
    period_end: str,
    executive_summary: str,
    kpis: List[Dict[str, str]],
    recommendations: List[str],
) -> bytes:
    """
    Generate a clean single/multi-line A4 PDF report using pure Python PDF 1.4 objects
    at ₹0 cost (zero external paid APIs or platform binary requirements).
    """
    lines: List[tuple[str, int, str]] = [
        ("F2", 18, f"VyaparIQ Business Intelligence Report"),
        ("F1", 11, f"{business_name} | Period: {period_start} to {period_end}"),
        ("F2", 13, report_title),
        ("F1", 9, f"Generated: {datetime.utcnow().strftime('%Y-%m-%d %H:%M UTC')} | Confidential"),
        ("F1", 10, "---------------------------------------------------------------------"),
        ("F2", 12, "Executive Summary"),
    ]
    for chunk in _wrap_text(executive_summary or "No summary provided.", 82):
        lines.append(("F1", 10, chunk))

    lines.append(("F2", 12, "Key Metrics"))
    for kpi in kpis:
        lines.append(("F1", 10, f"  - {kpi.get('label', '')}: {kpi.get('value', '')}"))

    if recommendations:
        lines.append(("F2", 12, "Evidence-Based Recommendations"))
        for idx, rec in enumerate(recommendations, start=1):
            for chunk in _wrap_text(f"{idx}. {rec}", 80):
                lines.append(("F1", 10, chunk))

    lines.append(("F1", 8, "Note: Derived from verified imported source data. Unmeasured metrics omitted."))

    stream_ops = ["BT"]
    y = 790
    for font, size, txt in lines:
        if y < 48:
            break
        stream_ops.append(f"/{font} {size} Tf")
        stream_ops.append(f"1 0 0 1 48 {y} Tm")
        stream_ops.append(f"({_escape_pdf_text(txt)}) Tj")
        y -= size + 7
    stream_ops.append("ET")
    stream_bytes = "\n".join(stream_ops).encode("latin-1")

    objects = [
        b"1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj\n",
        b"2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj\n",
        b"3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents 4 0 R /Resources << /Font << /F1 5 0 R /F2 6 0 R >> >> >> endobj\n",
        f"4 0 obj << /Length {len(stream_bytes)} >> stream\n".encode("latin-1") + stream_bytes + b"\nendstream endobj\n",
        b"5 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> endobj\n",
        b"6 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >> endobj\n",
    ]

    pdf = bytearray(b"%PDF-1.4\n")
    offsets = [0]
    for obj in objects:
        offsets.append(len(pdf))
        pdf.extend(obj)

    xref_pos = len(pdf)
    pdf.extend(f"xref\n0 {len(objects) + 1}\n".encode("latin-1"))
    pdf.extend(b"0000000000 65535 f \n")
    for off in offsets[1:]:
        pdf.extend(f"{off:010d} 00000 n \n".encode("latin-1"))

    pdf.extend(
        f"trailer << /Size {len(objects) + 1} /Root 1 0 R >>\nstartxref\n{xref_pos}\n%%EOF\n".encode("latin-1")
    )
    return bytes(pdf)


def _wrap_text(text: str, width: int) -> List[str]:
    words = text.split()
    out: List[str] = []
    cur: List[str] = []
    for w in words:
        if sum(len(x) + 1 for x in cur) + len(w) > width and cur:
            out.append(" ".join(cur))
            cur = [w]
        else:
            cur.append(w)
    if cur:
        out.append(" ".join(cur))
    return out or [""]
