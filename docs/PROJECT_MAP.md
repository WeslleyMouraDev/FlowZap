# Project Map

Last updated: 2026-07-02.

Legend:

- `[Graphify]` from `graphify-out`.
- `[Code]` confirmed directly in repo files.
- `[Needs confirmation]` verify before implementation.

## Root Files

[Code] Important root files:

- `package.json` - stack, scripts, dependencies.
- `next.config.ts` - Next.js config.
- `tsconfig.json` - TypeScript config.
- `components.json` - UI component config.
- `.env.local.example` - expected local environment variables.
- `iniciar-local.bat` - local startup helper.
- `AGENTS.md` - agent operating instructions.

## Graphify Artifacts

[Graphify] Existing graph artifacts:

- `graphify-out/GRAPH_REPORT.md` - human-readable graph report.
- `graphify-out/graph.json` - raw graph data.
- `graphify-out/graph.html` - interactive graph.
- `graphify-out/manifest.json` - corpus manifest.

[Graphify] Core graph statistics:

- 1811 nodes.
- 5242 edges.
- 74 communities.
- 427 isolated or weakly connected nodes.

## Application Routes

[Code] Auth pages:

- `src/app/(auth)/login/page.tsx`
- `src/app/(auth)/signup/page.tsx`
- `src/app/(auth)/forgot-password/page.tsx`
- `src/app/join/[token]/page.tsx`

[Code] Dashboard pages:

- `src/app/(dashboard)/dashboard/page.tsx`
- `src/app/(dashboard)/inbox/page.tsx`
- `src/app/(dashboard)/contacts/page.tsx`
- `src/app/(dashboard)/pipelines/page.tsx`
- `src/app/(dashboard)/broadcasts/page.tsx`
- `src/app/(dashboard)/broadcasts/new/page.tsx`
- `src/app/(dashboard)/broadcasts/[id]/page.tsx`
- `src/app/(dashboard)/automations/page.tsx`
- `src/app/(dashboard)/automations/new/page.tsx`
- `src/app/(dashboard)/automations/[id]/edit/page.tsx`
- `src/app/(dashboard)/automations/[id]/logs/page.tsx`
- `src/app/(dashboard)/flows/page.tsx`
- `src/app/(dashboard)/flows/[id]/page.tsx`
- `src/app/(dashboard)/flows/[id]/runs/page.tsx`
- `src/app/(dashboard)/settings/page.tsx`
- `src/app/(dashboard)/agents/page.tsx`
- `src/app/(dashboard)/notifications/page.tsx`

[Code] Account API:

- `src/app/api/account/route.ts`
- `src/app/api/account/members/route.ts`
- `src/app/api/account/members/[userId]/route.ts`
- `src/app/api/account/invitations/route.ts`
- `src/app/api/account/invitations/[id]/route.ts`
- `src/app/api/account/transfer-ownership/route.ts`
- `src/app/api/account/api-keys/route.ts`
- `src/app/api/account/api-keys/[id]/route.ts`

[Code] WhatsApp API:

- `src/app/api/whatsapp/config/route.ts`
- `src/app/api/whatsapp/config/verify-registration/route.ts`
- `src/app/api/whatsapp/send/route.ts`
- `src/app/api/whatsapp/broadcast/route.ts`
- `src/app/api/whatsapp/react/route.ts`
- `src/app/api/whatsapp/media/[mediaId]/route.ts`
- `src/app/api/whatsapp/templates/sync/route.ts`
- `src/app/api/whatsapp/templates/submit/route.ts`
- `src/app/api/whatsapp/templates/[id]/route.ts`
- `src/app/api/whatsapp/webhook/route.ts`

[Code] Public API v1:

- `src/app/api/v1/me/route.ts`
- `src/app/api/v1/contacts/route.ts`
- `src/app/api/v1/contacts/[id]/route.ts`
- `src/app/api/v1/conversations/route.ts`
- `src/app/api/v1/conversations/[id]/route.ts`
- `src/app/api/v1/conversations/[id]/messages/route.ts`
- `src/app/api/v1/messages/route.ts`
- `src/app/api/v1/broadcasts/route.ts`
- `src/app/api/v1/broadcasts/[id]/route.ts`
- `src/app/api/v1/webhooks/route.ts`
- `src/app/api/v1/webhooks/[id]/route.ts`

