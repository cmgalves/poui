import { Component, OnInit } from '@angular/core';
import { ProdutoListService } from '../a_services/produto-list.service';
import { ProdutoModel } from '../model/produto/produtoModel';
import { PoPageAction } from '@po-ui/ng-components';

@Component({
    selector: 'app-produto-list',
    templateUrl: './produto-list.component.html',
    styleUrls: ['./produto-list.component.css']
})
export class ProdutoListComponent implements OnInit {
    produtos: ProdutoModel[] = [];
    produtosFiltrados: ProdutoModel[] = [];
    produtosPaginados: ProdutoModel[] = []; // Lista exibida na tela atual
    isLoading = false;

    public readonly pageActions: Array<PoPageAction> = [
        { label: 'Exportar Excel', action: this.exportToExcel.bind(this), icon: 'po-icon-download' }
    ];
    
    searchTerm: string = '';
    filterUdi: string = 'ALL';
    filterSituacao: string = 'LIBERADO'; 

    currentPage = 1;
    pageSize = 12;

    get totalPages(): number {
        return Math.ceil(this.produtosFiltrados.length / this.pageSize) || 1;
    }

    udiOptions: Array<{label: string, value: string}> = [];
    situacaoOptions: Array<{label: string, value: string}> = [];
    acoesTabela: Array<any> = [];
    private updatingUdi = new Set<string>();

    private normalizeUdiCode(value: any): string {
        const normalized = String(value || '').trim();
        return normalized === '' ? '2' : normalized;
    }

    private normalizeUdiLabel(value: any): string {
        return this.normalizeUdiCode(value) === '1' ? 'Sim' : 'Não';
    }

    private getOppositeUdiCode(value: string): string {
        return this.normalizeUdiCode(value) === '1' ? '2' : '1';
    }

    private normalizeSituacao(value: any): string {
        const normalized = String(value || '').trim();
        return normalized || 'LIBERADO';
    }

    // Definição das colunas
    colunas: Array<any> = [
        { property: 'B1_COD', label: 'Código' },
        { property: 'B1_DESC', label: 'Descrição' },
        { property: 'B1_UM', label: 'Unidade' },
        { property: 'B1_GRUPO', label: 'Grupo' },
        { property: 'B1_XREQUDI', label: 'UDI', type: 'link', link: 'UDI_ACTION_URL', action: this.toggleUdi.bind(this) },
        { property: 'B1_MSBLQL', label: 'SITUACAO', type: 'link', link: 'STATUS_URL' },
        { property: 'B1_TIPO', label: 'Tipo' },
        { property: 'B1_POSIPI', label: 'NCM' },
        { property: 'B1_CODBAR', label: 'Cód. Barras' },
        { property: 'B1_CODGTIN', label: 'GTIN' },
        { property: 'QTDE', label: 'Registro (Qtde)' }
    ];

    constructor(private produtoService: ProdutoListService) { }

    ngOnInit(): void {
        this.loadProdutos();
    }

