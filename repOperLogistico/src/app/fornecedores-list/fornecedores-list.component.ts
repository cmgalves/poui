import { ChangeDetectionStrategy, Component, inject, OnInit, signal, ChangeDetectorRef } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterModule } from '@angular/router';
import { FormsModule } from '@angular/forms';
import { 
  PoPageAction, 
  PoPageModule, 
  PoTableColumn, 
  PoTableModule, 
  PoNotificationService,
  PoBreadcrumb,
  PoLoadingModule,
  PoFieldModule,
  PoButtonModule,
  PoLookupFilter,
  PoLookupResponseApi,
  PoTableAction
} from '@po-ui/ng-components';
import { map } from 'rxjs/operators';
import { FornecedoresService } from '../services/fornecedores.service';
import { GrupoFornecedoresService } from '../services/grupo-fornecedores.service';
import { Fornecedor } from '../model/fornecedores.interface';

@Component({
  selector: 'app-fornecedores-list',
  imports: [
    CommonModule, 
    RouterModule, 
    FormsModule, 
    PoPageModule, 
    PoTableModule, 
    PoLoadingModule, 
    PoFieldModule, 
    PoButtonModule
  ],
  templateUrl: './fornecedores-list.component.html',
  styleUrls: ['./fornecedores-list.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class FornecedoresListComponent implements OnInit {
  private readonly service = inject(FornecedoresService);
  private readonly router = inject(Router);
  private readonly notification = inject(PoNotificationService);
  private readonly cdr = inject(ChangeDetectorRef);
  private readonly grupoService = inject(GrupoFornecedoresService);

  selectedCode: string = '';
  selectedStore: string = '';
  selectedGroupCode: string = '';
  selectedGroupName: string = '';

  readonly groupLookupService: PoLookupFilter = {
    getFilteredItems: ({ filter, page = 1, pageSize = 10 }) => {
      return this.grupoService.getGrupoFornecedores().pipe(
        map((res: any) => {
          const data = Array.isArray(res) ? res : (res?.items || res?.data || res?.produtos || []);
          const filtered = filter 
            ? data.filter((item: any) => 
                (item.name && item.name.toLowerCase().includes(filter.toLowerCase())) ||
                (item.code && item.code.toLowerCase().includes(filter.toLowerCase()))
              )
            : data;
          
          const total = filtered.length;
          const startIndex = (page - 1) * pageSize;
          const paginated = filtered.slice(startIndex, startIndex + pageSize);

          return {
            items: paginated.map((item: any) => ({
              value: item.code,
              label: item.name
            })),
            hasNext: startIndex + pageSize < total
          };
        })
      );
    },
    getObjectByValue: (value: string) => {
      return this.grupoService.getById(value).pipe(
        map((item: any) => ({
          value: item.code,
          label: item.name
        }))
      );
    }
  };

  readonly groupLookupColumns = [
    { property: 'value', label: 'Código' },
    { property: 'label', label: 'Descrição' }
  ];

  readonly items = signal<Fornecedor[]>([]);
  readonly filteredItems = signal<Fornecedor[]>([]);
  fornecedoresPaginados: Fornecedor[] = [];
  readonly isLoading = signal<boolean>(false);

  searchTerm: string = '';
  currentPage = 1;
  pageSize = 12;

  get totalPages(): number {
    return Math.ceil(this.filteredItems().length / this.pageSize) || 1;
  }

  readonly breadcrumb: PoBreadcrumb = {
    items: [
      { label: 'Home', link: '/home' },
      { label: 'Cadastro de Fornecedores' }
    ]
  };

  readonly pageActions: Array<PoPageAction> = [
    { label: 'Voltar', action: () => this.router.navigate(['/home']), icon: 'po-icon-arrow-left' }
  ];

  readonly columns: Array<PoTableColumn> = [
    { property: 'code', label: 'Código', sortable: true },
    { property: 'store', label: 'Loja', sortable: true },
    { property: 'name', label: 'Fornecedor', sortable: true },
    { property: 'cnpj', label: 'CNPJ', sortable: true },
    { property: 'groupCode', label: 'Grp Cod', type: 'link', link: 'groupCodeLink', sortable: true, action: (value: any, row: any) => {
        const actualRow = (row && typeof row === 'object') ? row : value;
        this.selectFornecedor(actualRow);
      }
    },
    { property: 'groupName', label: 'Grupo Nome', sortable: true },
    { property: 'state', label: 'UF', sortable: true }
  ];

  ngOnInit(): void {
    this.loadData();
  }

  loadData(): void {
    this.isLoading.set(true);
    this.cdr.detectChanges();
    this.service.getFornecedores().subscribe({
      next: (response) => {
        let dataList: Fornecedor[] = [];
        if (response && 'data' in response && Array.isArray(response.data)) {
          dataList = response.data;
        } else if (Array.isArray(response)) {
          dataList = response;
        }
        
        const mappedData = dataList.map(item => ({
          ...item,
          groupCode: !item.groupCode || item.groupCode.trim() === '' ? 'SEMGRP' : item.groupCode,
          groupCodeLink: "javascript:void('alterar_grupo')"
        }));

        this.items.set(mappedData);
        this.filteredItems.set(mappedData);
        this.updatePagination();
        this.isLoading.set(false);
        this.cdr.detectChanges();
        
        setTimeout(() => {
          this.cdr.detectChanges();
        }, 0);
      },
      error: (err) => {
        this.notification.error('Erro ao carregar a lista de fornecedores.');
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
        (item.code && item.code.includes(term)) || 
        (item.cnpj && item.cnpj.includes(term)) ||
        (item.groupCode && item.groupCode.toLowerCase().includes(term)) ||
        (item.groupName && item.groupName.toLowerCase().includes(term)) ||
        (item.state && item.state.toLowerCase().includes(term))
      );
      this.filteredItems.set(filtered);
    }
    this.currentPage = 1;
    this.updatePagination();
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
    this.currentPage = 1;
    this.updatePagination();
    this.cdr.detectChanges();
  }

  updatePagination(): void {
    const startIndex = (this.currentPage - 1) * this.pageSize;
    const endIndex = startIndex + this.pageSize;
    this.fornecedoresPaginados = this.filteredItems().slice(startIndex, endIndex);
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

  selectFornecedor(row: Fornecedor): void {
    this.selectedCode = row.code;
    this.selectedStore = row.store;
    this.selectedGroupCode = row.groupCode || '';
    this.selectedGroupName = row.groupName || '';
    this.cdr.detectChanges();
  }

  onGroupChange(selectedGroup: any): void {
    if (selectedGroup && typeof selectedGroup === 'object') {
      this.selectedGroupCode = selectedGroup.value || selectedGroup.code || '';
      this.selectedGroupName = selectedGroup.label || selectedGroup.name || '';
    } else if (selectedGroup) {
      this.selectedGroupCode = selectedGroup;
      this.grupoService.getById(selectedGroup).subscribe({
        next: (res: any) => {
          this.selectedGroupName = res?.code || '';
          this.cdr.detectChanges();
        }
      });
    } else {
      this.selectedGroupCode = '';
      this.selectedGroupName = '';
    }
  }

  alterarGrupo(): void {
    if (!this.selectedCode || !this.selectedGroupCode) {
      this.notification.warning('Selecione um fornecedor e um grupo para realizar a alteração.');
      return;
    }

    const code = this.selectedCode;
    const store = this.selectedStore;
    const groupCode = this.selectedGroupCode;

    this.isLoading.set(true);
    this.cdr.detectChanges();

    this.service.updateGroup(code, store, groupCode).subscribe({
      next: (response: any) => {
        let message = 'Grupo do fornecedor alterado com sucesso.';
        if (response) {
          if (typeof response === 'string') {
            message = response;
          } else if (typeof response === 'object') {
            message = response.message || response.msg || response.messageDescription || message;
          }
        }
        this.notification.success(message);
        this.loadData();
        this.clearSelection();
      },
      error: (err) => {
        let errorMessage = 'Erro ao alterar grupo do fornecedor.';
        if (err) {
          if (typeof err === 'string') {
            errorMessage = err;
          } else if (err.error) {
            if (typeof err.error === 'string') {
              errorMessage = err.error;
            } else if (typeof err.error === 'object') {
              errorMessage = err.error.message || err.error.msg || err.error.messageDescription || errorMessage;
            }
          } else if (err.message) {
            errorMessage = err.message;
          }
        }
        this.notification.error(errorMessage);
        this.isLoading.set(false);
        this.cdr.detectChanges();
        console.error('Erro ao alterar grupo:', err);
      }
    });
  }

  clearSelection(): void {
    this.selectedCode = '';
    this.selectedStore = '';
    this.selectedGroupCode = '';
    this.selectedGroupName = '';
    this.cdr.detectChanges();
  }
}
