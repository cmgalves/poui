import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { PoNotificationService, PoTableColumn } from '@po-ui/ng-components';

@Injectable({
  providedIn: 'root', // <---- Adiciona isto ao servi�o
})
export class ProlaboreService {

  constructor(
    private httpClient: HttpClient, 
    private poNotification: PoNotificationService
  ) { }
getColunas(): Array<PoTableColumn> {
    return [
      { property: 'filial', label: 'Filial', type: 'string' },
      { property: 'matric', label: 'Matrícula', type: 'string' },
      { property: 'nome', label: 'Nome Funcionário', type: 'string' },
      { property: 'valor', label: 'Valor Prolabore', type: 'string' },
      { property: 'pd', label: 'Cod Verba', type: 'string' },
      { property: 'data', label: 'Data', type: 'string' },
    ];
  }
}
