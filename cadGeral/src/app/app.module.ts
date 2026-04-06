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


//incluir o componente para lista de fornecedores
import { FornecedorListComponent } from './fornecedor-list/fornecedor-list.component'; //formulario lista
import { FornecedorFormComponent } from './fornecedor-form/fornecedor-form.component'; //formulario inclusao
import { DashboardComponent } from './dashboard/dashboard.component';
import { Zx5ListComponent } from './zx5-list/zx5-list.component';

@NgModule({
  declarations: [
    AppComponent, FornecedorListComponent, FornecedorFormComponent, DashboardComponent, Zx5ListComponent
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
