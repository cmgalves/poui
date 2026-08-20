import { inject, Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { apiUrl as baseApiUrl } from '../b_config/configGeral';

export interface TabelaRegistro {
  ZX5_FILIAL: string;
  ZX5_TABELA: string;
  ZX5_CHAVE: string;
  ZX5_DESCRI: string;
  ZX5_TRUFAL: string;
  ZX5_DECHAR: string;
  ZX5_TECHAR: string;
  ZX5_DENUME: string;
  ZX5_TENUME: string;
  ZX5_DEDATA: string;
  ZX5_TEDATA: string;
  ZX5_MEMO: string;
}

interface ApiResponse {
  success: boolean;
  count: number;
  data: TabelaRegistro[];
}

@Injectable({
  providedIn: 'root'
})
export class TabelasInternasService {
  private readonly http = inject(HttpClient);
  
  private readonly apiUrl = baseApiUrl;
  private readonly apiLer = 'registrosTabela';
  private readonly apiAtu = 'atualizaTabela';
  
  private readonly headers = new HttpHeaders({
    'Authorization': 'Basic V0VCLkFQSTphcGkyMDI2QCNFbGZhUGFjaw=='
  });

  getRegistros(): Observable<TabelaRegistro[]> {
    console.log('Chamando getRegistros com URL:', this.apiUrl+this.apiLer);
    return this.http.get(this.apiUrl+this.apiLer, { headers: this.headers, responseType: 'arraybuffer' }).pipe(
      map(responseBuffer => {
        const decoder = new TextDecoder('windows-1252');
        const text = decoder.decode(responseBuffer);
        const response = JSON.parse(text) as ApiResponse;
        return response.data || [];
      })
    );
  }

  salvarRegistro(registro: TabelaRegistro, tpAcao: 'I' | 'A' | 'E'): Observable<any> {
    const body = {
      ...registro,
      tpAcao
    };
    return this.http.post(this.apiUrl+this.apiAtu, body, { headers: this.headers, responseType: 'arraybuffer' }).pipe(
      map(responseBuffer => {
        const decoder = new TextDecoder('windows-1252');
        const text = decoder.decode(responseBuffer);
        return JSON.parse(text);
      })
    );
  }
}
