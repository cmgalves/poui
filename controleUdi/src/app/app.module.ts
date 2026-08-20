import { NgModule, APP_INITIALIZER } from '@angular/core';
import { HttpClientModule } from '@angular/common/http';
import { BrowserModule } from '@angular/platform-browser';
import { RouterModule } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { AppComponent } from './app.component';

import { AppRoutingModule } from './app-routing.module'; //rotear modulos
import { PoModule } from '@po-ui/ng-components';

import { PoTemplatesModule } from '@po-ui/ng-templates';
import { ProtheusLibCoreModule, ProJsToAdvplService, ProAppConfigService, ProJsToAdvpl } from '@totvs/protheus-lib-core';


//incluir o componente para lista de endereços
import { HomeComponent } from './home/home.component';
import { ProdutoListComponent } from './produto-list/produto-list.component';
import { AmarracaoListComponent } from './amarracao-list/amarracao-list.component';
import { EnderecoListComponent } from './endereco-list/endereco-list.component';
import { EnderecoFormComponent } from './endereco-form/endereco-form.component';
import { CartaCorrecaoListComponent } from './carta-correcao-list/carta-correcao-list.component';

export function initializeApp(
  proAppConfigService: ProAppConfigService,
  proJsToAdvplService: ProJsToAdvplService
) {
  return () => new Promise<void>((resolve) => {
    // Se não estiver dentro do Protheus, resolve imediatamente para usar o fallback
    if (!proAppConfigService.insideProtheus()) {
      console.log('Executando fora do Protheus. Utilizando URL padrão.');
      resolve();
      return;
    }

    const timeoutId = setTimeout(() => {
      console.warn('Timeout de 2.5s ao obter urlRest do Protheus. Usando fallback.');
      resolve();
    }, 2500);

    const buscaRest: ProJsToAdvpl = {
      autoDestruct: true,
      receiveId: "urlRest",
      sendInfo: {
        type: "urlRest",
        content: "content"
      }
    };

    const callback = ({ protheusResponse, subscriber }: any) => {
      console.log('Recebeu urlRest do Protheus no APP_INITIALIZER:', protheusResponse);
      if (protheusResponse) {
        sessionStorage.setItem('urlRest', protheusResponse);
      }
      clearTimeout(timeoutId);
      subscriber.next(protheusResponse);
      subscriber.complete();
      resolve();
    };

    proJsToAdvplService.buildObservable(callback, buscaRest).subscribe({
      error: (err) => {
        console.error('Erro na chamada buildObservable do APP_INITIALIZER:', err);
        clearTimeout(timeoutId);
        resolve();
      }
    });
  });
}

@NgModule({
  declarations: [
    AppComponent, HomeComponent, ProdutoListComponent, AmarracaoListComponent,
    EnderecoListComponent, EnderecoFormComponent, CartaCorrecaoListComponent
  ],
  imports: [
    BrowserModule,
    FormsModule,
    HttpClientModule,
    PoModule,
    AppRoutingModule, //rotear
    RouterModule.forRoot([]),
    PoTemplatesModule,
    ProtheusLibCoreModule
  ],
  providers: [
    {
      provide: APP_INITIALIZER,
      useFactory: initializeApp,
      deps: [ProAppConfigService, ProJsToAdvplService],
      multi: true
    }
  ],
  bootstrap: [AppComponent]
})
export class AppModule { }

