import { Component, OnInit, ViewChild } from '@angular/core';
import { PoTableColumn, PoInfoOrientation, PoNotificationService, PoTableAction, PoModule, PoDatepickerRange, PoMultiselectOption } from '@po-ui/ng-components'; //componentes poui
import { HttpClient, HttpClientModule, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ProtheusLibCoreModule } from '@totvs/protheus-lib-core';
import { ConsultaService } from './services/consulta.service';

declare var totvstec: any

@Component({
  selector: 'app-consulta',
  standalone: true,
  imports: [
    CommonModule,
    PoModule,
    HttpClientModule,
    FormsModule,
    ProtheusLibCoreModule
  ],
  templateUrl: './consulta.component.html',
  styleUrl: './consulta.component.css'
})

export class ConsultaComponent implements OnInit {
  private intervalId: any;

  dateEmissao: { start: string, end: string };
  dateVencimento: { start: string, end: string };
  qtdeTodos: string | undefined = '0';
  qtdeCarteira: string | undefined = '0';
  qtdeBanco: string | undefined = '0';
  qtdeProtesto: string | undefined = '0';
  colunas: Array<PoTableColumn> = [];
  colunasEmp: Array<PoTableColumn> = [];
  colunasFil: Array<PoTableColumn> = [];
  items: Array<any> = [];
  aStatus: Array<string> = [];
  cEmp: string = '';
  cFilial: string = '';

  optionsStatus: Array<PoMultiselectOption> = [
    { value: '01', label: 'Carteira', },
    { value: '04', label: 'Banco' },
    { value: '07', label: 'Protesto', },
  ];

  horizontal: PoInfoOrientation = PoInfoOrientation.Horizontal;

  url_api: string = `${environment.apiCtb}titGeral`;
  url_apiTotalTitulos: string = `${environment.apiCtb}totalizador`;
  // url_apiEmpresa: string = `${environment.apiCad}listaEmpresas`;
  url_apiFilial: string = `${environment.apiCad}listaFilial`;

  lCarregandoOS: boolean = false;

  constructor(private getServ: ConsultaService, private httpClient: HttpClient, private poNotification: PoNotificationService) {
    this.dateEmissao = {
      start: this.formatDate(this.getFirstDayOfMonth()), // Primeiro dia do mês atual
      end: this.formatDate(new Date()) // Data atual
    };

    this.dateVencimento = {
      start: this.formatDate(this.getFirstDayOfMonth()), // Primeiro dia do mês atual
      end: this.formatDate(new Date()) // Data atual
    };

  }

  // Pega o primeiro dia do mes atual
  getFirstDayOfMonth(): Date {
    const date = new Date();
    return new Date(date.getFullYear(), date.getMonth(), 1);
  }

  formatDate(date: Date): string {
    return date.toISOString().substring(0, 10); // Obt�m a data no formato 'YYYY-MM-DD'
  }

  ngOnInit(

  ) {
    this.colunas = this.getServ.getColunas();
    this.colunasEmp = this.getServ.getColumns_Emp();
    this.colunasFil = this.getServ.getColumns_Fil();
  }

  pesquisar() {

    let params = new HttpParams();
    params = params.set('cFil', this.cFilial);
    params = params.set('EmisI', this.dateEmissao.start);
    params = params.set('EmisF', this.dateEmissao.end);
    params = params.set('VencI', this.dateEmissao.start);
    params = params.set('VencF', this.dateEmissao.end);
    params = params.set('cStatus', this.aStatus.join(','));

    this.lCarregandoOS = true;

    this.httpClient.get(this.url_api, { params }).subscribe({
      next: (data: any) => {

        if (data) {
          this.items = data;
        } else {
          this.poNotification.warning('Nenhum registro encontrado!');
        }

        this.lCarregandoOS = false;

      }, error: (error: any) => {
        this.lCarregandoOS = false;
        if (error.status === 404) {
          this.poNotification.error('Endereço não encontrado, contate o administrador do sistema! erro:' + error.status);

        } else if (error.status === 400) {
          this.poNotification.error('Não foi possível conectar com servidor, contate o administrador do sistema! erro:' + error.status);
        }

      }
    });

  }

}
