---
name: plugadvpl-reindex
description: Re-indexa um arquivo especifico no indice plugadvpl
---

<!-- plugadvpl-gemini-version: 0.31.0 -->
<!-- plugadvpl-skill: reindex -->

# `uvx plugadvpl@0.31.0 reindex`

Re-indexa um arquivo especifico (forca atualizacao mesmo se hash/mtime nao mudou).

## Uso

```
uvx plugadvpl@0.31.0 reindex <arquivo>
```

## Execucao

```bash
uvx plugadvpl@0.31.0 reindex $arquivo
```

## Exemplos

- `uvx plugadvpl@0.31.0 reindex src/matxxx.prw` — reindex de um arquivo apos edicao
- `uvx plugadvpl@0.31.0 reindex include/totvs.ch` — reindex de um include

## Quando usar

- Apos editar um fonte e querer atualizar o indice imediatamente
- Quando suspeita-se que o indice esta defasado para um arquivo
- Para validar que parser/lint produzem saida esperada para um fonte

## Proximos passos sugeridos

- `uvx plugadvpl@0.31.0 arch <arquivo>` — confirma visao arquitetural atualizada
- `uvx plugadvpl@0.31.0 lint <arquivo>` — roda lint apos reindex
