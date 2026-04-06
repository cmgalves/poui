import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Router } from '@angular/router';
import { PoNotificationService, PoTableColumn } from '@po-ui/ng-components';

@Injectable({
  providedIn: 'root', // <---- Adiciona isto ao serviço
})
export class TituloService {

  constructor(
    public router: Router,
    private httpClient: HttpClient,
    private poNotification: PoNotificationService
  ) { }


  getColunas(): Array<PoTableColumn> {
    return [
      { property: 'filial', label: 'Filial', type: 'string' },
      { property: 'prefixo', label: 'Prefixo', type: 'string' },
      { property: 'titulo', label: 'Titulo', type: 'string' },
      { property: 'parcela', label: 'Parcela', type: 'string' },
      { property: 'tipo', label: 'Tipo', type: 'string' },
      { property: 'codigo', label: 'Codigo', type: 'string' },
      { property: 'loja', label: 'Loja', type: 'string' },
      { property: 'nome', label: 'Razão Social', type: 'string' },
      { property: 'fant', label: 'Nome Fantasia', type: 'string' },
      { property: 'vendext', label: 'Vendedor', type: 'string' },
      { property: 'nomvend', label: 'Nome Vendedor', type: 'string' },
      { property: 'vlrTit', label: 'Valor Total', type: 'string' },
      { property: 'emissao', label: 'Emissão', type: 'string' },
      { property: 'vencrea', label: 'Vencimento', type: 'string' },
    ];
  }

  detalhesTitulo(a: any, dadosLin: any) {
    localStorage.setItem('dadosTitulo', JSON.stringify(dadosLin));
    this.router.navigate(['detalheTitulo'])
  }

}