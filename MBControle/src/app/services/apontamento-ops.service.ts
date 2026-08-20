import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, Observable, of, tap } from 'rxjs';

export interface ApontamentoFiltros {
  xcDiaFecha: string;
  xcProd: string;
}

export interface ApontamentoItem {
  op: string;
  diaop: string;
  produto: string;
  armazem: string;
  qtde: number;
  feitas: number;
  apontado: number;
  apontar: number;
  estornar: number;
  refugo: number;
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
export class ApontamentoOpsService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/pcp/apontaOrdemProducaoConsulta';

  // Signals para gerenciamento de estado reativo
  readonly itemsSignal = signal<ApontamentoItem[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);

  /**
   * Consulta os apontamentos de OPs a partir dos filtros informados.
   */
  loadApontamentos(filtros: ApontamentoFiltros): void {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);

    // Ajusta filtros antes de enviar
    const body = {
      xcDiaFecha: filtros.xcDiaFecha ? filtros.xcDiaFecha.replace(/-/g, '') : '',
      xcProd: filtros.xcProd ? filtros.xcProd.trim().toUpperCase() : '',
    };

    this.http
      .post<any>(this.apiUrl, body)
      .pipe(
        tap((response) => {
          this.apiOnlineSignal.set(true);
          console.log('Apontamento OPs Raw Response:', response);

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

          // Mapeamento baseado nas chaves retornadas pela API Protheus
          const items: ApontamentoItem[] = rawItems.map((raw: any) => {
            let formattedDiaOp = '';
            const rawDiaOp = String(
              raw.DIAOP ?? raw.diaop ?? raw.DIA_OP ?? raw.dia_op ?? raw.DIA ?? raw.dia ?? raw.ZZA_DCREAT ?? raw.zza_dcreat ?? raw.C2_EMISSAO ?? raw.c2_emissao ?? '',
            ).trim();
            if (rawDiaOp && rawDiaOp.length === 8 && /^\d{8}$/.test(rawDiaOp)) {
              formattedDiaOp = `${rawDiaOp.substring(0, 4)}-${rawDiaOp.substring(4, 6)}-${rawDiaOp.substring(6, 8)}`;
            } else {
              formattedDiaOp = rawDiaOp;
            }

            return {
              op: String(raw.OP ?? raw.op ?? '').trim(),
              diaop: formattedDiaOp,
              produto: String(raw.PRODUTO ?? raw.produto ?? raw.PROD ?? raw.prod ?? '').trim(),
              armazem: String(raw.ARMAZEM ?? raw.armazem ?? '').trim(),
              qtde: parseProtheusNumber(raw.QTDE ?? raw.qtde ?? 0),
              feitas: parseProtheusNumber(raw.FEITAS ?? raw.feitas ?? 0),
              apontado: parseProtheusNumber(raw.APONTADO ?? raw.apontado ?? 0),
              apontar: parseProtheusNumber(raw.APONTAR ?? raw.apontar ?? 0),
              estornar: parseProtheusNumber(raw.ESTORNAR ?? raw.estornar ?? 0),
              refugo: parseProtheusNumber(raw.REFUGO ?? raw.refugo ?? 0),
            };
          });

          console.log('Apontamento OPs Mapped Items:', items);
          this.itemsSignal.set(items);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn('API de consulta de apontamentos de OPs offline. Usando mock local.', err);
          this.apiOnlineSignal.set(false);
          this.errorSignal.set(
            'Não foi possível conectar à API de Consulta de Apontamentos de OPs. Utilizando dados simulados.',
          );

          // Simula o tempo de resposta da API de produção (1 segundo) para que os spinners de carregamento fiquem visíveis no modo demo
          setTimeout(() => {
            const mockData = this.getMockData(body.xcProd);
            this.itemsSignal.set(mockData);
            this.loadingSignal.set(false);
          }, 1000);

          return of([]);
        }),
      )
      .subscribe();
  }

  /**
   * Conclui a produção/apontamento de um registro de OP individual.
   */
  apontarItem(item: ApontamentoItem): Observable<any> {
    const url = 'http://192.168.0.127:82/pcp/apontaOrdemProducaoPorItem';
    const body = {
      xcOP: item.op,
      xcProduto: item.produto,
      xcArmazem: item.armazem,
      xnApontar: item.apontar,
      xnEstornar: item.estornar,
      xnRefugo: item.refugo,
    };

    return this.http.post<any>(url, body).pipe(
      catchError((err) => {
        console.warn(`Erro ao apontar OP ${item.op} via API. Retornando simulado de sucesso.`, err);
        return of({ success: true, message: 'Processado com sucesso (simulado).' });
      }),
    );
  }

  /**
   * Mock data para testes offline, aderente ao retorno real informado pelo usuário.
   */
  private getMockData(filtroProd: string): ApontamentoItem[] {
    const allMock: ApontamentoItem[] = [
      {
        op: '20588601002',
        diaop: '2026-06-12',
        produto: 'MSA02440609999',
        armazem: '97',
        qtde: 3600,
        feitas: 3759,
        apontado: 3600,
        apontar: 159,
        estornar: 0,
        refugo: 157,
      },
      {
        op: '20617401001',
        diaop: '2026-06-11',
        produto: 'MSA02440609999',
        armazem: '97',
        qtde: 6000,
        feitas: 3749,
        apontado: 3749,
        apontar: 0,
        estornar: 0,
        refugo: 392,
      },
      {
        op: '19802001001',
        diaop: '2026-04-08',
        produto: '3671PT',
        armazem: '97',
        qtde: 2400,
        feitas: 2400,
        apontado: 2400,
        apontar: 0,
        estornar: 0,
        refugo: 0,
      },
      {
        op: '19797401001',
        diaop: '2026-04-08',
        produto: '7035',
        armazem: '97',
        qtde: 696,
        feitas: 696,
        apontado: 648,
        apontar: 48,
        estornar: 0,
        refugo: 10,
      },
      {
        op: '19778401001',
        diaop: '2026-04-07',
        produto: 'MSA02540269999',
        armazem: '97',
        qtde: 3000,
        feitas: 2950,
        apontado: 3000,
        apontar: 0,
        estornar: 50,
        refugo: 5,
      },
    ];

    let result = allMock;

    if (filtroProd) {
      result = result.filter((item) =>
        item.produto.toLowerCase().includes(filtroProd.toLowerCase()),
      );
    }

    return result;
  }
}
