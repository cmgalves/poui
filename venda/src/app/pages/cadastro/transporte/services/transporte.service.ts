import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { PoNotificationService, PoTableColumn } from '@po-ui/ng-components';

@Injectable({
  providedIn: 'root', // <---- Adiciona isto ao serviço
})
export class TransporteService {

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
      { property: 'cnpj', label: 'CNPJ', type: 'string' },
      { property: 'email', label: 'E-mail', type: 'string' },
    ];
  }



  detalhesTransporte(a: string, b: string) {
    
    let ave = 'maria'
    console.log('dasknkakmmk')
    
    alert('dasdasda')

  }
  // {
  //   property: 'codigo', label: 'Codigo Transporte', type: 'link',
  //   tooltip: 'Acesso aos detalhes do cadastro'
  // },

}