import { Component, OnInit, ViewChild } from '@angular/core';
import { PoNotificationService, PoPageAction, PoPageFilter, PoModalComponent, PoModalAction } from '@po-ui/ng-components';
import { Zx5ListService } from './zx5-list.service';
import { Zx5 } from '../model/zx5Model';
import { first } from 'rxjs/operators';

@Component({
    selector: 'app-zx5-list',
    templateUrl: './zx5-list.component.html',
    styleUrls: ['./zx5-list.component.css']
})
export class Zx5ListComponent implements OnInit {

    zx5List: Array<any> = [];
    filteredZx5List: Array<any> = [];
    colunasTable: Array<any> = [];
    showFormPanel = false;
    panelTitle = '';
    formMode: 'create' | 'edit' | 'delete' | null = null;
    selectedTabela = '';
    selectedChave = '';

    @ViewChild('csvModal') csvModal!: PoModalComponent;
    csvText = '';

    processCsvAction: PoModalAction = {
        action: () => {
             this.processCsv();
        },
        label: 'Processar Importação'
    };

    pageActions: Array<PoPageAction> = [
        { label: 'Incluir Registro', action: this.addZx5.bind(this), icon: 'po-icon-plus' },
        { label: 'Importar Módulos', action: this.openCsvModal.bind(this), icon: 'po-icon-upload' }
    ];

    filterSettings: PoPageFilter = {
        action: this.onSearch.bind(this),
        placeholder: 'Pesquisar...'
    };

    zx5Values = {
        filial: '',
        tabela: '',
        chave: '',
        descri: '',
        truFal: '',
        deChar: '',
        teChar: '',
        deNume: null as number | null,
        teNume: null as number | null,
        deData: '',
        teData: '',
        memo: ''
    };

    fields: Array<any> = [
        { property: 'tabela', label: 'Tabela', divider: 'Identificação', maxLength: 3, required: true },
        { property: 'chave', label: 'Chave', maxLength: 6, required: true },
        { property: 'descri', label: 'Descrição', maxLength: 150 },
        {
            property: 'truFal',
            label: 'Verdadeiro/Falso',
            options: [
                { label: 'Verdadeiro', value: 'T' },
                { label: 'Falso', value: 'F' }
            ]
        },
        { property: 'deChar', label: 'De (Char)', divider: 'Faixas', maxLength: 20 },
        { property: 'teChar', label: 'Até (Char)', maxLength: 20 },
        { property: 'deNume', label: 'De (Numérico)', type: 'number' },
        { property: 'teNume', label: 'Até (Numérico)', type: 'number' },
        { property: 'deData', label: 'De (Data)', maxLength: 8 },
        { property: 'teData', label: 'Até (Data)', maxLength: 8 }
        ,
        { property: 'memo', label: 'Memo', maxLength: 255 }
    ];

    updateZx5(row: any) {
        this.openFormPanel('edit', row);
    }

    deleteZx5(row: any) {
        this.openFormPanel('delete', row);
    }

    addZx5() {
        this.formMode = 'create';
        this.panelTitle = 'Inclusão de Registro';
        this.showFormPanel = true;
        this.selectedTabela = '';
        this.selectedChave = '';
        this.resetFormValues();
        window.scrollTo({ top: 0, behavior: 'smooth' });
    }

    openCsvModal() {
        this.csvText = '';
        this.csvModal.open();
    }

