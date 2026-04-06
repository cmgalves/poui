import { Component, inject, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { PoPageModule, PoTableModule, PoTableColumn, PoPageAction, PoTableAction } from '@po-ui/ng-components';
import { AppEmpresa, EmpresaService } from '../empresa';

@Component({
    selector: 'app-empresa-list',
    standalone: true,
    imports: [CommonModule, PoPageModule, PoTableModule],
    templateUrl: './empresa-list.html',
    styleUrl: './empresa-list.css',
})
export class EmpresaList implements OnInit {
    private empresaService = inject(EmpresaService);
    private router = inject(Router);

    items: AppEmpresa[] = [];

    readonly pageActions: Array<PoPageAction> = [
        { label: 'Nova Empresa', action: this.onNewEmpresa.bind(this) }
    ];

    readonly tableActions: Array<PoTableAction> = [
        { action: this.onEditEmpresa.bind(this), label: 'Editar' },
        { action: this.onDeleteEmpresa.bind(this), label: 'Excluir', type: 'danger' }
    ];

    readonly columns: Array<PoTableColumn> = [
        { property: 'codemp', label: 'Cód. Empresa' },
        { property: 'nomemp', label: 'Nome Empresa' }
    ];

    ngOnInit() {
        this.loadData();
    }

    loadData() {
        this.empresaService.getEmpresas().subscribe({
            next: (data) => {
                this.items = data;
            },
            error: (err) => {
                console.error('Erro ao buscar empresas:', err);
                // Notification service could be injected here if needed
            }
        });
    }

    onNewEmpresa() {
        this.router.navigate(['/empresas/new']);
    }

    onEditEmpresa(item: AppEmpresa) {
        this.router.navigate(['/empresas/edit', item.codemp || item.id]); // Utilizando codemp para GET na API
    }

    onDeleteEmpresa(item: AppEmpresa) {
        const idToDelete = item.codemp || item.id;
        if (idToDelete) {
            this.empresaService.deleteEmpresa(idToDelete).subscribe({
                next: () => {
                    this.loadData();
                },
                error: (err) => {
                    console.error('Erro ao excluir empresa:', err);
                }
            });
        }
    }
}
