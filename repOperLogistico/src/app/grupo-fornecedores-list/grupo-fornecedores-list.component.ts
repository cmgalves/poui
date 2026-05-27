import { ChangeDetectionStrategy, Component, inject, OnInit, signal, ChangeDetectorRef, ViewChild } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterModule } from '@angular/router';
import { FormsModule, ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { 
  PoPageAction, 
  PoPageModule, 
  PoTableAction, 
  PoTableColumn, 
  PoTableModule, 
  PoNotificationService,
  PoBreadcrumb,
  PoLoadingModule,
  PoFieldModule,
  PoButtonModule,
  PoModalModule,
  PoModalComponent,
  PoModalAction
} from '@po-ui/ng-components';
import { GrupoFornecedoresService } from '../services/grupo-fornecedores.service';
import { GrupoFornecedores } from '../model/grupo-fornecedores.interface';

@Component({
  selector: 'app-grupo-fornecedores-list',
  imports: [
    CommonModule, 
    RouterModule, 
    FormsModule, 
    ReactiveFormsModule,
    PoPageModule, 
    PoTableModule, 
    PoLoadingModule, 
    PoFieldModule, 
    PoButtonModule,
    PoModalModule
  ],
  templateUrl: './grupo-fornecedores-list.component.html',
  styleUrls: ['./grupo-fornecedores-list.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class GrupoFornecedoresListComponent implements OnInit {
  private readonly service = inject(GrupoFornecedoresService);
  private readonly router = inject(Router);
  private readonly notification = inject(PoNotificationService);
  private readonly cdr = inject(ChangeDetectorRef);
  private readonly fb = inject(FormBuilder);

  @ViewChild('grupoModal') grupoModal!: PoModalComponent;

  readonly grupoForm: FormGroup = this.fb.group({
    code: ['', [Validators.required]],
    name: ['', [Validators.required]]
  });

  readonly modalTitle = signal<string>('Novo Grupo');
  readonly isEditMode = signal<boolean>(false);
  readonly selectedId = signal<string | null>(null);

  readonly primaryAction: PoModalAction = {
    label: 'Salvar',
    action: () => this.saveGrupo()
  };

  readonly secondaryAction: PoModalAction = {
    label: 'Cancelar',
    action: () => this.grupoModal.close()
  };

  readonly items = signal<GrupoFornecedores[]>([]);
  readonly filteredItems = signal<GrupoFornecedores[]>([]);
  grupoFornecedoresPaginados: GrupoFornecedores[] = [];
  readonly isLoading = signal<boolean>(false);

  searchTerm: string = '';
  currentPage = 1;
  pageSize = 12;

  get totalPages(): number {
    return Math.ceil(this.filteredItems().length / this.pageSize) || 1;
  }

  readonly breadcrumb: PoBreadcrumb = {
    items: [
      { label: 'Dashboard', link: '/dashboard' },
      { label: 'Grupo de Fornecedores' }
    ]
  };

  readonly pageActions: Array<PoPageAction> = [
    { label: 'Novo Grupo', action: () => this.openNew(), icon: 'po-icon-plus' },
    { label: 'Voltar', action: () => this.router.navigate(['/dashboard']), icon: 'po-icon-arrow-left' }
  ];

  readonly columns: Array<PoTableColumn> = [
    { property: 'code', label: 'Código', width: '25%' },
    { property: 'name', label: 'Descrição' }
  ];

  readonly tableActions: Array<PoTableAction> = [
    { label: 'Editar', action: (row: GrupoFornecedores) => this.edit(row), icon: 'po-icon-edit' },
    { label: 'Excluir', action: (row: GrupoFornecedores) => this.delete(row), icon: 'po-icon-delete', type: 'danger' }
  ];

  ngOnInit(): void {
    this.loadData();
  }

  loadData(): void {
    this.isLoading.set(true);
    this.cdr.detectChanges();
    this.service.getGrupoFornecedores().subscribe({
      next: (res: any) => {
        const data = Array.isArray(res) ? res : (res?.items || res?.data || res?.produtos || []);
        this.items.set(data);
        this.filteredItems.set(data);
        this.updatePagination();
        this.isLoading.set(false);
        this.cdr.detectChanges();
        
        setTimeout(() => {
          this.cdr.detectChanges();
        }, 0);
      },
      error: (err) => {
        this.notification.error('Erro ao carregar os grupos de fornecedores.');
        this.isLoading.set(false);
        this.cdr.detectChanges();
        
        setTimeout(() => {
          this.cdr.detectChanges();
        }, 0);
        console.error(err);
      }
    });
  }

  onSearch(): void {
    const term = this.searchTerm ? this.searchTerm.toLowerCase().trim() : '';
    if (!term) {
      this.filteredItems.set(this.items());
    } else {
      const filtered = this.items().filter(item => 
        (item.name && item.name.toLowerCase().includes(term)) || 
        (item.code && item.code.includes(term))
      );
      this.filteredItems.set(filtered);
    }
    this.currentPage = 1;
    this.updatePagination();
    this.cdr.detectChanges();
  }

  updatePagination(): void {
    const startIndex = (this.currentPage - 1) * this.pageSize;
    const endIndex = startIndex + this.pageSize;
    this.grupoFornecedoresPaginados = this.filteredItems().slice(startIndex, endIndex);
    this.cdr.detectChanges();
  }

  nextPage(): void {
    if (this.currentPage < this.totalPages) {
      this.currentPage++;
      this.updatePagination();
    }
  }

  prevPage(): void {
    if (this.currentPage > 1) {
      this.currentPage--;
      this.updatePagination();
    }
  }

  private getNextCode(): string {
    const groups = this.items();
    if (!groups || groups.length === 0) {
      return '000001';
    }

    let maxVal = 0;

    groups.forEach(group => {
      const codeStr = group.code ? group.code.trim() : '';
      const parsed = parseInt(codeStr, 10);
      if (!isNaN(parsed)) {
        if (parsed > maxVal) {
          maxVal = parsed;
        }
      }
    });

    const nextVal = maxVal + 1;
    return String(nextVal).padStart(6, '0');
  }

  openNew(): void {
    this.isEditMode.set(false);
    this.modalTitle.set('Novo Grupo');
    this.selectedId.set(null);
    this.grupoForm.reset();
    
    const nextCode = this.getNextCode();
    this.grupoForm.setValue({
      code: nextCode,
      name: ''
    });

    this.grupoForm.get('code')?.enable();
    this.grupoModal.open();
  }

  private edit(row: GrupoFornecedores): void {
    const id = row.id || row.code;
    this.isEditMode.set(true);
    this.modalTitle.set('Editar Grupo');
    this.selectedId.set(id);
    this.grupoForm.setValue({
      code: row.code,
      name: row.name
    });
    this.grupoForm.get('code')?.disable();
    this.grupoModal.open();
  }

  saveGrupo(): void {
    if (this.grupoForm.invalid) {
      this.notification.warning('Preencha todos os campos obrigatórios.');
      return;
    }

    const formValue = this.grupoForm.getRawValue();
    const grupoData: GrupoFornecedores = {
      code: formValue.code,
      name: formValue.name
    };

    this.isLoading.set(true);
    this.cdr.detectChanges();

    if (this.isEditMode()) {
      const id = this.selectedId();
      if (id) {
        this.service.update(id, grupoData).subscribe({
          next: () => {
            this.notification.success('Grupo de fornecedores atualizado com sucesso.');
            this.grupoModal.close();
            this.loadData();
          },
          error: (err) => {
            this.notification.error('Erro ao atualizar o grupo de fornecedores.');
            this.isLoading.set(false);
            this.cdr.detectChanges();
            console.error(err);
          }
        });
      }
    } else {
      this.service.create(grupoData).subscribe({
        next: () => {
          this.notification.success('Grupo de fornecedores cadastrado com sucesso.');
          this.grupoModal.close();
          this.loadData();
        },
        error: (err) => {
          this.notification.error('Erro ao cadastrar o grupo de fornecedores.');
          this.isLoading.set(false);
          this.cdr.detectChanges();
          console.error(err);
        }
      });
    }
  }

  private delete(row: GrupoFornecedores): void {
    const id = row.id || row.code;
    if (confirm(`Tem certeza que deseja excluir o grupo "${row.name}"?`)) {
      this.isLoading.set(true);
      this.cdr.detectChanges();
      this.service.delete(id).subscribe({
        next: () => {
          this.notification.success('Grupo de fornecedores excluído com sucesso.');
          this.loadData();
        },
        error: (err) => {
          this.notification.error('Erro ao excluir o grupo de fornecedores.');
          this.isLoading.set(false);
          this.cdr.detectChanges();
          
          setTimeout(() => {
            this.cdr.detectChanges();
          }, 0);
          console.error(err);
        }
      });
    }
  }
}