    async processCsv() {
        if (!this.csvText || !this.csvText.trim()) {
            this.poNotification.warning('Insira o texto do CSV para processar.');
            return;
        }

        const lines = this.csvText.split('\n').map(l => l.trim()).filter(l => l);
        let successCount = 0;
        let errorCount = 0;

        this.processCsvAction.loading = true;
        
        try {
            for (const line of lines) {
                const cols = line.split(';');
                if (cols.length < 3) continue;

                const col1 = cols[0].trim();
                const col2 = cols[1].trim(); 
                const col3 = cols[2].trim(); 

                const zx5 = new Zx5();
                zx5.filial = '';
                zx5.tabela = 'MOD';
                // Usando as 3 últimas letras para gerar uma chave única como 'ATF', 'COM', 'EST', etc.
                zx5.chave = col2.slice(-3); 
                zx5.descri = col3;
                zx5.deChar = col2;                     
                zx5.deNume = Number(col1) || 0;
                
                // Manda zero ou branco conforme restrições
                zx5.teNume = 0;
                zx5.truFal = '';
                zx5.teChar = '';
                zx5.deData = '';
                zx5.teData = '';
                zx5.memo = '';

                try {
                    await new Promise((resolve, reject) => {
                        this.zx5ListService.postZx5(zx5).pipe(first()).subscribe({
                            next: resolve,
                            error: reject
                        });
                    });
                    successCount++;
                } catch (err: any) {
                    errorCount++;
                    const msg = this.getErrorMessage(err);
                    console.error(`Falha ao importar linha: ${line} -> ${msg}`);
                }
            }
        } finally {
            this.processCsvAction.loading = false;
        }

        this.csvModal.close();
        
        if (successCount > 0) {
            this.updateZx5List();
        }
        
        if (errorCount > 0) {
            this.poNotification.warning(`Processamento com erros. Sucessos: ${successCount}. Falhas: ${errorCount} (Verifique o console).`);
        } else if (successCount > 0) {
            this.poNotification.success(`Processamento concluído com sucesso. Sucessos: ${successCount}.`);
        }
    }

    cancelFormPanel() {
        this.showFormPanel = false;
        this.formMode = null;
    }

    submitFormPanel() {
        if (this.formMode === 'create') {
            this.insertZx5();
            return;
        }
        if (this.formMode === 'edit') {
            this.saveZx5Changes();
            return;
        }
        if (this.formMode === 'delete') {
            this.confirmDeleteZx5();
        }
    }

    private openFormPanel(mode: 'edit' | 'delete', row: any) {
        console.log('Botão acionado na linha:', row);
        this.formMode = mode;
        this.selectedTabela = row.tabela;
        this.selectedChave = row.chave;
        this.panelTitle = mode === 'edit' ? 'Alteração de Registro' : 'Exclusão de Registro';
        this.showFormPanel = true;

        // O endpoint de detalhe /zx5/{tabela}/{chave} não existe neste backend.
        // Para edição/exclusão, usamos os dados já retornados na listagem.
        this.fillFormValues(row as Zx5);

        window.scrollTo({ top: 0, behavior: 'smooth' });
    }

    private insertZx5(): void {
        const zx5 = this.buildZx5FromForm();
        this.zx5ListService
            .postZx5(zx5)
            .pipe(first())
            .subscribe(() => {
                this.poNotification.success('Registro incluído com sucesso');
                this.updateZx5List();
                this.cancelFormPanel();
            }, err => this.poNotification.error(this.getErrorMessage(err)));
    }

    private saveZx5Changes(): void {
        const zx5 = this.buildZx5FromForm();
        this.zx5ListService
            .putZx5(zx5)
            .pipe(first())
            .subscribe(() => {
                this.poNotification.success('Registro alterado com sucesso');
                this.updateZx5List();
                this.cancelFormPanel();
            }, err => this.poNotification.error(this.getErrorMessage(err)));
    }

    private confirmDeleteZx5(): void {
        const zx5 = this.buildZx5FromForm();
        this.zx5ListService
            .deleteZx5(zx5)
            .pipe(first())
            .subscribe(() => {
                this.poNotification.success('Registro excluído com sucesso');
                this.updateZx5List();
                this.cancelFormPanel();
            }, err => this.poNotification.error(this.getErrorMessage(err)));
    }

    private buildZx5FromForm(): Zx5 {
        const zx5 = new Zx5();
        zx5.filial = this.zx5Values.filial;
        zx5.tabela = this.zx5Values.tabela;
        zx5.chave = this.zx5Values.chave;
        zx5.descri = this.zx5Values.descri;
        zx5.truFal = this.zx5Values.truFal ?? '';
        zx5.deChar = this.zx5Values.deChar;
        zx5.teChar = this.zx5Values.teChar;
        zx5.deNume = this.zx5Values.deNume;
        zx5.teNume = this.zx5Values.teNume;
        zx5.deData = this.zx5Values.deData;
        zx5.teData = this.zx5Values.teData;
        zx5.memo = this.zx5Values.memo;
        return zx5;
    }

