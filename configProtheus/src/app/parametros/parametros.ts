import { Component, OnInit, ChangeDetectionStrategy, signal, computed, inject, ChangeDetectorRef, ViewChild } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule, ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { 
  PoPageModule, 
  PoTableModule, 
  PoTableColumn, 
  PoLoadingModule, 
  PoInfoModule, 
  PoFieldModule,
  PoButtonModule,
  PoBreadcrumb,
  PoModalModule,
  PoModalComponent,
  PoModalAction,
  PoTableAction,
  PoNotificationService,
  PoDialogService
} from '@po-ui/ng-components';
import { ParametrosService, ParametroRegistro } from '../a_services/parametros.service';
import { finalize } from 'rxjs/operators';

@Component({
  selector: 'app-parametros',
  imports: [
    CommonModule, 
    FormsModule, 
    ReactiveFormsModule,
    PoPageModule, 
    PoTableModule, 
    PoLoadingModule, 
    PoInfoModule, 
    PoFieldModule,
    PoButtonModule,
    PoModalModule
  ],
  templateUrl: './parametros.html',
  styleUrls: ['./parametros.css'],
  changeDetection: ChangeDetectionStrategy.OnPush
})
export class ParametrosComponent implements OnInit {
  private readonly service = inject(ParametrosService);
  private readonly cdr = inject(ChangeDetectorRef);
  private readonly fb = inject(FormBuilder);
  private readonly poNotification = inject(PoNotificationService);
  private readonly poDialog = inject(PoDialogService);

  @ViewChild('formModal') formModal!: PoModalComponent;

  // Formulário Reativo
  readonly parametroForm: FormGroup = this.fb.group({
    X6_FIL: [''],
    X6_VAR: ['', [Validators.required, Validators.maxLength(10), Validators.pattern(/^DP_.*$/)]],
    X6_TIPO: ['', [Validators.required, Validators.pattern(/^[CLNcln]$/)]],
    descricaoUnica: ['', [Validators.required, Validators.maxLength(100)]],
    X6_CONTEUD: ['', Validators.required]
  });

  // Estado da Modal e do CRUD
  readonly modalTitle = signal<string>('Incluir Parâmetro');
  readonly tpAcaoOperacao = signal<'I' | 'A' | 'E'>('I');

  // Ações de Linha da Tabela (Alterar e Excluir)
  readonly tableActions: PoTableAction[] = [
    { action: this.onAlterar.bind(this), icon: 'an an-pencil', label: 'Alterar' },
    { action: this.onExcluir.bind(this), icon: 'an an-trash', label: 'Excluir', type: 'danger' }
  ];

  // Ações da Modal de Formulário
  readonly salvarAction: PoModalAction = {
    action: () => this.efetuarSalvamento(),
    label: 'Salvar'
  };

  readonly cancelarAction: PoModalAction = {
    action: () => this.fecharModal(),
    label: 'Cancelar'
  };

  readonly breadcrumb: PoBreadcrumb = {
    items: [
      { label: 'Home', link: '/' },
      { label: 'Parâmetros' }
    ]
  };

  // State Signals
  readonly registros = signal<ParametroRegistro[]>([]);
  readonly isLoading = signal<boolean>(false);
  readonly errorMessage = signal<string>('');
  readonly searchFilter = signal<string>('');
  readonly descricaoUnicaValue = signal<string>('');
  readonly sortColumn = signal<string>('');
  readonly sortAscending = signal<boolean>(true);

  readonly descParte1 = computed(() => {
    return this.descricaoUnicaValue().substring(0, 50);
  });

  readonly descParte2 = computed(() => {
    return this.descricaoUnicaValue().substring(50, 100);
  });
  
  // Paginação
  readonly currentPage = signal<number>(1);
  readonly pageSize = 10;

  // Colunas da Tabela mapeando todos os campos pedidos
  readonly columns: PoTableColumn[] = [
    { property: 'X6_VAR', label: 'Variável', width: '20%', sortable: true },
    { property: 'X6_TIPO', label: 'Tipo', width: '8%', sortable: true },
    { property: 'X6_DESCRIC', label: 'Descrição Parte 1', width: '28%', sortable: true },
    { property: 'X6_DESC1', label: 'Descrição Parte 2', width: '24%', sortable: true },
    { property: 'X6_CONTEUD', label: 'Conteúdo', width: '12%', sortable: true },
    { property: 'X6_FIL', label: 'Filial', width: '8%' }
  ];

