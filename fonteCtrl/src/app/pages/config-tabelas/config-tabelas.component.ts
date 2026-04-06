import { HttpClient, HttpHeaders } from '@angular/common/http';
import { AfterViewInit, Component, ViewChild } from '@angular/core';
import { FormBuilder, Validators } from '@angular/forms';
import {
  PoModalAction,
  PoModalComponent,
  PoNotificationService,
  PoTableAction,
  PoTableColumn,
} from '@po-ui/ng-components';
import { finalize } from 'rxjs';

interface Zx5Config {
  ZX5_FILIAL: string;
  ZX5_TABELA: string;
  ZX5_CHAVE: string;
  ZX5_DESCRI: string;
  ZX5_TRUFAL: string;
  ZX5_DECHAR: string;
  ZX5_TECHAR: string;
  ZX5_DENUME: number | null;
  ZX5_TENUME: number | null;
  ZX5_DEDATA: string;
  ZX5_TEDATA: string;
  ZX5_MEMO: string;
  rowActions?: string[];
}

@Component({
  selector: 'app-config-tabelas',
  templateUrl: './config-tabelas.component.html',
  styleUrls: ['./config-tabelas.component.css'],
  standalone: false,
})
export class ConfigTabelasComponent implements AfterViewInit {
  @ViewChild('credentialsModal', { static: true }) credentialsModal!: PoModalComponent;

  private readonly credentialsStorageKey = 'config-tabelas-zx5-auth';
  private readonly defaultApiUrl = `${window.location.protocol}//${window.location.hostname}:3557/rest/CFGZX5API/zx5`;

  activeApiUrl = this.defaultApiUrl;

  readonly zx5Form;
  readonly credentialsForm;
  readonly searchControl;
  zx5Config: Zx5Config[] = [];
  filteredZx5Config: Zx5Config[] = [];
  isLoadingApi = false;
  isFormVisible = false;

  private editingKey: { filial: string; tabela: string; chave: string } | null = null;
  private authCredentials: { user: string; password: string; apiUrl: string } | null = null;

  readonly zx5Columns: PoTableColumn[] = [
    { property: 'ZX5_FILIAL', label: 'Filial', width: '8%' },
    { property: 'ZX5_TABELA', label: 'Tabela', width: '8%' },
    { property: 'ZX5_CHAVE', label: 'Chave', width: '10%' },
    { property: 'ZX5_DESCRI', label: 'Descricao', width: '26%' },
    { property: 'ZX5_TRUFAL', label: 'Char F/T', width: '8%' },
    { property: 'ZX5_DECHAR', label: 'De Char', width: '10%' },
    { property: 'ZX5_TECHAR', label: 'Ate Char', width: '10%' },
    { property: 'ZX5_DENUME', label: 'De Numero', width: '10%' },
    { property: 'ZX5_TENUME', label: 'Ate Numero', width: '10%' },
    {
      property: 'rowActions',
      label: 'Acoes',
      type: 'icon',
      width: '90px',
      icons: [
        {
          value: 'edit',
          icon: 'an an-pencil',
          color: 'color-07',
          tooltip: 'Alterar',
          action: (item: Zx5Config) => this.editZx5(item),
        },
        {
          value: 'delete',
          icon: 'an an-trash',
          color: 'color-08',
          tooltip: 'Excluir',
          action: (item: Zx5Config) => this.removeZx5(item),
        },
      ],
    },
  ];

  readonly credentialsPrimaryAction: PoModalAction = {
    label: 'Conectar',
    action: () => this.confirmCredentialsAndLoad(),
  };

  readonly credentialsSecondaryAction: PoModalAction = {
    label: 'Cancelar',
    action: () => this.credentialsModal.close(),
  };

