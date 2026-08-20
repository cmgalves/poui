---
applyTo: '**/*.prw,**/*.tlpp,**/*.prx,**/*.csv'
description: Cruza referencias de um campo SX3 entre fontes, SX3, SX7 e SX1 (killer feature v0.3.0)
---

<!-- plugadvpl-instructions-version: 0.31.0 -->
<!-- plugadvpl-skill: impacto -->

# `uvx plugadvpl@0.31.0 impacto`

**Killer feature do v0.3.0.** Em segundos, para um campo SX3 arbitrário, lista
TODA a cadeia de impacto:

- Fontes `.prw`/`.tlpp` que mencionam o campo (com alias `A1_COD` ou `SA1->A1_COD`)
- Validações SX3 que dependem dele (X3_VALID, X3_WHEN, X3_VLDUSER, X3_RELACAO)
- Gatilhos SX7 onde aparece como origem ou destino
- Perguntas SX1 que o referenciam (X1_VALID, X1_DEF01..X1_DEF99)

Requer `uvx plugadvpl@0.31.0 ingest-sx` rodado antes.

## Uso

```
uvx plugadvpl@0.31.0 impacto <campo> [--depth 1..3]
```

## Argumento + opcao

- `<campo>` — nome do campo SX3 (ex: `A1_COD`, `B1_GRUPO`, `D2_ITEM`).
  Case-insensitive.
- `--depth N` (default `1`) — quantos níveis de cadeia SX7 seguir
  (1 = só os gatilhos diretos; 3 = cascata completa). `1..3`.

## Execucao

```bash
uvx plugadvpl@0.31.0 impacto $ARGUMENTS
```

## Exemplos

- `uvx plugadvpl@0.31.0 impacto A1_COD` — todo o impacto direto do código do cliente
- `uvx plugadvpl@0.31.0 impacto B1_GRUPO --depth 3` — cadeia completa de gatilhos a partir
  do grupo de produto
- `uvx plugadvpl@0.31.0 impacto D2_QUANT -d 2` — quantidade da nota saída, 2 níveis

## Saida

Linhas com colunas `tipo`, `local`, `contexto`, `severidade`:

- `tipo` ∈ {`fonte`, `sx3-valid`, `sx3-init`, `sx3-when`, `sx7-origem`,
  `sx7-destino`, `sx1-pergunta`, ...}
- `local` — arquivo:linha ou `SX:<tabela>` ou `SX1:<grupo>`
- `contexto` — snippet curto do trecho que casou
- `severidade` — `info`, `warning`, `critical` quando aplicável

## Precisao por tipo (v0.3.17+)

Detalhe importante pra IA/usuario: **rows do tipo `fonte` usam substring**
(`LIKE '%X%'`), enquanto SX3/SX7/SX1 usam **word boundary** (`\bX\b`).

Motivo: codigo pode legitimamente referenciar um campo dentro de string
maior (`cExpr := "SA1->A1_COD"`); limitar `fonte` com boundary derrubaria
matches reais. Para nomes de campo SX (regra/validacao/init), boundary
elimina falsos positivos massivos (v0.3.17 #3 — `BA1_CODEMP` matchando
busca de `A1_COD`).

**Implicacao pratica:** rodar `impacto A1_COD` em campo de prefixo curto/
comum pode retornar `fonte` rows que sejam substring legitima de OUTRO
campo no codigo. Se receber muitas linhas tipo `fonte` suspeitas, rode
`uvx plugadvpl@0.31.0 grep -m identifier "A1_COD"` para confirmar uso exato.

## Proximos passos sugeridos

- `uvx plugadvpl@0.31.0 gatilho <campo>` — só a cadeia SX7 (mais focada)
- `uvx plugadvpl@0.31.0 tables <tabela>` — usos da tabela onde o campo vive
- `uvx plugadvpl@0.31.0 callers U_XYZVALID` — se um VALID chama uma user-function
