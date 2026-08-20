import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, Observable, of, tap } from 'rxjs';

export interface KardexFiltros {
  xcDtIni: string; // formato "AAAAMMDD"
  xcDtFim: string; // formato "AAAAMMDD"
  xcFilial: string;
  xcArmde: string;
  xcArmte: string;
}

export interface KardexEstoqueTipo {
  produto: string; // PRODUTO
  armazem: string; // ARMAZEM
  qtdeInicial: number; // QTDE_INICIAL
  qtdeEntrada: number; // QTDE_ENTRADA
  qtdeSaida: number; // QTDE_SAIDA
  qtdeFinal: number; // QTDE_FINAL
  custoInicial: number; // CUSTO_INICIAL
  custoEntrada: number; // CUSTO_ENTRADA
  custoSaida: number; // CUSTO_SAIDA
  custoFinal: number; // CUSTO_FINAL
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
export class KardexConsolidadoService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/pcp/kardex_consolidado';

  // Signals para gerenciamento de estado reativo
  readonly movimentosSignal = signal<KardexEstoqueTipo[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);

  /**
   * Busca os dados do Kardex a partir dos filtros informados.
   */
  loadMovimentos(filtros: KardexFiltros): void {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);

    this.http
      .post<any>(this.apiUrl, filtros)
      .pipe(
        tap((response) => {
          this.apiOnlineSignal.set(true);

          let rawItems: any[] = [];
          if (Array.isArray(response)) {
            rawItems = response;
          } else if (response && Array.isArray(response.items)) {
            rawItems = response.items;
          } else if (response && typeof response === 'object') {
            const possibleArray = Object.values(response).find((val) => Array.isArray(val));
            if (possibleArray) {
              rawItems = possibleArray as any[];
            }
          }

          // Normaliza os campos aceitando qualquer caixa e formato (snake_case/camelCase)
          const items: KardexEstoqueTipo[] = rawItems.map((raw: any) => {
            return {
              produto: String(raw.produto ?? raw.PRODUTO ?? '').trim(),
              armazem: String(raw.armazem ?? raw.ARMAZEM ?? '').trim(),
              qtdeInicial: parseProtheusNumber(
                raw.qtde_inicial ?? raw.QTDE_INICIAL ?? raw.qtdeInicial,
              ),
              qtdeEntrada: parseProtheusNumber(
                raw.qtde_entrada ?? raw.QTDE_ENTRADA ?? raw.qtdeEntrada,
              ),
              qtdeSaida: parseProtheusNumber(raw.qtde_saida ?? raw.QTDE_SAIDA ?? raw.qtdeSaida),
              qtdeFinal: parseProtheusNumber(raw.qtde_final ?? raw.QTDE_FINAL ?? raw.qtdeFinal),
              custoInicial: parseProtheusNumber(
                raw.custo_inicial ?? raw.CUSTO_INICIAL ?? raw.custoInicial,
              ),
              custoEntrada: parseProtheusNumber(
                raw.custo_entrada ?? raw.CUSTO_ENTRADA ?? raw.custoEntrada,
              ),
              custoSaida: parseProtheusNumber(raw.custo_saida ?? raw.CUSTO_SAIDA ?? raw.custoSaida),
              custoFinal: parseProtheusNumber(raw.custo_final ?? raw.CUSTO_FINAL ?? raw.custoFinal),
            };
          });

          this.movimentosSignal.set(items);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn('API Kardex offline. Usando dados locais simulados.', err);
          this.apiOnlineSignal.set(false);
          this.errorSignal.set(
            'Não foi possível conectar à API do Kardex. Carregando dados locais simulados.',
          );

          // Fallback para os dados de simulação
          this.movimentosSignal.set(this.mockKardex);
          this.loadingSignal.set(false);

          return of(this.mockKardex);
        }),
      )
      .subscribe();
  }

  // Dados mockados premium simulando uma base real rica para o Kardex
  private readonly mockKardex: KardexEstoqueTipo[] = [
    {
      produto: '0383PT',
      armazem: '01',
      qtdeInicial: 120.0,
      qtdeEntrada: 45.0,
      qtdeSaida: 30.0,
      qtdeFinal: 135.0,
      custoInicial: 1800.0,
      custoEntrada: 675.0,
      custoSaida: 450.0,
      custoFinal: 2025.0,
    },
    {
      produto: '0448BR',
      armazem: '01',
      qtdeInicial: 0.0,
      qtdeEntrada: 0.0,
      qtdeSaida: 0.0,
      qtdeFinal: 0.0,
      custoInicial: 0.0,
      custoEntrada: 0.0,
      custoSaida: 0.0,
      custoFinal: 0.0,
    },
    {
      produto: '0659',
      armazem: '01',
      qtdeInicial: 550.5,
      qtdeEntrada: 120.0,
      qtdeSaida: 240.25,
      qtdeFinal: 430.25,
      custoInicial: 13762.5,
      custoEntrada: 3000.0,
      custoSaida: 6006.25,
      custoFinal: 10756.25,
    },
    {
      produto: '0830',
      armazem: '01',
      qtdeInicial: 0.0,
      qtdeEntrada: 0.0,
      qtdeSaida: 0.0,
      qtdeFinal: 0.0,
      custoInicial: 0.0,
      custoEntrada: 0.0,
      custoSaida: 0.0,
      custoFinal: 0.0,
    },
    {
      produto: '0921',
      armazem: '01',
      qtdeInicial: 80.0,
      qtdeEntrada: 15.0,
      qtdeSaida: 25.0,
      qtdeFinal: 70.0,
      custoInicial: 3200.0,
      custoEntrada: 600.0,
      custoSaida: 1000.0,
      custoFinal: 2800.0,
    },
    {
      produto: '3527C',
      armazem: '01',
      qtdeInicial: 0.0,
      qtdeEntrada: 0.0,
      qtdeSaida: 0.0,
      qtdeFinal: 0.0,
      custoInicial: 0.0,
      custoEntrada: 0.0,
      custoSaida: 0.0,
      custoFinal: 0.0,
    },
    {
      produto: '3527E',
      armazem: '01',
      qtdeInicial: 1050.0,
      qtdeEntrada: 350.0,
      qtdeSaida: 600.0,
      qtdeFinal: 800.0,
      custoInicial: 26250.0,
      custoEntrada: 8750.0,
      custoSaida: 15000.0,
      custoFinal: 20000.0,
    },
    {
      produto: '3529',
      armazem: '01',
      qtdeInicial: 400.0,
      qtdeEntrada: 180.0,
      qtdeSaida: 130.0,
      qtdeFinal: 450.0,
      custoInicial: 12000.0,
      custoEntrada: 5400.0,
      custoSaida: 3900.0,
      custoFinal: 13500.0,
    },
    {
      produto: '3531',
      armazem: '01',
      qtdeInicial: 15.0,
      qtdeEntrada: 0.0,
      qtdeSaida: 5.0,
      qtdeFinal: 10.0,
      custoInicial: 450.0,
      custoEntrada: 0.0,
      custoSaida: 150.0,
      custoFinal: 300.0,
    },
    {
      produto: '3531B',
      armazem: '01',
      qtdeInicial: 0.0,
      qtdeEntrada: 0.0,
      qtdeSaida: 0.0,
      qtdeFinal: 0.0,
      custoInicial: 0.0,
      custoEntrada: 0.0,
      custoSaida: 0.0,
      custoFinal: 0.0,
    },
    {
      produto: '3531D',
      armazem: '01',
      qtdeInicial: 90.0,
      qtdeEntrada: 40.0,
      qtdeSaida: 30.0,
      qtdeFinal: 100.0,
      custoInicial: 1800.0,
      custoEntrada: 800.0,
      custoSaida: 600.0,
      custoFinal: 2000.0,
    },
    {
      produto: '3534E',
      armazem: '01',
      qtdeInicial: 0.0,
      qtdeEntrada: 0.0,
      qtdeSaida: 0.0,
      qtdeFinal: 0.0,
      custoInicial: 0.0,
      custoEntrada: 0.0,
      custoSaida: 0.0,
      custoFinal: 0.0,
    },
    {
      produto: '3647BR',
      armazem: '01',
      qtdeInicial: 320.0,
      qtdeEntrada: 50.0,
      qtdeSaida: 80.0,
      qtdeFinal: 290.0,
      custoInicial: 9600.0,
      custoEntrada: 1500.0,
      custoSaida: 2400.0,
      custoFinal: 8700.0,
    },
    {
      produto: 'ABR010001',
      armazem: '01',
      qtdeInicial: 0.0,
      qtdeEntrada: 0.0,
      qtdeSaida: 0.0,
      qtdeFinal: 0.0,
      custoInicial: 0.0,
      custoEntrada: 0.0,
      custoSaida: 0.0,
      custoFinal: 0.0,
    },
    {
      produto: 'ABR010015',
      armazem: '01',
      qtdeInicial: 12.0,
      qtdeEntrada: 4.0,
      qtdeSaida: 6.0,
      qtdeFinal: 10.0,
      custoInicial: 600.0,
      custoEntrada: 200.0,
      custoSaida: 300.0,
      custoFinal: 500.0,
    },
    {
      produto: 'ABR010021',
      armazem: '01',
      qtdeInicial: 0.0,
      qtdeEntrada: 0.0,
      qtdeSaida: 0.0,
      qtdeFinal: 0.0,
      custoInicial: 0.0,
      custoEntrada: 0.0,
      custoSaida: 0.0,
      custoFinal: 0.0,
    },
    {
      produto: 'ABR010023',
      armazem: '01',
      qtdeInicial: 75.0,
      qtdeEntrada: 25.0,
      qtdeSaida: 10.0,
      qtdeFinal: 90.0,
      custoInicial: 4500.0,
      custoEntrada: 1500.0,
      custoSaida: 600.0,
      custoFinal: 5400.0,
    },
    {
      produto: 'ABR010049',
      armazem: '01',
      qtdeInicial: 0.0,
      qtdeEntrada: 0.0,
      qtdeSaida: 0.0,
      qtdeFinal: 0.0,
      custoInicial: 0.0,
      custoEntrada: 0.0,
      custoSaida: 0.0,
      custoFinal: 0.0,
    },
  ];
}
