---
applyTo: '**/*.prw,**/*.tlpp,**/*.prx,**/*.apw'
description: Lista o que uma funcao/metodo ADVPL/TLPP chama (call graph direto no indice plugadvpl/Protheus)
---

<!-- plugadvpl-instructions-version: 0.31.0 -->
<!-- plugadvpl-skill: callees -->

# `uvx plugadvpl@0.31.0 callees`

Lista todas as funcoes/metodos chamadas por uma funcao (call graph direto).

## Uso

```
uvx plugadvpl@0.31.0 callees <funcao>
```

## Execucao

```bash
uvx plugadvpl@0.31.0 --format md callees $funcao
```

> **Para agente IA:** prefira `--format md`. Default `table` trunca colunas em terminais estreitos. Flag global, vem **antes** do subcomando.

## Exemplos

- `uvx plugadvpl@0.31.0 callees U_PLUG001` — tudo que `U_PLUG001` chama
- `uvx plugadvpl@0.31.0 callees MaXXXProcessa` — dependencias de `MaXXXProcessa`

## Saida

Para cada callee:

- nome da funcao chamada
- linha do call site
- tipo da chamada (nativa ERP, restrita, user function, externa)

## Casos de uso

- Mapear dependencias de uma funcao antes de extrair/mover
- Identificar uso de funcoes restritas/depreciadas
- Estimar superficie de impacto de uma refatoracao

## Proximos passos sugeridos

- `uvx plugadvpl@0.31.0 callers <funcao>` — o lado oposto (quem chama)
- `uvx plugadvpl@0.31.0 lint <arquivo>` — checa uso de restritas
