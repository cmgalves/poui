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
  KardexFiltros,
  KardexConsolidadoService,
  KardexEstoqueTipo,
} from '../services/kardex-consolidado.service';
import { FechamentoService } from '../services/fechamento.service';

@Component({
  selector: 'app-kardex-consolidado',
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
  templateUrl: './kardex-consolidado.component.html',
  styleUrls: ['./kardex-consolidado.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class KardexConsolidadoComponent {
  private readonly kardexService = inject(KardexConsolidadoService);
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
  readonly itemsPerPage = signal<number>(10); // 10 itens por página é excelente para o Kardex
  readonly searchTerm = signal<string>('');

  // Definição das colunas de dados do Kardex no PO UI
  readonly columns: PoTableColumn[] = [
    { property: 'produto', label: 'Produto', width: '130px', type: 'string' },
    { property: 'armazem', label: 'Armazém', width: '90px', type: 'string' },
    {
      property: 'qtdeInicial',
      label: 'Qtd Inicial',
      width: '140px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'qtdeEntrada',
      label: 'Qtd Entradas',
      width: '140px',
      type: 'number',
      format: '1.2-2',
    },
    { property: 'qtdeSaida', label: 'Qtd Saídas', width: '140px', type: 'number', format: '1.2-2' },
    { property: 'qtdeFinal', label: 'Qtd Final', width: '140px', type: 'number', format: '1.2-2' },
    {
      property: 'custoInicial',
      label: 'Custo Inicial',
      width: '150px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'custoEntrada',
      label: 'Custo Entradas',
      width: '150px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'custoSaida',
      label: 'Custo Saídas',
      width: '150px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'custoFinal',
      label: 'Custo Final',
      width: '160px',
      type: 'number',
      format: '1.2-2',
    },
  ];

  // Opções de combo para Filial
  readonly filialOptions = [
    { value: '01', label: '01 - Matriz' },
    { value: '02', label: '02 - Filial SP' },
  ];

  // Controle de colapso de filtros
  readonly isFiltersExpanded = signal<boolean>(true);

  // Computed signal que filtra produtos cujos valores de estoque estejam 100% zerados E pelo termo de busca
  readonly movimentosFiltrados = computed(() => {
    const query = this.searchTerm().toLowerCase().trim();
    return this.movimentos().filter((m) => {
      // 1. Ocultação de registros 100% zerados
      const temValor =
        Math.abs(m.qtdeInicial) > 0 ||
        Math.abs(m.qtdeEntrada) > 0 ||
        Math.abs(m.qtdeSaida) > 0 ||
        Math.abs(m.qtdeFinal) > 0 ||
        Math.abs(m.custoInicial) > 0 ||
        Math.abs(m.custoEntrada) > 0 ||
        Math.abs(m.custoSaida) > 0 ||
        Math.abs(m.custoFinal) > 0;

      if (!temValor) {
        return false;
      }

      // 2. Busca reativa pelo código do produto
      if (query) {
        return m.produto.toLowerCase().includes(query);
      }

      return true;
    });
  });

  // Dados paginados obtidos do filtro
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

  readonly totalItensSaldo = computed(
    () => this.movimentosFiltrados().filter((m) => m.qtdeFinal > 0).length,
  );

  readonly totalQtdeEntradas = computed(() =>
    this.movimentosFiltrados().reduce((acc, current) => acc + current.qtdeEntrada, 0),
  );

  readonly totalCustoEstoque = computed(() =>
    this.movimentosFiltrados().reduce((acc, current) => acc + current.custoFinal, 0),
  );

  constructor() {
    // Inicialização do Formulário Reativo com valores vazios
    this.filterForm = this.fb.group({
      xcDtIni: ['', Validators.required],
      xcDtFim: ['', Validators.required],
      xcFilial: ['01', Validators.required],
      xcArmde: ['01', Validators.required],
      xcArmte: ['98', Validators.required],
    });

    // Escuta mudanças na Filial para carregar a data de fechamento correspondente
    this.filterForm.get('xcFilial')?.valueChanges.subscribe((filial) => {
      this.atualizarDatasPorFilial(filial, false);
    });

    // Reações reativas aos signals do estado
    effect(() => {
      this.movimentosFiltrados();
      this.pagedItems();
      this.currentPage();
      this.itemsPerPage();
      this.searchTerm();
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
    // Executa a busca inicial ao entrar na tela após carregar as datas dinâmicas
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
   * Trata a alteração do termo de pesquisa rápida de produtos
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

    const apiFilters: KardexFiltros = {
      xcDtIni: formatDateToApi(rawValues.xcDtIni),
      xcDtFim: formatDateToApi(rawValues.xcDtFim),
      xcFilial: rawValues.xcFilial,
      xcArmde: String(rawValues.xcArmde).padStart(2, '0'),
      xcArmte: String(rawValues.xcArmte).padStart(2, '0'),
    };

    this.kardexService.loadMovimentos(apiFilters);
  }

  /**
   * Exportação customizada dos movimentos para formato CSV adaptado para o Microsoft Excel brasileiro.
   */
  onExportExcel(): void {
    const data = this.movimentosFiltrados();
    if (data.length === 0) {
      this.poNotification.warning('Nenhum dado disponível para exportação.');
      return;
    }

    const headers = [
      'Produto',
      'Armazém',
      'Qtd Inicial',
      'Qtd Entradas',
      'Qtd Saídas',
      'Qtd Final',
      'Custo Inicial',
      'Custo Entradas',
      'Custo Saídas',
      'Custo Final',
    ];

    const formatExcelNumber = (num: number): string => {
      if (num === null || num === undefined) return '0,00';
      return num.toFixed(2).replace('.', ',');
    };

    const rows = data.map((m) => {
      return [
        m.produto,
        m.armazem,
        formatExcelNumber(m.qtdeInicial),
        formatExcelNumber(m.qtdeEntrada),
        formatExcelNumber(m.qtdeSaida),
        formatExcelNumber(m.qtdeFinal),
        formatExcelNumber(m.custoInicial),
        formatExcelNumber(m.custoEntrada),
        formatExcelNumber(m.custoSaida),
        formatExcelNumber(m.custoFinal),
      ].join(';');
    });

    const csvContent = '\ufeff' + [headers.join(';'), ...rows].join('\n');

    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = window.URL.createObjectURL(blob);
    const link = document.createElement('a');

    const filterValues = this.filterForm.value;
    const filenameSuffix = filterValues.xcDtFim ? filterValues.xcDtFim.replace(/-/g, '') : 'export';

    link.href = url;
    link.setAttribute('download', `kardex_consolidado_estoque_${filenameSuffix}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    this.poNotification.success('Kardex consolidado exportado com sucesso para o Excel.');
  }

  /**
   * Alterna a expansão dos filtros
   */
  toggleFilters(): void {
    this.isFiltersExpanded.update((val) => !val);
  }
}
