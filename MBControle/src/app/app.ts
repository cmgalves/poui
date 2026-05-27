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
    { label: 'Dashboard', link: '/', icon: 'an an-command', shortLabel: 'Dashboard' },
    { label: 'Produtos', link: '/produtos', icon: 'an an-package', shortLabel: 'Produtos' },
    { label: 'Estruturas', link: '/estrutura', icon: 'an an-cube', shortLabel: 'Estruturas' },
    { label: 'Entradas e Saídas', link: '/entradas-saidas', icon: 'an an-arrows-left-right', shortLabel: 'Estoque' },
    { label: 'Kardex Consolidado', link: '/kardex-consolidado', icon: 'an an-list-numbers', shortLabel: 'Kardex' },
    { label: 'Kardex Analítico Diário', link: '/kardex-analitico-diario', icon: 'an an-list-numbers', shortLabel: 'Kardex Diário' },
  ];
}
