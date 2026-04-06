import { provideHttpClient, withInterceptorsFromDi } from '@angular/common/http';
import { NgModule, provideBrowserGlobalErrorListeners } from '@angular/core';
import { ReactiveFormsModule } from '@angular/forms';
import { BrowserModule } from '@angular/platform-browser';
import { HashLocationStrategy, LocationStrategy } from '@angular/common';
import { RouterModule } from '@angular/router';
import { PoModule } from '@po-ui/ng-components';
import { PoTemplatesModule } from '@po-ui/ng-templates';

import { AppComponent } from './app.component';
import { CadastroProgramasComponent } from './pages/cadastro-programas/cadastro-programas.component';
import { ConfigEmpresasComponent } from './pages/config-empresas/config-empresas.component';
import { ConfigModulosComponent } from './pages/config-modulos/config-modulos.component';
import { ConfigTabelasComponent } from './pages/config-tabelas/config-tabelas.component';
import { ConfigTiposComponent } from './pages/config-tipos/config-tipos.component';
import { DashboardComponent } from './pages/dashboard/dashboard.component';

@NgModule({
  declarations: [
    AppComponent,
    DashboardComponent,
    CadastroProgramasComponent,
    ConfigModulosComponent,
    ConfigEmpresasComponent,
    ConfigTiposComponent,
    ConfigTabelasComponent,
  ],
  imports: [BrowserModule, ReactiveFormsModule, PoModule, PoTemplatesModule, RouterModule.forRoot([])],
  providers: [
    provideBrowserGlobalErrorListeners(),
    provideHttpClient(withInterceptorsFromDi()),
    { provide: LocationStrategy, useClass: HashLocationStrategy },
  ],
  bootstrap: [AppComponent],
})
export class AppModule { }
