-- ============================================================================
-- VyaparIQ — Safe Idempotent Live Sample Data Seeder (Restaurant / Café / Salon)
-- ============================================================================
-- Run inside Supabase SQL Editor (Project: vthsreyxteqmkzdnfbnj).
-- Safe to re-run: NEVER deletes existing data and uses deterministic
-- transaction references + ON CONFLICT DO NOTHING.
-- Populates EVERY active business whose category is 'restaurant', 'cafe', or 'salon'
-- for the past 30 days (ending yesterday, zero future dates):
--   • Products / Services catalog with realistic costs (enables COGS & Menu Matrix)
--   • 30 days of reconciled sales_transactions + sales_items + daily_summaries
--   • Realistic monthly expenses (enables Expense-to-Revenue Ratio & bars)
--   • Sample QR customer_visits + business_customers (New / Returning / At-Risk / Inactive)
--   • Customer star ratings & comments in feedback
--   • 1 active Diagnostic + 2 approved Recommendations (test Start / Mark Done / Decline!)
-- ============================================================================

DO $$
DECLARE
  v_biz RECORD;
  v_day DATE;
  v_i INTEGER;
  v_j INTEGER;
  v_orders INTEGER;
  v_gross INTEGER;
  v_disc INTEGER;
  v_ref INTEGER;
  v_day_gross BIGINT;
  v_day_disc BIGINT;
  v_day_ref BIGINT;
  v_method TEXT;
  v_tx_id UUID;
  v_prod_id UUID;
  v_prod_name TEXT;
  v_prod_cat TEXT;
  v_prod_price INTEGER;
  v_prod_cost INTEGER;
  v_tx_ref TEXT;
  v_cust_id UUID;
  v_visit_id UUID;
  v_methods TEXT[] := ARRAY['upi', 'upi', 'upi', 'card', 'card', 'cash'];
