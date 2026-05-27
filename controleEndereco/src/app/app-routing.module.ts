import { NgModule } from '@angular/core';
import { Routes, RouterModule } from '@angular/router';


import { EnderecoListComponent } from './endereco-list/endereco-list.component'; //importar modulo listar
import { EnderecoFormComponent } from './endereco-form/endereco-form.component'; //importar modulo incluir
import { DashboardComponent } from './dashboard/dashboard.component';

const routes: Routes = [
  { path: '', redirectTo: 'dashboard', pathMatch: 'full' },
  { path: 'dashboard', component: DashboardComponent },
  { path: 'endereco', component: EnderecoListComponent }, //lista de enderecos
  { path: 'enderecoform', component: EnderecoFormComponent }, //form do endereco - Incluir
  { path: 'enderecoform/:id/:filial', component: EnderecoFormComponent }, //form do endereco - Editar
  // aliases para compatibilidade com links antigos
  { path: 'supplier', redirectTo: 'endereco' },
  { path: 'supplierform', redirectTo: 'enderecoform' },
  { path: 'supplierform/:id/:filial', redirectTo: 'enderecoform/:id/:filial' },
  // evita NG04002 em rotas desconhecidas
  { path: '**', redirectTo: 'dashboard' }
];

@NgModule({
  imports: [RouterModule.forRoot(routes)],
  exports: [RouterModule]
})
export class AppRoutingModule { }