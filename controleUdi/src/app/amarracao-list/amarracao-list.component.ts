import { Component, OnInit } from '@angular/core';
import { AmarracaoService } from '../a_services/amarracao.service';
import { AmarracaoModel } from '../model/amarracao/amarracaoModel';
import { PoTableColumn, PoPageAction, PoNotificationService } from '@po-ui/ng-components';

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
    private updatingAmarracoes = new Set<string>();

    public readonly pageActions: Array<PoPageAction> = [
        { label: 'Exportar Excel', action: this.exportToExcel.bind(this), icon: 'po-icon-download' }
    ];

    colunas: Array<PoTableColumn> = [
        { property: 'A5_PRODUTO', label: 'Cód. Produto', width: '130px', sortable: true },
        { property: 'DESCRICAO', label: 'Descrição Produto', sortable: true },
        { property: 'A5_FORNECE', label: 'Cód. Fornecedor', width: '150px', sortable: true },
        { property: 'A5_LOJA', label: 'Loja', width: '80px', sortable: true },
        { property: 'NOMEFOR', label: 'Nome Fornecedor', sortable: true },
        { property: 'A5_FABR', label: 'Cód. Fabricante', width: '150px', sortable: true },
        { property: 'A5_FALOJA', label: 'Loja Fabricante', width: '120px', sortable: true },
        { property: 'NOMEFAB', label: 'Nome Fabricante', sortable: true },
        // { property: 'A5_XCODUDI', label: 'Cód. UDI', width: '150px', sortable: true },
        { property: 'A5_XUDILIB', label: 'UDI', width: '100px', type: 'link', link: 'UDI_ACTION_URL', action: this.toggleUdi.bind(this), sortable: true },
        { property: 'A5_CODBAR', label: 'Cód. Barras / UDI', width: '180px', sortable: true }
    ];

    page: number = 1;
    readonly pageSize: number = 15;

    constructor(
        private amarracaoService: AmarracaoService,
        private poNotification: PoNotificationService
    ) { }

    ngOnInit(): void {
        this.loadAmarracoes();
    }

    loadAmarracoes() {
        this.isLoading = true;
        this.amarracaoService.getAmarracoes().subscribe({
            next: (res: any) => {
                const data = res.data || [];
                this.amarracoes = data.map((item: any) => {
                    const udiOrig = item.A5_XUDILIB || 'NAO';
                    const udiText = udiOrig === 'SIM' ? 'Sim' : 'Não';
                    return {
                        ...item,
                        A5_XUDILIB_ORIG: udiOrig,
                        A5_XUDILIB: udiText,
                        UDI_ACTION_URL: udiOrig === 'SIM' ? "javascript:void('udi_sim')" : "javascript:void('udi_nao')"
                    };
                });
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
            return Object.entries(item).some(([key, val]) => 
                key !== 'UDI_ACTION_URL' && val !== null && val !== undefined && String(val).toLowerCase().includes(term)
            );
        });
    }

    toggleUdi(itemParam: any, rowParam?: any) {
        const item = rowParam || itemParam?.item || itemParam?.row || itemParam;
        
        const filial = String(item.A5_FILIAL || '').trim();
        const produto = String(item.A5_PRODUTO || '').trim();
        const fornece = String(item.A5_FORNECE || '').trim();
        const loja = String(item.A5_LOJA || '').trim();
        const fabr = String(item.A5_FABR || '').trim();
        const faloja = String(item.A5_FALOJA || '').trim();
        
        const key = `${filial}_${produto}_${fornece}_${loja}_${fabr}_${faloja}`;
        
        if (this.updatingAmarracoes.has(key)) {
            return;
        }

        const oldOrig = item.A5_XUDILIB_ORIG || 'NAO';
        const newOrig = oldOrig === 'SIM' ? 'NAO' : 'SIM';

        this.updatingAmarracoes.add(key);
        
        // Atualização visual otimista
        item.A5_XUDILIB_ORIG = newOrig;
        item.A5_XUDILIB = newOrig === 'SIM' ? 'Sim' : 'Não';
        item.UDI_ACTION_URL = newOrig === 'SIM' ? "javascript:void('udi_sim')" : "javascript:void('udi_nao')";
        
        this.amarracaoService.toggleUdiLib(item, newOrig).subscribe({
            next: () => {
                this.updatingAmarracoes.delete(key);
                this.poNotification.success(`Liberação UDI do produto ${produto} atualizada com sucesso.`);
            },
            error: (err) => {
                this.updatingAmarracoes.delete(key);
                // Reverte em caso de erro
                item.A5_XUDILIB_ORIG = oldOrig;
                item.A5_XUDILIB = oldOrig === 'SIM' ? 'Sim' : 'Não';
                item.UDI_ACTION_URL = oldOrig === 'SIM' ? "javascript:void('udi_sim')" : "javascript:void('udi_nao')";
                
                console.error('Erro ao atualizar liberação UDI:', err);
                this.poNotification.error('Ocorreu um erro ao atualizar a liberação do UDI.');
            }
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

    exportToExcel() {
        if (!this.amarracoes || this.amarracoes.length === 0) {
            return;
        }

        const headers = this.colunas.map(col => col.label).join(';');

        const rows = this.amarracoes.map(item => {
            return this.colunas.map(col => {
                let val = item[col.property];
                
                if (col.property === 'A5_XUDILIB') {
                    val = val === 'SIM' ? 'Sim' : (val === 'NAO' ? 'Não' : val);
                }

                if (val === null || val === undefined) {
                    val = '';
                } else {
                    val = String(val).replace(/"/g, '""');
                    if (val.includes(';') || val.includes('\n') || val.includes('\r') || val.includes('"')) {
                        val = `"${val}"`;
                    }
                }
                return val;
            }).join(';');
        });

        const csvContent = '\uFEFF' + [headers, ...rows].join('\r\n');
        const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
        const link = document.createElement('a');
        if (link.download !== undefined) {
            const url = URL.createObjectURL(blob);
            link.setAttribute('href', url);
            link.setAttribute('download', 'amarracoes.csv');
            link.style.visibility = 'hidden';
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        }
    }
}
