import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, of, tap } from 'rxjs';

export interface OpFiltros {
  xcOp: string;
}

export interface OpItem {
  op: string;
  armazem: string;
  produto: string;
  fechamento: string;
  qtdeOp: number;
  diaProtheus: string;
  qtdeD3: number;
  boas: number;
  boasProd: number;
  boasSaldo: number;
  refugo: number;
  refugoProd: number;
  refugoSaldo: number;
  feitas: number;
  apontar: number;
  perc: number;
  sts?: string;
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
export class ControleOpsService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/pcp/opsEmAndamento';

  // Signals para gerenciamento de estado reativo
  readonly opsSignal = signal<OpItem[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);

  // Signals para gerenciamento do extrato da OP
  readonly extratoSignal = signal<any[]>([]);
  readonly loadingExtratoSignal = signal<boolean>(false);
  readonly errorExtratoSignal = signal<string | null>(null);

  /**
   * Busca as OPs em andamento a partir dos filtros informados.
   */
  loadOps(filtros: OpFiltros): void {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);

    this.http
      .post<any>(this.apiUrl, filtros)
      .pipe(
        tap((response) => {
          this.apiOnlineSignal.set(true);
          console.log('Controle OPs Raw Response:', response);

          let rawItems: any[] = [];
          if (response && Array.isArray(response.value)) {
            rawItems = response.value;
          } else if (response && Array.isArray(response.data)) {
            rawItems = response.data;
          } else if (Array.isArray(response)) {
            rawItems = response;
          } else if (response && Array.isArray(response.items)) {
            rawItems = response.items;
          }

          // Normaliza os campos de forma robusta baseada nas chaves da API Protheus
          const items: OpItem[] = rawItems.map((raw: any) => {
            let formattedDate = '';
            const rawDate = String(
              raw.DIA_PROTHEUS ?? raw.diaProtheus ?? raw.dia_protheus ?? raw.data ?? raw.DATA ?? '',
            ).trim();
            if (rawDate && rawDate.length === 8) {
              formattedDate = `${rawDate.substring(0, 4)}-${rawDate.substring(4, 6)}-${rawDate.substring(6, 8)}`;
            } else {
              formattedDate = rawDate;
            }

            let formattedFechamento = '';
            const rawFechamento = String(raw.FECHAMENTO ?? raw.fechamento ?? '').trim();
            if (rawFechamento && rawFechamento.length === 8) {
              formattedFechamento = `${rawFechamento.substring(0, 4)}-${rawFechamento.substring(4, 6)}-${rawFechamento.substring(6, 8)}`;
            }

            const qtdeOp = parseProtheusNumber(raw.QTDE_OP ?? raw.qtdeOp ?? raw.qtde_op ?? raw.qtde ?? raw.QTDE ?? raw.B9_QINI ?? raw.b9_qini);
            const qtdeD3 = parseProtheusNumber(raw.QTDE_D3 ?? raw.qtdeD3 ?? raw.qtde_d3 ?? raw.qtded3);
            const feitas = parseProtheusNumber(raw.FEITAS ?? raw.feitas);
            const apontar = parseProtheusNumber(raw.APONTAR ?? raw.apontar ?? raw.boasSaldo);
            const refugo = parseProtheusNumber(raw.REFUGO ?? raw.refugo);
            const boas = parseProtheusNumber(raw.BOAS ?? raw.boas ?? raw.boas_prod);
            const perc = parseProtheusNumber(raw.PERC ?? raw.perc);

            // Mapeia de forma robusta propriedades adicionais necessárias
            const boasProd = parseProtheusNumber(raw.BOAS_PROD ?? raw.boasProd ?? raw.boas_prod ?? feitas ?? boas);
            const boasSaldo = parseProtheusNumber(raw.BOAS_SALDO ?? raw.boasSaldo ?? raw.boas_saldo ?? apontar);
            const refugoProd = parseProtheusNumber(raw.REFUGO_PROD ?? raw.refugoProd ?? raw.refugo_prod ?? refugo);
            const refugoSaldo = parseProtheusNumber(raw.REFUGO_SALDO ?? raw.refugoSaldo ?? raw.refugo_saldo ?? 0);

            return {
              op: String(raw.OP ?? raw.op ?? '').trim(),
              armazem: String(raw.ARMAZEM ?? raw.armazem ?? raw.local ?? raw.LOCAL ?? '').trim(),
              produto: String(raw.PRODUTO ?? raw.produto ?? raw.codigo ?? raw.CODIGO ?? '').trim(),
              diaProtheus: formattedDate,
              fechamento: formattedFechamento,
              qtdeOp,
              qtdeD3,
              feitas,
              apontar,
              refugo,
              boas,
              perc,
              boasProd,
              boasSaldo,
              refugoProd,
              refugoSaldo,
              sts: String(raw.STS ?? raw.sts ?? '').trim(),
            };
          });

          console.log('Controle OPs Mapped Items:', items);

          this.opsSignal.set(items);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn('API de OPs em Andamento offline. Usando dados locais simulados.', err);
          this.apiOnlineSignal.set(false);
          this.errorSignal.set(
            'Não foi possível conectar à API de Controle de OPs. Carregando dados locais simulados.',
          );

          const mockData = this.getMockData(filtros.xcOp);
          this.opsSignal.set(mockData);
          this.loadingSignal.set(false);
          return of(mockData);
        }),
      )
      .subscribe();
  }

  /**
   * Retorna dados simulados baseados no filtro de OP.
   */
  private getMockData(filtroOp: string): OpItem[] {
    const allMock: OpItem[] = [
      {
        op: '20617401001',
        armazem: '97',
        produto: 'MSA00900609999',
        fechamento: '',
        qtdeOp: 6000,
        diaProtheus: '2026-06-12',
        qtdeD3: 3749,
        boas: 3749,
        boasProd: 3749,
        boasSaldo: 0,
        refugo: 392,
        refugoProd: 350,
        refugoSaldo: 42,
        feitas: 3749,
        apontar: 0,
        perc: 62.48,
        sts: '30', // Em Andamento / Iniciada
      },
      {
        op: '19802001001',
        armazem: '97',
        produto: '3671PT',
        fechamento: '',
        qtdeOp: 2400,
        diaProtheus: '2026-04-08',
        qtdeD3: 2400,
        boas: 2400,
        boasProd: 2400,
        boasSaldo: 0,
        refugo: 0,
        refugoProd: 0,
        refugoSaldo: 0,
        feitas: 2400,
        apontar: 0,
        perc: 100,
        sts: '10', // Planejada / Criada
      },
      {
        op: '19800001004',
        armazem: '97',
        produto: 'MSA0535SLV0025',
        fechamento: '',
        qtdeOp: 696,
        diaProtheus: '2026-04-08',
        qtdeD3: 696,
        boas: 696,
        boasProd: 696,
        boasSaldo: 0,
        refugo: 0,
        refugoProd: 0,
        refugoSaldo: 0,
        feitas: 696,
        apontar: 0,
        perc: 100,
        sts: '20', // Liberada / Disponível
      },
      {
        op: '19797401001',
        armazem: '97',
        produto: '7035',
        fechamento: '',
        qtdeOp: 696,
        diaProtheus: '2026-04-08',
        qtdeD3: 48,
        boas: 696,
        boasProd: 48,
        boasSaldo: 648,
        refugo: 0,
        refugoProd: 0,
        refugoSaldo: 0,
        feitas: 696,
        apontar: 648,
        perc: 6.89,
        sts: '40', // Pausada / Suspensa
      },
      {
        op: '19778401001',
        armazem: '97',
        produto: 'MSA02540269999',
        fechamento: '',
        qtdeOp: 3000,
        diaProtheus: '2026-04-07',
        qtdeD3: 3003,
        boas: 3269,
        boasProd: 3000,
        boasSaldo: 269,
        refugo: 42,
        refugoProd: 3,
        refugoSaldo: 39,
        feitas: 3269,
        apontar: 269,
        perc: 100,
        sts: '50', // Cancelada
      },
      {
        op: '19776201002',
        armazem: '97',
        produto: 'MSA01000609999',
        fechamento: '',
        qtdeOp: 9000,
        diaProtheus: '2026-04-07',
        qtdeD3: 9000,
        boas: 9277,
        boasProd: 9000,
        boasSaldo: 277,
        refugo: 238,
        refugoProd: 238,
        refugoSaldo: 0,
        feitas: 9277,
        apontar: 277,
        perc: 100,
        sts: '60', // Concluída Parcial / Finalizada no MES
      },
      {
        op: '19708601003',
        armazem: '97',
        produto: 'MSA05530605826',
        fechamento: '',
        qtdeOp: 3204,
        diaProtheus: '2026-04-06',
        qtdeD3: 3204,
        boas: 3498,
        boasProd: 3204,
        boasSaldo: 294,
        refugo: 45,
        refugoProd: 45,
        refugoSaldo: 0,
        feitas: 3498,
        apontar: 294,
        perc: 100,
        sts: '70', // Encerrada / Integrada (Final)
      },
    ];

    if (!filtroOp) {
      return allMock;
    }

    const cleanFilter = filtroOp.trim().toLowerCase();
    return allMock.filter((item) => item.op.toLowerCase().includes(cleanFilter));
  }

  /**
   * Busca o extrato de apontamentos da OP clicada.
   */
  loadExtrato(op: string): void {
    this.loadingExtratoSignal.set(true);
    this.errorExtratoSignal.set(null);

    const url = 'http://192.168.0.127:82/pcp/extrato_op';

    this.http
      .post<any>(url, { xcOp: op })
      .pipe(
        tap((response) => {
          console.log('Extrato OP Raw Response:', response);

          let rawItems: any[] = [];
          if (response && Array.isArray(response.value)) {
            rawItems = response.value;
          } else if (response && Array.isArray(response.data)) {
            rawItems = response.data;
          } else if (Array.isArray(response)) {
            rawItems = response;
          } else if (response && Array.isArray(response.items)) {
            rawItems = response.items;
          }

          // Normaliza os campos do extrato baseados no retorno Protheus (tabela SD3/SB1)
          const items = rawItems.map((raw: any) => {
            console.log('Mapping raw extrato item:', raw);

            let formattedEmissao = '';
            const rawEmissao = String(raw.D3_EMISSAO ?? raw.d3_emissao ?? '').trim();
            if (rawEmissao && rawEmissao.length === 8) {
              formattedEmissao = `${rawEmissao.substring(0, 4)}-${rawEmissao.substring(4, 6)}-${rawEmissao.substring(6, 8)}`;
            } else {
              formattedEmissao = rawEmissao;
            }

            return {
              tm: String(raw.D3_TM ?? raw.d3_tm ?? '').trim(),
              produto: String(raw.D3_COD ?? raw.d3_cod ?? '').trim(),
              descricao: String(raw.B1_DESC ?? raw.b1_desc ?? '').trim(),
              tipoMaterial: String(raw.B1_TIPO ?? raw.b1_tipo ?? '').trim(),
              quantidade: parseProtheusNumber(raw.D3_QUANT ?? raw.d3_quant ?? 0),
              custo: parseProtheusNumber(raw.D3_CUSTO1 ?? raw.d3_custo1 ?? 0),
              emissao: formattedEmissao,
              documento: String(raw.D3_DOC ?? raw.d3_doc ?? '').trim(),
              sequencia: String(raw.D3_NUMSEQ ?? raw.d3_numseq ?? '').trim(),
              usuario: String(raw.D3_USUARIO ?? raw.d3_usuario ?? '').trim(),
              recno: Number(raw.R_E_C_N_O_ ?? raw.recno ?? 0),
            };
          });

          console.log('Extrato OP Mapped Items:', items);
          this.extratoSignal.set(items);
          this.loadingExtratoSignal.set(false);
        }),
        catchError((err) => {
          console.warn('API de extrato de OP offline. Usando dados locais simulados.', err);
          this.errorExtratoSignal.set(
            'Não foi possível conectar à API de Extrato de OP. Carregando dados locais simulados.'
          );

          const mockExtrato = this.getMockExtrato(op);
          this.extratoSignal.set(mockExtrato);
          this.loadingExtratoSignal.set(false);
          return of(mockExtrato);
        })
      )
      .subscribe();
  }

  /**
   * Limpa o estado do extrato da OP.
   */
  clearExtrato(): void {
    this.extratoSignal.set([]);
    this.errorExtratoSignal.set(null);
  }

  /**
   * Retorna dados simulados de extrato baseados na OP.
   */
  private getMockExtrato(op: string): any[] {
    return [
      {
        D3_TM: '011',
        D3_COD: 'MSA02840609999',
        B1_DESC: 'CX.RET.BX.11L-MPR030021-PRETO',
        B1_TIPO: 'PI',
        D3_QUANT: 1,
        D3_CUSTO1: 0.70155,
        D3_EMISSAO: '20260430',
        D3_DOC: '200673010',
        D3_NUMSEQ: 'PUCQFB',
        D3_USUARIO: 'System',
        R_E_C_N_O_: 13379935,
      },
      {
        D3_TM: '999',
        D3_COD: 'MOD10204',
        B1_DESC: 'ENERGIA / DEPRECIACAO',
        B1_TIPO: 'MO',
        D3_QUANT: 3.674,
        D3_CUSTO1: 3.16262,
        D3_EMISSAO: '20260430',
        D3_DOC: '200673010',
        D3_NUMSEQ: 'PUCQFB',
        D3_USUARIO: 'System',
        R_E_C_N_O_: 13379936,
      },
      {
        D3_TM: '999',
        D3_COD: 'PRF010021',
        B1_DESC: 'PREFORMA PCO38 AZUL TRANSL. 41G',
        B1_TIPO: 'MP',
        D3_QUANT: 81.633,
        D3_CUSTO1: 44.7708,
        D3_EMISSAO: '20260430',
        D3_DOC: '200673010',
        D3_NUMSEQ: 'PUCQFB',
        D3_USUARIO: 'System',
        R_E_C_N_O_: 13379937,
      },
    ];
  }
}