  // Filtro computado ultra rápido e reativo por múltiplos campos
  readonly filteredRegistros = computed(() => {
    const rawFilter = this.searchFilter();
    const data = this.registros();

    if (!rawFilter) return data;
    
    const filter = rawFilter.toLowerCase().trim();

    return data.filter(item => 
      (item.X6_VAR && item.X6_VAR.toLowerCase().includes(filter)) ||
      (item.X6_DESCRIC && item.X6_DESCRIC.toLowerCase().includes(filter)) ||
      (item.X6_DESC1 && item.X6_DESC1.toLowerCase().includes(filter)) ||
      (item.X6_CONTEUD && item.X6_CONTEUD.toLowerCase().includes(filter))
    );
  });

  // Registros ordenados a partir da lista filtrada
  readonly sortedRegistros = computed(() => {
    const data = [...this.filteredRegistros()];
    const col = this.sortColumn();
    const asc = this.sortAscending();

    if (!col) return data;

    return data.sort((a: any, b: any) => {
      const valA = a[col] ? String(a[col]).toLowerCase() : '';
      const valB = b[col] ? String(b[col]).toLowerCase() : '';

      if (valA < valB) return asc ? -1 : 1;
      if (valA > valB) return asc ? 1 : -1;
      return 0;
    });
  });

  // Registros paginados para exibição (10 por página)
  readonly paginatedRegistros = computed(() => {
    const startIndex = (this.currentPage() - 1) * this.pageSize;
    return this.sortedRegistros().slice(startIndex, startIndex + this.pageSize);
  });

  // Total de páginas computado
  readonly totalPages = computed(() => {
    return Math.ceil(this.filteredRegistros().length / this.pageSize) || 1;
  });

  ngOnInit() {
    this.loadData();
    
    // Atualiza a model em tempo de digitação para maiúsculas (UpperCase)
    this.parametroForm.get('X6_VAR')?.valueChanges.subscribe(val => {
      if (val && val !== val.toUpperCase()) {
        this.parametroForm.get('X6_VAR')?.setValue(val.toUpperCase(), { emitEvent: false });
      }
    });

    this.parametroForm.get('X6_TIPO')?.valueChanges.subscribe(val => {
      if (val && val !== val.toUpperCase()) {
        this.parametroForm.get('X6_TIPO')?.setValue(val.toUpperCase(), { emitEvent: false });
      }
    });

    this.parametroForm.get('descricaoUnica')?.valueChanges.subscribe(val => {
      this.descricaoUnicaValue.set(val || '');
    });
  }

  loadData() {
    this.isLoading.set(true);
    this.errorMessage.set('');
    
    this.service.getParametros().pipe(
      finalize(() => {
        this.isLoading.set(false);
        setTimeout(() => {
          this.cdr.detectChanges();
        }, 50);
      })
    ).subscribe({
      next: (data) => {
        this.registros.set(data);
        this.currentPage.set(1);
        setTimeout(() => {
          this.cdr.detectChanges();
        }, 50);
      },
      error: (err) => {
        console.error(err);
        this.errorMessage.set(
          'Falha ao carregar parâmetros. O lote de 12k+ registros falhou ao ser baixado ou processado da Nuvem Protheus.'
        );
        setTimeout(() => {
          this.cdr.detectChanges();
        }, 50);
      }
    });
  }

  onFilterChange(value: string) {
    this.searchFilter.set(value || '');
    this.currentPage.set(1); // Redefine para a primeira página ao filtrar
  }

  onSort(event: any) {
    if (!event || !event.column) return;
    this.sortColumn.set(event.column.property || '');
    this.sortAscending.set(event.type === 'asc');
    this.currentPage.set(1);
  }

  prevPage() {
    if (this.currentPage() > 1) {
      this.currentPage.update(page => page - 1);
    }
  }

