# AI Context

Last updated: 2026-07-02.

This file converts the Graphify analysis and direct code inspection into reusable context for future development tasks.

Legend:

- `[Graphify]` came from `graphify-out/GRAPH_REPORT.md`, `graphify-out/graph.json`, or the Graphify run summary.
- `[Code]` was confirmed directly in files, routes, migrations, or package metadata.
- `[User decision]` was approved in conversation with the project owner.
- `[Needs confirmation]` should be checked in code again before implementation.

## Project Identity

[Code] The upstream template is `wacrm`, a self-hostable WhatsApp CRM built with Next.js, Supabase, shared inbox, contacts, pipelines, broadcasts, automations, flows, public API, and AI assistant features.

[User decision] This fork is being transformed into FlowZap, a SaaS version with:

- Multiple users per account/company.
- Multiple WhatsApp sessions per account/company.
- One connected WhatsApp per session.
- Session-owned contacts, conversations, messages, dashboard, automations, and CRM.
- Shared flow blueprints at account level, activated per session.
- Evolution API V2 and Meta Cloud API as selectable providers per session.
- Super admin panel with manual management and audited impersonation.
- Starter plan prepared from V1: 1 user, 3 WhatsApp sessions, unlimited messages.

## Graphify Snapshot

[Graphify] Existing analysis lives in `graphify-out/`.

[Graphify] Corpus summary:

- 380 supported files.
- About 255,144 words.
- 1811 graph nodes.
- 5242 graph edges.
- 74 communities.
- Token cost was 0 input and 0 output because the saved graph is structural/AST-heavy.

[Graphify] Most connected nodes:

- `cn()` - shared UI class helper, very high fan-out.
- `useAuth()` - central client auth/account hook.
- `createClient()` - Supabase client creation appears in multiple contexts.
- `Button()` - high-usage UI primitive.
- `checkRateLimit()` and `rateLimitResponse()` - API safety utilities.
- `toErrorResponse()` - auth/API error response utility.
- `decrypt()` - credentials/secrets decryption path.
- `requireApiKey()` - public API auth path.

[Graphify] Caution: Graphify found many isolated nodes and low-cohesion communities. Treat the graph as a navigation aid, not as complete semantic documentation.

## Stack

[Code] Core stack:

- Next.js 16.2.6, App Router.
- React 19.2.4.
- TypeScript 6.
- Tailwind CSS 4.
- Supabase Auth, Postgres, RLS, Storage, Realtime.
- WhatsApp Meta Cloud API v21.0.
- Vitest for tests.
- ESLint and Prettier.
- shadcn-style UI components, Base UI, lucide-react, Recharts.
- `@xyflow/react` and `@dagrejs/dagre` for flow builder/canvas.

[Code] Runtime requirement: Node.js >= 20.

## Current Architecture

[Code] App Router routes live under `src/app`.

[Code] Dashboard routes live under `src/app/(dashboard)`:

- `dashboard`
- `inbox`
- `contacts`
- `pipelines`
- `broadcasts`
- `automations`
- `flows`
- `settings`
- `agents`
- `notifications`

[Code] Server routes live under `src/app/api`:

- Account/members/invitations/API keys.
- AI config, draft, playground, knowledge.
- Automations and cron/engine entrypoints.
- Flows and cron/templates/runs.
- Public API v1.
- WhatsApp config, send, broadcast, media, reactions, templates, webhook.

[Code] Shared logic lives under `src/lib` by domain:

- `auth`
- `supabase`
- `whatsapp`
- `automations`
- `flows`
- `webhooks`
- `api/v1`
- `contacts`
- `dashboard`
- `ai`
- `storage`

[Code] UI components live under `src/components` by domain.

## Auth And Accounts

[Code] Supabase Auth is used with server cookies through `@supabase/ssr`.

[Code] `src/middleware.ts` refreshes auth cookies, protects dashboard routes, redirects logged-out users, and leaves WhatsApp webhooks unauthenticated for provider delivery.

[Code] Client auth/account context is centralized in `src/hooks/use-auth.tsx`.

