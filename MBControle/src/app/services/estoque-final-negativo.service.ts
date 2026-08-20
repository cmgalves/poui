import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, map, Observable, of, tap } from 'rxjs';

export interface EstoqueFinalNegativoItem {
  armazem: string;
  produto: string;
  descricao: string;
  quantidade: number;
  valor: number;
  custoMedio: number;
}

/**
 * Converte valores numéricos do Protheus (que podem vir formatados como string
 * no padrão brasileiro, ex: "-45.102,50" ou "0,00") em números float JavaScript.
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
export class EstoqueFinalNegativoService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/estoque/fechamentoEstoqueQtdeNegativa';

  // Signals para gerenciamento de estado reativo
  readonly estoqueSignal = signal<EstoqueFinalNegativoItem[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);

  /**
   * Busca os fechamentos de estoque com quantidade final negativa.
   */
  loadEstoqueNegativo(): void {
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

          // Normaliza os campos baseados nas chaves da API Protheus e CamelCase
          const items: EstoqueFinalNegativoItem[] = rawItems.map((raw: any) => {
            return {
              armazem: String(raw.B9_LOCAL ?? raw.armazem ?? raw.local ?? '').trim(),
              produto: String(raw.B9_COD ?? raw.produto ?? raw.codigo ?? '').trim(),
              descricao: String(raw.B1_DESC ?? raw.descricao ?? raw.desc ?? '').trim(),
              quantidade: parseProtheusNumber(
                raw.B9_QFIM ?? raw.B9_QINI ?? raw.quantidade ?? raw.qtd ?? raw.qtdFinal,
              ),
              valor: parseProtheusNumber(
                raw.B9_VFIM1 ?? raw.B9_VINI1 ?? raw.valor ?? raw.valorFinal,
              ),
              custoMedio: parseProtheusNumber(
                raw.B9_CM1 ?? raw.custoMedio ?? raw.custo_medio ?? raw.custo,
              ),
            };
          });

          this.estoqueSignal.set(items);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn(
            'API de Estoque Final Negativo offline. Usando dados locais simulados.',
            err,
          );
          this.apiOnlineSignal.set(false);
          this.errorSignal.set(
            'Não foi possível conectar à API de Estoque Final Negativo. Carregando dados locais simulados.',
          );

          const mockData = this.getMockData();
          this.estoqueSignal.set(mockData);
          this.loadingSignal.set(false);
          return of(mockData);
        }),
      )
      .subscribe();
  }

  /**
   * Limpa os fechamentos de estoque com quantidade negativa.
   */
  limparEstoqueNegativo(): Observable<boolean> {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);
    const cleanUrl = 'http://192.168.0.127:82/estoque/fechamentoEstoqueQtdeNegativaLimpeza';

    return this.http.post<any>(cleanUrl, {}).pipe(
      tap(() => {
        this.apiOnlineSignal.set(true);
        this.estoqueSignal.set([]); // Limpa a lista local após limpar com sucesso
        this.loadingSignal.set(false);
      }),
      map(() => true),
      catchError((err) => {
        console.warn(
          'API de limpeza de estoque offline. Simulando a limpeza local em memória.',
          err,
        );
        this.apiOnlineSignal.set(false);
        this.estoqueSignal.set([]); // Limpa o estado mock local
        this.loadingSignal.set(false);
        return of(true);
      }),
    );
  }

  /**
   * Retorna dados simulados caso a API esteja offline.
   */
  private getMockData(): EstoqueFinalNegativoItem[] {
    return [
      {
        armazem: '01',
        produto: '0001',
        descricao: 'BACIA EVERYDAY PEQUENA  3L',
        quantidade: -15,
        valor: -45.5,
        custoMedio: 3.03,
      },
      {
        armazem: '02',
        produto: '0002',
        descricao: 'COPO PLASTICO DESCARTAVEL 200ML',
        quantidade: -120,
        valor: -180.0,
        custoMedio: 1.5,
      },
      {
        armazem: '01',
        produto: '0006',
        descricao: 'FILME ESTRECH MANUAL 500MM',
        quantidade: -42,
        valor: -764.4,
        custoMedio: 18.2,
      },
      {
        armazem: '15',
        produto: '0385B',
        descricao: 'SACO LIXO REFORCADO 100L',
        quantidade: -8,
        valor: -96.0,
        custoMedio: 12.0,
      },
      {
        armazem: '91',
        produto: '0555',
        descricao: 'ORGANIZADOR PLASTICO COM GAVETAS',
        quantidade: -3,
        valor: -103.5,
        custoMedio: 34.5,
      },
    ];
  }
}
