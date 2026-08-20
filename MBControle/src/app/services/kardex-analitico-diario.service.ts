import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, of, tap } from 'rxjs';

export interface KardexAnaliticoFiltros {
  xcDtIni: string; // formato "AAAAMMDD"
  xcDtFim: string; // formato "AAAAMMDD"
  xcFilial: string;
  xcArmde: string;
  xcArmte: string;
  xcProduto: string;
}

export interface KardexAnaliticoItem {
  data: string; // DATA do movimento (AAAA-MM-DD ou AAAAMMDD)
  documento: string; // Documento/Nota Fiscal/OP
  serie: string; // Série/Ordem
  armazem: string; // Armazém
  tipoMov: string; // Tipo de movimento (ex: "Entrada", "Saída", "Ambos", "Saldo")
  codigoMov: string; // Código da movimentação / Tipo de produto (ex: "PA", "MP", "NF", "OP", "SI")
  qtdeEntrada: number; // Quantidade Entrada
  qtdeSaida: number; // Quantidade Saída
  valorUnitario: number; // Custo Unitário
  valorTotal: number; // Custo Total
  saldoQtd: number; // Saldo Acumulado em Qtd
  saldoValor: number; // Saldo Acumulado em Custo
  qtdeInicial: number; // Quantidade Inicial
  custoInicial: number; // Custo Inicial
  custoEntradaReal: number;
  custoSaidaReal: number;
  custoMedioInicial: number;
  custoMedioEntrada: number;
  custoMedioSaida: number;
  custoMedioFinal: number;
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
export class KardexAnaliticoDiarioService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/pcp/kardex_analitico_diario';

  // Signals para gerenciamento de estado reativo
  readonly movimentosSignal = signal<KardexAnaliticoItem[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);

