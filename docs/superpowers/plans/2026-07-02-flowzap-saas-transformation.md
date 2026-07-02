# FlowZap SaaS Transformation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Transform the current WACRM codebase into FlowZap, a SaaS CRM where each account can manage multiple WhatsApp sessions with session-owned CRM data, Evolution API V2 or Meta Cloud providers, shared flow blueprints, Starter limits, and a super admin control plane.

**Architecture:** Execute this as a sequence of small, reversible phases. Keep `account_id` as the tenant boundary and introduce `whatsapp_session_id` as the operational boundary; preserve current single-config behavior through a default session migration before adding provider and UI changes. Each phase must be implemented through focused modules and small files rather than expanding existing large route handlers.

**Tech Stack:** Next.js 16 App Router, React 19, TypeScript 6, Supabase Auth/Postgres/RLS/Storage/Realtime, Vitest, Tailwind CSS 4, Meta Cloud API, Evolution API V2.

---

## Scope Strategy

This transformation spans database schema, RLS, API routes, provider integration, UI, webhooks, background engines, public API, and super admin. Do not execute it as one giant change.

Use this file as the master implementation plan. For each major phase, create a smaller child plan before implementation if the phase cannot be completed in one focused session.

Child plans should use this naming pattern:

```text
docs/superpowers/plans/2026-07-02-phase-01-saas-foundation.md
docs/superpowers/plans/2026-07-02-phase-02-session-scoped-data.md
docs/superpowers/plans/2026-07-02-phase-03-whatsapp-providers.md
```

## Non-Negotiable Constraints

- Do not remove Meta Cloud API support.
- Do not add per-session user permissions in V1.
- Do not merge contacts across sessions.
- Do not add billing/Stripe in the initial SaaS conversion.
- Keep files small and domain-focused.
- Keep service-role Supabase queries explicitly scoped by `account_id`.
- Keep session-owned queries explicitly scoped by `whatsapp_session_id`.
- Keep existing accounts working through a default session migration.
- Read local Next.js docs under `node_modules/next/dist/docs/` before editing Next.js route or app files.

## Phase Map

1. Baseline and inventory.
2. SaaS foundation schema: plans, subscriptions, sessions, Starter limits.
3. Session-scoped operational data.
4. WhatsApp provider abstraction.
5. Evolution API V2 provider.
6. Session management UI and APIs.
7. Inbox, contacts, CRM, and dashboard by session.
8. Broadcasts, automations, and flows by session.
9. Webhooks multi-provider normalization.
10. Super admin and audit logs.
11. Public API session support.
12. Final verification and documentation update.

## File Structure Target

Create new modules in small folders near their domain:

```text
src/lib/billing/
  limits.ts
  limits.test.ts
  plans.ts

src/lib/whatsapp/sessions/
  current-session.ts
  default-session.ts
  limits.ts
  repository.ts
  types.ts

src/lib/whatsapp/providers/
  types.ts
  registry.ts
  meta-cloud-provider.ts
  evolution-v2-provider.ts
  errors.ts

src/lib/whatsapp/webhooks/
  internal-events.ts
  meta-normalizer.ts
  evolution-normalizer.ts
  dispatch.ts

src/lib/super-admin/
  auth.ts
  audit.ts
  impersonation.ts

src/components/session/
  session-selector.tsx
  session-status-badge.tsx

src/components/settings/whatsapp-sessions/
  create-session-dialog.tsx
  session-card.tsx
  session-list.tsx
  provider-choice.tsx
```

Keep route handlers thin. Route handlers should parse input, call a domain function, and return a response.

## Task 1: Baseline Verification And Inventory

**Files:**

- Read: `docs/AI_CONTEXT.md`
- Read: `docs/PROJECT_MAP.md`
- Read: `docs/DECISIONS.md`
- Read: `docs/superpowers/specs/2026-07-02-wacrm-saas-multi-sessao-design.md`
- Create: `docs/superpowers/audits/2026-07-02-single-session-inventory.md`

- [ ] **Step 1: Confirm dependencies install**

Run:

```powershell
npm install
```

Expected: dependencies install without errors.

- [ ] **Step 2: Run baseline checks**

Run:

```powershell
npm run typecheck
npm test
npm run lint
```

Expected: record pass/fail status in the audit document. If any command fails before implementation, document the existing failure and continue only with user approval.

- [ ] **Step 3: Inventory current single-session assumptions**