    loadProdutos() {
        this.isLoading = true;
        this.produtoService.getProdutos().subscribe((res: any) => {
            const data = Array.isArray(res) ? res : (res.items || res.data || res.produtos || []);
            
            // Adiciona a propriedade STATUS_URL para injetar informações de cor no CSS sem pular de página
            this.produtos = data.map((item: any) => {
                const situacao = this.normalizeSituacao(item.B1_MSBLQL);
                const udiCode = this.normalizeUdiCode(item.B1_XREQUDI);
                const udi = this.normalizeUdiLabel(udiCode);
                
                let statusUrl = "javascript:void('liberado_nao')";
                if (situacao === 'BLOQUEADO') {
                    statusUrl = "javascript:void('bloqueado')";
                } else if (udi === 'Sim') {
                    statusUrl = "javascript:void('liberado_sim')";
                }

                return {
                    ...item,
                    B1_MSBLQL: situacao,
                    B1_XREQUDI_ORIG: udiCode,
                    B1_XREQUDI: udi,
                    UDI_ACTION_URL: "javascript:void('udi_toggle')",
                    STATUS_URL: statusUrl
                };
            });
            
            // Construir opções dos filtros baseados nos dados reais recebidos
            const udis = Array.from(new Set(this.produtos.map((p: any) => p.B1_XREQUDI ? p.B1_XREQUDI.trim() : ''))).sort();
            this.udiOptions = udis.map(u => ({ label: u as string, value: u as string }));
            this.udiOptions.unshift({ label: 'Todos', value: 'ALL' });

            const situacoes = Array.from(new Set(this.produtos.map((p: any) => this.normalizeSituacao(p.B1_MSBLQL)))).sort();
            this.situacaoOptions = situacoes.map(s => ({ label: s as string, value: s as string }));
            this.situacaoOptions.unshift({ label: 'Todos', value: 'ALL' });

            this.onSearch(); // Aplica filtros e copia para a lista filtrada
            this.isLoading = false;
        }, err => {
            console.error('Erro ao buscar produtos:', err);
            this.isLoading = false;
        });
    }

    onSearch() {
        const term = this.searchTerm ? this.searchTerm.toLowerCase() : '';
        
        this.produtosFiltrados = this.produtos.filter((item: any) => {
            // Filtro UDI
            if (this.filterUdi !== 'ALL') {
                const udiVal = item.B1_XREQUDI ? item.B1_XREQUDI.trim() : '';
                if (udiVal !== this.filterUdi) return false;
            }
            
            // Filtro Situação
            if (this.filterSituacao !== 'ALL') {
                const sitVal = this.normalizeSituacao(item.B1_MSBLQL);
                if (sitVal !== this.filterSituacao) return false;
            }

            // Pesquisa por texto em qualquer coluna
            if (term) {
                const match = Object.values(item).some(val => 
                    val !== null && val !== undefined && String(val).toLowerCase().includes(term)
                );
                if (!match) return false;
            }

            return true;
        });

        this.currentPage = 1; // Reseta para a primeira página após buscar
        this.updatePagination();
    }

    updatePagination() {
        const startIndex = (this.currentPage - 1) * this.pageSize;
        const endIndex = startIndex + this.pageSize;
        this.produtosPaginados = this.produtosFiltrados.slice(startIndex, endIndex);
    }

    nextPage() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.updatePagination();
        }
    }

    prevPage() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.updatePagination();
        }
    }

    toggleUdi(itemParam: any, rowParam?: any) {
        const item = rowParam || itemParam?.item || itemParam?.row || itemParam;
        const codigoProduto = String(item.B1_COD || '').trim();
        if (!codigoProduto || this.updatingUdi.has(codigoProduto)) {
            return;
        }

        const oldCode = this.normalizeUdiCode(item.B1_XREQUDI_ORIG);
        const newCode = this.getOppositeUdiCode(oldCode);

        this.updatingUdi.add(codigoProduto);
        item.B1_XREQUDI_ORIG = newCode;
        item.B1_XREQUDI = this.normalizeUdiLabel(newCode);
        this.onSearch();

        this.produtoService.toggleObrigatoriedadeUdi(item, newCode).subscribe({
            next: () => {
                this.updatingUdi.delete(codigoProduto);
                this.loadProdutos();
            },
            error: (err) => {
                item.B1_XREQUDI_ORIG = oldCode;
                item.B1_XREQUDI = this.normalizeUdiLabel(oldCode);
                this.onSearch();
                this.updatingUdi.delete(codigoProduto);
                console.error('Erro ao trocar obrigatoriedade UDI:', err);
            }
        });
    }

    exportToExcel() {
        if (!this.produtos || this.produtos.length === 0) {
            return;
        }

        const headers = this.colunas.map(col => col.label).join(';');

        const rows = this.produtos.map(item => {
            return this.colunas.map(col => {
                let val = item[col.property];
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
            link.setAttribute('download', 'produtos.csv');
            link.style.visibility = 'hidden';
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        }
    }
}
