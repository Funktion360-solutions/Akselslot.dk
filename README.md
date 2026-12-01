# akselslot.dk — version 3.2
Next.js App Router, React, TypeScript. `npm install`, `npm run dev`, `npm run build`.
Original photo unchanged. CV at /engagement includes responsive timeline and print stylesheet.
## CMS
The akselslot schema is installed in the existing Funktion360 Supabase project. `supabase/setup.sql` documents the applied migration; do not rerun it. Add akselslot to the existing Data API exposed schemas (preserve other schemas). Assign akselslot_admin=true in app_metadata for the verified editor account only; do not change shared Auth settings. Configure public URL and publishable key from .env.example in Vercel, then redeploy and test. No service role key needed. The static article remains until connection is configured. No media library, newsletter, Metricool or analytics yet. SEO indexing disabled pending launch.
