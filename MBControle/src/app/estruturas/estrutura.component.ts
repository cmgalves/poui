import {
  ChangeDetectionStrategy,
  ChangeDetectorRef,
  Component,
  computed,
  effect,
  inject,
  signal,
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import {
  PoButtonModule,
  PoContainerModule,
  PoFieldModule,
  PoLoadingModule,
  PoNotificationService,
  PoPageModule,
  PoTableColumn,
  PoTableModule,
} from '@po-ui/ng-components';
import { EstruturaService, EstruturaRecord } from '../services/estrutura.service';

@Component({
  selector: 'app-estrutura',
  imports: [
    CommonModule,
    FormsModule,
    PoPageModule,
    PoContainerModule,
    PoButtonModule,
    PoFieldModule,
    PoLoadingModule,
    PoTableModule,
  ],
  templateUrl: './estrutura.component.html',
  styleUrls: ['./estrutura.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class EstruturaComponent {
  private readonly estruturaService = inject(EstruturaService);
  private readonly poNotification = inject(PoNotificationService);
  private readonly cdr = inject(ChangeDetectorRef);

  readonly items = this.estruturaService.itemsSignal;
  readonly loading = this.estruturaService.loadingSignal;
  readonly error = this.estruturaService.errorSignal;
  readonly apiOnline = this.estruturaService.apiOnlineSignal;

  readonly searchTerm = signal('');
  readonly currentPage = signal(1);
  readonly itemsPerPage = signal(15);
  readonly sortColumn = signal<string>('');
  readonly sortType = signal<'ascending' | 'descending' | null>(null);

  readonly columns = computed((): PoTableColumn[] => {
    const firstItem = this.items()[0];
    if (!firstItem) {
      return [];
    }

    return Object.keys(firstItem).map((property) => {
      const isDesc = property.toLowerCase().includes('desc');
      return {
        property,
        label: this.humanizeLabel(property),
        width: isDesc ? '500px' : '140px',
        type: typeof firstItem[property] === 'number' ? 'number' : 'string',
      } as PoTableColumn;
    });
  });

  readonly filteredItems = computed(() => {
    const query = this.searchTerm().toLowerCase().trim();
    const allItems = this.items();
    const sortBy = this.sortColumn();
    const sortDir = this.sortType();

    let result = [...allItems];

    // Filtragem por termo de busca rápida
    if (query) {
      result = result.filter((item) =>
        Object.values(item).some((value) =>
          String(value ?? '')
            .toLowerCase()
            .includes(query),
        ),
      );
    }

    // Ordenação Dinâmica Baseada em todos os dados
    if (sortBy && sortDir) {
      result.sort((a: any, b: any) => {
        let valueA = a[sortBy];
        let valueB = b[sortBy];

        // Se for string, compara ignorando maiúsculas e minúsculas
        if (typeof valueA === 'string' && typeof valueB === 'string') {
          return sortDir === 'ascending'
            ? valueA.localeCompare(valueB)
            : valueB.localeCompare(valueA);
        }

        // Para valores numéricos ou outros
        if (valueA === undefined || valueA === null) valueA = 0;
        if (valueB === undefined || valueB === null) valueB = 0;

        if (valueA < valueB) return sortDir === 'ascending' ? -1 : 1;
        if (valueA > valueB) return sortDir === 'ascending' ? 1 : -1;
        return 0;
      });
    }

    return result;
  });

  readonly pagedItems = computed(() => {
    const data = this.filteredItems();
    const page = this.currentPage();
    const limit = this.itemsPerPage();
    const startIndex = (page - 1) * limit;
    return data.slice(startIndex, startIndex + limit);
  });

  readonly totalPages = computed(() => {
    const total = this.filteredItems().length;
    return Math.max(1, Math.ceil(total / this.itemsPerPage()));
  });

  readonly totalItems = computed(() => this.filteredItems().length);

  constructor() {
    effect(() => {
      this.items();
      this.loading();
      this.error();
      this.apiOnline();
      this.searchTerm();
      this.currentPage();
      this.itemsPerPage();
      this.sortColumn();
      this.sortType();
      this.cdr.markForCheck();
    });
  }

  onSearchChange(value: string): void {
    this.searchTerm.set(value);
    this.currentPage.set(1);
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
    this.currentPage.set(1); // Retorna à primeira página ao reordenar
  }

  refresh(): void {
    this.estruturaService.loadItems();
    this.poNotification.success('Catálogo de estruturas atualizado com sucesso.');
  }

  clearFilters(): void {
    this.searchTerm.set('');
    this.currentPage.set(1);
  }

  private humanizeLabel(key: string): string {
    return String(key)
      .replace(/_/g, ' ')
      .replace(/([a-z])([A-Z])/g, '$1 $2')
      .replace(/(^|\s)\S/g, (match) => match.toUpperCase());
  }
}
