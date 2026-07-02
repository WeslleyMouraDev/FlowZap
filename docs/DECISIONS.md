# Decisions

Last updated: 2026-07-02.

This log records product and architecture decisions already accepted for the FlowZap SaaS transformation.

Legend:

- `[User decision]` explicitly accepted by the project owner.
- `[Code]` current implementation fact.
- `[Graphify]` came from Graphify analysis.
- `[Needs confirmation]` requires code/API verification before implementation.

## 2026-07-02: Migration Strategy

[User decision] Use incremental migration with compatibility instead of a big-bang rewrite.

Implications:

- Existing WACRM behavior should keep working during early phases.
- Existing accounts should receive a default WhatsApp session.
- Existing data should be assigned to that default session.
- Refactors must be tied to migration needs, not done opportunistically.

## 2026-07-02: Account And User Model

[User decision] A company/account can have multiple users.

[Code] Current project already supports account members through `profiles.account_id` and `profiles.account_role`.

[User decision] In V1, every user in the account can see every WhatsApp session in that account.

Implications:

- No `whatsapp_session_members` table in V1.
- RLS can stay account-membership based initially.
- Future per-session permissions can be added later if needed.

## 2026-07-02: WhatsApp Sessions

[User decision] A company/account can have multiple WhatsApp sessions.

[User decision] Each session represents one connected WhatsApp.

[User decision] Each session has its own contacts, conversations, messages, dashboard, automations, and CRM.

Implications:

- Introduce `whatsapp_sessions`.
- Add `whatsapp_session_id` to operational data.
- Keep `account_id` on operational tables as the tenant boundary.
- Use `whatsapp_session_id` as the operational boundary.

## 2026-07-02: Contacts Per Session

[User decision] Contacts are separated by session.

[User decision] If the same phone number appears in two sessions, it is two contacts with separate CRM/history.

Target uniqueness:

```text
unique(account_id, whatsapp_session_id, phone_normalized)
```

[Code] Current migration 022 uses account-level phone dedupe. This must change during multi-session migration.

## 2026-07-02: Flow Sharing

[User decision] Use shared account-level flow blueprints activated per session, with small overrides.

Target:

```text
flow_blueprints
session_flow_bindings
```

Allowed initial overrides:

- active/inactive per session.
- initial message.
- tags.
- pipeline/stage destination.
- default responsible user.
- human fallback.

## 2026-07-02: WhatsApp Providers

[User decision] Keep a multi-provider architecture.

[User decision] Evolution API V2 is the main target provider.

[User decision] Meta Cloud API must remain available.

[User decision] The user chooses Evolution API V2 or Meta Cloud API when creating/starting a session.

[User decision] The provider should not be changed after a session has history. To switch provider, create a new session.

Implications:

- Add a provider abstraction.
- Encapsulate current Meta Cloud API code behind the provider abstraction.
- Add Evolution API V2 as a provider.
- Do not let Evolution-specific logic spread into inbox, CRM, automations, or flows.

## 2026-07-02: Super Admin

[User decision] Add a super admin panel for manual management.

[User decision] Super admin can impersonate/access a customer account as support.

[User decision] Impersonation requires:

- mandatory reason.
- visible warning while active.
- audit log.

Planned capabilities:

- manage accounts.
- manage users.
- manage sessions.
- suspend accounts or sessions.
- inspect webhook/send errors.
- transfer owner manually.
- support/debug with audit trail.

## 2026-07-02: Plans And Limits

[User decision] Prepare plans and limits from the start.

[User decision] First version plan is Starter:

```text
users: 1
whatsapp sessions: 3
messages: unlimited
```

Target model:

```text
plans
account_subscriptions
```

Initial enforcement:

- block more than 1 user on Starter.
- block more than 3 sessions on Starter.
- do not limit messages.

Future plans can add higher limits and billing.

## 2026-07-02: Graphify As Project Memory

[User decision] Use existing Graphify output as operational documentation for continuous development.

[Graphify] The graph highlights core/high-blast-radius nodes:

- `cn()`
- `useAuth()`
- `createClient()`
- `Button()`
- `checkRateLimit()`
- `toErrorResponse()`
- `rateLimitResponse()`
- `decrypt()`
- `requireApiKey()`

Implication:

- Future agents should inspect these nodes before touching related modules.

## Open Decisions

[Needs confirmation] Should AI auto-reply configuration remain account-wide or become session-specific?

[Needs confirmation] Should templates be modeled per session, per provider, per WABA, or a combination?

[Needs confirmation] What exact Evolution API V2 deployment/config will be used in production?

[Needs confirmation] Should public API clients be required to pass `whatsapp_session_id`, or should they use the account default session when omitted?
