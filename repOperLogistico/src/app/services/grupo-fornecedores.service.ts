import { HttpClient, HttpHeaders } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { GrupoFornecedores, GrupoFornecedoresResponse } from '../model/grupo-fornecedores.interface';

@Injectable({
  providedIn: 'root',
})
export class GrupoFornecedoresService {
  private readonly http = inject(HttpClient);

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

  private readonly apiUrl = 'http://172.30.7.11:8090/rest/reposicoes/group';

  private readonly headers = new HttpHeaders({
    'Authorization': 'Basic d2ViLmFwaTpueDIwMjZAI0FwaU5leG9z',
    'Content-Type': 'application/json'
  });

  getGrupoFornecedores(): Observable<any> {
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

  list(): Observable<GrupoFornecedoresResponse | GrupoFornecedores[]> {
    return this.http.get<GrupoFornecedoresResponse | GrupoFornecedores[]>(this.apiUrl, { headers: this.headers });
  }

  getById(id: string): Observable<GrupoFornecedores> {
    const options: any = this.getRequestOptions();
    options.responseType = 'arraybuffer'; // Evita problemas de caracteres na rota externa
    return this.http.get(`${this.apiUrl}/${id}`, options).pipe(
      map((res: any) => {
        const decoder = new TextDecoder('utf-8');
        const text = decoder.decode(res);
        return this.parseInvalidJson(text);
      })
    );
  }

  create(grupo: GrupoFornecedores): Observable<GrupoFornecedores> {
    return this.http.post<GrupoFornecedores>(this.apiUrl, grupo, { headers: this.headers });
  }

  update(id: string, grupo: GrupoFornecedores): Observable<GrupoFornecedores> {
    return this.http.put<GrupoFornecedores>(`${this.apiUrl}/${id}`, grupo, { headers: this.headers });
  }

  delete(id: string): Observable<void> {
    return this.http.delete<void>(`${this.apiUrl}/${id}`, { headers: this.headers });
  }
}