  constructor(
    private readonly formBuilder: FormBuilder,
    private readonly notification: PoNotificationService,
    private readonly http: HttpClient,
  ) {
    this.zx5Form = this.formBuilder.group({
      ZX5_FILIAL: ['01', [Validators.required, Validators.maxLength(2)]],
      ZX5_TABELA: ['', [Validators.required, Validators.maxLength(3)]],
      ZX5_CHAVE: ['', [Validators.required, Validators.maxLength(6)]],
      ZX5_DESCRI: ['', [Validators.required, Validators.maxLength(150)]],
      ZX5_TRUFAL: ['F', [Validators.required, Validators.maxLength(1)]],
      ZX5_DECHAR: ['', [Validators.maxLength(25)]],
      ZX5_TECHAR: ['', [Validators.maxLength(20)]],
      ZX5_DENUME: [null],
      ZX5_TENUME: [null],
      ZX5_DEDATA: [''],
      ZX5_TEDATA: [''],
      ZX5_MEMO: [''],
    });

    this.credentialsForm = this.formBuilder.group({
      user: ['', [Validators.required]],
      password: ['', [Validators.required]],
      apiUrl: ['', [Validators.required]],
    });

    this.searchControl = this.formBuilder.control('');
    this.searchControl.valueChanges.subscribe(() => this.updateFilteredZx5Config());

    const storedCredentials = this.readStoredCredentials();
    if (storedCredentials) {
      this.authCredentials = storedCredentials;
      this.activeApiUrl = storedCredentials.apiUrl;
      this.credentialsForm.patchValue(storedCredentials);
    } else {
      this.credentialsForm.patchValue({ apiUrl: this.defaultApiUrl });
    }
  }

  ngAfterViewInit(): void {
    setTimeout(() => {
      if (this.authCredentials) {
        this.loadZx5FromApi();
        return;
      }

      this.openCredentialsModal();
    }, 0);
  }

  toggleForm(): void {
    this.isFormVisible = !this.isFormVisible;
    if (!this.isFormVisible) {
      this.editingKey = null;
      this.clearZx5Form();
    }
  }

  requestApiLoad(): void {
    if (!this.authCredentials) {
      this.openCredentialsModal();
      return;
    }

    this.loadZx5FromApi();
  }

  openCredentialsDialog(): void {
    this.openCredentialsModal();
  }

  saveZx5(): void {
    const zx5 = this.normalizeZx5(this.readZx5Form());

    if (!zx5.ZX5_FILIAL || !zx5.ZX5_TABELA || !zx5.ZX5_CHAVE || !zx5.ZX5_DESCRI) {
      this.notification.warning('Preencha os campos obrigatorios da ZX5: Filial, Tabela, Chave e Descricao.');
      return;
    }

    if (this.editingKey) {
      this.zx5Config = this.zx5Config.map(row =>
        row.ZX5_FILIAL === this.editingKey!.filial &&
          row.ZX5_TABELA === this.editingKey!.tabela &&
          row.ZX5_CHAVE === this.editingKey!.chave
          ? this.decorateZx5Item(zx5)
          : row,
      );
      this.updateFilteredZx5Config();
      this.editingKey = null;
      this.isFormVisible = false;
      this.clearZx5Form();
      this.notification.success('Registro ZX5 alterado com sucesso.');
      return;
    }

    const duplicate = this.zx5Config.some(
      item =>
        item.ZX5_FILIAL === zx5.ZX5_FILIAL &&
        item.ZX5_TABELA === zx5.ZX5_TABELA &&
        item.ZX5_CHAVE === zx5.ZX5_CHAVE,
    );

    if (duplicate) {
      this.notification.warning(
        `Registro ZX5 ja cadastrado para ${zx5.ZX5_FILIAL}/${zx5.ZX5_TABELA}/${zx5.ZX5_CHAVE}.`,
      );
      return;
    }

    this.zx5Config = [...this.zx5Config, this.decorateZx5Item(zx5)];
    this.updateFilteredZx5Config();
    this.isFormVisible = false;
    this.clearZx5Form();
    this.notification.success('Registro ZX5 cadastrado com sucesso.');
  }

