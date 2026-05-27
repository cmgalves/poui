import { Routes } from '@angular/router';

export const routes: Routes = [
  {
    path: '',
    redirectTo: 'dashboard',
    pathMatch: 'full',
  },
  {
    path: 'produtos',
    loadComponent: () =>
      import('./produtos/produto.component').then(
        (m) => m.ProdutoComponent
      ),
  },
  {
    path: 'estrutura',
    loadComponent: () =>
      import('./estruturas/estrutura.component').then(
        (m) => m.EstruturaComponent
      ),
  },
  {
    path: 'entradas-saidas',
    loadComponent: () =>
      import('./entradas-saidas/entradas-saidas.component').then(
        (m) => m.EntradasSaidasComponent
      ),
  },
  {
    path: 'kardex-consolidado',
    loadComponent: () =>
      import('./kardex-consolidado/kardex-consolidado.component').then(
        (m) => m.KardexConsolidadoComponent
      ),
  },
  {
    path: 'kardex-analitico-diario',
    loadComponent: () =>
      import('./kardex-analitico-diario/kardex-analitico-diario.component').then(
        (m) => m.KardexAnaliticoDiarioComponent
      ),
  },
  {
    path: 'dashboard',
    loadComponent: () =>
      import('./dashboard/dashboard.component').then(
        (m) => m.DashboardComponent
      ),
  },
];
