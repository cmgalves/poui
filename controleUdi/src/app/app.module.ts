import { NgModule } from '@angular/core';
import { HttpClientModule } from '@angular/common/http';
import { BrowserModule } from '@angular/platform-browser';
import { RouterModule } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { AppComponent } from './app.component';

import { AppRoutingModule } from './app-routing.module'; //rotear modulos
import { PoModule } from '@po-ui/ng-components';

import { PoTemplatesModule } from '@po-ui/ng-templates';
import { ProtheusLibCoreModule } from '@totvs/protheus-lib-core';


//incluir o componente para lista de endereços
import { DashboardComponent } from './dashboard/dashboard.component';
import { ProdutoListComponent } from './produto-list/produto-list.component';
import { ProdutoDashboardComponent } from './produto-dashboard/produto-dashboard.component';
import { AmarracaoListComponent } from './amarracao-list/amarracao-list.component';

@NgModule({
  declarations: [
    AppComponent, DashboardComponent, ProdutoListComponent, ProdutoDashboardComponent, AmarracaoListComponent
  ],
  imports: [
    BrowserModule,
    FormsModule,
    HttpClientModule,
    PoModule,
    AppRoutingModule, //rotear
    RouterModule.forRoot([]),
    PoTemplatesModule,
    // ProtheusLibCoreModule
  ],
  providers: [],
  bootstrap: [AppComponent]
})
export class AppModule { }