Run:

```powershell
rg -n "whatsapp_config|from\\('whatsapp_config'\\)|from\\(\"whatsapp_config\"\\)|meta-api|phone_number_id|waba_id" src supabase docs
```

Write the findings into:

```text
docs/superpowers/audits/2026-07-02-single-session-inventory.md
```

The audit must group findings by:

- database constraints
- route handlers
- dashboard pages/components
- send/broadcast code
- automation/flow engines
- webhook handlers
- public API

- [ ] **Step 4: Commit the audit**

Run:

```powershell
git add docs/superpowers/audits/2026-07-02-single-session-inventory.md
git commit -m "docs: audit single-session assumptions"
```

Expected: one documentation commit.

## Task 2: SaaS Foundation Schema

**Files:**

- Create: `supabase/migrations/031_saas_foundation_sessions.sql`
- Create: `src/lib/billing/plans.ts`
- Create: `src/lib/billing/limits.ts`
- Create: `src/lib/billing/limits.test.ts`
- Create: `src/lib/whatsapp/sessions/types.ts`
- Create: `src/lib/whatsapp/sessions/repository.ts`
- Create: `src/lib/whatsapp/sessions/default-session.ts`
- Modify: `src/types/index.ts`

- [ ] **Step 1: Write tests for Starter limits**

Create `src/lib/billing/limits.test.ts` with tests for:

```text
Starter allows 1 user.
Starter blocks a second user.
Starter allows up to 3 sessions.
Starter blocks the fourth session.
Starter treats null monthly message limit as unlimited.
```

Run:

```powershell
npm test -- src/lib/billing/limits.test.ts
```

Expected: fail because the billing helpers do not exist yet.

- [ ] **Step 2: Implement small billing helpers**

Create:

```text
src/lib/billing/plans.ts
src/lib/billing/limits.ts
```

Required exported concepts:

```ts
export const STARTER_PLAN_CODE = 'starter' as const

export type PlanLimits = {
  code: string
  maxUsers: number
  maxSessions: number
  maxMessagesMonthly: number | null
}

export const STARTER_LIMITS: PlanLimits = {
  code: STARTER_PLAN_CODE,
  maxUsers: 1,
  maxSessions: 3,
  maxMessagesMonthly: null,
}

export function canAddUser(limits: PlanLimits, currentUsers: number): boolean {
  return currentUsers < limits.maxUsers
}

export function canAddSession(limits: PlanLimits, currentSessions: number): boolean {
  return currentSessions < limits.maxSessions
}

export function hasMessageCapacity(limits: PlanLimits, currentMonthlyMessages: number): boolean {
  return limits.maxMessagesMonthly === null || currentMonthlyMessages < limits.maxMessagesMonthly
}
```

Run:

```powershell
npm test -- src/lib/billing/limits.test.ts
```

Expected: pass.

- [ ] **Step 3: Write the SaaS foundation migration**

Create `supabase/migrations/031_saas_foundation_sessions.sql`.

Migration must add:

```text
plans
account_subscriptions
whatsapp_sessions
provider/status check constraints or enums
RLS policies
indexes
Starter seed row
default subscription rows for existing accounts
default whatsapp session rows for existing whatsapp_config rows
```

Required session columns:

```text
id
account_id
name
provider
status
phone_number
phone_normalized
external_instance_id
external_phone_id
credentials_encrypted
webhook_secret
is_default
created_by
last_connected_at
last_error
created_at
updated_at
deleted_at
```

Required indexes:

```text
whatsapp_sessions_account_id_idx
whatsapp_sessions_account_default_idx
whatsapp_sessions_external_phone_idx
whatsapp_sessions_external_instance_idx
account_subscriptions_account_id_idx
```

Required RLS shape:

```text
members can select sessions
admin+ can insert/update/delete sessions
members can select plans
members can select their account subscription
admin+ can manage account subscription only through server-controlled paths
```

- [ ] **Step 4: Add TypeScript session types**

Create `src/lib/whatsapp/sessions/types.ts` with:

```ts
export type WhatsAppProvider = 'meta_cloud' | 'evolution_v2'

export type WhatsAppSessionStatus =
  | 'disconnected'
  | 'connecting'
  | 'connected'
  | 'error'
  | 'suspended'

export type WhatsAppSession = {
  id: string
  account_id: string
  name: string
  provider: WhatsAppProvider
  status: WhatsAppSessionStatus
  phone_number: string | null
  phone_normalized: string | null
  external_instance_id: string | null
  external_phone_id: string | null
  is_default: boolean
  created_by: string | null
  last_connected_at: string | null
  last_error: string | null
  created_at: string
  updated_at: string
  deleted_at: string | null
}
```

