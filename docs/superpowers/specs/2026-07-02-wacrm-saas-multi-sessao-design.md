# WACRM SaaS Multi-Sessao Design

## Objetivo

Transformar o WACRM atual em um SaaS multi-tenant onde uma conta/empresa pode ter varios usuarios e varias sessoes de WhatsApp. Cada sessao representa um WhatsApp conectado e possui seus proprios dados operacionais: contatos, conversas, mensagens, dashboard, automacoes e CRM.

O sistema deve manter compatibilidade incremental com a arquitetura atual, permitir Evolution API V2 e Meta Cloud API por sessao, e incluir um painel super admin para operacao manual e suporte.

## Decisoes Aprovadas

- A migracao sera incremental, com compatibilidade com o modelo atual.
- Uma conta/empresa pode ter varios usuarios.
- Todo usuario da conta ve todas as sessoes da conta na primeira versao.
- Permissoes continuam no nivel da conta: owner, admin, agent e viewer.
- Cada sessao de WhatsApp possui contatos separados.
- O mesmo numero em duas sessoes diferentes vira dois contatos independentes.
- Cada sessao possui seu proprio CRM, conversas, mensagens, automacoes e dashboard.
- Flows compartilhados serao modelos centrais da conta, ativados por sessao com pequenos overrides.
- O usuario escolhe o provider ao criar/iniciar uma sessao: Evolution API V2 ou Meta Cloud API.
- O provider de uma sessao nao deve ser alterado depois que ela tiver historico; trocar provider exige criar nova sessao.
- A arquitetura deve ser multi-provider, com Evolution API V2 como provider principal e Meta Cloud API preservado.
- O super admin pode impersonar uma conta, com motivo obrigatorio, aviso visual e auditoria.
- A primeira versao tera o plano Starter: 1 usuario, 3 sessoes, mensagens ilimitadas.
- O modelo de planos e limites deve nascer preparado para planos futuros.

## Fora Do Escopo Inicial

- Billing completo.
- Checkout ou integracao com Stripe.
- Permissao granular por sessao.
- Transferencia de dados entre providers.
- Mesclar contatos iguais entre sessoes.
- Cobrar por mensagens.
- Reescrever toda a interface de uma vez.

## Modelo Conceitual

```text
accounts
  -> profiles / members
  -> account_subscriptions
  -> whatsapp_sessions
       -> contacts
       -> conversations
       -> messages
       -> pipelines
       -> deals
       -> automations
       -> broadcasts
       -> dashboard metrics
  -> flow_blueprints
       -> session_flow_bindings
```

## Tenancy

`account_id` continua sendo o limite principal de tenant. Todas as tabelas operacionais devem manter `account_id`, mesmo quando tambem tiverem `whatsapp_session_id`.

Motivos:

- Simplifica RLS.
- Facilita debug.
- Evita joins obrigatorios em toda query.
- Permite dashboards agregados por conta.
- Preserva compatibilidade com a arquitetura atual.

`whatsapp_session_id` passa a ser o limite operacional dentro da conta.

## Sessoes De WhatsApp

Criar uma entidade nova para substituir o conceito de configuracao unica por conta.

Tabela alvo:

```text
whatsapp_sessions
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

Providers:

```text
evolution_v2
meta_cloud
```

Statuses:

```text
disconnected
connecting
connected
error
suspended
```

Na migracao inicial, cada conta existente deve receber uma sessao default baseada em `whatsapp_config`.

## Planos E Limites

Criar modelo simples desde o inicio:

```text
plans
  id
  code
  name
  max_users
  max_sessions
  max_messages_monthly
  is_active
  created_at
  updated_at

account_subscriptions
  id
  account_id
  plan_id
  status
  current_period_start
  current_period_end
  created_at
  updated_at
