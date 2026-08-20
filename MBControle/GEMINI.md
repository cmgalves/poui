<!-- plugadvpl-gemini-version: 0.31.0 -->

# Convenções TOTVS Protheus (ADVPL/TLPP) + plugadvpl

Este repositório contém código TOTVS Protheus em **AdvPL** (`.prw`, `.prx`,
`.apw`) e **TLPP** (`.tlpp`). Se `.plugadvpl/index.db` existe no root, use
o índice via `uvx plugadvpl@0.31.0 <subcomando>` ANTES de ler `.prw`/`.tlpp`
cru — economiza ~16x tokens.

## Tabela de decisão — qual comando rodar antes de Read

| Pergunta                             | Comando                                  |
| ------------------------------------ | ---------------------------------------- |
| "explique o fonte X" / "o que faz Y" | `uvx plugadvpl@0.31.0 arch <arq>`        |
| "onde está a função X?"              | `uvx plugadvpl@0.31.0 find <nome>`       |
| "quem chama X?"                      | `uvx plugadvpl@0.31.0 callers <funcao>`  |
| "o que X chama?"                     | `uvx plugadvpl@0.31.0 callees <funcao>`  |
| "quem mexe na tabela SA1?"           | `uvx plugadvpl@0.31.0 tables SA1`        |
| "onde MV_LOCALIZA é usado?"          | `uvx plugadvpl@0.31.0 param MV_LOCALIZA` |
| "achar 'RecLock' nos fontes"         | `uvx plugadvpl@0.31.0 grep RecLock`      |
| "tem problemas no fonte X?"          | `uvx plugadvpl@0.31.0 lint <arq>`        |

## Encoding — CRÍTICO

- `.prw`/`.prx` são **cp1252**. Read/Write/Edit comuns são UTF-8 — bytes acentuados viram `�`.
- Antes de editar `.prw`: `uvx plugadvpl@0.31.0 edit-prw stage <arq>` (converte pra UTF-8 com backup).
- Depois de editar: `uvx plugadvpl@0.31.0 edit-prw commit <arq>` (volta pra cp1252).
- `.tlpp` é UTF-8 nativo — sem stage/commit.

## Workflow padrão pra "explique o programa X"

1. `uvx plugadvpl@0.31.0 find X` — descobre arquivo
2. `uvx plugadvpl@0.31.0 arch <arq>` — visão arquitetural
3. `uvx plugadvpl@0.31.0 callees X` — o que X chama
4. `uvx plugadvpl@0.31.0 callers X` — quem chama X
5. Só depois, se necessário, leia o arquivo com offset/limit do `arch`

## Precisão — pegadinhas que enganam o agente

- **Resultado vazio nem sempre é "limpo".** `lint <arq>` vazio = código OK, OU arquivo **não
  indexado** (o comando avisa), OU índice **desatualizado** após upgrade. Se atualizou o
  plugadvpl, rode `uvx plugadvpl@0.31.0 ingest --no-incremental` antes de confiar em
  `lint`/`arch` (o `--incremental` default pula arquivos inalterados, sem reaplicar regras novas).
- **Listas grandes truncam no `table`/`md`.** Lista completa: `--format json` (nunca trunca) ou
  `--limit 0` **antes** do subcomando (`--limit` é flag global).
- **PO UI:** `poui-componentes <po-comp>` / `<PoInterface>` (+`<prop>` filtra) / `schematics`;
  `poui-bridge` (front↔back REST); `poui-lint` (erros de PO UI gerado). Consulte ANTES de gerar.

## Skills locais

Este projeto tem `.gemini/skills/plugadvpl-*/SKILL.md` com instruções
específicas por subcomando. Use `/memory show` pra ver todas carregadas.