- [ ] **Step 5: Add session repository helpers**

Create `src/lib/whatsapp/sessions/repository.ts` with small functions:

```text
listSessionsForAccount(db, accountId)
getSessionForAccount(db, accountId, sessionId)
getDefaultSessionForAccount(db, accountId)
countSessionsForAccount(db, accountId)
```

Each function must filter by `account_id` and exclude `deleted_at` rows.

- [ ] **Step 6: Add default session helper**

Create `src/lib/whatsapp/sessions/default-session.ts` with:

```text
requireDefaultSession(db, accountId)
```

This helper throws a typed error if an account has no default session. Do not silently fall back to the first row.

- [ ] **Step 7: Verify**

Run:

```powershell
npm test -- src/lib/billing/limits.test.ts
npm run typecheck
```

Expected: pass.

- [ ] **Step 8: Commit**

Run:

```powershell
git add supabase/migrations/031_saas_foundation_sessions.sql src/lib/billing src/lib/whatsapp/sessions src/types/index.ts
git commit -m "feat: add SaaS foundation sessions schema"
```

Expected: one focused commit.

## Task 3: Enforce Starter Limits In Existing Account Flows

**Files:**

- Modify: `src/app/api/account/invitations/route.ts`
- Create: `src/lib/billing/account-limits.ts`
- Create: `src/lib/billing/account-limits.test.ts`
- Create: `src/app/api/whatsapp/sessions/route.ts`
- Create: `src/app/api/whatsapp/sessions/[id]/route.ts`

- [ ] **Step 1: Test account limit helpers**

Create `src/lib/billing/account-limits.test.ts` covering:

```text
getAccountPlanLimits returns Starter when account has an active Starter subscription.
assertCanInviteMember rejects when current member count equals maxUsers.
assertCanCreateSession rejects when current active session count equals maxSessions.
```

Run:

```powershell
npm test -- src/lib/billing/account-limits.test.ts
```

Expected: fail because helpers do not exist yet.

- [ ] **Step 2: Implement account limit helpers**

Create `src/lib/billing/account-limits.ts`.

Required functions:

```text
getAccountPlanLimits(db, accountId)
assertCanInviteMember(db, accountId)
assertCanCreateSession(db, accountId)
```

All service-role or admin-style queries must filter by `account_id`.

- [ ] **Step 3: Apply user limit to invitations**

Modify `src/app/api/account/invitations/route.ts`.

Before creating an invitation, call:

```text
assertCanInviteMember(supabase, accountId)
```

Return `403` with a clear plan-limit error when Starter has reached 1 user.

- [ ] **Step 4: Add session management API shell**

Create:

```text
src/app/api/whatsapp/sessions/route.ts
src/app/api/whatsapp/sessions/[id]/route.ts
```

Initial capabilities:

- `GET /api/whatsapp/sessions` lists sessions for the current account.
- `POST /api/whatsapp/sessions` creates a session only if plan limit allows it.
- `GET /api/whatsapp/sessions/[id]` reads one session in the account.
- `PATCH /api/whatsapp/sessions/[id]` updates name/status-safe metadata.
- `DELETE /api/whatsapp/sessions/[id]` soft-deletes non-default sessions.

Keep these route handlers thin. Put reusable logic in `src/lib/whatsapp/sessions/`.

- [ ] **Step 5: Verify**

Run:

```powershell
npm test -- src/lib/billing
npm run typecheck
```

Expected: pass.

- [ ] **Step 6: Commit**

Run:

```powershell
git add src/lib/billing src/app/api/account/invitations/route.ts src/app/api/whatsapp/sessions
git commit -m "feat: enforce Starter account limits"
```

Expected: one focused commit.

## Task 4: Session-Scoped Operational Data

**Files:**

- Create: `supabase/migrations/032_session_scoped_operational_data.sql`
- Modify: `src/lib/contacts/dedupe.ts`
- Modify: `src/lib/whatsapp/resolve-conversation.ts`
- Modify: `src/lib/whatsapp/send-message.ts`
- Modify: `src/lib/inbox/conversations.ts`
- Modify: `src/lib/dashboard/queries.ts`
- Modify: public API helpers under `src/lib/api/v1/`

