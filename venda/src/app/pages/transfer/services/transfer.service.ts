import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { PoNotificationService, PoTableColumn } from '@po-ui/ng-components';

@Injectable({
  providedIn: 'root', // <---- Adiciona isto ao servi�o
})
export class TransferService {

  constructor(
    private httpClient: HttpClient, 
    private poNotification: PoNotificationService
  ) { }
getColunas(): Array<PoTableColumn> {
    return [
      { property: 'vend', label: 'Codigo Vendedor', type: 'string' },
      { property: 'nome', label: 'Nome Vendedor', type: 'string' },
      { property: 'mes', label: 'Mês', type: 'string' },
      { property: 'ano', label: 'Ano', type: 'string' },
      { property: 'dtinteg', label: 'Dia Integração', type: 'string' },
      { property: 'hrinteg', label: 'Hora Integração', type: 'string' },
      { property: 'arquivo', label: 'Arquivo', type: 'string' },
      { property: 'tamanho', label: 'Tamanho Arquivo', type: 'string' },
    ];
  }
}
