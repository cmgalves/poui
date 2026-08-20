import {
  Component,
  inject,
  signal,
  computed,
  ChangeDetectionStrategy,
  ChangeDetectorRef,
  effect,
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import {
  PoButtonModule,
  PoContainerModule,
  PoDividerModule,
  PoFieldModule,
  PoInfoModule,
  PoLoadingModule,
  PoNotificationService,
  PoPageModule,
  PoTagModule,
  PoWidgetModule,
  PoTableModule,
  PoTableColumn,
} from '@po-ui/ng-components';
import { Product, ProductService } from '../services/product.service';

@Component({
  selector: 'app-produto',
  imports: [
    CommonModule,
    FormsModule,
    PoPageModule,
    PoButtonModule,
    PoFieldModule,
    PoTagModule,
    PoWidgetModule,
    PoContainerModule,
    PoLoadingModule,
    PoDividerModule,
    PoInfoModule,
    PoTableModule,
  ],
  templateUrl: './produto.component.html',
  styleUrls: ['./produto.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class ProdutoComponent {
  // Services
  private readonly productService = inject(ProductService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly cdr = inject(ChangeDetectorRef);

  constructor() {
    effect(() => {
      // Reacts to changes in asynchronous service signals
      this.products();
      this.loading();
      this.error();
      this.apiOnline();

      // Explicitly marks for check to ensure initial load works smoothly under OnPush
      this.cdr.markForCheck();
    });
  }

  // Table Columns Definition
  columns: PoTableColumn[] = [
    { property: 'filial', label: 'Filial', width: '100px', type: 'string' },
    { property: 'codigo', label: 'Código', width: '120px', type: 'string' },
    { property: 'descricao', label: 'Descrição do Produto', width: '600px', type: 'string' },
    { property: 'tipo', label: 'Tipo', width: '100px', type: 'string' },
    {
      property: 'custoFabrica',
      label: 'Custo Fábrica',
      width: '140px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'custoComercial',
      label: 'Custo Comercial',
      width: '140px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'custoAtual',
      label: 'Custo Atual',
      width: '140px',
      type: 'number',
      format: '1.2-2',
    },
    { property: 'estrutura', label: 'Estrutura', type: 'number', width: '110px' },
    { property: 'bloqueado', label: 'Bloqueado', width: '110px', type: 'string' },
  ];

  // Expose signals from service
  readonly products = this.productService.productsSignal;
  readonly loading = this.productService.loadingSignal;
  readonly error = this.productService.errorSignal;
  readonly apiOnline = this.productService.apiOnlineSignal;

  // Local state signals for filters and sorting
  readonly searchTerm = signal<string>('');
  readonly categoryFilter = signal<string>('PA');
  readonly filialFilter = signal<string>('01');
  readonly statusFilter = signal<string>('NAO');
  readonly sortColumn = signal<string>('');
  readonly sortType = signal<'ascending' | 'descending' | null>(null);

  // Pagination state to optimize rendering of large lists (e.g. 30,000+ items)
  readonly currentPage = signal<number>(1);
  readonly itemsPerPage = signal<number>(15);

  // Dynamic Category Options derived from the product list in real-time (B1_TIPO)
  readonly categories = computed(() => {
    const rawProducts = this.products();
    const uniqueTypes = [...new Set(rawProducts.map((p) => p.tipo).filter(Boolean))];
    return [
      { value: 'TODOS', label: 'Todos' },
      ...uniqueTypes.sort().map((t) => ({ value: t, label: t })),
    ];
  });

  // Options for Status Filter
  readonly statusOptions = [
    { value: 'TODOS', label: 'Todos' },
    { value: 'SIM', label: 'SIM' },
    { value: 'NAO', label: 'NAO' },
  ];

  // Dynamic Filial Options derived from the product list in real-time
  readonly filialOptions = computed(() => {
    const rawProducts = this.products();
    const uniqueFiliais = [...new Set(rawProducts.map((p) => p.filial).filter(Boolean))];
    return [
      { value: 'TODAS', label: 'Todas' },
      ...uniqueFiliais.sort().map((f) => ({ value: f, label: f })),
    ];
  });

  // Computed signals for filtered & sorted products
  readonly filteredProducts = computed(() => {
    const rawProducts = this.products();
    const query = this.searchTerm().toLowerCase().trim();
    const category = this.categoryFilter();
    const filial = this.filialFilter();
    const status = this.statusFilter();
    const sortBy = this.sortColumn();
    const sortDir = this.sortType();

    let result = [...rawProducts];

    // Filter by search query (Code or Description)
    if (query) {
      result = result.filter(
        (p) =>
          (p.descricao || '').toLowerCase().includes(query) ||
          (p.codigo || '').toLowerCase().includes(query),
      );
    }

    // Filter by category (which is B1_TIPO / tipo)
    if (category && category !== 'TODOS') {
      result = result.filter((p) => (p.tipo || '') === category);
    }

    // Filter by filial
    if (filial && filial !== 'TODAS') {
      result = result.filter((p) => (p.filial || '') === filial);
    }

    // Filter by status (bloqueado)
    if (status && status !== 'TODOS') {
      result = result.filter((p) => (p.bloqueado || '') === status);
    }

    // Dynamic sorting based on all data
    if (sortBy && sortDir) {
      result.sort((a: any, b: any) => {
        let valueA = a[sortBy];
        let valueB = b[sortBy];

        // Se for string, compara ignorando maiúsculas e minúsculas
        if (typeof valueA === 'string' && typeof valueB === 'string') {
          return sortDir === 'ascending'
            ? valueA.localeCompare(valueB)
            : valueB.localeCompare(valueA);
        }

        // Para valores numéricos ou outros
        if (valueA === undefined || valueA === null) valueA = 0;
        if (valueB === undefined || valueB === null) valueB = 0;

        if (valueA < valueB) return sortDir === 'ascending' ? -1 : 1;
        if (valueA > valueB) return sortDir === 'ascending' ? 1 : -1;
        return 0;
      });
    } else {
      // Ordenação padrão por descrição (alfabética) se nenhuma coluna for clicada
      result.sort((a, b) => (a.descricao || '').localeCompare(b.descricao || ''));
    }

    return result;
  });

  // Computed signal to yield only the paginated slice (enables extremely fast load times with massive datasets)
  readonly pagedProducts = computed(() => {
    const products = this.filteredProducts();
    const page = this.currentPage();
    const limit = this.itemsPerPage();

    const startIndex = (page - 1) * limit;
    const endIndex = startIndex + limit;

    return products.slice(startIndex, endIndex);
  });

  // Computed signal for total pages based on current filters and item limit
  readonly totalPages = computed(() => {
    const totalItems = this.filteredProducts().length;
    const limit = this.itemsPerPage();
    return Math.max(1, Math.ceil(totalItems / limit));
  });

  // Computed metrics signals for the PCP Dashboard
  readonly totalProducts = computed(() => this.products().length);
  readonly totalPA = computed(() => this.products().filter((p) => (p.tipo || '') === 'PA').length);
  readonly totalMP = computed(() => this.products().filter((p) => (p.tipo || '') === 'MP').length);
  readonly totalPI = computed(() => this.products().filter((p) => (p.tipo || '') === 'PI').length);

  // Handle Search Input Change
  onSearchChange(value: string): void {
    this.searchTerm.set(value);
    this.currentPage.set(1);
  }

  // Handle Category Filter Change
  onCategoryFilterChange(value: string | null | undefined): void {
    this.categoryFilter.set(value || 'TODOS');
    this.currentPage.set(1);
  }

  // Handle Filial Filter Change
  onFilialFilterChange(value: string | null | undefined): void {
    this.filialFilter.set(value || 'TODAS');
    this.currentPage.set(1);
  }

  // Handle Status Filter Change
  onStatusFilterChange(value: string | null | undefined): void {
    this.statusFilter.set(value || 'TODOS');
    this.currentPage.set(1);
  }

  // Handle Sorting Changes from PO UI Table
  onSortChange(event: any): void {
    if (event && event.column) {
      this.sortColumn.set(event.column.property);
      this.sortType.set(event.type);
    } else {
      this.sortColumn.set('');
      this.sortType.set(null);
    }
    this.currentPage.set(1); // Retorna à primeira página ao reordenar
  }

  // Handle Page Changes
  onPageChange(page: number): void {
    this.currentPage.set(page);
  }

  // Reload products manually
  refreshProducts(): void {
    this.productService.loadProducts();
    this.poNotification.success('Catálogo de produtos atualizado!');
  }

  // Export products catalog to Excel (CSV format for Brazilian MS Excel compatibility)
  exportToExcel(): void {
    const data = this.products();
    if (data.length === 0) {
      this.poNotification.warning('Nenhum produto disponível para exportação.');
      return;
    }

    const headers = [
      'Filial',
      'Código',
      'Descrição do Produto',
      'Tipo',
      'Custo Fábrica',
      'Custo Indústria',
      'Custo Atual',
      'Estrutura',
      'Bloqueado',
    ];

    const formatExcelNumber = (num: number): string => {
      if (num === null || num === undefined) return '0,00';
      return num.toFixed(2).replace('.', ',');
    };

    const rows = data.map((p) => {
      return [
        p.filial || '',
        p.codigo || '',
        p.descricao || '',
        p.tipo || '',
        formatExcelNumber(p.custoFabrica),
        formatExcelNumber(p.custoComercial),
        formatExcelNumber(p.custoAtual),
        p.estrutura !== undefined && p.estrutura !== null ? String(p.estrutura) : '0',
        p.bloqueado || 'NAO',
      ].join(';');
    });

    const csvContent = '\ufeff' + [headers.join(';'), ...rows].join('\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = window.URL.createObjectURL(blob);
    const link = document.createElement('a');

    link.href = url;
    link.setAttribute('download', 'catalogo_completo_produtos.csv');
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    this.poNotification.success(
      'Catálogo completo de produtos exportado com sucesso para o Excel.',
    );
  }
}