[Code] Automations, flows, and AI APIs:

- `src/app/api/automations/**`
- `src/app/api/flows/**`
- `src/app/api/ai/**`

## Core Modules

### Auth And Account

[Code] Files:

- `src/middleware.ts`
- `src/hooks/use-auth.tsx`
- `src/hooks/use-can.ts`
- `src/components/auth/require-role.tsx`
- `src/lib/auth/account.ts`
- `src/lib/auth/roles.ts`
- `src/lib/auth/invitations.ts`
- `src/lib/auth/api-context.ts`

[Graphify] `useAuth()` is a high-connectivity node.

[Risk] Changes in auth/account resolution can affect every dashboard page and most APIs.

### Supabase

[Code] Files:

- `src/lib/supabase/client.ts`
- `src/lib/supabase/server.ts`
- `supabase/migrations/*.sql`

[Graphify] `createClient()` is a high-connectivity node.

[Risk] The app mixes browser Supabase, server Supabase, and service-role admin clients. Future tasks must be explicit about which client is being used.

### WhatsApp

[Code] Files:

- `src/lib/whatsapp/meta-api.ts`
- `src/lib/whatsapp/encryption.ts`
- `src/lib/whatsapp/send-message.ts`
- `src/lib/whatsapp/broadcast-core.ts`
- `src/lib/whatsapp/resolve-conversation.ts`
- `src/lib/whatsapp/webhook-signature.ts`
- `src/lib/whatsapp/template-*.ts`
- `src/app/api/whatsapp/**`

[Graphify] WhatsApp/webhook/template nodes appear across several communities: webhook processing, Meta send helpers, template lifecycle, broadcast sending, and send route tests.

[Risk] Current calls assume one `whatsapp_config` per account.

### Inbox

[Code] Files:

- `src/app/(dashboard)/inbox/page.tsx`
- `src/components/inbox/*`
- `src/lib/inbox/conversations.ts`
- `src/hooks/use-realtime.ts`

[Graphify] Inbox appears around communities for realtime, conversation list, message thread, composer, and reactions.

[Risk] Multi-session work must add session selection and session filtering without breaking realtime updates.

### Contacts

[Code] Files:

- `src/app/(dashboard)/contacts/page.tsx`
- `src/components/contacts/*`
- `src/lib/contacts/dedupe.ts`
- `src/lib/contacts/parse-contact-csv.ts`
- `src/lib/contacts/resolve-import-tags.ts`
- `src/lib/api/v1/contacts.ts`

[Code] Current dedupe has account-level `phone_normalized` uniqueness in migration 022.

[Risk] Target SaaS needs `unique(account_id, whatsapp_session_id, phone_normalized)`.

### Messages

[Code] Files:

- `src/lib/whatsapp/send-message.ts`
- `src/app/api/whatsapp/send/route.ts`
- `src/app/api/v1/messages/route.ts`
- `src/app/api/v1/conversations/[id]/messages/route.ts`
- `src/components/inbox/message-*`

[Risk] Messages need `whatsapp_session_id` to avoid mixing provider/session histories.

### Automations

[Code] Files:

- `src/app/(dashboard)/automations/**`
- `src/app/api/automations/**`
- `src/components/automations/automation-builder.tsx`
- `src/lib/automations/engine.ts`
- `src/lib/automations/meta-send.ts`
- `src/lib/automations/validate.ts`
- `src/lib/automations/steps-tree.ts`

[Graphify] Automation engine and builder are separate graph communities.

[Risk] Automation trigger lookup currently scopes by account. Multi-session requires session-scoped trigger execution.

### Flows

[Code] Files:

- `src/app/(dashboard)/flows/**`
- `src/app/api/flows/**`
- `src/components/flows/*`
- `src/lib/flows/engine.ts`
- `src/lib/flows/meta-send.ts`
- `src/lib/flows/types.ts`
- `src/lib/flows/validate.ts`

[Graphify] Flow builder/canvas, flow engine, and run event UI appear as distinct communities.

[Risk] Current flows are account-scoped. Target design introduces account-level blueprints and session-level bindings.

### Broadcasts

[Code] Files:

