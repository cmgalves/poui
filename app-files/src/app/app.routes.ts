import { Routes } from '@angular/router';

export const routes: Routes = [
    { path: 'files', loadChildren: () => import('./files/files-routing-module').then(m => m.FilesRoutingModule) },
    { path: 'empresas', loadChildren: () => import('./empresas/empresas-routing-module').then(m => m.EmpresasRoutingModule) },
    { path: '', redirectTo: '/files', pathMatch: 'full' }
];
