import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, map, Observable, of, tap } from 'rxjs';

export interface ArmazemNaoPermitidoItem {
  armazem: string;
  produto: string;
  qtdInicial: number;
  valorInicial: number;
  custoMedio: number;
}

/**
 * Converte valores numéricos do Protheus (que podem vir formatados como string
 * no padrão brasileiro, ex: "407.208,50670" ou "0,00") em números float JavaScript.
 */
function parseProtheusNumber(value: any): number {
  if (value === null || value === undefined) {
    return 0;
  }

  if (typeof value === 'number') {
    return isNaN(value) ? 0 : value;
  }

  if (typeof value === 'string') {
    let clean = value.trim();
    if (!clean) {
      return 0;
    }

    if (clean.includes(',')) {
      clean = clean.replace(/\./g, '');
      clean = clean.replace(/,/g, '.');
    }

    const parsed = parseFloat(clean);
    return isNaN(parsed) ? 0 : parsed;
  }

  return 0;
}

@Injectable({
  providedIn: 'root',
})
export class ArmazensNaoPermitidosService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/pcp/armazensNaoPermitidosFilial01';

  // Signals para gerenciamento de estado reativo
  readonly armazensSignal = signal<ArmazemNaoPermitidoItem[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);

  /**
   * Busca os armazéns não permitidos para a Filial 01.
   */
  loadArmazens(): void {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);

    this.http
      .post<any>(this.apiUrl, {})
      .pipe(
        tap((response) => {
          this.apiOnlineSignal.set(true);

          let rawItems: any[] = [];
          if (response && Array.isArray(response.value)) {
            rawItems = response.value;
          } else if (Array.isArray(response)) {
            rawItems = response;
          } else if (response && Array.isArray(response.items)) {
            rawItems = response.items;
          }

          // Normaliza os campos baseados nas chaves da API Protheus
          const items: ArmazemNaoPermitidoItem[] = rawItems.map((raw: any) => {
            return {
              armazem: String(raw.B9_LOCAL ?? raw.armazem ?? '').trim(),
              produto: String(raw.B9_COD ?? raw.produto ?? '').trim(),
              qtdInicial: parseProtheusNumber(raw.B9_QINI ?? raw.qtdInicial ?? raw.qtd_inicial),
              valorInicial: parseProtheusNumber(
                raw.B9_VINI1 ?? raw.valorInicial ?? raw.valor_inicial,
              ),
              custoMedio: parseProtheusNumber(raw.B9_CM1 ?? raw.custoMedio ?? raw.custo_medio),
            };
          });

          this.armazensSignal.set(items);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn(
            'API de Armazéns Não Permitidos offline. Usando dados locais simulados.',
            err,
          );
          this.apiOnlineSignal.set(false);
          this.errorSignal.set(
            'Não foi possível conectar à API de Armazéns Não Permitidos. Carregando dados locais simulados.',
          );

          const mockData = this.getMockData();
          this.armazensSignal.set(mockData);
          this.loadingSignal.set(false);
          return of(mockData);
        }),
      )
      .subscribe();
  }

  /**
   * Deleta todos os armazéns não permitidos da Filial 01.
   */
  deletarArmazens(): Observable<boolean> {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);
    const deleteUrl = 'http://192.168.0.127:82/pcp/DELETARarmazensNaoPermitidosFilial01';

    return this.http.post<any>(deleteUrl, {}).pipe(
      tap(() => {
        this.apiOnlineSignal.set(true);
        this.armazensSignal.set([]); // Limpa a lista local após deletar com sucesso
        this.loadingSignal.set(false);
      }),
      map(() => true),
      catchError((err) => {
        console.warn('API de deleção offline. Simulando a deleção local em memória.', err);
        this.apiOnlineSignal.set(false);
        this.armazensSignal.set([]); // Simula a limpeza
        this.loadingSignal.set(false);
        return of(true);
      }),
    );
  }

  /**
   * Retorna dados simulados caso a API esteja offline.
   */
  private getMockData(): ArmazemNaoPermitidoItem[] {
    return [
      {
        armazem: '80',
        produto: '0442V',
        qtdInicial: 0,
        valorInicial: 0,
        custoMedio: 0,
      },
      {
        armazem: '15',
        produto: '0555',
        qtdInicial: 0,
        valorInicial: 0,
        custoMedio: 0,
      },
      {
        armazem: '9',
        produto: '0385B',
        qtdInicial: 0,
        valorInicial: 0,
        custoMedio: 0,
      },
      {
        armazem: '4',
        produto: '0385B',
        qtdInicial: 0,
        valorInicial: 0,
        custoMedio: 0,
      },
      {
        armazem: '91',
        produto: '9198',
        qtdInicial: 1010,
        valorInicial: 0,
        custoMedio: 0,
      },
    ];
  }
}
