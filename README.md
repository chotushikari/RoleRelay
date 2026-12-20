# RoleRelay

**An AI recruiting agent that turns a batch of résumés into a shortlist a recruiter can explain.**

[SuperKreatives Buildathon 2026](https://unstop.com/hackathons/superkreatives-buildathon-superkreatives-1867890) · [Piyush Takrani](https://github.com/chotushikari)

> **Project status — MVP specification.** This repository currently contains the product plan. The application, hosted demo and walkthrough are pending implementation and verification.

## Why RoleRelay?

A recruiter needs to know who merits a first conversation, what supports that recommendation and what to ask next. **Role** is the agreed hiring brief. **Relay** is the handoff from the agent, which gathers evidence, to the recruiter, who owns the decision.

Imagine a backend role that asks for Kafka. One applicant lists Kafka under skills. Another describes running RabbitMQ in production. RoleRelay should show the distinction, ask whether comparable messaging experience counts and let the recruiter preview the impact of changing that requirement.

## The five screens

| Screen | Recruiter action | What the agent prepares |
| --- | --- | --- |
| **1 · Overview** | Open the role that needs attention | Application counts, pending reviews, oldest waiting application and a brief on recurring gaps |
| **2 · Create role** | Paste a JD, resolve ambiguities and approve required and preferred criteria | An editable job post, a short social version and recommended platforms with reasons |
| **3 · Job workspace** | Drop a batch of PDF or DOCX files, share an application link or forward résumés | A deduplicated review queue with source, processing status and evidence for each recommendation |
| **4 · Pipeline** | Switch between list and board, filter by stage and move an application | Current counts, time in stage and the next available action |
| **5 · Candidate review** | Check quotes, compare two applications, record a decision and move to the next stage | Résumé excerpts, gaps to verify, targeted interview questions and a progress tracker |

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

For email intake, a recruiter forwards attachments to a role-specific address on a Resend-managed domain. A signed webhook identifies the message, then the server retrieves attachments and routes them to the role. This design requires no access to a personal Gmail inbox. Batch upload remains available independently.

## Planned architecture

| Layer | Choice | Responsibility |
| --- | --- | --- |
| Web application | Next.js, TypeScript, Tailwind CSS, shadcn/ui | Role editor, review table, pipeline and candidate profile |
| Server | Next.js Route Handlers on Vercel | Validate inputs, enforce workspace access and orchestrate analysis |
| Documents | PDF.js and Mammoth | Extract text from digital PDFs and DOCX files, report extraction failures |
| AI | Groq with Zod validation | Produce structured role criteria, evidence and explanations |
| Persistence | Supabase Postgres and private Storage | Keep roles, applications, evidence, stage changes and documents together |
| Inbound email | Resend | Receive forwarded applications and notify the intake endpoint |

Keep model, storage and webhook credentials on the server. Use synthetic résumés in the public demo, isolate sessions and limit upload size and request volume. Exclude personal identifiers from evaluation inputs where possible. Reviewers should be able to inspect the original evidence and correct a mistaken conclusion.

## Release checklist

- [ ] Turn a rough JD into a publishable post and explain the recommended channels.
- [ ] Process a mixed batch, including a duplicate and an unreadable file, without losing the remaining applications.
- [ ] Show the evidence behind each suggested pick and compare two applicants side by side.
- [ ] Move an application from Screening to Shortlisted and confirm all five views remain consistent after reload.
- [ ] Verify that a forwarded résumé reaches the correct role exactly once and that a public application appears in the same queue.
- [ ] Test the hosted demo in a fresh browser with no API setup required from judges.
- [ ] Publish verified setup instructions, the live URL and a 1–2 minute walkthrough.

## Design references

[Harly](https://docs.harly.dev/introduction) informed the per-application stage tracker and shared list and board views. [Applisights](https://applisights.com/) informed the screening and funnel workflow. The implementation will use original application code and interface assets under the buildathon rules.
