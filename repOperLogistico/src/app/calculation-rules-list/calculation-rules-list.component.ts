import { ChangeDetectionStrategy, Component, inject, OnInit, signal, computed, ChangeDetectorRef, ViewChild } from '@angular/core';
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
  PoModalAction,
  PoDialogService
} from '@po-ui/ng-components';
import { CalculationRulesService } from '../services/calculation-rules.service';
import { CalculationRule } from '../model/calculation-rules.interface';

@Component({
  selector: 'app-calculation-rules-list',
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
  templateUrl: './calculation-rules-list.component.html',
  styleUrls: ['./calculation-rules-list.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class CalculationRulesListComponent implements OnInit {
  private readonly service = inject(CalculationRulesService);
  private readonly router = inject(Router);
  private readonly notification = inject(PoNotificationService);
  private readonly cdr = inject(ChangeDetectorRef);
  private readonly fb = inject(FormBuilder);
  private readonly poDialog = inject(PoDialogService);

  @ViewChild('ruleModal') ruleModal!: PoModalComponent;

  readonly calculationRuleForm: FormGroup = this.fb.group({
    code: ['', [Validators.required]],
    name: ['', [Validators.required]],
    rule: ['', [Validators.required]]
  });

  readonly modalTitle = signal<string>('Nova Regra de Cálculo');
  readonly isEditMode = signal<boolean>(false);

  readonly variables = [
    { varSigla: 'PF', label: 'Preço Fábrica' },
    { varSigla: 'PV', label: 'Preço Venda' },
    { varSigla: 'DP', label: 'Desconto Padrão' },
    { varSigla: 'DC', label: 'Desconto Cliente' },
    { varSigla: 'OL', label: 'Oper Logística (%)' },
    { varSigla: 'QT', label: 'Quantidade Venda' },
    { varSigla: 'ICMS', label: 'Crédito de ICMS' },
    { varSigla: 'RP', label: 'Repasse' },
    { varSigla: 'CMV', label: 'CMV Padrão' },
    { varSigla: 'ST', label: 'ICMS Padrão (%)' },
    { varSigla: 'ALPF', label: 'Alíq Preço Fábrica' }
  ];

  insertVariable(varSigla: string): void {
    const textarea = document.querySelector('po-textarea textarea') as HTMLTextAreaElement;
    if (textarea) {
      const start = textarea.selectionStart;
      const end = textarea.selectionEnd;
      const currentValue = this.calculationRuleForm.get('rule')?.value || '';
      
      const newValue = currentValue.substring(0, start) + varSigla + currentValue.substring(end);
      this.calculationRuleForm.patchValue({ rule: newValue });
      
      // Retorna o foco para a caixa de texto e define o cursor logo após a sigla inserida
      setTimeout(() => {
        textarea.focus();
        textarea.setSelectionRange(start + varSigla.length, start + varSigla.length);
        this.cdr.detectChanges();
      }, 0);
    } else {
      const currentValue = this.calculationRuleForm.get('rule')?.value || '';
      this.calculationRuleForm.patchValue({ rule: currentValue + varSigla });
    }
  }

  readonly primaryAction: PoModalAction = {
    label: 'Salvar',
    action: () => this.saveRule()
  };

  readonly secondaryAction: PoModalAction = {
    label: 'Cancelar',
    action: () => this.ruleModal.close()
  };

  readonly items = signal<CalculationRule[]>([]);
  readonly filteredItems = signal<CalculationRule[]>([]);
  readonly isLoading = signal<boolean>(false);

  searchTerm: string = '';
  readonly currentPage = signal<number>(1);
  readonly pageSize = 12;

  readonly totalPages = computed(() => Math.ceil(this.filteredItems().length / this.pageSize) || 1);

  readonly calculationRulesPaginados = computed(() => {
    const startIndex = (this.currentPage() - 1) * this.pageSize;
    const endIndex = startIndex + this.pageSize;
    return this.filteredItems().slice(startIndex, endIndex);
  });

  readonly breadcrumb: PoBreadcrumb = {
    items: [
      { label: 'Home', link: '/home' },
      { label: 'Regras de Cálculo' }
    ]
  };

  readonly pageActions: Array<PoPageAction> = [
    { label: 'Nova Regra de Cálculo', action: () => this.openNew(), icon: 'po-icon-plus' },
    { label: 'Voltar', action: () => this.router.navigate(['/home']), icon: 'po-icon-arrow-left' }
  ];

  readonly columns: Array<PoTableColumn> = [
    { property: 'code', label: 'Código', width: '20%' },
    { property: 'name', label: 'Nome Abreviado', width: '30%' },
    { property: 'rule', label: 'Regra de Cálculo' }
  ];

  readonly tableActions: Array<PoTableAction> = [
    { label: 'Editar', action: (row: CalculationRule) => this.edit(row), icon: 'po-icon-edit' },
    { label: 'Excluir', action: (row: CalculationRule) => this.delete(row), icon: 'po-icon-delete', type: 'danger' }
  ];

  ngOnInit(): void {
    this.loadData();
    this.calculationRuleForm.get('rule')?.valueChanges.subscribe(value => {
      if (value && typeof value === 'string') {
        const cleanValue = value.replace(/\s+/g, '');
        if (cleanValue !== value) {
          this.calculationRuleForm.get('rule')?.setValue(cleanValue, { emitEvent: false });
        }
      }
    });
  }

  loadData(): void {
    this.isLoading.set(true);
    this.cdr.detectChanges();
    this.service.getCalculationRules().subscribe({
      next: (res: any) => {
        const data = Array.isArray(res) ? res : (res?.data || res?.items || []);
        this.items.set(data);
        this.filteredItems.set(data);
        this.currentPage.set(1);
        this.isLoading.set(false);
        this.cdr.detectChanges();
      },
      error: (err) => {
        this.notification.error('Erro ao carregar as regras de cálculo.');
        this.isLoading.set(false);
        this.cdr.detectChanges();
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
        (item.code && item.code.toLowerCase().includes(term)) ||
        (item.rule && item.rule.toLowerCase().includes(term))
      );
      this.filteredItems.set(filtered);
    }
    this.currentPage.set(1);
    this.cdr.detectChanges();
  }

  nextPage(): void {
    if (this.currentPage() < this.totalPages()) {
      this.currentPage.update(p => p + 1);
      this.cdr.detectChanges();
    }
  }

  prevPage(): void {
    if (this.currentPage() > 1) {
      this.currentPage.update(p => p - 1);
      this.cdr.detectChanges();
    }
  }

  private getNextCode(): string {
    const rules = this.items();
    if (!rules || rules.length === 0) {
      return '000001';
    }

    let maxVal = 0;

    rules.forEach(rule => {
      const codeStr = rule.code ? rule.code.trim() : '';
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
    this.modalTitle.set('Nova Regra de Cálculo');
    this.calculationRuleForm.reset();
    
    const nextCode = this.getNextCode();
    this.calculationRuleForm.setValue({
      code: nextCode,
      name: '',
      rule: ''
    });

    this.calculationRuleForm.get('code')?.enable();
    this.ruleModal.open();
  }

  private edit(row: CalculationRule): void {
    this.isEditMode.set(true);
    this.modalTitle.set('Editar Regra de Cálculo');
    this.calculationRuleForm.setValue({
      code: row.code,
      name: row.name,
      rule: row.rule
    });
    this.calculationRuleForm.get('code')?.disable();
    this.ruleModal.open();
  }

  saveRule(): void {
    if (this.calculationRuleForm.invalid) {
      this.notification.warning('Preencha todos os campos obrigatórios.');
      return;
    }

    const formValue = this.calculationRuleForm.getRawValue();
    const ruleData: CalculationRule = {
      code: formValue.code,
      name: formValue.name,
      rule: formValue.rule
    };

    this.isLoading.set(true);
    this.cdr.detectChanges();

    if (this.isEditMode()) {
      this.service.update(ruleData).subscribe({
        next: () => {
          this.notification.success('Regra de cálculo atualizada com sucesso.');
          this.ruleModal.close();
          this.loadData();
        },
        error: (err) => {
          this.notification.error('Erro ao atualizar a regra de cálculo.');
          this.isLoading.set(false);
          this.cdr.detectChanges();
          console.error(err);
        }
      });
    } else {
      this.service.create(ruleData).subscribe({
        next: () => {
          this.notification.success('Regra de cálculo cadastrada com sucesso.');
          this.ruleModal.close();
          this.loadData();
        },
        error: (err) => {
          this.notification.error('Erro ao cadastrar a regra de cálculo.');
          this.isLoading.set(false);
          this.cdr.detectChanges();
          console.error(err);
        }
      });
    }
  }

  private delete(row: CalculationRule): void {
    this.poDialog.confirm({
      title: 'Excluir Regra de Cálculo',
      message: `Tem certeza que deseja excluir a regra de cálculo "${row.name}" (${row.code})?`,
      confirm: () => {
        this.isLoading.set(true);
        this.cdr.detectChanges();
        this.service.delete(row.code).subscribe({
          next: () => {
            this.notification.success('Regra de cálculo excluída com sucesso.');
            this.loadData();
          },
          error: (err) => {
            this.notification.error('Erro ao excluir a regra de cálculo.');
            this.isLoading.set(false);
            this.cdr.detectChanges();
            console.error(err);
          }
        });
      }
    });
  }
}
