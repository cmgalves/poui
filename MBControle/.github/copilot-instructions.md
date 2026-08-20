# Instruções do projeto MBControle

## Contexto

Projeto Angular com PO-UI para gerenciamento de produtos.

## Regras gerais

- Responder em português do Brasil.
- Não inventar endpoints, services, interfaces ou propriedades sem contexto explícito.
- Priorizar código simples, legível e fácil de manter.
- Evitar duplicação de lógica.
- Preservar comportamento existente em refatorações.

## Angular / TypeScript

- Preferir tipagem explícita.
- Evitar `any`.
- Componentes devem ficar enxutos.
- Mover lógica de negócio e integração para services/helpers.
- Métodos devem ter nomes claros e responsabilidade única.
- Evitar lógica complexa no template.

## PO-UI

- Priorizar organização clara de colunas, filtros, actions e feedback visual.
- Sugerir estruturas previsíveis para tabelas, formulários e filtros.
- Não sobrescrever estilos globais do PO-UI sem necessidade clara.

## HTTP / API

- Sempre sugerir tratamento de loading, erro e estado vazio.
- Retornos devem ser tipados.
- Services devem ter métodos descritivos.

## SQL

- Sempre listar colunas explicitamente.
- Usar alias de tabela.
- Evitar `SELECT *`.
- Priorizar legibilidade e desempenho.

## Saída esperada

Quando sugerir código:

1. mostrar a solução;
2. resumir premissas;
3. apontar o que depende do projeto real.
