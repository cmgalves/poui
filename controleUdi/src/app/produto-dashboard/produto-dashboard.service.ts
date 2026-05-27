import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { getApiConfig } from '../config/api.config';

@Injectable({
    providedIn: 'root'
})
export class ProdutoDashboardService {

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
            console.error('Falha ao parsear JSON adaptado no dashboard:', e);
            return {};
        }
    }

    getResumo(): Observable<any> {
        const options: any = this.getRequestOptions();
        options.responseType = 'arraybuffer'; 
        return this.http.get(getApiConfig().baseUrl, options).pipe(
            map((res: any) => {
                const decoder = new TextDecoder('windows-1252');
                const text = decoder.decode(res);
                return this.parseInvalidJson(text);
            })
        );
    }
}
