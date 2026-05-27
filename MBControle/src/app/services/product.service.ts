import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { catchError, Observable, of, tap } from 'rxjs';

export interface Product {
  filial: string;      // FILIAL
  codigo: string;      // CODIGO
  descricao: string;   // DESCRICAO
  tipo: string;        // TIPO
  estrutura: number;   // ESTRUTURA (novo) - numeric id
  custoFabrica: number; // CUSTO DE FABRICA
  custoAtual: number;   // CUSTO ATUAL
  bloqueado: string;   // BLOQUEADO
}

@Injectable({
  providedIn: 'root',
})
export class ProductService {
  private readonly http = inject(HttpClient);
  private readonly apiUrl = 'http://192.168.0.127:82/pcp/cadastro_de_produtos';

  // Signals for state management
  readonly productsSignal = signal<Product[]>([]);
  readonly loadingSignal = signal<boolean>(false);
  readonly errorSignal = signal<string | null>(null);
  readonly apiOnlineSignal = signal<boolean>(true);



  constructor() {
    this.loadProducts();
  }

  /**
   * Load products from API. Fallback to mock data on error.
   */
  loadProducts(): void {
    this.loadingSignal.set(true);
    this.errorSignal.set(null);

    this.http.post<any>(this.apiUrl, {})
      .pipe(
        tap((response) => {
          this.apiOnlineSignal.set(true);

          // Get raw items list safely
          let rawItems: any[] = [];
          if (Array.isArray(response)) {
            rawItems = response;
          } else if (response && Array.isArray(response.items)) {
            rawItems = response.items;
          }

          // Normalize fields dynamically (supports camelCase, Protheus B1_ keys, and the new FILIAL/CODIGO payload format)
          const items: Product[] = rawItems.map((raw: any) => {
            const baseCusto = raw.custo !== undefined ? Number(raw.custo) : (raw.CUSTO !== undefined ? Number(raw.CUSTO) : 0);

            return {
              filial: raw.filial || raw.FILIAL || raw.B1_FILIAL || '',
              codigo: raw.codigo || raw.CODIGO || raw.B1_COD || '',
              tipo: raw.tipo || raw.TIPO || raw.B1_TIPO || '',
              descricao: raw.descricao || raw.DESCRICAO || raw.B1_DESC || '',
              estrutura: Number(raw.estrutura ?? raw.ESTRUTURA ?? raw.ESTRUT ?? raw.B1_ESTR ?? 0),
              custoFabrica: raw.custo_fabrica !== undefined ? Number(raw.custo_fabrica) : 
                            (raw.custoFabrica !== undefined ? Number(raw.custoFabrica) : 
                            (raw.CSFAB !== undefined ? Number(raw.CSFAB) : baseCusto)),
              custoAtual: raw.custo_atual !== undefined ? Number(raw.custo_atual) : 
                          (raw.custoAtual !== undefined ? Number(raw.custoAtual) : 
                          (raw.CSATU !== undefined ? Number(raw.CSATU) : 
                          (baseCusto > 0 ? baseCusto * 1.25 : 0))),
              bloqueado: raw.bloqueado || raw.BLOQUEADO || 'NAO',
            };
          });

          this.productsSignal.set(items);
          this.loadingSignal.set(false);
        }),
        catchError((err) => {
          console.warn('API offline ou erro ao buscar produtos. Carregando dados locais de simulação.', err);
          this.apiOnlineSignal.set(false);
          this.errorSignal.set('Não foi possível conectar à API de produtos. Carregando dados de simulação locais.');

          // Use mock data
          this.productsSignal.set(this.mockProducts);
          this.loadingSignal.set(false);
          return of(this.mockProducts);
        })
      )
      .subscribe();
  }


  // Initial mock data as fallback if the API is offline, using the new structure
  private readonly mockProducts: Product[] = [
    {
      filial: '01',
      codigo: '0001',
      descricao: 'BACIA EVERYDAY PEQUENA  3L',
      tipo: 'PA',
      estrutura: 1,
      custoFabrica: 0,
      custoAtual: 0,
      bloqueado: 'NAO',
    },
    {
      filial: '01',
      codigo: '0002',
      descricao: 'COPO PLASTICO DESCARTAVEL 200ML',
      tipo: 'PA',
      estrutura: 2,
      custoFabrica: 1.20,
      custoAtual: 1.50,
      bloqueado: 'NAO',
    },
    {
      filial: '02',
      codigo: '0003',
      descricao: 'GARRAFA TERMICA ESPORTIVA 1L',
      tipo: 'PA',
      estrutura: 3,
      custoFabrica: 20.00,
      custoAtual: 25.90,
      bloqueado: 'SIM',
    },
    {
      filial: '02',
      codigo: '0004',
      descricao: 'SACO LIXO REFORCADO 100L',
      tipo: 'MP',
      estrutura: 4,
      custoFabrica: 9.50,
      custoAtual: 12.00,
      bloqueado: 'NAO',
    },
    {
      filial: '01',
      codigo: '0005',
      descricao: 'ORGANIZADOR PLASTICO COM GAVETAS',
      tipo: 'PA',
      estrutura: 1,
      custoFabrica: 28.00,
      custoAtual: 34.50,
      bloqueado: 'NAO',
    },
    {
      filial: '01',
      codigo: '0006',
      descricao: 'FILME ESTRECH MANUAL 500MM',
      tipo: 'MP',
      estrutura: 2,
      custoFabrica: 14.00,
      custoAtual: 18.20,
      bloqueado: 'SIM',
    }
  ];
}
