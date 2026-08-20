import { Routes } from '@angular/router';

export const routes: Routes = [
  {
    path: '',
    redirectTo: 'home',
    pathMatch: 'full',
  },
  {
    path: 'home',
    loadComponent: () =>
      import('./home/home.component').then(
        (m) => m.HomeComponent
      ),
  },
  {
    path: 'grupo-fornecedores',
    loadComponent: () =>
      import('./grupo-fornecedores-list/grupo-fornecedores-list.component').then(
        (m) => m.GrupoFornecedoresListComponent
      ),
  },
  {
    path: 'fornecedores',
    loadComponent: () =>
      import('./fornecedores-list/fornecedores-list.component').then(
        (m) => m.FornecedoresListComponent
      ),
  },
  {
    path: 'calculation-rules',
    loadComponent: () =>
      import('./calculation-rules-list/calculation-rules-list.component').then(
        (m) => m.CalculationRulesListComponent
      ),
  },
  {
    path: 'product-rules',
    loadComponent: () =>
      import('./product-rules-list/product-rules-list.component').then(
        (m) => m.ProductRulesListComponent
      ),
  },
  {
    path: 'index.html',
    redirectTo: 'home',
    pathMatch: 'full',
  },
  {
    path: '**',
    redirectTo: 'home',
  },
];