    private fillFormValues(zx5: Zx5): void {
        this.zx5Values = {
            filial: zx5.filial || '',
            tabela: zx5.tabela || '',
            chave: zx5.chave || '',
            descri: zx5.descri || '',
            truFal: zx5.truFal ?? '',
            deChar: zx5.deChar || '',
            teChar: zx5.teChar || '',
            deNume: zx5.deNume ?? null,
            teNume: zx5.teNume ?? null,
            deData: zx5.deData || '',
            teData: zx5.teData || '',
            memo: zx5.memo || ''
        };
    }

    private resetFormValues(): void {
        this.zx5Values = {
            filial: '',
            tabela: '',
            chave: '',
            descri: '',
            truFal: '',
            deChar: '',
            teChar: '',
            deNume: null,
            teNume: null,
            deData: '',
            teData: '',
            memo: ''
        };
    }

    private getErrorMessage(err: any): string {
        let backendMsg = '';
        const backendError = err?.error;

        // Extrai a mensagem mais especifica do backend
        if (backendError?.errorMessage) {
            try {
                const parsedError = JSON.parse(backendError.errorMessage);
                const messageParts = [
                    this.decodeBackendText(parsedError.message),
                    this.decodeBackendText(parsedError.detailedMessage)
                ].filter(Boolean);
                
                // Se a mensagem e o detalhe forem iguais, usamos apenas uma vez para não ficar duplicado
                const uniqueParts = Array.from(new Set(messageParts));

                if (uniqueParts.length > 0) {
                    backendMsg = uniqueParts.join(' - ');
                }
            } catch {
                backendMsg = backendError.errorMessage;
            }
        } else if (typeof backendError === 'string' && backendError.trim()) {
            backendMsg = backendError;
        } else if (backendError?.message) {
            backendMsg = backendError.message;
        }

        // Se o backend retornou mensagem customizada (Ex: Registro já existe...), mostra ela pura
        if (backendMsg) {
            return backendMsg;
        }

        // Fallbacks baseados no status HTTP para quando a resposta não tem mensagem útil
        if (err?.status === 409) {
            return 'Este registro já está cadastrado (Conflito de dados).';
        }
        if (err?.status === 404) {
            return 'Recurso/Registro não encontrado.';
        }
        if (err?.status === 0) {
            return 'Não foi possível conectar ao servidor. Verifique sua conexão ou se a API está rodando.';
        }

        if (err?.message) {
            return err.message;
        }

        return 'Não foi possível executar a operação.';
    }

    private decodeBackendText(value: string | undefined): string {
        if (!value) {
            return '';
        }
        try {
            return decodeURIComponent(escape(value)).trim();
        } catch {
            return value.trim();
        }
    }

    constructor(
        private zx5ListService: Zx5ListService,
        private poNotification: PoNotificationService
    ) { }

    ngOnInit(): void {
        this.updateZx5List();
        this.colunasTable = this.zx5ListService.getColumns();
        this.colunasTable.push({ 
            property: 'rowActions', 
            label: 'Ações', 
            type: 'columnTemplate',
            width: '200px'
        });
    }

    updateZx5List(): void {
        this.zx5ListService.getZx5List().subscribe(
            response => {
                this.zx5List = response;
                this.filteredZx5List = [...this.zx5List];
            },
            err => this.poNotification.error(this.getErrorMessage(err))
        );
    }

    onSearch(searchTerm: string) {
        if (!searchTerm) {
            this.filteredZx5List = [...this.zx5List];
            return;
        }

        const lowerTerm = searchTerm.toLowerCase();
        this.filteredZx5List = this.zx5List.filter(item => {
            return Object.values(item).some(val => 
                val !== null && val !== undefined && String(val).toLowerCase().includes(lowerTerm)
            );
        });
    }
}
