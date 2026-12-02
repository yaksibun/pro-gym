// Pro Gym — staff accounts (Supabase Edge Function).
//
// Creating a login needs the service role, which must never be in the app,
// so the super admin's app calls this function. Every request is checked:
// the caller's session must belong to the super admin.
//
//   POST { action: "create", email, password, full_name, permissions[] }
//   POST { action: "set_password", user_id, password }
//   POST { action: "delete", user_id }
//
// Changing names and permissions does not need this: the super admin
// updates public.admins directly (RLS allows it).

import { createClient } from "npm:@supabase/supabase-js@2";

const service = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
  auth: { persistSession: false },
});

const PERMISSIONS = new Set([
  "check_in",
  "kiosk",
  "daily_pass",
  "members_edit",
  "vip_sell",
  "payment_cancel",
  "reports_view",
  "settings_edit",
]);

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function reply(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "content-type": "application/json" } });
}

async function callerIsSuperAdmin(req: Request): Promise<string | null> {
  const token = (req.headers.get("authorization") ?? "").replace(/^Bearer\s+/i, "");
  if (!token) return null;
  const { data, error } = await service.auth.getUser(token);
  if (error || !data.user) return null;
  const { data: admin } = await service.from("admins").select("is_super").eq("user_id", data.user.id).maybeSingle();
  return admin?.is_super ? data.user.id : null;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return reply(405, { error: "method_not_allowed" });

  const callerId = await callerIsSuperAdmin(req);
  if (!callerId) return reply(403, { error: "not_super_admin" });

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return reply(400, { error: "bad_json" });
  }

  try {
    switch (body.action) {
      case "create": {
        const email = String(body.email ?? "").trim().toLowerCase();
        const password = String(body.password ?? "");
        const fullName = String(body.full_name ?? "").trim();
        const permissions = Array.isArray(body.permissions)
          ? (body.permissions as unknown[]).map(String).filter((p) => PERMISSIONS.has(p))
          : [];
        if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) return reply(400, { error: "email_invalid" });
        if (password.length < 6) return reply(400, { error: "password_short" });
        if (!fullName) return reply(400, { error: "name_required" });

        const { data, error } = await service.auth.admin.createUser({ email, password, email_confirm: true });
        if (error || !data.user) {
          const taken = /already|registered|exists/i.test(error?.message ?? "");
          return reply(400, { error: taken ? "email_taken" : "create_failed", details: error?.message });
        }
        const { error: insertError } = await service
          .from("admins")
          .insert({ user_id: data.user.id, full_name: fullName, email, permissions });
        if (insertError) {
          await service.auth.admin.deleteUser(data.user.id);
          return reply(500, { error: "create_failed", details: insertError.message });
        }
        return reply(200, { user_id: data.user.id });
      }

      case "set_password": {
        const userId = String(body.user_id ?? "");
        const password = String(body.password ?? "");
        if (password.length < 6) return reply(400, { error: "password_short" });
        const { error } = await service.auth.admin.updateUserById(userId, { password });
        if (error) return reply(400, { error: "update_failed", details: error.message });
        return reply(200, { ok: true });
      }

      case "delete": {
        const userId = String(body.user_id ?? "");
        if (userId === callerId) return reply(400, { error: "cannot_delete_self" });
        const { data: target } = await service.from("admins").select("is_super").eq("user_id", userId).maybeSingle();
        if (target?.is_super) return reply(400, { error: "cannot_delete_super" });
        const { error } = await service.auth.admin.deleteUser(userId); // admins row goes with it (on delete cascade)
        if (error) return reply(400, { error: "delete_failed", details: error.message });
        return reply(200, { ok: true });
      }

      default:
        return reply(400, { error: "unknown_action" });
    }
  } catch (e) {
    console.error("admin-users", e);
    return reply(500, { error: "server_error" });
  }
});
