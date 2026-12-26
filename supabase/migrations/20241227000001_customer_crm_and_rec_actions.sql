-- ============================================================================
-- VyaparIQ Migration: Customer CRM RPC, Recommendation Actions & QR Rotation
-- ============================================================================
-- Additive, non-destructive, strictly tenant-isolated (RLS + search_path).
-- Zero raw phone / phone_hash exposure to business owners.
-- ============================================================================

-- 1. Recommendation Owner Action columns (additive)
ALTER TABLE public.recommendations
  ADD COLUMN IF NOT EXISTS owner_note TEXT,
  ADD COLUMN IF NOT EXISTS rejection_reason TEXT,
  ADD COLUMN IF NOT EXISTS owner_action_by UUID REFERENCES public.users(id),
  ADD COLUMN IF NOT EXISTS owner_action_at TIMESTAMPTZ;

-- 2. Guarded Recommendation Action Transition RPC
CREATE OR REPLACE FUNCTION public.update_recommendation_action_rpc(
  p_recommendation_id UUID,
  p_new_status TEXT,
  p_note TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_rec public.recommendations%ROWTYPE;
  v_is_admin BOOLEAN;
  v_allowed BOOLEAN := false;
  v_clean_note TEXT := NULLIF(BTRIM(COALESCE(p_note, '')), '');
  v_updated public.recommendations%ROWTYPE;
BEGIN
  SELECT *
  INTO v_rec
  FROM public.recommendations
  WHERE id = p_recommendation_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Recommendation % not found.', p_recommendation_id;
  END IF;

  v_is_admin := public.is_admin();

  IF NOT (
    v_is_admin
    OR public.user_has_business_role(v_rec.business_id, ARRAY['owner', 'manager'])
  ) THEN
    RAISE EXCEPTION 'Access denied for recommendation %.', p_recommendation_id;
  END IF;

  -- Prevent owners from forging evaluated/proposed states
  IF p_new_status NOT IN ('approved', 'in_progress', 'completed', 'cancelled') THEN
    RAISE EXCEPTION 'Invalid target status: %', p_new_status;
  END IF;

  IF p_new_status = 'cancelled' AND v_clean_note IS NULL THEN
    RAISE EXCEPTION 'A brief reason is required when declining or cancelling a recommendation.';
  END IF;

  IF v_is_admin THEN
    v_allowed := v_rec.status IN ('proposed', 'approved', 'in_progress', 'completed');
  ELSE
    v_allowed := (
      (v_rec.status = 'approved' AND p_new_status IN ('in_progress', 'completed', 'cancelled'))
      OR (v_rec.status = 'in_progress' AND p_new_status IN ('completed', 'cancelled'))
      OR (v_rec.status = 'completed' AND p_new_status = 'in_progress')
    );
  END IF;

  IF NOT v_allowed THEN
    RAISE EXCEPTION 'Transition from % to % is not permitted for your role.', v_rec.status, p_new_status;
  END IF;

  UPDATE public.recommendations
  SET
    status = p_new_status,
    owner_note = CASE WHEN p_new_status <> 'cancelled' AND v_clean_note IS NOT NULL THEN v_clean_note ELSE owner_note END,
    rejection_reason = CASE WHEN p_new_status = 'cancelled' THEN v_clean_note ELSE rejection_reason END,
    owner_action_by = auth.uid(),
    owner_action_at = NOW(),
    start_date = CASE WHEN p_new_status = 'in_progress' AND start_date IS NULL THEN CURRENT_DATE ELSE start_date END,
    end_date = CASE WHEN p_new_status = 'completed' AND end_date IS NULL THEN CURRENT_DATE ELSE end_date END,
    updated_at = NOW()
  WHERE id = p_recommendation_id
  RETURNING * INTO v_updated;

  INSERT INTO public.audit_logs (
    actor_id, business_id, action, entity_type, entity_id,
    old_values, new_values, reason, source
  ) VALUES (
    auth.uid(),
    v_rec.business_id,
    'recommendation_status_updated',
    'recommendations',
    v_rec.id,
    jsonb_build_object('status', v_rec.status),
    jsonb_build_object('status', p_new_status, 'note', v_clean_note),
    COALESCE(v_clean_note, 'Updated recommendation action status'),
    'rpc'
  );

  RETURN to_jsonb(v_updated);
END;
$$;

-- 3. Privacy-Safe Customer Intelligence & CRM RPC
-- Strictly hides raw phone numbers / phone hashes (never queries public.customers).
-- Uses transparent deterministic segments so owners understand every count.
CREATE OR REPLACE FUNCTION public.get_customer_crm_rpc(
  p_business_id UUID,
  p_days INTEGER DEFAULT 90,
  p_limit INTEGER DEFAULT 50
)
RETURNS JSONB
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_safe_days INTEGER := LEAST(GREATEST(COALESCE(p_days, 90), 7), 365);
  v_safe_limit INTEGER := LEAST(GREATEST(COALESCE(p_limit, 50), 1), 200);
  v_summary JSONB;
  v_customers JSONB;
  v_feedback JSONB;
BEGIN
  IF NOT (public.is_admin() OR public.user_has_business_access(p_business_id)) THEN
    RAISE EXCEPTION 'Access denied for business %', p_business_id;
  END IF;

  WITH classified AS (
    SELECT
      bc.id,
      COALESCE(
        NULLIF(BTRIM(bc.display_alias), ''),
        'Guest #' || UPPER(SUBSTRING(REPLACE(bc.id::TEXT, '-', ''), 1, 6))
      ) AS display_label,
      bc.first_visit_at,
      bc.last_visit_at,
      bc.visit_count,
      GREATEST(EXTRACT(DAY FROM (NOW() - bc.last_visit_at))::INTEGER, 0) AS days_since_last_visit,
      CASE
        WHEN EXTRACT(DAY FROM (NOW() - bc.last_visit_at)) >= 60 THEN 'inactive'
        WHEN EXTRACT(DAY FROM (NOW() - bc.last_visit_at)) >= 30 THEN 'at_risk'
        WHEN bc.visit_count >= 3 THEN 'frequent'
        WHEN bc.first_visit_at >= NOW() - INTERVAL '30 days' AND bc.visit_count <= 1 THEN 'new'
        ELSE 'returning'
      END AS segment
    FROM public.business_customers bc
    WHERE bc.business_id = p_business_id
  ),
  feedback_stats AS (
    SELECT
      ROUND(AVG(f.rating)::NUMERIC, 2) AS avg_rating_30d,
      COUNT(*)::INTEGER AS rating_count_30d
    FROM public.feedback f
    WHERE f.business_id = p_business_id
      AND f.created_at >= NOW() - INTERVAL '30 days'
  ),
  visit_stats AS (
    SELECT
      COUNT(*) FILTER (WHERE cv.is_anonymous OR cv.customer_id IS NULL)::INTEGER AS anonymous_visits_30d,
      COUNT(*) FILTER (WHERE cv.customer_id IS NOT NULL)::INTEGER AS identified_visits_30d,
      COUNT(*)::INTEGER AS total_visits_30d
    FROM public.customer_visits cv
    WHERE cv.business_id = p_business_id
      AND cv.confirmed_at >= NOW() - INTERVAL '30 days'
  )
  SELECT jsonb_build_object(
    'window_days', v_safe_days,
    'identified_total', (SELECT COUNT(*)::INTEGER FROM classified),
    'new_30d', (SELECT COUNT(*)::INTEGER FROM classified WHERE first_visit_at >= NOW() - INTERVAL '30 days'),
    'returning_total', (SELECT COUNT(*)::INTEGER FROM classified WHERE visit_count >= 2),
    'frequent_count', (SELECT COUNT(*)::INTEGER FROM classified WHERE segment = 'frequent'),
    'at_risk_count', (SELECT COUNT(*)::INTEGER FROM classified WHERE segment = 'at_risk'),
    'inactive_count', (SELECT COUNT(*)::INTEGER FROM classified WHERE segment = 'inactive'),
    'repeat_rate_pct', CASE
      WHEN (SELECT COUNT(*) FROM classified) > 0
      THEN ROUND(((SELECT COUNT(*) FROM classified WHERE visit_count >= 2)::NUMERIC / (SELECT COUNT(*) FROM classified)::NUMERIC) * 100, 1)
      ELSE 0
    END,
    'anonymous_visits_30d', COALESCE((SELECT anonymous_visits_30d FROM visit_stats), 0),
    'identified_visits_30d', COALESCE((SELECT identified_visits_30d FROM visit_stats), 0),
    'total_visits_30d', COALESCE((SELECT total_visits_30d FROM visit_stats), 0),
    'avg_rating_30d', (SELECT avg_rating_30d FROM feedback_stats),
    'rating_count_30d', COALESCE((SELECT rating_count_30d FROM feedback_stats), 0)
  ) INTO v_summary;

  WITH classified AS (
    SELECT
      bc.id,
      COALESCE(
        NULLIF(BTRIM(bc.display_alias), ''),
        'Guest #' || UPPER(SUBSTRING(REPLACE(bc.id::TEXT, '-', ''), 1, 6))
      ) AS display_label,
      bc.first_visit_at,
      bc.last_visit_at,
      bc.visit_count,
      GREATEST(EXTRACT(DAY FROM (NOW() - bc.last_visit_at))::INTEGER, 0) AS days_since_last_visit,
      CASE
        WHEN EXTRACT(DAY FROM (NOW() - bc.last_visit_at)) >= 60 THEN 'inactive'
        WHEN EXTRACT(DAY FROM (NOW() - bc.last_visit_at)) >= 30 THEN 'at_risk'
        WHEN bc.visit_count >= 3 THEN 'frequent'
        WHEN bc.first_visit_at >= NOW() - INTERVAL '30 days' AND bc.visit_count <= 1 THEN 'new'
        ELSE 'returning'
      END AS segment
    FROM public.business_customers bc
    WHERE bc.business_id = p_business_id
    ORDER BY bc.last_visit_at DESC
    LIMIT v_safe_limit
  )
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'id', id,
    'display_label', display_label,
    'visit_count', visit_count,
    'first_visit_at', first_visit_at,
    'last_visit_at', last_visit_at,
    'days_since_last_visit', days_since_last_visit,
    'segment', segment
  )), '[]'::JSONB)
  INTO v_customers
  FROM classified;

  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'id', f.id,
    'rating', f.rating,
    'comment', f.comment,
    'is_anonymous', COALESCE(cv.is_anonymous, true),
    'created_at', f.created_at
  ) ORDER BY f.created_at DESC), '[]'::JSONB)
  INTO v_feedback
  FROM (
    SELECT id, visit_id, rating, comment, created_at
    FROM public.feedback
    WHERE business_id = p_business_id
      AND created_at >= NOW() - make_interval(days => v_safe_days)
    ORDER BY created_at DESC
    LIMIT 25
  ) f
  LEFT JOIN public.customer_visits cv ON cv.id = f.visit_id;

  RETURN jsonb_build_object(
    'summary', v_summary,
    'customers', v_customers,
    'recent_feedback', v_feedback
  );
