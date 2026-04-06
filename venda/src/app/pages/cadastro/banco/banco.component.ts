import { Component, OnInit, ViewChild } from '@angular/core';
import { PoTableColumn, PoInfoOrientation, PoNotificationService, PoTableAction, PoModule, PoDatepickerRange, PoMultiselectOption } from '@po-ui/ng-components'; //componentes poui
import { HttpClient, HttpClientModule, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ProtheusLibCoreModule } from '@totvs/protheus-lib-core';
import { BancoService } from './services/banco.service';
import { environment } from '../../../../environments/environment';

declare var totvstec: any

@Component({
  selector: 'app-banco',
  standalone: true,
  imports: [
    CommonModule,
    PoModule,
    HttpClientModule,
    FormsModule,
    ProtheusLibCoreModule
  ],
  templateUrl: './banco.component.html',
  styleUrl: './banco.component.css'
})

export class BancoComponent implements OnInit {
  private intervalId: any;

  colunas: Array<PoTableColumn> = [];
  items: Array<any> = [];

  horizontal: PoInfoOrientation = PoInfoOrientation.Horizontal;

  url_api: string = `${environment.apiVen}Bancos`;



  lCarga: boolean = false;


  constructor(
    private getColunas: BancoService,
    private httpClient: HttpClient,
    private poNotification: PoNotificationService) {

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
    params = params.set('cFil', '07');
    params = params.set('cBanco', '422');
    // params = params.set('EmisI', this.dateEmissao.start);
    // params = params.set('EmisF', this.dateEmissao.end);
    // params = params.set('VencI', this.dateEmissao.start);
    // params = params.set('VencF', this.dateEmissao.end);
    // params = params.set('cStatus', this.aStatus.join(','));
    
    this.httpClient.get(this.url_api, {params}).subscribe({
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


  detalhesBanco(a: string, b: string) {
    let ave = 'maria'

  }
}
