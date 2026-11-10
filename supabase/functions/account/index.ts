import { createAccountHandler } from "../_shared/account_core.ts";
import { admin, anonKey, driveFor, supabaseUrl } from "../_shared/env.ts";

Deno.serve(createAccountHandler({ supabaseUrl, anonKey, admin, driveFor }));
