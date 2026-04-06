import { Component, OnInit, ViewChild } from '@angular/core';
import { PoTableColumn, PoInfoOrientation, PoNotificationService, PoTableAction, PoModule, PoMultiselectOption } from '@po-ui/ng-components'; //componentes poui
import { HttpClient, HttpClientModule, HttpParams } from '@angular/common/http';
import { environment } from '../../../environments/environment';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { TransferService } from './services/transfer.service';
import { Router } from '@angular/router';
import { PoFieldModule } from '@po-ui/ng-components';
import { ProAppConfigService, ProThreadInfoService, ProUserInfo, ProtheusLibCoreModule } from '@totvs/protheus-lib-core';

@Component({
  selector: 'app-transfer',
  standalone: true,
  imports: [
    CommonModule,
    PoModule,
    HttpClientModule,
    FormsModule,
    ProtheusLibCoreModule
  ],
  templateUrl: './transfer.component.html',
  styleUrl: './transfer.component.css'
})

export class TransferComponent implements OnInit {
  private intervalId: any;
  cUserCode: any
  lCarga: boolean = false;
  transferCol: Array<PoTableColumn> = [];
  colTitulo: Array<any> = [];
  itemsTrf: Array<any> = [];
  aStatus: Array<string> = [];

  horizontal: PoInfoOrientation = PoInfoOrientation.Horizontal;

  cFile: any = ''
  url_apiTransf: string = `${environment.apiVen}buscaTransfers`;
  url_apiMail: string = `${environment.apiVen}Emails`;


  constructor(
    public router: Router,
    private getColunas: TransferService,
    private proThreadInfoService: ProThreadInfoService,
    private httpClient: HttpClient,
    private poNotification: PoNotificationService) {
  }

  ngOnInit(
  ) {
    this.getUserInfo();
    this.transferCol = this.getColunas.getColunas();
  }

  sendMailTransfer() {
    let params = new HttpParams();
    params = params.set('xcTipo', 'a');
    params = params.set('xcFrom', 'protheus@hidroall.com.br');
    params = params.set('xcTo', 'cmgalves@gmail.com');
    params = params.set('xcCc', 'analista.protheus@hidroall.com.br');
    params = params.set('xcBcc', 'javittic@gmail.com');
    params = params.set('xcSubject', 'Envio do protheus pelo portal');
    params = params.set('xcBody', 'Esta mensagem sera o corpo do email provisoriamente ate finalziar os testes...');
    this.lCarga = true;



    this.httpClient.get(this.url_apiMail, { params }).subscribe({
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