```

Plano inicial:

```text
code: starter
name: Starter
max_users: 1
max_sessions: 3
max_messages_monthly: null
```

`null` em `max_messages_monthly` significa mensagens ilimitadas.

Limites aplicados na primeira versao:

- Bloquear convite/criacao de membro acima de 1 usuario no Starter.
- Bloquear criacao de sessao acima de 3 sessoes no Starter.
- Nao limitar mensagens.

## Usuarios E Permissoes

O modelo atual de membros por `profiles.account_id` sera mantido.

Regras:

- `owner`: controle total da conta.
- `admin`: gerencia membros, sessoes, configuracoes, templates e flows compartilhados.
- `agent`: opera inbox, contatos, mensagens, CRM, automacoes operacionais.
- `viewer`: visualiza dados e dashboards.

Na primeira versao, nao havera permissao por sessao. Se o usuario pertence a conta, ele pode visualizar todas as sessoes da conta conforme a role da conta.

## Dados Por Sessao

As seguintes entidades devem passar a carregar `whatsapp_session_id`:

- contacts
- conversations
- messages
- message_reactions
- pipelines
- pipeline_stages
- deals
- broadcasts
- broadcast_recipients
- automations
- automation_steps
- automation_logs
- automation_pending_executions
- flow runs e eventos de execucao
- message_templates, quando o template depender de provider/WABA/sessao

Regra de contato:

```text
unique(account_id, whatsapp_session_id, phone_normalized)
```

Isso permite que o mesmo telefone exista em sessoes diferentes com historicos e CRM independentes.

## Flows Compartilhados

Separar flow em dois conceitos:

```text
flow_blueprints
  account_id
  name
  description
  definition
  status
  created_by
  updated_by

session_flow_bindings
  account_id
  whatsapp_session_id
  flow_blueprint_id
  status
  trigger_config
  overrides
```

O blueprint e o modelo central da conta. O binding ativa o flow em uma sessao especifica.

Overrides permitidos na primeira versao:

- status ativo/inativo por sessao.
- mensagem inicial.
- tags aplicadas.
- pipeline/stage destino.
- usuario responsavel padrao.
- fallback humano.

## WhatsApp Provider Layer

Criar uma camada comum para providers.

Estrutura conceitual:

```text
src/lib/whatsapp/providers/
  types.ts
  registry.ts
  meta-cloud-provider.ts
  evolution-v2-provider.ts
```

Interface conceitual:

```text
connectSession(session)
disconnectSession(session)
getConnectionStatus(session)
sendText(session, payload)
sendMedia(session, payload)
sendTemplate(session, payload)
sendReaction(session, payload)
normalizeWebhook(payload)
```

O restante do app deve depender dessa interface, nao diretamente de Meta ou Evolution.

## Evolution API V2

Evolution API V2 sera o provider principal para novas sessoes.

Responsabilidades:

- Criar/registrar instancia.
- Exibir QR code.
- Consultar status.
- Enviar texto.
- Enviar midia.
- Receber webhooks.
- Normalizar eventos recebidos.
- Mapear IDs externos para mensagens internas.
- Desconectar/remover instancia.

Eventos externos devem virar eventos internos:

```text
evolution.message.received -> internal.message.received
evolution.message.status -> internal.message.status_updated
evolution.connection.update -> internal.session.status_changed
```

## Meta Cloud API

Meta Cloud API sera preservada como provider compativel.

Responsabilidades:

- Validar token, WABA e phone number ID.
- Registrar numero quando aplicavel.
- Sincronizar templates.
- Receber webhook Meta atual.
- Enviar mensagens e templates.

O codigo atual em `src/lib/whatsapp/meta-api.ts` deve ser encapsulado dentro de um provider Meta, e nao removido de imediato.

## Webhooks

O sistema deve aceitar webhooks por provider e normalizar antes de tocar dominios internos.

Fluxo alvo:

```text
provider webhook
  -> validar assinatura/token
  -> resolver whatsapp_session
  -> normalizar evento
  -> salvar contato/conversa/mensagem/status
  -> disparar flows
  -> disparar automacoes
  -> disparar IA
  -> disparar webhooks publicos
```

Os payloads de webhooks publicos devem incluir:

- account_id
- whatsapp_session_id
- session name
- provider
- contact_id
- conversation_id
- message_id

## Inbox, CRM E Dashboard

O app deve ter seletor de sessao em areas operacionais.

Views alvo:

- Dashboard geral da conta: agregado de todas as sessoes.
- Dashboard da sessao: apenas dados da sessao selecionada.
- Inbox: lista por sessao selecionada.
- Contatos: contatos da sessao selecionada.
- Pipelines/CRM: pipelines e deals da sessao selecionada.
- Broadcasts: criados e enviados por sessao.
- Automacoes: criadas/ativas por sessao.

Na primeira fase visual, a experiencia pode iniciar sempre pela sessao default e adicionar seletor depois que os dados estiverem migrados.

## Super Admin

Criar area separada:

```text
/super-admin
/super-admin/accounts
/super-admin/accounts/[id]
/super-admin/sessions
/super-admin/users
/super-admin/system
```

Tabela:

```text
super_admin_users
  user_id
  role
  created_at
