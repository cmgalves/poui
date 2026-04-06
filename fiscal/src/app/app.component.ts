import { CommonModule } from '@angular/common';
import { HttpClientModule } from '@angular/common/http';
import { Component } from '@angular/core';
import { RouterOutlet } from '@angular/router';

import {
  PoMenuItem,
  PoModule,
  PoNotificationService,
} from '@po-ui/ng-components';
import { ProAppConfigService, ProThreadInfoService, ProUserInfo, ProtheusLibCoreModule } from '@totvs/protheus-lib-core';

declare var totvstec:any;

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [
    CommonModule,
    RouterOutlet,
    PoModule,
    HttpClientModule,
    ProtheusLibCoreModule
  ],
  templateUrl: './app.component.html',
  styleUrls: ['./app.component.css'],
})
export class AppComponent {

   items_usuarios: Array<any> = [];
    cUsuario:  string | undefined = ''
    
  readonly menus: Array<PoMenuItem> = [
    { label: 'Home', link: 'inicio/', shortLabel: 'inicio', icon: 'po-icon po-icon-home' },
    { label: 'Gestão de Funcionarios', icon: 'po-icon po-icon-info' ,
        subItems: [
            { label: 'Cadastro dos Funcionarios', link: 'funcionario/' },
          ]
    },
    { label: 'Gestão Contábil / Fiscal', shortLabel: 'inicio', icon: 'po-icon po-icon-handshake' ,
        subItems: [
            { label: 'Lançamentos', link: '/prolabore/'},
          ]
    },
    { label: 'Sair', link: '/', shortLabel: 'Sair', icon: 'po-icon-exit', action: this.closeApp.bind(this)  }
  ];

  
  constructor(private proAppConfigService: ProAppConfigService,
    private proThreadInfoService: ProThreadInfoService,
    private poNotification: PoNotificationService
  ) {
    if (!this.proAppConfigService.insideProtheus()) {
      this.proAppConfigService.loadAppConfig();
    }
  }

  ngOnInit() {
    this.getUserInfo();
  }



  private closeApp() {
    if (this.proAppConfigService.insideProtheus()) {
      this.proAppConfigService.callAppClose();
    } else {
      alert('O App não está sendo executado dentro do Protheus.');
    }
  }

  getUserInfo(): void {
    this.proThreadInfoService.getUserInfoThread().subscribe({
      next: (res: ProUserInfo) => {
        localStorage.setItem('cUsuario', 'res.userName');
        localStorage.setItem('CodUsuario', 'res.id');
        localStorage.setItem('Nome', 'res.displayName');
        this.cUsuario=res.displayName;
      },
      error: (error) => {
        // Trate os erros, se necessário
        this.poNotification.error('Ocorreu um erro ao obter as informações do usuário:'+error.message);
      }
    });
  }

}
