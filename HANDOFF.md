# RoleRelay | Engineering handoff

**Read this first.** The original local MVP was built and tested on Windows. A disconnected workstation interrupted publication. Check the actual branch before changing code. If package.json, public/app.js or api/analyze.mjs is missing, recover the existing source before attempting deployment. Never regenerate the project from the mockup.

## Product and submission

Piyush Takrani · SuperKreatives Buildathon 2026 · AI HR recruiter agent. The main task is to screen a batch against a role, explain the strongest matches and give recruiters control of the shortlist. The second task is to draft a job post and recommend distribution channels. Aim for a working hosted demo with no keys needed from judges, an accessible source repository and a 1–2 minute personal walkthrough. Confirm current submission availability on Unstop. Original code is required. Harly and Applisights informed workflow design only.

RoleRelay is the brand. Siftra is the parent folder. The original 64 project files in the extracted RoleRelay folder matched the development checkout byte for byte before the interruption. Installed dependencies, Git metadata and secrets are excluded. A backup called RoleRelay-Source.zip exists in the owner's ChatGPT Library. The ZIP root is the project root. Check for later local edits before restoring anything.

## First session

1. Inspect git status, origin, recent commits and the file tree. Preserve uncommitted changes. The canonical repository is https://github.com/chotushikari/RoleRelay on main.
2. If the source is missing remotely, use the extracted source folder and the companion Connect-RoleRelay.ps1. Inspect the proposed file list before confirming. Do not force push. Verify package.json, package-lock.json, api, public, tests, schema.sql, design and examples on GitHub.
3. Use Node 24 or newer, npm ci, npm test, then npm start. Open http://127.0.0.1:3188. Start.cmd is the Windows launcher. Keep local secrets in ignored .env.local. Read CONNECTORS.md before enabling integrations.
4. Base all status claims on the running app and tests. Parts of README.md describe future plans. Do not claim cloud deployment, live Gmail, model inference or an actual Figma file without verification.

## Implementation map

| Location | What to inspect |
| --- | --- |
| public/index.html, app.js, workflow.js, style.css | Static HTML, CSS and plain browser JavaScript. Script load order matters. Hash routes, local state, screen rendering, uploads, job generation and connector controls. No Next.js build. |
| public/icons.js, inter.woff2 | Bundled Lucide icons and Inter font. Retain both license files. |
| server.mjs | Local HTTP adapter for static files and the same three handlers used on Vercel. |
| api/analyze.mjs | POST role with jd, or screen with text and criteria. Optional Groq JSON output, quote checks and deterministic fallback. Check response mode. |
| api/parse.mjs | Base64 PDF or DOCX requests. Uses unpdf and Mammoth. TXT is read in the browser. Digital text only, about 3 MB per file. |
| api/connect.mjs, schema.sql | Single-owner Gmail OAuth, sync, website webhook and encrypted Supabase intake. See CONNECTORS.md for payloads and provisioning. |
| tests/*.mjs, examples/ | Node tests and synthetic Sam.pdf and Tara.docx. |
| design/UX.md, design/screens/, design/manifest.json | Nine desktop and nine mobile views in PNG and SVG. Local Figma importer, syntax checked only. |

## What works locally

- Overview has 12 fictional applicants, job-specific counts, an evidence gap and a review queue. Jobs and Create role support editable title, criteria and post. Job post shows recommended channels and copy action.
- Applications accepts batches, skips identical text within a role and reports failed filenames. Search and stage filters use the current role. The ordering counts criteria marked Met. Partial and Unverified are distinct. No calibrated probability, hidden rejection threshold or automatic hiring decision.
- Pipeline drag and drop and the profile dropdown share stage state. Applied → Screening → Shortlisted → Interview → Offer → Hired, plus Rejected and Withdrawn. The profile includes source text, evidence, notes, stage history and an interview prompt. Compare shows two applicants against the same requirements.
- Browser localStorage key rr2 holds jobs and application records. The active role uses sessionStorage. The board is local to that browser. Sample applicants labeled Gmail are fixtures, not proof of live ingestion.
- Tests passed for role extraction, screening, mocked model output and connector flows. A browser test imported Sam.pdf and Tara.docx together and confirmed a shortlist move persisted after reload. All 18 screen layouts rendered. Re-run after any changes.

## Deployment order

1. Import the GitHub repository in Vercel with root at the repository top level, framework Other, static output public, no frontend build command and npm ci installation. Use a compatible Node runtime. Keep api at repository root. Do not run the local HTTP server as a production build.
2. First test a preview with synthetic data and no credentials. Check /, /app.js, /workflow.js, /style.css and POST /api/analyze with {"action":"role","jd":"Backend Engineer with Python and Docker"}. Confirm JSON rather than HTML or 404. Test both file types via /api/parse. Check function discovery for .mjs if requests fail. Review build and function logs without logging documents.
3. Configure GROQ_API_KEY server-side and optionally GROQ_MODEL. Redeploy. Verify mode groq for both actions. A successful response with mode local means fallback, including when the provider times out or rejects a request.
4. Use a stable deployment origin for APP_URL. Run schema.sql in an isolated Supabase project. Configure SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, CONNECT_PASSWORD, CONNECT_SECRET (at least 32 random characters), GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET, CONNECT_WEBHOOK_SECRET and CRON_SECRET. Optionally pin CONNECT_WEBHOOK_JOB. Never commit values. Rotate previously exposed credentials before use. Resend is unnecessary for the current implementation.
5. Enable Gmail API and add a test user to the Google OAuth project. Register APP_URL followed by /api/connect as the exact callback. Unlock Connectors in the same browser profile as the job, choose a dedicated label and authorize only a test mailbox. Gmail read-only permission is broader than the label filter. Send a new synthetic attachment, sync twice and verify a single record. Test disconnect and revoke access separately if needed.
6. Use a trusted backend to POST /api/connect?action=webhook with a bearer secret. Repeat the same externalId and check deduplication. Job title must match the local role exactly. Confirm unauthorized list requests fail. Never place webhook credentials in a public form.
7. Supabase Cron can POST /api/connect?action=cron with its own bearer token. Each poll processes up to five messages. Only the latest 100 stored records are listed. Background intake saves extracted text. Screening runs when the unlocked browser fetches matching records, including its minute polling loop. Closed-browser screening is unfinished.

## Priorities and risks

- **First:** verify GitHub contents, deployment and fresh-browser demo. Keep synthetic fallback usable. Add request throttling and model cost limits before exposing a paid key. Do not process real applicant data during judging.
- **Next:** isolate owner and public demo data. Cached connector records can persist beyond cookie expiry. Explicit Lock clears local synced copies. Disconnect does not purge the database. Implement expiry cleanup, retention, secure deletion, upload isolation and access tests.
- **Then:** persist roles and decisions with stable job IDs and queue retries. Move screening into a background worker and guard concurrent sync. Address failure visibility, duplicate content, scanned PDFs, and false positives from the keyword fallback. Quote existence alone does not prove the interpretation.
- **Later:** hosted apply form, editable rubric weighting and what-if comparisons, Gemini or personal provider settings, Drive, export and outreach are roadmap items. Avoid expanding scope until the demo is reliable.

## Demo and acceptance

Show the rough brief becoming an editable posting, import the two synthetic résumés, compare evidence, move one profile to Shortlisted and reload. Show a live connector only after verifying it. Record the deployment URL, commit SHA, test command results, provider mode and remaining blockers in the next handoff. Never record keys, OAuth screens with private information or personal inbox contents.
