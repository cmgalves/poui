import {
  Component,
  inject,
  signal,
  computed,
  ChangeDetectionStrategy,
  ChangeDetectorRef,
  effect,
  OnInit,
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import {
  PoButtonModule,
  PoContainerModule,
  PoDividerModule,
  PoFieldModule,
  PoLoadingModule,
  PoNotificationService,
  PoPageModule,
  PoTableModule,
  PoTableColumn,
  PoTagModule,
  PoWidgetModule,
} from '@po-ui/ng-components';
import {
  CustoMateriaPrimaService,
  CustoMateriaPrimaItem,
} from '../services/custo-materia-prima.service';

@Component({
  selector: 'app-custo-materia-prima',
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
    PoTableModule,
  ],
  templateUrl: './custo-materia-prima.component.html',
  styleUrls: ['./custo-materia-prima.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class CustoMateriaPrimaComponent implements OnInit {
  private readonly custoService = inject(CustoMateriaPrimaService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly cdr = inject(ChangeDetectorRef);

  // Signals expostos do serviço de dados
  readonly dados = this.custoService.dadosSignal;
  readonly loading = this.custoService.loadingSignal;
  readonly error = this.custoService.errorSignal;
  readonly apiOnline = this.custoService.apiOnlineSignal;

  // Paginação e Busca baseadas em Signals
  readonly currentPage = signal<number>(1);
  readonly itemsPerPage = signal<number>(10);
  readonly searchTerm = signal<string>('');
  readonly sortColumn = signal<string>('');
  readonly sortType = signal<'ascending' | 'descending' | null>(null);
  readonly selectedCustoFilter = signal<string>('TODOS');

  // Definição das colunas da Tabela no PO UI
  readonly columns: PoTableColumn[] = [
    {
      property: 'ajustar',
      label: 'Ajustar',
      type: 'icon',
      icons: [
        {
          value: 'Ajustar',
          icon: 'an an-wrench',
          tooltip: 'Ajustar Custo Médio',
          action: this.onEfetuarAjuste.bind(this),
          disabled: this.isAjusteDisabled.bind(this),
        },
      ],
    },
    { property: 'codProd', label: 'Código', type: 'string' },
    { property: 'nomeProd', label: 'Descrição', type: 'string' },
    { property: 'armazem', label: 'Armazém', type: 'string' },
    {
      property: 'custoInicial',
      label: 'Custo Fechamento',
      type: 'number',
      format: '1.4-4',
    },
    {
      property: 'custoCompra',
      label: 'Custo Compra',
      type: 'number',
      format: '1.4-4',
    },
    {
      property: 'variacao',
      label: 'Variação',
      type: 'number',
      format: '1.3-3',
    },
    {
      property: 'qtd',
      label: 'Quantidade',
      type: 'number',
      format: '1.2-2',
    },
    { property: 'nota', label: 'Nota', type: 'string' },
    { property: 'serie', label: 'Série', type: 'string' },
    { property: 'entrada', label: 'Dt. Entrada', type: 'date', format: 'dd/MM/yyyy' },
  ];

  // Opções para o filtro de comparação de custos
  readonly custoFilterOptions = [
    { label: 'Todos', value: 'TODOS' },
    { label: 'Custo Fechamento Menor', value: 'MENOR' },
    { label: 'Custo Fechamento Maior', value: 'MAIOR' },
  ];

  // Computed signal que filtra produtos com base no termo de pesquisa e ordenação
  readonly dadosFiltrados = computed(() => {
    const query = this.searchTerm().toLowerCase().trim();
    const items = this.dados();
    const sortBy = this.sortColumn();
    const sortDir = this.sortType();
    const filterCusto = this.selectedCustoFilter();

    let result = items.map((item) => ({ ...item, ajustar: 'Ajustar' }));

    if (query) {
      result = result.filter(
        (item) =>
          item.codProd.toLowerCase().includes(query) ||
          item.nomeProd.toLowerCase().includes(query) ||
          item.nota.toLowerCase().includes(query),
      );
    }

    // Filtragem por variação de custo
    if (filterCusto === 'MENOR') {
      result = result.filter(
        (item) => item.custoInicial * 1.02 < item.custoCompra,
      );
    } else if (filterCusto === 'MAIOR') {
      result = result.filter(
        (item) => item.custoInicial * 0.98 > item.custoCompra,
      );
    }

    // Ordenação Dinâmica
    if (sortBy && sortDir) {
      result.sort((a: any, b: any) => {
        let valueA = a[sortBy];
        let valueB = b[sortBy];

        if (typeof valueA === 'string' && typeof valueB === 'string') {
          return sortDir === 'ascending'
            ? valueA.localeCompare(valueB)
            : valueB.localeCompare(valueA);
        }

        if (valueA === undefined || valueA === null) valueA = 0;
        if (valueB === undefined || valueB === null) valueB = 0;

        if (valueA < valueB) return sortDir === 'ascending' ? -1 : 1;
        if (valueA > valueB) return sortDir === 'ascending' ? 1 : -1;
        return 0;
      });
    }

    return result;
  });

  // Dados paginados obtidos do filtro
  readonly pagedItems = computed(() => {
    const data = this.dadosFiltrados();
    const page = this.currentPage();
    const limit = this.itemsPerPage();
    const startIndex = (page - 1) * limit;
    return data.slice(startIndex, startIndex + limit);
  });

  readonly totalPages = computed(() => {
    const total = this.dadosFiltrados().length;
    return Math.max(1, Math.ceil(total / this.itemsPerPage()));
  });

  readonly totalItems = computed(() => this.dadosFiltrados().length);

  // KPIs dinâmicos baseados nas linhas filtradas
  readonly totalRegistros = computed(() => this.dadosFiltrados().length);

  readonly totalQuantidade = computed(() =>
    this.dadosFiltrados().reduce((acc, current) => acc + current.qtd, 0),
  );

  readonly variacaoMedia = computed(() => {
    const items = this.dadosFiltrados();
    if (items.length === 0) return 0;
    const totalVariacao = items.reduce((acc, current) => acc + current.variacao, 0);
    return totalVariacao / items.length;
  });

  constructor() {
    // Reações aos signals de estado
    effect(() => {
      this.dadosFiltrados();
      this.pagedItems();
      this.currentPage();
      this.itemsPerPage();
      this.searchTerm();
      this.selectedCustoFilter();
      this.loading();
      this.error();
      this.apiOnline();

      const currentErr = this.error();
      if (currentErr) {
        this.poNotification.warning(currentErr);
      }

      this.cdr.markForCheck();
    });
  }

  ngOnInit(): void {
    // Executa a busca inicial ao entrar na tela
    this.custoService.buscarComparativo();
  }

  /**
   * Navega para uma página específica
   */
  onPageChange(page: number): void {
    this.currentPage.set(page);
  }

  /**
   * Trata a alteração de ordenação da tabela
   */
  onSortChange(event: any): void {
    if (event && event.column) {
      this.sortColumn.set(event.column.property);
      this.sortType.set(event.type);
    } else {
      this.sortColumn.set('');
      this.sortType.set(null);
    }
    this.currentPage.set(1);
  }

  /**
   * Trata a alteração do termo de pesquisa rápida de produtos/notas
   */
  onSearchChange(value: string): void {
    this.searchTerm.set(value ?? '');
    this.currentPage.set(1);
  }

  /**
   * Trata a alteração do filtro comparativo de custos
   */
  onCustoFilterChange(value: any): void {
    this.selectedCustoFilter.set(value || 'TODOS');
    this.currentPage.set(1);
  }

  /**
   * Recarrega os dados do comparativo de custo
   */
  onRecarregar(): void {
    this.currentPage.set(1);
    this.custoService.buscarComparativo();
  }

  /**
   * Verifica se o ajuste deve ser desabilitado (se a diferença estiver dentro de 5%)
   */
  isAjusteDisabled(item: CustoMateriaPrimaItem): boolean {
    const custoInicial = item.custoInicial;
    const custoCompra = item.custoCompra;

    // Se os valores estiverem dentro do intervalo de 5%, desabilita (retorna true)
    const limiteInferior = custoCompra * 0.95;
    const limiteSuperior = custoCompra * 1.05;

    return custoInicial >= limiteInferior && custoInicial <= limiteSuperior;
  }

  /**
   * Executa a chamada do ajuste de custo médio para o item
   */
  onEfetuarAjuste(item: CustoMateriaPrimaItem): void {
    const xcTp = item.custoCompra > item.custoInicial ? 'E' : 'S';
    const payload = {
      xcProd: item.codProd,
      xcArm: item.armazem,
      xcTp: xcTp,
      xnCm: item.custoCompra,
    };

    this.poNotification.information(`Iniciando ajuste do produto ${item.codProd}...`);

    this.custoService.ajustarCusto(payload).subscribe({
      next: () => {
        this.poNotification.success(`Ajuste de custo médio efetuado com sucesso para o produto ${item.codProd}!`);
        this.onRecarregar();
      },
      error: (err) => {
        console.error('Erro ao efetuar ajuste de custo:', err);
        this.poNotification.error(`Falha ao efetuar ajuste para o produto ${item.codProd}.`);
      },
    });
  }

  /**
   * Exportação customizada dos movimentos para formato CSV adaptado para o Microsoft Excel brasileiro.
   */
  onExportExcel(): void {
    const data = this.dadosFiltrados();
    if (data.length === 0) {
      this.poNotification.warning('Nenhum dado disponível para exportação.');
      return;
    }

    const headers = [
      'Filial',
      'Código Produto',
      'Descrição',
      'Armazém',
      'Custo Fechamento',
      'Custo Compra',
      'Variação',
      'Quantidade',
      'Nota Fiscal',
      'Série',
      'Data Entrada',
    ];

    const formatExcelNumber = (num: number, decimals: number = 4): string => {
      if (num === null || num === undefined) return '0';
      return num.toFixed(decimals).replace('.', ',');
    };

    const formatDateExcel = (dateStr: string): string => {
      if (!dateStr || !dateStr.includes('-')) return dateStr;
      const parts = dateStr.split('-');
      return `${parts[2]}/${parts[1]}/${parts[0]}`;
    };

    const rows = data.map((item) => {
      return [
        item.filial,
        item.codProd,
        item.nomeProd,
        item.armazem,
        formatExcelNumber(item.custoInicial),
        formatExcelNumber(item.custoCompra),
        formatExcelNumber(item.variacao, 3),
        formatExcelNumber(item.qtd, 2),
        item.nota,
        item.serie,
        formatDateExcel(item.entrada),
      ].join(';');
    });

    const csvContent = '\ufeff' + [headers.join(';'), ...rows].join('\n');

    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = window.URL.createObjectURL(blob);
    const link = document.createElement('a');

    const dateSuffix = new Date().toISOString().slice(0, 10).replace(/-/g, '');

    link.href = url;
    link.setAttribute('download', `comparativo_custo_mp_${dateSuffix}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    this.poNotification.success('Relatório exportado com sucesso para o Excel.');
  }
}
