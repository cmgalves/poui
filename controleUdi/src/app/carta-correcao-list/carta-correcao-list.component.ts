import { Component, OnInit, ViewChild } from '@angular/core';
import { CartaCorrecaoListService } from '../a_services/carta-correcao-list.service';
import { PoComboOption, PoDialogService, PoModalAction, PoModalComponent, PoNotificationService, PoPageAction } from '@po-ui/ng-components';
import { CurrentUserService } from '../a_services/current-user.service';
import { AmarracaoService } from '../a_services/amarracao.service';

@Component({
    selector: 'app-carta-correcao-list',
    templateUrl: './carta-correcao-list.component.html',
    styleUrls: ['./carta-correcao-list.component.css']
})
export class CartaCorrecaoListComponent implements OnInit {
    @ViewChild('modalCadastro', { static: true }) modalCadastro!: PoModalComponent;
    @ViewChild('modalNotas', { static: true }) modalNotas!: PoModalComponent;
    @ViewChild('modalLotes', { static: true }) modalLotes!: PoModalComponent;

    motivosList: Array<any> = [];
    motivosOptions: Array<PoComboOption> = [];

    todosLotes: Array<any> = [];
    todasAmarracoes: Array<any> = [];
    lotesOptions: Array<any> = [];
    lotesDisponiveis: Array<any> = [];
    lotesFiltrados: Array<any> = [];
    lotesPaginados: Array<any> = [];
    isLoading = false;

    // Estado para seleção de Notas Fiscais
    notasFiscais: Array<any> = [];
    notasFiltradas: Array<any> = [];
    notasPaginadas: Array<any> = [];
    isNotasLoading = false;
    searchNotaTerm: string = '';
    currentNotaPage = 1;
    notaPageSize = 10;

    notaFiscalSelecionada: any = null;

    cartasCorrecao: Array<any> = [];
    cartasFiltradas: Array<any> = [];
    cartasPaginadas: Array<any> = [];

    searchLoteTerm: string = '';
    currentLotePage = 1;
    lotePageSize = 10;

    searchTerm: string = '';
    currentPage = 1;
    pageSize = 12;

    isEditMode = false;
    formCarta: any = {
        ZCC_FILIAL: '',
        ZCC_DOC: '',
        ZCC_SERIE: '',
        ZCC_CLIENT: '',
        ZCC_LOJA: '',
        ZCC_EMISSA: '',
        ZCC_ITEM: '',
        ZCC_COD: '',
        ZCC_LOCAL: '',
        ZCC_LOTECT: '',
        ZCC_QUANT: '',
        ZCC_DTVALI: '',
        ZCC_TRANSP: '',
        ZCC_CODMOT: '',
        ZCC_MOTCCE: '',
        ZCC_MSGCCE: '',
        ZCC_USER: '',
        ZCC_PEDIDO: '',
        ZCC_ITEMPV: ''
    };

    get totalPages(): number {
        return Math.ceil(this.cartasFiltradas.length / this.pageSize) || 1;
    }

    colunas: Array<any> = [
        { property: 'ZCC_FILIAL', label: 'Filial' },
        { property: 'ZCC_DOC', label: 'Documento' },
        { property: 'ZCC_SERIE', label: 'Série' },
        { property: 'ZCC_CLIENT', label: 'Cliente' },
        { property: 'ZCC_LOJA', label: 'Loja' },
        { property: 'ZCC_EMISSA', label: 'Emissão' },
        { property: 'ZCC_ITEM', label: 'Item' },
        { property: 'ZCC_COD', label: 'Código' },
        { property: 'ZCC_LOCAL', label: 'Local' },
        { property: 'ZCC_LOTECT', label: 'Lote' },
        { property: 'ZCC_QUANT', label: 'Quantidade' },
        { property: 'ZCC_DTVALI', label: 'Validade' },
        { property: 'ZCC_TRANSP', label: 'Transportadora' },
        { property: 'ZCC_CODMOT', label: 'Cód. Motivo' },
        { property: 'ZCC_MOTCCE', label: 'Motivo CCe' },
        { property: 'ZCC_MSGCCE', label: 'Mensagem CCe' },
        { property: 'ZCC_USER', label: 'Usuário' },
        { property: 'ZCC_PEDIDO', label: 'Pedido' },
        { property: 'ZCC_ITEMPV', label: 'Item PV' },
        { property: 'recno', label: 'Recno' }
    ];

