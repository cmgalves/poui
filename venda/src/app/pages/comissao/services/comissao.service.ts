import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Router } from '@angular/router';
import { PoNotificationService, PoTableColumn } from '@po-ui/ng-components';

@Injectable({
  providedIn: 'root', // <---- Adiciona isto ao serviço
})
export class ComissaoService {

  constructor(
    public router: Router,
    private httpClient: HttpClient,
    private poNotification: PoNotificationService
  ) { }


  getColunas(): Array<PoTableColumn> {
    return [
      { property: 'filial', label: 'Filial', type: 'string' },
      { property: 'data', label: 'Data', type: 'string' },
      { property: 'codusr', label: 'Usuário', type: 'string' },
      { property: 'codigo', label: 'Codigo', type: 'string' },
      { property: 'loja', label: 'Loja', type: 'string' },
      { property: 'nome', label: 'Razão Social', type: 'string' },
      { property: 'vencMin', label: 'Venc Mínimo', type: 'string' },
      { property: 'vencMax', label: 'Venc Máximo', type: 'string' },
      { property: 'base', label: 'Base', type: 'string' },
      { property: 'comis', label: 'Comissão', type: 'string' },
      { property: 'nummed', label: 'NumMed', type: 'string' },
      { property: 'xcd', label: 'XCD', type: 'string' },
    ];
  }

  detalhesComissao(a: any, dadosLin: any) {
    localStorage.setItem('dadosComissao', JSON.stringify(dadosLin));
    this.router.navigate(['detalheComissao'])
  }

}