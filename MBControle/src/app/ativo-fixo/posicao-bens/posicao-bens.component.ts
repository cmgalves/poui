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
  PoWidgetModule,
} from '@po-ui/ng-components';
import { AtivoFixoService, BemItem } from '../../services/ativo-fixo.service';

@Component({
  selector: 'app-posicao-bens',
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
  templateUrl: './posicao-bens.component.html',
  styleUrls: ['./posicao-bens.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
  providers: [DecimalPipe],
})
export class PosicaoBensComponent implements OnInit {
  private readonly ativoFixoService = inject(AtivoFixoService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly cdr = inject(ChangeDetectorRef);

  // Signals do serviço de dados
  readonly bens = this.ativoFixoService.bensSignal;
  readonly loading = this.ativoFixoService.loadingSignal;
  readonly error = this.ativoFixoService.errorSignal;
  readonly apiOnline = this.ativoFixoService.apiOnlineSignal;

  // Paginação e Busca reativas
  readonly currentPage = signal<number>(1);
  readonly itemsPerPage = signal<number>(15);
  readonly searchTerm = signal<string>('');
  readonly sortColumn = signal<string>('');
  readonly sortType = signal<'ascending' | 'descending' | null>(null);

  // Definição das colunas da tabela PO UI
  readonly columns: PoTableColumn[] = [
    { property: 'Filial', label: 'Filial', type: 'string' },
    { property: 'Grupo', label: 'Grupo', type: 'string' },
    { property: 'Codigo_Base', label: 'Código Base', type: 'string' },
    { property: 'Item', label: 'Item', type: 'string' },
    { property: 'Descricao', label: 'Descrição', type: 'string' },
    { property: 'Data_Aquisicao', label: 'Aquisição', type: 'date' },
    { property: 'Placa', label: 'Placa/Patrimônio', type: 'string' },
    { property: 'Nota_Fiscal', label: 'Nota Fiscal', type: 'string' },
    { property: 'Serie', label: 'Série', type: 'string' },
    { property: 'Data_Baixa_Date', label: 'Data Baixa', type: 'date' },
    { property: 'Conta_Contabil', label: 'Conta Contábil', type: 'string' },
    { property: 'Conta_Depreciacao', label: 'Conta Depreciação', type: 'string' },
    { property: 'Centro_Custo', label: 'Centro de Custo', type: 'string' },
    { property: 'Centro_Custo_Depreciacao', label: 'CC Depreciação', type: 'string' },
    { property: 'Tipo_Depreciacao', label: 'Tipo Depreciação', type: 'string' },
    { property: 'Conta_Depr_Acumulada', label: 'Conta Depr. Acumulada', type: 'string' },
    { property: 'Valor_Principal', label: 'Valor Principal', type: 'currency', format: 'BRL' },
    { property: 'Depreciacao_Periodo', label: 'Deprec. Período', type: 'currency', format: 'BRL' },
    { property: 'Valor_Depreciado', label: 'Valor Depreciado', type: 'currency', format: 'BRL' },
    { property: 'Saldo_Residual', label: 'Saldo Residual', type: 'currency', format: 'BRL' },
    { property: 'Data_bloqueio', label: 'Data Bloqueio', type: 'date' },
  ];

  // Filtro de busca reativo (por descrição, código base, grupo ou placa) e ordenação
  readonly bensFiltrados = computed(() => {
    const query = this.searchTerm().toLowerCase().trim();
    const allBens = this.bens();
    const sortBy = this.sortColumn();
    const sortDir = this.sortType();

    let result = [...allBens];

    // Filtragem por termo de busca
    if (query) {
      result = result.filter((b) => {
        return (
          b.Descricao.toLowerCase().includes(query) ||
          b.Codigo_Base.toLowerCase().includes(query) ||
          b.Grupo.toLowerCase().includes(query) ||
          b.Placa.toLowerCase().includes(query)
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
    const data = this.bensFiltrados();
    const page = this.currentPage();
    const limit = this.itemsPerPage();
    const startIndex = (page - 1) * limit;
    return data.slice(startIndex, startIndex + limit);
  });

  readonly totalPages = computed(() => {
    const total = this.bensFiltrados().length;
    return Math.max(1, Math.ceil(total / this.itemsPerPage()));
  });

  readonly totalItems = computed(() => this.bensFiltrados().length);

  // KPIs calculados com base nos registros filtrados
  readonly totalBensValidos = computed(() => this.bensFiltrados().length);

  readonly totalValorPrincipal = computed(() => {
    return this.bensFiltrados().reduce((acc, curr) => acc + curr.Valor_Principal, 0);
  });

  readonly totalSaldoResidual = computed(() => {
    return this.bensFiltrados().reduce((acc, curr) => acc + curr.Saldo_Residual, 0);
  });

  constructor() {
    // Efeito para notificar erros da API e forçar detecção OnPush
    effect(() => {
      this.bensFiltrados();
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
    this.ativoFixoService.loadBens();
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
    const data = this.bensFiltrados();
    if (data.length === 0) {
      this.poNotification.warning('Nenhum dado disponível para exportação.');
      return;
    }

    const headers = [
      'Filial',
      'Grupo',
      'Código Base',
      'Item',
      'Descrição',
      'Data Aquisição',
      'Placa/Patrimônio',
      'Nota Fiscal',
      'Série',
      'Data Baixa',
      'Conta Contábil',
      'Conta Depreciação',
      'Centro de Custo',
      'CC Depreciação',
      'Tipo Depreciação',
      'Conta Depr. Acumulada',
      'Valor Principal',
      'Depreciação Período',
      'Valor Depreciado',
      'Saldo Residual',
      'Data Bloqueio',
    ];

    let xml = `<?xml version="1.0" encoding="utf-8"?>
<?mso-application progid="Excel.Sheet"?>
<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet"
 xmlns:o="urn:schemas-microsoft-com:office:office"
 xmlns:x="urn:schemas-microsoft-com:office:excel"
 xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet"
 xmlns:html="http://www.w3.org/TR/REC-html40">
 <Worksheet ss:Name="Posicao de Bens">
  <Table>
    <Row>`;

    headers.forEach((header) => {
      xml += `<Cell><Data ss:Type="String">${header}</Data></Cell>`;
    });
    xml += `</Row>`;

    data.forEach((b) => {
      const aqStr = b.Data_Aquisicao ? b.Data_Aquisicao.substring(0, 10) : '';
      const bxStr = b.Data_Baixa_Date ? b.Data_Baixa_Date.substring(0, 10) : '';
      const blqStr = b.Data_bloqueio ? b.Data_bloqueio.substring(0, 10) : '';
      xml += `
    <Row>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Filial)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Grupo)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Codigo_Base)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Item)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Descricao)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(aqStr)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Placa)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Nota_Fiscal)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Serie)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(bxStr)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Conta_Contabil)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Conta_Depreciacao)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Centro_Custo)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Centro_Custo_Depreciacao)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Tipo_Depreciacao)}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(b.Conta_Depr_Acumulada)}</Data></Cell>
      <Cell><Data ss:Type="Number">${b.Valor_Principal}</Data></Cell>
      <Cell><Data ss:Type="Number">${b.Depreciacao_Periodo}</Data></Cell>
      <Cell><Data ss:Type="Number">${b.Valor_Depreciado}</Data></Cell>
      <Cell><Data ss:Type="Number">${b.Saldo_Residual}</Data></Cell>
      <Cell><Data ss:Type="String">${this.escapeXml(blqStr)}</Data></Cell>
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
    link.setAttribute('download', `posicao_bens_ativo_fixo.xls`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    this.poNotification.success('Posição dos Bens exportada com sucesso em Excel (.xls).');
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
