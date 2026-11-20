// Account deletion against the local database, with a disk Drive. Needs
// `supabase start`, then (same env as media_test.ts):
//   deno test -A supabase/functions/tests/
import { assert, assertEquals } from "jsr:@std/assert@1";
import { createClient, SupabaseClient } from "npm:@supabase/supabase-js@2.49.4";
import { DiskDrive } from "../_shared/dev_drive.ts";
import { createAccountHandler } from "../_shared/account_core.ts";
import { createMediaHandler, DriveContext } from "../_shared/media_core.ts";
import { choirRoot } from "../_shared/layout.ts";

const url = Deno.env.get("SUPABASE_URL")!;
const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const opts = { auth: { persistSession: false, autoRefreshToken: false } };
const admin = createClient(url, serviceKey, opts);
const run = crypto.randomUUID().slice(0, 8);
const dir = await Deno.makeTempDir();
const disk = new DiskDrive(dir, "http://local/upload");

async function person(name: string) {
  const email = `${name}.${run}@resonia.test`;
  const { error } = await admin.auth.admin.createUser({
    email,
    password: "local-test-only-pw",
    email_confirm: true,
  });
  if (error) throw error;
  const client = createClient(url, anonKey, opts);
  const { data } = await client.auth.signInWithPassword({
    email,
    password: "local-test-only-pw",
  });
  // CONSENT-01: choir create/join needs a declared adult.
  const { error: ageError } = await client.rpc("declare_birth_year", { y: 1990 });
  if (ageError) throw ageError;
  return { client, id: data.user!.id, token: data.session!.access_token };
}

async function rpc<T>(c: SupabaseClient, fn: string, args: Record<string, unknown>) {
  const { data, error } = await c.rpc(fn, args);
  if (error) throw new Error(`${fn}: ${error.message}`);
  return data as T;
}

let driveDown = false;
const driveFor = async (choirId: string): Promise<DriveContext | null> => {
  const { data } = await admin.rpc("_drive_token", { c: choirId });
  const row = (data ?? [])[0];
  if (!row) return null;
  const drive = driveDown
    ? Object.assign(Object.create(disk), {
      deleteFile: () => Promise.reject(new Error("drive delete 500")),
    })
    : disk;
  return {
    drive,
    root: row.root,
    folders: { ...row.folders },
    saveFolders: async (f) => {
      await admin.rpc("_save_drive_folders", { c: choirId, f });
    },
  };
};
const media = createMediaHandler({ supabaseUrl: url, anonKey, admin, driveFor });
const account = createAccountHandler({ supabaseUrl: url, anonKey, admin, driveFor });

const call = (h: (r: Request) => Promise<Response>, token: string, path: string, body?: unknown) =>
  h(new Request(`http://local${path}`, {
    method: "POST",
    headers: { authorization: `Bearer ${token}`, "content-type": "application/json" },
    body: JSON.stringify(body ?? {}),
  }));

// Conductor, soprano leader, soprano; the Drive connected.
const sef = await person("sef");
const lider = await person("lider");
const sop = await person("sop");
const choirId = await rpc<string>(sef.client, "create_choir", { choir_name: "Silme Korosu", conductor_name: "Şef" });
const code = await rpc<string>(sef.client, "create_invite", { c: choirId });
for (const p of [lider, sop]) {
  const req = await rpc<string>(p.client, "request_join", { invite_code: code, name: "K", wanted: "soprano" });
  await rpc(sef.client, "decide_join", { request_id: req, approve: true });
}
await rpc(sef.client, "set_section_leader", { c: choirId, singer: lider.id, leads: true });
const root = await choirRoot(disk, choirId, "Silme Korosu");
{
  const { error } = await admin.rpc("_store_drive", {
    c: choirId, email: "koro@gmail.com", refresh: "r", root, f: {}, by_user: sef.id,
  });
  if (error) throw error;
}

async function upload(who: { token: string }, kind: string, extra: Record<string, unknown> = {}) {
  const bytes = new Uint8Array([82, 73, 70, 70, 1, 2]);
  const res = await call(media, who.token, "/media/upload", {
    choirId, kind, ext: "wav", mime: "audio/wav", size: bytes.length, work: "Gloria", ...extra,
  });
  assertEquals(res.status, 200);
  const { mediaId, uploadUrl } = await res.json();
  const driveId = uploadUrl.split("/").pop();
  const put = await disk.receive(driveId, new Request(uploadUrl, { method: "PUT", body: bytes }));
  await put.body?.cancel();
  const fin = await call(media, who.token, "/media/finalize", { mediaId, driveFileId: driveId });
  assertEquals(fin.status, 200);
  await fin.body?.cancel();
  return driveId as string;
}

Deno.test("account: conductor refused, Drive failure keeps the account, singer deleted with files", async () => {
  const take = await upload(sop, "take");
  const note = await upload(lider, "voice_note", { part: "soprano" });

  const anon = await account(new Request("http://local/account/delete", { method: "POST" }));
  assertEquals(anon.status, 401);
  await anon.body?.cancel();

  const conductor = await call(account, sef.token, "/account/delete");
  assertEquals([conductor.status, await conductor.json()], [409, { error: "conducts a choir" }]);

  driveDown = true;
  const down = await call(account, sop.token, "/account/delete");
  assertEquals(down.status, 502);
  await down.body?.cancel();
  driveDown = false;
  assert((await admin.auth.admin.getUserById(sop.id)).data.user, "account kept when Drive fails");
  assert(await disk.getFile(take), "file kept too");

  const ok = await call(account, sop.token, "/account/delete");
  assertEquals([ok.status, await ok.json()], [200, { deleted: true }]);
  assertEquals((await admin.auth.admin.getUserById(sop.id)).data.user, null);
  assertEquals(await disk.getFile(take), null, "their take left Drive");
  assert(await disk.getFile(note), "the leader's note stays");
  const { count } = await admin.from("members").select("*", { count: "exact", head: true })
    .eq("user_id", sop.id);
  assertEquals(count, 0);

  // A second call with the old token finds nobody.
  const again = await call(account, sop.token, "/account/delete");
  assert([401, 500].includes(again.status));
  await again.body?.cancel();

  // The conductor can go after deleting the choir.
  await rpc(sef.client, "delete_choir", { c: choirId });
  const sefOk = await call(account, sef.token, "/account/delete");
  assertEquals(sefOk.status, 200);
  await sefOk.body?.cancel();
  await admin.auth.admin.deleteUser(lider.id);
});

Deno.test({
  name: "account cleanup",
  fn: async () => {
    await Deno.remove(dir, { recursive: true });
  },
  sanitizeResources: false,
});
