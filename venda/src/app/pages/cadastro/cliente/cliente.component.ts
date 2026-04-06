import { Component, OnInit, ViewChild } from '@angular/core';
import { PoTableColumn, PoInfoOrientation, PoNotificationService, PoTableAction, PoModule, PoDatepickerRange, PoMultiselectOption } from '@po-ui/ng-components'; //componentes poui
import { HttpClient, HttpClientModule, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ClienteService } from './services/cliente.service';
import { environment } from '../../../../environments/environment';
import { ProAppConfigService, ProThreadInfoService, ProUserInfo, ProtheusLibCoreModule } from '@totvs/protheus-lib-core';

declare var totvstec: any

@Component({
  selector: 'app-cliente',
  standalone: true,
  imports: [
    CommonModule,
    PoModule,
    HttpClientModule,
    FormsModule,
    ProtheusLibCoreModule
  ],
  templateUrl: './cliente.component.html',
  styleUrl: './cliente.component.css'
})

export class ClienteComponent implements OnInit {
  private intervalId: any;


  cUserCode: any
  colunas: Array<PoTableColumn> = [];
  items: Array<any> = [];
  horizontal: PoInfoOrientation = PoInfoOrientation.Horizontal;
  url_api: string = `${environment.apiVen}Clientes`;
  lCarga: boolean = false;

  constructor(
    private getColunas: ClienteService,
    private httpClient: HttpClient,
    private proThreadInfoService: ProThreadInfoService,
    private poNotification: PoNotificationService,
  ) {

  }

  // Pega o primeiro dia do mes atual
  getFirstDayOfMonth(): Date {
    const date = new Date();
    return new Date(date.getFullYear(), date.getMonth(), 1);
  }

  formatDate(date: Date): string {
    return date.toISOString().substring(0, 10); // Obt�m a data no formato 'YYYY-MM-DD'
  }

  ngOnInit() {
    this.colunas = this.getColunas.getColunas();
    this.lCarga = true;
    this.buscaDados();
  }

  buscaDados() {
    let params = new HttpParams();
    params = params.set('cOrig', 'a');
    params = params.set('tel', '');
    params = params.set('contac', '');
    params = params.set('watzap', '');
    params = params.set('email', '');
    params = params.set('codigo', '');
    params = params.set('loja', '');


    this.httpClient.post(this.url_api, { params }).subscribe({
      next: (data: any) => {
        if (data) {
          this.items = data.items;
        } else {
          this.poNotification.warning('Nenhum registro encontrado!');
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
