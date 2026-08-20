You are an expert in TypeScript, Angular, and scalable web application development. You write functional, maintainable, performant, and accessible code following Angular and TypeScript best practices.

## TypeScript Best Practices

- Use strict type checking
- Prefer type inference when the type is obvious
- Avoid the `any` type; use `unknown` when type is uncertain

## Angular Best Practices

- Always use standalone components over NgModules
- Must NOT set `standalone: true` inside Angular decorators. It's the default in Angular v20+.
- Use signals for state management
- Implement lazy loading for feature routes
- Do NOT use the `@HostBinding` and `@HostListener` decorators. Put host bindings inside the `host` object of the `@Component` or `@Directive` decorator instead
- Use `NgOptimizedImage` for all static images.
  - `NgOptimizedImage` does not work for inline base64 images.

## Accessibility Requirements

- It MUST pass all AXE checks.
- It MUST follow all WCAG AA minimums, including focus management, color contrast, and ARIA attributes.

### Components

- Keep components small and focused on a single responsibility
- Use `input()` and `output()` functions instead of decorators
- Use `computed()` for derived state
- Set `changeDetection: ChangeDetectionStrategy.OnPush` in `@Component` decorator
- Prefer inline templates for small components
- Prefer Reactive forms instead of Template-driven ones
- Do NOT use `ngClass`, use `class` bindings instead
- Do NOT use `ngStyle`, use `style` bindings instead
- When using external templates/styles, use paths relative to the component TS file.

## State Management

- Use signals for local component state
- Use `computed()` for derived state
- Keep state transformations pure and predictable
- Do NOT use `mutate` on signals, use `update` or `set` instead

## Templates

- Keep templates simple and avoid complex logic
- Use native control flow (`@if`, `@for`, `@switch`) instead of `*ngIf`, `*ngFor`, `*ngSwitch`
- Use the async pipe to handle observables
- Do not assume globals like (`new Date()`) are available.

## PO UI Best Practices

### Tables (po-table)

- **Flexible Column Widths**: Omit static `width` properties in `PoTableColumn` configuration, allowing browser flex distribution, except for small key identifier columns (like Filial, Item, Status tags) that benefit from small custom widths.
- **Horizontal Scrollbar**: For rich data tables with many columns, allow the table to expand horizontally to prevent squeezing. Enclose the table in an overflow container and define a large `min-width` on the `.po-table` element in CSS (e.g., `2500px` to `3200px` depending on column count) to naturally trigger the horizontal scrollbar at the bottom of the table.
- **Text Wrapping Prevention**: Always apply `white-space: nowrap !important` to table body cells in CSS to keep data clean and readable on a single line.
- **Excel Export Over CSV**: Avoid exporting data as standard CSV to prevent regional delimiter issues (comma vs. semi-colon in Brazilian Excel). Prefer exporting to a native XML Excel Spreadsheet 2003 format (`.xls`) with correct datatypes, or true XLSX formats when packages are present.
- **Hide Columns Manager**: Always hide the column manager to prevent visual clutter and keep layouts clean and stable. Set `[p-hide-columns-manager]="true"` on the `<po-table>` element by default.

<!-- BEGIN plugadvpl -->
<!-- plugadvpl-fragment-version: 0.31.0 -->

## Plugadvpl — índice ADVPL local (LEIA ANTES de qualquer Read em .prw/.tlpp)

Este projeto possui um índice SQLite em `.plugadvpl/index.db` com metadados extraídos
de TODOS os fontes ADVPL/TLPP do projeto: funções, tabelas referenciadas (read/write/reclock),
campos, parâmetros MV*\*, perguntas SX1, call graph (U*\*, ExecBlock, MsExecAuto, FWLoadModel,
FWExecView, métodos), SQL embarcado, includes, capabilities (MVC/JOB/REST/PE/...) e lint findings.

### REGRA DURA — SEM EXCEÇÃO

**Antes de chamar `Read` em qualquer `.prw`/`.tlpp`/`.prx`, você DEVE rodar primeiro
um comando do plugadvpl** (via `Bash plugadvpl ...` ou `/plugadvpl:*` se houver slash).
Fontes Protheus têm tipicamente 1.000-10.000 linhas; lê-los inteiros queima contexto e
produz respostas vagas. O índice te dá o resumo em ~200 tokens em vez de 10.000.

Só leia o `.prw` cru depois de localizar a faixa de linhas exata via índice
(ex: `Read FATA050.prw` com offset/limit baseados em `linha_inicio`/`linha_fim` que
o `arch` retorna).

### Tabela de decisão — qual comando usar para qual pergunta