- [ ] **Step 1: Create a child plan**

Create:

```text
docs/superpowers/plans/2026-07-02-phase-02-session-scoped-data.md
```

The child plan must enumerate every table and every query that receives `whatsapp_session_id`.

- [ ] **Step 2: Write tests around session contact dedupe**

Add tests proving:

```text
same phone in same account and same session dedupes
same phone in same account but different session does not dedupe
same phone in different accounts does not dedupe
```

Run the affected contact tests and confirm they fail before implementation.

- [ ] **Step 3: Write migration**

Migration must:

- Add `whatsapp_session_id` to operational tables.
- Backfill each row to the account default session.
- Set `NOT NULL` after backfill where required.
- Replace contact uniqueness from account-only to account+session.
- Add indexes for session-filtered dashboard/inbox queries.
- Keep `account_id` on all tables.

- [ ] **Step 4: Update query helpers**

Update domain helpers first, then route/page callers.

Required pattern:

```text
resolve accountId
resolve selected/default sessionId
query by account_id and whatsapp_session_id
```

- [ ] **Step 5: Verify**

Run:

```powershell
npm test -- src/lib/contacts src/lib/whatsapp src/lib/inbox src/lib/api/v1
npm run typecheck
```

Expected: pass.

- [ ] **Step 6: Commit**

Run:

```powershell
git add supabase/migrations/032_session_scoped_operational_data.sql src docs/superpowers/plans/2026-07-02-phase-02-session-scoped-data.md
git commit -m "feat: scope operational data by WhatsApp session"
```

Expected: one focused commit or several smaller commits if the child plan splits this phase.

## Task 5: WhatsApp Provider Abstraction

**Files:**

- Create: `src/lib/whatsapp/providers/types.ts`
- Create: `src/lib/whatsapp/providers/errors.ts`
- Create: `src/lib/whatsapp/providers/registry.ts`
- Create: `src/lib/whatsapp/providers/meta-cloud-provider.ts`
- Create: `src/lib/whatsapp/providers/evolution-v2-provider.ts`
- Create: `src/lib/whatsapp/providers/*.test.ts`
- Modify: `src/lib/whatsapp/send-message.ts`
- Modify: `src/lib/whatsapp/broadcast-core.ts`
- Modify: `src/lib/automations/meta-send.ts`
- Modify: `src/lib/flows/meta-send.ts`

- [ ] **Step 1: Create a child plan**

Create:

```text
docs/superpowers/plans/2026-07-02-phase-03-whatsapp-providers.md
```

This child plan must map every direct import from `src/lib/whatsapp/meta-api.ts`.

- [ ] **Step 2: Test provider registry**

Tests must prove:

```text
registry returns Meta provider for provider=meta_cloud
registry returns Evolution provider for provider=evolution_v2
registry rejects unknown provider values
```

- [ ] **Step 3: Define provider interface**

Create `src/lib/whatsapp/providers/types.ts` with methods:

```text
connectSession
disconnectSession
getConnectionStatus
sendText
sendMedia
sendTemplate
sendReaction
normalizeWebhook
```

- [ ] **Step 4: Wrap Meta Cloud API**

Implement `meta-cloud-provider.ts` by calling existing functions in `src/lib/whatsapp/meta-api.ts`.

Do not move or delete `meta-api.ts` in this phase.

- [ ] **Step 5: Add Evolution provider skeleton**

Implement `evolution-v2-provider.ts` with request construction, typed errors, and tests using mocked `fetch`.

Before wiring production sends, confirm actual Evolution API V2 endpoints and payloads.

- [ ] **Step 6: Replace send paths gradually**

Update send/broadcast/automation/flow send functions to accept a session and use the provider registry.

- [ ] **Step 7: Verify**

Run:

```powershell
npm test -- src/lib/whatsapp src/lib/automations src/lib/flows
npm run typecheck
```

Expected: pass.

- [ ] **Step 8: Commit**

Run:

```powershell
git add src/lib/whatsapp/providers src/lib/whatsapp src/lib/automations src/lib/flows docs/superpowers/plans/2026-07-02-phase-03-whatsapp-providers.md
git commit -m "feat: add WhatsApp provider abstraction"
```

Expected: one or more focused commits depending on child plan split.

## Task 6: Session Management UI

**Files:**

