// VyaparIQ QR Customer Check-In Edge Function (Deno / TypeScript)
// Enforces: opaque qr_token lookup, DPDP consent, HMAC-SHA256 phone hashing,
// explicit confirm action, 60-min duplicate scan dedup, optional 1-5 rating.
//
// Required env vars:
//   SUPABASE_URL
//   SUPABASE_SERVICE_ROLE_KEY
//   CUSTOMER_PHONE_PEPPER   (random 32+ char secret)
// Optional:
//   ALLOWED_ORIGIN          (defaults to '*')

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.45.4";

const CORS_HEADERS = {
  "Access-Control-Allow-Origin": Deno.env.get("ALLOWED_ORIGIN") ?? "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
};

function jsonResponse(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS_HEADERS, "Content-Type": "application/json" },
  });
}

function normalizeIndianPhone(raw: string): string | null {
  const digits = raw.replace(/[^\d]/g, "");
  if (digits.length === 10 && /^[6-9]/.test(digits)) return `+91${digits}`;
  if (digits.length === 12 && digits.startsWith("91") && /^[6-9]/.test(digits.slice(2))) {
    return `+${digits}`;
  }
  return null;
}

async function hmacSha256Hex(secret: string, value: string): Promise<string> {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey(
    "raw",
    enc.encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const sig = await crypto.subtle.sign("HMAC", key, enc.encode(value));
  return Array.from(new Uint8Array(sig))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

function resolveServiceKey(): string | null {
  const legacy = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (legacy) return legacy;
  const secretKeysJson = Deno.env.get("SUPABASE_SECRET_KEYS");
  if (secretKeysJson) {
    try {
      const parsed = JSON.parse(secretKeysJson) as Record<string, string>;
      return parsed.default ?? Object.values(parsed)[0] ?? null;
    } catch {
      return null;
    }
  }
  return null;
}

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: CORS_HEADERS });
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceKey = resolveServiceKey();
  const pepper = Deno.env.get("CUSTOMER_PHONE_PEPPER");

  if (!supabaseUrl || !serviceKey || !pepper) {
    return jsonResponse({ error: "Server configuration incomplete." }, 500);
  }

  const supabase = createClient(supabaseUrl, serviceKey, {
    auth: { persistSession: false },
  });

  // Resolve business strictly from opaque qr_token (never accept business_id from client)
  const url = new URL(req.url);
  if (req.method === "GET") {
    const token = (url.searchParams.get("token") ?? "").trim();
    if (!token || token.length < 8) {
      return jsonResponse({ error: "Invalid QR token." }, 400);
    }
    const { data: biz, error: bizErr } = await supabase
      .from("businesses")
      .select("business_name, category, city")
      .eq("qr_token", token)
      .eq("status", "active")
      .is("soft_deleted_at", null)
      .maybeSingle();

    if (bizErr) {
      console.error("qr-checkin GET lookup error:", bizErr);
      return jsonResponse(
        { error: "Database lookup failed.", code: bizErr.code, detail: bizErr.message },
        500,
      );
    }
    if (!biz) {
      return jsonResponse({ error: "Business QR not found or inactive." }, 404);
    }
    return jsonResponse({ business: biz });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed." }, 405);
  }

  let body: Record<string, unknown>;
  try {
    body = (await req.json()) as Record<string, unknown>;
  } catch {
    return jsonResponse({ error: "Invalid JSON body." }, 400);
  }

  const action = String(body.action ?? "checkin");
  const qrToken = String(body.qr_token ?? "").trim();
  if (!qrToken || qrToken.length < 8) {
    return jsonResponse({ error: "Missing or invalid qr_token." }, 400);
  }

  const { data: business, error: postBizErr } = await supabase
    .from("businesses")
    .select("id, business_name, category")
    .eq("qr_token", qrToken)
    .eq("status", "active")
    .is("soft_deleted_at", null)
    .maybeSingle();

  if (postBizErr) {
    console.error("qr-checkin POST lookup error:", postBizErr);
    return jsonResponse(
      { error: "Database lookup failed.", code: postBizErr.code, detail: postBizErr.message },
      500,
    );
  }
  if (!business) {
    return jsonResponse({ error: "Business not found." }, 404);
  }

  // Optional feedback submission linked to a confirmed visit_id
  if (action === "feedback") {
    const visitId = String(body.visit_id ?? "").trim();
    const rating = Number(body.rating ?? 0);
    const comment = String(body.comment ?? "").trim().slice(0, 280);
    if (!visitId || !Number.isInteger(rating) || rating < 1 || rating > 5) {
      return jsonResponse({ error: "Provide a valid visit_id and rating (1-5)." }, 400);
    }
    const { data: visit } = await supabase
      .from("customer_visits")
      .select("id")
      .eq("id", visitId)
      .eq("business_id", business.id)
      .maybeSingle();
    if (!visit) {
      return jsonResponse({ error: "Visit not found for this business." }, 404);
    }
    const { error: fbErr } = await supabase.from("feedback").insert({
      business_id: business.id,
      visit_id: visitId,
      rating,
      comment: comment || null,
    });
    if (fbErr) return jsonResponse({ error: "Could not save feedback." }, 500);
    return jsonResponse({ success: true });
  }

  // Require explicit customer confirmation before logging any visit
  if (body.confirm !== true) {
    return jsonResponse({ error: "Explicit confirmation (confirm: true) is required." }, 400);
  }

  const mode = String(body.mode ?? "guest"); // 'identified' | 'device' | 'guest'
  const idempotencyKey = typeof body.idempotency_key === "string"
    ? body.idempotency_key.trim().slice(0, 80)
    : null;
  const optRating = Number(body.rating ?? 0);
  const optComment = String(body.comment ?? "").trim().slice(0, 280);
  const hasOptionalFeedback = Number.isInteger(optRating) && optRating >= 1 && optRating <= 5;

  async function saveOptionalFeedback(visitId: string): Promise<boolean> {
    if (!hasOptionalFeedback) return false;
    const { error: fErr } = await supabase.from("feedback").insert({
      business_id: business.id,
      visit_id: visitId,
      rating: optRating,
      comment: optComment || null,
    });
    return !fErr;
  }

  if (mode === "guest") {
    const { data: visit, error } = await supabase
      .from("customer_visits")
      .insert({
        business_id: business.id,
        customer_id: null,
        visit_source: "qr",
        is_anonymous: true,
        idempotency_key: idempotencyKey,
      })
      .select("id")
      .single();
    if (error) return jsonResponse({ error: "Could not record guest visit." }, 500);
    const feedbackSaved = await saveOptionalFeedback(visit.id);
    return jsonResponse({
      success: true,
      mode: "guest",
      visit_id: visit.id,
      feedback_saved: feedbackSaved,
      message: "Thanks for checking in!",
    });
  }

  // Determine HMAC identity key:
  // - 'identified': requires DPDP consent + valid Indian phone number
  // - 'device': anonymous per-business browser localStorage token (no phone required)
  let identityHash: string;
  let isDeviceMode = false;

  if (mode === "device") {
    const devToken = String(body.device_token ?? "").trim();
    if (devToken.length < 16 || devToken.length > 128) {
      return jsonResponse({ error: "Invalid device token." }, 400);
    }
    // Scope hash strictly to this single business so devices never correlate across shops
    identityHash = await hmacSha256Hex(pepper, `dev:${business.id}:${devToken}`);
    isDeviceMode = true;
  } else {
    if (body.consent !== true) {
      return jsonResponse({ error: "Consent is required to link your mobile number." }, 400);
    }
    const normalizedPhone = normalizeIndianPhone(String(body.phone ?? ""));
    if (!normalizedPhone) {
      return jsonResponse({ error: "Enter a valid 10-digit Indian mobile number." }, 400);
    }
    identityHash = await hmacSha256Hex(pepper, normalizedPhone);
  }

  // Upsert global hashed customer/device identity (never plaintext phone)
  const { data: existingCust } = await supabase
    .from("customers")
    .select("id")
    .eq("phone_hash", identityHash)
    .maybeSingle();

  let customerId: string;
  if (existingCust) {
    customerId = existingCust.id;
  } else {
    const { data: created, error: cErr } = await supabase
      .from("customers")
      .insert({
        phone_hash: identityHash,
        consent_given_at: isDeviceMode ? null : new Date().toISOString(),
      })
      .select("id")
      .single();
    if (cErr || !created) return jsonResponse({ error: "Could not create profile." }, 500);
    customerId = created.id;
  }

  // Enforce 60-minute duplicate scan dedup per business + customer/device
  const oneHourAgo = new Date(Date.now() - 60 * 60 * 1000).toISOString();
  const { data: recentVisit } = await supabase
    .from("customer_visits")
    .select("id")
    .eq("business_id", business.id)
    .eq("customer_id", customerId)
    .gte("confirmed_at", oneHourAgo)
    .order("confirmed_at", { ascending: false })
    .limit(1)
    .maybeSingle();

  const { data: bizCust } = await supabase
    .from("business_customers")
    .select("id, visit_count")
    .eq("business_id", business.id)
    .eq("customer_id", customerId)
    .maybeSingle();

  if (recentVisit) {
    const feedbackSaved = await saveOptionalFeedback(recentVisit.id);
    return jsonResponse({
      success: true,
      deduplicated: true,
      mode: isDeviceMode ? "device" : "identified",
      visit_id: recentVisit.id,
      is_new_customer: false,
      visit_count: bizCust?.visit_count ?? 1,
      feedback_saved: feedbackSaved,
      message: "You are already checked in for this hour!",
    });
  }

  // Log confirmed visit
  const { data: visit, error: vErr } = await supabase
    .from("customer_visits")
    .insert({
      business_id: business.id,
      customer_id: customerId,
      visit_source: "qr",
      is_anonymous: isDeviceMode,
      idempotency_key: idempotencyKey,
    })
    .select("id")
    .single();

  if (vErr || !visit) return jsonResponse({ error: "Could not log visit." }, 500);

  let isNew = false;
  let newVisitCount = 1;
  if (!bizCust) {
    isNew = true;
    await supabase.from("business_customers").insert({
      business_id: business.id,
      customer_id: customerId,
      display_alias: isDeviceMode ? "Device Guest" : null,
      visit_count: 1,
    });
  } else {
    newVisitCount = (bizCust.visit_count ?? 0) + 1;
    await supabase
      .from("business_customers")
      .update({
        visit_count: newVisitCount,
        last_visit_at: new Date().toISOString(),
      })
      .eq("id", bizCust.id);
  }

  const feedbackSaved = await saveOptionalFeedback(visit.id);
  return jsonResponse({
    success: true,
    mode: isDeviceMode ? "device" : "identified",
    visit_id: visit.id,
    is_new_customer: isNew,
    visit_count: newVisitCount,
    feedback_saved: feedbackSaved,
    message: isNew
      ? "Welcome! Your first visit is confirmed."
      : `Welcome back! Visit #${newVisitCount} confirmed.`,
  });
});
