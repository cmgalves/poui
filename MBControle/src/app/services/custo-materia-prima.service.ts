import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, Observable, of, tap } from 'rxjs';

export interface CustoMateriaPrimaFiltros {
  xcData: string; // formato "AAAAMMDD"
  xcFilial: string;
}

export interface CustoMateriaPrimaItem {
  filial: string; // FILIAL
  codProd: string; // COD_PROD
  nomeProd: string; // NOME_PROD
  armazem: string; // ARMAZEM
  custoInicial: number; // CUSTO_INICIAL
  custoCompra: number; // CUSTO_COMPRA
  variacao: number; // VARICAO
  nota: string; // NOTA
  serie: string; // SERIE
  entrada: string; // ENTRADA (AAAAMMDD)
  qtd: number; // QTD
  ajustar?: string; // Propriedade para o botão do PO UI
}

/**
 * Converte valores numéricos do Protheus em números float JavaScript.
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
export class CustoMateriaPrimaService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/estoque/fechamentoEstoqueComparaMateriaPrima';

  // Signals para gerenciamento de estado reativo
  readonly dadosSignal = signal<CustoMateriaPrimaItem[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);

  /**
   * Busca os dados do comparativo de custo de matéria prima com o fechamento.
   */
  buscarComparativo(): void {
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

          // Normalização dos itens para camelCase
          const items: CustoMateriaPrimaItem[] = rawItems.map((raw: any) => {
            return {
              filial: String(raw.filial ?? raw.FILIAL ?? '').trim(),
              codProd: String(raw.cod_prod ?? raw.COD_PROD ?? raw.codProd ?? '').trim(),
              nomeProd: String(raw.nome_prod ?? raw.NOME_PROD ?? raw.nomeProd ?? '').trim(),
              armazem: String(raw.armazem ?? raw.ARMAZEM ?? '').trim(),
              custoInicial: parseProtheusNumber(
                raw.custo_inicial ?? raw.CUSTO_INICIAL ?? raw.custoInicial,
              ),
              custoCompra: parseProtheusNumber(
                raw.custo_compra ?? raw.CUSTO_COMPRA ?? raw.custoCompra,
              ),
              variacao: parseProtheusNumber(raw.variacao ?? raw.VARICAO ?? raw.variacao),
              nota: String(raw.nota ?? raw.NOTA ?? '').trim(),
              serie: String(raw.serie ?? raw.SERIE ?? '').trim(),
              entrada: (() => {
                const rawDate = String(raw.entrada ?? raw.ENTRADA ?? raw.entrada ?? '').trim();
                if (rawDate && rawDate.length === 8) {
                  return `${rawDate.substring(0, 4)}-${rawDate.substring(4, 6)}-${rawDate.substring(6, 8)}`;
                }
                return rawDate;
              })(),
              qtd: parseProtheusNumber(raw.qtd ?? raw.QTD ?? raw.qtd),
            };
          });

          this.dadosSignal.set(items);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn('API de Comparativo de Matéria Prima offline. Usando dados simulados.', err);
          this.apiOnlineSignal.set(false);
          this.errorSignal.set(
            'Não foi possível conectar à API de Comparativo de Matéria Prima. Carregando dados locais simulados.',
          );

          this.dadosSignal.set(this.mockDados);
          this.loadingSignal.set(false);

          return of(this.mockDados);
        }),
      )
      .subscribe();
  }

  /**
   * Efetua o ajuste do custo médio da matéria-prima.
   */
  ajustarCusto(payload: { xcProd: string; xcArm: string; xcTp: string; xnCm: number }): Observable<any> {
    const url = 'http://192.168.0.127:82/estoque/fechamentoEstoqueAjustaCustoMateriaPrima';
    return this.http.post<any>(url, payload);
  }

  // Dados mockados reais (obtidos a partir do teste de API) para fallback local
  private readonly mockDados: CustoMateriaPrimaItem[] = [
    {
      filial: '01',
      codProd: 'MAS010116',
      nomeProd: 'MASTER GOIABA',
      armazem: '01',
      custoInicial: 27.5905,
      custoCompra: 30.51019,
      variacao: 0.904,
      nota: '000030966',
      serie: '1',
      entrada: '2026-05-08',
      qtd: 8,
    },
    {
      filial: '01',
      codProd: 'MAS010113',
      nomeProd: 'MASTER ROSA 203-C',
      armazem: '01',
      custoInicial: 25.8569,
      custoCompra: 31.25442,
      variacao: 0.827,
      nota: '000030973',
      serie: '1',
      entrada: '2026-05-12',
      qtd: 105,
    },
    {
      filial: '01',
      codProd: 'MAS010115',
      nomeProd: 'MASTER AZUL OCEANO',
      armazem: '01',
      custoInicial: 27.5484,
      custoCompra: 30.5101,
      variacao: 0.903,
      nota: '000030973',
      serie: '1',
      entrada: '2026-05-12',
      qtd: 9,
    },
    {
      filial: '01',
      codProd: 'MAS010093',
      nomeProd: 'MASTER GRAFITE 3057',
      armazem: '01',
      custoInicial: 20.2021,
      custoCompra: 23.81294,
      variacao: 0.848,
      nota: '000031027',
      serie: '1',
      entrada: '2026-05-22',
      qtd: 364,
    },
    {
      filial: '01',
      codProd: 'MAS010112',
      nomeProd: 'MASTER BEGE PANT. 7401-C',
      armazem: '01',
      custoInicial: 28.6283,
      custoCompra: 31.99846,
      variacao: 0.895,
      nota: '000031027',
      serie: '1',
      entrada: '2026-05-22',
      qtd: 122,
    },
    {
      filial: '01',
      codProd: 'MAS010094',
      nomeProd: 'MASTER CINZA COOL GRAY PANT.7-C',
      armazem: '01',
      custoInicial: 16.2451,
      custoCompra: 23.81289,
      variacao: 0.682,
      nota: '000031088',
      serie: '1',
      entrada: '2026-06-09',
      qtd: 427,
    },
    {
      filial: '01',
      codProd: 'VAL100002',
      nomeProd: 'VALVULA PUMP CROMADA C/ TUBO 95MM',
      armazem: '01',
      custoInicial: 0.7581,
      custoCompra: 1.25542,
      variacao: 0.604,
      nota: '000001600',
      serie: '1',
      entrada: '2024-11-08',
      qtd: 104,
    },
    {
      filial: '01',
      codProd: 'SLV010015',
      nomeProd: 'SLEEVE 118X206X37MM - LINE - JARDIM',
      armazem: '01',
      custoInicial: 0.2331,
      custoCompra: 0.35733,
      variacao: 0.652,
      nota: '000041436',
      serie: '3',
      entrada: '2025-06-25',
      qtd: 24,
    },
    {
      filial: '01',
      codProd: 'SLV010023',
      nomeProd: 'SLEEVE 118X206X37MM - LINE - VIDA SAUDAVEL',
      armazem: '01',
      custoInicial: 0.2302,
      custoCompra: 0.3573,
      variacao: 0.644,
      nota: '000043928',
      serie: '3',
      entrada: '2025-07-31',
      qtd: 19,
    },
    {
      filial: '01',
      codProd: 'MPV010002',
      nomeProd: 'PP HOMO NAO CLARIFICADO PH 4040',
      armazem: '01',
      custoInicial: 9.4803,
      custoCompra: 10.48155,
      variacao: 0.904,
      nota: '000004128',
      serie: '02',
      entrada: '20260511',
      qtd: 1671,
    },
  ];
}
