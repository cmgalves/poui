import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Router } from '@angular/router';
import { PoNotificationService, PoTableColumn } from '@po-ui/ng-components';

@Injectable({
  providedIn: 'root', // <---- Adiciona isto ao serviço
})
export class PedidoService {

  constructor(
    public router: Router,
    private httpClient: HttpClient,
    private poNotification: PoNotificationService
  ) { }


  getColunas(): Array<PoTableColumn> {
    return [
      { property: 'filial', label: 'Filial', type: 'string' },
      { property: 'pedido', label: 'Pedido', type: 'string' },
      { property: 'codigo', label: 'Codigo', type: 'string' },
      { property: 'loja', label: 'Loja', type: 'string' },
      { property: 'nome', label: 'Razão Social', type: 'string' },
      { property: 'fant', label: 'Nome Fantasia', type: 'string' },
      { property: 'condPag', label: 'Cond Pagto', type: 'string' },
      { property: 'vendext', label: 'Vendedor', type: 'string' },
      { property: 'nomvend', label: 'Nome Vendedor', type: 'string' },
      { property: 'transp', label: 'Transportadora', type: 'string' },
      { property: 'totped', label: 'Total dop Pedido', type: 'string' },
      { property: 'nota', label: 'Nota Fiscal', type: 'string' },
      { property: 'tpFrete', label: 'Tipo Frete', type: 'string' },
      { property: 'emissao', label: 'Emissão', type: 'string' },
    ];
  }

  detalhesPedido(a: any, dadosLin: any) {
    localStorage.setItem('dadosPedido', JSON.stringify(dadosLin));
    this.router.navigate(['detalhePedido'])
  }

}