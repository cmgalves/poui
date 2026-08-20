---
applyTo: '**/*.prw,**/*.tlpp,**/*.prx,**/*.apw'
description: Lista quem chama uma funcao/metodo ADVPL/TLPP (call graph reverso no indice plugadvpl/Protheus)
---

<!-- plugadvpl-instructions-version: 0.31.0 -->
<!-- plugadvpl-skill: callers -->

# `uvx plugadvpl@0.31.0 callers`

Lista todos os call sites que chamam a funcao/metodo informada (call graph reverso).

## Uso

```
uvx plugadvpl@0.31.0 callers <funcao>
```

## Execucao

```bash
uvx plugadvpl@0.31.0 --format md callers $funcao
```

> **Para agente IA:** prefira `--format md`. Default `table` trunca colunas em terminais estreitos. Flag global, vem **antes** do subcomando. Resultado vazio nao eh bug — pode ser endpoint exposto que ninguem chama internamente (ex: WS SOAP).

## Exemplos

- `uvx plugadvpl@0.31.0 callers U_PLUG001` — todos os fontes que chamam `U_PLUG001`
- `uvx plugadvpl@0.31.0 callers MaXXXGrava` — quem invoca `MaXXXGrava`

## Saida

Para cada caller:

- nome da funcao chamadora
- arquivo:linha do call site
- contexto da chamada
- **`is_self_call: bool`** (v0.3.18+) — `True` quando a chamada origina do
  mesmo simbolo (`funcao_origem == nome` OU `basename(arquivo_origem) == nome`).
  Util pra filtrar self-references — `FwLoadModel('X')` de dentro de `X.prw`,
  recursao, ou metodo chamando outro metodo da mesma classe.

### Exemplo: filtrar so callers externos

```bash
plugadvpl --format json callers ABCCOM14 | jq '.rows[] | select(.is_self_call == false)'
```

Pra ver tudo (incluindo self): `--format md` direto.

## Casos de uso

- Avaliar impacto de mudancas em uma funcao
- Encontrar pontos de entrada (callers raiz)
- Investigar bugs analisando quem invoca

## Proximos passos sugeridos

- `uvx plugadvpl@0.31.0 callees <funcao>` — o lado oposto (o que essa funcao chama)
- `uvx plugadvpl@0.31.0 arch <arquivo>` — visao arquitetural dos arquivos chamadores
