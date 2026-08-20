import { CommonModule } from '@angular/common';
import { Component, ChangeDetectionStrategy, inject, signal } from '@angular/core';
import { RouterModule, RouterOutlet } from '@angular/router';

import { PoMenuItem, PoMenuModule, PoToolbarModule, PoButtonModule, PoNotificationService } from '@po-ui/ng-components';
import { ProAppConfigService } from '@totvs/protheus-lib-core';

@Component({
  selector: 'app-root',
  imports: [CommonModule, RouterModule, RouterOutlet, PoToolbarModule, PoMenuModule, PoButtonModule],
  templateUrl: './app.html',
  styleUrls: ['./app.css'],
})
export class App {
  // Serviços do Protheus Core injetados
  private readonly proAppConfigService = inject(ProAppConfigService);
  private readonly poNotification = inject(PoNotificationService);

  // O menu inicia colapsado por padrão ao abrir (Requisito 1)
  readonly menuCollapsed = signal<boolean>(true);

  constructor() {
    if (this.proAppConfigService.insideProtheus()) {
      (window as any).proAppConfigService = this.proAppConfigService;
    } else {
      this.proAppConfigService.loadAppConfig();
    }
  }

  // Itens de menu mapeados com links e ícones Animalia
  readonly menus: Array<PoMenuItem> = [
    { 
      label: 'Home', 
      link: '/home', 
      icon: 'an an-house', 
      shortLabel: 'Home' 
    },
    {
      label: 'Tabelas Internas',
      link: '/tabelas-internas',
      icon: 'an an-table',
      shortLabel: 'Tabelas'
    },
    {
      label: 'Parâmetros',
      link: '/parametros',
      icon: 'an an-sliders-horizontal',
      shortLabel: 'Parâmetros'
    },
    {
      label: 'Usuários',
      link: '/usuarios',
      icon: 'an an-users',
      shortLabel: 'Usuários'
    },
    {
      label: 'Exit',
      link: '/',
      icon: 'an an-door-open',
      shortLabel: 'Sair',
      action: this.closeApp.bind(this)
    }
  ];

  toggleMenu() {
    this.menuCollapsed.update(collapsed => !collapsed);
  }

  /**
   * Encerra a sessão ou fecha o aplicativo de forma nativa na nuvem Protheus.
   */
  closeApp() {
    if (this.proAppConfigService.insideProtheus()) {
      this.proAppConfigService.callAppClose();
    } else {
      this.poNotification.information('O App não está sendo executado dentro do Protheus.')
    }
  }
}