- Create: `src/components/settings/whatsapp-sessions/provider-choice.tsx`
- Create: `src/components/settings/whatsapp-sessions/create-session-dialog.tsx`
- Create: `src/components/settings/whatsapp-sessions/session-card.tsx`
- Create: `src/components/settings/whatsapp-sessions/session-list.tsx`
- Modify: `src/components/settings/whatsapp-config.tsx`
- Modify: `src/app/(dashboard)/settings/page.tsx`

- [ ] **Step 1: Read local Next docs**

Read the relevant guide in:

```text
node_modules/next/dist/docs/
```

Focus on App Router, route handlers, and client/server component boundaries.

- [ ] **Step 2: Create small UI components**

Build the session UI as small components:

- provider choice
- create session dialog
- session card
- session list
- status badge

Do not fold all logic into `whatsapp-config.tsx`.

- [ ] **Step 3: Wire settings page**

Settings should show:

- existing default session
- create session button
- provider choice: Evolution API V2 or Meta Cloud API
- Starter plan limit message when 3 sessions exist

- [ ] **Step 4: Verify**

Run:

```powershell
npm run typecheck
npm run lint
```

Expected: pass.

- [ ] **Step 5: Commit**

Run:

```powershell
git add src/components/settings/whatsapp-sessions src/components/settings/whatsapp-config.tsx "src/app/(dashboard)/settings/page.tsx"
git commit -m "feat: add WhatsApp session management UI"
```

Expected: one focused commit.

## Task 7: Inbox, Contacts, CRM, And Dashboard By Session

**Files:**

- Create: `src/components/session/session-selector.tsx`
- Create: `src/lib/whatsapp/sessions/current-session.ts`
- Modify: `src/app/(dashboard)/inbox/page.tsx`
- Modify: `src/app/(dashboard)/contacts/page.tsx`
- Modify: `src/app/(dashboard)/pipelines/page.tsx`
- Modify: `src/app/(dashboard)/dashboard/page.tsx`
- Modify: `src/components/inbox/*`
- Modify: `src/components/contacts/*`
- Modify: `src/components/pipelines/*`

- [ ] **Step 1: Create a child plan**

Create:

```text
docs/superpowers/plans/2026-07-02-phase-04-session-ui-crm.md
```

The child plan must split inbox, contacts, pipelines, and dashboard into separate commits.

- [ ] **Step 2: Add current session helper**

Implement a helper that resolves:

```text
selected session from URL/search params
fallback to default session
error when account has no default session
```

- [ ] **Step 3: Add selector**

Add a reusable session selector component. Keep it independent from inbox-specific logic.

- [ ] **Step 4: Scope pages**

Update each page to filter by selected session:

- inbox
- contacts
- pipelines
- dashboard

- [ ] **Step 5: Verify**

Run:

```powershell
npm test -- src/lib/inbox src/lib/dashboard src/lib/contacts
npm run typecheck
npm run lint
```

Expected: pass.

- [ ] **Step 6: Commit**

Run:

```powershell
git add src/components/session src/lib/whatsapp/sessions "src/app/(dashboard)" src/components/inbox src/components/contacts src/components/pipelines docs/superpowers/plans/2026-07-02-phase-04-session-ui-crm.md
git commit -m "feat: add session-scoped inbox and CRM"
```

Expected: several focused commits are acceptable if the child plan splits them.

## Task 8: Broadcasts, Automations, And Flows By Session

**Files:**

- Modify: `src/lib/whatsapp/broadcast-core.ts`
- Modify: `src/hooks/use-broadcast-sending.ts`
- Modify: `src/app/(dashboard)/broadcasts/**`
- Modify: `src/lib/automations/engine.ts`
- Modify: `src/lib/automations/meta-send.ts`
- Modify: `src/components/automations/automation-builder.tsx`
- Create: `supabase/migrations/033_flow_blueprints.sql`
- Create: `src/lib/flows/blueprints.ts`
- Create: `src/lib/flows/session-bindings.ts`
- Modify: `src/lib/flows/engine.ts`
- Modify: `src/lib/flows/meta-send.ts`

- [ ] **Step 1: Create a child plan**

Create:

```text
docs/superpowers/plans/2026-07-02-phase-05-session-engines.md
```

Split broadcasts, automations, and flows into separate sections.

- [ ] **Step 2: Broadcasts**

Make broadcasts created, sent, and tracked by session. Persist session/provider identifiers for delivery status matching.

