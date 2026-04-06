import { Component, inject, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, ActivatedRoute } from '@angular/router';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { PoPageModule, PoFieldModule, PoButtonModule, PoNotificationService, PoSelectOption, PoComboOption } from '@po-ui/ng-components';
import { AppFile, FileService } from '../file';
import { EmpresaService } from '../../empresas/empresa';

@Component({
  selector: 'app-file-form',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule, PoPageModule, PoFieldModule, PoButtonModule],
  templateUrl: './file-form.html',
  styleUrl: './file-form.css',
})
export class FileForm implements OnInit {
  private fb = inject(FormBuilder);
  private fileService = inject(FileService);
  private empresaService = inject(EmpresaService);
  private router = inject(Router);
  private route = inject(ActivatedRoute);
  private poNotification = inject(PoNotificationService);

  fileForm!: FormGroup;
  isEdit = false;
  title = 'Novo Arquivo';
  empresaOptions: Array<PoComboOption> = [];

  readonly moduloOptions: Array<PoSelectOption> = [
    { label: 'FIN - Financeiro', value: 'FIN' },
    { label: 'EST - Estoque', value: 'EST' },
    { label: 'FAT - Faturamento', value: 'FAT' },
    { label: 'CTB - Contabilidade', value: 'CTB' }
  ];

  readonly tipoOptions: Array<PoSelectOption> = [
    { label: 'Relatório', value: 'Relatório' },
    { label: 'Layout', value: 'Layout' },
    { label: 'Documento', value: 'Documento' },
    { label: 'Rotina', value: 'Rotina' }
  ];

  readonly categoriaOptions: Array<PoSelectOption> = [
    { label: '1 - Exportação', value: '1' },
    { label: '2 - Importação', value: '2' },
    { label: '3 - Interno', value: '3' }
  ];

  ngOnInit() {
    this.createForm();
    this.loadEmpresas();
    this.checkEditMode();
  }

  loadEmpresas() {
    this.empresaService.getEmpresas().subscribe({
      next: (empresas) => {
        this.empresaOptions = empresas.map(emp => ({
          label: `${emp.codemp} - ${emp.nomemp}`,
          value: emp.codemp
        }));
      },
      error: () => {
        this.poNotification.error('Erro ao carregar as empresas para o cadastro do arquivo.');
      }
    });
  }

  createForm() {
    this.fileForm = this.fb.group({
      id: [''],
      filial: ['', Validators.required],
      codigo: ['', Validators.required],
      nome: ['', Validators.required],
      modulo: ['', Validators.required],
      modnom: [''],
      tipos: ['', Validators.required],
      empres: ['', Validators.required],
      nomeem: [''],
      categ: ['', Validators.required],
      usuari: ['', Validators.required],
      nomusu: [''],
      dtini: ['', Validators.required],
      dtfim: [''],
      obs: ['']
    });
  }

  onEmpresaChange(codemp: string) {
    if (this.fileForm && codemp) {
      // Find the selected option's label to extract the name
      const opt = this.empresaOptions.find(e => e.value === codemp);
      if (opt && opt.label) {
        // Label is "codigo - nome", split and take the second part
        const nameMatch = opt.label.split(' - ')[1];
        if (nameMatch) {
          this.fileForm.patchValue({ nomeem: nameMatch });
        }
      }
    }
  }

  onModuloChange(moduloVal: string) {
    const opt = this.moduloOptions.find(m => m.value === moduloVal);
    if (opt) {
      // Pega apenas a descrição após o hífen
      const desc = opt.label.split('-')[1]?.trim() || '';
      this.fileForm.patchValue({ modnom: desc });
    }
  }

  checkEditMode() {
    const id = this.route.snapshot.paramMap.get('id');
    if (id) {
      this.isEdit = true;
      this.title = 'Editar Arquivo';
      const fileContext = this.fileService.getFile(id);
      if (fileContext) {
        this.fileForm.patchValue(fileContext);
        this.onModuloChange(fileContext.modulo);
        this.onEmpresaChange(fileContext.empres);
      } else {
        this.poNotification.warning('Arquivo nao encontrado para alteracao.');
        this.router.navigate(['/files']);
      }
    }
  }

  save() {
    if (this.fileForm.valid) {
      try {
        this.fileService.saveFile(this.fileForm.getRawValue() as AppFile);
        this.poNotification.success(`Arquivo ${this.isEdit ? 'atualizado' : 'criado'} com sucesso!`);
        this.router.navigate(['/files']);
      } catch {
        this.poNotification.error('Erro ao salvar o arquivo. Atualize a listagem e tente novamente.');
      }
    } else {
      this.poNotification.warning('Preencha os campos obrigatórios corretamente.');
    }
  }

  cancel() {
    this.router.navigate(['/files']);
  }
}