  clearZx5Form(): void {
    this.zx5Form.reset({
      ZX5_FILIAL: '01',
      ZX5_TABELA: '',
      ZX5_CHAVE: '',
      ZX5_DESCRI: '',
      ZX5_TRUFAL: 'F',
      ZX5_DECHAR: '',
      ZX5_TECHAR: '',
      ZX5_DENUME: null,
      ZX5_TENUME: null,
      ZX5_DEDATA: '',
      ZX5_TEDATA: '',
      ZX5_MEMO: '',
    });
  }

  private editZx5(item: Zx5Config): void {
    this.editingKey = { filial: item.ZX5_FILIAL, tabela: item.ZX5_TABELA, chave: item.ZX5_CHAVE };
    this.zx5Form.setValue({
      ZX5_FILIAL: item.ZX5_FILIAL,
      ZX5_TABELA: item.ZX5_TABELA,
      ZX5_CHAVE: item.ZX5_CHAVE,
      ZX5_DESCRI: item.ZX5_DESCRI,
      ZX5_TRUFAL: item.ZX5_TRUFAL,
      ZX5_DECHAR: item.ZX5_DECHAR,
      ZX5_TECHAR: item.ZX5_TECHAR,
      ZX5_DENUME: item.ZX5_DENUME as null,
      ZX5_TENUME: item.ZX5_TENUME as null,
      ZX5_DEDATA: item.ZX5_DEDATA,
      ZX5_TEDATA: item.ZX5_TEDATA,
      ZX5_MEMO: item.ZX5_MEMO,
    });
    this.isFormVisible = true;
  }

  private removeZx5(item: Zx5Config): void {
    this.zx5Config = this.zx5Config.filter(
      row =>
        !(row.ZX5_FILIAL === item.ZX5_FILIAL && row.ZX5_TABELA === item.ZX5_TABELA && row.ZX5_CHAVE === item.ZX5_CHAVE),
    );
    this.updateFilteredZx5Config();
    this.notification.success(`Registro ZX5 ${item.ZX5_FILIAL}/${item.ZX5_TABELA}/${item.ZX5_CHAVE} excluido.`);
  }

  private openCredentialsModal(): void {
    this.credentialsModal.open();
  }

  private confirmCredentialsAndLoad(): void {
    const user = (this.credentialsForm.value.user || '').toString().trim();
    const password = (this.credentialsForm.value.password || '').toString();
    const apiUrl = (this.credentialsForm.value.apiUrl || '').toString().trim().replace(/\/$/, '');

    if (!user || !password || !apiUrl) {
      this.notification.warning('Informe usuario, senha e URL da API ZX5.');
      return;
    }

    this.authCredentials = { user, password, apiUrl };
    this.activeApiUrl = apiUrl;
    this.storeCredentials(this.authCredentials);
    this.credentialsModal.close();
    setTimeout(() => this.loadZx5FromApi(), 0);
  }

  private loadZx5FromApi(): void {
    if (!this.authCredentials || this.isLoadingApi) {
      return;
    }

    const authorization = btoa(`${this.authCredentials.user}:${this.authCredentials.password}`);
    const headers = new HttpHeaders({ Authorization: `Basic ${authorization}` });

    this.isLoadingApi = true;

    this.http
      .get<unknown>(this.activeApiUrl, { headers })
      .pipe(
        finalize(() => {
          setTimeout(() => {
            this.isLoadingApi = false;
          }, 0);
        }),
      )
      .subscribe({
        next: response => {
          const items = this.extractApiItems(response).map(item => this.normalizeApiItem(item));
          this.zx5Config = items.map(item => this.decorateZx5Item(item));
          this.updateFilteredZx5Config();
          setTimeout(() => {
            this.notification.success(`Lista ZX5 atualizada com ${items.length} registro(s).`);
          }, 0);
        },
        error: (err: { status?: number }) => {
          setTimeout(() => {
            const status = err?.status ?? 0;
            const base = status === 401 || status === 403
              ? 'Usuario ou senha invalidos.'
              : status === 0
                ? `Sem resposta do servidor (${this.activeApiUrl}). Verifique se a porta e protocolo (http/https) estao corretos.`
                : `Erro ${status} ao consultar a API ZX5.`;
            this.notification.error(`${base} Use o botao 'Alterar login' para corrigir a URL ou credenciais.`);
          }, 0);
        },
      });
  }

