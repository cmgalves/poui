import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { getApiConfig, resolveApiUrl } from '../b_config/configGeral';

@Injectable({
    providedIn: 'root'
})
export class AmarracaoService {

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
            let cleaned = text.replace(/,\s*([}\]])/g, '$1');
            cleaned = cleaned.replace(/[\x00-\x1F\x7F]/g, ' ');
            return JSON.parse(cleaned);
        } catch (e) {
            console.error('Falha ao parsear JSON adaptado:', e);
            return {};
        }
    }

    getAmarracoes(): Observable<any> {
        const config = getApiConfig() as any;
        const options: any = this.getRequestOptions();
        options.responseType = 'arraybuffer';
        
        return this.http.get(config.amarracoesUrl, options).pipe(
            map((res: any) => {
                const decoder = new TextDecoder('windows-1252');
                const text = decoder.decode(res);
                return this.parseInvalidJson(text);
            })
        );
    }

    toggleUdiLib(item: any, newValue: string): Observable<any> {
        const options = this.getRequestOptions();
        const url = resolveApiUrl('DPAPIR14/udi/atualizaAmarracaoUdi');
        const body = {
            A5_FILIAL: item.A5_FILIAL,
            A5_PRODUTO: item.A5_PRODUTO,
            A5_FORNECE: item.A5_FORNECE,
            A5_LOJA: item.A5_LOJA,
            A5_FABR: item.A5_FABR || '',
            A5_FALOJA: item.A5_FALOJA || '',
            A5_XUDILIB: newValue
        };
        return this.http.put(url, body, options);
    }
}
