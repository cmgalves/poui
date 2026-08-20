import { Component, OnInit, ChangeDetectionStrategy, signal, computed, inject, ChangeDetectorRef, ViewChild, DestroyRef } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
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
import { TabelasInternasService, TabelaRegistro } from '../a_services/tabelas-internas.service';
import { finalize } from 'rxjs/operators';

@Component({
  selector: 'app-tabelas-internas',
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
  templateUrl: './tabelas-internas.html',
  styleUrls: ['./tabelas-internas.css'],
  changeDetection: ChangeDetectionStrategy.OnPush
})
export class TabelasInternasComponent implements OnInit {
  private readonly service = inject(TabelasInternasService);
  private readonly cdr = inject(ChangeDetectorRef);
  private readonly fb = inject(FormBuilder);
  private readonly poNotification = inject(PoNotificationService);
  private readonly poDialog = inject(PoDialogService);
  private readonly destroyRef = inject(DestroyRef);

  @ViewChild('formModal') formModal!: PoModalComponent;

  // Formulário Reativo para manipulação premium e tipada
  readonly registroForm: FormGroup = this.fb.group({
    ZX5_FILIAL: [''],
    ZX5_TABELA: ['', Validators.required],
    ZX5_CHAVE: ['', Validators.required],
    ZX5_DESCRI: ['', Validators.required],
    ZX5_MEMO: [''],
    ZX5_DENUME: [0],
    ZX5_TENUME: [0],
    ZX5_TRUFAL: [''],
    ZX5_DECHAR: [''],
    ZX5_TECHAR: [''],
    ZX5_DEDATA: [''],
    ZX5_TEDATA: ['']
  });

