import { HttpClient, HttpHeaders } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { GrupoFornecedores, GrupoFornecedoresResponse } from '../model/grupo-fornecedores.interface';
import { configGeral } from '../b_config/configGeral';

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

  private readonly apiUrl = `${configGeral.apiUrl}group`;

  private readonly headers = new HttpHeaders({
    'Authorization': 'Basic d2ViLmFwaTpueDIwMjZAI0FwaU5leG9z',
    'Content-Type': 'application/json'
  });

  private fixUtf8Encoding(text: string): string {
    if (!text) return '';
    try {
      return decodeURIComponent(escape(text));
    } catch (e) {
      return text;
    }
  }

  getGrupoFornecedores(): Observable<any> {
    const options: any = this.getRequestOptions();
    options.responseType = 'arraybuffer'; // Evita que o Angular use UTF-8 nativamente e quebre os caracteres
    return this.http.get(this.apiUrl, options).pipe(
      map((res: any) => {
        const decoder = new TextDecoder('utf-8');
        const text = decoder.decode(res);
        const parsed = this.parseInvalidJson(text);

        const fixItem = (item: any) => {
          if (!item) return item;
          const fixed = { ...item };
          if (typeof fixed.name === 'string') {
            fixed.name = this.fixUtf8Encoding(fixed.name);
          }
          if (typeof fixed.description === 'string') {
            fixed.description = this.fixUtf8Encoding(fixed.description);
          }
          return fixed;
        };

        if (parsed && Array.isArray(parsed.data)) {
          parsed.data = parsed.data.map(fixItem);
        } else if (parsed && Array.isArray(parsed.items)) {
          parsed.items = parsed.items.map(fixItem);
        } else if (Array.isArray(parsed)) {
          return parsed.map(fixItem);
        }

        return parsed;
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
        const parsed = this.parseInvalidJson(text);
        if (parsed) {
          if (typeof parsed.name === 'string') {
            parsed.name = this.fixUtf8Encoding(parsed.name);
          }
          if (typeof parsed.description === 'string') {
            parsed.description = this.fixUtf8Encoding(parsed.description);
          }
        }
        return parsed;
      })
    );
  }

  create(grupo: GrupoFornecedores): Observable<any> {
    const body = {
      code: grupo.code,
      description: grupo.name
    };
    return this.http.post<any>(`${this.apiUrl}/create`, body, { headers: this.headers });
  }

  update(id: string, grupo: GrupoFornecedores): Observable<any> {
    const body = {
      code: grupo.code,
      description: grupo.name
    };
    return this.http.put<any>(`${this.apiUrl}/update`, body, { headers: this.headers });
  }

  delete(id: string): Observable<void> {
    return this.http.delete<void>(`${this.apiUrl}/delete/${id}`, { headers: this.headers });
  }
}
