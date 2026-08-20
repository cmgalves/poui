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
import { FormBuilder, FormGroup, ReactiveFormsModule, FormsModule } from '@angular/forms';
import { forkJoin } from 'rxjs';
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
  PoDialogService,
} from '@po-ui/ng-components';
import { ApontamentoOpsService, ApontamentoItem, ApontamentoFiltros } from '../services/apontamento-ops.service';

@Component({
  selector: 'app-apontamento-ops',
  imports: [
    CommonModule,
    ReactiveFormsModule,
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
  templateUrl: './apontamento-ops.component.html',
  styleUrls: ['./apontamento-ops.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class ApontamentoOpsComponent implements OnInit {
  private readonly apontamentosService = inject(ApontamentoOpsService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly poDialog = inject(PoDialogService);
  private readonly fb = inject(FormBuilder);
  private readonly cdr = inject(ChangeDetectorRef);

  // Formulário de filtros reativo
  readonly filterForm: FormGroup;

  // Signals expostos do serviço de dados
  readonly items = this.apontamentosService.itemsSignal;
  readonly loading = this.apontamentosService.loadingSignal;
  readonly error = this.apontamentosService.errorSignal;
  readonly apiOnline = this.apontamentosService.apiOnlineSignal;

  // Paginação e busca locais baseadas em Signals
  readonly currentPage = signal<number>(1);
  readonly itemsPerPage = signal<number>(10);
  readonly searchTerm = signal<string>('');
  readonly selectedStatus = signal<string>('TODOS');
  readonly sortColumn = signal<string>('');
  readonly sortType = signal<'ascending' | 'descending' | null>(null);

  // Seleção e Processamento
  readonly selectedItems = signal<ApontamentoItem[]>([]);
  readonly processing = signal<boolean>(false);

  readonly statusOptions = [
    { label: 'Todas as Situações', value: 'TODOS' },
    { label: 'Pendente Apontamento', value: 'Pendente Apontamento' },
    { label: 'Necessita Estorno', value: 'Necessita Estorno' },
    { label: 'OK / Integrado', value: 'OK / Integrado' },
  ];

  // Definição das colunas da tabela PO UI
  readonly columns: PoTableColumn[] = [
    {
      property: 'statusLabel',
      label: 'Situação',
      type: 'label',
      labels: [
        { value: 'Pendente Apontamento', color: 'color-03', label: 'Pendente Apontamento' },
        { value: 'Necessita Estorno', color: 'color-07', label: 'Necessita Estorno' },
        { value: 'OK / Integrado', color: 'color-11', label: 'OK / Integrado' },
      ],
    },
    { property: 'op', label: 'Ordem de Produção', type: 'string' },
    { property: 'diaop', label: 'Dia da OP', type: 'date', format: 'dd/MM/yyyy' },
    { property: 'produto', label: 'Produto', type: 'string' },
    { property: 'armazem', label: 'Armazém', type: 'string' },
    { property: 'qtde', label: 'Qtd. Planejada (OP)', type: 'number', format: '1.0-0' },
    { property: 'feitas', label: 'Qtd. Produzida (PCF)', type: 'number', format: '1.0-0' },
    { property: 'apontado', label: 'Qtd. Apontada (Protheus)', type: 'number', format: '1.0-0' },
    { property: 'apontar', label: 'Diferença a Apontar', type: 'number', format: '1.0-0' },
    { property: 'estornar', label: 'Qtd. a Estornar', type: 'number', format: '1.0-0' },
    { property: 'refugo', label: 'Qtd. Refugada', type: 'number', format: '1.0-0' },
  ];

  // Controle de colapso de filtros
  readonly isFiltersExpanded = signal<boolean>(true);

  // Computado com filtros de busca rápida e filtros por status aplicados localmente
  readonly itemsFiltrados = computed(() => {
    const query = this.searchTerm().toLowerCase().trim();
    const allItems = this.items();
    const sortBy = this.sortColumn();
    const sortDir = this.sortType();

    let result = allItems.map((item) => {
      const statusLabel =
        item.estornar > 0
          ? 'Necessita Estorno'
          : item.apontar > 0
            ? 'Pendente Apontamento'
            : 'OK / Integrado';

      return {
        ...item,
        statusLabel,
      };
    });

    // Filtro por termo de busca
    if (query) {
      result = result.filter(
        (m) =>
          m.op.toLowerCase().includes(query) ||
          m.diaop.toLowerCase().includes(query) ||
          m.produto.toLowerCase().includes(query) ||
          m.armazem.toLowerCase().includes(query),
      );
    }

    // Filtro por situação no combo
    const statusFilter = this.selectedStatus();
    if (statusFilter && statusFilter !== 'TODOS') {
      result = result.filter((m) => m.statusLabel === statusFilter);
    }

    // Ordenação dinâmica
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

  // Dados paginados
  readonly pagedItems = computed(() => {
    const data = this.itemsFiltrados();
    const page = this.currentPage();
    const limit = this.itemsPerPage();
    const startIndex = (page - 1) * limit;
    return data.slice(startIndex, startIndex + limit);
  });

  readonly totalPages = computed(() => {
    const total = this.itemsFiltrados().length;
    return Math.max(1, Math.ceil(total / this.itemsPerPage()));
  });

  readonly totalItems = computed(() => this.itemsFiltrados().length);

  // KPIs dinâmicos baseados nas linhas filtradas
  readonly totalRegistros = computed(() => this.itemsFiltrados().length);

  readonly totalApontado = computed(() => {
    return this.itemsFiltrados().reduce((acc, curr) => acc + curr.apontado, 0);
  });

  readonly totalApontar = computed(() => {
    return this.itemsFiltrados().reduce((acc, curr) => acc + curr.apontar, 0);
  });

  readonly totalEstornar = computed(() => {
    return this.itemsFiltrados().reduce((acc, curr) => acc + curr.estornar, 0);
  });

  constructor() {
    // Inicialização do Formulário Reativo
    this.filterForm = this.fb.group({
      xcDiaFecha: [''],
      xcProd: [''],
    });

    // Efeitos colaterais
    effect(() => {
      this.itemsFiltrados();
      this.pagedItems();
      this.currentPage();
      this.loading();

      const currentErr = this.error();
      if (currentErr) {
        this.poNotification.warning(currentErr);
      }

      this.cdr.markForCheck();
    });
  }

  ngOnInit(): void {
    // Pequeno atraso para garantir a renderização da estrutura da página e exibição do spinner de carregamento na abertura
    setTimeout(() => {
      this.onApplyFilters();
    }, 150);
  }

  onPageChange(page: number): void {
    this.currentPage.set(page);
  }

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

  onSearchChange(value: string): void {
    this.searchTerm.set(value ?? '');
    this.currentPage.set(1);
  }

  onStatusChange(value: any): void {
    this.selectedStatus.set(value || 'TODOS');
    this.currentPage.set(1);
  }

  onApplyFilters(): void {
    this.selectedItems.set([]); // Limpa a seleção anterior ao trocar os filtros
    this.currentPage.set(1);
    const rawValues = this.filterForm.value;

    const apiFilters: ApontamentoFiltros = {
      xcDiaFecha: rawValues.xcDiaFecha ? String(rawValues.xcDiaFecha) : '',
      xcProd: rawValues.xcProd ? String(rawValues.xcProd) : '',
    };

    this.apontamentosService.loadApontamentos(apiFilters);
  }

  // Manipulação de eventos de seleção do po-table
  onRowSelect(row: any): void {
    this.selectedItems.update((list) => {
      if (!list.some((item) => item.op === row.op)) {
        return [...list, row];
      }
      return list;
    });
  }

  onRowUnselect(row: any): void {
    this.selectedItems.update((list) => list.filter((item) => item.op !== row.op));
  }

  onAllSelect(rows: any[]): void {
    this.selectedItems.set([...rows]);
  }

  onAllUnselect(): void {
    this.selectedItems.set([]);
  }

  /**
   * Executa o processamento do apontamento em lote para os registros selecionados.
   */
  onProcessApontamento(): void {
    const selected = this.selectedItems();
    if (selected.length === 0) return;

    this.poDialog.confirm({
      title: 'Processar Apontamento',
      message: `Tem certeza que deseja processar a produção de ${selected.length} OP(s) selecionada(s)? Esta ação efetuará o apontamento correspondente no Protheus.`,
      confirm: () => {
        this.processing.set(true);
        this.apontamentosService.loadingSignal.set(true);

        const requests = selected.map((item) => this.apontamentosService.apontarItem(item));

        forkJoin(requests).subscribe({
          next: (results) => {
            this.poNotification.success(`Apontamento de ${selected.length} OP(s) processado com sucesso!`);
            this.selectedItems.set([]);
            this.processing.set(false);
            this.onApplyFilters(); // Recarrega os dados e desativa o loading automaticamente
          },
          error: (err) => {
            console.error('Erro ao processar apontamento em lote', err);
            this.poNotification.error('Ocorreu um erro ao processar um ou mais apontamentos.');
            this.processing.set(false);
            this.apontamentosService.loadingSignal.set(false);
          },
        });
      },
    });
  }

  onExportExcel(): void {
    const data = this.itemsFiltrados();
    if (data.length === 0) {
      this.poNotification.warning('Nenhum dado disponível para exportação.');
      return;
    }

    const headers = [
      'Situação',
      'OP',
      'Dia da OP',
      'Produto',
      'Armazém',
      'Qtd. Planejada',
      'Qtd. Produzida (PCF)',
      'Qtd. Apontada (Protheus)',
      'Diferença a Apontar',
      'Qtd. a Estornar',
      'Qtd. Refugada',
    ];

    const formatNumber = (num: number): string => {
      if (num === null || num === undefined) return '0';
      return num.toString();
    };

    const rows = data.map((m) => {
      return [
        m.statusLabel,
        m.op,
        m.diaop,
        m.produto,
        m.armazem,
        formatNumber(m.qtde),
        formatNumber(m.feitas),
        formatNumber(m.apontado),
        formatNumber(m.apontar),
        formatNumber(m.estornar),
        formatNumber(m.refugo),
      ].join(';');
    });

    const csvContent = '\ufeff' + [headers.join(';'), ...rows].join('\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = window.URL.createObjectURL(blob);
    const link = document.createElement('a');

    link.href = url;
    link.setAttribute('download', `apontamentos_ordens_producao.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    this.poNotification.success('Apontamentos de OPs exportados com sucesso para o Excel.');
  }

  toggleFilters(): void {
    this.isFiltersExpanded.update((val) => !val);
  }
}