[Code] Server account resolution is centralized in `src/lib/auth/account.ts`.

[Code] Role helpers are centralized in `src/lib/auth/roles.ts`.

[Code] Public API key auth is centralized in `src/lib/auth/api-context.ts` and uses `api_keys`.

[Code] Current membership model is profile-based:

```text
profiles.user_id
profiles.account_id
profiles.account_role
```

[Code] There is no separate memberships table today.

## Supabase And RLS

[Code] Initial schema starts in `supabase/migrations/001_initial_schema.sql`.

[Code] Account sharing and account-based RLS were introduced in `supabase/migrations/017_account_sharing.sql`.

[Code] Central RLS helper:

```text
is_account_member(account_id, min_role)
```

[Code] Current account roles:

- `owner`
- `admin`
- `agent`
- `viewer`

[Code] Role pattern:

- Viewer can generally read account-scoped data.
- Agent can operate contacts, conversations, messages, deals, broadcasts, automations, and flows.
- Admin can manage settings-class resources such as tags, custom fields, WhatsApp config, templates, pipelines, API keys, webhooks, and AI config.
- Owner-only operations are handled through server logic/RPCs for ownership transfer and account/member critical actions.

## WhatsApp Integration Today

[Code] Current provider is Meta Cloud API.

[Code] Main file:

```text
src/lib/whatsapp/meta-api.ts
```

[Code] API version:

```text
v21.0
```

[Code] Current config table:

```text
whatsapp_config
```

[Code] `whatsapp_config` is one row per account because migration 017 adds `UNIQUE(account_id)`.

[Code] `phone_number_id` is also unique through migration 013.

[Code] Tokens and verify secrets are encrypted/decrypted through `src/lib/whatsapp/encryption.ts`.

[Needs confirmation] Before implementation, inspect every `.single()` / `.maybeSingle()` against `whatsapp_config`, because those call sites assume a single WhatsApp configuration per account.

## Webhooks

[Code] Inbound Meta webhook:

```text
src/app/api/whatsapp/webhook/route.ts
```

[Code] It handles:

- GET challenge verification.
- POST signature verification using `META_APP_SECRET`.
- Message status updates.
- Inbound messages.
- Contact/conversation/message creation.
- Reactions.
- Template lifecycle updates.
- Flow dispatch.
- Automation dispatch.
- AI auto-reply.
- Public webhook dispatch.

[Code] Public outbound webhooks:

```text
src/app/api/v1/webhooks
src/lib/webhooks
supabase/migrations/028_webhook_endpoints.sql
```

[Code] Delivery includes signing, SSRF protection, failure tracking, and endpoint disabling after repeated failures.

## SaaS Direction

[User decision] Migration approach is incremental with compatibility.

[User decision] Future target:

```text
accounts
  -> users/profiles
  -> account_subscriptions
  -> whatsapp_sessions
       -> contacts
       -> conversations
       -> messages
       -> pipelines/deals
       -> broadcasts
       -> automations
       -> dashboard metrics
  -> flow_blueprints
       -> session_flow_bindings
```

[User decision] Users in an account can see all sessions in V1. No per-session membership table in the first version.

[User decision] Contacts are separated by session. Same phone in two sessions means two independent contacts.

[User decision] Provider is chosen when creating a session and should not be changed after history exists.

## Key Risks For Future Agents

[Code] Current app assumes one WhatsApp config per account in many places.

[Code] Contact dedupe is currently account-scoped through `(account_id, phone_normalized)`. SaaS target needs session-scoped dedupe.

[Code] Automations and flows currently query by `account_id`, not session.

[Code] Dashboard/inbox/CRM queries are account-oriented and need session filters.

[Code] Public API uses service role after API key auth, so every query must keep explicit account scoping.

[Graphify] `cn()`, `useAuth()`, `createClient()`, `decrypt()`, and `requireApiKey()` are high-connectivity nodes. Changes near them have broad blast radius.

[Needs confirmation] Before implementing Evolution API V2, confirm the exact Evolution endpoints, auth headers, webhook payloads, and QR/status workflow against the deployed Evolution API version being used.
