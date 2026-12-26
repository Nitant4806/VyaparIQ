"""Deterministic 30-day sample CSV generator for VyaparIQ's 3 active industries.

Generates clean, reconciled CSVs (2026-11-27 to 2026-12-26, no future dates)
matching the exact column headers expected by DataUploadScreen:
  - sales_transactions: transaction_reference,transaction_date,transaction_time,gross_amount_paise,discount_paise,refund_paise,payment_method
  - products / services: product_name,category,selling_price_paise,unit_cost_paise,status
  - expenses: expense_category,expense_date,amount_paise,notes
  - daily_summary: summary_date,total_sales_paise,total_orders,total_discounts_paise,total_refunds_paise,net_sales_paise
"""

from __future__ import annotations

import csv
import random
from datetime import date, timedelta
from pathlib import Path

ROOT = Path(__file__).resolve().parent
START_DATE = date(2026, 11, 27)
DAYS = 30  # Ends 2026-12-26 (yesterday relative to 2026-12-27)


def write_csv(path: Path, headers: list[str], rows: list[list[object]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(headers)
        writer.writerows(rows)


def generate_industry(
    folder: str,
    prefix: str,
    seed: int,
    catalog: list[tuple[str, str, int, int]],
    catalog_filename: str,
    rush_hours: list[tuple[int, int]],
    bill_range_paise: tuple[int, int],
    weekday_orders: tuple[int, int],
    weekend_orders: tuple[int, int],
    expenses: list[tuple[str, int, str, int]],
    payment_weights: list[tuple[str, int]],
    discount_chance: float,
    refund_chance: float,
) -> tuple[int, int, int]:
    rng = random.Random(seed)
    out = ROOT / folder

    # 1. Products / Services catalog
    catalog_rows = [[name, cat, price, cost, "active"] for name, cat, price, cost in catalog]
    write_csv(
        out / catalog_filename,
        ["product_name", "category", "selling_price_paise", "unit_cost_paise", "status"],
        catalog_rows,
    )

    # 2. Sales transactions + exact reconciled daily_summary
    methods = [m for m, w in payment_weights for _ in range(w)]
    tx_rows: list[list[object]] = []
    summary_rows: list[list[object]] = []
    total_net = 0
    total_orders = 0

    seq = 1
    for i in range(DAYS):
        d = START_DATE + timedelta(days=i)
        is_weekend = d.weekday() >= 4  # Fri-Sun
        # Gentle dip in the middle week so weekday/period comparison shows realistic movement
        orders_today = rng.randint(*(weekend_orders if is_weekend else weekday_orders))
        day_gross = 0
        day_disc = 0
        day_ref = 0

        for _ in range(orders_today):
            h_start, h_end = rng.choice(rush_hours)
            hour = rng.randint(h_start, h_end)
            minute = rng.choice([0, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55])
            gross = rng.randrange(bill_range_paise[0], bill_range_paise[1] + 1, 1000)
            disc = int(round(gross * rng.choice([0.05, 0.10, 0.15]) / 100)) * 100 if rng.random() < discount_chance else 0
            ref = gross - disc if rng.random() < refund_chance else 0
            method = rng.choice(methods)
            ref_id = f"{prefix}-{d.strftime('%y%m%d')}-{seq:04d}"
            seq += 1

            tx_rows.append([ref_id, d.isoformat(), f"{hour:02d}:{minute:02d}:00", gross, disc, ref, method])
            day_gross += gross
            day_disc += disc
            day_ref += ref

        day_net = day_gross - day_disc - day_ref
        total_net += day_net
        total_orders += orders_today
        summary_rows.append([d.isoformat(), day_gross, orders_today, day_disc, day_ref, day_net])

    write_csv(
        out / "sales_transactions.csv",
        [
            "transaction_reference",
            "transaction_date",
            "transaction_time",
            "gross_amount_paise",
            "discount_paise",
            "refund_paise",
            "payment_method",
        ],
        tx_rows,
    )
    write_csv(
        out / "daily_summary.csv",
        [
            "summary_date",
            "total_sales_paise",
            "total_orders",
            "total_discounts_paise",
            "total_refunds_paise",
            "net_sales_paise",
        ],
        summary_rows,
    )

    # 3. Expenses
    exp_rows = []
    for cat, amt, note, day_offset in expenses:
        exp_date = (START_DATE + timedelta(days=day_offset)).isoformat()
        exp_rows.append([cat, exp_date, amt, note])
    write_csv(
        out / "expenses.csv",
        ["expense_category", "expense_date", "amount_paise", "notes"],
        exp_rows,
    )

    return len(tx_rows), total_orders, total_net


def main() -> None:
    results = {
        "restaurant": generate_industry(
            folder="restaurant",
            prefix="RST",
            seed=101,
            catalog=[
                ("Gujarati Thali", "Main Course", 25000, 8200),
                ("Kathiyawadi Special Thali", "Main Course", 32000, 10800),
                ("Paneer Butter Masala", "Main Course", 28000, 8800),
                ("Dal Tadka & Jeera Rice", "Main Course", 21000, 6200),
                ("Garlic Naan", "Breads", 6000, 1500),
                ("Bajra Rotlo with Ghee", "Breads", 4500, 1200),
                ("Masala Chaas", "Beverages", 4000, 900),
                ("Sweet Lassi", "Beverages", 8000, 2100),
                ("Masala Papad", "Starters", 4500, 1100),
                ("Gulab Jamun (2 pcs)", "Desserts", 7000, 1900),
            ],
            catalog_filename="products.csv",
            rush_hours=[(12, 14), (19, 22)],
            bill_range_paise=(35000, 195000),
            weekday_orders=(5, 8),
            weekend_orders=(9, 13),
            expenses=[
                ("Rent", 4500000, "Monthly shop rent", 3),
                ("Salaries", 6200000, "Kitchen & service staff payroll", 5),
                ("Raw Materials", 3800000, "Vegetables, grains & dairy restock", 6),
                ("Raw Materials", 2900000, "Spices, oil & paneer supplier bill", 16),
                ("Raw Materials", 2600000, "Fresh produce & dairy week 4", 24),
                ("Electricity", 1150000, "Torrent Power monthly bill", 10),
                ("Gas", 680000, "Commercial LPG cylinders", 14),
                ("Packaging", 420000, "Takeaway containers & bags", 18),
                ("Marketing", 550000, "Instagram & Zomato ads", 20),
                ("Maintenance", 240000, "Kitchen exhaust servicing", 22),
            ],
            payment_weights=[("upi", 55), ("card", 25), ("cash", 20)],
            discount_chance=0.28,
            refund_chance=0.02,
        ),
        "cafe": generate_industry(
            folder="cafe",
            prefix="CFE",
            seed=202,
            catalog=[
                ("Cappuccino (M)", "Coffee", 16000, 3800),
                ("Iced Latte (L)", "Cold Coffee", 21000, 5200),
                ("Cold Brew Classic", "Cold Coffee", 19000, 4100),
                ("Espresso Double Shot", "Coffee", 13000, 2600),
                ("Masala Chai Pot", "Tea", 11000, 2200),
                ("Belgian Chocolate Shake", "Beverages", 24000, 6800),
                ("Butter Croissant", "Bakery", 14000, 4800),
                ("Paneer Grilled Sandwich", "Food", 22000, 7200),
                ("Blueberry Muffin", "Bakery", 15000, 5100),
                ("Extra Espresso Shot", "Add-ons", 5000, 900),
            ],
            catalog_filename="products.csv",
            rush_hours=[(8, 11), (16, 20)],
            bill_range_paise=(18000, 88000),
            weekday_orders=(6, 10),
            weekend_orders=(10, 15),
            expenses=[
                ("Rent", 3200000, "Monthly cafe lease", 2),
                ("Salaries", 3900000, "Baristas & floor staff", 4),
                ("Raw Materials", 1850000, "Coffee beans & syrups", 7),
                ("Raw Materials", 1120000, "Milk, cream & bakery stock", 15),
                ("Raw Materials", 1240000, "Fresh dairy & snacks restock", 25),
                ("Electricity", 890000, "Monthly AC & espresso power", 11),
                ("Internet", 120000, "Customer Wi-Fi fiber plan", 9),
                ("Packaging", 360000, "Cups, lids & paper sleeves", 17),
                ("Marketing", 450000, "Local college promo & reels", 21),
                ("Software", 99900, "POS & VyaparIQ subscription", 19),
            ],
            payment_weights=[("upi", 68), ("card", 22), ("cash", 10)],
            discount_chance=0.22,
            refund_chance=0.015,
        ),
        "salon": generate_industry(
            folder="salon",
            prefix="SLN",
            seed=303,
            catalog=[
                ("Signature Haircut & Styling", "Hair", 60000, 12000),
                ("Beard Grooming & Hot Towel", "Grooming", 35000, 7000),
                ("Global Hair Color", "Hair Color", 320000, 98000),
                ("Keratin Smoothening", "Hair Treatment", 450000, 145000),
                ("Glow Facial", "Skin Care", 240000, 68000),
                ("De-Tan & Cleanup", "Skin Care", 120000, 32000),
                ("Classic Manicure & Pedicure", "Nails", 140000, 36000),
                ("Hair Spa Treatment", "Hair Treatment", 180000, 52000),
            ],
            catalog_filename="services.csv",
            rush_hours=[(11, 14), (16, 20)],
            bill_range_paise=(45000, 480000),
            weekday_orders=(3, 6),
            weekend_orders=(6, 10),
            expenses=[
                ("Rent", 3800000, "Monthly salon studio rent", 1),
                ("Salaries", 5400000, "Stylists & reception payroll", 5),
                ("Raw Materials", 2100000, "Loreal color, keratin & serums", 8),
                ("Raw Materials", 1350000, "Skin care & disposable kits", 21),
                ("Electricity", 760000, "Monthly power bill", 12),
                ("Internet", 95000, "Broadband line", 10),
                ("Marketing", 620000, "Google Maps & Instagram ads", 18),
                ("Maintenance", 180000, "Chair & steamer maintenance", 23),
                ("Software", 99900, "Booking & VyaparIQ plan", 19),
            ],
            payment_weights=[("upi", 60), ("card", 28), ("cash", 12)],
            discount_chance=0.25,
            refund_chance=0.01,
        ),
    }

    for name, (tx_count, order_count, net_paise) in results.items():
        print(f"{name:10s}: {tx_count:3d} bills | {order_count:3d} orders | net=Rs.{net_paise/100:,.2f}")


if __name__ == "__main__":
    main()
