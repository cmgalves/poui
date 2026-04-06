import { Component, inject, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { PoPageModule, PoTableModule, PoTableColumn, PoPageAction, PoTableAction, PoNotificationService } from '@po-ui/ng-components';
import { AppFile, FileService } from '../file';

@Component({
  selector: 'app-file-list',
  standalone: true,
  imports: [CommonModule, PoPageModule, PoTableModule],
  templateUrl: './file-list.html',
  styleUrl: './file-list.css',
})
export class FileList implements OnInit {
  private fileService = inject(FileService);
  private router = inject(Router);
  private poNotification = inject(PoNotificationService);

  items: AppFile[] = [];

  readonly pageActions: Array<PoPageAction> = [
    { label: 'Novo Arquivo', action: this.onNewFile.bind(this) }
  ];

  readonly tableActions: Array<PoTableAction> = [
    { action: this.onEditFile.bind(this), label: 'Editar' },
    { action: this.onDeleteFile.bind(this), label: 'Excluir', type: 'danger' }
  ];

  readonly columns: Array<PoTableColumn> = [
    { property: 'filial', label: 'Filial' },
    { property: 'codigo', label: 'Código' },
    { property: 'nome', label: 'Nome Arquivo' },
    { property: 'modulo', label: 'Módulo' },
    { property: 'tipos', label: 'Tipo' },
    { property: 'empres', label: 'Cód. Empresa' },
    { property: 'nomeem', label: 'Nome Empresa' },
    { property: 'categ', label: 'Categoria' },
    { property: 'usuari', label: 'Cód. Usuário' },
    { property: 'dtini', label: 'Data Inicial', type: 'date' },
    { property: 'dtfim', label: 'Data Final', type: 'date' }
  ];

  ngOnInit() {
    this.loadData();
  }

  loadData() {
    this.items = this.fileService.getFiles();
  }

  onNewFile() {
    this.router.navigate(['/files/new']);
  }

  onEditFile(item: AppFile) {
    if (!item.id) {
      this.poNotification.warning('Nao foi possivel localizar o identificador do arquivo para alteracao.');
      return;
    }

    this.router.navigate(['/files/edit', item.id]);
  }

  onDeleteFile(item: AppFile) {
    if (!item.id) {
      this.poNotification.warning('Nao foi possivel localizar o identificador do arquivo para exclusao.');
      return;
    }

    const confirmed = window.confirm(`Confirma a exclusao do arquivo ${item.codigo} - ${item.nome}?`);
    if (!confirmed) {
      return;
    }

    const deleted = this.fileService.deleteFile(item.id);
    if (!deleted) {
      this.poNotification.error('Arquivo nao encontrado para exclusao.');
      return;
    }

    this.loadData();
    this.poNotification.success('Arquivo excluido com sucesso!');
  }
}
