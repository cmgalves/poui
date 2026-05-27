import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { PoTableColumn } from '@po-ui/ng-components';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { getApiConfig } from '../config/api.config';
import { Zx5 } from '../model/zx5Model';

@Injectable({
    providedIn: 'root'
})
export class Zx5ListService {

    constructor(private http: HttpClient) { }

    private toBackendPayload(zx5: Zx5): any {
        return {
            ZX5_FILIAL: zx5.filial ?? '',
            ZX5_TABELA: zx5.tabela ?? '',
            ZX5_CHAVE: zx5.chave ?? '',
            ZX5_DESCRI: zx5.descri ?? '',
            ZX5_TRUFAL: zx5.truFal ?? '',
            ZX5_DECHAR: zx5.deChar ?? '',
            ZX5_TECHAR: zx5.teChar ?? '',
            ZX5_DENUME: zx5.deNume,
            ZX5_TENUME: zx5.teNume,
            ZX5_DEDATA: zx5.deData ?? '',
            ZX5_TEDATA: zx5.teData ?? '',
            ZX5_MEMO: zx5.memo ?? ''
        };
    }

    private normalizeZx5(item: any): Zx5 {
        return new Zx5({
            filial: item?.filial ?? item?.ZX5_FILIAL ?? '',
            tabela: item?.tabela ?? item?.ZX5_TABELA ?? '',
            chave: item?.chave ?? item?.ZX5_CHAVE ?? '',
            descri: item?.descri ?? item?.ZX5_DESCRI ?? '',
            truFal: item?.truFal ?? item?.ZX5_TRUFAL ?? '',
            deChar: item?.deChar ?? item?.ZX5_DECHAR ?? '',
            teChar: item?.teChar ?? item?.ZX5_TECHAR ?? '',
            deNume: item?.deNume ?? item?.ZX5_DENUME ?? null,
            teNume: item?.teNume ?? item?.ZX5_TENUME ?? null,
            deData: item?.deData ?? item?.ZX5_DEDATA ?? '',
            teData: item?.teData ?? item?.ZX5_TEDATA ?? '',
            memo: item?.memo ?? item?.ZX5_MEMO ?? ''
        });
    }

    private extractItems(response: any): Array<any> {
        if (Array.isArray(response)) {
            return response;
        }

        if (Array.isArray(response?.items)) {
            return response.items;
        }

        if (Array.isArray(response?.data)) {
            return response.data;
        }

        return [];
    }

    private getZx5Url(): string {
        return getApiConfig().zx5Url;
    }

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

    // Lista todos os registros da ZX5
    getZx5List(): Observable<Array<Zx5>> {
        const options: any = this.getRequestOptions();
        options.responseType = 'arraybuffer';

        return this.http.get(this.getZx5Url(), options).pipe(
            map((buffer: ArrayBuffer) => {
                const decoder = new TextDecoder('windows-1252');
                const text = decoder.decode(buffer);
                const response = JSON.parse(text);
                return this.extractItems(response).map(item => this.normalizeZx5(item));
            })
        );
    }

    // Recupera um registro específico
    getZx5(tabela: string, chave: string): Observable<Zx5> {
        const options: any = this.getRequestOptions();
        options.responseType = 'arraybuffer';

        return this.http.get(`${this.getZx5Url()}/${tabela}/${chave}`, options).pipe(
            map((buffer: ArrayBuffer) => {
                const decoder = new TextDecoder('windows-1252');
                const text = decoder.decode(buffer);
                const response = JSON.parse(text);
                const record = response?.data ?? response;
                return this.normalizeZx5(record);
            })
        );
    }

    // Inclui um novo registro
    postZx5(zx5: Zx5): Observable<any> {
        return this.http.post(this.getZx5Url(), this.toBackendPayload(zx5), this.getRequestOptions());
    }

    // Altera um registro existente
    putZx5(zx5: Zx5): Observable<any> {
        return this.http.put(this.getZx5Url(), this.toBackendPayload(zx5), this.getRequestOptions());
    }

    // Exclui um registro
    deleteZx5(zx5: Zx5): Observable<any> {
        return this.http.request('delete', this.getZx5Url(), {
            body: this.toBackendPayload(zx5),
            ...this.getRequestOptions()
        });
    }

    // Colunas para a po-table
    getColumns(): Array<PoTableColumn> {
        return [
            { property: 'tabela', label: 'Tabela' },
            { property: 'chave', label: 'Chave' },
            { property: 'descri', label: 'Descrição' },
            {
                property: 'truFal', label: 'Verd/Falso',
                type: 'label',
                labels: [
                    { value: 'T', color: 'color-11', label: 'Verdadeiro' },
                    { value: 'F', color: 'color-07', label: 'Falso' }
                ]
            },
            { property: 'deChar', label: 'De (Char)' },
            { property: 'teChar', label: 'Até (Char)' }
        ];
    }
}
