import { Component, OnInit } from '@angular/core';
import { AmarracaoService } from './amarracao.service';
import { AmarracaoModel } from '../model/amarracao/amarracaoModel';
import { PoTableColumn } from '@po-ui/ng-components';

@Component({
    selector: 'app-amarracao-list',
    templateUrl: './amarracao-list.component.html',
    styleUrls: ['./amarracao-list.component.css']
})
export class AmarracaoListComponent implements OnInit {
    amarracoes: AmarracaoModel[] = [];
    amarracoesFiltradas: AmarracaoModel[] = [];
    isLoading = false;
    searchTerm: string = '';

    colunas: Array<PoTableColumn> = [
        { property: 'A5_PRODUTO', label: 'Cód. Produto', width: '130px', sortable: true },
        { property: 'DESCRICAO', label: 'Descrição Produto', sortable: true },
        { property: 'A5_FORNECE', label: 'Cód. Fornecedor', width: '150px', sortable: true },
        { property: 'A5_LOJA', label: 'Loja', width: '80px', sortable: true },
        { property: 'NOMEFOR', label: 'Nome Fornecedor', sortable: true },
        { property: 'A5_FABR', label: 'Cód. Fabricante', width: '150px', sortable: true },
        { property: 'A5_FALOJA', label: 'Loja Fabricante', width: '120px', sortable: true },
        { property: 'NOMEFAB', label: 'Nome Fabricante', sortable: true },
        { property: 'A5_XCODUDI', label: 'Cód. UDI', width: '150px', sortable: true },
        { property: 'A5_XUDI', label: 'UDI', width: '100px', type: 'label', sortable: true, labels: [
            { value: 'S', color: 'color-10', label: 'Sim' },
            { value: 'N', color: 'color-07', label: 'Não' }
        ]},
        { property: 'A5_CODBAR', label: 'Cód. Barras', width: '180px', sortable: true }
    ];

    page: number = 1;
    readonly pageSize: number = 15;

    constructor(private amarracaoService: AmarracaoService) { }

    ngOnInit(): void {
        this.loadAmarracoes();
    }

    loadAmarracoes() {
        this.isLoading = true;
        this.amarracaoService.getAmarracoes().subscribe({
            next: (res: any) => {
                this.amarracoes = res.data || [];
                this.amarracoesFiltradas = [...this.amarracoes];
                this.page = 1;
                this.isLoading = false;
            },
            error: (err) => {
                console.error('Erro ao buscar amarrações:', err);
                this.isLoading = false;
            }
        });
    }

    onSearch() {
        this.page = 1;
        if (!this.searchTerm) {
            this.amarracoesFiltradas = [...this.amarracoes];
            return;
        }
        const term = this.searchTerm.toLowerCase();
        this.amarracoesFiltradas = this.amarracoes.filter(item => {
            return Object.values(item).some(val => 
                val !== null && val !== undefined && String(val).toLowerCase().includes(term)
            );
        });
    }

    get amarracoesPaginadas(): AmarracaoModel[] {
        const startIndex = (this.page - 1) * this.pageSize;
        return this.amarracoesFiltradas.slice(startIndex, startIndex + this.pageSize);
    }

    totalPages(): number {
        return Math.ceil(this.amarracoesFiltradas.length / this.pageSize) || 1;
    }

    prevPage() {
        if (this.page > 1) {
            this.page--;
        }
    }

    nextPage() {
        if (this.page < this.totalPages()) {
            this.page++;
        }
    }

    getStartRecord(): number {
        if (this.amarracoesFiltradas.length === 0) return 0;
        return (this.page - 1) * this.pageSize + 1;
    }

    getEndRecord(): number {
        const end = this.page * this.pageSize;
        return end > this.amarracoesFiltradas.length ? this.amarracoesFiltradas.length : end;
    }

    onSort(event: any) {
        const { column, type } = event;
        if (!column || !column.property) return;

        this.amarracoesFiltradas = [...this.amarracoesFiltradas].sort((a, b) => {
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

        this.page = 1;
    }
}
