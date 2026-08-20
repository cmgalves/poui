import { Routes } from '@angular/router';

export const routes: Routes = [
  {
    path: '',
    redirectTo: 'home',
    pathMatch: 'full',
  },
  {
    path: 'produtos',
    loadComponent: () => import('./produtos/produto.component').then((m) => m.ProdutoComponent),
  },
  {
    path: 'estrutura',
    loadComponent: () =>
      import('./estruturas/estrutura.component').then((m) => m.EstruturaComponent),
  },
  {
    path: 'entradas-saidas',
    loadComponent: () =>
      import('./entradas-saidas/entradas-saidas.component').then((m) => m.EntradasSaidasComponent),
  },
  {
    path: 'mao-de-obra',
    loadComponent: () =>
      import('./mao-de-obra/mao-de-obra.component').then((m) => m.MaoDeObraComponent),
  },
  {
    path: 'kardex-consolidado',
    loadComponent: () =>
      import('./kardex-consolidado/kardex-consolidado.component').then(
        (m) => m.KardexConsolidadoComponent,
      ),
  },
  {
    path: 'kardex-analitico-diario',
    loadComponent: () =>
      import('./kardex-analitico-diario/kardex-analitico-diario.component').then(
        (m) => m.KardexAnaliticoDiarioComponent,
      ),
  },
  {
    path: 'controle-ops',
    loadComponent: () =>
      import('./controle-ops/controle-ops.component').then((m) => m.ControleOpsComponent),
  },
  {
    path: 'apontamento-ops',
    loadComponent: () =>
      import('./apontamento-ops/apontamento-ops.component').then((m) => m.ApontamentoOpsComponent),
  },
  {
    path: 'custo-materia-prima',
    loadComponent: () =>
      import('./custo-materia-prima/custo-materia-prima.component').then(
        (m) => m.CustoMateriaPrimaComponent,
      ),
  },
  {
    path: 'saldos-materia-prima',
    loadComponent: () =>
      import('./saldos-materia-prima/saldos-materia-prima.component').then(
        (m) => m.SaldosMateriaPrimaComponent,
      ),
  },
  {
    path: 'armazens-nao-permitidos',
    loadComponent: () =>
      import('./armazens-nao-permitidos/armazens-nao-permitidos.component').then(
        (m) => m.ArmazensNaoPermitidosComponent,
      ),
  },
  {
    path: 'estoque-final-negativo',
    loadComponent: () =>
      import('./estoque-final-negativo/estoque-final-negativo.component').then(
        (m) => m.EstoqueFinalNegativoComponent,
      ),
  },
  {
    path: 'saldos-iniciais',
    loadComponent: () =>
      import('./saldos-iniciais/saldos-iniciais.component').then(
        (m) => m.SaldosIniciaisComponent,
      ),
  },
  {
    path: 'ativo-fixo/posicao-bens',
    loadComponent: () =>
      import('./ativo-fixo/posicao-bens/posicao-bens.component').then(
        (m) => m.PosicaoBensComponent,
      ),
  },
  {
    path: 'financeiro/posicao-clientes',
    loadComponent: () =>
      import('./financeiro/posicao-clientes/posicao-clientes.component').then(
        (m) => m.PosicaoClientesComponent,
      ),
  },
  {
    path: 'dashboard',
    redirectTo: 'home',
    pathMatch: 'full',
  },
  {
    path: 'home',
    loadComponent: () => import('./home/home.component').then((m) => m.HomeComponent),
  },
];
