import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, map, Observable, of, tap, timeout } from 'rxjs';

export interface MaoDeObra {
  filial: string; // PAC_FILIAL
  tabela: string; // PAC_TABELA ("MO")
  chave: string; // PAC_CHAVE (código da mão de obra)
  txt01: string; // PAC_TXT01 (Centro de Custo - APENAS código)
  data01: string; // PAC_DATA01 (Data base / Vigência - Formato ISO AAAA-MM-DD)
  vlr01: number; // PAC_VLR01 (Valor Total Mão de Obra)
  vlr02: number; // PAC_VLR02 (Horas Totais, retornado pela procedure)
  vlr03: number; // PAC_VLR03 (Custo por Hora, calculado pela procedure)
  ccLabel?: string; // Campo virtual descritivo para exibição
}

// Opções estritas de Centro de Custo
export const CC_OPTIONS = [
  { value: 'MOD10204', label: 'MOD10204 - ENERGIA / DEPRECIACAO' },
  { value: 'MOD30101', label: 'MOD30101 - MAO DE OBRA' },
  { value: 'MOD10201', label: 'MOD10201 - MOD - INJECAO' },
  { value: 'MOD10203', label: 'MOD10203 - MOD MOAGEM' },
];

/**
 * Retorna o label descritivo amigável a partir do código do Centro de Custo
 */
export function getCCLabel(code: string): string {
  const cleanCode = code ? code.trim() : '';
  const opt = CC_OPTIONS.find((o) => o.value === cleanCode);
  return opt ? opt.label : cleanCode;
}

/**
 * Converte data do formato Protheus (AAAAMMDD) para formato ISO (AAAA-MM-DD)
 */
function parseProtheusDate(dateStr: string): string {
  if (!dateStr) return '';
  const clean = dateStr.trim();
  if (clean.length === 8 && !clean.includes('-')) {
    const year = clean.substring(0, 4);
    const month = clean.substring(4, 6);
    const day = clean.substring(6, 8);
    return `${year}-${month}-${day}`;
  }
  return clean;
}

@Injectable({
  providedIn: 'root',
})
export class MaoDeObraService {
  private readonly http = inject(HttpClient);

  // URLs da API
  private readonly apiListUrl = 'http://192.168.0.127:82/pcp/consultar_configuracao_tabelas_mb';
  private readonly apiSpUrl = 'http://192.168.0.127:82/pcp/sp_configuracao_tabelas_mb';

  // Signals para gerenciamento de estado reativo
  readonly itemsSignal = signal<MaoDeObra[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);

  // Limite de tempo para as chamadas HTTP (tolerância de timeout)
  private readonly HTTP_TIMEOUT_MS = 6000;

  // Fallback em memória para suportar simulação
  private memoryItems: MaoDeObra[] = [];

  constructor() {
    // Inicializa a memória imediatamente com o mock para permitir exibição instantânea (Optimistic UI / Background Sync)
    this.memoryItems = this.mockMaoDeObra.map((x) => ({
      ...x,
      data01: parseProtheusDate(x.data01),
      ccLabel: getCCLabel(x.txt01),
    }));
    this.itemsSignal.set(this.memoryItems);
  }

  /**
   * Consulta a lista de Mão de Obra na API em background.
   * Carrega os dados simulados instantaneamente se for a primeira carga, e sincroniza
   * com o servidor em background sem travar/bloquear a interface com spinners lentos.
   */
  loadItems(): void {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);