  nextPage() {
    if (this.currentPage() < this.totalPages()) {
      this.currentPage.update(page => page + 1);
    }
  }

  // ==========================================
  // Operações de CRUD (Escrita de Dados)
  // ==========================================

  onIncluir() {
    this.modalTitle.set('Incluir Parâmetro');
    this.tpAcaoOperacao.set('I');
    this.parametroForm.reset({
      X6_FIL: '',
      X6_VAR: 'DP_',
      X6_TIPO: '',
      descricaoUnica: '',
      X6_CONTEUD: ''
    });
    this.descricaoUnicaValue.set('');
    // Habilita as chaves primárias na inclusão
    this.parametroForm.get('X6_VAR')?.enable();
    this.formModal.open();

    // Posiciona o foco e o cursor após "DP_"
    setTimeout(() => {
      const container = document.getElementById('campo-x6-var');
      const inputEl = container?.querySelector('input') as HTMLInputElement;
      if (inputEl) {
        inputEl.focus();
        const len = inputEl.value.length;
        inputEl.setSelectionRange(len, len);
      }
    }, 300);
  }

  onAlterar(item: ParametroRegistro) {
    this.modalTitle.set('Alterar Parâmetro');
    this.tpAcaoOperacao.set('A');
    
    const descUnica = (item.X6_DESCRIC || '') + (item.X6_DESC1 || '');
    this.parametroForm.patchValue({
      ...item,
      descricaoUnica: descUnica
    });
    this.descricaoUnicaValue.set(descUnica);
    
    // Desabilita a chave primária na alteração (Padrão Protheus)
    this.parametroForm.get('X6_VAR')?.disable();
    this.formModal.open();
  }

  fecharModal() {
    this.formModal.close();
  }

  efetuarSalvamento() {
    if (this.parametroForm.invalid) {
      this.parametroForm.markAllAsTouched();
      this.poNotification.warning('Por favor, preencha todos os campos obrigatórios.');
      return;
    }

    const formValues = this.parametroForm.getRawValue();
    const descUnica = formValues.descricaoUnica || '';
    
    const x6Descric = descUnica.substring(0, 50);
    const x6Desc1 = descUnica.substring(50, 100);

    const payload = {
      ...formValues,
      X6_VAR: (formValues.X6_VAR || '').toUpperCase(),
      X6_TIPO: (formValues.X6_TIPO || '').toUpperCase(),
      X6_DESCRIC: x6Descric,
      X6_DESC1: x6Desc1
    };
    delete payload.descricaoUnica;

    const acao = this.tpAcaoOperacao();
    this.isLoading.set(true);

    this.service.salvarParametro(payload, acao).subscribe({
      next: () => {
        this.isLoading.set(false);
        this.fecharModal();
        this.poNotification.success(
          acao === 'I' ? 'Parâmetro incluído com sucesso!' : 'Parâmetro alterado com sucesso!'
        );
        this.loadData();
      },
      error: (err) => {
        this.isLoading.set(false);
        console.error('Erro ao gravar dados do parâmetro:', err);
        this.poNotification.error('Não foi possível gravar o parâmetro. Verifique a API ou tente novamente.');
        setTimeout(() => {
          this.cdr.detectChanges();
        }, 50);
      }
    });
  }

  onExcluir(item: ParametroRegistro) {
    this.poDialog.confirm({
      title: 'Confirmação de Exclusão',
      message: `Tem certeza que deseja excluir o parâmetro "${item.X6_VAR}"?`,
      confirm: () => this.efetuarExclusao(item),
      cancel: () => {}
    });
  }

  private efetuarExclusao(item: ParametroRegistro) {
    this.isLoading.set(true);
    this.service.salvarParametro(item, 'E').subscribe({
      next: () => {
        this.isLoading.set(false);
        this.poNotification.success('Parâmetro excluído com sucesso!');
        this.loadData();
      },
      error: (err) => {
        this.isLoading.set(false);
        console.error('Erro ao excluir parâmetro:', err);
        this.poNotification.error('Não foi possível excluir o parâmetro. Verifique a API ou tente novamente.');
        setTimeout(() => {
          this.cdr.detectChanges();
        }, 50);
      }
    });
  }
}
