import { NgModule } from '@angular/core';
import { Routes, RouterModule } from '@angular/router';


import { FornecedorListComponent } from './fornecedor-list/fornecedor-list.component'; //importar modulo listar
import { FornecedorFormComponent } from './fornecedor-form/fornecedor-form.component'; //importar modulo incluir
import { DashboardComponent } from './dashboard/dashboard.component';
import { Zx5ListComponent } from './zx5-list/zx5-list.component';

const routes: Routes = [
  { path: '', redirectTo: 'dashboard', pathMatch: 'full' },
  { path: 'dashboard', component: DashboardComponent },
  { path: 'fornecedor', component: FornecedorListComponent }, //lista de fornecedor
  { path: 'fornecedorform', component: FornecedorFormComponent }, //form do fornecedor - Incluir
  { path: 'fornecedorform/:id/:type', component: FornecedorFormComponent }, //form do fornecedor - Editar
  { path: 'zx5', component: Zx5ListComponent }, //cadastro de tabelas genericas ZX5
  // aliases para compatibilidade com links antigos
  { path: 'supplier', redirectTo: 'fornecedor' },
  { path: 'supplierform', redirectTo: 'fornecedorform' },
  { path: 'supplierform/:id/:type', redirectTo: 'fornecedorform/:id/:type' },
  // evita NG04002 em rotas desconhecidas
  { path: '**', redirectTo: 'dashboard' }
];

@NgModule({
  imports: [RouterModule.forRoot(routes)],
  exports: [RouterModule]
})
export class AppRoutingModule { }