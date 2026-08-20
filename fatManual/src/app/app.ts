import { CommonModule } from '@angular/common';
import { ChangeDetectionStrategy, Component, inject, signal } from '@angular/core';
import { RouterOutlet } from '@angular/router';

import { PoMenuItem, PoMenuModule, PoToolbarModule } from '@po-ui/ng-components';
import { ProAppConfigService, ProSessionInfoService } from '@totvs/protheus-lib-core';

@Component({
  selector: 'app-root',
  imports: [CommonModule, RouterOutlet, PoToolbarModule, PoMenuModule],
  templateUrl: './app.html',
  styleUrls: ['./app.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class App {
  private readonly proAppConfigService = inject(ProAppConfigService);
  private readonly proSessionInfoService = inject(ProSessionInfoService);

  readonly userName = signal<string>('');
  readonly isMenuCollapsed = signal<boolean>(true);

  constructor() {
    if (!this.proAppConfigService.insideProtheus()) {
      this.proAppConfigService.loadAppConfig().then(() => {
        this.updateUserInfo();
      });
    } else {
      this.updateUserInfo();
    }
  }

  private updateUserInfo() {
    const user = this.proSessionInfoService.getUser();
    if (user && user.username) {
      this.userName.set(user.username);
    }
  }

  toggleMenu() {
    this.isMenuCollapsed.update(collapsed => !collapsed);
  }

  readonly menus: Array<PoMenuItem> = [
    { label: 'Dashboard', link: '/dashboard', shortLabel: 'Dashboard', icon: 'an an-chart-pie' },
    { label: 'Produtos', link: '/produto', shortLabel: 'Produtos', icon: 'an an-desktop-tower' },
    { label: 'Exit', link: '/', shortLabel: 'Sair', icon: 'an an-door-open', action: this.closeApp.bind(this) }
  ];

  private closeApp() {
    if (this.proAppConfigService.insideProtheus()) {
      this.proAppConfigService.callAppClose();
    } else {
      alert('O App não está sendo executado dentro do Protheus.');
    }
  }
}