  private extractApiItems(response: unknown): Array<Record<string, unknown>> {
    if (Array.isArray(response)) {
      return response.filter(item => !!item && typeof item === 'object') as Array<Record<string, unknown>>;
    }

    if (!!response && typeof response === 'object') {
      const record = response as Record<string, unknown>;
      const candidates = ['items', 'data', 'result', 'results', 'value', 'zx5', 'records'];

      for (const key of candidates) {
        const value = record[key];
        if (Array.isArray(value)) {
          return value.filter(item => !!item && typeof item === 'object') as Array<Record<string, unknown>>;
        }
      }

      if ('ZX5_FILIAL' in record || 'zx5_filial' in record) {
        return [record];
      }
    }

    return [];
  }

  private normalizeApiItem(item: Record<string, unknown>): Zx5Config {
    return {
      ZX5_FILIAL: this.toLimitedString(this.readString(item, ['ZX5_FILIAL', 'zx5_filial']), 2, true),
      ZX5_TABELA: this.toLimitedString(this.readString(item, ['ZX5_TABELA', 'zx5_tabela']), 3, true),
      ZX5_CHAVE: this.toLimitedString(this.readString(item, ['ZX5_CHAVE', 'zx5_chave']), 6, true),
      ZX5_DESCRI: this.toLimitedString(this.readString(item, ['ZX5_DESCRI', 'zx5_descri']), 150, false),
      ZX5_TRUFAL: this.toTrufalChar(this.readValue(item, ['ZX5_TRUFAL', 'zx5_trufal'])),
      ZX5_DECHAR: this.toLimitedString(this.readString(item, ['ZX5_DECHAR', 'zx5_dechar']), 25, false),
      ZX5_TECHAR: this.toLimitedString(this.readString(item, ['ZX5_TECHAR', 'zx5_techar']), 20, false),
      ZX5_DENUME: this.toNumberOrNull(this.readValue(item, ['ZX5_DENUME', 'zx5_denume'])),
      ZX5_TENUME: this.toNumberOrNull(this.readValue(item, ['ZX5_TENUME', 'zx5_tenume'])),
      ZX5_DEDATA: this.readString(item, ['ZX5_DEDATA', 'zx5_dedata']),
      ZX5_TEDATA: this.readString(item, ['ZX5_TEDATA', 'zx5_tedata']),
      ZX5_MEMO: this.readString(item, ['ZX5_MEMO', 'zx5_memo']),
    };
  }

  private readValue(item: Record<string, unknown>, keys: string[]): unknown {
    for (const key of keys) {
      if (key in item) {
        return item[key];
      }
    }

    return '';
  }

  private readString(item: Record<string, unknown>, keys: string[]): string {
    const value = this.readValue(item, keys);
    if (value === null || value === undefined) {
      return '';
    }

    return String(value).trim();
  }

  private toTrufalChar(value: unknown): string {
    if (typeof value === 'boolean') {
      return value ? 'T' : 'F';
    }

    const normalized = String(value ?? '')
      .trim()
      .toUpperCase();

    if (['T', 'TRUE', '1', 'S', 'SIM', 'Y', 'YES'].includes(normalized)) {
      return 'T';
    }

    return 'F';
  }

  private toNumberOrNull(value: unknown): number | null {
    if (value === null || value === undefined || value === '') {
      return null;
    }

    const number = Number(value);
    return Number.isFinite(number) ? number : null;
  }

  private toLimitedString(value: string, maxLength: number, upperCase: boolean): string {
    const formatted = upperCase ? value.toUpperCase() : value;
    return formatted.slice(0, maxLength);
  }

