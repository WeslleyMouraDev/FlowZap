<!-- BEGIN:nextjs-agent-rules -->
# This is NOT the Next.js you know

This version has breaking changes - APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` before writing any code. Heed deprecation notices.
<!-- END:nextjs-agent-rules -->

# Agent Operating Notes

This repository is being transformed from the original WACRM template into FlowZap, a SaaS CRM for WhatsApp with multi-company accounts, multiple WhatsApp sessions per account, Evolution API V2 support, and a future super admin panel.

## Required Memory Files

Before planning or implementing architecture changes, read these files:

- `docs/AI_CONTEXT.md` - current architecture context and known constraints.
- `docs/PROJECT_MAP.md` - modules, routes, tables, integrations, and risk areas.
- `docs/AI_TASKS.md` - safe task backlog and recommended implementation phases.
- `docs/DECISIONS.md` - accepted product and architecture decisions.
- `docs/superpowers/specs/2026-07-02-wacrm-saas-multi-sessao-design.md` - approved SaaS transformation design.

Graphify outputs are available in `graphify-out/`:

- `graphify-out/GRAPH_REPORT.md`
- `graphify-out/graph.json`
- `graphify-out/graph.html`

When using Graphify-derived knowledge, mark it as `[Graphify]`. When a fact is verified directly in code or migrations, mark it as `[Code]`. When a fact still needs direct verification, mark it as `[Needs confirmation]`.

## Hard Rules

- Do not alter product functionality unless the user explicitly asks for implementation.
- Do not refactor code during documentation or planning tasks.
- Do not assume the current Next.js APIs from model memory. Read the local Next.js docs under `node_modules/next/dist/docs/` before code changes.
- Keep new work modular: prefer small files with one clear responsibility, explicit interfaces, and narrow imports.
- Split large features into focused domain modules so future agents can reason with less context and spend fewer tokens.
- Avoid giant route handlers, giant React components, and cross-domain utility dumping. When a file starts mixing concerns, introduce a local helper module near the feature.
- Prefer incremental, testable slices over broad rewrites. Each slice should be understandable without reloading the whole project.
- Keep account tenancy and RLS safety central in every implementation plan.
- Treat `account_id` as the tenant boundary and future `whatsapp_session_id` as the operational boundary inside an account.
- Preserve the current single WhatsApp config behavior until a migration plan creates a default session for existing data.
- Do not remove Meta Cloud API support when adding Evolution API V2. The approved direction is multi-provider.

## Current Git Remote

The local directory is initialized as a Git repository on branch `main` with:

```text
origin https://github.com/WeslleyMouraDev/FlowZap.git
```

Do not push unless the user explicitly asks.

## Local Run Helper

Use `iniciar-local.bat` to run the current project locally. It checks Node.js, creates `.env.local` from `.env.local.example` when missing, installs dependencies if needed, and starts `npm run dev`.
