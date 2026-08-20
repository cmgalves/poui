import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, Observable, of, tap } from 'rxjs';

export interface SaldoInicialItem {
  filial: string;
  produto: string;
  descricao: string;
  tipo: string;
  um: string;
  quantidade: number;
  valor: number;
  custoMedio: number;
}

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
      clean = clean.replace(/\./g, '').replace(/,/g, '.');
    }

    const parsed = parseFloat(clean);
    return isNaN(parsed) ? 0 : parsed;
  }

  return 0;
}

@Injectable({
  providedIn: 'root',
})
export class SaldosIniciaisService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/estoque/fechamentoEstoqueSaldoInicialCompleto';

  // Signals para gerenciamento de estado reativo
  readonly saldosSignal = signal<SaldoInicialItem[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);

  /**
   * Carrega os saldos iniciais com base na data de fechamento e filial selecionada.
   */
  loadSaldosIniciais(dataFechamento: string, filial: string): void {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);

    // Formata a data para AAAAMMDD se vier com traço (ex: YYYY-MM-DD -> YYYYMMDD)
    const dateFormatted = dataFechamento ? dataFechamento.replace(/-/g, '') : '';
    const filialEnvio = filial ? filial.trim() : '01';

    this.http
      .post<any>(this.apiUrl, {
        xcData: dateFormatted,
        xcFilial: filialEnvio,
      })
      .pipe(
        tap((response) => {
          this.apiOnlineSignal.set(true);

          console.log('Saldos Iniciais Raw Response:', response);

          let rawItems: any[] = [];
          if (response && Array.isArray(response.value)) {
            rawItems = response.value;
          } else if (response && Array.isArray(response.data)) {
            rawItems = response.data;
          } else if (response && Array.isArray(response.items)) {
            rawItems = response.items;
          } else if (Array.isArray(response)) {
            rawItems = response;
          }

          const items: SaldoInicialItem[] = rawItems.map((raw: any) => {
            // Extrai as chaves tratando diferenças de caixa alta/baixa comuns no Protheus
            const filial = (raw.B9_FILIAL ?? raw.b9_filial ?? raw.filial ?? raw.FILIAL ?? raw.B1_FILIAL ?? raw.b1_filial ?? '').trim();
            const produto = (raw.B9_COD ?? raw.b9_cod ?? raw.produto ?? raw.PRODUTO ?? raw.codigo ?? raw.CODIGO ?? raw.B1_COD ?? raw.b1_cod ?? '').trim();
            const descricao = (raw.B1_DESC ?? raw.b1_desc ?? raw.descricao ?? raw.DESCRICAO ?? raw.desc ?? raw.DESC ?? '').trim();
            const tipo = (raw.B1_TIPO ?? raw.b1_tipo ?? raw.tipo ?? raw.TIPO ?? '').trim();
            const um = (raw.B1_UM ?? raw.b1_um ?? raw.um ?? raw.UM ?? raw.unidadeMedida ?? raw.unidade_medida ?? raw.un ?? raw.UN ?? '').trim();
            const quantidade = parseProtheusNumber(raw.qtde ?? raw.QTDE ?? raw.B9_QINI ?? raw.b9_qini ?? raw.quantidade ?? raw.QUANTIDADE ?? raw.qtd ?? raw.QTD ?? raw.B9_QFIM ?? raw.b9_qfim);
            const valor = parseProtheusNumber(raw.custo ?? raw.CUSTO ?? raw.B9_VINI1 ?? raw.b9_vini1 ?? raw.valor ?? raw.VALOR ?? raw.B9_VFIM1 ?? raw.b9_vfim1);
            const custoMedio = parseProtheusNumber(raw.B9_CM ?? raw.b9_cm ?? raw.CM ?? raw.cm ?? raw.B9_CM1 ?? raw.b9_cm1 ?? raw.custoMedio ?? raw.CustoMedio ?? raw.custo_medio ?? raw.CM1 ?? raw.cm1);

            return {
              filial,
              produto,
              descricao,
              tipo,
              um,
              quantidade,
              valor,
              custoMedio,
            };
          });

          console.log('Saldos Iniciais Mapped Items:', items);

          this.saldosSignal.set(items);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn('API de Saldos Iniciais offline. Usando dados locais de simulação.', err);
          this.apiOnlineSignal.set(false);
          this.errorSignal.set(
            'Não foi possível conectar à API de Saldos Iniciais. Carregando dados de simulação locais.'
          );

          const mockData = this.getMockData();
          this.saldosSignal.set(mockData);
          this.loadingSignal.set(false);
          return of(mockData);
        })
      )
      .subscribe();
  }

  private getMockData(): SaldoInicialItem[] {
    return [
      {
        filial: '01',
        produto: '0001',
        descricao: 'BACIA EVERYDAY PEQUENA  3L',
        tipo: 'PA',
        um: 'UN',
        quantidade: 1500,
        valor: 4545.0,
        custoMedio: 3.03,
      },
      {
        filial: '01',
        produto: '0002',
        descricao: 'COPO PLASTICO DESCARTAVEL 200ML',
        tipo: 'PA',
        um: 'UN',
        quantidade: 12000,
        valor: 18000.0,
        custoMedio: 1.5,
      },
      {
        filial: '02',
        produto: '0006',
        descricao: 'FILME ESTRECH MANUAL 500MM',
        tipo: 'MP',
        um: 'KG',
        quantidade: 420,
        valor: 7644.0,
        custoMedio: 18.2,
      },
      {
        filial: '02',
        produto: '0385B',
        descricao: 'SACO LIXO REFORCADO 100L',
        tipo: 'MP',
        um: 'UN',
        quantidade: 800,
        valor: 9600.0,
        custoMedio: 12.0,
      },
      {
        filial: '01',
        produto: '0555',
        descricao: 'ORGANIZADOR PLASTICO COM GAVETAS',
        tipo: 'PA',
        um: 'PC',
        quantidade: 300,
        valor: 10350.0,
        custoMedio: 34.5,
      },
      {
        filial: '01',
        produto: '0003',
        descricao: 'GARRAFA TERMICA ESPORTIVA 1L',
        tipo: 'PA',
        um: 'UN',
        quantidade: 50,
        valor: 1295.0,
        custoMedio: 25.9,
      }
    ];
  }
}
