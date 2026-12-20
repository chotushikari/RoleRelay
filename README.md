![RoleRelay — From inbox to shortlist](./rolerelay-cover.png)

# RoleRelay

**An AI recruiting agent that turns a batch of résumés into a shortlist a recruiter can explain.**

[SuperKreatives Buildathon 2026](https://unstop.com/hackathons/superkreatives-buildathon-superkreatives-1867890) · [Piyush Takrani](https://github.com/chotushikari)

> **Project status — MVP specification.** This repository currently contains the product plan. The application, hosted demo and walkthrough are pending implementation and verification.

[Product](#the-five-screens) · [Connectors](#connectors) · [Pipeline](#application-progress) · [Screening](#how-screening-works) · [Architecture](#planned-architecture) · [Release checklist](#release-checklist)

## Why RoleRelay?

A recruiter needs to know who merits a first conversation, what supports that recommendation and what to ask next. **Role** is the agreed hiring brief. **Relay** is the handoff from the agent, which gathers evidence, to the recruiter, who owns the decision.

Imagine a backend role that asks for Kafka. One applicant lists Kafka under skills. Another describes running RabbitMQ in production. RoleRelay should show the distinction, ask whether comparable messaging experience counts and let the recruiter preview the impact of changing that requirement.

## The five screens

![Concept for the Backend Engineer pipeline with applicants grouped by hiring stage](./rolerelay-pipeline.png)

*Design concept with fictional applicants. The board and the profile will share the same application record.*

| Screen | Recruiter action | What the agent prepares |
| --- | --- | --- |
| **1 · Overview** | Open the role that needs attention | Application counts, pending reviews, oldest waiting application and a brief on recurring gaps |
| **2 · Create role** | Paste a JD, resolve ambiguities and approve required and preferred criteria | An editable job post, a short social version and recommended platforms with reasons |
| **3 · Job workspace** | Drop a batch of PDF or DOCX files, share an application link or forward résumés | A deduplicated review queue with source, processing status and evidence for each recommendation |
| **4 · Pipeline** | Switch between list and board, filter by stage and move an application | Current counts, time in stage and the next available action |
| **5 · Candidate review** | Check quotes, compare two applications, record a decision and move to the next stage | Résumé excerpts, gaps to verify, targeted interview questions and a progress tracker |

## Connectors

Choose a role, select its application sources and test the connection. The goal is to let a recruiter close the dashboard and return to a review queue that includes new arrivals.

| Source | One-time setup | How new applications arrive |
| --- | --- | --- |
| Gmail | Authorize Google access, choose a label and map it to a vacancy | A scheduled sync checks matching messages for PDF and DOCX attachments |
| Existing careers site | Configure a server-side webhook with a scoped token | The site submits the document, job ID, source and external application ID |
| Embedded form | Paste the hosted form into a careers page or share its link | Each submission is already associated with a role |
| Batch upload | Select a role and drop files | The same pipeline handles each file independently |

Each connector should show **last successful sync**, **new applications**, **failures** and **next action**. Controls include Test, Sync now, Pause and Disconnect. The first sync defaults to new messages only. Importing older messages requires an explicit date range.

### Gmail sync

```mermaid
sequenceDiagram
    participant R as Recruiter
    participant A as RoleRelay
    participant G as Gmail
    participant Q as Intake queue
    R->>A: Connect account and choose role
    A->>G: Request read-only OAuth access
    G-->>A: Authorized connection
    R->>A: Confirm label and start sync
    loop Every minute while enabled
        A->>G: Check matching messages since last sync
        G-->>A: Matching message IDs
        opt New supported attachment
            A->>G: Fetch attachment
            G-->>A: File and source ID
            A->>Q: Save once per role
        end
    end
    R->>A: Open updated review queue
```

The label is an application filter. Google grants broader read access to the mailbox. The planned demo uses an authorized test account and synthetic messages. No send permission is needed. Store refresh tokens encrypted, stop polling on disconnect and surface expired access as **Reconnect**.

### Website integration

Use a hosted form when the site has no backend. For a custom form, the proposed server endpoint is `POST /api/connectors/applications` with a bearer token and a multipart body containing `jobId`, `externalId`, `source`, `name`, `email` and `resume`. Keep the token off the public page. Validate the token's workspace and role before accepting a file.

## Application progress

Each application belongs to one role. A person applying to two jobs can be interviewing for one while still in screening for the other.

```mermaid
flowchart TD
    A[Applied] --> B[Screening]
    B --> C[Shortlisted]
    C --> D[Interview]
    D --> E[Offer]
    E --> F[Hired]
```

**Shortlisted** means selected for the next conversation. **Hired** means the offer was accepted and the recruiter confirmed the outcome. Rejected and Withdrawn are separate outcomes available from any active stage.

The candidate header shows completed steps, the current stage, time spent there and the next action. Moving a card or using the stage menu updates the same application record. The profile, board and dashboard must agree after refresh. Each change records the previous stage, new stage, actor, time and optional note.

Processing has its own badge — Queued, Analyzing, Ready or Needs attention. An unreadable file stays visible for manual review. Completing an AI evaluation never silently advances, rejects or contacts a person.

## How screening works

1. **Agree on the role.** Extract job-related requirements. Ask about conflicting or vague requirements before the recruiter confirms a versioned rubric.
2. **Collect applications.** Batch upload is the primary path. A public application form and a role-specific inbound email address feed the same queue. Check source IDs and document hashes within each role to avoid processing a retry twice.
3. **Find evidence.** Treat document text as untrusted data. Extract a quote and source location for each supported claim. Verify quotes against the parsed document and flag mismatches.
4. **Explain the suggested shortlist.** Show demonstrated requirements, partial matches and unanswered questions. Keep missing evidence distinct from lack of ability. Compare candidates against the same rubric and explain the trade-off in plain language.
5. **Review and decide.** Preview how an approved change in priorities affects the suggested list. Preserve previous decisions and require recruiter confirmation before moving an application.

### Example review · synthetic data

| Requirement | Finding | Evidence or next question |
| --- | --- | --- |
| Python API development | Demonstrated | “Built two FastAPI services for order tracking.” |
| Kafka operations | Related experience | “Operated RabbitMQ queues and monitored dead letters.” Ask about Kafka consumer groups. |
| Kubernetes | Unverified | No supporting passage found. Ask which deployment environments the applicant managed. |

**Suggested next step.** Review for a first interview if equivalent queueing systems are acceptable. If operating Kafka is essential on day one, verify that experience first.

## Publishing and intake

The post should include responsibilities, qualifications, location, employment type and how to apply. Missing details stay editable. Channel recommendations should explain audience fit and trade-offs for the role, geography and seniority. Publishing to paid boards is outside the MVP.

Gmail is the primary email integration. A dedicated forwarding address through Resend and a Google Drive folder watcher are later extensions. The batch uploader should work without connecting any mailbox.

## Planned architecture

```mermaid
flowchart TD
    G[Gmail sync] --> I[Validate intake]
    W[Website webhook] --> I
    F[Hosted form] --> I
    B[Batch upload] --> I
    I --> D{Already received for this role?}
    D -->|Yes| K[Link existing record]
    D -->|No| P[Parse document]
    P -->|Unreadable| M[Manual review]
    P -->|Readable| A[Extract evidence]
    J[Approved role criteria] --> A
    A --> V[Verify quotes and compare]
    V --> S[(Supabase)]
    M --> S
    S --> Q[Review queue]
    Q --> H[Recruiter decision]
    H --> T[Update stage and history]
```

| Layer | Choice | Responsibility |
| --- | --- | --- |
| Web application | Next.js, TypeScript, Tailwind CSS, shadcn/ui | Role editor, review table, pipeline and candidate profile |
| Server | Next.js Route Handlers on Vercel | Validate inputs, enforce workspace access and orchestrate analysis |
| Documents | PDF.js and Mammoth | Extract text from digital PDFs and DOCX files, report extraction failures |
| AI | Groq with Zod validation | Produce structured role criteria, evidence and explanations |
| Persistence | Supabase Postgres and private Storage | Keep roles, applications, evidence, stage changes and documents together |
| Scheduled intake | Supabase Cron and Gmail API | Check enabled connections even when the dashboard is closed |
| Website intake | Authenticated webhook and embeddable form | Accept applications from existing careers sites |

### AI provider settings

The public demo will use a server-managed Groq key with request limits. Judges should be able to evaluate sample applications without signing in to Google or providing credentials. Personal workspaces will support an optional provider key, with Gemini as a second provider. Test the key before activation, encrypt it at rest and show only a masked identifier. Never share a personal mailbox or its candidates with the demo workspace.

```mermaid
flowchart LR
    A[Analysis request] --> B{Workspace}
    B -->|Demo| C[Rate-limited server key]
    B -->|Personal| D[Configured provider key]
    C --> E[Groq]
    D --> E
    D --> F[Gemini]
    E --> H[Validate response]
    F --> H
```

Keep model, storage and webhook credentials on the server. Use synthetic résumés in the public demo, isolate sessions and limit upload size and request volume. Exclude personal identifiers from evaluation inputs where possible. Reviewers should be able to inspect the original evidence and correct a mistaken conclusion.

## Release checklist

- [ ] Turn a rough JD into a publishable post and explain the recommended channels.
- [ ] Process a mixed batch, including a duplicate and an unreadable file, without losing the remaining applications.
- [ ] Show the evidence behind each suggested pick and compare two applicants side by side.
- [ ] Move an application from Screening to Shortlisted and confirm all five views remain consistent after reload.
- [ ] Email a synthetic résumé with the dashboard closed. Reopen it and verify that a repeat sync creates no duplicate.
- [ ] Submit a website application twice with one external ID and confirm that the queue contains a single record.
- [ ] Pause Gmail, check that ingestion stops and verify that a judge cannot see personal workspace data.
- [ ] Test the hosted demo in a fresh browser with no API setup required from judges.
- [ ] Publish verified setup instructions, the live URL and a 1–2 minute walkthrough.

## Design references

[Harly](https://docs.harly.dev/introduction) informed the per-application stage tracker and shared list and board views. [Applisights](https://applisights.com/) informed the screening and funnel workflow. The implementation will use original application code and interface assets under the buildathon rules.
