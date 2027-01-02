# Orbitask Supabase Keep-Alive

This scheduled GitHub Actions workflow calls a protected Supabase Edge Function three times per day. The function runs a minimal read against the existing `public.tasks` table and returns no user data.

> This is an activity check, not a contractual guarantee against Supabase Free project pausing. Supabase decides whether activity is sufficient, and scheduled GitHub Actions runs can be delayed. Check the project dashboard and warning emails.

## One-time setup

1. Generate a random token locally, for example:
   `openssl rand -hex 32`
2. In Supabase Dashboard, open **Project Settings → Edge Functions → Secrets** (or the Edge Function secrets page) and add:
   - Name: `ORBITASK_KEEPALIVE_TOKEN`
   - Value: the generated token
3. In GitHub, open **Settings → Secrets and variables → Actions → New repository secret**:
   - Name: `ORBITASK_KEEPALIVE_TOKEN`
   - Value: the exact same token
4. Deploy the function from the repository:
   `supabase functions deploy orbitask-keepalive --no-verify-jwt --project-ref sscfamlzjxyusvybajrt`
5. In GitHub, open **Actions → Orbitask Supabase Keep-Alive → Run workflow** and run it manually once.
6. Confirm the workflow succeeds and the function returns HTTP 200.

Keep the token private. Do not commit it, paste it into issues, or include it in logs. The function uses Supabase's server-side `SUPABASE_SERVICE_ROLE_KEY` environment variable; that key is never sent to GitHub or exposed to the client.

## Schedule

The workflow runs at 02:17, 10:17, and 18:17 UTC daily (8:17 p.m., 4:17 a.m., and 12:17 p.m. Central Mexico time during UTC−6). GitHub may delay scheduled runs, especially during high load.

If the function returns 401, verify the same token is configured in both Supabase and GitHub. If it returns 503, inspect the Edge Function logs and database status.
