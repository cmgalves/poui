import { Component } from '@angular/core';
import { FormBuilder, Validators } from '@angular/forms';
import { PoNotificationService, PoTableAction, PoTableColumn } from '@po-ui/ng-components';

interface EmpresaConfig {
  codigo: string;
  nomeEmpresa: string;
  grupo: string;
}

@Component({
  selector: 'app-config-empresas',
  templateUrl: './config-empresas.component.html',
  styleUrls: ['./config-empresas.component.css'],
  standalone: false,
})
export class ConfigEmpresasComponent {
  readonly empresaForm;
  empresasConfig: EmpresaConfig[] = [];

  readonly empresaColumns: PoTableColumn[] = [
    { property: 'codigo', label: 'Codigo', width: '15%' },
    { property: 'nomeEmpresa', label: 'Nome Empresa', width: '40%' },
    { property: 'grupo', label: 'Grupo', width: '45%' },
  ];

  readonly empresaActions: PoTableAction[] = [
    { label: 'Excluir', type: 'danger', action: (item: EmpresaConfig) => this.removeEmpresa(item) },
  ];

  constructor(
    private readonly formBuilder: FormBuilder,
    private readonly notification: PoNotificationService,
  ) {
    this.empresaForm = this.formBuilder.group({
      codigo: ['', [Validators.required, Validators.maxLength(2)]],
      nomeEmpresa: ['', [Validators.required, Validators.maxLength(25)]],
      grupo: ['', [Validators.required, Validators.maxLength(25)]],
    });
  }

  saveEmpresa(): void {
    const empresa = this.normalizeEmpresa({
      codigo: this.empresaForm.value.codigo ?? '',
      nomeEmpresa: this.empresaForm.value.nomeEmpresa ?? '',
      grupo: this.empresaForm.value.grupo ?? '',
    });

    if (!empresa.codigo || !empresa.nomeEmpresa || !empresa.grupo) {
      this.notification.warning('Preencha todos os campos do cadastro de empresas.');
      return;
    }

    if (this.empresasConfig.some(item => item.codigo === empresa.codigo)) {
      this.notification.warning(`Empresa com codigo ${empresa.codigo} ja cadastrada.`);
      return;
    }

    this.empresasConfig = [...this.empresasConfig, empresa];
    this.clearEmpresaForm();
    this.notification.success('Empresa cadastrada com sucesso.');
  }

  clearEmpresaForm(): void {
    this.empresaForm.reset({ codigo: '', nomeEmpresa: '', grupo: '' });
  }

  private removeEmpresa(item: EmpresaConfig): void {
    this.empresasConfig = this.empresasConfig.filter(row => row.codigo !== item.codigo);
    this.notification.success(`Empresa ${item.codigo} excluida.`);
  }

  private normalizeEmpresa(form: EmpresaConfig): EmpresaConfig {
    return {
      codigo: form.codigo.trim().toUpperCase().slice(0, 2),
      nomeEmpresa: form.nomeEmpresa.trim().slice(0, 25),
      grupo: form.grupo.trim().slice(0, 25),
    };
  }
}
