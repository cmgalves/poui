import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { PoPageModule, PoBreadcrumb, PoNotificationService } from '@po-ui/ng-components';
import { apiUrl as baseApiUrl, xcInstance as baseApi } from '../b_config/configGeral';
import { ProAppConfigService } from '@totvs/protheus-lib-core';
import { CurrentUserService } from '../a_services/current-user.service';

@Component({
  selector: 'app-home',
  imports: [CommonModule, RouterLink, PoPageModule],
  templateUrl: './home.html',
  styleUrls: ['./home.css'],
})
export class HomeComponent implements OnInit {
  private readonly poNotification = inject(PoNotificationService);
  private readonly apiUrl = baseApiUrl;
  private readonly xcInstance = baseApi;
  private readonly proAppConfigService = inject(ProAppConfigService);

  // Injeta o serviço do usuário logado e expõe o sinal para a view
  readonly currentUser = inject(CurrentUserService).user;

  constructor() {
    if (this.proAppConfigService.insideProtheus()) {
      this.proAppConfigService.loadAppConfig();
    }
  }

  ngOnInit() {
    const user = this.currentUser();
    console.log('Dados do usuário atual carregados:', user);
  }

  readonly navigationCards = [
    {
      title: 'Tabelas Internas',
      description: 'Audite e pesquise os registros das tabelas internas (tabela SX5) carregados diretamente dos servidores Protheus Cloud',
      icon: 'an an-table',
      link: '/tabelas-internas',
      color: 'blue',
    },
    {
      title: 'Parâmetros',
      description: 'Gerencie os parâmetros globais e configurações do sistema de forma rápida e segura',
      icon: 'an an-sliders-horizontal',
      link: '/parametros',
      color: 'green',
    },
    {
      title: 'Usuários',
      description: 'Controle de acessos, permissões e cadastro de usuários no ecossistema',
      icon: 'an an-users',
      link: '/usuarios',
      color: 'purple',
    },
  ];
}



