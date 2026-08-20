import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, map, Observable, of, tap } from 'rxjs';

export interface BemItem {
  Filial: string;
  Grupo: string;
  Codigo_Base: string;
  Item: string;
  Descricao: string;
  Data_Aquisicao: string | null;
  Placa: string;
  Nota_Fiscal: string;
  Serie: string;
  Data_Baixa_Date: string | null;
  Conta_Contabil: string;
  Conta_Depreciacao: string;
  Centro_Custo: string;
  Centro_Custo_Depreciacao: string;
  Tipo_Depreciacao: string;
  Conta_Depr_Acumulada: string;
  Valor_Principal: number;
  Depreciacao_Periodo: number;
  Valor_Depreciado: number;
  Saldo_Residual: number;
  Data_bloqueio: string | null;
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
export class AtivoFixoService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/ativo/posicao_saldo_bens';

  // Signals para gerenciamento de estado reativo
  readonly bensSignal = signal<BemItem[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);

  /**
   * Busca a posição e saldo dos bens do Ativo Fixo.
   */
  loadBens(): void {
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
          const items: BemItem[] = rawItems.map((raw: any) => {
            return {
              Filial: String(raw.Filial ?? '').trim(),
              Grupo: String(raw.Grupo ?? '').trim(),
              Codigo_Base: String(raw.Codigo_Base ?? raw.codigo_base ?? '').trim(),
              Item: String(raw.Item ?? '').trim(),
              Descricao: String(raw.Descricao ?? raw.descricao ?? '').trim(),
              Data_Aquisicao: raw.Data_Aquisicao ?? null,
              Placa: String(raw.Placa ?? '').trim(),
              Nota_Fiscal: String(raw.Nota_Fiscal ?? '').trim(),
              Serie: String(raw.Serie ?? '').trim(),
              Data_Baixa_Date: raw.Data_Baixa_Date ?? null,
              Conta_Contabil: String(raw.Conta_Contabil ?? '').trim(),
              Conta_Depreciacao: String(raw.Conta_Depreciacao ?? '').trim(),
              Centro_Custo: String(raw.Centro_Custo ?? '').trim(),
              Centro_Custo_Depreciacao: String(raw.Centro_Custo_Depreciacao ?? '').trim(),
              Tipo_Depreciacao: String(raw.Tipo_Depreciacao ?? '').trim(),
              Conta_Depr_Acumulada: String(raw.Conta_Depr_Acumulada ?? '').trim(),
              Valor_Principal: parseProtheusNumber(raw.Valor_Principal),
              Depreciacao_Periodo: parseProtheusNumber(raw.Depreciacao_Periodo),
              Valor_Depreciado: parseProtheusNumber(raw.Valor_Depreciado),
              Saldo_Residual: parseProtheusNumber(raw.Saldo_Residual),
              Data_bloqueio: raw.Data_bloqueio ?? null,
            };
          });

          this.bensSignal.set(items);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn('API de Ativo Fixo offline. Usando dados locais simulados.', err);
          this.apiOnlineSignal.set(false);
          this.errorSignal.set(
            'Não foi possível conectar à API de Ativo Fixo. Carregando dados locais simulados.',
          );

          const mockData = this.getMockData();
          this.bensSignal.set(mockData);
          this.loadingSignal.set(false);
          return of(mockData);
        }),
      )
      .subscribe();
  }

  /**
   * Retorna dados simulados caso a API esteja offline.
   */
  private getMockData(): BemItem[] {
    return [
      {
        Filial: '01',
        Grupo: 'MD03',
        Codigo_Base: 'NR-442',
        Item: '0002',
        Descricao: 'COMPRESSOR DE AR SCHULZ 10HP',
        Data_Aquisicao: '2020-03-15T00:00:00.000Z',
        Placa: 'PAT-00442',
        Nota_Fiscal: '000002120',
        Serie: '02',
        Data_Baixa_Date: null,
        Conta_Contabil: '102020102',
        Conta_Depreciacao: '401020404',
        Centro_Custo: '10106',
        Centro_Custo_Depreciacao: '102020602',
        Tipo_Depreciacao: 'Linear',
        Conta_Depr_Acumulada: '102020602',
        Valor_Principal: 26756.92,
        Depreciacao_Periodo: 21367.96,
        Valor_Depreciado: 21367.96,
        Saldo_Residual: 5388.96,
        Data_bloqueio: null,
      },
      {
        Filial: '01',
        Grupo: 'MD03',
        Codigo_Base: 'NR-461',
        Item: '0042',
        Descricao: 'PARAFUSO ALLEN C/C MA MED.4-0.7X12',
        Data_Aquisicao: '2019-09-25T00:00:00.000Z',
        Placa: 'PAT-00461',
        Nota_Fiscal: '000137649',
        Serie: '1',
        Data_Baixa_Date: '2021-06-28T00:00:00.000Z',
        Conta_Contabil: '102020102',
        Conta_Depreciacao: '401020404',
        Centro_Custo: '10106',
        Centro_Custo_Depreciacao: '102020602',
        Tipo_Depreciacao: 'Linear',
        Conta_Depr_Acumulada: '102020602',
        Valor_Principal: 10.34,
        Depreciacao_Periodo: 0,
        Valor_Depreciado: 0,
        Saldo_Residual: 10.34,
        Data_bloqueio: null,
      },
      {
        Filial: '01',
        Grupo: 'MD03',
        Codigo_Base: 'NR-461',
        Item: '0043',
        Descricao: 'PARAFUSO ALLEN C/C MA MED.16X80',
        Data_Aquisicao: '2019-09-25T00:00:00.000Z',
        Placa: 'PAT-00462',
        Nota_Fiscal: '000137649',
        Serie: '1',
        Data_Baixa_Date: '2021-06-28T00:00:00.000Z',
        Conta_Contabil: '102020102',
        Conta_Depreciacao: '401020404',
        Centro_Custo: '10106',
        Centro_Custo_Depreciacao: '102020602',
        Tipo_Depreciacao: 'Linear',
        Conta_Depr_Acumulada: '102020602',
        Valor_Principal: 7.07,
        Depreciacao_Periodo: 0,
        Valor_Depreciado: 0,
        Saldo_Residual: 7.07,
        Data_bloqueio: null,
      },
      {
        Filial: '01',
        Grupo: 'MD04',
        Codigo_Base: 'MQ-002',
        Item: '0001',
        Descricao: 'TORNO MECÂNICO HORIZONTAL ROMI',
        Data_Aquisicao: '2018-05-10T00:00:00.000Z',
        Placa: 'PAT-00812',
        Nota_Fiscal: '000045612',
        Serie: '1',
        Data_Baixa_Date: null,
        Conta_Contabil: '102020102',
        Conta_Depreciacao: '401020404',
        Centro_Custo: '10201',
        Centro_Custo_Depreciacao: '102020602',
        Tipo_Depreciacao: 'Linear',
        Conta_Depr_Acumulada: '102020602',
        Valor_Principal: 154300.0,
        Depreciacao_Periodo: 92580.0,
        Valor_Depreciado: 92580.0,
        Saldo_Residual: 61720.0,
        Data_bloqueio: null,
      },
    ];
  }
}
