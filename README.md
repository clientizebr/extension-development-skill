# Clientize Extension Development Skill

Skill para o [Claude Code](https://claude.ai/code) que ensina como construir extensões (apps) para a plataforma [Clientize](https://clientize.com.br).

Quando ativa, o Claude Code sabe como:

- Estruturar um app para o App Store da Clientize
- Autenticar via OAuth (client_credentials) e Session Tokens (JWT)
- Usar a API REST v1 com scopes e workspace headers
- Receber e verificar webhooks com HMAC-SHA256
- Integrar UI via App Bridge SDK (CDN)
- Configurar extension points (sidebar, dashboard, aba do cliente)
- Seguir as boas práticas de segurança e design (shadcn/ui)

## Instalação rápida

```bash
curl -fsSL https://raw.githubusercontent.com/clientizebr/extension-development-skill/main/install.sh | bash
```

Isso instala a skill globalmente no Claude Code. Funciona em todos os seus projetos.

---

### Instalação manual

#### Opção 1: Por projeto (recomendado)

Clone dentro do diretório `.claude/skills/` do seu projeto:

```bash
cd seu-projeto
mkdir -p .claude/skills
git clone git@github.com:clientizebr/extension-development-skill.git .claude/skills/clientize-extension-development
```

Adicione ao `.gitignore` se não quiser commitar a skill:

```
.claude/skills/clientize-extension-development/
```

Ou commite junto com o projeto para que toda a equipe tenha acesso.

#### Opção 2: Global (todos os projetos)

Clone na pasta de skills pessoais do Claude Code:

```bash
git clone git@github.com:clientizebr/extension-development-skill.git ~/.claude/skills/clientize-extension-development
```

A skill estará disponível em todos os projetos que você abrir no Claude Code.

## Uso

A skill ativa automaticamente quando você menciona:

- "construir uma extensão para a Clientize"
- "criar um app para o App Store"
- "integrar com a API da Clientize"
- "usar o App Bridge"

Ou invoque manualmente:

```
/clientize-extension-development
```

## O que a skill ensina

| Tópico | Conteúdo |
|--------|----------|
| Arquitetura | Diagrama da plataforma, fluxo de instalação, separação de responsabilidades |
| Autenticação | client_credentials, session tokens, X-Clientize-Workspace-Id |
| API | Todos os endpoints, scopes, paginação, filtros, formato de resposta |
| Webhooks | 20+ eventos, verificação HMAC, payloads de exemplo |
| App Bridge | CDN script, toast(), navigate(), getContext(), getSessionToken() |
| Extension Points | sidebar-nav, dashboard-widget, customer-detail-tab |
| UI | Recomendação shadcn/ui, Tailwind CSS, dark mode |
| Padrões de código | Callback de instalação, fetch de dados, verificação de session token |
| Estrutura de projeto | Next.js com API routes, .env.local, páginas |

## MCP Server

A Clientize oferece um servidor MCP que o Claude Code pode usar para consultar a API, listar webhooks, e acessar dados reais do workspace durante o desenvolvimento.

Após instalar a skill, peça ao Claude Code:

```
Configure o MCP da Clientize com client_id X e client_secret Y
```

O Claude Code vai adicionar o servidor MCP no `settings.json` automaticamente. Depois disso, ele pode:

- Listar endpoints da API e scopes OAuth
- Consultar clientes, catálogo, cobranças do workspace
- Gerar estrutura de apps com o prompt `scaffold-extension`
- Diagnosticar problemas com webhooks

## Recursos

- [App Demo](https://github.com/clientizebr/app-demo) — App de exemplo funcional
- [Documentação](https://app.clientize.com.br/partners/docs) — Guias completos para parceiros
- [App Bridge CDN](https://app.clientize.com.br/js/app-bridge.js) — SDK JavaScript

## Atualização

```bash
cd .claude/skills/clientize-extension-development  # ou ~/.claude/skills/...
git pull
```

## Licença

[MIT](LICENSE)
