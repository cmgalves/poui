import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { PoNotificationService, PoTableColumn } from '@po-ui/ng-components';

@Injectable({
  providedIn: 'root', // <---- Adiciona isto ao serviço
})
export class BancoService {

  constructor(
    private httpClient: HttpClient,
    private poNotification: PoNotificationService
  ) { }


  getColunas(): Array<PoTableColumn> {
    return [
      { property: 'filial', label: 'Filial', type: 'string' },
      { property: 'codigo', label: 'Codigo', type: 'string' },
      { property: 'nome', label: 'Razão Social', type: 'string' },
      { property: 'reduz', label: 'Nome Reduzido', type: 'string' },
      { property: 'ender', label: 'Endereço', type: 'string' },
      { property: 'agencia', label: 'Agência', type: 'string' },
      { property: 'conta', label: 'Conta', type: 'string' },
    ];
  }

  detalhesBanco(a: string, b: string) {
    let ave = 'maria'
    console.log('dasknkakmmk')
    alert('dasdasda')
  }

}