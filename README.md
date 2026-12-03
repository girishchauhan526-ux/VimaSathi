# VimaSathi Online

Modern Gujarati-first insurance policy CRM starter for VimaSathi.

## What works in this build
- Responsive Gujarati/English dashboard.
- Demo preview data so the interface can be explored immediately.
- Policy creation, search, list, deletion, renewal countdowns.
- WhatsApp click-to-chat message creation (manual send).
- Customer grouping and CSV export.
- Supabase email/password sign-in and online policy CRUD when environment variables and SQL are configured.
- RLS schema and private PDF bucket policies included.

## Important status / not yet production-enabled
This is a working starter, not a deployed production service. Bulk ZIP/PDF cloud upload, OCR/AI extraction, automatic WhatsApp/email delivery, scheduled jobs, audit trails, backup restore and OD/TP-specific editing still need backend implementation and provider configuration. The upload screen intentionally does not pretend to store files. Automatic reminders are not sent by this frontend.

## Run locally
1. Install Node.js 20+.
2. Copy `.env.example` to `.env` and fill in your Supabase Project URL and anon/public key.
3. `npm install`
4. `npm run dev`

Without Supabase environment variables, the app opens in demo preview mode. Demo records are temporary and are not cloud-synced.

## Supabase setup
1. Create a Supabase project.
2. In SQL Editor, run `supabase/migrations/0001_init.sql`.
3. Create the first admin user from Supabase Dashboard > Authentication > Users (do not enable public sign-up).
4. Set that user's profile row:
   `insert into public.profiles(id, full_name, role) values ('AUTH_USER_UUID','Girish Chauhan','admin');`
5. Add project URL and anon key to `.env`.
6. Deploy on Netlify, Vercel, or another static host with the same environment variables.

Never put Supabase service-role keys, Anthropic/OpenAI keys, WhatsApp tokens, or SMTP passwords in frontend environment variables. Use server-side Edge Functions and secrets for those.

## Production integrations still required
- AI PDF extraction/OCR: server-side Edge Function + provider secret + document parsing/OCR, confidence scoring and review-before-save.
- ZIP batch upload: safe archive extraction, file size/type limits, duplicate handling, per-file result summary.
- Automated reminders: scheduled Edge Function/cron in Asia/Kolkata; deduplication by policy/date/channel; logs and retry handling.
- WhatsApp automation: Meta WhatsApp Business Cloud API, approved templates, opt-in and secure server-side token.
- Email: transactional email provider and secure server-side credentials.
- Customer master relation, full edit flows, role permissions and audit log.
- Backup/restore with validation and export controls.

## Privacy
Policy PDFs should remain in the private `policy-documents` bucket. Never use public object URLs for customer documents. Follow applicable privacy and insurance-document handling requirements and upload documents only with customer authorization.
