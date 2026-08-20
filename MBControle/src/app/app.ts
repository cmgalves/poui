import { CommonModule } from '@angular/common';
import { Component } from '@angular/core';
import { RouterOutlet } from '@angular/router';

import { PoMenuItem, PoMenuModule, PoToolbarModule } from '@po-ui/ng-components';

@Component({
  selector: 'app-root',
  imports: [CommonModule, PoToolbarModule, PoMenuModule, RouterOutlet],
  templateUrl: './app.html',
  styleUrls: ['./app.css'],
})
export class App {
  readonly menus: Array<PoMenuItem> = [
    { label: 'Home', link: '/home', icon: 'an an-house', shortLabel: 'Home' },
    {
      label: 'Cadastros',
      icon: 'an an-files',
      shortLabel: 'Cadastros',
      subItems: [
        { label: 'Produtos', link: '/produtos', icon: 'an an-package' },
        { label: 'Estruturas', link: '/estrutura', icon: 'an an-cube' },
      ],
    },
    {
      label: 'Estoque & Custos',
      icon: 'an an-arrows-left-right',
      shortLabel: 'Estoques',
      subItems: [
        { label: 'Entradas e Saídas', link: '/entradas-saidas', icon: 'an an-arrows-left-right' },
        { label: 'Mão de Obra', link: '/mao-de-obra', icon: 'an an-users' },
        {
          label: 'Armazéns Não Permitidos',
          link: '/armazens-nao-permitidos',
          icon: 'an an-warning-circle',
        },
        {
          label: 'Estoque Final Negativo',
          link: '/estoque-final-negativo',
          icon: 'an an-minus-circle',
        },
        {
          label: 'Saldos Iniciais',
          link: '/saldos-iniciais',
          icon: 'an an-database',
        }, {
          label: 'MP Compra X Fecha',
          link: '/custo-materia-prima',
          icon: 'an an-currency-dollar',
        },
      ],
    },
    {
      label: 'PCP Industrial',
      icon: 'an an-factory',
      shortLabel: 'PCP',
      subItems: [
        { label: 'Kardex Consolidado', link: '/kardex-consolidado', icon: 'an an-list-numbers' },
        {
          label: 'Kardex Analítico Diário',
          link: '/kardex-analitico-diario',
          icon: 'an an-list-numbers',
        },
        { label: 'Controle de OPs', link: '/controle-ops', icon: 'an an-users' },
        { label: 'Apontamento de OPs', link: '/apontamento-ops', icon: 'an an-calendar-check' },

        {
          label: 'Saldos de MP (Armazém 97)',
          link: '/saldos-materia-prima',
          icon: 'an an-database',
        },
      ],
    },
    {
      label: 'Ativo Fixo',
      icon: 'an an-currency-circle-dollar',
      shortLabel: 'Ativo Fixo',
      subItems: [
        { label: 'Posição dos Bens', link: '/ativo-fixo/posicao-bens', icon: 'an an-list-numbers' },
      ],
    },
    {
      label: 'Financeiro',
      icon: 'an an-coins',
      shortLabel: 'Financeiro',
      subItems: [
        { label: 'Posição de Clientes', link: '/financeiro/posicao-clientes', icon: 'an an-users' },
      ],
    },
  ];
}
