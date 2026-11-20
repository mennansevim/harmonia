// Deployed wiring of the AI coach. Secrets come from the function env:
// OPENAI_API_KEY and COACH_MODEL (both required; without either the
// function answers 503 and the app shows its own text). COACH_DAILY_LIMIT
// (default 3) is the per-user daily quota. Deploying this and setting the
// key is a paid-API decision for the owner (K7); nothing here calls a model
// until both are set.
import { createClient } from "npm:@supabase/supabase-js@2.49.4";
import { createCoachHandler } from "../_shared/coach_core.ts";
import { admin, anonKey, supabaseUrl } from "../_shared/env.ts";

const key = Deno.env.get("OPENAI_API_KEY") ?? "";
const model = Deno.env.get("COACH_MODEL") ?? "";
const verifier = createClient(supabaseUrl, anonKey, {
  auth: { persistSession: false, autoRefreshToken: false },
});

Deno.serve(createCoachHandler({
  model: key && model ? model : null,
  dailyLimit: Number(Deno.env.get("COACH_DAILY_LIMIT") ?? "3") || 3,
  async verifyUser(token) {
    const { data } = await verifier.auth.getUser(token);
    return data.user?.id ?? null;
  },
  async takeQuota(userId, limit) {
    const { data, error } = await admin.rpc("_coach_take", { u: userId, lim: limit });
    if (error) throw error;
    return data === true;
  },
  async complete(system, user) {
    const res = await fetch("https://api.openai.com/v1/chat/completions", {
      method: "POST",
      headers: { authorization: `Bearer ${key}`, "content-type": "application/json" },
      signal: AbortSignal.timeout(5000),
      body: JSON.stringify({
        model,
        temperature: 0.3,
        max_tokens: 200,
        response_format: { type: "json_object" },
        messages: [
          { role: "system", content: system },
          { role: "user", content: user },
        ],
      }),
    });
    if (!res.ok) throw new Error(`model ${res.status}`);
    const body = await res.json();
    return JSON.parse(body.choices?.[0]?.message?.content ?? "null");
  },
}));
