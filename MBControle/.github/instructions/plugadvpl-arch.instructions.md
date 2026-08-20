---
applyTo: '**/*.prw,**/*.tlpp,**/*.prx,**/*.apw'
description: Visao arquitetural de um arquivo ADVPL/TLPP (use ANTES de Read - economiza tokens)
---

<!-- plugadvpl-instructions-version: 0.31.0 -->
<!-- plugadvpl-skill: arch -->

# `uvx plugadvpl@0.31.0 arch`

**Comando-chefe do plugadvpl.** Mostra a visao arquitetural condensada de um arquivo ADVPL/TLPP.

**Use ANTES de Read em qualquer `.prw` — economiza tokens drasticamente.**

Em vez de carregar 2000 linhas de fonte, voce recebe o "esqueleto":

- source_type (User Function, Rotina ERP, MVC, WS, Helper, ...)
- capabilities (acessa SQL, usa MVC, expoe WS, contem RecLock, EXEC_AUTO_CALLER, ...)
- includes / includes_resolved
- defines
- namespace (TLPP)
- lista de simbolos (Function/Class/Method/Static; WSRESTFUL methods nomeados como `<Class>.<VERB>` desde v0.3.21)
- chamadas notaveis (restritas, ERP nativas)
- tabelas tocadas (read/write/reclock)
- **`tabelas_via_execauto: bool`** (v0.3.18+) — `True` quando capability
  `EXEC_AUTO_CALLER` esta set: lista de tabelas pode estar incompleta porque
  analise estatica nao expande a rotina chamada via `MsExecAuto`. Caller
  deve rodar `tables` na rotina alvo pra cobertura real.
- params MV usados
- SQL embedado (BeginSql/TCQuery/TCSqlExec)
- WSSTRUCT / WSSERVICE / WSMETHOD / WSRESTFUL (v0.3.16+)
- MVC hooks (bCommit/bTudoOk/bLineOk/bPosVld/...)
- lint findings resumidos

## Uso

```
uvx plugadvpl@0.31.0 arch <arquivo>
```

## Execucao

```bash
uvx plugadvpl@0.31.0 --format md arch $arquivo
```

> **Para agente IA:** sempre passe `--format md` (ou `--format json` se for parsear). O default `table` usa Rich e trunca colunas em terminais estreitos (`ar...`, `ti...`). A flag `--format` vem **antes** do subcomando — eh global no callback.

## Exemplos

- `uvx plugadvpl@0.31.0 arch src/matxxx.prw` — visao de uma rotina MVC
- `uvx plugadvpl@0.31.0 arch src/wsxxx.prw` — visao de um WebService
- `uvx plugadvpl@0.31.0 arch include/totvs.ch` — visao de um include

## Workflow recomendado

1. **Antes** de Read: `uvx plugadvpl@0.31.0 arch <arquivo>` para entender a forma
2. Use `uvx plugadvpl@0.31.0 find`, `uvx plugadvpl@0.31.0 callers`, `uvx plugadvpl@0.31.0 tables` para navegar
3. So entao Read os trechos especificos que importam

## Proximos passos sugeridos

- `uvx plugadvpl@0.31.0 lint <arquivo>` — issues de qualidade/restritas
- `uvx plugadvpl@0.31.0 callers <funcao>` — onde simbolos do arquivo sao usados
- `uvx plugadvpl@0.31.0 callees <funcao>` — o que cada simbolo chama