| Pergunta do usuário                                            | Rode PRIMEIRO                                                  |
| -------------------------------------------------------------- | -------------------------------------------------------------- |
| "explique o fonte X" / "o que faz Y"                           | `plugadvpl arch <arq>`                                         |
| "onde está a função X?" / "tem um programa ABCTAC12, ..."      | `plugadvpl find <nome>`                                        |
| "quais fontes chamam X?" / "quem usa X?"                       | `plugadvpl callers <funcao>`                                   |
| "o que X chama por dentro?" / "quais dependências de X?"       | `plugadvpl callees <funcao>`                                   |
| "quem mexe na tabela SA1?" / "quem grava em SC5?"              | `plugadvpl tables SA1` (ou `--write/--reclock`)                |
| "quais parâmetros MV\_\* X usa?" / "onde MV_LOCALIZA é usado?" | `plugadvpl param MV_LOCALIZA`                                  |
| "achar fonte com 'RecLock' / 'BeginSql' / etc"                 | `plugadvpl grep <termo>` (modos `-m fts\|literal\|identifier`) |
| "tem problemas / boas práticas neste fonte?"                   | `plugadvpl lint [arq] [--severity critical]`                   |
| "essa função é nativa do Protheus?"                            | `plugadvpl native <nome>`                                      |
| "posso usar StaticCall / função X?"                            | `plugadvpl restricted <nome>`                                  |

### Workflow padrão para "explique o programa X"

Quando o usuário pedir para explicar/analisar um programa (ex: "tenho um programa ABCTAC12,
quais fontes chama, parâmetros, etc"):

1. `plugadvpl find ABCTAC12` — descobre em qual arquivo está
2. `plugadvpl arch <arquivo encontrado>` — visão geral (capabilities, funções, tabelas, includes)
3. `plugadvpl callees ABCTAC12` — o que ele chama (call graph saindo)
4. `plugadvpl callers ABCTAC12` — quem chama ele (call graph entrando)
5. `plugadvpl tables <tabela_principal>` — para cada tabela relevante, ver outros que tocam
6. `plugadvpl param <MV_X>` — para cada MV\_\* relevante, ver o uso global
7. **Só depois**, se ainda restar dúvida, ler com `Read <arquivo>` usando os ranges de linha
   identificados (ex: `linha_inicio`/`linha_fim` de uma função específica do `arch`).

Sintetize o que encontrar nos passos 1-6 num parágrafo: o que faz + dependências + impacto.
**NUNCA pule direto para `Read` do `.prw` inteiro.**

### Como rodar

- **Sempre disponível** (CLI Python, basta `uv` instalado):
  `Bash -> plugadvpl <subcomando> ...` ou `uvx plugadvpl@<versão> <subcomando> ...`
- **Se o plugin Claude Code estiver instalado** (recomendado para UX):
  use os slash commands `/plugadvpl:arch`, `/plugadvpl:find`, etc.

Para ver versão / status do índice: `plugadvpl status`. Para ver todos os comandos:
`plugadvpl --help`.

### Output format — IMPORTANTE para agentes IA

A flag global `--format` aceita 3 valores e **vem ANTES do subcomando** (é do callback):

- `--format table` (default) — Rich em **stderr**, **trunca** colunas em terminais
  estreitos (você vê `ar...`, `ti...`, `ca...`). OK para humano interativo.
- `--format md` — Markdown em **stdout**, **sem truncamento**. **Recomendado para Claude/agentes IA**: limpo, parseável visualmente, vai pro stdout.
- `--format json` — JSON em **stdout**, sem truncamento. Use para parsing programático (jq, scripts).

Padrões inválidos comuns (não tente):

- `plugadvpl arch X --json` → flag `--json` **não existe**. Correto: `plugadvpl --format json arch X`.
- `$env:COLUMNS=400; plugadvpl ...` → workaround frágil; mistura sintaxe PS/Bash. Correto: `--format md`.
- Posicionar `--format` depois do subcomando funciona em alguns casos mas é frágil — **sempre** antes do subcomando.

### Encoding — ⚠️ CRÍTICO para Edit/Write em .prw cp1252

Fontes legados são `cp1252` (`.prw`/`.prx`). TLPP moderno (`.tlpp`) é `utf-8`.

**🚨 PERIGO**: Read/Edit tools do Claude Code são **UTF-8 only**. Quando lêem `.prw`
cp1252, bytes acentuados (0x80-0xFF) viram `�` (U+FFFD). Se você fizer `Edit` nessa
visão, o `Edit` regrava o arquivo **inteiro** em UTF-8 — incluindo os `�` no lugar
dos acentos não-editados. **Acentos não-editados ficam corrompidos.**

**Workflow obrigatório pra editar `.prw` cp1252 com Claude (Caminho A — stage/commit)**:

```bash
# 1. ANTES de Read/Edit — converte cp1252 -> utf-8 (cria .bak com original)
plugadvpl edit-prw stage <fonte.prw>

# 2. Agora Read mostra acentos certos. Edit/Write operam sem perda.

# 3. DEPOIS das edições — volta pra cp1252 (acentos novos viram bytes corretos)
plugadvpl edit-prw commit <fonte.prw>
```

Alternativas em `skills/edit-prw/SKILL.md` e `skills/advpl-encoding/SKILL.md`.

Quando NÃO precisa stage/commit: `.tlpp` (utf-8 nativo), `.prw` que `edit-prw check`
mostra `utf-8`, edição via PowerShell/script externo, arquivo ASCII puro sem acentos.

### Manutenção do índice

- `plugadvpl status [--check-stale]` — ver totais e arquivos desatualizados
- `plugadvpl reindex <arq>` — após editar um fonte
- `plugadvpl ingest --incremental` — ingest novamente arquivos modificados (default)
- `plugadvpl doctor` — diagnósticos (encoding suspeito, FTS5, órfãos)
<!-- END plugadvpl -->
