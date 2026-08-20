import { HttpClient, HttpHeaders } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { ProductRule } from '../model/product-rule.interface';
import { configGeral } from '../b_config/configGeral';

@Injectable({
  providedIn: 'root',
})
export class ProductRulesService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = `${configGeral.apiUrl}rules/product`;

  private getRequestOptions() {
    return {
      headers: new HttpHeaders({
        'Authorization': 'Basic d2ViLmFwaTpueDIwMjZAI0FwaU5leG9z',
        'Content-Type': 'application/json'
      })
    };
  }

  private getUserId(): string {
    return (window as any).parent?.__cUserID || (window as any).__cUserID || sessionStorage.getItem('cUserID') || '000001';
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

  getProductRules(): Observable<any> {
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
            branch: this.fixUtf8Encoding(item.branch),
            product: this.fixUtf8Encoding(item.product),
            cnpj: this.fixUtf8Encoding(item.cnpj),
            supplierGroupCode: this.fixUtf8Encoding(item.supplierGroupCode)
          }));
        } else if (Array.isArray(parsed)) {
          return parsed.map((item: any) => ({
            ...item,
            branch: this.fixUtf8Encoding(item.branch),
            product: this.fixUtf8Encoding(item.product),
            cnpj: this.fixUtf8Encoding(item.cnpj),
            supplierGroupCode: this.fixUtf8Encoding(item.supplierGroupCode)
          }));
        }

        return parsed;
      })
    );
  }

  create(rule: ProductRule): Observable<any> {
    const body = {
      branch: rule.branch,
      product: rule.product,
      cnpj: rule.cnpj,
      supplierGroupCode: rule.supplierGroupCode,
      operationPercentage: Number(rule.operationPercentage),
      customerDiscount: Number(rule.customerDiscount),
      user: this.getUserId()
    };
    const options = this.getRequestOptions();
    return this.http.post<any>(`${this.apiUrl}/create`, body, options);
  }

  update(rule: ProductRule): Observable<any> {
    const body = {
      branch: rule.branch,
      product: rule.product,
      cnpj: rule.cnpj,
      supplierGroupCode: rule.supplierGroupCode,
      operationPercentage: Number(rule.operationPercentage),
      customerDiscount: Number(rule.customerDiscount),
      user: this.getUserId()
    };
    const options = this.getRequestOptions();
    return this.http.put<any>(`${this.apiUrl}/update`, body, options);
  }

  delete(branch: string, product: string, cnpj: string): Observable<void> {
    const options = this.getRequestOptions();
    return this.http.delete<void>(`${this.apiUrl}/delete/${branch}/${product}/${cnpj}`, options);
  }
}