- [ ] **Step 3: Automations**

Make automation triggers session-aware. Inbound webhooks should run automations for the resolved session only.

- [ ] **Step 4: Flow blueprints and bindings**

Create account-level flow blueprints and session-level bindings. Preserve existing flows by migrating them into session-bound records or default-session-compatible records according to the child plan.

- [ ] **Step 5: Verify**

Run:

```powershell
npm test -- src/lib/whatsapp src/lib/automations src/lib/flows
npm run typecheck
```

Expected: pass.

- [ ] **Step 6: Commit**

Run:

```powershell
git add supabase/migrations src/lib/whatsapp src/lib/automations src/lib/flows src/hooks "src/app/(dashboard)/broadcasts" src/components/automations docs/superpowers/plans/2026-07-02-phase-05-session-engines.md
git commit -m "feat: scope operational engines by session"
```

Expected: several focused commits are acceptable if the child plan splits them.

## Task 9: Multi-Provider Webhooks

**Files:**

- Create: `src/lib/whatsapp/webhooks/internal-events.ts`
- Create: `src/lib/whatsapp/webhooks/meta-normalizer.ts`
- Create: `src/lib/whatsapp/webhooks/evolution-normalizer.ts`
- Create: `src/lib/whatsapp/webhooks/dispatch.ts`
- Modify: `src/app/api/whatsapp/webhook/route.ts`
- Create: `src/app/api/whatsapp/webhook/evolution/route.ts`
- Modify: `src/lib/webhooks/deliver.ts`
- Modify: `src/lib/webhooks/events.ts`

- [ ] **Step 1: Create a child plan**

Create:

```text
docs/superpowers/plans/2026-07-02-phase-06-webhooks.md
```

Include provider validation, idempotency, session resolution, and public webhook payload changes.

- [ ] **Step 2: Define internal events**

Define normalized internal events for:

- message received
- message status updated
- reaction received
- session status changed
- template status updated

- [ ] **Step 3: Normalize Meta webhook**

Move provider-specific parsing from route handler into `meta-normalizer.ts`.

- [ ] **Step 4: Add Evolution webhook**

Add Evolution route and normalizer after confirming actual payload and auth model.

- [ ] **Step 5: Include session in public webhooks**

Public webhook payloads must include:

```text
account_id
whatsapp_session_id
session_name
provider
contact_id
conversation_id
message_id
```

- [ ] **Step 6: Verify**

Run:

```powershell
npm test -- src/lib/whatsapp src/lib/webhooks
npm run typecheck
```

Expected: pass.

- [ ] **Step 7: Commit**

Run:

```powershell
git add src/lib/whatsapp/webhooks src/app/api/whatsapp/webhook src/lib/webhooks docs/superpowers/plans/2026-07-02-phase-06-webhooks.md
git commit -m "feat: normalize WhatsApp webhooks by provider"
```

Expected: one or more focused commits.

## Task 10: Super Admin And Audit

**Files:**

- Create: `supabase/migrations/034_super_admin_audit.sql`
- Create: `src/lib/super-admin/auth.ts`
- Create: `src/lib/super-admin/audit.ts`
- Create: `src/lib/super-admin/impersonation.ts`
- Create: `src/app/(super-admin)/layout.tsx`
- Create: `src/app/(super-admin)/super-admin/page.tsx`
- Create: `src/app/(super-admin)/super-admin/accounts/page.tsx`
- Create: `src/app/(super-admin)/super-admin/accounts/[id]/page.tsx`
- Create: `src/app/api/super-admin/**`

- [ ] **Step 1: Create a child plan**

Create:

```text
docs/superpowers/plans/2026-07-02-phase-07-super-admin.md
```

Split auth/audit, account views, session actions, and impersonation into separate commits.

- [ ] **Step 2: Add super admin schema**

Create:

```text
super_admin_users
audit_logs
```

Super admin routes must validate super admin status server-side before using service role.

- [ ] **Step 3: Add audit helper**

Create a single helper for audit writes so every manual admin action records:

- actor
- action
- target
- reason
- metadata
- timestamp

- [ ] **Step 4: Add impersonation**

Impersonation must require a reason and show a persistent visual indicator.

- [ ] **Step 5: Verify**

Run:

```powershell
npm test -- src/lib/super-admin
npm run typecheck
npm run lint
```

Expected: pass.

- [ ] **Step 6: Commit**

Run:

