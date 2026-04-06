import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Router } from '@angular/router';
import { PoNotificationService, PoTableColumn } from '@po-ui/ng-components';

@Injectable({
  providedIn: 'root', // <---- Adiciona isto ao serviço
})
export class NotaService {

  constructor(
    public router: Router,
    private httpClient: HttpClient,
    private poNotification: PoNotificationService
  ) { }


  getColunas(): Array<PoTableColumn> {
    return [
      { property: 'filial', label: 'Filial', type: 'string' },
      { property: 'nota', label: 'Nota Fiscal', type: 'string' },
      { property: 'serie', label: 'Série', type: 'string' },
      { property: 'codigo', label: 'Codigo', type: 'string' },
      { property: 'loja', label: 'Loja', type: 'string' },
      { property: 'nome', label: 'Razão Social', type: 'string' },
      { property: 'fant', label: 'Nome Fantasia', type: 'string' },
      { property: 'vendext', label: 'Vendedor', type: 'string' },
      { property: 'nomvend', label: 'Nome Vendedor', type: 'string' },
      { property: 'emissao', label: 'Emissão', type: 'string' },
    ];
  }
  detalhesNota(a: any, dadosLin: any) {
    localStorage.setItem('dadosNota', JSON.stringify(dadosLin));
    this.router.navigate(['detalheNota'])
  }

}