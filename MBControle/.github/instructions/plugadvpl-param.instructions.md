---
applyTo: '**/*.prw,**/*.tlpp,**/*.prx,**/*.csv'
description: Lista usos de um parametro MV_ do Protheus (GetMv/PutMv/SuperGetMv) em fontes ADVPL indexados
---

<!-- plugadvpl-instructions-version: 0.31.0 -->
<!-- plugadvpl-skill: param -->

# `uvx plugadvpl@0.31.0 param`

Lista usos de um parametro MV\_ (Protheus) no projeto indexado.

## Uso

```
uvx plugadvpl@0.31.0 param <mv>
```

## Execucao

```bash
uvx plugadvpl@0.31.0 param $mv
```

## Exemplos

- `uvx plugadvpl@0.31.0 param MV_MOEDA1` — usos da MV_MOEDA1
- `uvx plugadvpl@0.31.0 param MV_PAR01` — usos de MV_PAR01 (parametros de pergunte)

## Saida

Para cada uso:

- nome do MV
- arquivo:linha
- tipo de chamada (GetMv, PutMv, SuperGetMv, SuperGetMV)
- funcao que contem o uso

## Casos de uso

- Avaliar impacto de mudanca em parametro
- Encontrar configuracoes ausentes/quebradas
- Mapear dependencias de configuracao

## Proximos passos sugeridos

- `uvx plugadvpl@0.31.0 callers <funcao>` — quem chama a funcao que usa esse MV
- `uvx plugadvpl@0.31.0 arch <arquivo>` — visao do arquivo dono
