import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "content-type, x-orbitask-keepalive-token",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (request.method !== "POST") {
    return Response.json(
      { ok: false, error: "method_not_allowed" },
      { status: 405, headers: corsHeaders },
    );
  }

  const expectedToken = Deno.env.get("ORBITASK_KEEPALIVE_TOKEN");
  const providedToken = request.headers.get("x-orbitask-keepalive-token");

  if (!expectedToken || !providedToken || providedToken !== expectedToken) {
    return Response.json(
      { ok: false, error: "unauthorized" },
      { status: 401, headers: corsHeaders },
    );
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

  if (!supabaseUrl || !serviceRoleKey) {
    return Response.json(
      { ok: false, error: "server_configuration_error" },
      { status: 500, headers: corsHeaders },
    );
  }

  const supabase = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });

  // A minimal real query against an existing Orbitask table. No user data is returned.
  const { error } = await supabase.from("tasks").select("id").limit(1);

  if (error) {
    console.error("Keep-alive database check failed:", error.message);
    return Response.json(
      { ok: false, error: "database_check_failed" },
      { status: 503, headers: corsHeaders },
    );
  }

  return Response.json(
    { ok: true, service: "orbitask", check: "database" },
    { headers: corsHeaders },
  );
});
