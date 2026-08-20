import { CommonModule } from '@angular/common';
import { Component, inject, OnInit, signal } from '@angular/core';
import { RouterOutlet } from '@angular/router';

import { PoMenuItem, PoMenuModule, PoToolbarModule, PoNotificationService, PoButtonModule } from '@po-ui/ng-components';
import { ProAppConfigService, ProThreadInfoService, ProUserInfo } from '@totvs/protheus-lib-core';

@Component({
  selector: 'app-root',
  imports: [CommonModule, PoToolbarModule, PoMenuModule, PoButtonModule, RouterOutlet],
  templateUrl: './app.html',
  styleUrls: ['./app.css'],
})
export class App implements OnInit {
  readonly menuCollapsed = signal<boolean>(true);

  toggleMenu() {
    this.menuCollapsed.update(val => !val);
  }

  showInDevelopment(itemLabel: string) {
    this.poNotification.information(`A opção "${itemLabel}" está em desenvolvimento.`);
  }
  private readonly proAppConfigService = inject(ProAppConfigService);
  private readonly proThreadInfoService = inject(ProThreadInfoService);
  private readonly poNotification = inject(PoNotificationService);

  cUsuario: string | undefined = '';

  constructor() {
    try {
      if (!this.proAppConfigService.insideProtheus()) {
        this.proAppConfigService.loadAppConfig();
      }
    } catch (err) {
      console.error('Erro ao carregar ProAppConfig no app.ts:', err);
    }
  }

  ngOnInit() {
  }

  

  readonly menus: Array<PoMenuItem> = [
    { label: 'Home', link: '/home', icon: 'an an-house', shortLabel: 'Home' },
    {
      label: 'Cadastros',
      icon: 'an an-folder',
      shortLabel: 'Cadastros',
      subItems: [
        { label: 'Fornecedores', link: '/fornecedores', icon: 'an an-building-office', shortLabel: 'Fornec.' },
        { label: 'Grupo de Fornecedores', link: '/grupo-fornecedores', icon: 'an an-buildings', shortLabel: 'Grupos' },
        { label: 'Regra Cálculo', link: '/calculation-rules', icon: 'an an-calculator', shortLabel: 'Regras' },
        { label: 'Regra Produto X Cliente', link: '/product-rules', icon: 'an an-barcode', shortLabel: 'Reg. Prod' }
      ]
    },
    {
      label: 'Motor Cálculo CMV OL',
      icon: 'an an-calculator',
      shortLabel: 'Cálculo',
      subItems: [
        { label: 'Motor 1', action: () => this.showInDevelopment('Motor 1'), icon: 'an an-gear', shortLabel: 'Motor 1' },
        { label: 'Motor 2', action: () => this.showInDevelopment('Motor 2'), icon: 'an an-gear', shortLabel: 'Motor 2' }
      ]
    },
    {
      label: 'Relatórios',
      icon: 'an an-chart-pie',
      shortLabel: 'Relatórios',
      subItems: [
        { label: 'Relatório 01', action: () => this.showInDevelopment('Relatório 01'), icon: 'an an-chart-line', shortLabel: 'Rel. 01' },
        { label: 'Relatório 02', action: () => this.showInDevelopment('Relatório 02'), icon: 'an an-chart-bar', shortLabel: 'Rel. 02' },
        { label: 'Relatório 03', action: () => this.showInDevelopment('Relatório 03'), icon: 'an an-chart-donut', shortLabel: 'Rel. 03' }
      ]
    },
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
