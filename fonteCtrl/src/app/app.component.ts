import { Component } from '@angular/core';
import { PoMenuItem, PoNotificationService } from '@po-ui/ng-components';

@Component({
  selector: 'app-root',
  templateUrl: './app.component.html',
  styleUrls: ['./app.component.css'],
  standalone: false,
})
export class AppComponent {
  currentSection = 'Dashboard';
  totalProgramas = 0;

  readonly menus: PoMenuItem[] = [
    {
      label: 'Dashboard',
      action: () => this.changeSection('Dashboard'),
    },
    {
      label: 'Cadastro',
      action: () => this.changeSection('Cadastro'),
    },
    {
      label: 'Configuracoes',
      subItems: [
        { label: 'Tabelas', action: () => this.changeSection('ConfigTabelas') },
        { label: 'Modulos', action: () => this.changeSection('ConfigModulos') },
        { label: 'Empresas', action: () => this.changeSection('ConfigEmpresas') },
        { label: 'Tipos', action: () => this.changeSection('ConfigTipos') },
      ],
    },
    {
      id: 'menu-logout',
      label: 'Sair',
      icon: 'po-icon-exit',
      shortLabel: 'Sair',
      action: () => this.logout(),
    },
  ];

  get toolbarTitle(): string {
    return `Central de Controle de Recursos Protheus - ${this.getSectionLabel()}`;
  }

  constructor(private readonly notification: PoNotificationService) {}

  onTotalProgramasChange(total: number): void {
    this.totalProgramas = total;
  }

  logout(): void {
    localStorage.removeItem('auth_token');
    localStorage.removeItem('protheus_access');
    sessionStorage.removeItem('auth_token');
    sessionStorage.removeItem('protheus_access');

    this.notification.success('Sessao encerrada.');
    this.currentSection = 'Dashboard';
  }

  private changeSection(section: string): void {
    this.currentSection = section;
  }

  private getSectionLabel(): string {
    switch (this.currentSection) {
      case 'ConfigTabelas':
        return 'Configuracoes - Tabelas';
      case 'ConfigModulos':
        return 'Configuracoes - Modulos';
      case 'ConfigEmpresas':
        return 'Configuracoes - Empresas';
      case 'ConfigTipos':
        return 'Configuracoes - Tipos';
      case 'Cadastro':
        return 'Cadastro';
      case 'Dashboard':
      default:
        return 'Dashboard';
    }
  }
}
