import { Component, OnInit, ViewChild } from '@angular/core';
import { PoTableColumn, PoInfoOrientation, PoNotificationService, PoTableAction, PoModule, PoDatepickerRange, PoMultiselectOption } from '@po-ui/ng-components'; //componentes poui
import { HttpClient, HttpClientModule, HttpParams } from '@angular/common/http';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ProtheusLibCoreModule } from '@totvs/protheus-lib-core';
import { Router } from '@angular/router';

declare var totvstec: any

@Component({
  selector: 'app-inicio',
  standalone: true,
  imports: [
    CommonModule,
    PoModule,
    HttpClientModule,
    FormsModule,
    ProtheusLibCoreModule
  ],
  templateUrl: './inicio.component.html',
  styleUrl: './inicio.component.css'
})

export class InicioComponent implements OnInit {
  private intervalId: any;

  horizontal: PoInfoOrientation = PoInfoOrientation.Horizontal;
  telaInic = '/src/assets/telaInic.png'
  aTipo: Array<any> = ['funcionario', 'fiscal', 'banco', 'transporte'];


  constructor(
    public router: Router,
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

  ngOnInit() { }
  acessoCad(a: string, b: string) {
    let c = a
    if (c === 'funcionario') {

      this.poNotification.success(`Foi selecionada a tela de Detalhes do Funcionario.`)
      // this.router.navigate(['funcionario'])
      this.router.navigate(['detalheFuncionario'])
    }

    if (c === 'banco') {

      this.poNotification.success(`Foi selecionada a tela de Detalhes do Banco.`)
      // this.router.navigate(['detalheFuncionario'])
    }

    if (c === 'vendedor') {

      this.poNotification.success(`Foi selecionada a tela de Detalhes do Vendedor.`)
      // this.router.navigate(['detalheFuncionario'])
    }

    if (c === 'transportador') {

      this.poNotification.success(`Foi selecionada a tela de Detalhes do Transportador.`)
      // this.router.navigate(['detalheFuncionario'])
    }

    c = b
  }



}
