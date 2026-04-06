import { Component, OnInit, ViewChild } from '@angular/core';
import { PoTableColumn, PoInfoOrientation, PoNotificationService, PoTableAction, PoModule, PoMultiselectOption } from '@po-ui/ng-components'; //componentes poui
import { HttpClient, HttpClientModule, HttpParams } from '@angular/common/http';
import { environment } from '../../../environments/environment';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ProtheusLibCoreModule } from '@totvs/protheus-lib-core';
import { DetalheClienteService } from './services/detalheCliente.service';
import { Router } from '@angular/router';

declare var totvstec: any

@Component({
  selector: 'app-detalheCliente',
  standalone: true,
  imports: [
    CommonModule,
    PoModule,
    HttpClientModule,
    FormsModule,
    ProtheusLibCoreModule
  ],
  templateUrl: './detalheCliente.component.html',
  styleUrl: './detalheCliente.component.css'
})

export class DetalheClienteComponent implements OnInit {
  private intervalId: any;


  txtNotification: any;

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

  aDadosCli: any = localStorage.getItem('dadosCliente');

  colEmpresas: Array<PoTableColumn> = [];
  colFiliais: Array<PoTableColumn> = [];
  colPedido: Array<PoTableColumn> = [];
  colTitulo: Array<PoTableColumn> = [];


  // xDadosFil: Array<any> = [];
  // xDadosEmp: Array<any> = [];
  items: Array<any> = [];
  itemsFat: Array<any> = [];
  itemsFin: Array<any> = [];
  aStatus: Array<string> = [];

  horizontal: PoInfoOrientation = PoInfoOrientation.Horizontal;

  cEmpresa: string = '';
  cFilial: string = '';
  datepickerRangeFat: { start: string, end: string };
  datepickerRangeFin: { start: string, end: string };

  url_apiClientes: string = `${environment.apiVen}Clientes`;

  lCarga: boolean = false;

  constructor(
    public router: Router,
    private transportService: DetalheClienteService,
    private httpClient: HttpClient,
    private poNotification: PoNotificationService) {
    this.datepickerRangeFat = {
      start: this.formatDate(this.getFirstDayOfMonth()), // Primeiro dia do mês atual
      end: this.formatDate(new Date()) // Data atual
    };
    this.datepickerRangeFin = {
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
    this.lCarga = true;
    this.colEmpresas = this.transportService.colunaEmp();
    this.colFiliais = this.transportService.colunaFil();
    this.colPedido = this.transportService.colunaPed();
    this.colTitulo = this.transportService.colunaFin();
    this.dadosClienteCabec()
  }

  dadosClienteCabec() {
    let aCli = JSON.parse(this.aDadosCli)
    this.codigo = aCli.codigo;
    this.loja = aCli.loja;
    this.nome = aCli.nome;
    this.fant = aCli.fant;
    this.cnpj = aCli.cnpj;
    this.vendext = aCli.vendext;
    this.nomvend = aCli.nomvend;
    this.codusr = aCli.codusr;
    this.pessoa = aCli.pessoa;
    this.tipo = aCli.tipo;
    this.limite = aCli.limite;
    this.situ = aCli.situ;
    this.ender = aCli.ender;
    this.mun = aCli.mun;
    this.uf = aCli.uf;
    this.bloq = aCli.bloq;
    this.tel = aCli.tel;
    this.contac = aCli.contac;
    this.watzap = aCli.watzap;
    this.email = aCli.email;
    // this.poNotification.warning(aCli.fant)

  }
  voltaCadCli() {
    this.poNotification.success(`Voltando ao Cadastro de Clientes.`)
    this.router.navigate(['cliente'])
  }

  // 2. A função que vai chamar a assíncrona usando 'await'
  async chamaCad() {
    console.log("Iniciando a busca de dados...");

    // A palavra-chave 'await' pausa a execução até a Promise ser resolvida
    await this.atuCadastro();
    console.log("depois...");

    this.poNotification.warning(this.txtNotification);
    this.voltaCadCli()
  }

  atuCadastro() {
    let aCli = JSON.parse(this.aDadosCli)
    this.poNotification.warning('Atualizando os Registros!');
    if (this.tel != aCli.tel || this.contac != aCli.contac || this.watzap != aCli.watzap || this.email != aCli.email) {
      let params = new HttpParams();
      params = params.set('cOrig', 'b');
      params = params.set('tel', this.tel);
      params = params.set('contac', this.contac);
      params = params.set('watzap', this.watzap);
      params = params.set('email', this.email);
      params = params.set('codigo', aCli.codigo);
      params = params.set('loja', aCli.loja);

      this.httpClient.post(this.url_apiClientes, { params }).subscribe({
        next: (data: any) => {
            this.txtNotification = 'Registro Atualizado com Sucesso!';
        }, error: (error: any) => {
          if (error.status === 404) {
            this.txtNotification = 'Endereço não encontrado, contate o administrador do sistema! erro:' + error.status;
          } else if (error.status === 400) {
            this.txtNotification = 'Não foi possível conectar com servidor, contate o administrador do sistema! erro:' + error.status;
          }
        }
      });
    } else {
      this.txtNotification = 'Nenhuma atualização é necessária'
    }
  }

}
