---
name: plugadvpl-doctor
description: Diagnostica ambiente plugadvpl (uv, sqlite, FTS5, schema, lookups, permissoes)
---

<!-- plugadvpl-gemini-version: 0.31.0 -->
<!-- plugadvpl-skill: doctor -->

# `uvx plugadvpl@0.31.0 doctor`

Diagnostica ambiente e indice plugadvpl. Util para troubleshooting.

## Uso

```
uvx plugadvpl@0.31.0 doctor [--env] [--quiet]
```

## Opcoes

- `--env` — imprime apenas info de ambiente (uv, python, sqlite, plataforma)
- `--quiet` — saida compacta (apenas falhas)

## Execucao

```bash
uvx plugadvpl@0.31.0 doctor $ARGUMENTS
```

## Checks

- `uvx` disponivel e versao do plugadvpl
- Python embarcado / venv
- SQLite com suporte FTS5
- `.plugadvpl/index.db` existe e e acessivel
- Schema na versao esperada (migrations aplicadas)
- 6 lookups carregadas (hash bate)
- Permissoes de escrita em `.plugadvpl/`
- Encoding/locale (CP1252 vs UTF-8)
- Espaco em disco

## Exemplos

- `uvx plugadvpl@0.31.0 doctor` — bateria completa
- `uvx plugadvpl@0.31.0 doctor --env` — so ambiente
- `uvx plugadvpl@0.31.0 doctor --quiet` — so o que esta falhando

## Saida

Para cada check:

- OK / WARN / FAIL
- detalhe quando aplicavel
- sugestao de correcao em caso de FAIL

## Proximos passos sugeridos

- Se schema desatualizado: `uvx plugadvpl@0.31.0 init` novamente
- Se lookups stale: reingest (a init carrega lookups)
- Se DB ausente/corrompido: remover `.plugadvpl/` e `uvx plugadvpl@0.31.0 init`
