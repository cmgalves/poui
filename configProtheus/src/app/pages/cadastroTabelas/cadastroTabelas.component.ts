import { Component, OnInit } from '@angular/core';
import { HttpErrorResponse } from '@angular/common/http';

import {
  PoNotificationService,
  PoPageAction,
  PoTableColumn,
} from '@po-ui/ng-components';

import { cadTabelas, createEmptycadTabelas } from '../../models/cadTabelas.model';
import { Zx5Service } from '../../services/cadTabelas.service';
import { AuthService } from '../../services/auth.service';
import { ProtheusDetectorService } from '../../services/protheus-detector.service';

@Component({
  selector: 'app-cadastroTabelas',
  templateUrl: './cadastroTabelas.component.html',
  styleUrls: ['./cadastroTabelas.component.css'],
  standalone: false,
})
export class CadastroTabelasComponent implements OnInit {
  cadastro: cadTabelas = createEmptycadTabelas();
  isSaving = false;
  isLoadingRecords = false;
  records: cadTabelas[] = [];

  readonly tableColumns: PoTableColumn[] = [
    { property: 'ZX5_TABELA', label: 'Tabela' },
    { property: 'ZX5_CHAVE', label: 'Chave' },
    { property: 'ZX5_DESCRI', label: 'Descricao' },
    { property: 'ZX5_TRUFAL', label: 'Booleano', type: 'boolean' },
    { property: 'ZX5_DECHAR', label: 'De Char' },
    { property: 'ZX5_TECHAR', label: 'Ate Char' },
    { property: 'ZX5_DENUME', label: 'De Numero', type: 'number' },
    { property: 'ZX5_TENUME', label: 'Ate Numero', type: 'number' },
  ];

  get actions(): PoPageAction[] {
    return [
      {
        label: 'Salvar',
        action: this.save.bind(this),
        disabled: this.isSaving,
      },
      {
        label: 'Limpar',
        action: this.clear.bind(this),
        disabled: this.isSaving,
      },
    ];
  }

  constructor(
    private readonly notification: PoNotificationService,
    private readonly zx5Service: Zx5Service,
    private readonly authService: AuthService,
    private readonly protheusDetector: ProtheusDetectorService,
  ) {}

  ngOnInit(): void {
    this.protheusDetector.initializeFromUrl();
    this.loadRecords();
  }

  save(): void {
    if (this.isSaving) {
      return;
    }

    const validation = this.validateForm();
    if (!validation.valid) {
      this.notification.warning(validation.message);
      return;
    }

    this.isSaving = true;

    this.zx5Service.create(this.cadastro).subscribe({
      next: () => {
        this.notification.success('Registro salvo com sucesso.');
        this.clear();
        this.isSaving = false;
        this.loadRecords();
      },
      error: (error: unknown) => {
        this.notification.error(this.getErrorMessage(error));
        this.isSaving = false;
      },
    });
  }

  clear(): void {
    this.cadastro = createEmptycadTabelas();
  }

  private loadRecords(): void {
    this.isLoadingRecords = true;

    this.zx5Service.list().subscribe({
      next: (data) => {
        this.records = Array.isArray(data) ? data : [];
        this.isLoadingRecords = false;
      },
      error: (error: unknown) => {
        this.records = [];
        this.isLoadingRecords = false;

        if (this.shouldIgnoreUnauthorizedInProtheus(error)) {
          return;
        }

        this.notification.warning(this.getListErrorMessage(error));
      },
    });
  }

  private shouldIgnoreUnauthorizedInProtheus(error: unknown): boolean {
    return (
      error instanceof HttpErrorResponse &&
      error.status === 401 &&
      this.protheusDetector.isAccessingFromProtheus() &&
      !this.authService.isAuthenticated()
    );
  }

  private getListErrorMessage(error: unknown): string {
    if (error instanceof HttpErrorResponse) {
      if (error.status === 401) {
        return 'Nao foi possivel carregar os registros: sessao expirada.';
      }

      if (error.statusText && error.statusText !== 'Unknown Error') {
        return `Erro ao carregar registros: ${error.statusText}`;
      }
    }

    return 'Nao foi possivel carregar os registros cadastrados.';
  }

  private validateForm(): { valid: boolean; message: string } {
    if (!this.cadastro.ZX5_TABELA.trim()) {
      return { valid: false, message: 'Tabela é obrigatória.' };
    }
    if (!this.cadastro.ZX5_CHAVE.trim()) {
      return { valid: false, message: 'Chave da Tabela é obrigatória.' };
    }
    if (!this.cadastro.ZX5_DESCRI.trim()) {
      return { valid: false, message: 'Descrição é obrigatória.' };
    }
    return { valid: true, message: '' };
  }

  private getErrorMessage(error: unknown): string {
    if (error instanceof HttpErrorResponse) {
      // Tratamento específico para erro 401 (Não autenticado)
      if (error.status === 401) {
        if (this.protheusDetector.isAccessingFromProtheus()) {
          return 'Nao foi possivel autenticar a API no contexto Protheus. Verifique o repasse do token no app configtp.';
        }

        return 'Autenticação necessária. Por favor, faça login novamente.';
      }

      // Tenta extrair mensagem de erro do servidor
      const responseMessage = error.error?.message ?? error.error?.error ?? error.error?.detail;

      if (typeof responseMessage === 'string' && responseMessage.trim()) {
        return responseMessage;
      }

      // Se há uma mensagem de status, usa-a
      if (error.statusText && error.statusText !== 'Unknown Error') {
        return `Erro ${error.status}: ${error.statusText}`;
      }
    }

    return 'Não foi possível salvar o registro.';
  }
}
