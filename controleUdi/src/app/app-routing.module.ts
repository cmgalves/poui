import { NgModule } from '@angular/core';
import { Routes, RouterModule } from '@angular/router';


import { HomeComponent } from './home/home.component';
import { ProdutoListComponent } from './produto-list/produto-list.component';
import { AmarracaoListComponent } from './amarracao-list/amarracao-list.component';
import { EnderecoListComponent } from './endereco-list/endereco-list.component';
import { CartaCorrecaoListComponent } from './carta-correcao-list/carta-correcao-list.component';

const routes: Routes = [
  { path: '', redirectTo: 'home', pathMatch: 'full' },
  { path: 'home', component: HomeComponent },
  { path: 'produtos', component: ProdutoListComponent }, //lista de produtos
  { path: 'amarracoes', component: AmarracaoListComponent }, //amarracoes produtos x fornecedores
  { path: 'enderecos', component: EnderecoListComponent },
  { path: 'cartas-correcao', component: CartaCorrecaoListComponent },
  // evita NG04002 em rotas desconhecidas
  { path: '**', redirectTo: 'home' }
];


@NgModule({
  imports: [RouterModule.forRoot(routes)],
  exports: [RouterModule]
})
export class AppRoutingModule { }