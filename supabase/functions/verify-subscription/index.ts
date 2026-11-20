// Deployed wiring of purchase verification (PAY-02). Secrets: APPLE_KEY_ID,
// APPLE_ISSUER_ID, APPLE_PRIVATE_KEY, APPLE_BUNDLE_ID (App Store Server API)
// and GOOGLE_PLAY_SERVICE_ACCOUNT_JSON, GOOGLE_PLAY_PACKAGE_NAME (Play
// Developer API). Without them the function answers 503 store_not_configured.
// Contract and rules: ../_shared/subscription_core.ts, ../../IAP_SETUP.md.
import { createClient } from "npm:@supabase/supabase-js@2.49.4";
import { fetchSubscriptionSnapshot } from "../_shared/app_store.ts";
import {
  acknowledgePlaySubscription,
  fetchPlaySubscription,
} from "../_shared/play_store.ts";
import { createVerifySubscriptionHandler } from "../_shared/subscription_core.ts";
import { admin, anonKey, supabaseUrl } from "../_shared/env.ts";

const verifier = createClient(supabaseUrl, anonKey, {
  auth: { persistSession: false, autoRefreshToken: false },
});

Deno.serve(createVerifySubscriptionHandler({
  async verifyUser(jwt) {
    // JWT açıkça geçirilir; argümansız getUser() boş oturuma bakar.
    const { data } = await verifier.auth.getUser(jwt);
    return data.user?.id ?? null;
  },
  async consentOk(userId) {
    const { data, error } = await admin.rpc("account_consent_ok", {
      u: userId,
    });
    if (error) throw error;
    return data === true;
  },
  fetchApple: (transactionId) => fetchSubscriptionSnapshot(transactionId),
  fetchPlay: (purchaseToken) => fetchPlaySubscription(purchaseToken),
  acknowledgePlay: (snapshot) => acknowledgePlaySubscription(snapshot),
  store: {
    async ownerOf(originalTransactionId) {
      const { data, error } = await admin.from("subscriptions")
        .select("user_id")
        .eq("original_transaction_id", originalTransactionId)
        .maybeSingle();
      if (error) throw error;
      return (data?.user_id as string | undefined) ?? null;
    },
    async accountExists(userId) {
      // Yalnız "kullanıcı yok" cevabı silinmiş sayılır; başka her hata
      // belirsizdir ve abonelik devredilmez.
      const { data, error } = await admin.auth.admin.getUserById(userId);
      if (error && error.status !== 404) {
        console.error("token_owner_lookup_failed", error.message);
        return null;
      }
      return !error && data?.user != null;
    },
    async isPlayVoided(purchaseToken) {
      const { data, error } = await admin.rpc("_play_purchase_voided", {
        purchase_token: purchaseToken,
      });
      if (error) throw error;
      return data === true;
    },
    async isEnvironmentAllowed(environment) {
      const { data, error } = await admin.rpc(
        "_subscription_environment_allowed",
        { requested_environment: environment },
      );
      if (error) throw error;
      return data === true;
    },
    async upsert(row) {
      const { data, error } = await admin.from("subscriptions")
        .upsert(row, { onConflict: "original_transaction_id" })
        .select("status, auto_renew")
        .single();
      if (error) throw error;
      return { status: data.status, autoRenew: data.auto_renew };
    },
    async markPlayUpgraded(purchaseToken, userId) {
      const { error } = await admin.from("subscriptions")
        .update({ status: "upgraded", auto_renew: false })
        .eq("original_transaction_id", purchaseToken)
        .eq("store", "play_store")
        .eq("user_id", userId);
      if (error) throw error;
    },
  },
}));
