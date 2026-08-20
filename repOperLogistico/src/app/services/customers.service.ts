import { inject, Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { configGeral } from '../b_config/configGeral';

@Injectable({
  providedIn: 'root',
})
export class CustomersService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = `${configGeral.apiUrl}customer`;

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

  private fixUtf8Encoding(text: string): string {
    if (!text) return '';
    try {
      return decodeURIComponent(escape(text));
    } catch (e) {
      return text;
    }
  }

  getCustomers(page: number = 1, pageSize: number = 30, filter?: string): Observable<any> {
    const options: any = this.getRequestOptions();
    options.responseType = 'arraybuffer'; // Evita que o Angular use UTF-8 nativamente e quebre os caracteres
    
    let url = this.apiUrl;
    if (filter && filter.trim()) {
      const cleanFilter = filter.trim();
      const isCnpj = /^\d+$/.test(cleanFilter);
      if (isCnpj) {
        url += `?pagesize=${pageSize}&page=${page}&filter=contains(cnpj,%27${encodeURIComponent(cleanFilter)}%27)`;
      } else {
        const upperFilter = cleanFilter.toUpperCase();
        url += `?pagesize=${pageSize}&page=${page}&filter=contains(name,%27${encodeURIComponent(upperFilter)}%27)`;
      }
    }

    return this.http.get(url, options).pipe(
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
          if (typeof fixed.cnpj === 'string') {
            fixed.cnpj = this.fixUtf8Encoding(fixed.cnpj);
          }
          if (typeof fixed.code === 'string') {
            fixed.code = this.fixUtf8Encoding(fixed.code);
          }
          return fixed;
        };

        if (parsed) {
          if (Array.isArray(parsed.items)) {
            parsed.items = parsed.items.map(fixItem);
          } else if (Array.isArray(parsed.data)) {
            parsed.data = parsed.data.map(fixItem);
          } else if (Array.isArray(parsed)) {
            return parsed.map(fixItem);
          }
        }
        return parsed;
      })
    );
  }
}
