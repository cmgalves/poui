import {
  Component,
  inject,
  signal,
  computed,
  ChangeDetectionStrategy,
  ChangeDetectorRef,
  effect,
  viewChild,
  OnInit,
} from '@angular/core';
import { CommonModule } from '@angular/common';
import {
  FormBuilder,
  FormGroup,
  FormsModule,
  ReactiveFormsModule,
  Validators,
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
  PoTableAction,
  PoModalModule,
  PoModalComponent,
  PoDialogService,
  PoChartModule,
  PoChartSerie,
  PoChartType,
} from '@po-ui/ng-components';
import { MaoDeObra, MaoDeObraService, CC_OPTIONS } from '../services/mao-de-obra.service';

@Component({
  selector: 'app-mao-de-obra',
  imports: [
    CommonModule,
    FormsModule,
    ReactiveFormsModule,
    PoPageModule,
    PoButtonModule,
    PoFieldModule,
    PoContainerModule,
    PoLoadingModule,
    PoDividerModule,
    PoTableModule,
    PoModalModule,
    PoChartModule,
  ],
  templateUrl: './mao-de-obra.component.html',
  styleUrls: ['./mao-de-obra.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class MaoDeObraComponent implements OnInit {
  private readonly mdoService = inject(MaoDeObraService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly poDialog = inject(PoDialogService);
  private readonly fb = inject(FormBuilder);
  private readonly cdr = inject(ChangeDetectorRef);

  // Referência do modal usando as funções reativas do Angular (Signals)
  readonly modalElement = viewChild<PoModalComponent>('mdoModal');

  // Formulário Reativo para o cadastro
  readonly mdoForm: FormGroup;

  // Estado local para controle do modal
  readonly isEditMode = signal<boolean>(false);

  // Exposição dos signals do serviço
  readonly items = this.mdoService.itemsSignal;
  readonly loading = this.mdoService.loadingSignal;
  readonly error = this.mdoService.errorSignal;
  readonly apiOnline = this.mdoService.apiOnlineSignal;

  // Opções estritas de Centro de Custo para o po-select
  readonly ccOptions = CC_OPTIONS;

  // Filtros locais e paginação
  readonly searchTerm = signal<string>('');
  readonly sortColumn = signal<string>('');
  readonly sortType = signal<'ascending' | 'descending' | null>(null);
  readonly currentPage = signal<number>(1);
  readonly itemsPerPage = signal<number>(10);

  // Definição das colunas da tabela (utilizando ccLabel para exibir a descrição formatada)
  readonly columns: PoTableColumn[] = [
    { property: 'chave', label: 'Código', width: '100px', type: 'string' },
    { property: 'ccLabel', label: 'Centro de Custo / Descrição', width: '350px', type: 'string' },
    { property: 'data01', label: 'Vigência', width: '150px', type: 'date', format: 'dd/MM/yyyy' },
    { property: 'vlr01', label: 'Custo Total', width: '150px', type: 'number', format: '1.2-2' },
    {
      property: 'vlr02',
      label: 'Horas Disponíveis',
      width: '150px',
      type: 'number',
      format: '1.2-2',
    },
    { property: 'vlr03', label: 'Custo por Hora', width: '150px', type: 'number', format: '1.2-5' },
  ];

  // Ações de linha da tabela
  readonly actions: PoTableAction[] = [
    {
      label: 'Alterar',
      icon: 'an an-pencil-simple',
      action: (item: MaoDeObra) => this.openEditModal(item),
    },
    {
      label: 'Excluir',
      icon: 'an an-trash-simple',
      type: 'danger',
      action: (item: MaoDeObra) => this.confirmDelete(item),
    },
  ];

  // Computed signal que aplica filtros e ordenação na lista de Mão de Obra
  readonly filteredItems = computed(() => {
    const rawItems = this.items();
    const query = this.searchTerm().toLowerCase().trim();
    const sortBy = this.sortColumn();
    const sortDir = this.sortType();

    let result = [...rawItems];

    // Filtro de pesquisa (Código, CC ou Descrição formatada)
    if (query) {
      result = result.filter(
        (item) =>
          item.chave.toLowerCase().includes(query) ||
          item.txt01.toLowerCase().includes(query) ||
          (item.ccLabel || '').toLowerCase().includes(query),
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
    } else {
      // Ordenação padrão por código
      result.sort((a, b) => a.chave.localeCompare(b.chave));
    }

    return result;
  });

  // Computed signal para obter a fatia paginada
  readonly pagedItems = computed(() => {
    const items = this.filteredItems();
    const page = this.currentPage();
    const limit = this.itemsPerPage();

    const startIndex = (page - 1) * limit;
    const endIndex = startIndex + limit;

    return items.slice(startIndex, endIndex);
  });

  // Computed signal para total de páginas
  readonly totalPages = computed(() => {
    const totalItems = this.filteredItems().length;
    const limit = this.itemsPerPage();
    return Math.max(1, Math.ceil(totalItems / limit));
  });

  // Gráficos Analíticos
  readonly chartTypeColumn = PoChartType.Column;
  readonly chartTypeLine = PoChartType.Line;

  // Computed signal para obter a lista cronológica ordenada de meses (categorias do gráfico)
  readonly chartCategories = computed<string[]>(() => {
    const rawItems = this.items();
    if (rawItems.length === 0) return [];

    // Extrai o ano e o mês no formato AAAA-MM
    const meses = rawItems.map((item) => item.data01.substring(0, 7));
    // Remove duplicados e ordena cronologicamente
    const mesesUnicos = Array.from(new Set(meses)).sort();

    // Formata para exibição (MM/AAAA)
    return mesesUnicos.map((mes) => {
      const parts = mes.split('-');
      return parts.length === 2 ? `${parts[1]}/${parts[0]}` : mes;
    });
  });

  // Computed signal para as séries do Gráfico 1: Custo Total
  readonly chartSeriesCustoTotal = computed<PoChartSerie[]>(() => {
    const rawItems = this.items();
    const categories = this.chartCategories();
    if (rawItems.length === 0 || categories.length === 0) return [];

    // Categorias no formato original AAAA-MM para fazer a correspondência segura de dados
    const mesesAAAAMM = Array.from(
      new Set(rawItems.map((item) => item.data01.substring(0, 7))),
    ).sort();

    return CC_OPTIONS.map((cc) => {
      const dataPoints = mesesAAAAMM.map((mes) => {
        // Encontra todos os registros desse CC no mês e soma
        const matches = rawItems.filter(
          (item) => item.txt01 === cc.value && item.data01.startsWith(mes),
        );
        return matches.reduce((sum, item) => sum + item.vlr01, 0);
      });

      return {
        label: cc.label,
        data: dataPoints,
      };
    });
  });

  // Computed signal para o Gráfico 2: Custo por Hora - MOD30101
  readonly chartSeriesCustoHoraMOD30101 = computed<PoChartSerie[]>(() => {
    const rawItems = this.items();
    const categories = this.chartCategories();
    if (rawItems.length === 0 || categories.length === 0) return [];

    const mesesAAAAMM = Array.from(
      new Set(rawItems.map((item) => item.data01.substring(0, 7))),
    ).sort();

    const cc = CC_OPTIONS.find((o) => o.value === 'MOD30101');
    if (!cc) return [];

    const dataPoints = mesesAAAAMM.map((mes) => {
      const matches = rawItems.filter(
        (item) => item.txt01 === cc.value && item.data01.startsWith(mes),
      );
      if (matches.length === 0) return 0;
      matches.sort((a, b) => b.chave.localeCompare(a.chave));
      return matches[0].vlr03;
    });

    return [
      {
        label: cc.label,
        data: dataPoints,
      },
    ];
  });

  // Computed signal para o Gráfico 3: Custo por Hora - MOD10204
  readonly chartSeriesCustoHoraMOD10204 = computed<PoChartSerie[]>(() => {
    const rawItems = this.items();
    const categories = this.chartCategories();
    if (rawItems.length === 0 || categories.length === 0) return [];

    const mesesAAAAMM = Array.from(
      new Set(rawItems.map((item) => item.data01.substring(0, 7))),
    ).sort();

    const cc = CC_OPTIONS.find((o) => o.value === 'MOD10204');
    if (!cc) return [];

    const dataPoints = mesesAAAAMM.map((mes) => {
      const matches = rawItems.filter(
        (item) => item.txt01 === cc.value && item.data01.startsWith(mes),
      );
      if (matches.length === 0) return 0;
      matches.sort((a, b) => b.chave.localeCompare(a.chave));
      return matches[0].vlr03;
    });

    return [
      {
        label: cc.label,
        data: dataPoints,
      },
    ];
  });

  constructor() {
    // Inicialização do Formulário Reativo contendo apenas as informações essenciais editáveis
    this.mdoForm = this.fb.group({
      filial: ['01'],
      tabela: ['MO'],
      chave: ['', [Validators.required, Validators.maxLength(3)]],
      txt01: ['', [Validators.required]], // Código do Centro de Custo
      data01: ['', Validators.required],
      vlr01: [0, [Validators.required, Validators.min(0)]], // Custo Total
    });

    // Efeito para sincronizar com alterações OnPush
    effect(() => {
      this.items();
      this.loading();
      this.error();
      this.apiOnline();
      this.cdr.markForCheck();
    });
  }

  ngOnInit(): void {
    // Sincroniza em background de forma silenciosa com a API remota do Protheus
    this.mdoService.loadItems();
  }

  // Ações do rodapé do modal
  readonly modalPrimaryAction = {
    label: 'Salvar',
    action: () => this.onSave(),
  };

  readonly modalSecondaryAction = {
    label: 'Cancelar',
    action: () => this.closeModal(),
  };

  // Pesquisa
  onSearchChange(value: string): void {
    this.searchTerm.set(value);
    this.currentPage.set(1);
  }

  // Ordenação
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

  // Navegação de página
  onPageChange(page: number): void {
    this.currentPage.set(page);
  }

  // Recarregar os dados do backend (forçado pelo usuário)
  onRefresh(): void {
    this.mdoService.loadItems();
    this.poNotification.success('Cadastro de Mão de Obra atualizado!');
  }

  // Abre modal para inclusão
  openCreateModal(): void {
    this.isEditMode.set(false);

    // Calcula o próximo código somando 1 ao maior código numérico existente
    const currentItems = this.items();
    let maxCode = 0;
    currentItems.forEach((item) => {
      const codeNum = parseInt(item.chave, 10);
      if (!isNaN(codeNum) && codeNum > maxCode) {
        maxCode = codeNum;
      }
    });
    const nextCode = String(maxCode + 1).padStart(3, '0');

    // Busca a data de fechamento atual e calcula o final do mês seguinte
    this.mdoService.getDataFechamentoAtual().subscribe((fecDateStr: string) => {
      let suggestedDate = new Date();
      if (fecDateStr && fecDateStr.length === 8) {
        const year = parseInt(fecDateStr.substring(0, 4), 10);
        const month = parseInt(fecDateStr.substring(4, 6), 10); // 1-indexed

        // Em JavaScript Date, o dia 0 do mês seguinte (month + 1) aponta para o último dia do mês desejado
        suggestedDate = new Date(year, month + 1, 0);
      } else {
        const now = new Date();
        suggestedDate = new Date(now.getFullYear(), now.getMonth() + 2, 0);
      }

      this.mdoForm.reset({
        filial: '01',
        tabela: 'MO',
        chave: nextCode,
        txt01: '',
        data01: this.formatDateToInput(suggestedDate),
        vlr01: 0,
      });

      this.mdoForm.get('chave')?.disable(); // Código desabilitado
      this.modalElement()?.open();
    });
  }

  // Abre modal para alteração
  openEditModal(item: MaoDeObra): void {
    this.isEditMode.set(true);

    // Converte a data de vigência para o formato de input (AAAA-MM-DD)
    const formattedDate = this.formatDateToInput(item.data01);

    this.mdoForm.reset({
      filial: item.filial,
      tabela: 'MO',
      chave: item.chave,
      txt01: item.txt01,
      data01: formattedDate,
      vlr01: item.vlr01,
    });
    this.mdoForm.get('chave')?.disable(); // Chave desabilitada
    this.modalElement()?.open();
  }

  // Fecha o modal
  closeModal(): void {
    this.modalElement()?.close();
  }

  // Salvar formulário
  onSave(): void {
    if (this.mdoForm.invalid) {
      this.poNotification.error('Por favor, preencha todos os campos obrigatórios corretamente.');
      return;
    }

    const formValues = this.mdoForm.getRawValue();
    const originalItem = this.items().find((x) => x.chave === formValues.chave);

    // Mapeamento dos dados. As horas (vlr02) e o custo/hora (vlr03) serão repassados com valores originais ou zero
    // pois a procedure os recalcula e atualiza de forma autônoma.
    const payload: MaoDeObra = {
      filial: formValues.filial,
      tabela: 'MO',
      chave: formValues.chave,
      txt01: formValues.txt01,
      data01: formValues.data01,
      vlr01: Number(formValues.vlr01),
      vlr02: originalItem ? originalItem.vlr02 : 0,
      vlr03: originalItem ? originalItem.vlr03 : 0,
    };

    this.mdoService.saveItem(payload, this.isEditMode()).subscribe((success: boolean) => {
      if (success) {
        this.poNotification.success(
          this.isEditMode()
            ? 'Mão de Obra alterada com sucesso!'
            : 'Mão de Obra incluída com sucesso!',
        );
        this.closeModal();
      } else {
        this.poNotification.error('Erro ao salvar os dados da Mão de Obra.');
      }
    });
  }

  // Diálogo de confirmação de atualização em lote (Procedure tipo U)
  confirmarAtualizacao(): void {
    const items = this.items();
    if (items.length === 0) {
      this.poNotification.warning('Nenhum cadastro de Mão de Obra disponível para atualizar.');
      return;
    }

    // Acha a maior data comparando strings no formato AAAA-MM-DD
    const maxDateStr = items.reduce(
      (max, item) => (item.data01 > max ? item.data01 : max),
      items[0].data01,
    );

    // Filtra os registros que possuem a maior data
    const itemsDaMaiorData = items.filter((item) => item.data01 === maxDateStr);

    // Encontra o registro com a maior chave (último código) entre os da maior data
    const registroMaisRecente = itemsDaMaiorData.reduce((prev, current) => {
      const prevCode = parseInt(prev.chave, 10) || 0;
      const currentCode = parseInt(current.chave, 10) || 0;
      return currentCode > prevCode ? current : prev;
    }, itemsDaMaiorData[0]);

    if (!registroMaisRecente) {
      this.poNotification.error('Não foi possível identificar o registro para atualização.');
      return;
    }

    // Formata a data de AAAA-MM-DD para DD/MM/AAAA para exibição
    const dateParts = maxDateStr.split('-');
    const dataFormatada =
      dateParts.length === 3 ? `${dateParts[2]}/${dateParts[1]}/${dateParts[0]}` : maxDateStr;

    // Formata a data para AAAAMMDD para enviar na API
    const dataAAAAMMDD = maxDateStr.replace(/-/g, '');

    this.poDialog.confirm({
      title: 'Confirmar Atualização de Mão de Obra',
      message: `As mão de obras referente à data: ${dataFormatada} estão todas atualizadas?`,
      confirm: () => {
        this.mdoService
          .atualizarLoteMaoDeObra(
            registroMaisRecente.chave,
            registroMaisRecente.txt01,
            registroMaisRecente.vlr01,
            dataAAAAMMDD,
          )
          .subscribe((success: boolean) => {
            if (success) {
              this.poNotification.success('Mão de Obra atualizada com sucesso!');
            } else {
              this.poNotification.error('Erro ao atualizar a Mão de Obra.');
            }
          });
      },
      cancel: () => {},
    });
  }

  // Diálogo de confirmação de exclusão
  confirmDelete(item: MaoDeObra): void {
    this.poDialog.confirm({
      title: 'Excluir Mão de Obra',
      message: `Tem certeza que deseja excluir o cadastro da Mão de Obra "${item.chave} - ${item.ccLabel || item.txt01}"?`,
      confirm: () => this.onDelete(item.chave),
      cancel: () => {},
    });
  }

  // Exclusão
  private onDelete(chave: string): void {
    this.mdoService.deleteItem(chave).subscribe((success: boolean) => {
      if (success) {
        this.poNotification.success('Mão de Obra excluída com sucesso!');
        if (this.pagedItems().length === 0 && this.currentPage() > 1) {
          this.currentPage.update((p) => p - 1);
        }
      } else {
        this.poNotification.error('Erro ao excluir a Mão de Obra.');
      }
    });
  }

  private formatDateToInput(dateValue: string | Date): string {
    if (!dateValue) return '';

    if (dateValue instanceof Date) {
      const year = dateValue.getFullYear();
      const month = String(dateValue.getMonth() + 1).padStart(2, '0');
      const day = String(dateValue.getDate()).padStart(2, '0');
      return `${year}-${month}-${day}`;
    }

    if (typeof dateValue === 'string') {
      if (dateValue.includes('-')) {
        return dateValue.substring(0, 10);
      }
      if (dateValue.length === 8) {
        // Formato AAAAMMDD
        const year = dateValue.substring(0, 4);
        const month = dateValue.substring(4, 6);
        const day = dateValue.substring(6, 8);
        return `${year}-${month}-${day}`;
      }
    }

    return '';
  }
}
