# Graph Report - .  (2026-07-02)

## Corpus Check
- 380 files · ~255,144 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 1811 nodes · 5242 edges · 74 communities (60 shown, 14 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 19 edges (avg confidence: 0.59)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- [[_COMMUNITY_Community 0|Community 0]]
- [[_COMMUNITY_Community 1|Community 1]]
- [[_COMMUNITY_Community 2|Community 2]]
- [[_COMMUNITY_Community 3|Community 3]]
- [[_COMMUNITY_Community 4|Community 4]]
- [[_COMMUNITY_Community 5|Community 5]]
- [[_COMMUNITY_Community 6|Community 6]]
- [[_COMMUNITY_Community 7|Community 7]]
- [[_COMMUNITY_Community 8|Community 8]]
- [[_COMMUNITY_Community 9|Community 9]]
- [[_COMMUNITY_Community 10|Community 10]]
- [[_COMMUNITY_Community 11|Community 11]]
- [[_COMMUNITY_Community 12|Community 12]]
- [[_COMMUNITY_Community 13|Community 13]]
- [[_COMMUNITY_Community 14|Community 14]]
- [[_COMMUNITY_Community 15|Community 15]]
- [[_COMMUNITY_Community 16|Community 16]]
- [[_COMMUNITY_Community 17|Community 17]]
- [[_COMMUNITY_Community 18|Community 18]]
- [[_COMMUNITY_Community 19|Community 19]]
- [[_COMMUNITY_Community 20|Community 20]]
- [[_COMMUNITY_Community 21|Community 21]]
- [[_COMMUNITY_Community 22|Community 22]]
- [[_COMMUNITY_Community 23|Community 23]]
- [[_COMMUNITY_Community 24|Community 24]]
- [[_COMMUNITY_Community 25|Community 25]]
- [[_COMMUNITY_Community 26|Community 26]]
- [[_COMMUNITY_Community 27|Community 27]]
- [[_COMMUNITY_Community 28|Community 28]]
- [[_COMMUNITY_Community 29|Community 29]]
- [[_COMMUNITY_Community 30|Community 30]]
- [[_COMMUNITY_Community 31|Community 31]]
- [[_COMMUNITY_Community 32|Community 32]]
- [[_COMMUNITY_Community 33|Community 33]]
- [[_COMMUNITY_Community 34|Community 34]]
- [[_COMMUNITY_Community 35|Community 35]]
- [[_COMMUNITY_Community 36|Community 36]]
- [[_COMMUNITY_Community 37|Community 37]]
- [[_COMMUNITY_Community 38|Community 38]]
- [[_COMMUNITY_Community 39|Community 39]]
- [[_COMMUNITY_Community 40|Community 40]]
- [[_COMMUNITY_Community 41|Community 41]]
- [[_COMMUNITY_Community 42|Community 42]]
- [[_COMMUNITY_Community 43|Community 43]]
- [[_COMMUNITY_Community 44|Community 44]]
- [[_COMMUNITY_Community 45|Community 45]]
- [[_COMMUNITY_Community 46|Community 46]]
- [[_COMMUNITY_Community 47|Community 47]]
- [[_COMMUNITY_Community 48|Community 48]]
- [[_COMMUNITY_Community 49|Community 49]]
- [[_COMMUNITY_Community 50|Community 50]]
- [[_COMMUNITY_Community 51|Community 51]]
- [[_COMMUNITY_Community 52|Community 52]]
- [[_COMMUNITY_Community 53|Community 53]]
- [[_COMMUNITY_Community 54|Community 54]]
- [[_COMMUNITY_Community 55|Community 55]]
- [[_COMMUNITY_Community 56|Community 56]]
- [[_COMMUNITY_Community 57|Community 57]]
- [[_COMMUNITY_Community 58|Community 58]]
- [[_COMMUNITY_Community 59|Community 59]]
- [[_COMMUNITY_Community 60|Community 60]]
- [[_COMMUNITY_Community 61|Community 61]]
- [[_COMMUNITY_Community 62|Community 62]]
- [[_COMMUNITY_Community 63|Community 63]]
- [[_COMMUNITY_Community 64|Community 64]]
- [[_COMMUNITY_Community 65|Community 65]]
- [[_COMMUNITY_Community 66|Community 66]]
- [[_COMMUNITY_Community 67|Community 67]]
- [[_COMMUNITY_Community 68|Community 68]]
- [[_COMMUNITY_Community 69|Community 69]]
- [[_COMMUNITY_Community 70|Community 70]]
- [[_COMMUNITY_Community 72|Community 72]]
- [[_COMMUNITY_Community 73|Community 73]]

## God Nodes (most connected - your core abstractions)
1. `cn()` - 187 edges
2. `useAuth()` - 65 edges
3. `createClient()` - 65 edges
4. `Button()` - 49 edges
5. `createClient()` - 45 edges
6. `checkRateLimit()` - 44 edges
7. `toErrorResponse()` - 42 edges
8. `rateLimitResponse()` - 41 edges
9. `decrypt()` - 41 edges
10. `requireApiKey()` - 39 edges

## Surprising Connections (you probably didn't know these)
- `StatusBadge()` --calls--> `cn()`  [EXTRACTED]
  src/app/(dashboard)/automations/[id]/logs/page.tsx → src/lib/utils.ts
- `StepRow()` --calls--> `cn()`  [EXTRACTED]
  src/app/(dashboard)/automations/[id]/logs/page.tsx → src/lib/utils.ts
- `AutomationsPage()` --calls--> `useCan()`  [EXTRACTED]
  src/app/(dashboard)/automations/page.tsx → src/hooks/use-can.ts
- `RunCard()` --calls--> `cn()`  [EXTRACTED]
  src/app/(dashboard)/flows/[id]/runs/page.tsx → src/lib/utils.ts
- `FlowsPage()` --calls--> `useCan()`  [EXTRACTED]
  src/app/(dashboard)/flows/page.tsx → src/hooks/use-can.ts

## Import Cycles
- 1-file cycle: `src/components/ui/button.tsx -> src/components/ui/button.tsx`
- 1-file cycle: `src/components/ui/input.tsx -> src/components/ui/input.tsx`
- 1-file cycle: `src/components/ui/tabs.tsx -> src/components/ui/tabs.tsx`
- 1-file cycle: `src/components/ui/dialog.tsx -> src/components/ui/dialog.tsx`
- 1-file cycle: `src/components/ui/switch.tsx -> src/components/ui/switch.tsx`
- 1-file cycle: `src/components/ui/checkbox.tsx -> src/components/ui/checkbox.tsx`
- 1-file cycle: `src/components/ui/popover.tsx -> src/components/ui/popover.tsx`
- 1-file cycle: `src/components/ui/select.tsx -> src/components/ui/select.tsx`
- 1-file cycle: `src/components/ui/avatar.tsx -> src/components/ui/avatar.tsx`
- 1-file cycle: `src/components/ui/scroll-area.tsx -> src/components/ui/scroll-area.tsx`
- 1-file cycle: `src/components/ui/tooltip.tsx -> src/components/ui/tooltip.tsx`
- 1-file cycle: `src/components/ui/accordion.tsx -> src/components/ui/accordion.tsx`
- 1-file cycle: `src/components/ui/radio-group.tsx -> src/components/ui/radio-group.tsx`
- 1-file cycle: `src/components/ui/separator.tsx -> src/components/ui/separator.tsx`

## Communities (74 total, 14 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.06
Nodes (67): GET(), GET(), POST(), requireUser(), GET(), AdminClient, advanceCurrentNodeKey(), advanceFromNodeKey() (+59 more)

### Community 1 - "Community 1"
Cohesion: 0.05
Nodes (55): POST(), AddNodeButton(), FlowBuilder(), CanvasAddNodeButton(), FlowCanvas(), FlowCanvasInner(), NodeData, FlowEditorShell() (+47 more)

### Community 2 - "Community 2"
Cohesion: 0.06
Nodes (52): DashboardPage(), deltaLabel(), RangeDays, ActivityFeed(), ActivityFeedProps, KIND_THEME, KindTheme, PAGE_SIZES (+44 more)

### Community 3 - "Community 3"
Cohesion: 0.13
Nodes (44): DELETE(), GET(), POST(), DELETE(), GET(), GET(), ProfileRow, DELETE() (+36 more)

### Community 4 - "Community 4"
Cohesion: 0.07
Nodes (40): Tab, AiPlayground(), Turn, ContactDetailViewProps, ContactFormProps, ContactSidebar(), ContactSidebarProps, TemplateSendValues (+32 more)

### Community 5 - "Community 5"
Cohesion: 0.07
Nodes (41): ContactOutcome, ContactRow, findOrCreateContact(), findOrCreateConversation(), flagBroadcastReplyIfAny(), handleReaction(), handleStatusUpdate(), isValidStatusTransition() (+33 more)

### Community 6 - "Community 6"
Cohesion: 0.10
Nodes (27): eslintConfig, POST(), POST(), supabaseAdmin(), DispatchArgs, dispatchInboundToAiReply(), ARGS, h (+19 more)

### Community 7 - "Community 7"
Cohesion: 0.06
Nodes (23): abort(), abortOnCannotGrowMemory(), addOnPostRun(), addOnPreRun(), addRunDependency(), assert(), callRuntimeCallbacks(), createWasm() (+15 more)

### Community 8 - "Community 8"
Cohesion: 0.11
Nodes (40): BroadcastResult, POST(), engineSendTemplate(), engineSendText(), SendInput, SendTemplateArgs, SendTextArgs, sendViaMeta() (+32 more)

### Community 9 - "Community 9"
Cohesion: 0.07
Nodes (39): ForgotPasswordPage(), LoginPageInner(), SignupPageInner(), ContactsPage(), DashboardShell(), DashboardShellInner(), metadata, NotificationsPage() (+31 more)

### Community 10 - "Community 10"
Cohesion: 0.12
Nodes (31): SPEC_DEFAULT_STAGES, FAIL_COPY, PeekFail, PeekOk, PeekResult, ROLE_LABEL, AudienceConfig, CustomFieldsManagerProps (+23 more)

### Community 11 - "Community 11"
Cohesion: 0.05
Nodes (40): NewRecipient, GET(), DeleteMessageTemplateArgs, downloadMedia(), DownloadMediaArgs, EditMessageTemplateArgs, EditMessageTemplateResult, getMediaUrl() (+32 more)

### Community 12 - "Community 12"
Cohesion: 0.06
Nodes (26): ContactWithTags, ADDABLE_STEPS, AgentSelect(), ApiStep, AutomationResources, BranchColumn(), ContactFieldSelect(), DealPipelineFields() (+18 more)

### Community 13 - "Community 13"
Cohesion: 0.17
Nodes (19): KEY_PLACEHOLDER, PROVIDER_LABEL, AiKnowledgeCard(), DocSummary, EditTarget, ApiKey, ALLOWED_MIME, SettingsPanelHead() (+11 more)

### Community 14 - "Community 14"
Cohesion: 0.09
Nodes (25): contactFields, MEDIA_HEADER_TYPES, MediaHeaderType, SAMPLE_CONTACT, VariableMapping, VariableType, NextNodeRow(), NodeKeySelect() (+17 more)

### Community 15 - "Community 15"
Cohesion: 0.10
Nodes (27): DELETE(), EDITABLE_STATUSES, isDryRun(), PATCH(), buildUpsertRow(), POST(), upsertTemplateRow(), deleteMessageTemplate() (+19 more)

### Community 16 - "Community 16"
Cohesion: 0.06
Nodes (31): NewBroadcastPage(), steps, categoryColors, Step1ChooseTemplate(), Step1Props, AudienceConfig, audienceOptions, AudienceType (+23 more)

### Community 17 - "Community 17"
Cohesion: 0.09
Nodes (27): AutomationCard(), AutomationsPage(), TEMPLATE_ICON, TEMPLATE_ORDER, ConversationItem(), ConversationItemProps, FILTER_OPTIONS, InboxFilter (+19 more)

### Community 18 - "Community 18"
Cohesion: 0.12
Nodes (28): GET(), POST(), uid(), supabaseAdmin(), appendResults(), AutomationContext, evaluateCondition(), executeAutomation() (+20 more)

### Community 19 - "Community 19"
Cohesion: 0.11
Nodes (23): BroadcastDetailPage(), FunnelStep, RECIPIENT_STATUSES, StatCardProps, percent(), RateCell(), Table(), TableBody() (+15 more)

### Community 20 - "Community 20"
Cohesion: 0.13
Nodes (24): inter, metadata, viewport, ModeToggle(), AppearancePanel(), ModeCard(), ThemeCard(), noopSubscribe() (+16 more)

### Community 21 - "Community 21"
Cohesion: 0.12
Nodes (21): GET(), InboxPage(), ConversationList(), ConversationListProps, MessageThreadProps, RealtimeEvent, useRealtime(), UseRealtimeOptions (+13 more)

### Community 22 - "Community 22"
Cohesion: 0.20
Nodes (21): POST(), GET(), PATCH(), POST(), POST(), GET(), ApiContact, ContactError (+13 more)

### Community 23 - "Community 23"
Cohesion: 0.10
Nodes (22): NodeCard(), ADD_NODE_TYPES, FlowNodeCard(), NODE_TYPES, NodeEditSheet(), slotColor(), nodeColors, NodeIconChip() (+14 more)

### Community 24 - "Community 24"
Cohesion: 0.10
Nodes (17): MessageActions(), MessageBubble(), MessageBubbleProps, MessageReactions(), MessageReactionsProps, ReactionGroup, groupMessagesByDate(), MessageThread() (+9 more)

### Community 25 - "Community 25"
Cohesion: 0.09
Nodes (23): BarChart, BarChartEventProps, BarChartProps, BaseEventProps, ChartLegend(), ChartTooltipProps, deepEqual(), HasScrollProps (+15 more)

### Community 26 - "Community 26"
Cohesion: 0.15
Nodes (22): DELETE(), GET(), PATCH(), requireUser(), GET(), POST(), BuilderStepInput, BuilderStepNode (+14 more)

### Community 27 - "Community 27"
Cohesion: 0.15
Nodes (17): GET(), DELETE(), GET(), POST(), resolveAccountId(), supabaseAdmin(), GET(), POST() (+9 more)

### Community 28 - "Community 28"
Cohesion: 0.13
Nodes (19): ImportModal(), ImportModalProps, PreviewCell(), truncateFilename(), dedupeByPhone(), ExistingContact, isExactMatch(), normalizeKey() (+11 more)

### Community 29 - "Community 29"
Cohesion: 0.09
Nodes (22): StatusBadge(), StepRow(), ExecuteArgs, templateStatusConfig, TemplateStatusDisplay, Account, Automation, AutomationLog (+14 more)

### Community 30 - "Community 30"
Cohesion: 0.19
Nodes (21): BroadcastsPage(), RequireRole(), RequireRoleProps, AccountSummary, AuthContext, AuthContextValue, Profile, CanAction (+13 more)

### Community 31 - "Community 31"
Cohesion: 0.17
Nodes (21): collectVariableSlots(), buildBodyComponent(), buildButtonComponent(), buildHeaderComponent(), buildSendComponents(), buttonNeedsSendParam(), MetaSendComponent, MetaSendParameter (+13 more)

### Community 32 - "Community 32"
Cohesion: 0.13
Nodes (21): Accordion(), AccordionContent(), AccordionItem(), AccordionTrigger(), Alert(), AlertAction(), AlertDescription(), AlertTitle() (+13 more)

### Community 33 - "Community 33"
Cohesion: 0.15
Nodes (16): EDITABLE_ROLES, Invitation, Member, ROLE_META, ChipVariant, SettingsChip(), StatusDot(), VARIANTS (+8 more)

### Community 34 - "Community 34"
Cohesion: 0.09
Nodes (21): aliases, components, hooks, lib, ui, utils, iconLibrary, menuAccent (+13 more)

### Community 35 - "Community 35"
Cohesion: 0.09
Nodes (22): dependencies, @base-ui/react, class-variance-authority, clsx, @dagrejs/dagre, date-fns, @dnd-kit/core, @dnd-kit/sortable (+14 more)

### Community 36 - "Community 36"
Cohesion: 0.15
Nodes (16): SeedRow, AutomationBuilder(), BuilderInitial, BuilderStep, fromServerSteps(), ServerStepNode, StepListProps, DispatchInput (+8 more)

### Community 37 - "Community 37"
Cohesion: 0.11
Nodes (16): describeTrigger(), FlowCard(), FlowRow, FlowsPage(), STATUS_COLORS, STATUS_LABELS, TEMPLATE_ICONS, TemplateSummary (+8 more)

### Community 38 - "Community 38"
Cohesion: 0.23
Nodes (15): getBaseUrl(), isHostAllowed(), parseAllowedHosts(), POST(), GET(), getClientIp(), getClientIp(), POST() (+7 more)

### Community 39 - "Community 39"
Cohesion: 0.23
Nodes (13): EmbeddingResponse, embedTexts(), toVectorLiteral(), AnthropicResponse, generateAnthropic(), normalizeForAnthropic(), generateOpenAi(), OpenAiResponse (+5 more)

### Community 40 - "Community 40"
Cohesion: 0.10
Nodes (19): compilerOptions, allowJs, esModuleInterop, incremental, isolatedModules, jsx, lib, module (+11 more)

### Community 41 - "Community 41"
Cohesion: 0.22
Nodes (13): GET(), GET(), findActiveKeyByHash(), getAccountName(), touchLastUsed(), ApiErrorCode, forbidden(), rateLimited() (+5 more)

### Community 42 - "Community 42"
Cohesion: 0.27
Nodes (13): DELETE(), GET(), PATCH(), POST(), ok(), ApiWebhookEndpoint, generateWebhookSecret(), normalizeWebhookUrl() (+5 more)

### Community 43 - "Community 43"
Cohesion: 0.30
Nodes (12): GET(), sanitizeSearch(), GET(), GET(), buildPage(), Cursor, decodeCursor(), encodeCursor() (+4 more)

### Community 44 - "Community 44"
Cohesion: 0.17
Nodes (14): ComposerMediaKind, formatDuration(), MediaDraft, MediaDraftPreview(), MessageComposer(), MessageComposerProps, PICKER_ACCEPT, ReplyDraft (+6 more)

### Community 45 - "Community 45"
Cohesion: 0.21
Nodes (12): PRESENCE_DOT_CLASS, PresenceDot(), PresenceMap, UsePresenceResult, derivePresence(), formatLastSeen(), presenceLabel(), PresenceRow (+4 more)

### Community 46 - "Community 46"
Cohesion: 0.12
Nodes (15): author, bugs, url, description, engines, node, homepage, keywords (+7 more)

### Community 47 - "Community 47"
Cohesion: 0.18
Nodes (10): generateApiKey(), GeneratedApiKey, hashApiKey(), looksLikeApiKey(), timingSafeHexEqual(), ApiKeyRow, ApiError, expectApiError() (+2 more)

### Community 48 - "Community 48"
Cohesion: 0.21
Nodes (11): CustomFieldsManager(), MessageActionsProps, QUICK_EMOJIS, GatedButton(), GatedButtonProps, Popover(), PopoverContent(), PopoverDescription() (+3 more)

### Community 49 - "Community 49"
Cohesion: 0.24
Nodes (10): extractSampleValues(), MetaButton, MetaTemplate, MetaTemplateComponent, normalizeCategory(), normalizeQualityScore(), parseButtons(), POST() (+2 more)

### Community 50 - "Community 50"
Cohesion: 0.17
Nodes (12): devDependencies, eslint, eslint-config-next, prettier, prettier-plugin-tailwindcss, tailwindcss, @tailwindcss/postcss, @types/node (+4 more)

### Community 51 - "Community 51"
Cohesion: 0.21
Nodes (9): findOrCreateConversation(), POST(), SendSupabase, CONTACT, conversationInserts, messageInserts, postContactTemplate(), { sendTemplateMessage } (+1 more)

### Community 52 - "Community 52"
Cohesion: 0.22
Nodes (6): ContactRow, Script, SendMessageError, SendMessageParams, expectSendError(), noDb()

### Community 53 - "Community 53"
Cohesion: 0.20
Nodes (10): scripts, build, dev, format, format:check, lint, start, test (+2 more)

### Community 54 - "Community 54"
Cohesion: 0.31
Nodes (8): SettingsRail(), isSection(), RAIL_GROUPS, resolveSection(), SECTION_META, SectionMeta, SETTINGS_SECTIONS, SettingsSection

### Community 55 - "Community 55"
Cohesion: 0.25
Nodes (7): EVENT_COLOR, EventLine(), EventRow, RunCard(), RunRow, STATUS_META, summarizePayload()

### Community 56 - "Community 56"
Cohesion: 0.46
Nodes (6): DELETE(), GET(), PUT(), PutBody, requireOwnership(), supabaseAdmin()

### Community 57 - "Community 57"
Cohesion: 0.46
Nodes (6): API_SCOPES, ApiScope, hasScope(), isApiScope(), normalizeScopes(), SCOPE_DESCRIPTIONS

### Community 58 - "Community 58"
Cohesion: 0.29
Nodes (7): overrides, @babel/core, fast-uri, hono, ip-address, js-yaml, postcss

## Knowledge Gaps
- **427 isolated node(s):** `$schema`, `style`, `rsc`, `tsx`, `config` (+422 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **14 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `cn()` connect `Community 32` to `Community 1`, `Community 2`, `Community 4`, `Community 9`, `Community 10`, `Community 12`, `Community 13`, `Community 14`, `Community 17`, `Community 19`, `Community 20`, `Community 21`, `Community 23`, `Community 24`, `Community 25`, `Community 28`, `Community 29`, `Community 33`, `Community 37`, `Community 44`, `Community 45`, `Community 48`, `Community 54`, `Community 55`?**
  _High betweenness centrality (0.118) - this node is a cross-community bridge._
- **Why does `chunkText()` connect `Community 67` to `Community 3`, `Community 6`, `Community 7`?**
  _High betweenness centrality (0.044) - this node is a cross-community bridge._
- **Why does `useAuth()` connect `Community 9` to `Community 33`, `Community 2`, `Community 4`, `Community 37`, `Community 10`, `Community 13`, `Community 45`, `Community 16`, `Community 17`, `Community 24`, `Community 28`, `Community 30`?**
  _High betweenness centrality (0.041) - this node is a cross-community bridge._
- **What connects `$schema`, `style`, `rsc` to the rest of the system?**
  _427 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.05570745044429255 - nodes in this community are weakly interconnected._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.053923541247484906 - nodes in this community are weakly interconnected._
- **Should `Community 2` be split into smaller, more focused modules?**
  _Cohesion score 0.062111801242236024 - nodes in this community are weakly interconnected._