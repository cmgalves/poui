import { Routes } from '@angular/router';

export const routes: Routes = [
  {
    path: '',
    redirectTo: 'dashboard',
    pathMatch: 'full',
  },
  {
    path: 'dashboard',
    loadComponent: () =>
      import('./dashboard/dashboard.component').then(
        (m) => m.DashboardComponent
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
    path: 'index.html',
    redirectTo: 'dashboard',
    pathMatch: 'full',
  },
  {
    path: '**',
    redirectTo: 'dashboard',
  },
];

