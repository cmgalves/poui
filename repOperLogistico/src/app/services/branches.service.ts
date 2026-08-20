import { HttpClient, HttpHeaders } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { configGeral } from '../b_config/configGeral';

@Injectable({
  providedIn: 'root',
})
export class BranchesService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = `${configGeral.apiUrl}branch`;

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

  getBranches(): Observable<any> {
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
}