```powershell
git add supabase/migrations/034_super_admin_audit.sql src/lib/super-admin "src/app/(super-admin)" src/app/api/super-admin docs/superpowers/plans/2026-07-02-phase-07-super-admin.md
git commit -m "feat: add super admin control plane"
```

Expected: several focused commits are acceptable if the child plan splits them.

## Task 11: Public API Session Support

**Files:**

- Modify: `docs/public-api.md`
- Modify: `src/app/api/v1/messages/route.ts`
- Modify: `src/app/api/v1/broadcasts/route.ts`
- Modify: `src/app/api/v1/conversations/**`
- Modify: `src/app/api/v1/contacts/**`
- Modify: `src/lib/api/v1/**`

- [ ] **Step 1: Decide API default behavior**

Resolve the open decision in `docs/DECISIONS.md`:

```text
Should public API clients be required to pass whatsapp_session_id, or should they use the account default session when omitted?
```

Record the decision in `docs/DECISIONS.md`.

- [ ] **Step 2: Update API helpers**

Add session-aware request parsing and account/session validation helpers under `src/lib/api/v1/`.

- [ ] **Step 3: Update public API docs**

Document session parameters, response fields, and migration behavior.

- [ ] **Step 4: Verify**

Run:

```powershell
npm test -- src/lib/api/v1 src/lib/auth
npm run typecheck
```

Expected: pass.

- [ ] **Step 5: Commit**

Run:

```powershell
git add docs/public-api.md docs/DECISIONS.md src/app/api/v1 src/lib/api/v1
git commit -m "feat: add session support to public API"
```

Expected: one focused commit.

## Task 12: Final Verification And Documentation Refresh

**Files:**

- Modify: `docs/AI_CONTEXT.md`
- Modify: `docs/PROJECT_MAP.md`
- Modify: `docs/AI_TASKS.md`
- Modify: `docs/DECISIONS.md`
- Update: `graphify-out/GRAPH_REPORT.md`
- Update: `graphify-out/graph.json`
- Update: `graphify-out/graph.html`

- [ ] **Step 1: Run full verification**

Run:

```powershell
npm run typecheck
npm test
npm run lint
npm run build
```

Expected: pass, or document known external/env-related build blockers.

- [ ] **Step 2: Run Graphify update**

Run Graphify update after implementation to refresh project graph.

Expected: `graphify-out/GRAPH_REPORT.md`, `graphify-out/graph.json`, and `graphify-out/graph.html` reflect the new architecture.

- [ ] **Step 3: Refresh AI memory docs**

Update:

```text
docs/AI_CONTEXT.md
docs/PROJECT_MAP.md
docs/AI_TASKS.md
docs/DECISIONS.md
```

Mark what is now implemented versus planned.

- [ ] **Step 4: Commit**

Run:

```powershell
git add docs graphify-out/GRAPH_REPORT.md graphify-out/graph.json graphify-out/graph.html
git commit -m "docs: refresh AI memory after SaaS transformation"
```

Expected: documentation commit after implementation.

## Verification Policy

Before claiming a phase is complete, run the verification commands listed in that phase. If a command cannot run because dependencies, env vars, local Supabase, or network are missing, record the exact blocker in the final response and in the phase child plan.

## Commit Policy

Use frequent commits:

```text
docs: audit single-session assumptions
feat: add SaaS foundation sessions schema
feat: enforce Starter account limits
feat: scope operational data by WhatsApp session
feat: add WhatsApp provider abstraction
feat: add WhatsApp session management UI
feat: add session-scoped inbox and CRM
feat: scope operational engines by session
feat: normalize WhatsApp webhooks by provider
feat: add super admin control plane
feat: add session support to public API
docs: refresh AI memory after SaaS transformation
```

## Self-Review

- Spec coverage: this plan covers plans/limits, sessions, session-owned data, provider choice, Evolution/Meta, flows sharing, webhooks, super admin, public API, and documentation refresh.
- Scope control: child plans are required for large phases to keep implementation modular and token-efficient.
- Type consistency: this plan uses `whatsapp_session_id`, `whatsapp_sessions`, `provider`, `meta_cloud`, `evolution_v2`, `flow_blueprints`, and `session_flow_bindings` consistently with the approved design.
- Residual open decisions: AI auto-reply scoping, template scoping, exact Evolution API V2 deployment details, and public API default-session behavior must be resolved before their dependent phases.
