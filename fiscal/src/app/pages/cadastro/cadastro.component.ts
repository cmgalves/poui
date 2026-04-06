import { Component, OnInit, ViewChild } from '@angular/core';
import { PoTableColumn, PoInfoOrientation, PoTableAction, PoModule, PoDatepickerRange, PoMultiselectOption, PoNotificationService } from '@po-ui/ng-components'; //componentes poui
import { HttpClient, HttpClientModule, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ProtheusLibCoreModule } from '@totvs/protheus-lib-core';
import { Router, RouterModule, Routes } from '@angular/router';

declare var totvstec: any

@Component({
  selector: 'app-cadastro',
  standalone: true,
  imports: [
    CommonModule,
    PoModule,
    HttpClientModule,
    FormsModule,
    ProtheusLibCoreModule
  ],
  templateUrl: './cadastro.component.html',
  styleUrl: './cadastro.component.css',
  providers: [PoNotificationService],
})

export class CadastroComponent implements OnInit {
  private intervalId: any;

  horizontal: PoInfoOrientation = PoInfoOrientation.Horizontal;
  aTipo: Array<any> = ['funcionario', 'fiscal', 'banco', 'transporte'];


  constructor(
    public router: Router,
    private httpClient: HttpClient,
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

  ngOnInit() { }
  acessoCad(xTipo: string) {
    localStorage.removeItem('tipoCad');
    
    
    if (xTipo == this.aTipo[0]) {
      localStorage.setItem('tipoCad', this.aTipo[0]);
      this.router.navigate([xTipo])
    }
    if (xTipo == this.aTipo[1]) {
      localStorage.setItem('tipoCad', this.aTipo[1]);
      this.router.navigate([xTipo])
    }
    if (xTipo == this.aTipo[2]) {
      localStorage.setItem('tipoCad', this.aTipo[2]);
      // return this.httpClient.get(`https://po-sample-api.onrender.com/v1/heroes/${this.aTipo[1]}`);
      this.router.navigate([xTipo])
    }
    if (xTipo == this.aTipo[3]) {
      localStorage.setItem('tipoCad', this.aTipo[3]);
      this.router.navigate([xTipo])
    }
    this.poNotification.success(`Tipo selecionado ${xTipo}!`)
  }

}
