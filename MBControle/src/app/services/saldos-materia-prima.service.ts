import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, Observable, of, tap } from 'rxjs';

export interface SaldoMateriaPrimaFiltros {
  xcProd?: string;
}

export interface SaldoMateriaPrimaItem {
  produto: string;      // PRODUTO / COD_PROD / CODIGO
  descricao: string;    // DESCRICAO / NOME_PROD / NOME / DESC
  inicial: number;      // INICIAL / SALDO_INICIAL / QTDE_INICIAL
  mov: number;          // MOV / QTDE_MOV / MOVIMENTO
  saldo: number;        // SALDO / SALDO_CALCULADO
  atual: number;        // ATUAL / QTDE_ATUAL / B2_QATU
  difQtde: number;      // DIF_QTDE / (saldo - atual)
  difPerc: number;      // DIF_PERC / ((saldo - atual) / saldo * 100)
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
export class SaldosMateriaPrimaService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/pcp/apontaOrdemProducaoEstoqueAtualMP';

  // Signals para gerenciamento de estado reativo
  readonly dadosSignal = signal<SaldoMateriaPrimaItem[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);

  /**
   * Consulta os saldos de matéria prima no armazém 97.
   */
  loadSaldos(filtros: SaldoMateriaPrimaFiltros = {}): void {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);

    // Corpo da requisição com filtros se fornecidos, caso contrário vazio
    const body = filtros.xcProd ? { xcProd: filtros.xcProd.trim().toUpperCase() } : {};

    this.http
      .post<any>(this.apiUrl, body)
      .pipe(
        tap((response) => {
          this.apiOnlineSignal.set(true);
          console.log('Saldos MP Raw Response:', response);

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

          // Mapeamento tolerante dos dados
          const items: SaldoMateriaPrimaItem[] = rawItems.map((raw: any) => {
            const inicial = parseProtheusNumber(raw.INICIAL ?? raw.inicial ?? raw.SALDO_INICIAL ?? raw.qtdeInicial ?? 0);
            const mov = parseProtheusNumber(raw.MOV ?? raw.mov ?? raw.MOVIMENTO ?? raw.qtdeMovimento ?? 0);
            const saldo = parseProtheusNumber(raw.SALDO ?? raw.saldo ?? raw.SALDO_CALCULADO ?? raw.saldoCalculado ?? 0);
            const atual = parseProtheusNumber(raw.ATUAL ?? raw.atual ?? raw.QTDE_ATUAL ?? raw.b2_qatu ?? raw.B2_QATU ?? 0);
            const difQtde = saldo - atual;
            const maxVal = Math.max(Math.abs(saldo), Math.abs(atual));
            const difPerc = maxVal !== 0 ? (difQtde / maxVal) * 100 : 0;
            
            return {
              produto: String(raw.PRODUTO ?? raw.produto ?? raw.COD_PROD ?? raw.codProd ?? raw.CODIGO ?? raw.codigo ?? '').trim(),
              descricao: String(raw.DESCRICAO ?? raw.descricao ?? raw.NOME_PROD ?? raw.nomeProd ?? raw.NOME ?? raw.nome ?? '').trim(),
              inicial: inicial,
              mov: mov,
              saldo: saldo,
              atual: atual,
              difQtde: difQtde,
              difPerc: difPerc
            };
          });

          this.dadosSignal.set(items);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn('API de Saldos de MP offline. Usando dados simulados.', err);
          this.apiOnlineSignal.set(false);
          this.errorSignal.set(
            'Não foi possível conectar à API de Saldos de Matéria Prima. Utilizando dados simulados.',
          );

          // Simula latência de rede para feedback do spinner no modo demo
          setTimeout(() => {
            const mockData = this.getMockData(body.xcProd);
            this.dadosSignal.set(mockData);
            this.loadingSignal.set(false);
          }, 1000);

          return of([]);
        }),
      )
      .subscribe();
  }

  /**
   * Mock data para testes offline, com dados de matéria prima realistas para o Armazém 97.
   */
  private getMockData(filtroProd?: string): SaldoMateriaPrimaItem[] {
    const allMock: SaldoMateriaPrimaItem[] = [
      {
        produto: 'MAS010116',
        descricao: 'MASTER GOIABA',
        inicial: 1000.0,
        mov: 200.0,
        saldo: 1200.0,
        atual: 1180.0,
        difQtde: 20.0,
        difPerc: 1.67,
      },
      {
        produto: 'MAS010113',
        descricao: 'MASTER ROSA 203-C',
        inicial: 800.0,
        mov: 50.5,
        saldo: 850.5,
        atual: 850.5,
        difQtde: 0.0,
        difPerc: 0.0,
      },
      {
        produto: 'MPV010002',
        descricao: 'PP HOMO NAO CLARIFICADO PH 4040',
        inicial: 12000.0,
        mov: 3400.0,
        saldo: 15400.0,
        atual: 15100.0,
        difQtde: 300.0,
        difPerc: 1.95,
      },
      {
        produto: 'VAL100002',
        descricao: 'VALVULA PUMP CROMADA C/ TUBO 95MM',
        inicial: 45000.0,
        mov: 5000.0,
        saldo: 50000.0,
        atual: 49500.0,
        difQtde: 500.0,
        difPerc: 1.0,
      },
      {
        produto: 'SLV010015',
        descricao: 'SLEEVE 118X206X37MM - LINE - JARDIM',
        inicial: 20000.0,
        mov: -1500.0,
        saldo: 18500.0,
        atual: 18500.0,
        difQtde: 0.0,
        difPerc: 0.0,
      },
      {
        produto: 'MAS010115',
        descricao: 'MASTER AZUL OCEANO',
        inicial: 320.0,
        mov: 100.0,
        saldo: 420.0,
        atual: 425.0,
        difQtde: -5.0,
        difPerc: -1.19,
      },
      {
        produto: 'MAS010093',
        descricao: 'MASTER GRAFITE 3057',
        inicial: 500.0,
        mov: 110.75,
        saldo: 610.75,
        atual: 610.75,
        difQtde: 0.0,
        difPerc: 0.0,
      },
      {
        produto: 'COR010022',
        descricao: 'CORANTE AMARELO CANARIO LIQUIDO',
        inicial: 150.0,
        mov: 30.0,
        saldo: 180.0,
        atual: 178.5,
        difQtde: 1.5,
        difPerc: 0.83,
      },
      {
        produto: 'MPV010008',
        descricao: 'PEBD LINEAR DOWLEX 2045G',
        inicial: 18000.0,
        mov: 4000.0,
        saldo: 22000.0,
        atual: 21850.0,
        difQtde: 150.0,
        difPerc: 0.68,
      },
      {
        produto: 'SLV010023',
        descricao: 'SLEEVE 118X206X37MM - LINE - VIDA SAUDAVEL',
        inicial: 15000.0,
        mov: -800.0,
        saldo: 14200.0,
        atual: 14200.0,
        difQtde: 0.0,
        difPerc: 0.0,
      }
    ];

    if (filtroProd) {
      const lower = filtroProd.toLowerCase();
      return allMock.filter(
        (item) =>
          item.produto.toLowerCase().includes(lower) ||
          item.descricao.toLowerCase().includes(lower)
      );
    }

    return allMock;
  }
}
