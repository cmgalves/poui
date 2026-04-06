import { Component } from '@angular/core';
import { FormBuilder, Validators } from '@angular/forms';
import { PoNotificationService, PoTableAction, PoTableColumn } from '@po-ui/ng-components';

interface TipoConfig {
  codigo: string;
  tipoFunc: string;
}

@Component({
  selector: 'app-config-tipos',
  templateUrl: './config-tipos.component.html',
  styleUrls: ['./config-tipos.component.css'],
  standalone: false,
})
export class ConfigTiposComponent {
  readonly tipoForm;
  tiposConfig: TipoConfig[] = [];

  readonly tipoColumns: PoTableColumn[] = [
    { property: 'codigo', label: 'Codigo', width: '15%' },
    { property: 'tipoFunc', label: 'Tipo Funcao', width: '85%' },
  ];

  readonly tipoActions: PoTableAction[] = [
    { label: 'Excluir', type: 'danger', action: (item: TipoConfig) => this.removeTipo(item) },
  ];

  constructor(
    private readonly formBuilder: FormBuilder,
    private readonly notification: PoNotificationService,
  ) {
    this.tipoForm = this.formBuilder.group({
      codigo: ['', [Validators.required, Validators.maxLength(1)]],
      tipoFunc: ['', [Validators.required, Validators.maxLength(15)]],
    });
  }

  saveTipo(): void {
    const tipo = this.normalizeTipo({
      codigo: this.tipoForm.value.codigo ?? '',
      tipoFunc: this.tipoForm.value.tipoFunc ?? '',
    });

    if (!tipo.codigo || !tipo.tipoFunc) {
      this.notification.warning('Preencha todos os campos do cadastro de tipos.');
      return;
    }

    if (this.tiposConfig.some(item => item.codigo === tipo.codigo)) {
      this.notification.warning(`Tipo com codigo ${tipo.codigo} ja cadastrado.`);
      return;
    }

    this.tiposConfig = [...this.tiposConfig, tipo];
    this.clearTipoForm();
    this.notification.success('Tipo cadastrado com sucesso.');
  }

  clearTipoForm(): void {
    this.tipoForm.reset({ codigo: '', tipoFunc: '' });
  }

  private removeTipo(item: TipoConfig): void {
    this.tiposConfig = this.tiposConfig.filter(row => row.codigo !== item.codigo);
    this.notification.success(`Tipo ${item.codigo} excluido.`);
  }

  private normalizeTipo(form: TipoConfig): TipoConfig {
    return {
      codigo: form.codigo.trim().toUpperCase().slice(0, 1),
      tipoFunc: form.tipoFunc.trim().slice(0, 15),
    };
  }
}
