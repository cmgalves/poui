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
import { CommonModule, DecimalPipe } from '@angular/common';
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
  PoTagType,
  PoWidgetModule,
} from '@po-ui/ng-components';
import { FinanceiroService, ClienteFinFatItem } from '../../services/financeiro.service';

@Component({
  selector: 'app-posicao-clientes',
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
  templateUrl: './posicao-clientes.component.html',
  styleUrls: ['./posicao-clientes.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
  providers: [DecimalPipe],
})
export class PosicaoClientesComponent implements OnInit {
  readonly financeiroService = inject(FinanceiroService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly cdr = inject(ChangeDetectorRef);

  readonly PoTagType = PoTagType;

  // Definição das colunas para a pesquisa F3 (po-lookup)
  readonly lookupColumns: Array<any> = [
    { property: 'codigo', label: 'Código', width: '120px' },
    { property: 'nome', label: 'Razão Social' },
    { property: 'loja', label: 'Loja', width: '80px' },
  ];

  // Signals do serviço de dados
  readonly clientes = this.financeiroService.clientesSignal;
  readonly loading = this.financeiroService.loadingSignal;
  readonly error = this.financeiroService.errorSignal;
  readonly apiOnline = this.financeiroService.apiOnlineSignal;

  // Sinais dos cadastros de clientes da API
  readonly clientesCadastrados = this.financeiroService.clientesCadastradosSignal;

  // Filtro do cliente a pesquisar na API
  readonly searchClienteId = signal<string>('002287');

  // Paginação e Busca reativas
  readonly currentPage = signal<number>(1);
  readonly itemsPerPage = signal<number>(15);
  readonly searchTerm = signal<string>('');
  readonly sortColumn = signal<string>('');
  readonly sortType = signal<'ascending' | 'descending' | null>(null);

  // Definição das colunas da tabela PO UI baseadas na API real
  readonly columns: PoTableColumn[] = [
    { property: 'FILIAL_NF', label: 'Filial NF', type: 'string', width: '80px' },
    { property: 'NUM_NF', label: 'Nº Nota', type: 'string', width: '120px' },
    { property: 'SERIE_NF', label: 'Série', type: 'string', width: '80px' },
    { property: 'EMISSAO_NF', label: 'Emissão NF', type: 'date', width: '110px' },
    { property: 'VL_BRUTO_NF', label: 'Vlr. Bruto NF', type: 'currency', format: 'BRL' },
    { property: 'VL_MERC_NF', label: 'Vlr. Merc. NF', type: 'currency', format: 'BRL' },
    { property: 'PREFIXO_TIT', label: 'Prefixo', type: 'string', width: '80px' },
    { property: 'NUM_TIT', label: 'Nº Título', type: 'string', width: '120px' },
    { property: 'PARCELA_TIT', label: 'Parcela', type: 'string', width: '80px' },
    { property: 'TIPO_TIT', label: 'Tipo Tít.', type: 'string', width: '80px' },
    { property: 'EMISSAO_TIT', label: 'Emissão Tít.', type: 'date', width: '110px' },
    { property: 'VENCTO_REAL_TIT', label: 'Vcto. Real', type: 'date', width: '110px' },
    { property: 'VL_ORIGINAL_TIT', label: 'Vlr. Original', type: 'currency', format: 'BRL' },
    { property: 'SALDO_ABERTO_TIT', label: 'Saldo Aberto', type: 'currency', format: 'BRL' },
    {
      property: 'SITUACAO_TIT',
      label: 'Situação',
      type: 'label',
      width: '120px',
      labels: [
        { value: 'BAIXADO', color: 'color-11', label: 'Baixado' },
        { value: 'ABERTO', color: 'color-08', label: 'Aberto' },
        { value: 'EM ABERTO', color: 'color-08', label: 'Aberto' },
      ],
    },
    { property: 'VL_BAIXADO_PRINCIPAL', label: 'Vlr. Baixado', type: 'currency', format: 'BRL' },
    { property: 'VL_DECRESCIMOS', label: 'Vlr. Descontos', type: 'currency', format: 'BRL' },
    { property: 'VL_ACRESCIMOS', label: 'Vlr. Acréscimos', type: 'currency', format: 'BRL' },
    { property: 'VL_COMPENSADO', label: 'Vlr. Compensado', type: 'currency', format: 'BRL' },
    { property: 'VL_DEVOLVIDO', label: 'Vlr. Devolvido', type: 'currency', format: 'BRL' },
    { property: 'NOTAS_DEVOLUCAO', label: 'Notas Devolução', type: 'string' },
  ];

  // Dados filtrados localmente
  readonly clientesFiltrados = computed(() => {
    const query = this.searchTerm().toLowerCase().trim();
    const allClientes = this.clientes();
    const sortBy = this.sortColumn();
    const sortDir = this.sortType();

    let result = [...allClientes];

    // Filtragem local por número de nota, número de título ou situação
    if (query) {
      result = result.filter((c) => {
        return (
          c.NUM_NF.toLowerCase().includes(query) ||
          c.NUM_TIT.toLowerCase().includes(query) ||
          c.SITUACAO_TIT.toLowerCase().includes(query) ||
          c.NOME_CLIENTE.toLowerCase().includes(query)
        );
      });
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

  // Dados paginados para a po-table
  readonly pagedItems = computed(() => {
    const data = this.clientesFiltrados();
    const page = this.currentPage();
    const limit = this.itemsPerPage();
    const startIndex = (page - 1) * limit;
    return data.slice(startIndex, startIndex + limit);
  });

  readonly totalPages = computed(() => {
    const total = this.clientesFiltrados().length;
    return Math.max(1, Math.ceil(total / this.itemsPerPage()));
  });

  readonly totalItems = computed(() => this.clientesFiltrados().length);

  // Registro de base do cliente (pega o primeiro registro retornado)
  readonly activeCliente = computed(() => this.clientes()[0] ?? null);

  readonly nomeCliente = computed(() => this.activeCliente()?.NOME_CLIENTE ?? 'Nenhum cliente selecionado');
  readonly lojaCliente = computed(() => this.activeCliente()?.LOJA_CLIENTE ?? '');
  readonly codigoCliente = computed(() => this.activeCliente()?.COD_CLIENTE ?? '');

  // KPIs consolidados a partir da lista total de títulos do cliente
  readonly totalFaturado = computed(() => {
    // Para evitar duplicidade de faturamento caso haja parcelas da mesma nota,
    // podemos somar os valores das notas agrupadas de forma única ou a soma dos títulos originais.
    // Usaremos a soma de títulos originais que reflete a movimentação financeira total lançada.
    return this.clientes().reduce((acc, c) => acc + c.VL_ORIGINAL_TIT, 0);
  });

  readonly saldoDuplicatas = computed(() => {
    return this.clientes().reduce((acc, c) => acc + c.SALDO_ABERTO_TIT, 0);
  });

  readonly titulosVencidos = computed(() => {
    const todayStr = new Date().toISOString().substring(0, 10);
    return this.clientes().reduce((acc, c) => {
      if (c.SITUACAO_TIT !== 'BAIXADO' && c.VENCTO_REAL_TIT && c.VENCTO_REAL_TIT < todayStr) {
        return acc + c.SALDO_ABERTO_TIT;
      }
      return acc;
    }, 0);
  });

  readonly titulosVencer = computed(() => {
    const todayStr = new Date().toISOString().substring(0, 10);
    return this.clientes().reduce((acc, c) => {
      if (c.SITUACAO_TIT !== 'BAIXADO' && c.VENCTO_REAL_TIT && c.VENCTO_REAL_TIT >= todayStr) {
        return acc + c.SALDO_ABERTO_TIT;
      }
      return acc;
    }, 0);
  });

  readonly maiorAtraso = computed(() => {
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    let maxDays = 0;

    this.clientes().forEach((c) => {
      if (c.SITUACAO_TIT !== 'BAIXADO' && c.VENCTO_REAL_TIT) {
        const parts = c.VENCTO_REAL_TIT.split('-');
        if (parts.length === 3) {
          const due = new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]));
          due.setHours(0, 0, 0, 0);
          const diffTime = today.getTime() - due.getTime();
          const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
          if (diffDays > maxDays) {
            maxDays = diffDays;
          }
        }
      }
    });

    return maxDays;
  });

  constructor() {
    effect(() => {
      this.clientesFiltrados();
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
    this.financeiroService.loadClientesCadastrados().subscribe(() => {
      const list = this.clientesCadastrados();
      if (list.length > 0) {
        const defaultClient = list.find((c) => c.codigo === '002287') || list[0];
        this.searchClienteId.set(defaultClient.codigo);
      }
      this.onRefresh();
    });
  }

  onClienteSelected(event: any): void {
    if (event) {
      const code = typeof event === 'object' ? event.codigo : event;
      if (code) {
        this.searchClienteId.set(code);
        this.onRefresh();
      }
    }
  }

  onRefresh(): void {
    this.currentPage.set(1);
    const code = this.searchClienteId();
    if (!code) {
      this.poNotification.error('Código do cliente deve ser informado para a busca.');
      return;
    }
    this.financeiroService.loadPosicaoClientes(code);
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
    const data = this.clientesFiltrados();
    if (data.length === 0) {
      this.poNotification.warning('Nenhum dado disponível para exportação.');
      return;
    }

    const headers = [
      'Filial NF',
      'Nº Nota',
      'Série',
      'Emissão NF',
      'Vlr. Bruto NF',
      'Vlr. Merc. NF',
      'Prefixo Tít.',
      'Nº Título',
      'Parcela',
      'Tipo Tít.',
      'Emissão Tít.',
      'Vcto. Real',
      'Vlr. Original',
      'Saldo Aberto',
      'Situação',
      'Vlr. Baixado',
      'Vlr. Descontos',
      'Vlr. Acréscimos',
      'Vlr. Compensado',
      'Vlr. Devolvido',
      'Notas Devolução',
    ];

    let xml = `<?xml version="1.0" encoding="utf-8"?>
<?mso-application progid="Excel.Sheet"?>
<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet"
 xmlns:o="urn:schemas-microsoft-com:office:office"
 xmlns:x="urn:schemas-microsoft-com:office:excel"
 xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet"
 xmlns:html="http://www.w3.org/TR/REC-html40">
 <Worksheet ss:Name="Posicao Clientes FinFat">
  <Table>
    <Row>`;

    headers.forEach((header) => {
      xml += `<Cell><Data ss:Type="String">${header}</Data></Cell>`;
    });
    xml += `</Row>`;

    data.forEach((c) => {
      const eNfStr = c.EMISSAO_NF ? c.EMISSAO_NF.substring(0, 10) : '';
      const eTiStr = c.EMISSAO_TIT ? c.EMISSAO_TIT.substring(0, 10) : '';
      const vRtStr = c.VENCTO_REAL_TIT ? c.VENCTO_REAL_TIT.substring(0, 10) : '';

      xml += `
    <Row>
      <Cell><Data ss:Type="String">${this.escapeXml(c.FILIAL_NF)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(c.NUM_NF)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(c.SERIE_NF)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(eNfStr)}</Data></Cell>
      <Cell><Data ss:Type="Number">${c.VL_BRUTO_NF}</Data></Cell>
      <Cell><Data ss:Type="Number">${c.VL_MERC_NF}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(c.PREFIXO_TIT)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(c.NUM_TIT)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(c.PARCELA_TIT)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(c.TIPO_TIT)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(eTiStr)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(vRtStr)}</Data></Cell>
      <Cell><Data ss:Type="Number">${c.VL_ORIGINAL_TIT}</Data></Cell>
      <Cell><Data ss:Type="Number">${c.SALDO_ABERTO_TIT}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(c.SITUACAO_TIT)}</Data></Cell>
      <Cell><Data ss:Type="Number">${c.VL_BAIXADO_PRINCIPAL}</Data></Cell>
      <Cell><Data ss:Type="Number">${c.VL_DECRESCIMOS}</Data></Cell>
      <Cell><Data ss:Type="Number">${c.VL_ACRESCIMOS}</Data></Cell>
      <Cell><Data ss:Type="Number">${c.VL_COMPENSADO}</Data></Cell>
      <Cell><Data ss:Type="Number">${c.VL_DEVOLVIDO}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(c.NOTAS_DEVOLUCAO)}</Data></Cell>
    </Row>`;
    });

    xml += `
  </Table>
 </Worksheet>
</Workbook>`;

    const blob = new Blob([xml], { type: 'application/vnd.ms-excel;charset=utf-8;' });
    const url = window.URL.createObjectURL(blob);
    const link = document.createElement('a');

    link.href = url;
    link.setAttribute('download', `posicao_clientes_fin_fat.xls`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    this.poNotification.success('Posição de Clientes exportada com sucesso em Excel (.xls).');
  }

  private escapeXml(unsafe: string): string {
    if (!unsafe) return '';
    return unsafe.replace(/[<>&'"]/g, (c) => {
      switch (c) {
        case '<':
          return '&lt;';
        case '>':
          return '&gt;';
        case '&':
          return '&amp;';
        case "'":
          return '&apos;';
        case '"':
          return '&quot;';
        default:
          return c;
      }
    });
  }
}
