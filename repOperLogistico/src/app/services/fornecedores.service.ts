import { inject, Injectable, signal } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { Fornecedor, FornecedoresResponse } from '../model/fornecedores.interface';
import { configGeral } from '../b_config/configGeral';

@Injectable({
  providedIn: 'root',
})
export class FornecedoresService {
  constructor(private http: HttpClient) { }

  private getRequestOptions() {

    return {
      headers: new HttpHeaders({
        'Authorization': 'Basic d2ViLmFwaTpueDIwMjZAI0FwaU5leG9z',
        'Content-Type': 'application/json'
      })
    };
  }

  private parseInvalidJson(text: string): any {
    if (!text) return {};
    try {
      // Remove trailing commas (ex: ,} -> })
      let cleaned = text.replace(/,\s*([}\]])/g, '$1');

      // Remove caracteres de controle inválidos em strings (ASCII 0-31), como \n, \r, \t soltos no meio do valor
      cleaned = cleaned.replace(/[\x00-\x1F\x7F]/g, ' ');

      return JSON.parse(cleaned);
    } catch (e) {
      console.error('Falha ao parsear JSON adaptado:', e);
      return {};
    }
  }
  // private readonly http = inject(HttpClient);
  private readonly apiUrl = `${configGeral.apiUrl}supplier`;

  private readonly headers = new HttpHeaders({
    'Authorization': 'Basic d2ViLmFwaTpueDIwMjZAI0FwaU5leG9z',
    'Content-Type': 'application/json'
  });


  getFornecedores(): Observable<any> {
    const options: any = this.getRequestOptions();
    options.responseType = 'arraybuffer'; // Evita que o Angular use UTF-8 nativamente e quebre os caracteres
    return this.http.get(this.apiUrl, options).pipe(
      map((res: any) => {
        const decoder = new TextDecoder('utf-8');
        const text = decoder.decode(res);
        return this.parseInvalidJson(text);
      })
    );
  }

  updateGroup(code: string, store: string, groupCode: string): Observable<any> {
    const url = `${this.apiUrl}/update`;
    const payload = {
      code,
      store,
      groupCode
    };
    return this.http.put(url, payload, this.getRequestOptions());
  }

  list(): Observable<FornecedoresResponse | Fornecedor[]> {
    return this.http.get<FornecedoresResponse | Fornecedor[]>(this.apiUrl, { headers: this.headers });
  }
}
