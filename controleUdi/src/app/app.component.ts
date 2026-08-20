import { Component } from '@angular/core';

import { PoMenuItem, PoNotificationService } from '@po-ui/ng-components';
import { ProAppConfigService } from '@totvs/protheus-lib-core';

@Component({
  selector: 'app-root',
  templateUrl: './app.component.html',
  styleUrls: ['./app.component.css']
})
export class AppComponent {
  menuCollapsed = true;

  constructor(
    private proAppConfigService: ProAppConfigService,
    private poNotification: PoNotificationService
  ) {
    if (!this.proAppConfigService.insideProtheus()) {
      this.proAppConfigService.loadAppConfig();
    }
  }

  readonly menus: Array<PoMenuItem> = [
    { label: 'Home', link: '/home', shortLabel: 'Home', icon: 'an an-house' },
    {
      label: 'Cadastros',
      icon: 'an an-folder',
      shortLabel: 'Cadastros',
      subItems: [
        { label: 'Item 1', shortLabel: 'Item 1', icon: 'an an-file-text', action: this.underDevelopment.bind(this) },
        { label: 'Item 2', shortLabel: 'Item 2', icon: 'an an-file-text', action: this.underDevelopment.bind(this) }
      ]
    },
    {
      label: 'Atualizações',
      icon: 'an an-arrows-clockwise',
      shortLabel: 'Atualizações',
      subItems: [
        { label: 'Produtos', link: '/produtos', icon: 'an an-shopping-cart', shortLabel: 'Produtos' },
        { label: 'Amarrações', link: '/amarracoes', icon: 'an an-link', shortLabel: 'Amarrações' },
        { label: 'Endereços', link: '/enderecos', icon: 'an an-map-pin', shortLabel: 'Endereços' },
        { label: 'Carta de Correção', link: '/cartas-correcao', icon: 'an an-file-text', shortLabel: 'Cartas' }
      ]
    },
    {
      label: 'Relatórios',
      icon: 'an an-chart-pie',
      shortLabel: 'Relatórios',
      subItems: [
        { label: 'Relat 1', shortLabel: 'Relat 1', icon: 'an an-chart-line', action: this.underDevelopment.bind(this) },
        { label: 'Relat 2', shortLabel: 'Relat 2', icon: 'an an-chart-bar', action: this.underDevelopment.bind(this) }
      ]
    },
    { label: 'Exit', link: '/', shortLabel: 'Sair', icon: 'an an-door-open', action: this.closeApp.bind(this) }
  ];

  toggleMenu() {
    this.menuCollapsed = !this.menuCollapsed;
  }

  underDevelopment() {
    this.poNotification.information('Funcionalidade em desenvolvimento.');
  }

  private closeApp() {
    if (this.proAppConfigService.insideProtheus()) {
      this.proAppConfigService.callAppClose();
    } else {
      this.poNotification.warning('O App não está sendo executado dentro do Protheus.');
    }
  }
}
