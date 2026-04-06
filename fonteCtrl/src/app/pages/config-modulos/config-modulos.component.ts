import { Component } from '@angular/core';
import { FormBuilder, Validators } from '@angular/forms';
import { PoNotificationService, PoTableAction, PoTableColumn } from '@po-ui/ng-components';

interface ModuloConfig {
  codigo: string;
  modulo: string;
  descricao: string;
}

@Component({
  selector: 'app-config-modulos',
  templateUrl: './config-modulos.component.html',
  styleUrls: ['./config-modulos.component.css'],
  standalone: false,
})
export class ConfigModulosComponent {
  readonly moduloForm;
  modulosConfig: ModuloConfig[] = [];

  readonly moduloColumns: PoTableColumn[] = [
    { property: 'codigo', label: 'Codigo', width: '15%' },
    { property: 'modulo', label: 'Modulo', width: '25%' },
    { property: 'descricao', label: 'Descricao', width: '60%' },
  ];

  readonly moduloActions: PoTableAction[] = [
    { label: 'Excluir', type: 'danger', action: (item: ModuloConfig) => this.removeModulo(item) },
  ];

  constructor(
    private readonly formBuilder: FormBuilder,
    private readonly notification: PoNotificationService,
  ) {
    this.moduloForm = this.formBuilder.group({
      codigo: ['', [Validators.required, Validators.maxLength(3)]],
      modulo: ['', [Validators.required, Validators.maxLength(7)]],
      descricao: ['', [Validators.required, Validators.maxLength(50)]],
    });
  }

  saveModulo(): void {
    const modulo = this.normalizeModulo({
      codigo: this.moduloForm.value.codigo ?? '',
      modulo: this.moduloForm.value.modulo ?? '',
      descricao: this.moduloForm.value.descricao ?? '',
    });

    if (!modulo.codigo || !modulo.modulo || !modulo.descricao) {
      this.notification.warning('Preencha todos os campos do cadastro de modulos.');
      return;
    }

    if (this.modulosConfig.some(item => item.codigo === modulo.codigo)) {
      this.notification.warning(`Modulo com codigo ${modulo.codigo} ja cadastrado.`);
      return;
    }

    this.modulosConfig = [...this.modulosConfig, modulo];
    this.clearModuloForm();
    this.notification.success('Modulo cadastrado com sucesso.');
  }

  clearModuloForm(): void {
    this.moduloForm.reset({ codigo: '', modulo: '', descricao: '' });
  }

  private removeModulo(item: ModuloConfig): void {
    this.modulosConfig = this.modulosConfig.filter(row => row.codigo !== item.codigo);
    this.notification.success(`Modulo ${item.codigo} excluido.`);
  }

  private normalizeModulo(form: ModuloConfig): ModuloConfig {
    return {
      codigo: form.codigo.trim().toUpperCase().slice(0, 3),
      modulo: form.modulo.trim().slice(0, 7),
      descricao: form.descricao.trim().slice(0, 50),
    };
  }
}