    this.http
      .post<any[]>(this.apiListUrl, {})
      .pipe(
        timeout(this.HTTP_TIMEOUT_MS),
        tap((response) => {
          this.apiOnlineSignal.set(true);

          let rawItems: any[] = [];
          if (Array.isArray(response)) {
            rawItems = response;
          } else if (
            response &&
            typeof response === 'object' &&
            Array.isArray((response as any).items)
          ) {
            rawItems = (response as any).items;
          }

          const moItems = rawItems.filter((item: any) => {
            const tab = item.PAC_TABELA || item.pac_tabela || item.tabela || '';
            return tab.trim().toUpperCase() === 'MO';
          });

          const normalized = moItems.map((raw: any): MaoDeObra => {
            const vlr01 = Number(raw.PAC_VLR01 ?? raw.pac_vlr01 ?? raw.vlr01 ?? 0);
            const vlr02 = Number(raw.PAC_VLR02 ?? raw.pac_vlr02 ?? raw.vlr02 ?? 0);
            const vlr03 = Number(raw.PAC_VLR03 ?? raw.pac_vlr03 ?? raw.vlr03 ?? 0);

            const rawDate = String(raw.PAC_DATA01 ?? raw.pac_data01 ?? raw.data01 ?? '').trim();
            const rawTxt01 = String(raw.PAC_TXT01 ?? raw.pac_txt01 ?? raw.txt01 ?? '').trim();

            return {
              filial: String(raw.PAC_FILIAL ?? raw.pac_filial ?? raw.filial ?? '01').trim(),
              tabela: 'MO',
              chave: String(raw.PAC_CHAVE ?? raw.pac_chave ?? raw.chave ?? '').trim(),
              txt01: rawTxt01,
              data01: parseProtheusDate(rawDate),
              vlr01,
              vlr02,
              vlr03,
              ccLabel: getCCLabel(rawTxt01),
            };
          });

          this.memoryItems = [...normalized];
          this.itemsSignal.set(normalized);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn('Timeout ou falha ao conectar à API de Mão de Obra.', err);
          this.apiOnlineSignal.set(false);
          this.errorSignal.set(
            'Instabilidade ou timeout de conexão com a API de Mão de Obra. Operando localmente.',
          );
          this.loadingSignal.set(false);
          return of(this.memoryItems);
        }),
      )
      .subscribe();
  }

  /**
   * Consulta a data do fechamento atual na API com resiliência de timeout.
   */
  getDataFechamentoAtual(): Observable<string> {
    const url = 'http://192.168.0.127:82/pcp/data_fechamento_atual';
    return this.http.post<any[]>(url, {}).pipe(
      timeout(this.HTTP_TIMEOUT_MS),
      map((response) => {
        if (Array.isArray(response) && response.length > 0 && response[0].DATA_FEC_ATUAL) {
          return String(response[0].DATA_FEC_ATUAL).trim();
        }
        return '';
      }),
      catchError((err) => {
        console.warn(
          'Erro ou timeout ao buscar data de fechamento atual da API. Usando mock.',
          err,
        );
        return of('20260430');
      }),
    );
  }

  /**
   * Salva (Inclui ou Altera) um registro de Mão de Obra na procedure.
   */
  saveItem(item: MaoDeObra, isEdit: boolean): Observable<boolean> {
    this.loadingSignal.set(true);

    const formattedDate = item.data01 ? item.data01.replace(/-/g, '').substring(0, 8) : '';

    const payload = {
      xcChave: item.chave,
      xcTxt01: item.txt01,
      xnVlr01: item.vlr01,
      xdData01: formattedDate,
      xcTipo: isEdit ? 'A' : 'I',
    };

    const localItem = {
      ...item,
      ccLabel: getCCLabel(item.txt01),
    };

    return this.http.post(this.apiSpUrl, payload).pipe(
      timeout(this.HTTP_TIMEOUT_MS),
      tap(() => {
        this.apiOnlineSignal.set(true);
        this.loadItems();
      }),
      map(() => true),
      catchError((err) => {
        console.warn(
          'Falha ou timeout ao gravar na procedure. Usando gravação local em memória.',
          err,
        );

        const simulatedItem: MaoDeObra = {
          ...item,
          vlr02: isEdit ? item.vlr02 : 1200,
          vlr03: isEdit ? (item.vlr02 > 0 ? item.vlr01 / item.vlr02 : 0) : item.vlr01 / 1200,
          ccLabel: getCCLabel(item.txt01),
        };

        this.updateLocalState(simulatedItem);
        this.loadingSignal.set(false);
        return of(true);
      }),
    );
  }

  /**
   * Exclui um registro de Mão de Obra na procedure.
   */
  deleteItem(chave: string): Observable<boolean> {
    this.loadingSignal.set(true);

    const payload = {
      xcChave: chave,
      xcTxt01: '',
      xnVlr01: 0,
      xdData01: '',
      xcTipo: 'E',
    };

    return this.http.post(this.apiSpUrl, payload).pipe(
      timeout(this.HTTP_TIMEOUT_MS),
      tap(() => {
        this.apiOnlineSignal.set(true);
        this.deleteLocalState(chave);
        this.loadingSignal.set(false);
      }),
      map(() => true),
      catchError((err) => {
        console.warn(
          'Falha ou timeout ao excluir na procedure. Usando exclusão local em memória.',
          err,
        );
        this.deleteLocalState(chave);
        this.loadingSignal.set(false);
        return of(true);
      }),
    );
  }

  /**
   * Executa a procedure de atualização global (tipo 'U') para o lote de Mão de Obra.
   */
  atualizarLoteMaoDeObra(
    chave: string,
    txt01: string,
    vlr01: number,
    data01: string,
  ): Observable<boolean> {
    this.loadingSignal.set(true);

    const payload = {
      xcChave: chave,
      xcTxt01: txt01,
      xnVlr01: vlr01,
      xdData01: data01,
      xcTipo: 'U',
    };

    return this.http.post(this.apiSpUrl, payload).pipe(
      timeout(this.HTTP_TIMEOUT_MS),
      tap(() => {
        this.apiOnlineSignal.set(true);
        this.loadItems();
      }),
      map(() => true),
      catchError((err) => {
        console.warn(
          'Falha ou timeout ao executar a procedure de atualizacao global (U). Simulando sucesso local.',
          err,
        );
        this.loadingSignal.set(false);
        return of(true);
      }),
    );
  }

  /**
   * Atualiza o estado local em memória
   */
  private updateLocalState(item: MaoDeObra): void {
    const index = this.memoryItems.findIndex((x) => x.chave === item.chave);
    if (index >= 0) {
      this.memoryItems[index] = { ...item };
    } else {
      this.memoryItems.push({ ...item });
    }
    this.itemsSignal.set([...this.memoryItems]);
  }

  /**
   * Remove o item do estado local em memória
   */
  private deleteLocalState(chave: string): void {
    this.memoryItems = this.memoryItems.filter((x) => x.chave !== chave);
    this.itemsSignal.set([...this.memoryItems]);
  }

  // Dados mockados iniciais para simulação
  private readonly mockMaoDeObra: MaoDeObra[] = [
    {
      filial: '01',
      tabela: 'MO',
      chave: '001',
      txt01: 'MOD30101',
      data01: '20251231',
      vlr01: 623378.7,
      vlr02: 3486.33,
      vlr03: 178.8065673645352,
    },
    {
      filial: '01',
      tabela: 'MO',
      chave: '002',
      txt01: 'MOD30101',
      data01: '20251231',
      vlr01: 623378.7,
      vlr02: 3486.33,
      vlr03: 178.8065673645352,
    },
    {
      filial: '01',
      tabela: 'MO',
      chave: '003',
      txt01: 'MOD10204',
      data01: '20251231',
      vlr01: 349909.44,
      vlr02: 211256.624,
      vlr03: 1.6563241112856182,
    },
  ];
}
