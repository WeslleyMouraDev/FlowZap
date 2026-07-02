# AI Tasks

Last updated: 2026-07-02.

This is a safe backlog for future agents. It is documentation/planning memory, not an implementation request.

Legend:

- `[Graphify]` from the saved graph.
- `[Code]` confirmed directly in repo files.
- `[User decision]` approved by project owner.
- `[Needs confirmation]` verify before coding.

## Current Rule

[User decision] Do not implement SaaS changes until the implementation plan is approved.

[Code] The approved design is in:

```text
docs/superpowers/specs/2026-07-02-wacrm-saas-multi-sessao-design.md
```

## Safe Immediate Tasks

These are safe before implementation because they do not change functionality:

1. Review `docs/AI_CONTEXT.md`, `docs/PROJECT_MAP.md`, and `docs/DECISIONS.md`.
2. Open `graphify-out/graph.html` to inspect graph communities.
3. Generate a precise inventory of single-session assumptions:
   - `whatsapp_config`
   - direct `meta-api` imports
   - `.single()` / `.maybeSingle()` config reads
   - account-only contact/conversation/message queries
4. Write an implementation plan from the approved design.
5. Confirm Evolution API V2 endpoints and webhook payloads against the actual deployment.
6. Confirm whether AI auto-reply remains account-wide or becomes session-specific.

## Recommended Implementation Phases

### Phase 1: Git And Baseline

Goal: make the current project reproducible and safe to change.

Tasks:

- Confirm `.env.local` and local Supabase setup.
- Run `iniciar-local.bat`.
- Run `npm install` if needed.
- Run `npm run typecheck`.
- Run `npm test`.
- Run `npm run lint`.
- Commit the documentation baseline when the user asks.

### Phase 2: SaaS Foundation Schema

Goal: add plans, subscriptions, and WhatsApp sessions while preserving current behavior.

Planned entities:

- `plans`
- `account_subscriptions`
- `whatsapp_sessions`

Starter limits:

- 1 user.
- 3 sessions.
- unlimited messages.

Migration rule:

- Existing `whatsapp_config` becomes or maps to a default `whatsapp_sessions` row.
- Existing data is assigned to the default session.

### Phase 3: Session Scope For Data

Goal: add `whatsapp_session_id` to operational data.

Likely impacted tables:

- `contacts`
- `conversations`
- `messages`
- `message_reactions`
- `pipelines`
- `pipeline_stages`
- `deals`
- `broadcasts`
- `broadcast_recipients`
- `automations`
- `automation_steps`
- `automation_logs`
- `automation_pending_executions`
- `flows` or future `flow_blueprints`
- `flow_runs`
- `flow_run_events`
- provider-specific templates if needed

Important target:

```text
unique(account_id, whatsapp_session_id, phone_normalized)
```

### Phase 4: WhatsApp Provider Layer

Goal: remove direct app coupling to Meta Cloud API.

Planned module:

```text
src/lib/whatsapp/providers/
  types.ts
  registry.ts
  meta-cloud-provider.ts
  evolution-v2-provider.ts
```

Provider choice:

- User selects Evolution API V2 or Meta Cloud API when creating a session.
- Provider should not be changed after the session has history.

### Phase 5: Evolution API V2

Goal: add Evolution as a provider implementation.

Need to confirm:

- Base URL/env vars.
- Auth headers.
- Create instance endpoint.
- QR code endpoint/event.
- Connection status endpoint/event.
- Send text/media endpoints.
- Message id mapping.
- Webhook auth/signature model.
- Retry/error behavior.

### Phase 6: Inbox, CRM, Dashboard

Goal: make session selection visible and safe.

Tasks:

- Add session selector.
- Filter inbox by selected session.
- Filter contacts by selected session.
- Filter messages and conversations by selected session.
- Scope pipelines/deals by selected session.
- Add per-session dashboard.
- Preserve account aggregate dashboard.

### Phase 7: Automations, Broadcasts, Flows

Goal: make operational engines session-aware.

Automations:

- Trigger by account + session + event.
- Send through session provider.

Broadcasts:

- Create per session.
- Store session/provider/message identifiers for status webhooks.

Flows:

- Create account-level `flow_blueprints`.
- Create session-level `session_flow_bindings`.
- Keep small per-session overrides.

### Phase 8: Webhooks

Goal: normalize provider-specific inbound events into internal events.

Internal flow:

```text
provider webhook
  -> validate
  -> resolve whatsapp_session
  -> normalize
  -> persist contact/conversation/message/status
  -> dispatch flow/automation/AI/public webhook
```

Public webhook payloads should include:

- `account_id`
- `whatsapp_session_id`
- `session_name`
- `provider`
- `contact_id`
- `conversation_id`
- `message_id`

### Phase 9: Super Admin

Goal: create operational control plane.

Planned capabilities:

- List accounts.
- View account detail.
- View users and sessions.
- Suspend account.
- Suspend session.
- Force reconnect/disconnect.
- Transfer owner manually.
- Inspect webhook/send errors.
- Impersonate account with required reason.
- Write audit logs.

## Pre-Implementation Audit Checklist

Before writing code for any phase, check:

- Is this code path browser client, server auth client, or service-role client?
- Does every service-role query filter `account_id`?
- Does every session-owned query filter `whatsapp_session_id`?
- Does RLS match the same ownership model as app code?
- Does a migration preserve existing data?
- Does the change keep the current single-session account working?
- Does the change avoid direct Evolution leakage into unrelated modules?
- Are webhook retries idempotent?
- Are external message IDs persisted for status updates?
- Are templates provider-specific?
- Are tests updated around tenancy boundaries?

## Graphify Follow-Up Tasks

[Graphify] Explore high-connectivity nodes before risky work:

- `useAuth()` before account/session UI work.
- `createClient()` before Supabase client changes.
- `decrypt()` before provider credential storage.
- `requireApiKey()` before public API session parameters.
- `checkRateLimit()` before new API endpoints.

[Graphify] Low-cohesion communities may signal files/modules that deserve careful scoped edits. Do not refactor them unless required by the approved implementation plan.

## Do Not Do Yet

- Do not implement billing.
- Do not add Stripe.
- Do not add per-session member permissions in V1.
- Do not remove Meta Cloud API.
- Do not merge contacts across sessions.
- Do not rebuild the UI from scratch.
- Do not change product behavior during documentation-only tasks.
