import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { getApiConfig } from '../config/api.config';

@Injectable({
    providedIn: 'root'
})
export class ProdutoListService {

    constructor(private http: HttpClient) { }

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

    getProdutos(): Observable<any> {
        const options: any = this.getRequestOptions();
        options.responseType = 'arraybuffer'; // Evita que o Angular use UTF-8 nativamente e quebre os caracteres
        return this.http.get(getApiConfig().baseUrl, options).pipe(
            map((res: any) => {
                const decoder = new TextDecoder('windows-1252');
                const text = decoder.decode(res);
                return this.parseInvalidJson(text);
            })
        );
    }

    toggleObrigatoriedadeUdi(item: any, novoValorUdi: string): Observable<any> {
        const url = 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/DPAPIR14/udi/atualizaUdi';
        
        const payload = {
            B1_FILIAL: item.B1_FILIAL !== undefined ? item.B1_FILIAL : "  ",
            B1_COD: item.B1_COD || "",
            B1_XREQUDI: novoValorUdi
        };
        
        return this.http.put(url, payload, this.getRequestOptions());
    }
}
