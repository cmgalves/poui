import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { getApiConfig } from '../b_config/configGeral';

@Injectable({
  providedIn: 'root'
})
export class EnderecoFormService {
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
      const cleaned = text.replace(/,\s*([}\]])/g, '$1');
      return JSON.parse(cleaned);
    } catch(e) {
      console.error('Falha ao parsear JSON adaptado:', e);
      return {};
    }
  }

  getEndereco(filial: string, endereco: string): Observable<any> {
    const options: any = this.getRequestOptions();
    options.responseType = 'text';

    return this.http.get(this.getApiRest() + `/lista?FILIAL=${filial}`, options).pipe(
       map(res => this.parseInvalidJson(res as unknown as string))
    );
  }

  postNewEndereco(body: string): Observable<any> {
    return this.http.post(this.getApiRest() + '/inclui', body, this.getRequestOptions());
  }

  putEndereco(body: string): Observable<any> {
    return this.http.put(this.getApiRest() + '/edita', body, this.getRequestOptions());
  }
}
