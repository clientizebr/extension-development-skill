---
name: clientize-extension-development
description: Use when building, debugging, or planning extensions (apps) for the Clientize platform. Activate when the user mentions building a Clientize extension, creating an app for the Clientize App Store, integrating with the Clientize API, or using the Clientize App Bridge. Also activate when working with files in test-extension-app/ or any project that integrates with Clientize.
---

# Building Clientize Extensions

You are helping build an extension (app) for the Clientize platform — a SaaS for billing, scheduling, customers, and financial management. Extensions run as **external apps** that communicate with Clientize via API, webhooks, and iframe embedding.

## Architecture Overview

```
┌─────────────────────────────────────────────┐
│              CLIENTIZE CORE                 │
│                                             │
│  API REST v1    OAuth2      Webhooks        │
│  /api/v1/*      (Passport)  (HMAC-signed)   │
│                                             │
│  App Store    App Bridge    Session Tokens   │
│  (install)    (iframe JS)   (JWT)           │
└─────────────────────────────────────────────┘
         │            │             │
         ▼            ▼             ▼
┌─────────────────────────────────────────────┐
│         EXTENSION (any stack)               │
│  Receives webhooks, calls API, renders UI   │
└─────────────────────────────────────────────┘
```

## Key Principles

1. **Extensions are external apps** — they run on the developer's server, not inside Clientize
2. **Any stack** — Node.js, Python, Laravel, whatever. Communication is HTTP only
3. **Workspace-scoped** — all data access is scoped to the workspace that installed the app
4. **Two auth mechanisms**: OAuth client_credentials for API access, Session Tokens (JWT) for iframe identity

## Installation Flow

When a tenant installs an extension:

1. Tenant clicks "Install" → modal shows permissions → clicks "Authorize and install"
2. Clientize creates the installation and POSTs to the extension's `redirect_uri`:
   ```json
   {
     "event": "app.installed",
     "workspace_id": 42,
     "installation_id": 7,
     "oauth_client_id": "019d...",
     "scopes": ["customers:read", "charges:write"]
   }
   ```
3. Headers include `X-Clientize-Signature` (HMAC-SHA256 with signing secret)
4. Extension stores workspace_id and uses client_credentials to get an API token

## Authentication

### API Access (backend-to-backend)

```bash
# Get access token
POST /oauth/token
{
  "grant_type": "client_credentials",
  "client_id": "...",
  "client_secret": "...",
  "scope": "customers:read charges:write"
}

# Use token with workspace header
GET /api/v1/customers
Authorization: Bearer <token>
X-Clientize-Workspace-Id: 42
```

**IMPORTANT**: Always include `X-Clientize-Workspace-Id` header. The token alone doesn't identify the workspace.

### Iframe Identity (frontend)

When the extension loads in the iframe, it receives `?session_token=<JWT>` in the URL. Verify it:

```bash
POST /api/v1/session/verify
{ "token": "eyJhbG..." }
# Returns: { data: { user_id, workspace_id, user: {...}, workspace: {...} } }
```

## API Reference

Base URL: `https://app.clientize.com.br/api/v1/`

### Endpoints

| Resource | Endpoints | Scopes |
|----------|-----------|--------|
| Customers | GET/POST/PUT/DELETE /customers | customers:read, customers:write |
| Catalog | GET/POST/PUT/DELETE /catalog-items, GET/POST /catalog-items/{id}/prices | catalog:read, catalog:write |
| Charges | GET/POST /charges | charges:read, charges:write |
| Subscriptions | GET/POST /subscriptions, POST /{id}/cancel,pause,resume | subscriptions:read, subscriptions:write |
| Coupons | GET/POST/PUT/DELETE /coupons | coupons:read, coupons:write |
| Payment Methods | GET /customers/{id}/payment-methods | payment_methods:read |
| Ledger | GET /ledger, GET /ledger/balance | ledger:read |
| Webhooks | GET/POST/PUT/DELETE /webhook-endpoints | webhooks:manage |

### Response Format