```

Capacidades:

- Listar contas.
- Ver detalhes de uma conta.
- Ver membros.
- Ver sessoes.
- Suspender conta.
- Suspender sessao.
- Forcar desconexao/reconexao de sessao.
- Transferir owner manualmente.
- Ver logs de webhook.
- Ver erros de envio.
- Impersonar conta com motivo obrigatorio.

Auditoria:

```text
audit_logs
  id
  account_id
  actor_user_id
  actor_type
  action
  target_type
  target_id
  reason
  metadata
  created_at
```

Impersonation deve exibir aviso visual persistente enquanto ativa.

## RLS Alvo

Regras de alto nivel:

- Usuarios autenticados so acessam contas onde `profiles.account_id = account_id`.
- Dados de sessao validam membership na conta.
- Escrita operacional exige role minima conforme dominio.
- Configuracao de sessao exige `admin+`.
- Criacao de sessao exige plano ativo e limite disponivel.
- Super admin nao deve depender de RLS de usuario comum; rotas server-side devem validar super admin e usar service role.

Como a V1 nao tera permissao por sessao, a funcao central pode continuar account-based:

```text
is_account_member(account_id, min_role)
```

Futuramente, se precisar permissao por sessao, adicionar:

```text
is_session_member(session_id, min_role)
```

## Migracao Incremental

### Fase 1: Fundacao SaaS

- Criar `plans`.
- Criar `account_subscriptions`.
- Criar `whatsapp_sessions`.
- Criar sessao default por conta existente.
- Migrar dados existentes para a sessao default.
- Aplicar limites Starter.

### Fase 2: Dados Por Sessao

- Adicionar `whatsapp_session_id` aos dominios operacionais.
- Ajustar queries para filtrar por sessao.
- Manter fallback para sessao default durante transicao.

### Fase 3: Provider Layer

- Criar interface comum de provider.
- Encapsular Meta Cloud API como provider.
- Criar Evolution API V2 provider.
- Adaptar envio manual para usar provider.

### Fase 4: Inbox E CRM Multi-Sessao

- Adicionar seletor de sessao.
- Ajustar inbox.
- Ajustar contatos.
- Ajustar pipelines/deals.
- Ajustar dashboard.

### Fase 5: Automacoes, Broadcasts E Flows

- Adaptar automacoes por sessao.
- Adaptar broadcasts por sessao.
- Criar flow blueprints.
- Criar session flow bindings.
- Adaptar engine de flows.

### Fase 6: Webhooks Multi-Provider

- Normalizar webhooks Meta.
- Adicionar webhooks Evolution.
- Resolver sessao por identificador externo.
- Salvar logs de webhook por sessao.

### Fase 7: Super Admin

- Criar tabela de super admins.
- Criar rotas e telas.
- Criar audit logs.
- Implementar impersonation auditado.

### Fase 8: Comercial Futuro

- Criar planos Pro/Business.
- Adicionar billing.
- Adicionar limites avancados.
- Adicionar metricas de uso.

## Criterios De Aceite Da Transformacao

- Uma conta pode criar ate 3 sessoes no plano Starter.
- Uma conta Starter nao pode ter mais de 1 usuario.
- Uma sessao pode ser Evolution API V2 ou Meta Cloud API.
- Cada sessao tem contatos independentes.
- Cada sessao tem conversas e mensagens independentes.
- Dashboard pode mostrar dados por sessao e agregado da conta.
- Automacoes podem rodar por sessao.
- CRM/pipelines sao separados por sessao.
- Um flow compartilhado pode ser ativado em mais de uma sessao.
- Webhooks inbound resolvem corretamente a sessao.
- Webhooks publicos incluem informacoes da sessao.
- Super admin consegue ver contas, sessoes e usuarios.
- Impersonation exige motivo e gera audit log.

## Riscos Principais

- Queries antigas sem filtro de `whatsapp_session_id` misturarem dados.
- RLS incompleto permitir acesso cross-account.
- Webhook Evolution e Meta gerarem eventos diferentes demais sem normalizacao forte.
- Templates Meta e mensagens Evolution terem capacidades distintas.
- Engines de automacao e flows assumirem uma unica configuracao WhatsApp por conta.
- Dashboards agregarem dados duplicados durante migracao.

## Ordem Recomendada

Comecar por schema e compatibilidade:

1. Criar planos e limites.
2. Criar `whatsapp_sessions`.
3. Gerar sessao default para dados atuais.
4. Migrar entidades para `whatsapp_session_id`.
5. Depois criar a camada provider.

Essa ordem mantem o produto atual rodando enquanto o SaaS multi-sessao nasce por baixo.
