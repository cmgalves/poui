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
  PoDialogService,
} from '@po-ui/ng-components';
import {
  ArmazensNaoPermitidosService,
  ArmazemNaoPermitidoItem,
} from '../services/armazens-nao-permitidos.service';

@Component({
  selector: 'app-armazens-nao-permitidos',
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
  templateUrl: './armazens-nao-permitidos.component.html',
  styleUrls: ['./armazens-nao-permitidos.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class ArmazensNaoPermitidosComponent implements OnInit {
  private readonly armazensService = inject(ArmazensNaoPermitidosService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly poDialog = inject(PoDialogService);
  private readonly cdr = inject(ChangeDetectorRef);

  // Signals expostos do serviço de dados
  readonly movimentos = this.armazensService.armazensSignal;
  readonly loading = this.armazensService.loadingSignal;
  readonly error = this.armazensService.errorSignal;
  readonly apiOnline = this.armazensService.apiOnlineSignal;

  // Paginação e Busca baseadas em Signals
  readonly currentPage = signal<number>(1);
  readonly itemsPerPage = signal<number>(10);
  readonly searchTerm = signal<string>('');
  readonly sortColumn = signal<string>('');
  readonly sortType = signal<'ascending' | 'descending' | null>(null);

  // Definição das colunas de dados da tabela (largura flexível)
  readonly columns: PoTableColumn[] = [
    { property: 'armazem', label: 'Armazém', type: 'string' },
    { property: 'produto', label: 'Código do Produto', type: 'string' },
    { property: 'qtdInicial', label: 'Quantidade Inicial', type: 'number', format: '1.2-2' },
    { property: 'valorInicial', label: 'Valor Inicial', type: 'number', format: '1.2-2' },
    { property: 'custoMedio', label: 'Custo Médio', type: 'number', format: '1.2-2' },
  ];

  // Filtro de termo de busca reativo (por produto ou armazém) e ordenação global
  readonly movimentosFiltrados = computed(() => {
    const query = this.searchTerm().toLowerCase().trim();
    const allMovimentos = this.movimentos();
    const sortBy = this.sortColumn();
    const sortDir = this.sortType();

    let result = [...allMovimentos];

    // Filtragem por termo
    if (query) {
      result = result.filter((m) => {
        return m.produto.toLowerCase().includes(query) || m.armazem.toLowerCase().includes(query);
      });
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

  readonly totalQuantidade = computed(() => {
    return this.movimentosFiltrados().reduce((acc, curr) => acc + curr.qtdInicial, 0);
  });

  readonly totalLocaisDistintos = computed(() => {
    const locais = this.movimentosFiltrados().map((m) => m.armazem);
    return new Set(locais).size;
  });

  constructor() {
    // Reações reativas
    effect(() => {
      this.movimentosFiltrados();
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
    this.onRefresh();
  }

  onRefresh(): void {
    this.currentPage.set(1);
    this.armazensService.loadArmazens();
  }

  onDeleteArmazens(): void {
    this.poDialog.confirm({
      title: 'Deletar Armazéns Indevidos',
      message:
        'Tem certeza que deseja deletar todos os armazéns não permitidos da Filial 01? Esta ação é irreversível.',
      confirm: () => {
        this.armazensService.deletarArmazens().subscribe({
          next: (success) => {
            if (success) {
              this.poNotification.success(
                'Todos os armazéns não permitidos foram deletados do Protheus.',
              );
              this.currentPage.set(1);
            }
          },
          error: (err) => {
            console.error('Erro ao deletar armazéns indevidos', err);
            this.poNotification.error('Ocorreu um erro ao tentar excluir os armazéns no servidor.');
          },
        });
      },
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

  onExportExcel(): void {
    const data = this.movimentosFiltrados();
    if (data.length === 0) {
      this.poNotification.warning('Nenhum dado disponível para exportação.');
      return;
    }

    const headers = [
      'Armazém',
      'Código do Produto',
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
        m.armazem,
        m.produto,
        formatDecimal(m.qtdInicial),
        formatDecimal(m.valorInicial),
        formatDecimal(m.custoMedio),
      ].join(';');
    });

    const csvContent = '\ufeff' + [headers.join(';'), ...rows].join('\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = window.URL.createObjectURL(blob);
    const link = document.createElement('a');

    link.href = url;
    link.setAttribute('download', `armazens_nao_permitidos.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    this.poNotification.success('Relatório de armazéns não permitidos exportado com sucesso.');
  }
}
