import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { resolveApiUrl, getApiConfig } from '../b_config/configGeral';

@Injectable({
    providedIn: 'root'
})
export class CartaCorrecaoListService {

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

    getCartasCorrecao(): Observable<any> {
        const options: any = this.getRequestOptions();
        options.responseType = 'arraybuffer'; // Evita que o Angular use UTF-8 nativamente e quebre os caracteres
        const url = resolveApiUrl('DPAPIR14/udi/cartaCorrecao');
        return this.http.get(url, options).pipe(
            map((res: any) => {
                const decoder = new TextDecoder('windows-1252');
                const text = decoder.decode(res);
                return this.parseInvalidJson(text);
            })
        );
    }

    getNotasFiscais(): Observable<any> {
        const url = 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/DPAPIR14/udi/notasFiscais';
        const headers = new HttpHeaders({
            'Authorization': 'Basic V0VCLkFQSTphcGkyMDI2QCNFbGZhUGFjaw=='
        });
        return this.http.get(url, { headers, responseType: 'arraybuffer' }).pipe(
            map((res: any) => {
                const decoder = new TextDecoder('windows-1252');
                const text = decoder.decode(res);
                return this.parseInvalidJson(text);
            })
        );
    }

    salvarCartaCorrecao(body: any): Observable<any> {
        const url = resolveApiUrl('DPAPIR14/udi/atualizaCartaCorrecao');
        return this.http.post(url, body, this.getRequestOptions());
    }

    getMotivosCCE(): Observable<any> {
        const options: any = this.getRequestOptions();
        options.responseType = 'arraybuffer'; // Evita problemas de caracteres especiais em CP1252
        const url = resolveApiUrl('DPAPIR14/udi/motivosCCE');
        return this.http.get(url, options).pipe(
            map((res: any) => {
                const decoder = new TextDecoder('windows-1252');
                const text = decoder.decode(res);
                return this.parseInvalidJson(text);
            })
        );
    }

    getLotesProduto(): Observable<any> {
        const options: any = this.getRequestOptions();
        options.responseType = 'arraybuffer';
        const url = resolveApiUrl('DPAPIR14/udi/lotesProduto');
        return this.http.get(url, options).pipe(
            map((res: any) => {
                const decoder = new TextDecoder('windows-1252');
                const text = decoder.decode(res);
                return this.parseInvalidJson(text);
            })
        );
    }
}

