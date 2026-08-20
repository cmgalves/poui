---
applyTo: '**/*.prw,**/*.tlpp,**/*.prx,**/*.csv'
description: Conta linhas por tabela do Dicionario SX (apos ingest-sx)
---

<!-- plugadvpl-instructions-version: 0.31.0 -->
<!-- plugadvpl-skill: sx-status -->

# `uvx plugadvpl@0.31.0 sx-status`

Mostra contadores por tabela do Dicionário SX no índice:
`tabelas` (SX2), `campos` (SX3), `indices` (SIX), `gatilhos` (SX7),
`parametros` (SX6), `perguntas` (SX1), `tabelas_genericas` (SX5),
`relacionamentos` (SX9), `pastas` (SXA), `consultas` (SXB),
`grupos_campo` (SXG).

Sanity check rápido depois de `uvx plugadvpl@0.31.0 ingest-sx` — confere que cada CSV
foi ingerido com contagem razoável.

## Uso

```
uvx plugadvpl@0.31.0 sx-status
```

Sem argumentos.

## Execucao

```bash
uvx plugadvpl@0.31.0 sx-status
```

## Saida

Uma linha por tabela com `rows`. Se nenhum SX foi ingerido ainda
(`sx_ingerido=false` no meta), a saída sugere rodar `ingest-sx`.

## Proximos passos sugeridos

- `uvx plugadvpl@0.31.0 ingest-sx <pasta-csv>` — se contagens zeradas ou desatualizadas
- `uvx plugadvpl@0.31.0 impacto A1_COD` — killer feature contra um campo conhecido
- `uvx plugadvpl@0.31.0 doctor` — diagnóstico geral do índice
