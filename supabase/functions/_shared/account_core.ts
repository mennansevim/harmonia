// Account deletion (App Store 5.1.1(v), ADR-041):
//
//   POST /account/delete  (signed in) → 200 {deleted: true}
//        409 {error: "conducts a choir"}  the conductor deletes the choir first
//        502                              Drive did not answer; the account stays
//                                         (files removed so far stay removed)
//
// Order: refuse a conductor, remove the person's own files (takes, voice
// notes) from each choir's Drive, then _delete_account() removes the user and
// everything that hangs on them. If Drive fails, the account stays so the
// person can try again; a choir whose Drive is not connected has no files.

import { createClient, SupabaseClient } from "npm:@supabase/supabase-js@2.49.4";
import type { DriveContext } from "./media_core.ts";

export interface AccountDeps {
  supabaseUrl: string;
  anonKey: string;
  admin: SupabaseClient;
  driveFor(choirId: string): Promise<DriveContext | null>;
}

const json = (body: unknown, status = 200) => Response.json(body, { status });

export function createAccountHandler(deps: AccountDeps) {
  const verifier = createClient(deps.supabaseUrl, deps.anonKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  async function remove(req: Request) {
    const token = (req.headers.get("authorization") ?? "").replace(/^Bearer /i, "");
    const { data } = await verifier.auth.getUser(token);
    const userId = data.user?.id;
    if (!userId) return json({ error: "not signed in" }, 401);

    const { data: conducts, error: e1 } = await deps.admin.from("choirs")
      .select("id").eq("conductor_id", userId).limit(1);
    if (e1) throw e1;
    if (conducts.length > 0) return json({ error: "conducts a choir" }, 409);

    const { data: files, error: e2 } = await deps.admin.from("media")
      .select("choir_id, drive_file_id").eq("owner_id", userId)
      .not("drive_file_id", "is", null);
    if (e2) throw e2;
    const byChoir = new Map<string, string[]>();
    for (const f of files) {
      byChoir.set(f.choir_id, [...(byChoir.get(f.choir_id) ?? []), f.drive_file_id]);
    }
    for (const [choirId, ids] of byChoir) {
      const ctx = await deps.driveFor(choirId);
      if (!ctx) continue;
      for (const id of ids) await ctx.drive.deleteFile(id);
    }

    const { error } = await deps.admin.rpc("_delete_account", { u: userId });
    if (error) {
      return error.message.includes("conducts a choir")
        ? json({ error: "conducts a choir" }, 409)
        : json({ error: "could not delete" }, 500);
    }
    return json({ deleted: true });
  }

  return async (req: Request): Promise<Response> => {
    const path = new URL(req.url).pathname.replace(/^.*\/account/, "");
    try {
      if (req.method === "POST" && path === "/delete") return await remove(req);
      return json({ error: "not found" }, 404);
    } catch (e) {
      console.error(e);
      return json({ error: "drive unavailable" }, 502);
    }
  };
}