- `src/app/(dashboard)/broadcasts/**`
- `src/components/broadcasts/*`
- `src/hooks/use-broadcast-sending.ts`
- `src/lib/whatsapp/broadcast-core.ts`
- `src/app/api/whatsapp/broadcast/route.ts`
- `src/app/api/v1/broadcasts/**`

[Risk] Broadcast sends and recipient status updates need session/provider identifiers.

### Templates

[Code] Files:

- `src/components/settings/template-manager.tsx`
- `src/app/api/whatsapp/templates/**`
- `src/lib/whatsapp/template-components.ts`
- `src/lib/whatsapp/template-send-builder.ts`
- `src/lib/whatsapp/template-webhook.ts`
- `src/lib/whatsapp/template-validators.ts`

[Risk] Meta templates are WABA/provider-specific. Multi-provider sessions may need provider-specific template capabilities.

### Pipelines And CRM

[Code] Files:

- `src/app/(dashboard)/pipelines/page.tsx`
- `src/components/pipelines/*`
- `src/lib/dashboard/queries.ts`

[Risk] Target says each session has its own CRM. Pipelines, stages, and deals need session scoping.

### Dashboard

[Code] Files:

- `src/app/(dashboard)/dashboard/page.tsx`
- `src/lib/dashboard/queries.ts`
- `src/components/dashboard/*`

[Risk] Target needs both account aggregate dashboard and per-session dashboard.

### AI

[Code] Files:

- `src/app/(dashboard)/agents/page.tsx`
- `src/app/api/ai/**`
- `src/components/agents/ai-playground.tsx`
- `src/components/settings/ai-config.tsx`
- `src/components/settings/ai-knowledge.tsx`
- `src/lib/ai/*`

[Risk] AI config is account-scoped today. Confirm whether future AI reply behavior should be account-wide or session-specific.

### Public Webhooks

[Code] Files:

- `src/app/api/v1/webhooks/**`
- `src/lib/webhooks/deliver.ts`
- `src/lib/webhooks/endpoints.ts`
- `src/lib/webhooks/events.ts`
- `src/lib/webhooks/sign.ts`
- `src/lib/webhooks/ssrf.ts`

[Risk] Public webhook payloads should include session/provider identifiers after multi-session migration.

## Supabase Tables

[Code] Tables found in migrations:

- `profiles`
- `accounts`
- `account_invitations`
- `contacts`
- `tags`
- `contact_tags`
- `custom_fields`
- `contact_custom_values`
- `contact_notes`
- `conversations`
- `messages`
- `message_reactions`
- `whatsapp_config`
- `message_templates`
- `pipelines`
- `pipeline_stages`
- `deals`
- `broadcasts`
- `broadcast_recipients`
- `automations`
- `automation_steps`
- `automation_logs`
- `automation_pending_executions`
- `flows`
- `flow_nodes`
- `flow_runs`
- `flow_run_events`
- `member_presence`
- `api_keys`
- `notifications`
- `webhook_endpoints`
- `ai_configs`
- `ai_knowledge_documents`
- `ai_knowledge_chunks`

[Code] Storage buckets:

- `avatars`
- `flow-media`
- `chat-media`

## Current Single-Session Assumptions

[Code] Confirmed current assumptions:

- `whatsapp_config` is unique by `account_id`.
- `whatsapp_config` is unique by `phone_number_id`.
- Inbox checks WhatsApp setup by querying `whatsapp_config` by `account_id`.
- Send, broadcast, automations, and flows call Meta-specific send helpers.
- Webhook resolves inbound account by `phone_number_id`.
- Contacts are deduped by account, not by session.

[Needs confirmation] Before implementation, generate a precise call-site list of all `whatsapp_config` reads and direct imports from `src/lib/whatsapp/meta-api.ts`.

## Graphify Risk Signals

[Graphify] High-connectivity nodes that deserve careful handling:

- `cn()` - many UI components depend on it.
- `useAuth()` - many pages/components depend on it.
- `createClient()` - Supabase access is widespread.
- `Button()` - UI primitive.
- `checkRateLimit()` / `rateLimitResponse()` - API protection.
- `toErrorResponse()` - auth/API errors.
- `decrypt()` - secret handling.
- `requireApiKey()` - public API security.

[Graphify] Suggested exploration questions from the graph include why `useAuth()` bridges many communities and whether low-cohesion communities should be split. Treat these as architectural review leads, not immediate refactor tasks.
