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
import { FormBuilder, FormGroup, ReactiveFormsModule, FormsModule, Validators } from '@angular/forms';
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
import { SaldosIniciaisService } from '../services/saldos-iniciais.service';
import { FechamentoService } from '../services/fechamento.service';

@Component({
  selector: 'app-saldos-iniciais',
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
  templateUrl: './saldos-iniciais.component.html',
  styleUrls: ['./saldos-iniciais.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class SaldosIniciaisComponent implements OnInit {
  private readonly saldosService = inject(SaldosIniciaisService);
  private readonly fechamentoService = inject(FechamentoService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly fb = inject(FormBuilder);
  private readonly cdr = inject(ChangeDetectorRef);

  // Formulário de filtros reativo
  readonly filterForm: FormGroup;

  // Signals expostos dos serviços
  readonly saldos = this.saldosService.saldosSignal;
  readonly loading = this.saldosService.loadingSignal;
  readonly error = this.saldosService.errorSignal;
  readonly apiOnline = this.saldosService.apiOnlineSignal;

  // Paginação, ordenação e filtros rápidos
  readonly currentPage = signal<number>(1);
  readonly itemsPerPage = signal<number>(10);
  readonly searchTerm = signal<string>('');
  readonly selectedTipo = signal<string>('TODOS');
  readonly selectedUm = signal<string>('TODOS');
  readonly sortColumn = signal<string>('');
  readonly sortType = signal<'ascending' | 'descending' | null>(null);

  // Opções para combo de filiais
  readonly filialOptions = [
    { value: '01', label: '01 - Matriz' },
    { value: '02', label: '02 - Filial SP' },
  ];

  // Opções de Tipo e U.M. extraídas dinamicamente dos dados da API
  readonly tipoOptions = computed(() => {
    const uniqueTipos = new Set(this.saldos().map((s) => s.tipo).filter(Boolean));
    const options = Array.from(uniqueTipos).map((t) => ({ label: t, value: t }));
    return [{ label: 'Todos os Tipos', value: 'TODOS' }, ...options];
  });

  readonly umOptions = computed(() => {
    const uniqueUms = new Set(this.saldos().map((s) => s.um).filter(Boolean));
    const options = Array.from(uniqueUms).map((u) => ({ label: u, value: u }));
    return [{ label: 'Todas as U.M.', value: 'TODOS' }, ...options];
  });

  // Colunas da tabela (largura flexível)
  readonly columns: PoTableColumn[] = [
    { property: 'filial', label: 'Filial', type: 'string' },
    { property: 'produto', label: 'Produto', type: 'string' },
    { property: 'descricao', label: 'Descrição', type: 'string' },
    { property: 'tipo', label: 'Tipo', type: 'string' },
    { property: 'um', label: 'U.M.', type: 'string' },
    { property: 'quantidade', label: 'Quantidade Inicial', type: 'number', format: '1.2-2' },
    { property: 'valor', label: 'Valor Inicial', type: 'number', format: '1.2-2' },
    { property: 'custoMedio', label: 'Custo Médio', type: 'number', format: '1.2-2' },
  ];

  // Controle de colapso de filtros
  readonly isFiltersExpanded = signal<boolean>(true);

  // Computed signal que filtra os saldos baseados no termo de busca, tipo, um e ordenação
  readonly saldosFiltrados = computed(() => {
    const query = this.searchTerm().toLowerCase().trim();
    const allSaldos = this.saldos();
    const sortBy = this.sortColumn();
    const sortDir = this.sortType();
    const filterTipo = this.selectedTipo();
    const filterUm = this.selectedUm();

    let result = [...allSaldos];

    // Filtragem por termo de busca rápida (produto ou descrição)
    if (query) {
      result = result.filter((item) => {
        return (
          item.produto.toLowerCase().includes(query) ||
          item.descricao.toLowerCase().includes(query)
        );
      });
    }

    // Filtragem por Tipo
    if (filterTipo && filterTipo !== 'TODOS') {
      result = result.filter((item) => item.tipo === filterTipo);
    }

    // Filtragem por Unidade de Medida (U.M.)
    if (filterUm && filterUm !== 'TODOS') {
      result = result.filter((item) => item.um === filterUm);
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

  // Dados da página atual
  readonly pagedItems = computed(() => {
    const data = this.saldosFiltrados();
    const page = this.currentPage();
    const limit = this.itemsPerPage();
    const startIndex = (page - 1) * limit;
    return data.slice(startIndex, startIndex + limit);
  });

  readonly totalPages = computed(() => {
    const total = this.saldosFiltrados().length;
    return Math.max(1, Math.ceil(total / this.itemsPerPage()));
  });

  readonly totalItems = computed(() => this.saldosFiltrados().length);

  // KPIs dinâmicos para a tela
  readonly totalRegistros = computed(() => this.saldosFiltrados().length);

  readonly totalQuantidade = computed(() => {
    return this.saldosFiltrados().reduce((acc, curr) => acc + curr.quantidade, 0);
  });

  readonly totalValor = computed(() => {
    return this.saldosFiltrados().reduce((acc, curr) => acc + curr.valor, 0);
  });

  constructor() {
    // Inicialização do Formulário de Filtro Reativo
    this.filterForm = this.fb.group({
      xcFilial: ['01', Validators.required],
      xcData: ['', Validators.required],
    });

    // Escuta mudança de filial para buscar a data de fechamento correspondente
    this.filterForm.get('xcFilial')?.valueChanges.subscribe((filial) => {
      this.atualizarFiltrosPorFilial(filial, false);
    });

    // Efeitos reativos
    effect(() => {
      this.saldosFiltrados();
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
    // Inicialização sugerindo o primeiro filtro usando filial '01'
    this.atualizarFiltrosPorFilial('01', true);
  }

  /**
   * Obtém a data de fechamento da filial selecionada, calcula a data de fim do mês seguinte,
   * atualiza o formulário e executa a busca caso solicitado.
   */
  atualizarFiltrosPorFilial(filial: string, dispararBusca: boolean): void {
    this.fechamentoService.buscarDataFechamento(filial).subscribe((dataFechamento) => {
      // dataFechamento é retornado em formato YYYY-MM-DD
      const dataFimMesSeguinte = this.fechamentoService.calcularDataFimMesSeguinte(dataFechamento);

      this.filterForm.patchValue({
        xcData: dataFimMesSeguinte,
      });

      if (dispararBusca) {
        this.onApplyFilters();
      }
      this.cdr.markForCheck();
    });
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

  onTipoChange(value: any): void {
    this.selectedTipo.set(value || 'TODOS');
    this.currentPage.set(1);
  }

  onUmChange(value: any): void {
    this.selectedUm.set(value || 'TODOS');
    this.currentPage.set(1);
  }

  onApplyFilters(): void {
    if (this.filterForm.invalid) {
      this.poNotification.error('Preencha todos os campos obrigatórios dos filtros.');
      return;
    }

    this.currentPage.set(1);
    const formValues = this.filterForm.value;
    this.saldosService.loadSaldosIniciais(formValues.xcData, formValues.xcFilial);
  }

  onExportExcel(): void {
    const data = this.saldos();
    if (data.length === 0) {
      this.poNotification.warning('Nenhum dado disponível para exportação.');
      return;
    }

    const headers = [
      'Filial',
      'Produto',
      'Descrição',
      'Tipo',
      'U.M.',
      'Quantidade Inicial',
      'Valor Inicial',
      'Custo Médio',
    ];

    const formatDecimal = (num: number): string => {
      if (num === null || num === undefined) return '0,00';
      return num.toFixed(2).replace('.', ',');
    };

    const rows = data.map((m) => {
      return [
        m.filial,
        m.produto,
        m.descricao,
        m.tipo,
        m.um,
        formatDecimal(m.quantidade),
        formatDecimal(m.valor),
        formatDecimal(m.custoMedio),
      ].join(';');
    });

    const csvContent = '\ufeff' + [headers.join(';'), ...rows].join('\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = window.URL.createObjectURL(blob);
    const link = document.createElement('a');

    const formValues = this.filterForm.value;
    const dateSuffix = formValues.xcData ? formValues.xcData.replace(/-/g, '') : 'export';

    link.href = url;
    link.setAttribute('download', `saldos_iniciais_${dateSuffix}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    this.poNotification.success('Relatório de saldos iniciais exportado com sucesso para o Excel.');
  }

  toggleFilters(): void {
    this.isFiltersExpanded.update((val) => !val);
  }
}
