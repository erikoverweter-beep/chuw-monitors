# chuw-monitors

Daily production monitors for Chuw. They live in this public repo because
GitHub runs standard runners in public repos for free, so a GitHub Actions
budget stop on the private app repo cannot silence them.

- `canary.yml` (06:00 UTC): the site and three edge functions answer, plus one
  signed-in scan as the owner test account (never a guest).
- `daily-watch.yml` (06:20 UTC): Supabase Free plan limits and the production
  watch (cron job failures, sends, cron drift, AI credit).

The check code stays in the private app repo (`main` branch) and is fetched at
run time. Logs here show only OK or FAIL; details go to a labelled issue in
the private repo. Runs never write artifacts.

Secrets (Settings, Secrets and variables, Actions):

| Secret | What |
| --- | --- |
| `CHUW_SCAN_TOKEN` | Fine-grained token, only the app repo: Contents read, Issues read and write |
| `SUPABASE_ACCESS_TOKEN` | Supabase management token, as in the app repo |
| `SUPABASE_PROJECT_REF` | Production project ref |
| `SUPABASE_STAGING_PROJECT_REF` | Staging project ref |
| `SUPABASE_PUBLISHABLE_KEY` | Production publishable (anon) key |
| `CANARY_EMAIL`, `CANARY_PASSWORD` | Owner test account for the signed-in scan |
| `OPENROUTER_CREDITS_KEY` | OpenRouter key for the credit check |

Only scheduled and manual runs exist: no pull request triggers, so nobody else
can run code here with these secrets.