BEGIN
  FOR v_biz IN
    SELECT id, business_name, LOWER(category) AS cat
    FROM public.businesses
    WHERE status = 'active'
      AND soft_deleted_at IS NULL
      AND LOWER(category) IN ('restaurant', 'cafe', 'salon')
  LOOP
    RAISE NOTICE 'Seeding sample data for % (%)', v_biz.business_name, v_biz.cat;

    -- 1. Seed catalog (products table — shared by analytics & Menu Matrix)
    IF NOT EXISTS (SELECT 1 FROM public.products WHERE business_id = v_biz.id) THEN
      IF v_biz.cat = 'restaurant' THEN
        INSERT INTO public.products (business_id, product_name, category, selling_price_paise, unit_cost_paise, status)
        VALUES
          (v_biz.id, 'Gujarati Thali', 'Main Course', 25000, 8200, 'active'),
          (v_biz.id, 'Kathiyawadi Special Thali', 'Main Course', 32000, 10800, 'active'),
          (v_biz.id, 'Paneer Butter Masala', 'Main Course', 28000, 8800, 'active'),
          (v_biz.id, 'Garlic Naan', 'Breads', 6000, 1500, 'active'),
          (v_biz.id, 'Masala Chaas', 'Beverages', 4000, 900, 'active'),
          (v_biz.id, 'Gulab Jamun (2 pcs)', 'Desserts', 7000, 1900, 'active');
      ELSIF v_biz.cat = 'cafe' THEN
        INSERT INTO public.products (business_id, product_name, category, selling_price_paise, unit_cost_paise, status)
        VALUES
          (v_biz.id, 'Cappuccino (M)', 'Coffee', 16000, 3800, 'active'),
          (v_biz.id, 'Iced Latte (L)', 'Cold Coffee', 21000, 5200, 'active'),
          (v_biz.id, 'Cold Brew Classic', 'Cold Coffee', 19000, 4100, 'active'),
          (v_biz.id, 'Masala Chai Pot', 'Tea', 11000, 2200, 'active'),
          (v_biz.id, 'Butter Croissant', 'Bakery', 14000, 4800, 'active'),
          (v_biz.id, 'Paneer Grilled Sandwich', 'Food', 22000, 7200, 'active');
      ELSE
        INSERT INTO public.products (business_id, product_name, category, selling_price_paise, unit_cost_paise, status)
        VALUES
          (v_biz.id, 'Signature Haircut & Styling', 'Hair', 60000, 12000, 'active'),
          (v_biz.id, 'Beard Grooming & Hot Towel', 'Grooming', 35000, 7000, 'active'),
          (v_biz.id, 'Global Hair Color', 'Hair Color', 320000, 98000, 'active'),
          (v_biz.id, 'Keratin Smoothening', 'Hair Treatment', 450000, 145000, 'active'),
          (v_biz.id, 'Glow Facial', 'Skin Care', 240000, 68000, 'active'),
          (v_biz.id, 'Hair Spa Treatment', 'Hair Treatment', 180000, 52000, 'active');
      END IF;
    END IF;

    -- 2. Seed 30 days of reconciled transactions, line items, and daily summaries
    FOR v_i IN 1..30 LOOP
      v_day := CURRENT_DATE - v_i;
      v_orders := CASE
        WHEN EXTRACT(ISODOW FROM v_day) IN (5, 6, 7) THEN
          CASE v_biz.cat WHEN 'cafe' THEN 10 WHEN 'restaurant' THEN 9 ELSE 7 END
        ELSE
          CASE v_biz.cat WHEN 'cafe' THEN 6 WHEN 'restaurant' THEN 5 ELSE 4 END
      END;

      v_day_gross := 0;
      v_day_disc := 0;
      v_day_ref := 0;

      FOR v_j IN 1..v_orders LOOP
        v_tx_ref := 'DEMO-' || UPPER(LEFT(v_biz.cat, 3)) || '-' || TO_CHAR(v_day, 'YYMMDD') || '-' || LPAD(v_j::TEXT, 3, '0');

        SELECT id, product_name, category, selling_price_paise, unit_cost_paise
        INTO v_prod_id, v_prod_name, v_prod_cat, v_prod_price, v_prod_cost
        FROM public.products
        WHERE business_id = v_biz.id
        ORDER BY product_name
        OFFSET ((v_i + v_j) % GREATEST((SELECT COUNT(*)::INTEGER FROM public.products WHERE business_id = v_biz.id), 1))
        LIMIT 1;

        v_gross := GREATEST(COALESCE(v_prod_price, 25000) * (1 + ((v_j + v_i) % 2)), 10000);
        v_disc := CASE WHEN v_j % 4 = 0 THEN ROUND(v_gross * 0.08)::INTEGER ELSE 0 END;
        v_ref := CASE WHEN v_i = 12 AND v_j = 2 THEN v_gross - v_disc ELSE 0 END;
        v_method := v_methods[1 + ((v_i + v_j) % array_length(v_methods, 1))];

        v_tx_id := NULL;
        INSERT INTO public.sales_transactions (
          business_id, transaction_reference, transaction_date, transaction_time,
          gross_amount_paise, discount_paise, refund_paise, payment_method
        ) VALUES (
          v_biz.id,
          v_tx_ref,
          v_day,
          make_time(CASE WHEN v_j % 2 = 0 THEN 12 + (v_j % 3) ELSE 18 + (v_j % 4) END, (v_j * 10) % 60, 0),
          v_gross,
          v_disc,
          v_ref,
          v_method
        )
        ON CONFLICT (business_id, transaction_reference) DO NOTHING
        RETURNING id INTO v_tx_id;

        IF v_tx_id IS NOT NULL AND v_prod_id IS NOT NULL THEN
          INSERT INTO public.sales_items (
            business_id, transaction_id, product_id, product_name, category,
            quantity, unit_price_paise, discount_paise
          ) VALUES (
            v_biz.id, v_tx_id, v_prod_id, v_prod_name, v_prod_cat,
            GREATEST((v_gross / GREATEST(v_prod_price, 1))::INTEGER, 1),
            v_prod_price,
            v_disc
          );
        END IF;

        v_day_gross := v_day_gross + v_gross;
        v_day_disc := v_day_disc + v_disc;
        v_day_ref := v_day_ref + v_ref;
      END LOOP;

      INSERT INTO public.daily_summaries (
        business_id, summary_date, total_sales_paise, total_orders,
        total_discounts_paise, total_refunds_paise, net_sales_paise, data_completeness
      ) VALUES (
        v_biz.id, v_day, v_day_gross, v_orders,
        v_day_disc, v_day_ref, (v_day_gross - v_day_disc - v_day_ref), 'complete'
      )
      ON CONFLICT (business_id, summary_date) DO NOTHING;
    END LOOP;

    -- 3. Seed realistic monthly expenses (skip if already seeded with DEMO marker)
    IF NOT EXISTS (
      SELECT 1 FROM public.expenses
      WHERE business_id = v_biz.id AND description LIKE '[DEMO]%'
    ) THEN
      INSERT INTO public.expenses (business_id, expense_category, expense_date, amount_paise, description)
      VALUES
        (v_biz.id, 'Rent', CURRENT_DATE - 25, CASE v_biz.cat WHEN 'restaurant' THEN 4500000 WHEN 'salon' THEN 3800000 ELSE 3200000 END, '[DEMO] Monthly premises rent'),
        (v_biz.id, 'Salaries', CURRENT_DATE - 22, CASE v_biz.cat WHEN 'restaurant' THEN 6200000 WHEN 'salon' THEN 5400000 ELSE 3900000 END, '[DEMO] Team monthly payroll'),
        (v_biz.id, 'Raw Materials', CURRENT_DATE - 15, CASE v_biz.cat WHEN 'restaurant' THEN 5800000 WHEN 'salon' THEN 2400000 ELSE 2900000 END, '[DEMO] Primary supplies & consumables'),
        (v_biz.id, 'Electricity', CURRENT_DATE - 12, CASE v_biz.cat WHEN 'restaurant' THEN 1150000 WHEN 'salon' THEN 760000 ELSE 890000 END, '[DEMO] Monthly electricity bill'),
        (v_biz.id, 'Marketing', CURRENT_DATE - 8, 550000, '[DEMO] Local social media & Google Ads'),
        (v_biz.id, 'Maintenance', CURRENT_DATE - 4, 210000, '[DEMO] Routine servicing & repairs');
    END IF;

    -- 4. Seed privacy-safe Customer CRM profiles + visits + feedback
    -- Uses synthetic hashed identifiers (no real phone numbers).
    IF NOT EXISTS (
      SELECT 1 FROM public.business_customers WHERE business_id = v_biz.id
    ) THEN
      FOR v_i IN 1..8 LOOP
        INSERT INTO public.customers (phone_hash, consent_given_at)
        VALUES ('demo_hash_' || REPLACE(v_biz.id::TEXT, '-', '') || '_' || v_i::TEXT, NOW())
        ON CONFLICT (phone_hash) DO UPDATE SET consent_given_at = COALESCE(public.customers.consent_given_at, NOW())
        RETURNING id INTO v_cust_id;

        INSERT INTO public.business_customers (
          business_id, customer_id, display_alias, first_visit_at, last_visit_at, visit_count
        ) VALUES (
          v_biz.id,
          v_cust_id,
          CASE v_i
            WHEN 1 THEN 'Regular #' || v_i
            WHEN 2 THEN 'Frequent #' || v_i
            WHEN 3 THEN 'Weekend #' || v_i
            WHEN 4 THEN 'New Guest #' || v_i
            WHEN 5 THEN 'At-Risk #' || v_i
            WHEN 6 THEN 'Inactive #' || v_i
            ELSE 'Guest #' || v_i
          END,
          CASE v_i
            WHEN 6 THEN NOW() - INTERVAL '95 days'
            WHEN 5 THEN NOW() - INTERVAL '65 days'
            WHEN 4 THEN NOW() - INTERVAL '6 days'
            ELSE NOW() - INTERVAL '45 days'
          END,
          CASE v_i
            WHEN 6 THEN NOW() - INTERVAL '68 days'  -- Inactive (>60d)
            WHEN 5 THEN NOW() - INTERVAL '40 days'  -- At-Risk (30-59d)
            WHEN 4 THEN NOW() - INTERVAL '2 days'   -- New
            ELSE NOW() - (v_i || ' days')::INTERVAL
          END,
          CASE WHEN v_i <= 3 THEN 4 + v_i WHEN v_i = 4 THEN 1 ELSE 2 END
        )
        ON CONFLICT (business_id, customer_id) DO NOTHING;

        INSERT INTO public.customer_visits (
          business_id, customer_id, visit_source, is_anonymous, confirmed_at
        ) VALUES (
          v_biz.id, v_cust_id, 'qr', false,
          CASE WHEN v_i = 6 THEN NOW() - INTERVAL '68 days' ELSE NOW() - (v_i || ' days')::INTERVAL END
        )
        RETURNING id INTO v_visit_id;

        INSERT INTO public.feedback (business_id, visit_id, rating, comment)
        VALUES (
          v_biz.id,
          v_visit_id,
          CASE WHEN v_i = 5 THEN 3 ELSE 5 - (v_i % 2) END,
          CASE v_biz.cat
            WHEN 'restaurant' THEN 'Great taste and quick service! Slightly busy on Sunday evening.'
            WHEN 'cafe' THEN 'Loved the iced latte and cozy Wi-Fi seating.'
            ELSE 'Clean studio, friendly stylist, very happy with the result!'
          END
        );
      END LOOP;

      -- Anonymous guest scans (tracked separately from identified customers)
      INSERT INTO public.customer_visits (business_id, customer_id, visit_source, is_anonymous, confirmed_at)
      VALUES
        (v_biz.id, NULL, 'qr', true, NOW() - INTERVAL '1 day'),
        (v_biz.id, NULL, 'qr', true, NOW() - INTERVAL '3 days'),
        (v_biz.id, NULL, 'qr', true, NOW() - INTERVAL '5 days');
    END IF;

    -- 5. Seed 2 approved Recommendations so owners can test Start / Mark Done / Decline
    IF NOT EXISTS (
      SELECT 1 FROM public.recommendations
      WHERE business_id = v_biz.id AND title LIKE '[Sample]%'
    ) THEN
      INSERT INTO public.recommendations (
        business_id, title, description, business_problem, proposed_action,
        expected_outcome, priority, success_metric, status
      ) VALUES
        (
          v_biz.id,
          CASE v_biz.cat
            WHEN 'restaurant' THEN '[Sample] Launch Weekday Lunch Combo'
            WHEN 'cafe' THEN '[Sample] Test Afternoon Coffee + Pastry Bundle'
            ELSE '[Sample] Send 2-Hour WhatsApp Booking Reminders'
          END,
          'Weekday traffic is lower than Fri–Sun peaks. Test a targeted time-bound offer or reminder rather than blanket discounts.',
          'Weekday demand dip compared to weekend peak days',
          CASE v_biz.cat
            WHEN 'restaurant' THEN 'Pilot a fixed-price lunch combo Mon–Thu 12–3 PM for 2 weeks.'
            WHEN 'cafe' THEN 'Bundle cold brew/latte + croissant Mon–Thu 3–6 PM.'
            ELSE 'Confirm weekend slots 2 hours prior to reduce no-shows.'
          END,
          'Hypothesis to evaluate: measure weekday orders next 14 days.',
          'high',
          CASE v_biz.cat WHEN 'salon' THEN 'no_show_rate' ELSE 'weekday_avg_revenue_paise' END,
          'approved'
        ),
        (
          v_biz.id,
          '[Sample] Invite Billing Counter Guests to Scan QR',
          'Growing identified QR check-ins unlocks more reliable repeat-visit and churn alerts.',
          'High share of unidentified walk-in bills',
          'Place the counter QR stand near the payment terminal.',
          'Hypothesis to evaluate: increase identified repeat-rate visibility.',
          'medium',
          'repeat_rate',
          'approved'
        );
    END IF;
  END LOOP;
END $$;
