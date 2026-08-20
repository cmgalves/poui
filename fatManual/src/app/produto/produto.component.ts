import { Component, ChangeDetectionStrategy, inject, signal, computed, OnInit } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { PoPageModule, PoTableModule, PoTableColumn, PoTableColumnSortType, PoTableColumnSort, PoFieldModule, PoButtonModule, PoNotificationService } from '@po-ui/ng-components';
import { FormsModule } from '@angular/forms';
import { resolveApiUrl } from '../b_config/configGeral';

interface Produto {
  B1_COD: string;
  B1_DESC: string;
  B1_XFATAUT: string;
  B1_TIPO: string;
  B1_UM: string;
  B1_GRUPO: string;
  B1_MSBLQL: string;
  fatAutoDisplay?: string;
  statusDisplay?: string;
  FAT_AUTO_URL?: string;
}

interface ProdutoMockResponse {
  success: boolean;
  count: number;
  data: Produto[];
}

@Component({
  selector: 'app-produto',
  imports: [PoPageModule, PoTableModule, PoFieldModule, PoButtonModule, FormsModule],
  templateUrl: './produto.component.html',
  styleUrls: ['./produto.component.css'],

  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class ProdutoComponent implements OnInit {
  private http = inject(HttpClient);
  private poNotification = inject(PoNotificationService);

  public items = signal<Array<Produto>>([]);
  public searchTerm = signal<string>('');
  
  public currentPage = signal<number>(1);
  public itemsPerPage = 15;

  public sortColumn = signal<string>('');
  public sortType = signal<PoTableColumnSortType | null>(null);

  public filteredItems = computed(() => {
    const term = this.searchTerm().toLowerCase();
    if (!term) return this.items();
    return this.items().filter(item => 
      item.B1_DESC.toLowerCase().includes(term) || 
      item.B1_COD.toLowerCase().includes(term)
    );
  });

  public sortedItems = computed(() => {
    const items = [...this.filteredItems()];
    const column = this.sortColumn();
    const type = this.sortType();

    if (!column || type === null) {
      return items;
    }

    return items.sort((a, b) => {
      const valA = (a as any)[column] ?? '';
      const valB = (b as any)[column] ?? '';

      let comparison = 0;
      if (typeof valA === 'string' && typeof valB === 'string') {
        comparison = valA.localeCompare(valB, undefined, { numeric: true, sensitivity: 'base' });
      } else {
        comparison = valA < valB ? -1 : valA > valB ? 1 : 0;
      }

      return type === PoTableColumnSortType.Ascending ? comparison : -comparison;
    });
  });

  public totalItems = computed(() => this.filteredItems().length);

  public totalPages = computed(() => Math.ceil(this.totalItems() / this.itemsPerPage));

  public paginatedItems = computed(() => {
    const startIndex = (this.currentPage() - 1) * this.itemsPerPage;
    const endIndex = startIndex + this.itemsPerPage;
    return this.sortedItems().slice(startIndex, endIndex);
  });

  public hasPreviousPage = computed(() => this.currentPage() > 1);
  public hasNextPage = computed(() => this.currentPage() < this.totalPages());

  public displayRange = computed(() => {
    const total = this.totalItems();
    if (total === 0) return 'Nenhum produto encontrado';
    const start = (this.currentPage() - 1) * this.itemsPerPage + 1;
    const end = Math.min(this.currentPage() * this.itemsPerPage, total);
    return `Exibindo ${start} - ${end} de ${total} produtos`;
  });

  public columns = signal<Array<PoTableColumn>>([
    { property: 'B1_COD', label: 'Código' },
    { property: 'B1_DESC', label: 'Descrição' },
    { property: 'fatAutoDisplay', label: 'Fat Auto', type: 'link', link: 'FAT_AUTO_URL', action: this.toggleFatAuto.bind(this) },
    { property: 'B1_TIPO', label: 'Tipo' },
    { property: 'B1_UM', label: 'UM' },
    { property: 'B1_GRUPO', label: 'Grupo' },
    { property: 'statusDisplay', label: 'Status' }
  ]);

  public onSort(event: PoTableColumnSort): void {
    if (event && event.column && event.column.property) {
      this.sortColumn.set(event.column.property);
      this.sortType.set(event.type ?? null);
    } else {
      this.sortColumn.set('');
      this.sortType.set(null);
    }
    this.currentPage.set(1);
  }

  public changeSearch(term: string): void {
    this.searchTerm.set(term);
    this.currentPage.set(1);
  }

  public nextPage(): void {
    if (this.hasNextPage()) {
      this.currentPage.update(page => page + 1);
    }
  }

  public previousPage(): void {
    if (this.hasPreviousPage()) {
      this.currentPage.update(page => page - 1);
    }
  }

  public toggleFatAuto(itemParam: any, rowParam?: any): void {
    const row = rowParam || itemParam?.item || itemParam?.row || itemParam;
    if (!row || !row.B1_COD) return;

    const currentValue = row.B1_XFATAUT;
    const newValue = currentValue === '2' ? '1' : '2';
    
    // this.poNotification.information(`Atualizando produto ${row.B1_COD}...`);

    const headers = new HttpHeaders({
      'Authorization': 'Basic ' + btoa('WEB.API:api2026@#ElfaPack'),
      'Content-Type': 'application/json'
    });

    const body = {
      B1_FILIAL: '  ',
      B1_COD: row.B1_COD,
      B1_XFATAUT: newValue
    };

    const url = resolveApiUrl('DPAPIR14/fatmanual/atualizaFaturamento');
    console.log('Enviando requisição para:', url, 'com body:', body);
    this.http.put(url, body, {
      headers
    }).subscribe({
      next: (response: any) => {
        this.items.update(currentItems => {
          return currentItems.map(item => {
            if (item.B1_COD === row.B1_COD) {
              return {
                ...item,
                B1_XFATAUT: newValue,
                fatAutoDisplay: newValue === '2' ? 'Não' : 'Sim',
                FAT_AUTO_URL: newValue === '2' ? "javascript:void('fatauto_nao')" : "javascript:void('fatauto_sim')"
              };
            }
            return item;
          });
        });
        
        this.poNotification.success(`Produto ${row.B1_COD} atualizado com sucesso!`);
      },
      error: (error) => {
        console.error('Erro ao atualizar faturamento automático:', error);
        this.poNotification.error(`Falha ao atualizar o produto ${row.B1_COD}. Tente novamente.`);
      }
    });
  }

  ngOnInit(): void {
    const headers = new HttpHeaders({
      'Authorization': 'Basic ' + btoa('WEB.API:api2026@#ElfaPack')
    });

    const url = resolveApiUrl('DPAPIR14/fatmanual/listarProdutos');
    console.log('Enviando requisição para:', url, 'com body:');
    this.http.get(url, {
      headers,
      responseType: 'arraybuffer'
    }).subscribe({
      next: (arrayBuffer: ArrayBuffer) => {
        try {
          // Decodifica a resposta usando a codificação Windows-1252 / ISO-8859-1 (Latin1)
          // para preservar corretamente os caracteres especiais da API do Protheus
          const decoder = new TextDecoder('windows-1252');
          const responseText = decoder.decode(arrayBuffer);

          const sanitizedText = responseText.replace(/[\x00-\x1F]+/g, ' ');
          const response = JSON.parse(sanitizedText) as ProdutoMockResponse;

          const mappedData = response.data.map(item => ({
            ...item,
            fatAutoDisplay: item.B1_XFATAUT === '2' ? 'Não' : 'Sim',
            statusDisplay: item.B1_MSBLQL === '1' ? 'Bloqueado' : 'Ativo',
            FAT_AUTO_URL: item.B1_XFATAUT === '2' ? "javascript:void('fatauto_nao')" : "javascript:void('fatauto_sim')"
          }));
          this.items.set(mappedData);
        } catch (parseError) {
          console.error('Erro ao analisar o JSON dos produtos:', parseError);
        }
      },
      error: (httpError) => {
        console.error('Erro na requisição HTTP de produtos:', httpError);
      }
    });
  }
}