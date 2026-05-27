import { CommonModule } from '@angular/common';
import { Component, inject } from '@angular/core';

import { PoDialogService, PoMenuItem, PoMenuModule, PoNotificationService, PoPageAction, PoPageModule, PoToolbarAction, PoToolbarModule } from '@po-ui/ng-components';

@Component({
  selector: 'app-root',
  imports: [CommonModule, PoToolbarModule, PoMenuModule, PoPageModule],
  templateUrl: './app.html',
  styleUrls: ['./app.css'],
})
export class App {
  private poNotification = inject(PoNotificationService);
  private poDialog = inject(PoDialogService);

  readonly toolbarProfile = {
    title: 'Cláudio Alves',
    subtitle: 'claudio.alves@gmail.com',
    avatar: '../assets/img/avatar.png'
  };

  readonly toolbarProfileActions: Array<PoToolbarAction> = [
    {
      label: 'Configurações',
      icon: 'an an-user-circle-gear',
      action: this.onSettings.bind(this)
    },
    {
      label: 'Logout',
      icon: 'an an-x',
      action: this.exit.bind(this)
    }
  ];

  readonly menus: Array<PoMenuItem> = [
    { label: 'Home', action: this.onClick.bind(this) }
  ];

  readonly pageActions: PoPageAction[] = [
    { label: 'Salvar', icon: 'an-save', action: this.onClick.bind(this) },
    { label: 'Excluir', icon: 'an-trash', action: this.onClick.bind(this) },
    { label: 'Limpar', icon: 'an-eraser', action: this.onClick.bind(this) },
    { label: 'Filtrar', icon: 'an-funnel', action: this.onClick.bind(this) }
  ];

  private onClick() {
    this.poNotification.warning({ message: 'Clicked in menu item', duration: 3000 });
  }

  private onSettings() {
    this.poDialog.alert({
      title: 'Configurações',
      message: 'Acessando as configurações',
      ok: () => {
        this.poNotification.success({ message: 'Configurações', duration: 3000 });
      }
    });
  }



  private exit() {
    this.poDialog.confirm({
      title: 'Sair',
      message: 'Deseja realmente sair?',
      confirm: () => {
        this.poNotification.success({ message: 'Sair', duration: 3000 });
      }
    });
  }
}

