---
applyTo: '**/*.prw,**/*.tlpp,**/*.prx,**/*.csv'
description: Lista usos de uma tabela ERP Protheus (leitura/escrita/reclock) em fontes ADVPL indexados
---

<!-- plugadvpl-instructions-version: 0.31.0 -->
<!-- plugadvpl-skill: tables -->

# `uvx plugadvpl@0.31.0 tables`

Lista usos de uma tabela ERP (Protheus) no projeto indexado.

## Uso

```
uvx plugadvpl@0.31.0 tables <tabela> [--read | --write | --reclock]
```

## Opcoes

- `--read` — filtra apenas usos de leitura (DbSeek, DbGoTop, While !Eof, ...)
- `--write` — filtra apenas usos de escrita (RecLock+Replace+MsUnlock, ...)
- `--reclock` — filtra apenas operacoes de RecLock/MsUnlock

Sem flags: lista todos os usos (leitura + escrita + reclock + SQL).

## Execucao

```bash
uvx plugadvpl@0.31.0 --format md tables $ARGUMENTS
```

> **Para agente IA:** prefira `--format md`. Default `table` trunca colunas (`fonte_path` longo vira `ca...`). Flag eh global, vem **antes** do subcomando.

## Exemplos

- `uvx plugadvpl@0.31.0 tables SA1` — todos os usos da SA1 (clientes)
- `uvx plugadvpl@0.31.0 tables SC5 --write` — onde SC5 e gravada
- `uvx plugadvpl@0.31.0 tables SE1 --reclock` — operacoes de RecLock em SE1
- `uvx plugadvpl@0.31.0 tables SB1 --read` — leituras de SB1

## Saida

Para cada uso:

- alias/tabela
- arquivo:linha
- tipo de operacao (read/write/reclock/sql)
- funcao que contem o uso

## Proximos passos sugeridos

- `uvx plugadvpl@0.31.0 lint <arquivo>` — checa padrao RecLock correto
- `uvx plugadvpl@0.31.0 arch <arquivo>` — contexto arquitetural do arquivo
