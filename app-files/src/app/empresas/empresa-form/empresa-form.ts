import { Component, inject, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, ActivatedRoute } from '@angular/router';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { PoPageModule, PoFieldModule, PoButtonModule, PoNotificationService } from '@po-ui/ng-components';
import { AppEmpresa, EmpresaService } from '../empresa';

@Component({
    selector: 'app-empresa-form',
    standalone: true,
    imports: [CommonModule, ReactiveFormsModule, PoPageModule, PoFieldModule, PoButtonModule],
    templateUrl: './empresa-form.html',
    styleUrl: './empresa-form.css',
})
export class EmpresaForm implements OnInit {
    private fb = inject(FormBuilder);
    private empresaService = inject(EmpresaService);
    private router = inject(Router);
    private route = inject(ActivatedRoute);
    private poNotification = inject(PoNotificationService);

    empresaForm!: FormGroup;
    isEdit = false;
    title = 'Nova Empresa';

    ngOnInit() {
        this.createForm();
        this.checkEditMode();
    }

    createForm() {
        this.empresaForm = this.fb.group({
            id: [''],
            filial: [' '], // Espaço em branco comum no Protheus para compartilhado
            codemp: ['', Validators.required],
            nomemp: ['', Validators.required]
        });
    }

    checkEditMode() {
        const id = this.route.snapshot.paramMap.get('id');
        if (id) {
            this.isEdit = true;
            this.title = 'Editar Empresa';
            this.empresaService.getEmpresa(id).subscribe({
                next: (empresaContext) => {
                    if (empresaContext) {
                        this.empresaForm.patchValue(empresaContext);
                    }
                },
                error: (err) => {
                    this.poNotification.error('Erro ao buscar dados da empresa.');
                    console.error(err);
                }
            });
        }
    }

    save() {
        if (this.empresaForm.valid) {
            const formData = this.empresaForm.value as AppEmpresa;
            this.empresaService.saveEmpresa(formData).subscribe({
                next: (res) => {
                    this.poNotification.success(`Empresa ${this.isEdit ? 'atualizada' : 'criada'} com sucesso!`);
                    this.router.navigate(['/empresas']);
                },
                error: (err) => {
                    this.poNotification.error('Erro ao salvar os dados da empresa. Verifique se o código já existe.');
                    console.error(err);
                }
            });
        } else {
            this.poNotification.warning('Preencha os campos obrigatórios corretamente.');
        }
    }

    cancel() {
        this.router.navigate(['/empresas']);
    }
}
