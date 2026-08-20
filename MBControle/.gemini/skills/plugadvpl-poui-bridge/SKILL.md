---
name: plugadvpl-poui-bridge
description: Cruza chamadas REST do frontend Angular (HttpClient) com as rotas TLPP do Protheus (@Get/@Post) — rastreabilidade ponta-a-ponta front↔back
---

<!-- plugadvpl-gemini-version: 0.31.0 -->
<!-- plugadvpl-skill: poui-bridge -->

# `uvx plugadvpl@0.31.0 poui-bridge`

Lista os matches entre as chamadas REST do Angular (`HttpClient` e
`PoHttpClientService`) e as rotas REST do Protheus (anotações `@Get`/`@Post`
TLPP indexadas em `rest_endpoints`).

## Pré-requisito

1. `plugadvpl ingest-poui <dir-frontend>` — ingere projetos @po-ui/_ e extrai
   datasources REST: chamadas `HttpClient`/`PoHttpClientService` (`.ts`) **e** o
   binding `p-service-api`/`serviceApi` dos `po-page-dynamic-_` (`.html`/`.ts`).
2. `plugadvpl ingest` — indexa os fontes TLPP com as rotas `@Get`/`@Post`.

## Execução

```bash
uvx plugadvpl@0.31.0 --format md poui-bridge
```

## Colunas de saída

| Coluna  | Descrição                                 |
| ------- | ----------------------------------------- |
| `verbo` | Verbo HTTP (GET, POST, …)                 |
| `path`  | Path REST casado (ex: `/pedidos`)         |
| `front` | Arquivo TypeScript + linha da chamada     |
| `back`  | Fonte TLPP + função que implementa a rota |

## Relacionado

- Skill `ingest-poui` — ingere projetos PO UI e extrai datasources.
- Skill `ingest` — indexa fontes ADVPL/TLPP (inclui rotas REST).
