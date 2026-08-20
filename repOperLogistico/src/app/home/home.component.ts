import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { PoPageModule } from '@po-ui/ng-components';
import { CurrentUserService } from '../services/current-user.service';

@Component({
  selector: 'app-home',
  imports: [CommonModule, RouterLink, PoPageModule],
  templateUrl: './home.component.html',
  styleUrls: ['./home.component.css'],
})
export class HomeComponent {
  readonly currentUser = inject(CurrentUserService).user;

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
    {
      title: 'Regras de Cálculo',
      description: 'Defina as fórmulas matemáticas das regras de cálculo de CMV',
      icon: 'an an-calculator',
      link: '/calculation-rules',
      color: 'blue',
    },
    {
      title: 'Regras de Produtos X Clientes',
      description: 'Cadastre as regras de desconto e operação logística por produto x cliente',
      icon: 'an an-barcode',
      link: '/product-rules',
      color: 'blue',
    }
  ];
}
