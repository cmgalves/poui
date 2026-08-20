import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, map, Observable, of, tap } from 'rxjs';
import { PoLookupFilter, PoLookupResponseApi } from '@po-ui/ng-components';

export interface ClienteFinFatItem {
  FILIAL_NF: string;
  NUM_NF: string;
  SERIE_NF: string;
  COD_CLIENTE: string;
  LOJA_CLIENTE: string;
  NOME_CLIENTE: string;
  EMISSAO_NF: string | null;
  VL_BRUTO_NF: number;
  VL_MERC_NF: number;
  PREFIXO_TIT: string;
  NUM_TIT: string;
  PARCELA_TIT: string;
  TIPO_TIT: string;
  EMISSAO_TIT: string | null;
  VENCTO_ORIG_TIT: string | null;
  VENCTO_REAL_TIT: string | null;
  VL_ORIGINAL_TIT: number;
  SALDO_ABERTO_TIT: number;
  SITUACAO_TIT: string;
  VL_BAIXADO_PRINCIPAL: number;
  VL_ACRESCIMOS: number;
  VL_DECRESCIMOS: number;
  VL_COMPENSADO: number;
  VL_DEVOLVIDO: number;
  NOTAS_DEVOLUCAO: string;
}

export interface ClienteCadastroItem {
  value: string;
  label: string;
  codigo: string;
  loja: string;
  nome: string;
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

/**
 * Converte datas do Protheus (DD/MM/YYYY ou YYYYMMDD) em formato ISO (YYYY-MM-DD)
 * compatível com o PO UI Datepicker e Table.
 */
function parseProtheusDate(value: any): string | null {
  if (value === null || value === undefined) {
    return null;
  }

  const str = String(value).trim();
  if (!str) {
    return null;
  }

  // DD/MM/YYYY -> YYYY-MM-DD
  if (/^\d{2}\/\d{2}\/\d{4}$/.test(str)) {
    const [day, month, year] = str.split('/');
    return `${year}-${month}-${day}`;
  }

  // YYYYMMDD -> YYYY-MM-DD
  if (/^\d{8}$/.test(str)) {
    return `${str.substring(0, 4)}-${str.substring(4, 6)}-${str.substring(6, 8)}`;
  }

  // ISO normal
  return str;
}

@Injectable({
  providedIn: 'root',
})
export class FinanceiroService implements PoLookupFilter {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/financeiro/posicaoClientesFinFat';
  private readonly clientesCadastradosUrl = 'http://192.168.0.127:82/cadastros/clientes';

  // Signals para gerenciamento de estado reativo
  readonly clientesSignal = signal<ClienteFinFatItem[]>([]);
  readonly clientesCadastradosSignal = signal<ClienteCadastroItem[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);

  // --- Implementação do PoLookupFilter (Pesquisa F3 do Protheus) ---

  /**
   * Método do lookup chamado ao pesquisar/filtrar dados no modal.
   * Filtra registros localmente em cache ou busca na API se o cache estiver vazio.
   */
  getFilteredItems(params: { filter: string; page: number; pageSize: number }): Observable<PoLookupResponseApi> {
    const filterTerm = (params.filter || '').toLowerCase().trim();
    const all = this.clientesCadastradosSignal();

    const getItemsObservable = all.length > 0
      ? of(all)
      : this.loadClientesCadastrados();

    return getItemsObservable.pipe(
      map((clientes) => {
        let filtered = clientes;
        if (filterTerm) {
          filtered = clientes.filter(c =>
            c.codigo.toLowerCase().includes(filterTerm) ||
            c.nome.toLowerCase().includes(filterTerm)
          );
        }

        const startIndex = (params.page - 1) * params.pageSize;
        const endIndex = startIndex + params.pageSize;
        const pageItems = filtered.slice(startIndex, endIndex);
        const hasNext = endIndex < filtered.length;

        return {
          items: pageItems,
          hasNext: hasNext,
        };
      })
    );
  }

  /**
   * Método do lookup chamado ao digitar um valor diretamente no input para carregar a descrição correspondente.
   */
  getObjectByValue(value: string | any[], filterParams?: any): Observable<any> {
    if (Array.isArray(value)) {
      const all = this.clientesCadastradosSignal();
      const getItemsObservable = all.length > 0 ? of(all) : this.loadClientesCadastrados();
      return getItemsObservable.pipe(
        map((clientes) => clientes.filter((c) => value.includes(c.codigo)))
      );
    }

    const val = String(value || '').trim();
    if (!val) {
      return of(null);
    }

    const all = this.clientesCadastradosSignal();
    const getItemsObservable = all.length > 0
      ? of(all)
      : this.loadClientesCadastrados();

    return getItemsObservable.pipe(
      map((clientes) => {
        const found = clientes.find((c) => c.codigo === val);
        return found || null;
      })
    );
  }

  // --- Outros Métodos do Serviço ---

