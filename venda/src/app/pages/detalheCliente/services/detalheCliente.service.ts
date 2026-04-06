import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { PoNotificationService, PoTableColumn } from '@po-ui/ng-components';

@Injectable({
  providedIn: 'root', // <---- Adiciona isto ao servi�o
})
export class DetalheClienteService {

  constructor(
    private httpClient: HttpClient, 
    private poNotification: PoNotificationService
  ) { }

colunaEmp(): Array<PoTableColumn> {
    return [
      { property: 'empresa', label: 'Empresa', type: 'string' },
      { property: 'nome', label: 'Nome', type: 'string' },
      { property: 'razao', label: 'Razao', type: 'string' },
    ];
  }

  colunaFil(): Array<PoTableColumn> {
    return [
      { property: 'empresa', label: 'Empresa', type: 'string' },
      { property: 'filial', label: 'Filial', type: 'string' },
      { property: 'nome', label: 'Nome', type: 'string' },
      { property: 'razao', label: 'Razao', type: 'string' },
    ];
  }

  colunaPed(): Array<PoTableColumn> {
    return [
      { property: 'filial', label: 'Filial', type: 'string' },
      { property: 'pedido', label: 'Pedido', type: 'string' },
      { property: 'codCli', label: 'Cliente', type: 'string' },
      { property: 'lojCli', label: 'Loja', type: 'string' },
      { property: 'nome', label: 'Mone do Cliente', type: 'string' },
      { property: 'condPag', label: 'Cond Pag', type: 'string' },
      { property: 'transp', label: 'Transp', type: 'string' },
      { property: 'vend1', label: 'Vendedor 1', type: 'string' },
      { property: 'vend2', label: 'Vendedor 2', type: 'string' },
      { property: 'tpFrete', label: 'Tipo Frete', type: 'string' },
      { property: 'emissao', label: 'Emissao', type: 'string' },
    ];
  }

  colunaFin(): Array<PoTableColumn> {
    return [
      { property: 'filial', label: 'Filial', type: 'string' },
      { property: 'titulo', label: 'Titulo', type: 'string' },
      { property: 'prefixo', label: 'Prefixo', type: 'string' },
      { property: 'parcela', label: 'Parcela', type: 'string' },
      { property: 'tipo', label: 'Tipo', type: 'string' },
      { property: 'cliente', label: 'Cliente', type: 'string' },
      { property: 'loja', label: 'Loja', type: 'string' },
      { property: 'nome', label: 'Mone do Cliente', type: 'string' },
      { property: 'valor', label: 'Valor', type: 'string' },
      { property: 'vencrea', label: 'Vencimento', type: 'string' },
      { property: 'emissao', label: 'Emissao', type: 'string' },
    ];
  }
}