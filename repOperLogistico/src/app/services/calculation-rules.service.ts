import { HttpClient, HttpHeaders } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { CalculationRule } from '../model/calculation-rules.interface';
import { configGeral } from '../b_config/configGeral';

@Injectable({
  providedIn: 'root',
})
export class CalculationRulesService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = `${configGeral.apiUrl}rules/calculation`;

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

  getCalculationRules(): Observable<any> {
    const options: any = this.getRequestOptions();
    options.responseType = 'arraybuffer'; // Evita que o Angular use UTF-8 nativamente e quebre os caracteres
    return this.http.get(this.apiUrl, options).pipe(
      map((res: any) => {
        const decoder = new TextDecoder('utf-8');
        const text = decoder.decode(res);
        const parsed = this.parseInvalidJson(text);

        if (parsed && Array.isArray(parsed.data)) {
          parsed.data = parsed.data.map((item: any) => ({
            ...item,
            name: this.fixUtf8Encoding(item.name),
            rule: this.fixUtf8Encoding(item.rule)
          }));
        } else if (Array.isArray(parsed)) {
          return parsed.map((item: any) => ({
            ...item,
            name: this.fixUtf8Encoding(item.name),
            rule: this.fixUtf8Encoding(item.rule)
          }));
        }

        return parsed;
      })
    );
  }

  create(rule: CalculationRule): Observable<any> {
    const body = {
      code: rule.code,
      name: rule.name,
      rule: rule.rule
    };
    const options = this.getRequestOptions();
    return this.http.post<any>(`${this.apiUrl}/create`, body, options);
  }

  update(rule: CalculationRule): Observable<any> {
    const body = {
      code: rule.code,
      name: rule.name,
      rule: rule.rule
    };
    const options = this.getRequestOptions();
    return this.http.put<any>(`${this.apiUrl}/update`, body, options);
  }

  delete(code: string): Observable<void> {
    const options = this.getRequestOptions();
    return this.http.delete<void>(`${this.apiUrl}/delete/${code}`, options);
  }
}