  /**
   * Busca os dados do Kardex Analítico Diário a partir dos filtros informados.
   */
  loadMovimentos(filtros: KardexAnaliticoFiltros): void {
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

          // Normaliza os campos de forma extremamente robusta baseada nas chaves reais em caixa alta da API Protheus
          const items: KardexAnaliticoItem[] = rawItems.map((raw: any) => {
            // Conversão de data do formato AAAAMMDD para AAAA-MM-DD para o DatePipe do Angular renderizar corretamente
            let formattedDate = '';
            const rawDate = String(raw.DIA ?? raw.dia ?? raw.data ?? raw.DATA ?? '').trim();
            if (rawDate && rawDate.length === 8) {
              formattedDate = `${rawDate.substring(0, 4)}-${rawDate.substring(4, 6)}-${rawDate.substring(6, 8)}`;
            } else {
              formattedDate = rawDate;
            }

            // Inferencia de tipo de movimento com base nas quantidades movimentadas
            let inferredTipoMov = 'Saldo';
            const qEnt = parseProtheusNumber(
              raw.QTDE_ENT ?? raw.qtdeEntrada ?? raw.qtde_entrada ?? raw.QTDE_ENTRADA,
            );
            const qSai = parseProtheusNumber(
              raw.QTDE_SAI ?? raw.qtdeSaida ?? raw.qtde_saida ?? raw.QTDE_SAIDA,
            );

            if (qEnt > 0 && qSai > 0) {
              inferredTipoMov = 'Ambos';
            } else if (qEnt > 0) {
              inferredTipoMov = 'Entrada';
            } else if (qSai > 0) {
              inferredTipoMov = 'Saída';
            }

            const cusEnt = parseProtheusNumber(
              raw.CUS_ENT ?? raw.custoEntrada ?? raw.custo_entrada,
            );
            const cusSai = parseProtheusNumber(raw.CUS_SAI ?? raw.custoSaida ?? raw.custo_saida);
            const cusFim = parseProtheusNumber(
              raw.CUSTO_FIM ??
                raw.custoFinal ??
                raw.custo_final ??
                raw.saldoValor ??
                raw.saldo_valor,
            );

            const cmEnt = parseProtheusNumber(raw.CM_ENT ?? raw.cm_ent);
            const cmSai = parseProtheusNumber(raw.CM_SAI ?? raw.cm_sai);
            const cmFim = parseProtheusNumber(raw.CM_FIM ?? raw.cm_fim);

            // Unitário: prioriza custo médio de entrada/saída, depois o custo médio final
            const valUnit = cmEnt > 0 ? cmEnt : cmSai > 0 ? cmSai : cmFim;
            // Total: prioriza custo de entrada/saída, depois o custo final
            const valTot = cusEnt > 0 ? cusEnt : cusSai > 0 ? cusSai : cusFim;

            return {
              data: formattedDate,
              documento: String(raw.DOC ?? raw.doc ?? raw.documento ?? raw.DOCUMENTO ?? '').trim(),
              serie: String(raw.ORDEM ?? raw.ordem ?? raw.serie ?? raw.SERIE ?? '').trim(),
              armazem: String(raw.ARMAZEM ?? raw.armazem ?? raw.WAREHOUSE ?? '').trim(),
              tipoMov: inferredTipoMov,
              codigoMov: String(
                raw.TIPO ?? raw.tipo ?? raw.codigoMov ?? raw.codigo_mov ?? '',
              ).trim(),
              qtdeEntrada: qEnt,
              qtdeSaida: qSai,
              valorUnitario: valUnit,
              valorTotal: valTot,
              saldoQtd: parseProtheusNumber(
                raw.QTDE_FIM ?? raw.qtde_fim ?? raw.saldoQtd ?? raw.saldo_qtd,
              ),
              saldoValor: cusFim,
              qtdeInicial: parseProtheusNumber(
                raw.QTDE_INI ?? raw.qtde_ini ?? raw.qtdeInicial ?? raw.qtde_inicial,
              ),
              custoInicial: parseProtheusNumber(
                raw.CUS_INI ?? raw.cus_ini ?? raw.custoInicial ?? raw.custo_inicial,
              ),
              custoEntradaReal: parseProtheusNumber(
                raw.CUS_ENT_REAL ??
                  raw.CUS_ENT ??
                  raw.custoEntradaReal ??
                  raw.custoEntrada ??
                  raw.cus_ent_real ??
                  raw.cus_ent,
              ),
              custoSaidaReal: parseProtheusNumber(
                raw.CUS_SAI_REAL ??
                  raw.CUS_SAI ??
                  raw.custoSaidaReal ??
                  raw.custoSaida ??
                  raw.cus_sai_real ??
                  raw.cus_sai,
              ),
              custoMedioInicial: parseProtheusNumber(
                raw.CM_MED_INI ?? raw.custoMedioInicial ?? raw.cm_med_ini,
              ),
              custoMedioEntrada: parseProtheusNumber(
                raw.CM_ENT_MED ??
                  raw.CM_ENT ??
                  raw.custoMedioEntrada ??
                  raw.cm_ent_med ??
                  raw.cm_ent,
              ),
              custoMedioSaida: parseProtheusNumber(
                raw.CM_SAI_MED ?? raw.CM_SAI ?? raw.custoMedioSaida ?? raw.cm_sai_med ?? raw.cm_sai,
              ),
              custoMedioFinal: parseProtheusNumber(raw.CM_FIM ?? raw.custoMedioFinal ?? raw.cm_fim),
            };
          });

          this.movimentosSignal.set(items);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn('API Kardex Analítico offline. Usando dados locais simulados.', err);
          this.apiOnlineSignal.set(false);
          this.errorSignal.set(
            'Não foi possível conectar à API do Kardex Analítico Diário. Carregando dados locais simulados.',
          );

          // Carrega mock de acordo com o produto filtrado
          const mockData = this.getMockData(filtros.xcProduto);
          this.movimentosSignal.set(mockData);
          this.loadingSignal.set(false);
          return of(mockData);
        }),
      )
      .subscribe();
  }
  /**
   * Retorna dados simulados (placeholder) baseado no produto.
   */
  private getMockData(produto: string): KardexAnaliticoItem[] {
    // Implementação simplificada: retorna array vazio.
    return [];
  }
}