END;
$$;

-- 4. QR Token Rotation / Revocation RPC (security against copied QR posters)
CREATE OR REPLACE FUNCTION public.rotate_business_qr_token_rpc(
  p_business_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_old_token TEXT;
  v_new_token TEXT;
BEGIN
  IF NOT (
    public.is_admin()
    OR public.user_has_business_role(p_business_id, ARRAY['owner', 'manager'])
  ) THEN
    RAISE EXCEPTION 'Only the business owner or admin can rotate the QR code token.';
  END IF;

  SELECT qr_token INTO v_old_token
  FROM public.businesses
  WHERE id = p_business_id AND soft_deleted_at IS NULL;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Business % not found.', p_business_id;
  END IF;

  v_new_token := encode(gen_random_bytes(12), 'hex');

  UPDATE public.businesses
  SET qr_token = v_new_token,
      updated_at = NOW()
  WHERE id = p_business_id;

  INSERT INTO public.audit_logs (
    actor_id, business_id, action, entity_type, entity_id,
    old_values, new_values, reason, source
  ) VALUES (
    auth.uid(),
    p_business_id,
    'qr_token_rotated',
    'businesses',
    p_business_id,
    jsonb_build_object('qr_token_prefix', LEFT(COALESCE(v_old_token, ''), 6)),
    jsonb_build_object('qr_token_prefix', LEFT(v_new_token, 6)),
    'Revoked previous QR token and issued a new check-in token',
    'rpc'
  );

  RETURN jsonb_build_object('success', true, 'qr_token', v_new_token);
END;
$$;

-- 5. Least-privilege execution grants
REVOKE ALL ON FUNCTION public.update_recommendation_action_rpc(UUID, TEXT, TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.get_customer_crm_rpc(UUID, INTEGER, INTEGER) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.rotate_business_qr_token_rpc(UUID) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.update_recommendation_action_rpc(UUID, TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_customer_crm_rpc(UUID, INTEGER, INTEGER) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rotate_business_qr_token_rpc(UUID) TO authenticated;
