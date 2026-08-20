import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { PoPageModule } from '@po-ui/ng-components';

@Component({
  selector: 'app-home',
  imports: [CommonModule, RouterLink, PoPageModule],
  templateUrl: './home.component.html',
  styleUrls: ['./home.component.css'],
})
export class HomeComponent {
  readonly cadastrosCards = [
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
  ];

  readonly estoqueCards = [
    {
      title: 'Entradas e Saídas',
      description: 'Gerencie as movimentações de estoque',
      icon: 'an an-arrows-left-right',
      link: '/entradas-saidas',
      color: 'purple',
    },
    {
      title: 'Mão de Obra',
      description: 'Gerencie os custos e apontamentos de mão de obra',
      icon: 'an an-users',
      link: '/mao-de-obra',
      color: 'orange',
    },
    {
      title: 'Armazéns Não Permitidos',
      description: 'Consulte os armazéns e produtos com movimentações não permitidas',
      icon: 'an an-warning-circle',
      link: '/armazens-nao-permitidos',
      color: 'orange',
    },
    {
      title: 'Estoque Final Negativo',
      description: 'Consulte os armazéns e produtos com movimentações não permitidas',
      icon: 'an an-warning-circle',
      link: '/estoque-final-negativo',
      color: 'orange',
    },
    {
      title: 'Saldos Iniciais',
      description: 'Consulte os armazéns e produtos com movimentações não permitidas',
      icon: 'an an-warning-circle',
      link: '/saldos-iniciais',
      color: 'orange',
    },
  ];

  readonly pcpCards = [
    {
      title: 'Kardex Consolidado',
      description: 'Consulte o saldo físico e financeiro consolidado',
      icon: 'an an-list-numbers',
      link: '/kardex-consolidado',
      color: 'purple',
    },
    {
      title: 'Kardex Analítico Diário',
      description: 'Acompanhe a evolução diária detalhada do estoque',
      icon: 'an an-list-numbers',
      link: '/kardex-analitico-diario',
      color: 'purple',
    },
    {
      title: 'Controle de OPs',
      description: 'Acompanhe as ordens de produção em andamento',
      icon: 'an an-factory',
      link: '/controle-ops',
      color: 'blue',
    },
  ];

  readonly ativoFixoCards = [
    {
      title: 'Posição dos Bens',
      description: 'Consulte a posição e o saldo físico/financeiro dos bens do ativo fixo',
      icon: 'an an-list-numbers',
      link: '/ativo-fixo/posicao-bens',
      color: 'green',
    },
  ];
}
