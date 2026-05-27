import { CommonModule } from '@angular/common';
import { Component, inject, OnInit } from '@angular/core';
import { RouterOutlet } from '@angular/router';

import { PoMenuItem, PoMenuModule, PoToolbarModule, PoNotificationService } from '@po-ui/ng-components';
import { ProAppConfigService, ProThreadInfoService, ProUserInfo } from '@totvs/protheus-lib-core';

@Component({
  selector: 'app-root',
  imports: [CommonModule, PoToolbarModule, PoMenuModule, RouterOutlet],
  templateUrl: './app.html',
  styleUrls: ['./app.css'],
})
export class App implements OnInit {
  private readonly proAppConfigService = inject(ProAppConfigService);
  private readonly proThreadInfoService = inject(ProThreadInfoService);
  private readonly poNotification = inject(PoNotificationService);

  cUsuario: string | undefined = '';

  constructor() {
    if (!this.proAppConfigService.insideProtheus()) {
      this.proAppConfigService.loadAppConfig();
    }
  }

  ngOnInit() {
    this.getUserInfo();
  }

  getUserInfo(): void {
    // Tenta obter o usuário de forma local e instantânea a partir do sessionStorage (ProUser)
    const sessionUserStr = sessionStorage.getItem('ProUser');
    if (sessionUserStr) {
      try {
        const sessionUser = JSON.parse(sessionUserStr);
        if (sessionUser && sessionUser.displayName) {
          localStorage.setItem('cUsuario', sessionUser.userName || '');
          localStorage.setItem('CodUsuario', sessionUser.id || '');
          localStorage.setItem('Nome', sessionUser.displayName || '');
          this.cUsuario = sessionUser.displayName;
          return; // Dados carregados localmente com sucesso!
        }
      } catch (e) {
        console.error('Falha ao parsear ProUser do sessionStorage:', e);
      }
    }

    // Fallback: assina o serviço da thread do Protheus caso não encontre no sessionStorage
    this.proThreadInfoService.getUserInfoThread().subscribe({
      next: (res: ProUserInfo) => {
        localStorage.setItem('cUsuario', res.userName || '');
        localStorage.setItem('CodUsuario', res.id || '');
        localStorage.setItem('Nome', res.displayName || '');
        this.cUsuario = res.displayName;
      },
      error: (error) => {
        this.poNotification.error('Ocorreu um erro ao obter as informações do usuário: ' + error.message);
      }
    });
  }

  readonly menus: Array<PoMenuItem> = [
    { label: 'Dashboard', link: '/dashboard', icon: 'an an-calendar-gear' },
    { label: 'Fornecedores', link: '/fornecedores', icon: 'an an-building-office' },
    { label: 'Grupo de Fornecedores', link: '/grupo-fornecedores', icon: 'an an-buildings' },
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
