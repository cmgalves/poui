---
applyTo: '**/*.prw,**/*.tlpp,**/*.prx,**/*.apw'
description: Pesquisa texto/identificador/FTS no conteudo dos fontes ADVPL/.prw indexados pelo plugadvpl (Protheus)
---

<!-- plugadvpl-instructions-version: 0.31.0 -->
<!-- plugadvpl-skill: grep -->

# `uvx plugadvpl@0.31.0 grep`

Pesquisa por padrao no conteudo dos fontes indexados. Mais barato que `Grep` do Claude porque opera sobre SQLite + FTS5.

## Uso

```
uvx plugadvpl@0.31.0 grep <pattern> [--fts | --literal | --identifier]
```

## Modos

- `--fts` (default) — full-text search no FTS5 (tokens, prefixos)
- `--literal` — substring literal exata (LIKE)
- `--identifier` — casa identificadores ADVPL (respeitando boundaries de simbolos)

## Execucao

```bash
uvx plugadvpl@0.31.0 grep $ARGUMENTS
```

## Exemplos

- `uvx plugadvpl@0.31.0 grep "TCQuery"` — onde aparece TCQuery (FTS)
- `uvx plugadvpl@0.31.0 grep "RecLock" --literal` — substring exata
- `uvx plugadvpl@0.31.0 grep "U_PLUG001" --identifier` — identificador (evita falsos positivos)
- `uvx plugadvpl@0.31.0 grep "BeginSql alias"` — frase no FTS

## Saida

Para cada hit:

- arquivo:linha
- snippet com destaque do match

## Quando preferir vs Claude `Grep`

- Sempre que voce ja rodou `uvx plugadvpl@0.31.0 ingest` no projeto
- Para queries multi-termo (FTS5 faz boolean barato)
- Quando quer hits ordenados por relevancia

## Proximos passos sugeridos

- `uvx plugadvpl@0.31.0 arch <arquivo>` no arquivo mais relevante
- `uvx plugadvpl@0.31.0 find <termo>` se busca um simbolo (mais preciso)
