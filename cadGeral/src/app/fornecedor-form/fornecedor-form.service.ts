import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';

import { Supplier } from '../model/supplierModel';
import { getApiConfig } from '../config/api.config';


@Injectable({
  providedIn: 'root'
})
export class FornecedorFormService {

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
      headers: {
        Authorization: `Basic ${authorization}`
      }
    };
  }

  //Metódo para criar um novo Fornecedor
  postNewSupplier(body: string) {
    return this.http.post(this.getApiRest(), body, this.getRequestOptions());
  }

  //Metódo para recuperar um Fornecedor
  /**type = 1 = cliente 
   *        2 = fornecedor
   *        3 = ambos
  */
  getSupplier(SupplierId: string, type: string = '2') {
    return this.http.get<Supplier>(this.getApiRest() + `/${type}/${SupplierId}`, this.getRequestOptions());
  }

  //Metódo para Alterar um Fornecedor
  /**type = 1 = cliente 
 *        2 = fornecedor
 *        3 = ambos
*/
  putSupplier(SupplierId: string, body: string, type: string = '2') {
    return this.http.put(this.getApiRest() + `/${type}/${SupplierId}`, body, this.getRequestOptions());
  }
}