  private updateFilteredZx5Config(): void {
    const searchValue = String(this.searchControl.value ?? '')
      .trim()
      .toUpperCase();

    if (!searchValue) {
      this.filteredZx5Config = [...this.zx5Config];
      return;
    }

    this.filteredZx5Config = this.zx5Config.filter(item => {
      const searchable = [
        item.ZX5_FILIAL,
        item.ZX5_TABELA,
        item.ZX5_CHAVE,
        item.ZX5_DESCRI,
        item.ZX5_TRUFAL,
        item.ZX5_DECHAR,
        item.ZX5_TECHAR,
        item.ZX5_MEMO,
      ]
        .join(' ')
        .toUpperCase();

      return searchable.includes(searchValue);
    });
  }

  private decorateZx5Item(item: Zx5Config): Zx5Config {
    return {
      ...item,
      rowActions: ['edit', 'delete'],
    };
  }

  private readStoredCredentials(): { user: string; password: string; apiUrl: string } | null {
    const storage = globalThis.localStorage;
    if (!storage) {
      return null;
    }

    const rawValue = storage.getItem(this.credentialsStorageKey);
    if (!rawValue) {
      return null;
    }

    try {
      const parsed = JSON.parse(rawValue) as Partial<{ user: string; password: string; apiUrl: string }>;
      const user = (parsed.user || '').trim();
      const password = parsed.password || '';
      const apiUrl = (parsed.apiUrl || '').trim();

      if (!user || !password || !apiUrl) {
        return null;
      }

      return { user, password, apiUrl };
    } catch {
      return null;
    }
  }

  private storeCredentials(credentials: { user: string; password: string; apiUrl: string }): void {
    const storage = globalThis.localStorage;
    if (!storage) {
      return;
    }

    storage.setItem(this.credentialsStorageKey, JSON.stringify(credentials));
  }

  private readZx5Form(): Zx5Config {
    return {
      ZX5_FILIAL: this.zx5Form.value.ZX5_FILIAL ?? '',
      ZX5_TABELA: this.zx5Form.value.ZX5_TABELA ?? '',
      ZX5_CHAVE: this.zx5Form.value.ZX5_CHAVE ?? '',
      ZX5_DESCRI: this.zx5Form.value.ZX5_DESCRI ?? '',
      ZX5_TRUFAL: this.toTrufalChar(this.zx5Form.value.ZX5_TRUFAL),
      ZX5_DECHAR: this.zx5Form.value.ZX5_DECHAR ?? '',
      ZX5_TECHAR: this.zx5Form.value.ZX5_TECHAR ?? '',
      ZX5_DENUME: this.zx5Form.value.ZX5_DENUME ?? null,
      ZX5_TENUME: this.zx5Form.value.ZX5_TENUME ?? null,
      ZX5_DEDATA: this.zx5Form.value.ZX5_DEDATA ?? '',
      ZX5_TEDATA: this.zx5Form.value.ZX5_TEDATA ?? '',
      ZX5_MEMO: this.zx5Form.value.ZX5_MEMO ?? '',
    };
  }

  private normalizeZx5(form: Zx5Config): Zx5Config {
    return {
      ZX5_FILIAL: form.ZX5_FILIAL.trim().toUpperCase().slice(0, 2),
      ZX5_TABELA: form.ZX5_TABELA.trim().toUpperCase().slice(0, 3),
      ZX5_CHAVE: form.ZX5_CHAVE.trim().toUpperCase().slice(0, 6),
      ZX5_DESCRI: form.ZX5_DESCRI.trim().slice(0, 150),
      ZX5_TRUFAL: this.toTrufalChar(form.ZX5_TRUFAL),
      ZX5_DECHAR: form.ZX5_DECHAR.trim().slice(0, 25),
      ZX5_TECHAR: form.ZX5_TECHAR.trim().slice(0, 20),
      ZX5_DENUME: form.ZX5_DENUME,
      ZX5_TENUME: form.ZX5_TENUME,
      ZX5_DEDATA: (form.ZX5_DEDATA || '').toString(),
      ZX5_TEDATA: (form.ZX5_TEDATA || '').toString(),
      ZX5_MEMO: form.ZX5_MEMO.trim(),
    };
  }
}
