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
  EstoqueFinalNegativoService,
  EstoqueFinalNegativoItem,
} from '../services/estoque-final-negativo.service';

@Component({
  selector: 'app-estoque-final-negativo',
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
  templateUrl: './estoque-final-negativo.component.html',
  styleUrls: ['./estoque-final-negativo.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class EstoqueFinalNegativoComponent implements OnInit {
  private readonly estoqueService = inject(EstoqueFinalNegativoService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly poDialog = inject(PoDialogService);
  private readonly cdr = inject(ChangeDetectorRef);

  // Signals expostos do serviço de dados
  readonly movimentos = this.estoqueService.estoqueSignal;
  readonly loading = this.estoqueService.loadingSignal;
  readonly error = this.estoqueService.errorSignal;
  readonly apiOnline = this.estoqueService.apiOnlineSignal;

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
    { property: 'descricao', label: 'Descrição', type: 'string' },
    { property: 'quantidade', label: 'Quantidade', type: 'number', format: '1.2-2' },
    { property: 'valor', label: 'Valor', type: 'number', format: '1.2-2' },
    { property: 'custoMedio', label: 'Custo Médio', type: 'number', format: '1.2-2' },
  ];

  // Filtro de termo de busca reativo e ordenação global
  readonly movimentosFiltrados = computed(() => {
    const query = this.searchTerm().toLowerCase().trim();
    const allMovimentos = this.movimentos();
    const sortBy = this.sortColumn();
    const sortDir = this.sortType();

    let result = [...allMovimentos];

    // Filtragem por termo (código, descrição ou armazém)
    if (query) {
      result = result.filter((m) => {
        return (
          m.produto.toLowerCase().includes(query) ||
          m.armazem.toLowerCase().includes(query) ||
          m.descricao.toLowerCase().includes(query)
        );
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
    return this.movimentosFiltrados().reduce((acc, curr) => acc + curr.quantidade, 0);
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
    this.estoqueService.loadEstoqueNegativo();
  }

  onLimparEstoqueNegativo(): void {
    this.poDialog.confirm({
      title: 'Limpar Estoques Negativos',
      message:
        'Tem certeza que deseja limpar todos os saldos de estoque finais negativos no Protheus? Esta ação é irreversível.',
      confirm: () => {
        this.estoqueService.limparEstoqueNegativo().subscribe({
          next: (success) => {
            if (success) {
              this.poNotification.success(
                'Todos os saldos negativos de fechamento de estoque foram limpos.',
              );
              this.currentPage.set(1);
            }
          },
          error: (err) => {
            console.error('Erro ao limpar estoques negativos', err);
            this.poNotification.error('Ocorreu um erro ao tentar limpar os estoques no servidor.');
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
      'Descrição',
      'Quantidade Final',
      'Valor Final',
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
        m.descricao,
        formatDecimal(m.quantidade),
        formatDecimal(m.valor),
        formatDecimal(m.custoMedio),
      ].join(';');
    });

    const csvContent = '\ufeff' + [headers.join(';'), ...rows].join('\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = window.URL.createObjectURL(blob);
    const link = document.createElement('a');

    link.href = url;
    link.setAttribute('download', `estoque_final_negativo.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    this.poNotification.success('Relatório de estoque final negativo exportado com sucesso.');
  }
}
