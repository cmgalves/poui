import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, Observable, of, tap } from 'rxjs';

export interface EntradasSaidasFiltros {
  xcDtIni: string; // formato "AAAAMMDD"
  xcDtFim: string; // formato "AAAAMMDD"
  xcFilial: string;
  xcArmde: string;
  xcArmte: string;
}

export interface RelatorioEstoqueTipo {
  tipo: string;               // TIPO (AI, EM, GG, IN, KT, MC, ME, MO, MP, OI, PA, PI, PV, RI, RN, SP, SU, SV, TO)
  saldoInicialB9: number;     // SALDO_INICIAL_B9
  saldoInicialCalc: number;   // SALDO_INICIAL_CALC
  compras: number;            // COMPRAS
  movInternas: number;        // MOV_INTERNAS
  reqProducao: number;        // REQ_PRODUCAO
  transferencias: number;     // TRANSFERENCIAS
  producao: number;           // PRODUCAO
  vendas: number;             // VENDAS
  transfProc: number;         // TRANSF_PROC
  devVendas: number;          // DEV_VENDAS
  devCompras: number;         // DEV_COMPRAS
  entTerc: number;            // ENT_TERC
  saiTerc: number;            // SAI_TERC
  saldosAtuais: number;       // SALDOS_ATUAIS
  totalVendas: number;        // TOTALVENDAS
}