```json
// List
{ "data": [...], "meta": { "current_page": 1, "per_page": 25, "total": 150 } }

// Single
{ "data": { "id": 1, "name": "...", ... } }

// Error
{ "error": { "code": "validation_failed", "message": "...", "details": {...} } }
```

### Pagination & Filtering

```
GET /customers?page=2&per_page=25&sort=-created_at&filter[email]=joao@
```

## Webhooks

The extension receives webhooks at its registered URL. Always verify the `X-Clientize-Signature` header:

```javascript
const crypto = require('crypto');
const expected = 'sha256=' + crypto
  .createHmac('sha256', SIGNING_SECRET)
  .update(JSON.stringify(body))
  .digest('hex');
const valid = crypto.timingSafeEqual(Buffer.from(signature), Buffer.from(expected));
```

### Available Events

- `customer.created`, `customer.updated`, `customer.deleted`
- `charge.paid`, `charge.refunded`, `charge.payment_requested`, `charge.chargebacked`
- `subscription.created`, `subscription.cancelled`, `subscription.paused`, `subscription.resumed`
- `catalog_item.created`, `catalog_item.updated`, `catalog_item.deleted`
- `coupon.created`, `coupon.updated`
- `payment_method.created`
- `app.installed`, `app.uninstalled`
- `customer.data_request`, `customer.data_deletion` (LGPD mandatory)

## App Bridge SDK

Extensions that render UI inside Clientize use the App Bridge SDK loaded via CDN:

```html
<script src="https://app.clientize.com.br/js/app-bridge.js" defer></script>
<script>
  const app = Clientize.createApp();

  // Show toast in Clientize admin
  app.toast({ message: 'Saved!', type: 'success' });

  // Navigate Clientize admin
  app.navigate('/customers');

  // Get workspace/user context + session token
  const ctx = await app.getContext();
  // { workspace: { id, name }, user: { id, name, email }, session_token: "..." }

  // Get session token for backend verification
  const token = await app.getSessionToken();
</script>
```

**NEVER use `import` for App Bridge** — always use the CDN script tag. Clientize maintains the latest version.

## Extension Points

Extensions declare where they appear in the Clientize admin:

| Target | Where it appears |
|--------|-----------------|
| `sidebar-nav` | Item in the sidebar menu |
| `dashboard-widget` | Card on the dashboard |
| `customer-detail-tab` | Tab on the customer detail page |

Configured in the partner portal when creating/editing the app.

## UI Recommendations

