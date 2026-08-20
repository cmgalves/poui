import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { PoTableColumn } from '@po-ui/ng-components';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { getApiConfig } from '../b_config/configGeral';

@Injectable({
  providedIn: 'root'
})
export class EnderecoListService {
  constructor(private http: HttpClient) { }

  private getApiRest(): string {
    return getApiConfig().zedUrl;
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

  private parseInvalidJson(text: string): any {
    if (!text) return {};
    try {
      // Remove trailing commas antes das chaves e colchetes (ex: ,} vira })
      const cleaned = text.replace(/,\s*([}\]])/g, '$1');
      return JSON.parse(cleaned);
    } catch(e) {
      console.error('Falha ao parsear JSON adaptado:', e);
      return {};
    }
  }

  getEnderecoList(): Observable<any> {
    const options: any = this.getRequestOptions();
    options.responseType = 'text'; // Tira o parse automatico do Angular
    return this.http.get(this.getApiRest() + '/lista', options).pipe(
      map(res => this.parseInvalidJson(res as unknown as string))
    );
  }

  deleteEndereco(filial: string = '', endereco: string) {
    return this.http.delete(this.getApiRest() + `/exclui?ZED_FILIAL=${filial}&ZED_ENDERE=${endereco}`, this.getRequestOptions());
  }

  getAvailableAddresses(): Observable<any> {
    const options: any = this.getRequestOptions();
    options.responseType = 'text'; 
    return this.http.get(this.getApiRest() + '/listaEndereco', options).pipe(
      map(res => this.parseInvalidJson(res as unknown as string))
    );
  }

  syncRegistros(): Observable<any> {
    const options: any = this.getRequestOptions();
    options.responseType = 'text'; 
    return this.http.get(this.getApiRest() + '/atualiza', options).pipe(
      map(res => this.parseInvalidJson(res as unknown as string))
    );
  }

  trocaEndereco(body: any): Observable<any> {
    return this.http.put(this.getApiRest() + '/trocaEndereco', JSON.stringify(body), this.getRequestOptions());
  }

  getColumns(): Array<PoTableColumn> {
    return [
      { property: 'ZED_PRODUT', label: 'Produto' },
      { property: 'ZED_LOTECT', label: 'Lote' },
      { property: 'ZED_ENDERE_DISPLAY', label: 'Endereço', type: 'link' },
      { property: 'ZED_DTVALI', label: 'Validade' },
      { property: 'ZED_SALDO', label: 'Saldo', type: 'number' },
      { property: 'ZED_FILIAL', label: 'Filial' },
      { property: 'ZED_LOCAL', label: 'Almoxarifado' }
    ];
  }
}
