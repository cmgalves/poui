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
import { EnderecoListComponent } from './endereco-list/endereco-list.component'; //formulario lista
import { EnderecoFormComponent } from './endereco-form/endereco-form.component'; //formulario inclusao
import { DashboardComponent } from './dashboard/dashboard.component';

@NgModule({
  declarations: [
    AppComponent, EnderecoListComponent, EnderecoFormComponent, DashboardComponent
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