  // Estado da Modal e do CRUD
  readonly modalTitle = signal<string>('Incluir Registro');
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
      { label: 'Tabelas Internas' }
    ]
  };

  // State Signals
  readonly registros = signal<TabelaRegistro[]>([]);
  readonly isLoading = signal<boolean>(false);
  readonly errorMessage = signal<string>('');
  readonly searchFilter = signal<string>('');

  // Signals de Ordenação Global
  readonly sortColumn = signal<string>('ZX5_TABELA');
  readonly sortType = signal<'ascending' | 'descending' | ''>('ascending');

  // Paginação
  readonly currentPage = signal<number>(1);
  readonly pageSize = 12;

  // Colunas da Tabela
  readonly columns: PoTableColumn[] = [
    { property: 'ZX5_TABELA', label: 'Tabela', width: '130px', sortable: true },
    { property: 'ZX5_CHAVE', label: 'Chave', width: '120px', sortable: true },
    { property: 'ZX5_DESCRI', label: 'Descrição / Endpoint', sortable: true },
    { property: 'ZX5_FILIAL', label: 'Filial', width: '100px' },
    { property: 'ZX5_DENUME', label: 'De Número', width: '150px', type: 'number', sortable: true },
    { property: 'ZX5_TENUME', label: 'Até Número', width: '150px', type: 'number', sortable: true },
    { property: 'ZX5_TRUFAL', label: 'Tru/Fal', width: '110px' },
    { property: 'ZX5_DECHAR', label: 'De Char', width: '160px' },
    { property: 'ZX5_TECHAR', label: 'Até Char', width: '160px' },
    { property: 'ZX5_DEDATA', label: 'De Data', width: '130px' },
    { property: 'ZX5_TEDATA', label: 'Até Data', width: '130px' },
    { property: 'ZX5_MEMO', label: 'Memo / Observação', width: '400px' }
  ];

  // Filtro computado ultra rápido e reativo
  readonly filteredRegistros = computed(() => {
    const rawFilter = this.searchFilter();
    const data = this.registros();

    if (!rawFilter) return data;
    
    const filter = rawFilter.toLowerCase().trim();

    return data.filter(item => 
      (item.ZX5_TABELA && item.ZX5_TABELA.toLowerCase().includes(filter)) ||
      (item.ZX5_CHAVE && item.ZX5_CHAVE.toLowerCase().includes(filter)) ||
      (item.ZX5_DESCRI && item.ZX5_DESCRI.toLowerCase().includes(filter)) ||
      (item.ZX5_MEMO && item.ZX5_MEMO.toLowerCase().includes(filter)) ||
      (item.ZX5_DECHAR && item.ZX5_DECHAR.toLowerCase().includes(filter)) ||
      (item.ZX5_TECHAR && item.ZX5_TECHAR.toLowerCase().includes(filter))
    );
  });

  // Registros filtrados e ordenados globalmente
  readonly sortedFilteredRegistros = computed(() => {
    const data = [...this.filteredRegistros()];
    const col = this.sortColumn();
    const type = this.sortType();

    if (!col || !type) return data;

    return data.sort((a: any, b: any) => {
      const valA = a[col] !== undefined && a[col] !== null ? String(a[col]).toLowerCase().trim() : '';
      const valB = b[col] !== undefined && b[col] !== null ? String(b[col]).toLowerCase().trim() : '';

      const numA = Number(valA);
      const numB = Number(valB);

      if (valA !== '' && valB !== '' && !isNaN(numA) && !isNaN(numB)) {
        return type === 'ascending' ? numA - numB : numB - numA;
      }

      if (valA < valB) return type === 'ascending' ? -1 : 1;
      if (valA > valB) return type === 'ascending' ? 1 : -1;
      return 0;
    });
  });

  // Registros paginados para exibição (15 por página, filtrados e ordenados)
  readonly paginatedRegistros = computed(() => {
    const startIndex = (this.currentPage() - 1) * this.pageSize;
    return this.sortedFilteredRegistros().slice(startIndex, startIndex + this.pageSize);
  });

  // Total de páginas computado
  readonly totalPages = computed(() => {
    return Math.ceil(this.sortedFilteredRegistros().length / this.pageSize) || 1;
  });

  ngOnInit() {
    this.loadData();
    this.setupTabelaChangeListener();
  }

  loadData() {
    this.isLoading.set(true);
    this.errorMessage.set('');
    
    this.service.getRegistros().pipe(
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
          'Falha ao carregar registros. Por favor, verifique se a URL e credenciais estão corretas ou se há problemas de conectividade/CORS.'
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
    if (event && event.column) {
      this.sortColumn.set(event.column.property);
      this.sortType.set(event.type || 'ascending');
      this.currentPage.set(1); // Reseta para a primeira página ao ordenar
      setTimeout(() => {
        this.cdr.detectChanges();
      }, 50);
    }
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
    this.modalTitle.set('Incluir Registro');
    this.tpAcaoOperacao.set('I');
    this.registroForm.reset({
      ZX5_FILIAL: '',
      ZX5_TABELA: '',
      ZX5_CHAVE: '',
      ZX5_DESCRI: '',
      ZX5_MEMO: '',
      ZX5_DENUME: 0,
      ZX5_TENUME: 0,
      ZX5_TRUFAL: '',
      ZX5_DECHAR: '',
      ZX5_TECHAR: '',
      ZX5_DEDATA: '',
      ZX5_TEDATA: ''
    });
    // Habilita as chaves primárias na inclusão
    this.registroForm.get('ZX5_TABELA')?.enable();
    this.registroForm.get('ZX5_CHAVE')?.enable();
    this.formModal.open();
  }

  onAlterar(item: TabelaRegistro) {
    this.modalTitle.set('Alterar Registro');
    this.tpAcaoOperacao.set('A');
    this.registroForm.patchValue({
      ...item,
      ZX5_DENUME: item.ZX5_DENUME ? Number(item.ZX5_DENUME) : 0,
      ZX5_TENUME: item.ZX5_TENUME ? Number(item.ZX5_TENUME) : 0
    });
    // Desabilita as chaves primárias na alteração (Padrão Protheus)
    this.registroForm.get('ZX5_TABELA')?.disable();
    this.registroForm.get('ZX5_CHAVE')?.disable();
    this.formModal.open();
  }

  fecharModal() {
    this.formModal.close();
  }

  efetuarSalvamento() {
    if (this.registroForm.invalid) {
      this.registroForm.markAllAsTouched();
      this.poNotification.warning('Por favor, preencha todos os campos obrigatórios.');
      return;
    }

    const formValues = this.registroForm.getRawValue();
    
    // Normaliza para string correspondente à tipagem da API Protheus
    const registroSalvar: TabelaRegistro = {
      ...formValues,
      ZX5_DENUME: String(formValues.ZX5_DENUME || '0.00000'),
      ZX5_TENUME: String(formValues.ZX5_TENUME || '0.00000')
    };

    const acao = this.tpAcaoOperacao();
    this.isLoading.set(true);

    this.service.salvarRegistro(registroSalvar, acao).subscribe({
      next: () => {
        this.isLoading.set(false);
        this.fecharModal();
        this.poNotification.success(
          acao === 'I' ? 'Registro incluído com sucesso!' : 'Registro alterado com sucesso!'
        );
        this.loadData();
      },
      error: (err) => {
        this.isLoading.set(false);
        console.error('Erro ao gravar dados:', err);
        this.poNotification.error('Não foi possível gravar o registro. Verifique a API ou tente novamente.');
        setTimeout(() => {
          this.cdr.detectChanges();
        }, 50);
      }
    });
  }

  onExcluir(item: TabelaRegistro) {
    this.poDialog.confirm({
      title: 'Confirmação de Exclusão',
      message: `Tem certeza que deseja excluir o registro de chave "${item.ZX5_CHAVE}" da tabela "${item.ZX5_TABELA}"?`,
      confirm: () => this.efetuarExclusao(item),
      cancel: () => {}
    });
  }

  private efetuarExclusao(item: TabelaRegistro) {
    this.isLoading.set(true);
    this.service.salvarRegistro(item, 'E').subscribe({
      next: () => {
        this.isLoading.set(false);
        this.poNotification.success('Registro excluído com sucesso!');
        this.loadData();
      },
      error: (err) => {
        this.isLoading.set(false);
        console.error('Erro ao excluir dados:', err);
        this.poNotification.error('Não foi possível excluir o registro. Verifique a API ou tente novamente.');
        setTimeout(() => {
          this.cdr.detectChanges();
        }, 50);
      }
    });
  }

  private setupTabelaChangeListener() {
    this.registroForm.get('ZX5_TABELA')?.valueChanges.pipe(
      takeUntilDestroyed(this.destroyRef)
    ).subscribe(val => {
      if (this.tpAcaoOperacao() === 'I') {
        const tabelaValue = val ? String(val).toUpperCase().trim() : '';
        if (tabelaValue) {
          const chaves = this.registros()
            .filter(r => r.ZX5_TABELA?.toUpperCase().trim() === tabelaValue)
            .map(r => r.ZX5_CHAVE)
            .filter(c => !!c);
          
          const proximaChave = this.calcularProximaChave(chaves);
          this.registroForm.get('ZX5_CHAVE')?.setValue(proximaChave);
        } else {
          this.registroForm.get('ZX5_CHAVE')?.setValue('');
        }
      }
    });
  }

  private calcularProximaChave(chaves: string[]): string {
    if (!chaves || chaves.length === 0) {
      return '000001';
    }

    const sortedChaves = [...chaves].sort((a, b) => {
      const numA = Number(a);
      const numB = Number(b);
      if (!isNaN(numA) && !isNaN(numB)) {
        return numA - numB;
      }
      return a.localeCompare(b);
    });

    const lastKey = sortedChaves[sortedChaves.length - 1];
    if (!lastKey) return '000001';

    const match = lastKey.match(/^(\d+)$/);
    if (match) {
      const numStr = match[1];
      const length = numStr.length;
      const nextNum = Number(numStr) + 1;
      return String(nextNum).padStart(length, '0');
    }

    const matchEndNum = lastKey.match(/^(.*?)(\d+)$/);
    if (matchEndNum) {
      const prefix = matchEndNum[1];
      const numStr = matchEndNum[2];
      const length = numStr.length;
      const nextNum = Number(numStr) + 1;
      return prefix + String(nextNum).padStart(length, '0');
    }

    return lastKey + '1';
  }
}
