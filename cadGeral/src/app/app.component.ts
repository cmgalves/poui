import { Component } from '@angular/core';

import { PoMenuItem } from '@po-ui/ng-components';
import { ProAppConfigService } from '@totvs/protheus-lib-core';

@Component({
  selector: 'app-root',
  templateUrl: './app.component.html',
  styleUrls: ['./app.component.css']
})
export class AppComponent {

  constructor(private proAppConfigService: ProAppConfigService) {
    if (!this.proAppConfigService.insideProtheus()) {
      this.proAppConfigService.loadAppConfig();
    }
  }

  readonly menus: Array<PoMenuItem> = [
    { label: 'Dashboard', link: '/dashboard', shortLabel: 'Dashboard', icon: 'po-icon-home' },
    { label: 'Fornecedores', link: '/fornecedor', shortLabel: 'Fornec', icon: 'po-icon-users' },
    { label: 'Incluir', link: '/fornecedorform', shortLabel: 'Incluir', icon: 'po-icon-user' },
    { label: 'Tab. Genéricas', link: '/zx5', shortLabel: 'ZX5', icon: 'po-icon-table' },
    { label: 'Exit', link: '/', shortLabel: 'Sair', icon: 'po-icon-exit', action: this.closeApp.bind(this) }

  ];

  private onClick() {
    alert('Clicked in menu item')
  }
  private closeApp() {
    if (this.proAppConfigService.insideProtheus()) {
      this.proAppConfigService.callAppClose();
    } else {
      alert('O App não está sendo executado dentro do Protheus.');
    }
  }


}
