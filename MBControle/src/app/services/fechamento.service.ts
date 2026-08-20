import { inject, Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, map, Observable, of } from 'rxjs';

export interface FechamentoResponse {
  value: Array<{
    B9_FILIAL: string;
    DATA_FEC_ATUAL: string;
  }>;
  Count: number;
}

@Injectable({
  providedIn: 'root',
})
export class FechamentoService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/pcp/data_fechamento_atual';

  /**
   * Obtém a data de fechamento atual para a filial informada.
   * Se o servidor estiver offline, retorna o valor padrão simulado '2026-04-30'.
   */
  buscarDataFechamento(filial: string): Observable<string> {
    const filialEnvio = filial ? filial.trim() : '01';

    return this.http.post<FechamentoResponse>(this.apiUrl, { xcFil: filialEnvio }).pipe(
      map((response) => {
        if (response && response.value && response.value.length > 0) {
          const rawDate = response.value[0].DATA_FEC_ATUAL.trim();
          if (rawDate && rawDate.length === 8) {
            // Converte AAAAMMDD para AAAA-MM-DD
            return `${rawDate.substring(0, 4)}-${rawDate.substring(4, 6)}-${rawDate.substring(6, 8)}`;
          }
        }
        return '2026-04-30'; // fallback se a estrutura do retorno for inesperada
      }),
      catchError((err) => {
        console.warn('API de fechamento offline ou indisponível. Usando fallback local.', err);
        return of('2026-04-30'); // fallback padrão caso o backend falhe
      }),
    );
  }

  /**
   * Calcula o último dia do mês seguinte para a data inicial informada no padrão 'YYYY-MM-DD'.
   * Exemplo: '2026-04-30' -> '2026-05-31'
   */
  calcularDataFimMesSeguinte(dataIniStr: string): string {
    if (!dataIniStr || !dataIniStr.includes('-')) {
      return '2026-05-31';
    }

    const parts = dataIniStr.split('-');
    const ano = parseInt(parts[0], 10);
    const mes = parseInt(parts[1], 10); // base 1 (1 a 12)

    // JS Date(ano, mes + 1, 0) retorna o último dia do mês correspondente
    // mes + 1 em base zero (0 a 11) equivale ao mês seguinte. O dia 0 é o último dia do mês anterior.
    // Ex: mes = 4 (Abril), mes + 1 = 5 (Junho em base zero, que representa Junho). Dia 0 de Junho = 31 de Maio.
    const dataFimObj = new Date(ano, mes + 1, 0);

    const anoFim = dataFimObj.getFullYear();
    const mesFim = String(dataFimObj.getMonth() + 1).padStart(2, '0');
    const diaFim = String(dataFimObj.getDate()).padStart(2, '0');

    return `${anoFim}-${mesFim}-${diaFim}`;
  }
}
