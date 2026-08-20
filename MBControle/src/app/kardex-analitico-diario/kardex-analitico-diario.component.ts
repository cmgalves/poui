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
import {
  FormBuilder,
  FormGroup,
  ReactiveFormsModule,
  Validators,
  FormsModule,
} from '@angular/forms';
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
  KardexAnaliticoFiltros,
  KardexAnaliticoDiarioService,
  KardexAnaliticoItem,
} from '../services/kardex-analitico-diario.service';
import { FechamentoService } from '../services/fechamento.service';

@Component({
  selector: 'app-kardex-analitico-diario',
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
  templateUrl: './kardex-analitico-diario.component.html',
  styleUrls: ['./kardex-analitico-diario.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class KardexAnaliticoDiarioComponent {
  private readonly kardexService = inject(KardexAnaliticoDiarioService);
  private readonly fechamentoService = inject(FechamentoService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly fb = inject(FormBuilder);
  private readonly cdr = inject(ChangeDetectorRef);

  // Formulário de filtros reativo
  readonly filterForm: FormGroup;

  // Signals expostos do serviço de dados
  readonly movimentos = this.kardexService.movimentosSignal;
  readonly loading = this.kardexService.loadingSignal;
  readonly error = this.kardexService.errorSignal;
  readonly apiOnline = this.kardexService.apiOnlineSignal;

  // Paginação e Busca baseadas em Signals
  readonly currentPage = signal<number>(1);
  readonly itemsPerPage = signal<number>(10);
  readonly searchTerm = signal<string>('');
  readonly sortColumn = signal<string>('');
  readonly sortType = signal<'ascending' | 'descending' | null>(null);

  // Definição das colunas de dados do Kardex no PO UI
  readonly columns: PoTableColumn[] = [
    { property: 'data', label: 'Dia', width: '130px', type: 'date', format: 'dd/MM/yyyy' },
    { property: 'armazem', label: 'Arm', width: '100px', type: 'string' },
    { property: 'documento', label: 'Doc', width: '150px', type: 'string' },
    {
      property: 'custoInicial',
      label: 'Cst Tot Ini',
      width: '160px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'custoEntradaReal',
      label: 'Cst Ent',
      width: '150px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'custoSaidaReal',
      label: 'Cst Sai',
      width: '150px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'saldoValor',
      label: 'Cst Tot Fim',
      width: '160px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'custoMedioInicial',
      label: 'Cst Méd Inicial',
      width: '160px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'custoMedioEntrada',
      label: 'Cst Méd Entrada',
      width: '170px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'custoMedioSaida',
      label: 'Cst Méd Saída',
      width: '170px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'custoMedioFinal',
      label: 'Custo Médio Final',
      width: '160px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'qtdeInicial',
      label: 'Saldo Inicial',
      width: '130px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'qtdeEntrada',
      label: 'Qtde de Entrada',
      width: '130px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'qtdeSaida',
      label: 'Qtde de Saída',
      width: '130px',
      type: 'number',
      format: '1.2-2',
    },
    { property: 'saldoQtd', label: 'Saldo Final', width: '130px', type: 'number', format: '1.2-2' },
  ];

  // Opções de combo para Filial
  readonly filialOptions = [
    { value: '01', label: '01 - Matriz' },
    { value: '02', label: '02 - Filial SP' },
  ];

  // Controle de colapso de filtros
  readonly isFiltersExpanded = signal<boolean>(true);

  // Filtro de termo de busca reativa (por documento ou armazém) e ordenação global
  readonly movimentosFiltrados = computed(() => {
    const query = this.searchTerm().toLowerCase().trim();
    const allMovimentos = this.movimentos();
    const sortBy = this.sortColumn();
    const sortDir = this.sortType();

    let result = [...allMovimentos];

    // Filtragem por termo
    if (query) {
      result = result.filter((m) => {
        return m.documento.toLowerCase().includes(query) || m.armazem.toLowerCase().includes(query);
      });
    }

    // Ordenação Dinâmica Baseada em todos os dados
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
    }

    return result;
  });

  // Dados paginados
  readonly pagedItems = computed(() => {
    const data = this.movimentosFiltrados();
    const page = this.currentPage();
    const limit = this.itemsPerPage();
    const startIndex = (page - 1) * limit;
    return data.slice(startIndex, startIndex + limit);
  });

  readonly totalPages = computed(() => {
    const total = this.movimentosFiltrados().length;
    return Math.max(1, Math.ceil(total / this.itemsPerPage()));
  });

  readonly totalItems = computed(() => this.movimentosFiltrados().length);

  // KPIs dinâmicos baseados nas linhas filtradas
  readonly totalRegistros = computed(() => this.movimentosFiltrados().length);

  // Saldo Inicial
  readonly saldoInicialQtd = computed(() => {
    const movs = this.movimentosFiltrados();
    return movs.length > 0 ? movs[0].qtdeInicial : 0;
  });

  readonly saldoInicialValor = computed(() => {
    const movs = this.movimentosFiltrados();
    return movs.length > 0 ? movs[0].custoInicial : 0;
  });

  // Totais do Período
  readonly totalEntradasQtd = computed(() => {
    return this.movimentosFiltrados().reduce((acc, current) => acc + current.qtdeEntrada, 0);
  });

  readonly totalEntradasValor = computed(() => {
    return this.movimentosFiltrados().reduce(
      (acc, current) => acc + (current.custoEntradaReal || 0),
      0,
    );
  });

  readonly totalSaidasQtd = computed(() => {
    return this.movimentosFiltrados().reduce((acc, current) => acc + current.qtdeSaida, 0);
  });

  readonly totalSaidasValor = computed(() => {
    return this.movimentosFiltrados().reduce(
      (acc, current) => acc + (current.custoSaidaReal || 0),
      0,
    );
  });

  // Saldo Final
  readonly saldoFinalQtd = computed(() => {
    const data = this.movimentosFiltrados();
    return data.length > 0 ? data[data.length - 1].saldoQtd : 0;
  });

  readonly saldoFinalValor = computed(() => {
    const data = this.movimentosFiltrados();
    return data.length > 0 ? data[data.length - 1].saldoValor : 0;
  });

  constructor() {
    // Inicialização do Formulário Reativo com campos vazios
    this.filterForm = this.fb.group({
      xcDtIni: ['', Validators.required],
      xcDtFim: ['', Validators.required],
      xcFilial: ['01', Validators.required],
      xcArmde: ['01', Validators.required],
      xcArmte: ['98', Validators.required],
      xcProduto: ['0001', Validators.required],
    });

    // Escuta mudanças na Filial para carregar a data de fechamento correspondente
    this.filterForm.get('xcFilial')?.valueChanges.subscribe((filial) => {
      this.atualizarDatasPorFilial(filial, false);
    });

    // Reações aos modificadores de estado
    effect(() => {
      this.movimentosFiltrados();
      this.pagedItems();
      this.currentPage();
      this.itemsPerPage();
      this.searchTerm();
      this.sortColumn();
      this.sortType();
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
    // Busca inicial após carregar datas dinâmicas do Protheus
    this.atualizarDatasPorFilial('01', true);
  }

  /**
   * Atualiza as datas inicial e final do formulário baseado na filial selecionada
   */
  atualizarDatasPorFilial(filial: string, dispararBusca: boolean): void {
    this.fechamentoService.buscarDataFechamento(filial).subscribe((dataIni) => {
      const dataFim = this.fechamentoService.calcularDataFimMesSeguinte(dataIni);
      this.filterForm.patchValue({
        xcDtIni: dataIni,
        xcDtFim: dataFim,
      });

      if (dispararBusca) {
        this.onApplyFilters();
      }
      this.cdr.markForCheck();
    });
  }

  /**
   * Navega para uma página específica
   */
  onPageChange(page: number): void {
    this.currentPage.set(page);
  }

  /**
   * Trata ordenação na tabela do PO UI
   */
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

  /**
   * Trata a alteração do termo de pesquisa rápida de documento
   */
  onSearchChange(value: string): void {
    this.searchTerm.set(value ?? '');
    this.currentPage.set(1);
  }

  /**
   * Envia os filtros formatando as datas para AAAAMMDD
   */
  onApplyFilters(): void {
    if (this.filterForm.invalid) {
      this.poNotification.error('Preencha todos os campos obrigatórios dos filtros.');
      return;
    }

    this.currentPage.set(1);
    const rawValues = this.filterForm.value;

    const formatDateToApi = (dateStr: string): string => {
      if (!dateStr) return '';
      return dateStr.replace(/-/g, '').substring(0, 8);
    };

    const apiFilters: KardexAnaliticoFiltros = {
      xcDtIni: formatDateToApi(rawValues.xcDtIni),
      xcDtFim: formatDateToApi(rawValues.xcDtFim),
      xcFilial: rawValues.xcFilial,
      xcArmde: String(rawValues.xcArmde).padStart(2, '0'),
      xcArmte: String(rawValues.xcArmte).padStart(2, '0'),
      xcProduto: String(rawValues.xcProduto).trim(),
    };

    this.kardexService.loadMovimentos(apiFilters);
  }

  /**
   * Exportação customizada dos movimentos analíticos para formato CSV adaptado para Excel brasileiro.
   */
  onExportExcel(): void {
    const data = this.movimentosFiltrados();
    if (data.length === 0) {
      this.poNotification.warning('Nenhum dado disponível para exportação.');
      return;
    }

    const headers = [
      'Dia Movimento',
      'Armazém',
      'Documento',
      'Saldo Inicial',
      'Qtde de Entrada',
      'Qtde de Saída',
      'Saldo Final',
      'Custo Total Inicial',
      'Custo de Entrada',
      'Custo de Saída',
      'Custo Total Final',
      'Custo Médio Inicial',
      'Custo Médio de Entrada',
      'Custo Médio de Saída',
      'Custo Médio Final',
    ];

    const formatDecimal2 = (num: number): string => {
      if (num === null || num === undefined) return '0,00';
      return num.toFixed(2).replace('.', ',');
    };

    const formatDecimal4 = (num: number): string => {
      if (num === null || num === undefined) return '0,0000';
      return num.toFixed(4).replace('.', ',');
    };

    const formatDateExcel = (dateStr: string): string => {
      if (!dateStr) return '';
      if (dateStr.includes('-')) {
        const parts = dateStr.split('-');
        return `${parts[2]}/${parts[1]}/${parts[0]}`;
      }
      return dateStr;
    };

    const rows = data.map((m) => {
      return [
        formatDateExcel(m.data),
        m.armazem,
        m.documento,
        formatDecimal2(m.qtdeInicial),
        formatDecimal2(m.qtdeEntrada),
        formatDecimal2(m.qtdeSaida),
        formatDecimal2(m.saldoQtd),
        formatDecimal2(m.custoInicial),
        formatDecimal2(m.custoEntradaReal),
        formatDecimal2(m.custoSaidaReal),
        formatDecimal2(m.saldoValor),
        formatDecimal4(m.custoMedioInicial),
        formatDecimal4(m.custoMedioEntrada),
        formatDecimal4(m.custoMedioSaida),
        formatDecimal4(m.custoMedioFinal),
      ].join(';');
    });

    const csvContent = '\ufeff' + [headers.join(';'), ...rows].join('\n');

    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = window.URL.createObjectURL(blob);
    const link = document.createElement('a');

    const filterValues = this.filterForm.value;
    const filenameSuffix = filterValues.xcProduto
      ? filterValues.xcProduto.replace(/\s+/g, '_')
      : '0001';

    link.href = url;
    link.setAttribute('download', `kardex_analitico_produto_${filenameSuffix}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    this.poNotification.success('Kardex analítico exportado com sucesso para o Excel.');
  }

  /**
   * Alterna a expansão dos filtros
   */
  toggleFilters(): void {
    this.isFiltersExpanded.update((val) => !val);
  }
}
