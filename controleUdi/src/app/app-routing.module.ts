import { NgModule } from '@angular/core';
import { Routes, RouterModule } from '@angular/router';


import { DashboardComponent } from './dashboard/dashboard.component';
import { ProdutoListComponent } from './produto-list/produto-list.component';
import { ProdutoDashboardComponent } from './produto-dashboard/produto-dashboard.component';
import { AmarracaoListComponent } from './amarracao-list/amarracao-list.component';

const routes: Routes = [
  { path: '', redirectTo: 'produtos-dashboard', pathMatch: 'full' },
  { path: 'dashboard', component: DashboardComponent },
  { path: 'produtos', component: ProdutoListComponent }, //lista de produtos
  { path: 'produtos-dashboard', component: ProdutoDashboardComponent }, //dashboard de produtos
  { path: 'amarracoes', component: AmarracaoListComponent }, //amarracoes produtos x fornecedores
  // evita NG04002 em rotas desconhecidas
  { path: '**', redirectTo: 'produtos-dashboard' }
];


@NgModule({
  imports: [RouterModule.forRoot(routes)],
  exports: [RouterModule]
})
export class AppRoutingModule { }