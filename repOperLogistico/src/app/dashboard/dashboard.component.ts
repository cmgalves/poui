import { ChangeDetectionStrategy, Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { PoPageModule } from '@po-ui/ng-components';

@Component({
  selector: 'app-dashboard',
  imports: [CommonModule, RouterLink, PoPageModule],
  templateUrl: './dashboard.component.html',
  styleUrls: ['./dashboard.component.css'],
})
export class DashboardComponent {
  readonly navigationCards = [
    {
      title: 'Cadastro de Fornecedores',
      description: 'Gerencie todos os Fornecedores cadastrados no sistema',
      icon: 'an an-building-office',
      link: '/fornecedores',
      color: 'blue',
    },
    {
      title: 'Grupo de Fornecedores',
      description: 'Gerencie grupos de fornecedores integrados',
      icon: 'an an-buildings',
      link: '/grupo-fornecedores',
      color: 'blue',
    },
  ];
}
