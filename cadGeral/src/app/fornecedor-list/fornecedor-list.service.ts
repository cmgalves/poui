import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { PoTableColumn } from '@po-ui/ng-components';
import { Observable } from 'rxjs';
import { getApiConfig } from '../config/api.config';

@Injectable({
  providedIn: 'root'
})
export class FornecedorListService {

  constructor(private http: HttpClient) { }

  private getApiRest(): string {
    return getApiConfig().baseUrl;
  }

  private getRequestOptions() {
    const config = getApiConfig();
    if (!config.username || !config.password) {
      return {};
    }

    const authorization = btoa(`${config.username}:${config.password}`);

    return {
      headers: new HttpHeaders({
        Authorization: `Basic ${authorization}`
      })
    };
  }

  //Método responsável por buscar e listar nossos fornecedores
  getSupplierList(): Observable<any> {
    return this.http.get(this.getApiRest() + '/2', this.getRequestOptions()); //supplier
  }


  //Método para remover Fornecedor
  deleteSupplier(Id: string, type: string = '2') {
    return this.http.delete(this.getApiRest() + `/${type}/${Id}`, this.getRequestOptions());
  }


  //Método responsável por converter em nomes mais legiveis para usuário
  getColumns(): Array<PoTableColumn> {
    return [
      { property: 'code', label: 'Código' },
      { property: 'storeId', label: 'Loja' },
      { property: 'name', label: 'Nome' },
      {
        property: 'strategicCustomerType', label: 'Fisica/Juridica',
        type: 'label',
        labels: [
          { value: 'F', color: 'color-08', label: 'Física' },
          { value: 'J', color: 'color-12', label: 'Juridica' }
        ]
      },
      {
        property: 'registerSituation', label: 'Situação',
        type: 'label',
        labels: [
          { value: '1', color: 'color-07', label: 'Inativo' },
          { value: '2', color: 'color-11', label: 'Ativo' },
          { value: '3', color: 'color-09', label: 'Cancelado' },
          { value: '4', color: 'color-12', label: 'Pendente' },
          { value: '5', color: 'color-08', label: 'Suspenso' }
        ]
      },
    ];
  }

}
