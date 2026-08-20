---
applyTo: '**/*.prw,**/*.tlpp,**/*.prx,**/*.csv'
description: Lista a cadeia de gatilhos SX7 (origem -> destino) a partir de um campo
---

<!-- plugadvpl-instructions-version: 0.31.0 -->
<!-- plugadvpl-skill: gatilho -->

# `uvx plugadvpl@0.31.0 gatilho`

Lista a cadeia de gatilhos SX7 (BFS por padrão até 3 níveis) a partir de um
campo SX3. Mostra origem, sequência, destino, regra ADVPL e tipo
(P=Primário, S=Secundário).

Útil para responder "o que acontece quando eu mudo `A1_COD`?" — qual cascata
de campos é recalculada via SX7.

Requer `uvx plugadvpl@0.31.0 ingest-sx` rodado antes.

## Uso

```
uvx plugadvpl@0.31.0 gatilho <campo> [--depth 1..3]
```

## Argumento + opcao

- `<campo>` — nome do campo SX3 (case-insensitive).
- `--depth N` (default `3`) — profundidade da BFS (1..3). Sequências curtas
  pra cadeia direta; 3 pra ver gatilho-de-gatilho-de-gatilho.

## Execucao

```bash
uvx plugadvpl@0.31.0 gatilho $ARGUMENTS
```

## Exemplos

- `uvx plugadvpl@0.31.0 gatilho A1_COD` — cadeia até 3 níveis a partir do código
- `uvx plugadvpl@0.31.0 gatilho B1_GRUPO --depth 1` — só os gatilhos imediatos
- `uvx plugadvpl@0.31.0 gatilho C5_NUM -d 2` — 2 níveis

## Saida

Colunas: `nivel`, `via`, `origem`, `sequencia`, `destino`, `regra`, `tipo`.

- `nivel` — 1 a `depth` (BFS)
- `via` — `origem→destino` (campo modificado é o `destino`)
- `regra` — expressão ADVPL do `X7_REGRA`
- `tipo` — `P`/`S`

## Proximos passos sugeridos

- `uvx plugadvpl@0.31.0 impacto <campo>` — visão completa (não só SX7)
- `uvx plugadvpl@0.31.0 lint --cross-file --regra SX-002` — gatilhos com destino
  inexistente
- `uvx plugadvpl@0.31.0 lint --cross-file --regra SX-010` — gatilhos sem SEEK
