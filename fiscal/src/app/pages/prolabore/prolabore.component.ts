import { Component, OnInit, ViewChild } from '@angular/core';
import { PoTableColumn, PoInfoOrientation, PoNotificationService, PoTableAction, PoModule, PoMultiselectOption } from '@po-ui/ng-components'; //componentes poui
import { HttpClient, HttpClientModule, HttpParams } from '@angular/common/http';
import { environment } from '../../../environments/environment';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { PoFieldModule } from '@po-ui/ng-components';
import { ProAppConfigService, ProThreadInfoService, ProUserInfo, ProtheusLibCoreModule } from '@totvs/protheus-lib-core';
import { ProlaboreService } from './services/prolabore.service';

@Component({
  selector: 'app-prolabore',
  standalone: true,
  imports: [
    CommonModule,
    PoModule,
    HttpClientModule,
    FormsModule,
    ProtheusLibCoreModule
  ],
  templateUrl: './prolabore.component.html',
  styleUrl: './prolabore.component.css'
})

export class ProlaboreComponent implements OnInit {
  private intervalId: any;
  
  codigo: any;
  loja: any;
  nome: any;
  fant: any;
  cnpj: any;
  vendext: any;
  nomvend: any;
  codusr: any;
  pessoa: any;
  tipo: any;
  limite: any;
  situ: any;
  ender: any;
  mun: any;
  uf: any;
  bloq: any;
  tel: any;
  contac: any;
  watzap: any;
  email: any;
  cUserCode: any
  lCarga: boolean = false;
  prolaboreCol: Array<PoTableColumn> = [];
  colTitulo: Array<any> = [];
  itemsTrf: Array<any> = [];
  aStatus: Array<string> = [];

  horizontal: PoInfoOrientation = PoInfoOrientation.Horizontal;

  cFile: any = ''
  url_apiTransf: string = `${environment.apiVen}buscaProlabores`;
  url_apiMail: string = `${environment.apiVen}Emails`;


  constructor(
    public router: Router,
    private getColunas: ProlaboreService,
    private proThreadInfoService: ProThreadInfoService,
    private httpClient: HttpClient,
    private poNotification: PoNotificationService) {
  }

  ngOnInit(
  ) {
    this.prolaboreCol = this.getColunas.getColunas();
    this.lCarga = false;
    this.getUserInfo();
    
  }

    buscaDados() {
    let params = new HttpParams();
    params = params.set('cUserCode', this.cUserCode);
    this.lCarga = true;

    this.httpClient.get(this.url_apiTransf, { params }).subscribe({
      next: (data: any) => {
        if (data) {
          this.itemsTrf = data.items;
        } else {
          this.poNotification.warning('Sem registros na Pesquisa!');
        }
        this.lCarga = false;
      }, error: (error: any) => {
        this.lCarga = false;
        if (error.status === 404) {
          this.poNotification.error('Endereço não encontrado, contate o administrador do sistema! erro:' + error.status);
        } else if (error.status === 400) {
          this.poNotification.error('Não foi possível conectar com servidor, contate o administrador do sistema! erro:' + error.status);
        }
      }
    });
  }


  getUserInfo(): void {
    this.proThreadInfoService.getUserInfoThread().subscribe({
      next: (res: ProUserInfo) => {
        this.cUserCode = res.id;
        this.buscaDados();
      },
      error: (error) => {
        // Trate os erros, se necessário
        this.poNotification.error('Ocorreu um erro ao obter as informações do usuário:' + error.message);
      }
    });
  }
}
