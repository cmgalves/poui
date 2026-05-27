import { Component } from '@angular/core';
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
      title: 'Cadastro de Produtos',
      description: 'Gerencie todos os produtos cadastrados no sistema',
      icon: 'an an-package',
      link: '/produtos',
      color: 'blue',
    },
    {
      title: 'Cadastro de Estruturas',
      description: 'Consulte as estruturas de produtos em tempo real',
      icon: 'an an-cube',
      link: '/estrutura',
      color: 'green',
    },
    {
      title: 'Entradas e Saídas',
      description: 'Gerencie as movimentações de estoque',
      icon: 'an an-arrows-left-right',
      link: '/entradas-saidas',
      color: 'purple',
    },
    {
      title: 'Kardex Consolidado',
      description: 'Gerencie as movimentações de estoque',
      icon: 'an an-list-numbers',
      link: '/kardex-consolidado',
      color: 'purple',
    },
    {
      title: 'Kardex Analítico Diário',
      description: 'Gerencie as movimentações de estoque',
      icon: 'an an-list-numbers',
      link: '/kardex-analitico-diario',
      color: 'purple',
    },
  ];
}
