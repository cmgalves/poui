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
  SaldosMateriaPrimaService,
  SaldoMateriaPrimaItem,
  SaldoMateriaPrimaFiltros,
} from '../services/saldos-materia-prima.service';

@Component({
  selector: 'app-saldos-materia-prima',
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
  templateUrl: './saldos-materia-prima.component.html',
  styleUrls: ['./saldos-materia-prima.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class SaldosMateriaPrimaComponent implements OnInit {
  private readonly saldosService = inject(SaldosMateriaPrimaService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly fb = inject(FormBuilder);
  private readonly cdr = inject(ChangeDetectorRef);

  // Formulário de filtros reativo
  readonly filterForm: FormGroup;

  // Signals expostos do serviço de dados
  readonly dados = this.saldosService.dadosSignal;
  readonly loading = this.saldosService.loadingSignal;
  readonly error = this.saldosService.errorSignal;
  readonly apiOnline = this.saldosService.apiOnlineSignal;

  // Paginação e busca locais baseadas em Signals
  readonly currentPage = signal<number>(1);
  readonly itemsPerPage = signal<number>(10);
  readonly searchTerm = signal<string>('');
  readonly sortColumn = signal<string>('');
  readonly sortType = signal<'ascending' | 'descending' | null>(null);

  // Filtros rápidos de visualização locais
  readonly ocultarZerados = signal<boolean>(true);
  readonly apenasDivergencias = signal<boolean>(false);

  // Controle de colapso de filtros
  readonly isFiltersExpanded = signal<boolean>(true);

  // Definição das colunas da tabela PO UI
  readonly columns: PoTableColumn[] = [
    { property: 'produto', label: 'Código', type: 'string' },
    { property: 'descricao', label: 'Descrição', type: 'string' },
    { property: 'inicial', label: 'Saldo Inicial', type: 'number', format: '1.2-2' },
    { property: 'mov', label: 'Qtd. Movimento', type: 'number', format: '1.2-2' },
    { property: 'saldo', label: 'Saldo Calculado', type: 'number', format: '1.2-2' },
    { property: 'atual', label: 'Qtd. Atual (B2)', type: 'number', format: '1.2-2' },
    { property: 'difQtde', label: 'Dif. (Qtde)', type: 'number', format: '1.2-2' },
    { property: 'difPerc', label: 'Dif. (%)', type: 'number', format: '1.2-2' },
  ];

  // Computado com filtros de busca rápida, filtros rápidos e ordenação aplicados localmente
  readonly dadosFiltrados = computed(() => {
    const query = this.searchTerm().toLowerCase().trim();
    const allItems = this.dados();
    const sortBy = this.sortColumn();
    const sortDir = this.sortType();
    const hideZeros = this.ocultarZerados();
    const onlyDiffs = this.apenasDivergencias();

    let result = [...allItems];

    // Filtro para ocultar zerados
    if (hideZeros) {
      result = result.filter(
        (m) => m.inicial !== 0 || m.mov !== 0 || m.saldo !== 0 || m.atual !== 0,
      );
    }

    // Filtro para trazer apenas registros com diferença/divergência (superiores a 0,1% ou inferiores a -0,1%)
    if (onlyDiffs) {
      result = result.filter((m) => m.difPerc >= 0.1 || m.difPerc <= -0.1);
    }

    // Filtro por termo de busca rápida
    if (query) {
      result = result.filter(
        (m) =>
          m.produto.toLowerCase().includes(query) ||
          m.descricao.toLowerCase().includes(query),
      );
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

  readonly totalSaldoInicial = computed(() => {
    return this.dadosFiltrados().reduce((acc, curr) => acc + curr.inicial, 0);
  });

  readonly totalMovimento = computed(() => {
    return this.dadosFiltrados().reduce((acc, curr) => acc + curr.mov, 0);
  });

  readonly totalSaldoCalculado = computed(() => {
    return this.dadosFiltrados().reduce((acc, curr) => acc + curr.saldo, 0);
  });

  readonly totalQtdeAtual = computed(() => {
    return this.dadosFiltrados().reduce((acc, curr) => acc + curr.atual, 0);
  });

  constructor() {
    // Inicialização do Formulário Reativo
    this.filterForm = this.fb.group({
      xcProd: [''],
    });

    // Efeitos reativos
    effect(() => {
      this.dadosFiltrados();
      this.pagedItems();
      this.currentPage();
      this.loading();
      this.ocultarZerados();
      this.apenasDivergencias();

      const currentErr = this.error();
      if (currentErr) {
        this.poNotification.warning(currentErr);
      }

      this.cdr.markForCheck();
    });
  }

  ngOnInit(): void {
    // Busca inicial de dados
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

  onApplyFilters(): void {
    this.currentPage.set(1);
    const rawValues = this.filterForm.value;

    const apiFilters: SaldoMateriaPrimaFiltros = {
      xcProd: rawValues.xcProd ? String(rawValues.xcProd) : '',
    };

    this.saldosService.loadSaldos(apiFilters);
  }

  onExportExcel(): void {
    const data = this.dadosFiltrados();
    if (data.length === 0) {
      this.poNotification.warning('Nenhum dado disponível para exportação.');
      return;
    }

    const headers = [
      'Código Produto',
      'Descrição',
      'Saldo Inicial',
      'Qtd. Movimento',
      'Saldo Calculado',
      'Qtd. Atual (B2)',
      'Dif. (Qtde)',
      'Dif. (%)',
    ];

    const formatExcelNumber = (num: number): string => {
      if (num === null || num === undefined) return '0';
      return num.toFixed(2).replace('.', ',');
    };

    const rows = data.map((m) => {
      return [
        m.produto,
        m.descricao,
        formatExcelNumber(m.inicial),
        formatExcelNumber(m.mov),
        formatExcelNumber(m.saldo),
        formatExcelNumber(m.atual),
        formatExcelNumber(m.difQtde),
        formatExcelNumber(m.difPerc),
      ].join(';');
    });

    const csvContent = '\ufeff' + [headers.join(';'), ...rows].join('\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = window.URL.createObjectURL(blob);
    const link = document.createElement('a');

    link.href = url;
    link.setAttribute('download', `saldos_materia_prima_armazem_97.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    this.poNotification.success('Relatório de saldos exportado com sucesso para o Excel.');
  }

  toggleFilters(): void {
    this.isFiltersExpanded.update((val) => !val);
  }

  onOcultarZeradosChange(value: boolean): void {
    this.ocultarZerados.set(value);
    this.currentPage.set(1);
  }

  onApenasDivergenciasChange(value: boolean): void {
    this.apenasDivergencias.set(value);
    this.currentPage.set(1);
  }
}
