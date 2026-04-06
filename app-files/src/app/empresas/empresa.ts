import { Injectable, inject } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

export interface AppEmpresa {
    id?: string;
    filial?: string;
    codemp: string;
    nomemp: string;
}

@Injectable({
    providedIn: 'root',
})
export class EmpresaService {
    private http = inject(HttpClient);
    private apiUrl = 'http://localhost:1011/rest/api/v1/empresas'; // Ajuste conforme porta e REST do Protheus

    constructor() { }

    getEmpresas(): Observable<AppEmpresa[]> {
        return this.http.get<AppEmpresa[]>(this.apiUrl);
    }

    getEmpresa(id: string): Observable<AppEmpresa> {
        return this.http.get<AppEmpresa>(`${this.apiUrl}/${id}`);
    }

    saveEmpresa(empresa: AppEmpresa): Observable<any> {
        if (empresa.id || (empresa.codemp && this.isUpdating(empresa))) {
            // Na prática, se tiver ID ou vier de edição
            return this.http.put(`${this.apiUrl}/${empresa.codemp}`, empresa);
        } else {
            // Novo registro
            return this.http.post(this.apiUrl, empresa);
        }
    }

    deleteEmpresa(id: string): Observable<any> {
        return this.http.delete(`${this.apiUrl}/${id}`);
    }

    private isUpdating(empresa: any): boolean {
        return !!empresa.id;
    }
}