  /**
   * Busca a lista de clientes cadastrados no Protheus para preenchimento da busca/combo/lookup.
   */
  loadClientesCadastrados(): Observable<ClienteCadastroItem[]> {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);

    return this.http.post<any>(this.clientesCadastradosUrl, {}).pipe(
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

        const items: ClienteCadastroItem[] = rawItems.map((raw: any) => {
          const cod = String(raw.A1_COD ?? raw.codigo ?? raw.COD_CLIENTE ?? raw.A1_CODIGO ?? '').trim();
          const loja = String(raw.A1_LOJA ?? raw.loja ?? raw.LOJA_CLIENTE ?? '01').trim();
          const nome = String(raw.A1_NOME ?? raw.nome ?? raw.NOME_CLIENTE ?? '').trim();
          return {
            value: cod,
            label: `${cod} - ${nome}`,
            codigo: cod,
            loja: loja,
            nome: nome,
          };
        });

        items.sort((a, b) => a.label.localeCompare(b.label));

        this.clientesCadastradosSignal.set(items);
        this.loadingSignal.set(false);
      }),
      catchError((err) => {
        console.warn('API de Cadastros de Clientes offline. Usando dados locais simulados.', err);
        this.apiOnlineSignal.set(false);
        const mockData = this.getMockClientesCadastrados();
        this.clientesCadastradosSignal.set(mockData);
        this.loadingSignal.set(false);
        return of(mockData);
      })
    );
  }

  /**
   * Busca a posição financeira e faturamento do cliente informado.
   */
  loadPosicaoClientes(xcCliente: string): void {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);

    const body = { xcCliente: String(xcCliente || '').trim() };

    this.http
      .post<any>(this.apiUrl, body)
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
          } else if (response && typeof response === 'object') {
            rawItems = [response];
          }

          // Mapeamento e normalização dos campos Protheus/REST reais
          const items: ClienteFinFatItem[] = rawItems.map((raw: any) => {
            return {
              FILIAL_NF: String(raw.FILIAL_NF ?? '').trim(),
              NUM_NF: String(raw.NUM_NF ?? '').trim(),
              SERIE_NF: String(raw.SERIE_NF ?? '').trim(),
              COD_CLIENTE: String(raw.COD_CLIENTE ?? body.xcCliente).trim(),
              LOJA_CLIENTE: String(raw.LOJA_CLIENTE ?? '01').trim(),
              NOME_CLIENTE: String(raw.NOME_CLIENTE ?? 'CLIENTE NÃO IDENTIFICADO').trim(),
              EMISSAO_NF: parseProtheusDate(raw.EMISSAO_NF),
              VL_BRUTO_NF: parseProtheusNumber(raw.VL_BRUTO_NF),
              VL_MERC_NF: parseProtheusNumber(raw.VL_MERC_NF),
              PREFIXO_TIT: String(raw.PREFIXO_TIT ?? '').trim(),
              NUM_TIT: String(raw.NUM_TIT ?? '').trim(),
              PARCELA_TIT: String(raw.PARCELA_TIT ?? '').trim(),
              TIPO_TIT: String(raw.TIPO_TIT ?? '').trim(),
              EMISSAO_TIT: parseProtheusDate(raw.EMISSAO_TIT),
              VENCTO_ORIG_TIT: parseProtheusDate(raw.VENCTO_ORIG_TIT),
              VENCTO_REAL_TIT: parseProtheusDate(raw.VENCTO_REAL_TIT),
              VL_ORIGINAL_TIT: parseProtheusNumber(raw.VL_ORIGINAL_TIT),
              SALDO_ABERTO_TIT: parseProtheusNumber(raw.SALDO_ABERTO_TIT),
              SITUACAO_TIT: String(raw.SITUACAO_TIT ?? 'ABERTO').trim().toUpperCase(),
              VL_BAIXADO_PRINCIPAL: parseProtheusNumber(raw.VL_BAIXADO_PRINCIPAL),
              VL_ACRESCIMOS: parseProtheusNumber(raw.VL_ACRESCIMOS),
              VL_DECRESCIMOS: parseProtheusNumber(raw.VL_DECRESCIMOS),
              VL_COMPENSADO: parseProtheusNumber(raw.VL_COMPENSADO),
              VL_DEVOLVIDO: parseProtheusNumber(raw.VL_DEVOLVIDO),
              NOTAS_DEVOLUCAO: String(raw.NOTAS_DEVOLUCAO ?? '-').trim(),
            };
          });

          this.clientesSignal.set(items);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn('API de Posição de Clientes offline. Usando dados locais simulados.', err);
          this.apiOnlineSignal.set(false);
          this.errorSignal.set(
            'Não foi possível conectar à API de Finanças. Carregando dados locais simulados.',
          );

          const mockData = this.getMockData(body.xcCliente);
          this.clientesSignal.set(mockData);
          this.loadingSignal.set(false);
          return of(mockData);
        }),
      )
      .subscribe();
  }

  /**
   * Retorna dados simulados de clientes para cadastro.
   */
  private getMockClientesCadastrados(): ClienteCadastroItem[] {
    return [
      {
        value: '002287',
        label: '002287 - ADICAO DISTRIBUICAO EXPRESS S/A',
        codigo: '002287',
        loja: '01',
        nome: 'ADICAO DISTRIBUICAO EXPRESS S/A',
      },
      {
        value: '001234',
        label: '001234 - COMERCIAL ALFA S/A',
        codigo: '001234',
        loja: '02',
        nome: 'COMERCIAL ALFA S/A',
      },
      {
        value: '009999',
        label: '009999 - SERVICOS RAPIDOS LTDA',
        codigo: '009999',
        loja: '01',
        nome: 'SERVICOS RAPIDOS LTDA',
      },
    ];
  }

  /**
   * Retorna dados simulados de faturamento/títulos caso a API esteja offline.
   */
  private getMockData(xcCliente: string): ClienteFinFatItem[] {
    const cod = String(xcCliente || '').trim();

    const clientName = cod === '002287' 
      ? 'ADICAO DISTRIBUICAO EXPRESS S/A' 
      : (cod === '001234' ? 'COMERCIAL ALFA S/A' : `CLIENTE DE TESTE ${cod}`);

    return [
      {
        FILIAL_NF: '01',
        NUM_NF: '000163787',
        SERIE_NF: '01',
        COD_CLIENTE: cod || '002287',
        LOJA_CLIENTE: '01',
        NOME_CLIENTE: clientName,
        EMISSAO_NF: '2025-03-24',
        VL_BRUTO_NF: 2542.66,
        VL_MERC_NF: 2378.93,
        PREFIXO_TIT: '01',
        NUM_TIT: '000163787',
        PARCELA_TIT: ' ',
        TIPO_TIT: 'NF',
        EMISSAO_TIT: '2025-03-24',
        VENCTO_ORIG_TIT: '2025-12-15',
        VENCTO_REAL_TIT: '2025-12-15',
        VL_ORIGINAL_TIT: 2542.66,
        SALDO_ABERTO_TIT: 0,
        SITUACAO_TIT: 'BAIXADO',
        VL_BAIXADO_PRINCIPAL: 2542.66,
        VL_ACRESCIMOS: 0,
        VL_DECRESCIMOS: 305.12,
        VL_COMPENSADO: 0,
        VL_DEVOLVIDO: 0,
        NOTAS_DEVOLUCAO: '-',
      },
      {
        FILIAL_NF: '01',
        NUM_NF: '000163788',
        SERIE_NF: '01',
        COD_CLIENTE: cod || '002287',
        LOJA_CLIENTE: '01',
        NOME_CLIENTE: clientName,
        EMISSAO_NF: '2026-05-10',
        VL_BRUTO_NF: 15420.0,
        VL_MERC_NF: 14500.0,
        PREFIXO_TIT: '01',
        NUM_TIT: '000163788',
        PARCELA_TIT: 'A',
        TIPO_TIT: 'NF',
        EMISSAO_TIT: '2026-05-10',
        VENCTO_ORIG_TIT: '2026-06-10',
        VENCTO_REAL_TIT: '2026-06-10',
        VL_ORIGINAL_TIT: 15420.0,
        SALDO_ABERTO_TIT: 15420.0,
        SITUACAO_TIT: 'ABERTO',
        VL_BAIXADO_PRINCIPAL: 0,
        VL_ACRESCIMOS: 0,
        VL_DECRESCIMOS: 0,
        VL_COMPENSADO: 0,
        VL_DEVOLVIDO: 0,
        NOTAS_DEVOLUCAO: '-',
      },
      {
        FILIAL_NF: '01',
        NUM_NF: '000163789',
        SERIE_NF: '01',
        COD_CLIENTE: cod || '002287',
        LOJA_CLIENTE: '01',
        NOME_CLIENTE: clientName,
        EMISSAO_NF: '2026-06-15',
        VL_BRUTO_NF: 34500.5,
        VL_MERC_NF: 31200.0,
        PREFIXO_TIT: '01',
        NUM_TIT: '000163789',
        PARCELA_TIT: 'B',
        TIPO_TIT: 'NF',
        EMISSAO_TIT: '2026-06-15',
        VENCTO_ORIG_TIT: '2026-07-15',
        VENCTO_REAL_TIT: '2026-07-15',
        VL_ORIGINAL_TIT: 34500.5,
        SALDO_ABERTO_TIT: 34500.5,
        SITUACAO_TIT: 'ABERTO',
        VL_BAIXADO_PRINCIPAL: 0,
        VL_ACRESCIMOS: 0,
        VL_DECRESCIMOS: 0,
        VL_COMPENSADO: 0,
        VL_DEVOLVIDO: 0,
        NOTAS_DEVOLUCAO: '-',
      },
    ];
  }
}
