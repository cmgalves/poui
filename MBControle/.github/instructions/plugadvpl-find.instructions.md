---
applyTo: '**/*.prw,**/*.tlpp,**/*.prx,**/*.apw'
description: Pesquisa simbolos (funcoes, classes, metodos) no indice plugadvpl
---

<!-- plugadvpl-instructions-version: 0.31.0 -->
<!-- plugadvpl-skill: find -->

# `uvx plugadvpl@0.31.0 find`

Pesquisa simbolos (Function/Class/Method/Static Function/User Function) no indice.

## Uso

```
uvx plugadvpl@0.31.0 find <termo>
```

## Modos de busca

A query funciona em 3 modos automaticos:

1. **Exato** — quando `termo` casa exatamente com um nome de simbolo
2. **Prefixo** — quando `termo` casa com inicio de nomes (ex: `MaXXX` casa `MaXXX001`, `MaXXX002`)
3. **FTS** — pesquisa fulltext em nomes/assinaturas/comentarios (FTS5)

## Execucao

```bash
uvx plugadvpl@0.31.0 --format md find $termo
```

> **Para agente IA:** prefira `--format md`. Default `table` trunca colunas (`signature` larga vira `ti...`). Flag eh global, vem **antes** do subcomando.

## Exemplos

- `uvx plugadvpl@0.31.0 find U_PLUG001` — busca exata de funcao de usuario
- `uvx plugadvpl@0.31.0 find MaXXX` — busca por prefixo
- `uvx plugadvpl@0.31.0 find "atualiza cliente"` — busca FTS em comentarios/assinaturas

## Saida

Para cada match:

- nome do simbolo, tipo (Function/Class/Method/...)
- arquivo:linha
- assinatura quando disponivel

## Proximos passos sugeridos

- `uvx plugadvpl@0.31.0 callers <funcao>` — quem chama
- `uvx plugadvpl@0.31.0 callees <funcao>` — o que chama
- `uvx plugadvpl@0.31.0 arch <arquivo>` — visao arquitetural do arquivo dono
