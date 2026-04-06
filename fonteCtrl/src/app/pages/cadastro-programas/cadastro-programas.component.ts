import { Component, EventEmitter, Output } from '@angular/core';
import { FormBuilder, Validators } from '@angular/forms';
import { PoNotificationService, PoSelectOption, PoTableAction, PoTableColumn } from '@po-ui/ng-components';

interface ProgramaPrw {
  codigo: string;
  descricao: string;
  tipo: string;
  modulo: string;
  observacoes: string;
}

@Component({
  selector: 'app-cadastro-programas',
  templateUrl: './cadastro-programas.component.html',
  styleUrls: ['./cadastro-programas.component.css'],
  standalone: false,
})
export class CadastroProgramasComponent {
  @Output() totalChange = new EventEmitter<number>();

  readonly programaForm;
  programas: ProgramaPrw[] = [];
  editIndex: number | null = null;

  readonly tipos: PoSelectOption[] = [
    { label: 'Rotina', value: 'Rotina' },
    { label: 'Ponto de Entrada', value: 'Ponto de Entrada' },
    { label: 'Relatorio', value: 'Relatorio' },
    { label: 'Integracao', value: 'Integracao' },
  ];

  readonly modulos: PoSelectOption[] = [
    { label: 'ACD', value: 'ACD' },
    { label: 'COM', value: 'COM' },
    { label: 'EST', value: 'EST' },
    { label: 'FAT', value: 'FAT' },
    { label: 'FIN', value: 'FIN' },
    { label: 'PCP', value: 'PCP' },
    { label: 'Outro', value: 'Outro' },
  ];

  readonly columns: PoTableColumn[] = [
    { property: 'codigo', label: 'Codigo', width: '12%' },
    { property: 'descricao', label: 'Descricao', width: '24%' },
    { property: 'tipo', label: 'Tipo', width: '18%' },
    { property: 'modulo', label: 'Modulo', width: '10%' },
    { property: 'observacoes', label: 'Observacoes', width: '36%' },
  ];

  readonly tableActions: PoTableAction[] = [
    { label: 'Editar', action: (item: ProgramaPrw) => this.edit(item) },
    { label: 'Excluir', type: 'danger', action: (item: ProgramaPrw) => this.remove(item) },
  ];

  constructor(
    private readonly formBuilder: FormBuilder,
    private readonly notification: PoNotificationService,
  ) {
    this.programaForm = this.formBuilder.group({
      codigo: ['', Validators.required],
      descricao: ['', Validators.required],
      tipo: ['', Validators.required],
      modulo: ['', Validators.required],
      observacoes: [''],
    });
  }

  save(): void {
    const form = this.normalize(this.readForm());

    if (!form.codigo || !form.descricao || !form.tipo || !form.modulo) {
      this.notification.warning('Preencha os campos obrigatorios: codigo, descricao, tipo e modulo.');
      return;
    }

    const duplicateIndex = this.programas.findIndex(
      item => item.codigo.toUpperCase() === form.codigo.toUpperCase(),
    );

    if (duplicateIndex !== -1 && duplicateIndex !== this.editIndex) {
      this.notification.warning(`Ja existe um programa com o codigo ${form.codigo}.`);
      return;
    }

    if (this.editIndex !== null) {
      this.programas = this.programas.map((item, index) => (index === this.editIndex ? form : item));
      this.notification.success('Cadastro atualizado com sucesso.');
    } else {
      this.programas = [...this.programas, form];
      this.notification.success('Programa incluido com sucesso.');
    }

    this.emitTotal();
    this.clearForm();
  }

  clearForm(): void {
    this.programaForm.reset({ codigo: '', descricao: '', tipo: '', modulo: '', observacoes: '' });
    this.editIndex = null;
  }

  private edit(item: ProgramaPrw): void {
    const index = this.programas.findIndex(row => row.codigo === item.codigo);
    if (index < 0) {
      return;
    }

    this.programaForm.patchValue({ ...this.programas[index] });
    this.editIndex = index;
  }

  private remove(item: ProgramaPrw): void {
    this.programas = this.programas.filter(row => row.codigo !== item.codigo);

    if ((this.programaForm.value.codigo ?? '') === item.codigo) {
      this.clearForm();
    }

    this.emitTotal();
    this.notification.success(`Programa ${item.codigo} excluido.`);
  }

  private emitTotal(): void {
    this.totalChange.emit(this.programas.length);
  }

  private readForm(): ProgramaPrw {
    return {
      codigo: this.programaForm.value.codigo ?? '',
      descricao: this.programaForm.value.descricao ?? '',
      tipo: this.programaForm.value.tipo ?? '',
      modulo: this.programaForm.value.modulo ?? '',
      observacoes: this.programaForm.value.observacoes ?? '',
    };
  }

  private normalize(form: ProgramaPrw): ProgramaPrw {
    return {
      codigo: form.codigo.trim(),
      descricao: form.descricao.trim(),
      tipo: form.tipo,
      modulo: form.modulo,
      observacoes: form.observacoes.trim(),
    };
  }
}