    public readonly pageActions: Array<PoPageAction> = [
        { label: 'Incluir', action: this.abrirIncluir.bind(this), icon: 'po-icon-plus' }
    ];

    acoesTabela: Array<any> = [
        { label: 'Alterar', action: this.abrirAlterar.bind(this), icon: 'po-icon-edit' },
        { label: 'Excluir', action: this.confirmarExclusao.bind(this), icon: 'po-icon-delete', type: 'danger' }
    ];

    public readonly modalConfirmAction: PoModalAction = {
        action: () => {
            this.salvar();
        },
        label: 'Salvar'
    };

    public readonly modalCancelAction: PoModalAction = {
        action: () => {
            this.modalCadastro.close();
        },
        label: 'Cancelar'
    };

    // Configurações para Notas Fiscais
    colunasNotas: Array<any> = [
        { property: 'F2_FILIAL', label: 'Filial' },
        { property: 'F2_DOC', label: 'Documento' },
        { property: 'F2_SERIE', label: 'Série' },
        { property: 'D2_COD', label: 'Código' },
        { property: 'D2_ITEM', label: 'Item' },
        { property: 'D2_LOTECTL', label: 'Lote' },
        { property: 'D2_QUANT', label: 'Quantidade' },
        { property: 'D2_EMISSAO', label: 'Emissão' },
        { property: 'F2_CLIENT', label: 'Cliente' },
        { property: 'F2_LOJA', label: 'Loja' },
        { property: 'D2_LOCAL', label: 'Local' },
        { property: 'D2_DTVALID', label: 'Validade' },
        { property: 'F2_TRANSP', label: 'Transportadora' },
        { property: 'D2_PEDIDO', label: 'Pedido' },
        { property: 'D2_ITEMPV', label: 'Item PV' }
    ];

    acoesNotas: Array<any> = [
        { label: 'Selecionar', action: this.selecionarNota.bind(this), icon: 'po-icon-ok' }
    ];

    public readonly modalNotasCancelAction: PoModalAction = {
        action: () => {
            this.modalNotas.close();
        },
        label: 'Cancelar'
    };

    colunasLotes: Array<any> = [
        { property: 'B8_LOTECTL', label: 'Lote' },
        { property: 'B8_SALDO', label: 'Saldo', type: 'number' },
        { property: 'B8_DTVALID_FORM', label: 'Validade' },
        { property: 'A5_CODBAR', label: 'Código de Barras' },
        { property: 'nomeFor', label: 'Fornecedor' },
        { property: 'nomeFab', label: 'Fabricante' },
        { property: 'prioridadeLabel', label: 'Prioridade' }
    ];

    acoesLotes: Array<any> = [
        { label: 'Selecionar', action: this.selecionarLote.bind(this), icon: 'po-icon-ok' }
    ];

    public readonly modalLotesCancelAction: PoModalAction = {
        action: () => {
            this.modalLotes.close();
        },
        label: 'Cancelar'
    };

    constructor(
        private cartaCorrecaoService: CartaCorrecaoListService,
        private amarracaoService: AmarracaoService,
        private poNotification: PoNotificationService,
        private dialog: PoDialogService,
        private currentUserService: CurrentUserService
    ) { }

    ngOnInit(): void {
        this.loadCartas();
        this.loadMotivosCCE();
        this.loadLotesEAmarracoes();
    }

    private formatarData(data: string): string {
        if (!data || data.length !== 8) {
            return data;
        }
        // Converte YYYYMMDD para DD/MM/YYYY
        return `${data.substring(6, 8)}/${data.substring(4, 6)}/${data.substring(0, 4)}`;
    }

