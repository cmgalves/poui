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
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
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
  EntradasSaidasFiltros,
  EntradasSaidasService,
  RelatorioEstoqueTipo,
} from '../services/entradas-saidas.service';
import { FechamentoService } from '../services/fechamento.service';

@Component({
  selector: 'app-entradas-saidas',
  imports: [
    CommonModule,
    ReactiveFormsModule,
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
  templateUrl: './entradas-saidas.component.html',
  styleUrls: ['./entradas-saidas.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class EntradasSaidasComponent {
  private readonly esService = inject(EntradasSaidasService);
  private readonly fechamentoService = inject(FechamentoService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly fb = inject(FormBuilder);
  private readonly cdr = inject(ChangeDetectorRef);

  // Formulário de filtros
  readonly filterForm: FormGroup;

  // Signals do serviço de dados expostos
  readonly movimentos = this.esService.movimentosSignal;
  readonly loading = this.esService.loadingSignal;
  readonly error = this.esService.errorSignal;
  readonly apiOnline = this.esService.apiOnlineSignal;

  // Definição das colunas da tabela PO UI com alta precisão (5 casas decimais no padrão brasileiro)
  readonly columns: PoTableColumn[] = [
    { property: 'tipo', label: 'Tipo', width: '70px', type: 'string' },
    {
      property: 'saldoInicialB9',
      label: 'Inicial B9',
      width: '150px',
      type: 'number',
      format: '1.2-2',
    },
    {
      property: 'saldoInicialCalc',
      label: 'Inicial Calc',
      width: '150px',
      type: 'number',
      format: '1.2-2',
    },
    { property: 'compras', label: 'Compras', width: '140px', type: 'number', format: '1.2-2' },
    { property: 'movInternas', label: 'Internas', width: '140px', type: 'number', format: '1.2-2' },
    { property: 'reqProducao', label: 'Req Prod', width: '140px', type: 'number', format: '1.2-2' },
    {
      property: 'transferencias',
      label: 'Transf',
      width: '140px',
      type: 'number',
      format: '1.2-2',
    },
    { property: 'producao', label: 'Produção', width: '140px', type: 'number', format: '1.2-2' },
    { property: 'vendas', label: 'Vendas', width: '140px', type: 'number', format: '1.2-2' },
    {
      property: 'transfProc',
      label: 'Transf Proc',
      width: '130px',
      type: 'number',
      format: '1.2-2',
    },
    { property: 'devVendas', label: 'Dev Vendas', width: '130px', type: 'number', format: '1.2-2' },
    {
      property: 'devCompras',
      label: 'Dev Compras',
      width: '130px',
      type: 'number',
      format: '1.2-2',
    },
    { property: 'entTerc', label: 'Ent Terc', width: '120px', type: 'number', format: '1.2-2' },
    { property: 'saiTerc', label: 'Sai Terc', width: '120px', type: 'number', format: '1.2-2' },
    { property: 'saldosAtuais', label: 'Atual', width: '160px', type: 'number', format: '1.2-2' },
    {
      property: 'totalVendas',
      label: 'Total Vendas',
      width: '160px',
      type: 'number',
      format: '1.2-2',
    },
  ];

  // Opções para preenchimento de combos (Filial e Armazéns)
  readonly filialOptions = [
    { value: '01', label: '01 - Matriz' },
    { value: '02', label: '02 - Filial SP' },
  ];

  // State local para controle visual
  readonly isFiltersExpanded = signal<boolean>(true);

  // Computed signal que filtra os tipos cujos valores numéricos estão todos zerados (exceto a linha 'TO')
  readonly movimentosFiltrados = computed(() => {
    return this.movimentos().filter((m) => {
      if (m.tipo === 'TO') {
        return true;
      }

      const temValor =
        Math.abs(m.saldoInicialB9) > 0 ||
        Math.abs(m.saldoInicialCalc) > 0 ||
        Math.abs(m.compras) > 0 ||
        Math.abs(m.movInternas) > 0 ||
        Math.abs(m.reqProducao) > 0 ||
        Math.abs(m.transferencias) > 0 ||
        Math.abs(m.producao) > 0 ||
        Math.abs(m.vendas) > 0 ||
        Math.abs(m.transfProc) > 0 ||
        Math.abs(m.devVendas) > 0 ||
        Math.abs(m.devCompras) > 0 ||
        Math.abs(m.entTerc) > 0 ||
        Math.abs(m.saiTerc) > 0 ||
        Math.abs(m.saldosAtuais) > 0 ||
        Math.abs(m.totalVendas) > 0;

      return temValor;
    });
  });

  // Computed signal para obter a linha TOTALIZADORA 'TO' do relatório
  private readonly totalizer = computed(() => this.movimentos().find((m) => m.tipo === 'TO'));

  // KPIs dinâmicos baseados no totalizador 'TO' e nos movimentos filtrados
  readonly totalRegistros = computed(
    () => this.movimentosFiltrados().filter((m) => m.tipo !== 'TO').length,
  );

  readonly totalCompras = computed(() => this.totalizer()?.compras ?? 0);

  readonly totalProducao = computed(() => this.totalizer()?.producao ?? 0);

  readonly totalSaldosAtuais = computed(() => this.totalizer()?.saldosAtuais ?? 0);

  readonly totalVendasAcumulado = computed(() => this.totalizer()?.totalVendas ?? 0);

  constructor() {
    // Inicialização do Formulário Reativo com validações e valores vazios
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

    // Registra reações aos updates dos signals do serviço para acionar renderização OnPush
    effect(() => {
      this.movimentos();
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
    // Executa a busca inicial ao entrar na tela após obter as datas do Protheus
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
   * Envia os filtros do formulário reativo formatando as datas para AAAAMMDD
   */
  onApplyFilters(): void {
    if (this.filterForm.invalid) {
      this.poNotification.error('Preencha todos os campos do filtro obrigatórios.');
      return;
    }

    const rawValues = this.filterForm.value;

    const formatDateToApi = (dateStr: string): string => {
      if (!dateStr) return '';
      return dateStr.replace(/-/g, '').substring(0, 8);
    };

    const apiFilters: EntradasSaidasFiltros = {
      xcDtIni: formatDateToApi(rawValues.xcDtIni),
      xcDtFim: formatDateToApi(rawValues.xcDtFim),
      xcFilial: rawValues.xcFilial,
      xcArmde: String(rawValues.xcArmde).padStart(2, '0'),
      xcArmte: String(rawValues.xcArmte).padStart(2, '0'),
    };

    this.esService.loadMovimentos(apiFilters);
  }

  /**
   * Exporta os movimentos exibidos na tabela para formato CSV compatível com Microsoft Excel (PT-BR).
   * Utiliza ponto e vírgula como separador e vírgula como decimal.
   */
  onExportExcel(): void {
    const data = this.movimentosFiltrados();
    if (data.length === 0) {
      this.poNotification.warning('Nenhum dado disponível para exportação.');
      return;
    }

    // Definição dos cabeçalhos baseados nas colunas configuradas na tabela
    const headers = [
      'Tipo',
      'Inicial B9',
      'Inicial Calc',
      'Compras',
      'Internas',
      'Req Prod',
      'Transf',
      'Produção',
      'Vendas',
      'Transf Proc',
      'Dev Vendas',
      'Dev Compras',
      'Ent Terc',
      'Sai Terc',
      'Atual',
      'Total Vendas',
    ];

    // Helper para formatar o número com vírgula no decimal, sem milhar (ex: 407208,50670)
    const formatExcelNumber = (num: number): string => {
      if (num === null || num === undefined) return '0,00000';
      return num.toFixed(5).replace('.', ',');
    };

    // Mapeamento das linhas
    const rows = data.map((m) => {
      return [
        m.tipo,
        formatExcelNumber(m.saldoInicialB9),
        formatExcelNumber(m.saldoInicialCalc),
        formatExcelNumber(m.compras),
        formatExcelNumber(m.movInternas),
        formatExcelNumber(m.reqProducao),
        formatExcelNumber(m.transferencias),
        formatExcelNumber(m.producao),
        formatExcelNumber(m.vendas),
        formatExcelNumber(m.transfProc),
        formatExcelNumber(m.devVendas),
        formatExcelNumber(m.devCompras),
        formatExcelNumber(m.entTerc),
        formatExcelNumber(m.saiTerc),
        formatExcelNumber(m.saldosAtuais),
        formatExcelNumber(m.totalVendas),
      ].join(';');
    });

    // Conteúdo final do CSV com BOM UTF-8 para garantir caracteres acentuados legíveis no Excel
    const csvContent = '\ufeff' + [headers.join(';'), ...rows].join('\n');

    // Criação do Blob e trigger de download
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = window.URL.createObjectURL(blob);
    const link = document.createElement('a');

    // Obtenção da data final do filtro para compor o nome do arquivo
    const filterValues = this.filterForm.value;
    const filenameSuffix = filterValues.xcDtFim ? filterValues.xcDtFim.replace(/-/g, '') : 'export';

    link.href = url;
    link.setAttribute('download', `relatorio_fechamento_estoque_${filenameSuffix}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    this.poNotification.success('Relatório exportado com sucesso para o Excel.');
  }

  /**
   * Alterna a visualização da seção de filtros
   */
  toggleFilters(): void {
    this.isFiltersExpanded.update((val) => !val);
  }
}
