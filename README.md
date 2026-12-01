# akselslot.dk — version 3.2
Next.js App Router, React, TypeScript. `npm install`, `npm run dev`, `npm run build`.
Original photo unchanged. CV at /engagement includes responsive timeline and print stylesheet.
## CMS
The akselslot schema is installed in the existing Funktion360 Supabase project. `supabase/setup.sql` documents the applied migration; do not rerun it. Add akselslot to the existing Data API exposed schemas (preserve other schemas). Assign akselslot_admin=true in app_metadata for the verified editor account only; do not change shared Auth settings. Configure public URL and publishable key from .env.example in Vercel, then redeploy and test. No service role key needed. The static article remains until connection is configured. No media library, newsletter, Metricool or analytics yet. SEO indexing disabled pending launch.

## CMS activation
The editor authorization has been added to the existing verified website account. Keep NEXT_PUBLIC_CMS_ENABLED=false until akselslot has been added to the existing exposed schemas in Data API settings and REST access has been tested. Then set true and redeploy. Admin logout is scoped to the current session to avoid signing out shared-project users elsewhere. Calendar, search and word counts are implemented. No global authentication settings were changed.

## Redaktion 5.0
Private idea and knowledge library items use akselslot.workspace_items. CV entries use akselslot.cv_entries and the public CV reads visible entries live. Migration documented in supabase/workspace.sql (already applied). Admin permissions remain based on app_metadata. New CV entries are hidden by default. No external publication, media uploads, analytics or mailing lists enabled.