- Use [shadcn/ui](https://ui.shadcn.com/) for consistency with Clientize's own UI
- Use Tailwind CSS
- Support dark mode (respect the user's theme preference)
- The iframe has full height: `h-[calc(100vh-4rem)]`

## Project Structure for a Next.js Extension

```
pages/
  index.js              # Main page loaded in iframe
  api/
    callback.js         # Receives installation POST from Clientize
    verify-session.js   # Verifies session token with Clientize API
    [...api-routes].js  # Your app's API routes
.env.local
  CLIENTIZE_URL=https://app.clientize.com.br
  CLIENTIZE_CLIENT_ID=...
  CLIENTIZE_CLIENT_SECRET=...
  CLIENTIZE_SIGNING_SECRET=...
```

## Common Patterns

### Verify installation callback

```javascript
// pages/api/callback.js
export default function handler(req, res) {
  const signature = req.headers['x-clientize-signature'];
  const expected = 'sha256=' + crypto
    .createHmac('sha256', process.env.CLIENTIZE_SIGNING_SECRET)
    .update(JSON.stringify(req.body))
    .digest('hex');

  if (!crypto.timingSafeEqual(Buffer.from(signature), Buffer.from(expected))) {
    return res.status(401).json({ error: 'Invalid signature' });
  }

  // Store workspace_id and installation_id
  // req.body.workspace_id, req.body.installation_id, req.body.oauth_client_id
  res.status(200).json({ ok: true });
}
```

### Get API token and fetch data

```javascript
// Server-side only
async function getClientizeData(workspaceId) {
  // 1. Get token
  const tokenRes = await fetch(`${CLIENTIZE_URL}/oauth/token`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      grant_type: 'client_credentials',
      client_id: process.env.CLIENTIZE_CLIENT_ID,
      client_secret: process.env.CLIENTIZE_CLIENT_SECRET,
      scope: 'customers:read',
    }),
  });
  const { access_token } = await tokenRes.json();

  // 2. Call API with workspace header
  const res = await fetch(`${CLIENTIZE_URL}/api/v1/customers?per_page=10`, {
    headers: {
      'Authorization': `Bearer ${access_token}`,
      'X-Clientize-Workspace-Id': String(workspaceId),
    },
  });
  return res.json();
}
```

### Authenticate iframe user

```javascript
// Frontend: get token from URL and send to your backend
const token = new URLSearchParams(window.location.search).get('session_token');
const res = await fetch('/api/verify-session', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ token }),
});
const { data } = await res.json();
// data.user.name, data.workspace.name, data.workspace_id
```

## MCP Server

A Clientize oferece um servidor MCP em `/mcp/developer` autenticado via OAuth. Quando conectado, o Claude Code pode consultar endpoints da API, eventos de webhook, scopes, e até dados reais do workspace do parceiro.

### Configurando o MCP no Claude Code

Quando o usuário pedir para configurar o MCP da Clientize, use a skill `update-config` para adicionar o servidor MCP no settings.json do projeto (`.claude/settings.json`) ou pessoal (`~/.claude/settings.json`):

```json
{
  "mcpServers": {
    "clientize": {
      "type": "url",
      "url": "https://app.clientize.com.br/mcp/developer",
      "headers": {
        "Authorization": "Bearer ACCESS_TOKEN_AQUI"
      }
    }
  }
}
```

O `ACCESS_TOKEN` é obtido via client_credentials grant:

```bash
curl -X POST https://app.clientize.com.br/oauth/token \
  -H "Content-Type: application/json" \
  -d '{
    "grant_type": "client_credentials",
    "client_id": "SEU_CLIENT_ID",
    "client_secret": "SEU_CLIENT_SECRET",
    "scope": "customers:read catalog:read charges:read"
  }'
```

### Tools disponíveis no MCP

| Tool | O que faz |
|------|-----------|
| `list-api-endpoints` | Lista todos os endpoints da API v1 |
| `list-webhook-events` | Lista todos os eventos de webhook |
| `describe-webhook-event` | Mostra payload de exemplo de um evento |
| `list-scopes` | Lista todos os scopes OAuth |
| `validate-webhook-signature` | Valida uma assinatura HMAC (debug) |
| `list-customers` | Lista clientes do workspace |
| `get-customer` | Detalhes de um cliente |
| `list-catalog-items` | Lista itens do catálogo |
| `list-charges` | Lista cobranças |
| `list-subscriptions` | Lista assinaturas |
| `get-ledger-balance` | Saldo do workspace |
| `create-customer` | Cria um cliente |
| `create-webhook-endpoint` | Registra um endpoint de webhook |

### Resources disponíveis no MCP

| Resource | URI |
|----------|-----|
| Referência da API | `clientize://docs/api-reference` |
| Eventos de Webhook | `clientize://docs/webhook-events` |
| Guia de Autenticação | `clientize://docs/authentication` |
| Primeiros Passos | `clientize://docs/getting-started` |

### Prompts disponíveis no MCP

| Prompt | O que faz |
|--------|-----------|
| `plan-extension` | Sugere scopes, webhooks e extension points para um app |
| `scaffold-extension` | Gera a estrutura inicial de um app |
| `debug-webhook` | Diagnostica problemas com webhooks |

## Reference

- App Demo: https://github.com/clientizebr/app-demo
- Partner Docs: https://app.clientize.com.br/partners/docs
- App Bridge CDN: https://app.clientize.com.br/js/app-bridge.js
- Install Skill: `curl -fsSL https://raw.githubusercontent.com/clientizebr/extension-development-skill/main/install.sh | bash`