/**
 * Converte valores numéricos vindos do Protheus (que podem vir formatados como string
 * no padrão brasileiro, ex: "407.208,50670" ou "-115.984,01942") em números float do JavaScript.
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

    // Se contém vírgula, tratamos como formato brasileiro (ex: 1.234,56 ou 1234,56 ou -115.984,01942)
    if (clean.includes(',')) {
      // Remove todos os pontos de milhar
      clean = clean.replace(/\./g, '');
      // Substitui a vírgula decimal por ponto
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
export class EntradasSaidasService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/pcp/entradas_e_saidas';

  // Signals para gerenciamento de estado
  readonly movimentosSignal = signal<RelatorioEstoqueTipo[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);

  /**
   * Busca os dados do relatório a partir dos filtros informados.
   * Envia requisição POST para a API com o body JSON de filtros.
   */
  loadMovimentos(filtros: EntradasSaidasFiltros): void {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);

    this.http.post<any>(this.apiUrl, filtros)
      .pipe(
        tap((response) => {
          this.apiOnlineSignal.set(true);

          let rawItems: any[] = [];
          if (Array.isArray(response)) {
            rawItems = response;
          } else if (response && Array.isArray(response.items)) {
            rawItems = response.items;
          } else if (response && typeof response === 'object') {
            const possibleArray = Object.values(response).find(val => Array.isArray(val));
            if (possibleArray) {
              rawItems = possibleArray as any[];
            }
          }

          // Normaliza os campos de forma dinâmica aceitando qualquer caixa e formato (snake_case/camelCase)
          const items: RelatorioEstoqueTipo[] = rawItems.map((raw: any) => {
            return {
              tipo: String(raw.tipo || raw.TIPO || '').toUpperCase().trim(),
              saldoInicialB9: parseProtheusNumber(raw.saldo_inicial_b9 ?? raw.SALDO_INICIAL_B9 ?? raw.saldoInicialB9),
              saldoInicialCalc: parseProtheusNumber(raw.saldo_inicial_calc ?? raw.SALDO_INICIAL_CALC ?? raw.saldoInicialCalc),
              compras: parseProtheusNumber(raw.compras ?? raw.COMPRAS),
              movInternas: parseProtheusNumber(raw.mov_internas ?? raw.MOV_INTERNAS ?? raw.movInternas),
              reqProducao: parseProtheusNumber(raw.req_producao ?? raw.REQ_PRODUCAO ?? raw.reqProducao),
              transferencias: parseProtheusNumber(raw.transferencias ?? raw.TRANSFERENCIAS),
              producao: parseProtheusNumber(raw.producao ?? raw.PRODUCAO),
              vendas: parseProtheusNumber(raw.vendas ?? raw.VENDAS),
              transfProc: parseProtheusNumber(raw.transf_proc ?? raw.TRANSF_PROC ?? raw.transfProc),
              devVendas: parseProtheusNumber(raw.dev_vendas ?? raw.DEV_VENDAS ?? raw.devVendas),
              devCompras: parseProtheusNumber(raw.dev_compras ?? raw.DEV_COMPRAS ?? raw.devCompras),
              entTerc: parseProtheusNumber(raw.ent_terc ?? raw.ENT_TERC ?? raw.entTerc),
              saiTerc: parseProtheusNumber(raw.sai_terc ?? raw.SAI_TERC ?? raw.saiTerc),
              saldosAtuais: parseProtheusNumber(raw.saldos_atuais ?? raw.SALDOS_ATUAIS ?? raw.saldosAtuais),
              totalVendas: parseProtheusNumber(raw.totalvendas ?? raw.TOTALVENDAS ?? raw.totalVendas)
            };
          });

          this.movimentosSignal.set(items);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn('API offline ou erro ao carregar consolidação. Usando dados locais simulados.', err);
          this.apiOnlineSignal.set(false);
          this.errorSignal.set('Não foi possível conectar à API de entradas e saídas. Carregando dados locais simulados.');

          // Filtra ou exibe os dados mockados locais (que contêm a consolidação exata fornecida)
          this.movimentosSignal.set(this.mockConsolidado);
          this.loadingSignal.set(false);
          
          return of(this.mockConsolidado);
        })
      )
      .subscribe();
  }

  // Dados mockados consolidantes exatos fornecidos pelo usuário
  private readonly mockConsolidado: RelatorioEstoqueTipo[] = [
    {
      tipo: 'AI',
      saldoInicialB9: 0.00000,
      saldoInicialCalc: 0.00000,
      compras: 0.00000,
      movInternas: 0.00000,
      reqProducao: 0.00000,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 0.00000,
      totalVendas: 0.00000
    },
    {
      tipo: 'EM',
      saldoInicialB9: 407208.50670,
      saldoInicialCalc: 407208.50670,
      compras: 151219.99000,
      movInternas: 10037.35673,
      reqProducao: -115984.01942,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 109.52130,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 452372.31271,
      totalVendas: 5.46000
    },
    {
      tipo: 'GG',
      saldoInicialB9: 0.00000,
      saldoInicialCalc: 0.00000,
      compras: 0.00000,
      movInternas: 0.00000,
      reqProducao: 0.00000,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 0.00000,
      totalVendas: 0.00000
    },
    {
      tipo: 'IN',
      saldoInicialB9: 0.00000,
      saldoInicialCalc: 0.00000,
      compras: 0.00000,
      movInternas: 0.00000,
      reqProducao: 0.00000,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 0.00000,
      totalVendas: 0.00000
    },
    {
      tipo: 'KT',
      saldoInicialB9: 0.00000,
      saldoInicialCalc: 0.00000,
      compras: 0.00000,
      movInternas: 0.00000,
      reqProducao: 0.00000,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 0.00000,
      totalVendas: 0.00000
    },
    {
      tipo: 'MC',
      saldoInicialB9: 30833.50362,
      saldoInicialCalc: 30833.50362,
      compras: 8808.92000,
      movInternas: -15733.21172,
      reqProducao: 0.00000,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 23909.21190,
      totalVendas: 0.00000
    },
    {
      tipo: 'ME',
      saldoInicialB9: 0.00000,
      saldoInicialCalc: 0.00000,
      compras: 0.00000,
      movInternas: 0.00000,
      reqProducao: 0.00000,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 0.00000,
      totalVendas: 0.00000
    },
    {
      tipo: 'MO',
      saldoInicialB9: 0.00000,
      saldoInicialCalc: 792950.54281,
      compras: 0.00000,
      movInternas: 0.00000,
      reqProducao: -792950.54281,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 0.00000,
      totalVendas: 0.00000
    },
    {
      tipo: 'MP',
      saldoInicialB9: 2960911.51013,
      saldoInicialCalc: 2960911.51013,
      compras: 1270290.34000,
      movInternas: -697493.10727,
      reqProducao: -1938461.51167,
      transferencias: 0.00000,
      producao: 336780.01963,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 1932027.25082,
      totalVendas: 0.00000
    },
    {
      tipo: 'OI',
      saldoInicialB9: 0.00000,
      saldoInicialCalc: 0.00000,
      compras: 0.00000,
      movInternas: 0.00000,
      reqProducao: 0.00000,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 0.00000,
      totalVendas: 0.00000
    },
    {
      tipo: 'PA',
      saldoInicialB9: 420423.47257,
      saldoInicialCalc: 420423.47279,
      compras: 0.00000,
      movInternas: -308082.37624,
      reqProducao: -164525.50421,
      transferencias: 0.00000,
      producao: 2639723.24420,
      vendas: 1739491.34272,
      transfProc: 0.00000,
      devVendas: 42904.84085,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 890952.33467,
      totalVendas: 7095665.91000
    },
    {
      tipo: 'PI',
      saldoInicialB9: 1429435.97881,
      saldoInicialCalc: 1429435.97883,
      compras: 0.00000,
      movInternas: 782.77720,
      reqProducao: -2366679.81428,
      transferencias: -89049.41828,
      producao: 2579212.74125,
      vendas: 111.26878,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 1553590.99594,
      totalVendas: 154.10000
    },
    {
      tipo: 'PV',
      saldoInicialB9: 0.00000,
      saldoInicialCalc: 0.00000,
      compras: 0.00000,
      movInternas: 0.00000,
      reqProducao: 0.00000,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 0.00000,
      totalVendas: 0.00000
    },
    {
      tipo: 'RI',
      saldoInicialB9: 24448.65394,
      saldoInicialCalc: 24448.65394,
      compras: 659507.58000,
      movInternas: 0.00000,
      reqProducao: 0.00000,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 497132.48199,
      transfProc: 0.00000,
      devVendas: 10.26386,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 186834.01581,
      totalVendas: 584548.65000
    },
    {
      tipo: 'RN',
      saldoInicialB9: 33.82000,
      saldoInicialCalc: 33.82000,
      compras: 0.00000,
      movInternas: 0.00000,
      reqProducao: 0.00000,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 33.82000,
      totalVendas: 0.00000
    },
    {
      tipo: 'SP',
      saldoInicialB9: 500715.29256,
      saldoInicialCalc: 500715.29256,
      compras: 0.00000,
      movInternas: 0.00000,
      reqProducao: -189244.88505,
      transferencias: 89049.41828,
      producao: 0.00000,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 400519.82579,
      totalVendas: 0.00000
    },
    {
      tipo: 'SU',
      saldoInicialB9: 0.00000,
      saldoInicialCalc: 0.00000,
      compras: 0.00000,
      movInternas: 0.00000,
      reqProducao: 0.00000,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 0.00000,
      totalVendas: 0.00000
    },
    {
      tipo: 'SV',
      saldoInicialB9: 0.00000,
      saldoInicialCalc: 0.00000,
      compras: 0.00000,
      movInternas: 0.00000,
      reqProducao: 0.00000,
      transferencias: 0.00000,
      producao: 0.00000,
      vendas: 0.00000,
      transfProc: 0.00000,
      devVendas: 0.00000,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 0.00000,
      totalVendas: 0.00000
    },
    {
      tipo: 'TO',
      saldoInicialB9: 5774010.73833,
      saldoInicialCalc: 6566961.28138,
      compras: 2089826.83000,
      movInternas: -1010488.56130,
      reqProducao: -5567846.27744,
      transferencias: 0.00000,
      producao: 5555716.00508,
      vendas: 2236844.61479,
      transfProc: 0.00000,
      devVendas: 42915.10471,
      devCompras: 0.00000,
      entTerc: 0.00000,
      saiTerc: 0.00000,
      saldosAtuais: 5440239.76764,
      totalVendas: 7680374.12000
    }
  ];
}
