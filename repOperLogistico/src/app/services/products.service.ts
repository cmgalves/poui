import { HttpClient, HttpHeaders } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { configGeral } from '../b_config/configGeral';

export interface Product {
  code: string;
  name: string;
}

@Injectable({
  providedIn: 'root',
})
export class ProductsService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = `${configGeral.apiUrl}product`;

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

  getProductByCode(code: string): Observable<Product> {
    const cleanCode = code ? code.trim() : '';
    return this.getProducts(1, 10, cleanCode).pipe(
      map((res: any) => {
        const items = Array.isArray(res) ? res : (res?.items || res?.data || []);
        const item = items.find((item: any) => item.code && item.code.trim() === cleanCode);
        if (item) {
          return {
            code: item.code.trim(),
            name: item.name.trim()
          };
        }
        throw new Error('Produto não encontrado');
      })
    );
  }

  getProducts(page: number = 1, pageSize: number = 30, filter?: string): Observable<any> {
    const options: any = this.getRequestOptions();
    options.responseType = 'arraybuffer';

    let url = this.apiUrl;
    if (filter && filter.trim()) {
      const cleanFilter = filter.trim();
      const isCode = /^\d+$/.test(cleanFilter);
      if (isCode) {
        url += `?pagesize=${pageSize}&page=${page}&filter=contains(code,%27${encodeURIComponent(cleanFilter)}%27)`;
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

  getProductsAll(): Observable<any> {
    const options: any = this.getRequestOptions();
    options.responseType = 'arraybuffer';

    return this.http.get(`${this.apiUrl}?page=1&pagesize=2100`, options).pipe(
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
