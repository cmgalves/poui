import { Routes } from '@angular/router';

export const routes: Routes = [
  {
    path: 'home',
    loadComponent: () => import('./home/home').then(m => m.HomeComponent)
  },
  {
    path: 'tabelas-internas',
    loadComponent: () => import('./tabelas-internas/tabelas-internas').then(m => m.TabelasInternasComponent)
  },
  {
    path: 'parametros',
    loadComponent: () => import('./parametros/parametros').then(m => m.ParametrosComponent)
  },
  {
    path: 'usuarios',
    loadComponent: () => import('./usuarios/usuarios').then(m => m.UsuariosComponent)
  },
  {
    path: '',
    redirectTo: 'home',
    pathMatch: 'full'
  },
  {
    path: '**',
    redirectTo: 'home'
  }
];

