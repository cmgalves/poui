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
import { ControleOpsService, OpItem, OpFiltros } from '../services/controle-ops.service';

@Component({
  selector: 'app-controle-ops',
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
  templateUrl: './controle-ops.component.html',
  styleUrls: ['./controle-ops.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class ControleOpsComponent implements OnInit {
  private readonly opsService = inject(ControleOpsService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly fb = inject(FormBuilder);
  private readonly cdr = inject(ChangeDetectorRef);

  // Formulário de filtros reativo
  readonly filterForm: FormGroup;

  // Signals expostos do serviço de dados
  readonly ops = this.opsService.opsSignal;
  readonly loading = this.opsService.loadingSignal;
  readonly error = this.opsService.errorSignal;
  readonly apiOnline = this.opsService.apiOnlineSignal;
  readonly extrato = this.opsService.extratoSignal;
  readonly loadingExtrato = this.opsService.loadingExtratoSignal;
  readonly errorExtrato = this.opsService.errorExtratoSignal;

  // Signal para OP selecionada
  readonly selectedOp = signal<string | null>(null);
  readonly extratoSearchTerm = signal<string>('');
  readonly extratoSortColumn = signal<string>('');
  readonly extratoSortType = signal<'ascending' | 'descending' | null>(null);

  // Paginação e Busca baseadas em Signals
  readonly currentPage = signal<number>(1);
  readonly itemsPerPage = signal<number>(10);
  readonly searchTerm = signal<string>('');
  readonly selectedStatus = signal<string>('TODOS');
  readonly sortColumn = signal<string>('');
  readonly sortType = signal<'ascending' | 'descending' | null>(null);

  readonly statusOptions = [
    { label: 'Todas as Situações', value: 'TODOS' },
    { label: 'Planejada / Criada', value: 'Planejada / Criada' },
    { label: 'Liberada / Disponível', value: 'Liberada / Disponível' },
    { label: 'Em Andamento / Iniciada', value: 'Em Andamento / Iniciada' },
    { label: 'Pausada / Suspensa', value: 'Pausada / Suspensa' },
    { label: 'Cancelada', value: 'Cancelada' },
    {
      label: 'Concluída Parcial / Finalizada no MES',
      value: 'Concluída Parcial / Finalizada no MES',
    },
    { label: 'Encerrada / Integrada (Final)', value: 'Encerrada / Integrada (Final)' },
    { label: 'Erro de Integração / Consistência', value: 'Erro de Integração / Consistência' },
  ];

  // Definição das colunas da tabela PO UI
  readonly columns: PoTableColumn[] = [
    {
      property: 'status',
      label: 'Situação',
      type: 'label',
      labels: [
        { value: 'Planejada / Criada', color: 'color-01', label: 'Planejada / Criada' },
        { value: 'Liberada / Disponível', color: 'color-03', label: 'Liberada / Disponível' },
        { value: 'Em Andamento / Iniciada', color: 'color-11', label: 'Em Andamento / Iniciada' },
        { value: 'Pausada / Suspensa', color: 'color-02', label: 'Pausada / Suspensa' },
        { value: 'Cancelada', color: 'color-08', label: 'Cancelada' },
        {
          value: 'Concluída Parcial / Finalizada no MES',
          color: 'color-09',
          label: 'Concluída Parcial / Finalizada no MES',
        },
        {
          value: 'Encerrada / Integrada (Final)',
          color: 'color-04',
          label: 'Encerrada / Integrada (Final)',
        },
        {
          value: 'Erro de Integração / Consistência',
          color: 'color-05',
          label: 'Erro de Integração / Consistência',
        },
      ],
    },
    {
      property: 'op',
      label: 'OP / Ordem de Produção',
      type: 'link',
      action: (op: string) => this.onSelectOp(op),
    },
    { property: 'produto', label: 'Produto', type: 'string' },
    { property: 'armazem', label: 'Armazém', type: 'string' },
    { property: 'diaProtheus', label: 'Abertura', type: 'date', format: 'dd/MM/yyyy' },
    { property: 'fechamento', label: 'Fechamento', type: 'date', format: 'dd/MM/yyyy' },
    { property: 'qtdeOp', label: 'Qtd OP C2', type: 'number', format: '1.0-0' },
    { property: 'qtdeD3', label: 'Qtd D3', type: 'number', format: '1.0-0' },
    { property: 'feitas', label: 'Qtd TT ZA', type: 'number', format: '1.0-0' },
    { property: 'apontar', label: 'Dif ZZA-D3', type: 'number', format: '1.0-0' },
    { property: 'refugo', label: 'ZZA Refugo', type: 'number', format: '1.0-0' },
    { property: 'boas', label: 'ZZA-boas', type: 'number', format: '1.0-0' },
    { property: 'perc', label: 'Perc Apontados', type: 'number', format: '1.0-0' },
  ];

  // Definição das colunas da tabela de Extrato da OP
  readonly extratoColumns: PoTableColumn[] = [
    { property: 'recno', label: 'Recno', type: 'number', format: '1.0-0' },
    { property: 'emissao', label: 'Data Emissão', type: 'date', format: 'dd/MM/yyyy' },
    { property: 'documento', label: 'Documento', type: 'string' },
    { property: 'sequencia', label: 'Sequência', type: 'string' },
    { property: 'tm', label: 'TM (Movimento)', type: 'string' },
    { property: 'produto', label: 'Produto / Componente', type: 'string' },
    { property: 'descricao', label: 'Descrição', type: 'string' },
    { property: 'tipoMaterial', label: 'Tipo Material', type: 'string' },
    { property: 'quantidade', label: 'Quantidade', type: 'number', format: '1.0-3' },
    { property: 'custo', label: 'Custo R$', type: 'currency', format: 'BRL' },
    { property: 'usuario', label: 'Usuário', type: 'string' },
  ];

  // Controle de colapso de filtros
  readonly isFiltersExpanded = signal<boolean>(true);

  // Filtro de termo de busca reativo (por OP ou Produto) e ordenação global
  readonly opsFiltradas = computed(() => {
    const query = this.searchTerm().toLowerCase().trim();
    const allOps = this.ops();
    const sortBy = this.sortColumn();
    const sortDir = this.sortType();

    // Adiciona o campo computado de status para exibição na tabela
    let result = allOps.map((item) => {
      let statusLabel = 'Indefinida';
      const sts = item.sts ? item.sts.trim() : '';

      switch (sts) {
        case '10':
          statusLabel = 'Planejada / Criada';
          break;
        case '20':
          statusLabel = 'Liberada / Disponível';
          break;
        case '30':
          statusLabel = 'Em Andamento / Iniciada';
          break;
        case '40':
          statusLabel = 'Pausada / Suspensa';
          break;
        case '50':
          statusLabel = 'Cancelada';
          break;
        case '60':
          statusLabel = 'Concluída Parcial / Finalizada no MES';
          break;
        case '70':
          statusLabel = 'Encerrada / Integrada (Final)';
          break;
        case '80':
        case '90':
          statusLabel = 'Erro de Integração / Consistência';
          break;
        default:
          statusLabel =
            item.fechamento && item.fechamento.trim()
              ? 'Encerrada / Integrada (Final)'
              : 'Em Andamento / Iniciada';
          break;
      }

      return {
        ...item,
        status: statusLabel,
      };
    });

    // Filtragem por termo de busca rápida
    if (query) {
      result = result.filter((m) => {
        return m.op.toLowerCase().includes(query) || m.produto.toLowerCase().includes(query);
      });
    }

    // Filtragem por Situação selecionada no combo
    const statusFilter = this.selectedStatus();
    if (statusFilter && statusFilter !== 'TODOS') {
      result = result.filter((m) => m.status === statusFilter);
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

  // Itens filtrados do extrato localmente
  readonly extratoFiltrado = computed(() => {
    const term = this.extratoSearchTerm().toLowerCase().trim();
    const sortBy = this.extratoSortColumn();
    const sortDir = this.extratoSortType();
    let data = [...this.extrato()];

    if (term) {
      data = data.filter((item) => {
        return (
          item.produto.toLowerCase().includes(term) ||
          item.descricao.toLowerCase().includes(term) ||
          item.documento.toLowerCase().includes(term) ||
          item.usuario.toLowerCase().includes(term) ||
          item.tm.toLowerCase().includes(term) ||
          (item.emissao && item.emissao.toLowerCase().includes(term)) ||
          item.tipoMaterial.toLowerCase().includes(term) ||
          item.sequencia.toLowerCase().includes(term)
        );
      });
    }

    // Ordenação Dinâmica Local
    if (sortBy && sortDir) {
      data.sort((a: any, b: any) => {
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

    return data;
  });

  // Dados paginados
  readonly pagedItems = computed(() => {
    const data = this.opsFiltradas();
    const page = this.currentPage();
    const limit = this.itemsPerPage();
    const startIndex = (page - 1) * limit;
    return data.slice(startIndex, startIndex + limit);
  });

  readonly totalPages = computed(() => {
    const total = this.opsFiltradas().length;
    return Math.max(1, Math.ceil(total / this.itemsPerPage()));
  });

  readonly totalItems = computed(() => this.opsFiltradas().length);

  // KPIs dinâmicos baseados nas linhas filtradas
  readonly totalRegistros = computed(() => this.opsFiltradas().length);

  readonly totalPlanejado = computed(() => {
    return this.opsFiltradas().reduce((acc, curr) => acc + curr.qtdeOp, 0);
  });

  readonly totalProduzido = computed(() => {
    return this.opsFiltradas().reduce((acc, curr) => acc + curr.boasProd, 0);
  });

  readonly totalRefugado = computed(() => {
    return this.opsFiltradas().reduce((acc, curr) => acc + curr.refugoProd, 0);
  });

  constructor() {
    // Inicialização do Formulário Reativo
    this.filterForm = this.fb.group({
      xcOp: [''],
    });

    // Efeitos colaterais
    effect(() => {
      this.opsFiltradas();
      this.pagedItems();
      this.currentPage();
      this.loading();

      const currentErr = this.error();
      if (currentErr) {
        this.poNotification.warning(currentErr);
      }

      const extratoErr = this.errorExtrato();
      if (extratoErr) {
        this.poNotification.warning(extratoErr);
      }

      this.cdr.markForCheck();
    });
  }

  ngOnInit(): void {
    this.onApplyFilters();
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
    this.currentPage.set(1);
    const rawValues = this.filterForm.value;

    const apiFilters: OpFiltros = {
      xcOp: String(rawValues.xcOp ?? '').trim(),
    };

    this.opsService.loadOps(apiFilters);
  }

  onExportExcel(): void {
    const data = this.opsFiltradas();
    if (data.length === 0) {
      this.poNotification.warning('Nenhum dado disponível para exportação.');
      return;
    }

    const headers = [
      'OP',
      'Produto',
      'Armazém',
      'Data OP',
      'Fechamento',
      'Qtd OP',
      'Qtd D3',
      'Boas',
      'Boas Prod',
      'Boas Saldo',
      'Refugo',
      'Refugo Prod',
      'Refugo Saldo',
      'Situação',
    ];

    const formatNumber = (num: number): string => {
      if (num === null || num === undefined) return '0';
      return num.toString();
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
        m.op,
        m.produto,
        m.armazem,
        formatDateExcel(m.diaProtheus),
        formatDateExcel(m.fechamento),
        formatNumber(m.qtdeOp),
        formatNumber(m.qtdeD3),
        formatNumber(m.boas),
        formatNumber(m.boasProd),
        formatNumber(m.boasSaldo),
        formatNumber(m.refugo),
        formatNumber(m.refugoProd),
        formatNumber(m.refugoSaldo),
        m.status,
      ].join(';');
    });

    const csvContent = '\ufeff' + [headers.join(';'), ...rows].join('\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = window.URL.createObjectURL(blob);
    const link = document.createElement('a');

    link.href = url;
    link.setAttribute('download', `controle_ops_andamento.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    this.poNotification.success('Controle de OPs exportado com sucesso para o Excel.');
  }

  toggleFilters(): void {
    this.isFiltersExpanded.update((val) => !val);
  }

  onSelectOp(op: string): void {
    const cleanOp = String(op ?? '').trim();
    if (cleanOp) {
      this.selectedOp.set(cleanOp);
      this.opsService.loadExtrato(cleanOp);
    }
  }

  onClearSelectedOp(): void {
    this.selectedOp.set(null);
    this.extratoSearchTerm.set('');
    this.extratoSortColumn.set('');
    this.extratoSortType.set(null);
    this.opsService.clearExtrato();
  }

  onExtratoSearchChange(value: string): void {
    this.extratoSearchTerm.set(value ?? '');
  }

  onExtratoSortChange(event: any): void {
    if (event && event.column) {
      this.extratoSortColumn.set(event.column.property);
      this.extratoSortType.set(event.type);
    } else {
      this.extratoSortColumn.set('');
      this.extratoSortType.set(null);
    }
  }
}
