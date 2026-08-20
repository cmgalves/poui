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
  PoDialogService,
  PoLookupFilter,
  PoComboFilter,
  PoComboOption
} from '@po-ui/ng-components';
import { of } from 'rxjs';
import { map, catchError } from 'rxjs/operators';
import { ProductRulesService } from '../services/product-rules.service';
import { GrupoFornecedoresService } from '../services/grupo-fornecedores.service';
import { ProductRule } from '../model/product-rule.interface';
import { ProductsService } from '../services/products.service';
import { BranchesService } from '../services/branches.service';
import { FornecedoresService } from '../services/fornecedores.service';
import { CustomersService } from '../services/customers.service';


@Component({
  selector: 'app-product-rules-list',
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
  templateUrl: './product-rules-list.component.html',
  styleUrls: ['./product-rules-list.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class ProductRulesListComponent implements OnInit {
  private readonly service = inject(ProductRulesService);
  private readonly grupoService = inject(GrupoFornecedoresService);
  private readonly productsService = inject(ProductsService);
  private readonly branchesService = inject(BranchesService);
  private readonly fornecedoresService = inject(FornecedoresService);
  private readonly customersService = inject(CustomersService);
  private readonly router = inject(Router);
  private readonly notification = inject(PoNotificationService);
  private readonly cdr = inject(ChangeDetectorRef);
  private readonly fb = inject(FormBuilder);
  private readonly poDialog = inject(PoDialogService);

  @ViewChild('ruleModal') ruleModal!: PoModalComponent;

  readonly productRuleForm: FormGroup = this.fb.group({
    branch: ['', [Validators.required]],
    product: ['', [Validators.required]],
    cnpj: ['', [Validators.required, Validators.pattern(/^\d{14}$/)]], // Apenas números de CNPJ
    supplierGroupCode: ['', [Validators.required]],
    operationPercentage: [0, [Validators.required, Validators.min(0)]],
    customerDiscount: [0, [Validators.required, Validators.min(0)]]
  });

  readonly modalTitle = signal<string>('Nova Regra de Produto x Cliente');
  readonly isEditMode = signal<boolean>(false);

  readonly items = signal<ProductRule[]>([]);
  readonly filteredItems = signal<ProductRule[]>([]);
  readonly isLoading = signal<boolean>(false);

  searchTerm: string = '';
  readonly currentPage = signal<number>(1);
  readonly pageSize = 12;

  readonly totalPages = computed(() => Math.ceil(this.filteredItems().length / this.pageSize) || 1);

  readonly productRulesPaginados = computed(() => {
    const startIndex = (this.currentPage() - 1) * this.pageSize;
    const endIndex = startIndex + this.pageSize;
    return this.filteredItems().slice(startIndex, endIndex);
  });

  readonly breadcrumb: PoBreadcrumb = {
    items: [
      { label: 'Home', link: '/home' },
      { label: 'Regras de Produtos x Clientes' }
    ]
  };

  readonly pageActions: Array<PoPageAction> = [
    { label: 'Nova Regra', action: () => this.openNew(), icon: 'po-icon-plus' },
    { label: 'Voltar', action: () => this.router.navigate(['/home']), icon: 'po-icon-arrow-left' }
  ];

  readonly columns: Array<PoTableColumn> = [
    { property: 'branch', label: 'Filial', sortable: true },
    { property: 'branchName', label: 'Nome Filial', sortable: true },
    { property: 'product', label: 'Produto', sortable: true },
    { property: 'productName', label: 'Nome Produto', sortable: true },
    { property: 'cnpj', label: 'CNPJ Cliente', sortable: true },
    { property: 'customerCode', label: 'Cód. Cliente', sortable: true },
    { property: 'store', label: 'Loja', sortable: true },
    { property: 'supplierGroupCode', label: 'Grupo Fornec.', sortable: true },
    { property: 'supplierGroupName', label: 'Nome Grupo Fornec.', sortable: true },
    { property: 'operationPercentage', label: '% Op. Logística', type: 'number', format: '1.2-2', sortable: true },
    { property: 'customerDiscount', label: 'Desconto Cliente', type: 'number', format: '1.2-2', sortable: true },
    { property: 'user', label: 'Usuário', sortable: true },
    { property: 'date', label: 'Data Cad.', sortable: true }
  ];

  readonly tableActions: Array<PoTableAction> = [
    { label: 'Editar', action: (row: ProductRule) => this.edit(row), icon: 'po-icon-edit' },
    { label: 'Excluir', action: (row: ProductRule) => this.delete(row), icon: 'po-icon-delete', type: 'danger' }
  ];

  readonly cnpjLookupService: PoLookupFilter = {
    getFilteredItems: ({ filter, page = 1, pageSize = 30 }) => {
      return this.customersService.getCustomers(page, 30, filter).pipe(
        map((res: any) => {
          const items = Array.isArray(res) ? res : (res?.items || res?.data || []);
          return {
            items: items.map((item: any) => ({
              value: item.cnpj ? item.cnpj.trim() : '',
              label: `${item.cnpj ? item.cnpj.trim() : ''} - ${item.name ? item.name.trim() : ''}`
            })),
            hasNext: res?.hasNext || false
          };
        })
      );
    },
    getObjectByValue: (value: string) => {
      const cleanValue = value ? value.trim() : '';
      if (!cleanValue) {
        return of({ value: '', label: '' });
      }
      return this.customersService.getCustomers(1, 30, cleanValue).pipe(
        map((res: any) => {
          const items = Array.isArray(res) ? res : (res?.items || res?.data || []);
          const item = items.find((item: any) => item.cnpj && item.cnpj.trim() === cleanValue);
          return item
            ? { value: item.cnpj.trim(), label: `${item.cnpj.trim()} - ${item.name.trim()}` }
            : { value: cleanValue, label: cleanValue };
        }),
        catchError(() => of({ value: cleanValue, label: cleanValue }))
      );
    }
  };

  readonly cnpjLookupColumns = [
    { property: 'value', label: 'CNPJ', width: '40%' },
    { property: 'label', label: 'Nome/Fornecedor' }
  ];

  readonly branchComboService: PoComboFilter = {
    getFilteredData: (params: any) => {
      const term = params?.value || '';
      return this.branchesService.getBranches().pipe(
        map((res: any) => {
          const data = Array.isArray(res) ? res : (res?.items || res?.data || []);
          const filtered = term 
            ? data.filter((item: any) => 
                (item.name && item.name.toLowerCase().includes(term.toLowerCase())) ||
                (item.code && item.code.toLowerCase().includes(term.toLowerCase()))
              )
            : data;
          
          return filtered.map((item: any) => ({
            value: item.code,
            label: `${item.code} - ${item.name}`
          }));
        })
      );
    },
    getObjectByValue: (value: string | number) => {
      const valStr = String(value);
      return this.branchesService.getBranches().pipe(
        map((res: any) => {
          const data = Array.isArray(res) ? res : (res?.items || res?.data || []);
          const branch = data.find((item: any) => item.code === valStr);
          return branch 
            ? { value: branch.code, label: `${branch.code} - ${branch.name}` }
            : { value: valStr, label: valStr };
        })
      );
    }
  };

  readonly groupComboService: PoComboFilter = {
    getFilteredData: (params: any) => {
      const term = params?.value || '';
      return this.grupoService.getGrupoFornecedores().pipe(
        map((res: any) => {
          const data = Array.isArray(res) ? res : (res?.items || res?.data || []);
          const filtered = term 
            ? data.filter((item: any) => 
                (item.name && item.name.toLowerCase().includes(term.toLowerCase())) ||
                (item.code && item.code.toLowerCase().includes(term.toLowerCase()))
              )
            : data;
          
          return filtered.map((item: any) => ({
            value: item.code,
            label: `${item.code} - ${item.name}`
          }));
        })
      );
    },
    getObjectByValue: (value: string | number) => {
      const valStr = String(value);
      return this.grupoService.getById(valStr).pipe(
        map((item: any) => ({
          value: item.code,
          label: `${item.code} - ${item.name}`
        })),
        catchError(() => of({ value: valStr, label: valStr }))
      );
    }
  };

  readonly productLookupService: PoLookupFilter = {
    getFilteredItems: ({ filter, page = 1, pageSize = 30 }) => {
      return this.productsService.getProducts(page, 30, filter).pipe(
        map((res: any) => {
          const items = Array.isArray(res) ? res : (res?.items || res?.data || []);
          return {
            items: items.map((item: any) => ({
              value: item.code ? item.code.trim() : '',
              label: `${item.code ? item.code.trim() : ''} - ${item.name ? item.name.trim() : ''}`
            })),
            hasNext: res?.hasNext || false
          };
        })
      );
    },
    getObjectByValue: (value: string) => {
      const cleanValue = value ? value.trim() : '';
      if (!cleanValue) {
        return of({ value: '', label: '' });
      }
      return this.productsService.getProductByCode(cleanValue).pipe(
        map((product) => ({
          value: product.code.trim(),
          label: `${product.code.trim()} - ${product.name.trim()}`
        })),
        catchError(() => of({ value: value, label: value }))
      );
    }
  };

  readonly productLookupColumns = [
    { property: 'value', label: 'Código', width: '30%' },
    { property: 'label', label: 'Descrição/Nome' }
  ];

  readonly primaryAction: PoModalAction = {
    label: 'Salvar',
    action: () => this.saveRule()
  };

  readonly secondaryAction: PoModalAction = {
    label: 'Cancelar',
    action: () => this.ruleModal.close()
  };

  ngOnInit(): void {
    this.loadData();
  }

  loadData(): void {
    this.isLoading.set(true);
    this.cdr.detectChanges();
    this.service.getProductRules().subscribe({
      next: (res: any) => {
        const data = Array.isArray(res) ? res : (res?.data || res?.items || []);
        this.items.set(data);
        this.filteredItems.set(data);
        this.currentPage.set(1);
        this.isLoading.set(false);
        this.cdr.detectChanges();
      },
      error: (err) => {
        this.notification.error('Erro ao carregar as regras de produtos x clientes.');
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
        (item.branch && item.branch.toLowerCase().includes(term)) || 
        (item.product && item.product.toLowerCase().includes(term)) ||
        (item.cnpj && item.cnpj.toLowerCase().includes(term)) ||
        (item.supplierGroupCode && item.supplierGroupCode.toLowerCase().includes(term))
      );
      this.filteredItems.set(filtered);
    }
    this.currentPage.set(1);
    this.cdr.detectChanges();
  }

  onSort(event: any): void {
    const { column, type } = event;
    if (!column || !column.property) return;

    const sorted = [...this.filteredItems()].sort((a: any, b: any) => {
      let valueA = a[column.property];
      let valueB = b[column.property];

      if (valueA === undefined || valueA === null) valueA = '';
      if (valueB === undefined || valueB === null) valueB = '';

      if (typeof valueA === 'string' && typeof valueB === 'string') {
        return type === 'descending'
          ? valueB.localeCompare(valueA)
          : valueA.localeCompare(valueB);
      }

      if (valueA === valueB) return 0;
      const comparison = valueA > valueB ? 1 : -1;
      return type === 'descending' ? -comparison : comparison;
    });

    this.filteredItems.set(sorted);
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

  openNew(): void {
    this.isEditMode.set(false);
    this.modalTitle.set('Nova Regra de Produto x Cliente');
    this.productRuleForm.reset({
      branch: '',
      product: '',
      cnpj: '',
      supplierGroupCode: '',
      operationPercentage: 0,
      customerDiscount: 0
    });

    // Ativa campos chave na criação
    this.productRuleForm.get('branch')?.enable();
    this.productRuleForm.get('product')?.enable();
    this.productRuleForm.get('cnpj')?.enable();
    
    this.ruleModal.open();
  }

  private edit(row: ProductRule): void {
    this.isEditMode.set(true);
    this.modalTitle.set('Editar Regra de Produto x Cliente');
    
    this.productRuleForm.setValue({
      branch: row.branch,
      product: row.product,
      cnpj: row.cnpj,
      supplierGroupCode: row.supplierGroupCode,
      operationPercentage: row.operationPercentage,
      customerDiscount: row.customerDiscount
    });

    // Desativa campos chave na edição (não podem ser alterados conforme a API)
    this.productRuleForm.get('branch')?.disable();
    this.productRuleForm.get('product')?.disable();
    this.productRuleForm.get('cnpj')?.disable();

    this.ruleModal.open();
  }

  saveRule(): void {
    if (this.productRuleForm.invalid) {
      this.notification.warning('Preencha todos os campos obrigatórios corretamente.');
      return;
    }

    const formValue = this.productRuleForm.getRawValue();
    this.proceedSaveRule(formValue);
  }

  private proceedSaveRule(formValue: any): void {
    const ruleData: ProductRule = {
      branch: formValue.branch?.trim(),
      product: formValue.product?.trim(),
      cnpj: formValue.cnpj?.trim(),
      supplierGroupCode: formValue.supplierGroupCode,
      operationPercentage: Number(formValue.operationPercentage),
      customerDiscount: Number(formValue.customerDiscount)
    };

    this.isLoading.set(true);
    this.cdr.detectChanges();

    if (this.isEditMode()) {
      this.service.update(ruleData).subscribe({
        next: (res) => {
          this.notification.success('Regra de produto x cliente atualizada com sucesso.');
          this.ruleModal.close();
          this.loadData();
        },
        error: (err) => {
          let errorMsg = 'Erro ao atualizar a regra de produto x cliente.';
          if (err && err.error) {
            errorMsg = err.error.message || err.error.msg || errorMsg;
          }
          this.notification.error(errorMsg);
          this.isLoading.set(false);
          this.cdr.detectChanges();
          console.error(err);
        }
      });
    } else {
      this.service.create(ruleData).subscribe({
        next: (res) => {
          this.notification.success('Regra de produto x cliente cadastrada com sucesso.');
          this.productRuleForm.patchValue({
            cnpj: ''
          });
          const cnpjControl = this.productRuleForm.get('cnpj');
          if (cnpjControl) {
            cnpjControl.markAsUntouched();
            cnpjControl.markAsPristine();
          }
          this.loadData();
        },
        error: (err) => {
          let errorMsg = 'Erro ao cadastrar a regra de produto x cliente.';
          if (err && err.error) {
            errorMsg = err.error.message || err.error.msg || errorMsg;
          }
          this.notification.error(errorMsg);
          this.isLoading.set(false);
          this.cdr.detectChanges();
          console.error(err);
        }
      });
    }
  }

  private delete(row: ProductRule): void {
    this.poDialog.confirm({
      title: 'Excluir Regra de Produto x Cliente',
      message: `Tem certeza que deseja excluir a regra de produto "${row.product}" para o cliente "${row.cnpj}" na filial "${row.branch}"?`,
      confirm: () => {
        this.isLoading.set(true);
        this.cdr.detectChanges();
        this.service.delete(row.branch, row.product, row.cnpj).subscribe({
          next: () => {
            this.notification.success('Regra de produto x cliente excluída com sucesso.');
            this.loadData();
          },
          error: (err) => {
            let errorMsg = 'Erro ao excluir a regra de produto x cliente.';
            if (err && err.error) {
              errorMsg = err.error.message || err.error.msg || errorMsg;
            }
            this.notification.error(errorMsg);
            this.isLoading.set(false);
            this.cdr.detectChanges();
            console.error(err);
          }
        });
      }
    });
  }
}