    private converterParaDatePicker(data: string): string {
        if (!data || !data.includes('/')) {
            return data;
        }
        // Converte DD/MM/YYYY para YYYY-MM-DD
        const parts = data.split('/');
        if (parts.length === 3) {
            return `${parts[2]}-${parts[1]}-${parts[0]}`;
        }
        return data;
    }

    private formatarParaApi(data: string | Date): string {
        if (!data) return '';
        if (typeof data === 'string') {
            const limpo = data.replace(/-/g, '').replace(/\//g, '');
            if (limpo.length === 8) {
                return limpo;
            }
            if (limpo.length > 8) {
                return limpo.substring(0, 8);
            }
        }
        if (data instanceof Date) {
            const y = data.getFullYear();
            const m = String(data.getMonth() + 1).padStart(2, '0');
            const d = String(data.getDate()).padStart(2, '0');
            return `${y}${m}${d}`;
        }
        try {
            const dateObj = new Date(data);
            if (!isNaN(dateObj.getTime())) {
                const y = dateObj.getFullYear();
                const m = String(dateObj.getMonth() + 1).padStart(2, '0');
                const d = String(dateObj.getDate()).padStart(2, '0');
                return `${y}${m}${d}`;
            }
        } catch {}
        return String(data);
    }

    loadCartas() {
        this.isLoading = true;
        this.cartaCorrecaoService.getCartasCorrecao().subscribe({
            next: (res: any) => {
                const data = Array.isArray(res) ? res : (res.data || res.items || []);
                this.cartasCorrecao = data.map((item: any) => {
                    return {
                        ...item,
                        ZCC_EMISSA: this.formatarData(item.ZCC_EMISSA),
                        ZCC_DTVALI: this.formatarData(item.ZCC_DTVALI)
                    };
                });
                this.onSearch();
                this.isLoading = false;
            },
            error: (err) => {
                console.error('Erro ao buscar cartas de correção:', err);
                this.poNotification.error('Erro ao carregar as cartas de correção.');
                this.isLoading = false;
            }
        });
    }

    onSearch() {
        const term = this.searchTerm ? this.searchTerm.toLowerCase().trim() : '';

        if (!term) {
            this.cartasFiltradas = [...this.cartasCorrecao];
        } else {
            this.cartasFiltradas = this.cartasCorrecao.filter((item: any) => {
                return Object.values(item).some(val => 
                    val !== null && val !== undefined && String(val).toLowerCase().includes(term)
                );
            });
        }

        this.currentPage = 1;
        this.updatePagination();
    }

    updatePagination() {
        const startIndex = (this.currentPage - 1) * this.pageSize;
        const endIndex = startIndex + this.pageSize;
        this.cartasPaginadas = this.cartasFiltradas.slice(startIndex, endIndex);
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

    abrirIncluir() {
        this.searchNotaTerm = '';
        this.notasFiscais = [];
        this.notasFiltradas = [];
        this.notasPaginadas = [];
        this.currentNotaPage = 1;
        this.isNotasLoading = true;
        
        this.modalNotas.open();

        this.cartaCorrecaoService.getNotasFiscais().subscribe({
            next: (res: any) => {
                const data = Array.isArray(res) ? res : (res.data || res.items || []);
                this.notasFiscais = data.map((nota: any) => {
                    return {
                        ...nota,
                        D2_EMISSAO: this.formatarData(nota.D2_EMISSAO),
                        D2_DTVALID: this.formatarData(nota.D2_DTVALID)
                    };
                });
                this.onSearchNota();
                this.isNotasLoading = false;
            },
            error: (err) => {
                console.error('Erro ao buscar notas fiscais:', err);
                this.poNotification.error('Erro ao carregar as notas fiscais.');
                this.isNotasLoading = false;
                this.modalNotas.close();
            }
        });
    }

    onSearchNota() {
        const term = this.searchNotaTerm ? this.searchNotaTerm.toLowerCase().trim() : '';

        if (!term) {
            this.notasFiltradas = [...this.notasFiscais];
        } else {
            this.notasFiltradas = this.notasFiscais.filter((item: any) => {
                return Object.values(item).some(val => 
                    val !== null && val !== undefined && String(val).toLowerCase().includes(term)
                );
            });
        }

        this.currentNotaPage = 1;
        this.updateNotaPagination();
    }

    updateNotaPagination() {
        const startIndex = (this.currentNotaPage - 1) * this.notaPageSize;
        const endIndex = startIndex + this.notaPageSize;
        this.notasPaginadas = this.notasFiltradas.slice(startIndex, endIndex);
    }

    nextNotaPage() {
        if (this.currentNotaPage < this.totalNotaPages) {
            this.currentNotaPage++;
            this.updateNotaPagination();
        }
    }

    prevNotaPage() {
        if (this.currentNotaPage > 1) {
            this.currentNotaPage--;
            this.updateNotaPagination();
        }
    }

    get totalNotaPages(): number {
        return Math.ceil(this.notasFiltradas.length / this.notaPageSize) || 1;
    }

    selecionarNota(nota: any) {
        this.isEditMode = false;
        this.notaFiscalSelecionada = nota;
        
        const loteOriginal = nota.D2_LOTECTL || '';
        const produtoOriginal = nota.D2_COD || '';
        const quantOriginal = Number(nota.D2_QUANT) || 0;
        const loggedUser = this.currentUserService.user?.id ? String(this.currentUserService.user.id).trim().substring(0, 6) : '';

        this.formCarta = {
            ZCC_FILIAL: nota.F2_FILIAL || '02',
            ZCC_DOC: nota.F2_DOC || '',
            ZCC_SERIE: nota.F2_SERIE || '',
            ZCC_CLIENT: nota.F2_CLIENT || '',
            ZCC_LOJA: nota.F2_LOJA || '',
            ZCC_ITEM: nota.D2_ITEM || '',
            ZCC_COD: nota.D2_COD || '',
            ZCC_LOCAL: nota.D2_LOCAL || '',
            ZCC_LOTECT: loteOriginal, // Traz o lote da nota fiscal selecionada
            ZCC_QUANT: String(nota.D2_QUANT || ''), // Traz a quantidade como string
            ZCC_DTVALI: this.converterParaDatePicker(nota.D2_DTVALID),
            ZCC_TRANSP: nota.F2_TRANSP || '',
            ZCC_PEDIDO: nota.D2_PEDIDO || '',
            ZCC_ITEMPV: nota.D2_ITEMPV || '',
            
            // Não preencher conforme solicitado
            ZCC_CODMOT: '',
            ZCC_USER: loggedUser,
            ZCC_MOTCCE: '',
            ZCC_MSGCCE: '',
            
            // Emissão preenchida a partir da emissão da Nota Fiscal
            ZCC_EMISSA: this.converterParaDatePicker(nota.D2_EMISSAO)
        };

        this.atualizarLotesDisponiveis(produtoOriginal, loteOriginal, quantOriginal);

        this.modalNotas.close();
        this.modalCadastro.open();
    }

    abrirAlterar(row: any) {
        this.isEditMode = true;
        this.formCarta = { ...row };
        
        // Converte as datas formatadas em DD/MM/YYYY para o padrão ISO YYYY-MM-DD do DatePicker
        this.formCarta.ZCC_EMISSA = this.converterParaDatePicker(row.ZCC_EMISSA);
        this.formCarta.ZCC_DTVALI = this.converterParaDatePicker(row.ZCC_DTVALI);
        
        this.modalCadastro.open();
    }

    salvar() {
        // Validação dos campos obrigatórios
        const obrigatorios = [
            { campo: 'ZCC_FILIAL', label: 'Filial' },
            { campo: 'ZCC_LOCAL', label: 'Local (Almoxarifado)' },
            { campo: 'ZCC_DOC', label: 'Nº Documento' },
            { campo: 'ZCC_SERIE', label: 'Série' },
            { campo: 'ZCC_COD', label: 'Cód. Produto' },
            { campo: 'ZCC_PEDIDO', label: 'Pedido' },
            { campo: 'ZCC_CLIENT', label: 'Cliente' },
            { campo: 'ZCC_LOJA', label: 'Loja' },
            { campo: 'ZCC_EMISSA', label: 'Emissão' }
        ];

        const faltantes = obrigatorios
            .filter(item => !this.formCarta[item.campo] || String(this.formCarta[item.campo]).trim() === '')
            .map(item => item.label);

        if (faltantes.length > 0) {
            this.poNotification.warning(`Os seguintes campos são obrigatórios: ${faltantes.join(', ')}.`);
            return;
        }

        // Validação específica da filial iniciar com '02'
        if (this.formCarta.ZCC_FILIAL && !String(this.formCarta.ZCC_FILIAL).startsWith('02')) {
            this.poNotification.warning("O campo Filial deve iniciar com '02'.");
            return;
        }

        // Validação específica para lote em branco
        if (!this.formCarta.ZCC_LOTECT || String(this.formCarta.ZCC_LOTECT).trim() === '') {
            this.poNotification.warning("O Lote não pode estar em branco.");
            return;
        }

        // Validação específica para quantidade zero ou em branco
        const quantNum = Number(this.formCarta.ZCC_QUANT) || 0;
        if (quantNum === 0 || !this.formCarta.ZCC_QUANT || String(this.formCarta.ZCC_QUANT).trim() === '') {
            this.poNotification.warning("A quantidade não pode ser zero ou vazia.");
            return;
        }

        this.isLoading = true;
        const tpAcao = this.isEditMode ? 'A' : 'I';

        const payload = {
            ...this.formCarta,
            ZCC_EMISSA: this.formatarParaApi(this.formCarta.ZCC_EMISSA),
            ZCC_DTVALI: this.formatarParaApi(this.formCarta.ZCC_DTVALI),
            tpAcao: tpAcao
        };

        this.cartaCorrecaoService.salvarCartaCorrecao(payload).subscribe({
            next: () => {
                this.poNotification.success(`Carta de correção ${this.isEditMode ? 'alterada' : 'incluída'} com sucesso!`);
                this.modalCadastro.close();
                this.loadCartas();
            },
            error: (err) => {
                console.error('Erro ao gravar carta de correção:', err);
                this.poNotification.error('Erro ao gravar a carta de correção. Verifique o console.');
                this.isLoading = false;
            }
        });
    }

    confirmarExclusao(row: any) {
        this.dialog.confirm({
            title: 'Excluir Carta de Correção',
            message: `Tem certeza que deseja excluir permanentemente a carta de correção do Produto ${row.ZCC_COD} na Nota Fiscal ${row.ZCC_DOC}?`,
            confirm: () => {
                this.isLoading = true;
                
                const payload = {
                    ...row,
                    ZCC_EMISSA: this.formatarParaApi(row.ZCC_EMISSA),
                    ZCC_DTVALI: this.formatarParaApi(row.ZCC_DTVALI),
                    tpAcao: 'E'
                };

                this.cartaCorrecaoService.salvarCartaCorrecao(payload).subscribe({
                    next: () => {
                        this.poNotification.success('Carta de correção excluída com sucesso!');
                        this.loadCartas();
                    },
                    error: (err) => {
                        console.error('Erro ao excluir carta de correção:', err);
                        this.poNotification.error('Erro ao excluir a carta de correção. Verifique o console.');
                        this.isLoading = false;
                    }
                });
            }
        });
    }

    loadMotivosCCE() {
        this.cartaCorrecaoService.getMotivosCCE().subscribe({
            next: (res: any) => {
                const data = Array.isArray(res) ? res : (res.data || res.items || []);
                this.motivosList = data;
                this.motivosOptions = data.map((motivo: any) => ({
                    label: `${motivo.ZX5_CHAVE.trim()} - ${motivo.ZX5_DESCRI.trim()}`,
                    value: motivo.ZX5_CHAVE.trim()
                }));
            },
            error: (err) => {
                console.error('Erro ao buscar motivos de CCE:', err);
                this.poNotification.error('Erro ao carregar os motivos de CCE.');
            }
        });
    }

    onMotivoChange(chave: any) {
        if (!chave) return;
        const chaveStr = String(chave).padStart(3, '0');
        const motivoObj = this.motivosList.find(m => m.ZX5_CHAVE === chaveStr || m.ZX5_CHAVE === chave);
        if (motivoObj) {
            this.formCarta.ZCC_MOTCCE = motivoObj.ZX5_DESCRI;
        }
    }

    loadLotesEAmarracoes() {
        this.cartaCorrecaoService.getLotesProduto().subscribe({
            next: (res: any) => {
                this.todosLotes = res.data || [];
            },
            error: (err) => console.error('Erro ao carregar todos os lotes:', err)
        });

        this.amarracaoService.getAmarracoes().subscribe({
            next: (res: any) => {
                this.todasAmarracoes = res.data || [];
            },
            error: (err) => console.error('Erro ao carregar amarrações:', err)
        });
    }

    atualizarLotesDisponiveis(produto: string, loteOriginal: string, quantidade: number) {
        // Encontra o lote original na lista geral de lotes para obter o A5_CODBAR dele
        const loteOrigObj = this.todosLotes.find(
            (l: any) => l.B8_PRODUTO === produto && l.B8_LOTECTL === loteOriginal
        );
        const codBarOrig = loteOrigObj ? loteOrigObj.A5_CODBAR : '';

        // Busca a amarração original do produto pelo A5_CODBAR correspondente do lote de origem
        const amarracaoOrigObj = this.todasAmarracoes.find(
            (a: any) => a.A5_PRODUTO === produto && (codBarOrig ? a.A5_CODBAR === codBarOrig : true)
        );
        const fornOrig = amarracaoOrigObj ? amarracaoOrigObj.A5_FORNECE : '';
        const fabrOrig = amarracaoOrigObj ? amarracaoOrigObj.A5_FABR : '';

        // Filtra os lotes do mesmo produto, com saldo maior que a quantidade informada, excluindo o próprio lote de origem
        const lotesFiltrados = this.todosLotes.filter((lote: any) => {
            return (
                lote.B8_PRODUTO === produto &&
                lote.B8_LOTECTL !== loteOriginal &&
                Number(lote.B8_SALDO) > quantidade
            );
        });

        // Mapeia e calcula a prioridade com base na amarração
        const lotesComPrioridade = lotesFiltrados.map((lote: any) => {
            const amarracaoLote = this.todasAmarracoes.find(
                (a: any) => a.A5_PRODUTO === produto && (lote.A5_CODBAR ? a.A5_CODBAR === lote.A5_CODBAR : true)
            );

            const fornLote = amarracaoLote ? amarracaoLote.A5_FORNECE : '';
            const fabrLote = amarracaoLote ? amarracaoLote.A5_FABR : '';
            const nomeFor = amarracaoLote ? amarracaoLote.NOMEFOR : '';
            const nomeFab = amarracaoLote ? amarracaoLote.NOMEFAB : '';

            let prioridade = 0;
            let prioridadeLabel = 'Baixa';
            if (fornOrig && fornLote === fornOrig && fabrOrig && fabrLote === fabrOrig) {
                prioridade = 3; // Mesmo fornecedor e mesmo fabricante
                prioridadeLabel = 'Muito Alta (Forn + Fabr)';
            } else if (fornOrig && fornLote === fornOrig) {
                prioridade = 2; // Mesmo fornecedor
                prioridadeLabel = 'Alta (Forn)';
            } else if (fabrOrig && fabrLote === fabrOrig) {
                prioridade = 1; // Mesmo fabricante
                prioridadeLabel = 'Média (Fabr)';
            }

            return {
                ...lote,
                B8_DTVALID_FORM: this.formatarData(lote.B8_DTVALID),
                prioridade,
                prioridadeLabel,
                nomeFor: nomeFor ? nomeFor.trim() : '',
                nomeFab: nomeFab ? nomeFab.trim() : ''
            };
        });

        // Ordena por prioridade decrescente e depois por saldo disponível decrescente
        lotesComPrioridade.sort((a: any, b: any) => {
            if (b.prioridade !== a.prioridade) {
                return b.prioridade - a.prioridade;
            }
            return Number(b.B8_SALDO) - Number(a.B8_SALDO);
        });

        this.lotesDisponiveis = lotesComPrioridade;
        this.onSearchLote();
    }

    onLoteTrocaChange(loteCode: any) {
        if (!loteCode) return;
        const option = this.lotesOptions.find((opt: any) => opt.value === loteCode) as any;
        if (option && option.loteObj) {
            const loteObj = option.loteObj;
            if (loteObj.B8_DTVALID) {
                this.formCarta.ZCC_DTVALI = this.converterParaDatePicker(this.formatarData(loteObj.B8_DTVALID));
            }
        }
    }

    onQuantidadeChange() {
        if (this.isEditMode) return;
        if (this.notaFiscalSelecionada) {
            const produto = this.notaFiscalSelecionada.D2_COD || '';
            const loteOriginal = this.notaFiscalSelecionada.D2_LOTECTL || '';
            const quantidade = Number(this.formCarta.ZCC_QUANT) || 0;

            this.atualizarLotesDisponiveis(produto, loteOriginal, quantidade);

            // Se o lote anteriormente selecionado sumiu das opções, limpa a seleção
            const loteAtual = this.formCarta.ZCC_LOTECT;
            const loteAindaValido = loteAtual === loteOriginal || this.lotesDisponiveis.some((opt: any) => opt.B8_LOTECTL === loteAtual);
            if (!loteAindaValido) {
                this.formCarta.ZCC_LOTECT = '';
                this.formCarta.ZCC_DTVALI = '';
            }
        }
    }

    abrirSelecaoLotes() {
        this.searchLoteTerm = '';
        this.currentLotePage = 1;
        this.onSearchLote();
        this.modalLotes.open();
    }

    onSearchLote() {
        const term = this.searchLoteTerm ? this.searchLoteTerm.toLowerCase().trim() : '';

        if (!term) {
            this.lotesFiltrados = [...this.lotesDisponiveis];
        } else {
            this.lotesFiltrados = this.lotesDisponiveis.filter((item: any) => {
                return (
                    (item.B8_LOTECTL && item.B8_LOTECTL.toLowerCase().includes(term)) ||
                    (item.nomeFor && item.nomeFor.toLowerCase().includes(term)) ||
                    (item.nomeFab && item.nomeFab.toLowerCase().includes(term))
                );
            });
        }

        this.currentLotePage = 1;
        this.updateLotePagination();
    }

    updateLotePagination() {
        const startIndex = (this.currentLotePage - 1) * this.lotePageSize;
        const endIndex = startIndex + this.lotePageSize;
        this.lotesPaginados = this.lotesFiltrados.slice(startIndex, endIndex);
    }

    nextLotePage() {
        if (this.currentLotePage < this.totalLotePages) {
            this.currentLotePage++;
            this.updateLotePagination();
        }
    }

    prevLotePage() {
        if (this.currentLotePage > 1) {
            this.currentLotePage--;
            this.updateLotePagination();
        }
    }

    get totalLotePages(): number {
        return Math.ceil(this.lotesFiltrados.length / this.lotePageSize) || 1;
    }

    selecionarLote(loteItem: any) {
        this.formCarta.ZCC_LOTECT = loteItem.B8_LOTECTL;
        if (loteItem.B8_DTVALID) {
            this.formCarta.ZCC_DTVALI = this.converterParaDatePicker(this.formatarData(loteItem.B8_DTVALID));
        }
        this.modalLotes.close();
    }
}
