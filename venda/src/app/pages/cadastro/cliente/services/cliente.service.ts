import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Router } from '@angular/router';
import { PoNotificationService, PoTableColumn } from '@po-ui/ng-components';

@Injectable({
  providedIn: 'root', // <---- Adiciona isto ao serviço
})
export class ClienteService {

  constructor(
    public router: Router,
    private httpClient: HttpClient,
    private poNotification: PoNotificationService
  ) { }


  getColunas(): Array<PoTableColumn> {
    return [
      {
        property: 'bloq', label: 'Cliente Bloqueado', type: 'label',
        labels: [
          { value: 'SIM', color: 'color-08', label: 'Sim', textColor: 'white', },
          { value: 'NAO', color: 'color-10', label: 'Não', textColor: 'white', },
        ]
      },
      {
        property: 'codigo',
        label: 'Codigo Cliente',
        type: 'link',
        tooltip: 'Acesso aos detalhes do cadastro',
        action: (value: any, row: any) => {
          this.detalhesCliente(value, row);
        },
      },
      { property: 'loja', label: 'Loja', type: 'string' },
      { property: 'nome', label: 'Razão Social', type: 'string' },
      { property: 'fant', label: 'Nome Fantasia', type: 'string' },
      { property: 'cnpj', label: 'CNPJ', type: 'string' },
      { property: 'vendext', label: 'Vendedor', type: 'string' },
      { property: 'nomvend', label: 'Nome Vendedor', type: 'string' },
      { property: 'pessoa', label: 'Tipo Pessoa', type: 'string' },
      { property: 'tipo', label: 'Tipo Cliente', type: 'string' },
      { property: 'limite', label: 'Limite de Crédito', type: 'string' },
      { property: 'situ', label: 'Situação', type: 'string' },
      { property: 'ender', label: 'Endereço', type: 'string' },
      { property: 'mun', label: 'Município', type: 'string' },
      { property: 'uf', label: 'UF', type: 'string' },
      { property: 'tel', label: 'Telefone', type: 'string' },
      { property: 'contac', label: 'Contato', type: 'string' },
      { property: 'watzap', label: 'Whats App', type: 'string' },
      { property: 'email', label: 'E-Mail', type: 'string' },
    ];
  }

  detalhesCliente(a: any, dadosLin: any) {
    localStorage.setItem('dadosCliente', JSON.stringify(dadosLin));
    this.router.navigate(['detalheCliente'])
  }

}