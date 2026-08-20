import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable, map } from 'rxjs';
import { apiUrl as baseApiUrl } from '../b_config/configGeral';

export interface UsuarioProtheus {
  USR_ID: string;
  USR_CODIGO: string;
  USR_NOME: string;
  USR_EMAIL: string;
  USR_DEPTO: string;
  USR_CARGO: string;
  USR_MSBLQL: string; // "SIM" ou "NAO"
  // Campo computado no front-end para exibição de badge do PO-UI
  statusExibicao?: 'Ativo' | 'Bloqueado';
}

interface ApiResponse {
  success: boolean;
  count: number;
  data: UsuarioProtheus[];
}

@Injectable({
  providedIn: 'root',
})
export class UsuariosService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = baseApiUrl + 'usuarios';

  /**
   * Obtém a lista de usuários da API do Protheus e formata os dados para exibição premium.
   */
  getUsuarios(): Observable<UsuarioProtheus[]> {
    const headers = new HttpHeaders({
      'Authorization': 'Basic V0VCLkFQSTphcGkyMDI2QCNFbGZhUGFjaw=='
    });

    return this.http.get(this.apiUrl, { headers, responseType: 'arraybuffer' }).pipe(
      map(responseBuffer => {
        const decoder = new TextDecoder('windows-1252');
        const text = decoder.decode(responseBuffer);
        const response = JSON.parse(text) as ApiResponse;
        if (response && response.success && Array.isArray(response.data)) {
          return response.data.map(usr => ({
            ...usr,
            // Normaliza o e-mail vazio para '-' para melhor visualização na tabela
            USR_EMAIL: usr.USR_EMAIL ? usr.USR_EMAIL.trim() : '-',
            USR_DEPTO: usr.USR_DEPTO ? usr.USR_DEPTO.trim() : '-',
            USR_CARGO: usr.USR_CARGO ? usr.USR_CARGO.trim() : '-',
            // Mapeamento premium de status para badges do PO-UI
            statusExibicao: usr.USR_MSBLQL === 'SIM' ? 'Bloqueado' : 'Ativo'
          }));
        }
        return [];
      })
    );
  }
}
