import { Component, OnInit } from '@angular/core';
import { Router } from '@angular/router';

import { PoMenuItem } from '@po-ui/ng-components';
import { ProtheusDetectorService } from './services/protheus-detector.service';

@Component({
  selector: 'app-root',
  templateUrl: './app.html',
  styleUrls: ['./app.css'],
  standalone: false,
})
export class App implements OnInit {
  isLoginPage = false;

  readonly menus: Array<PoMenuItem> = [
    { label: 'Dashboard', link: '/dashboard' },
    { label: 'Cadastro Tabelas', link: '/cadastroTabelas' },
  ];

  constructor(
    private router: Router,
    private protheusDetector: ProtheusDetectorService
  ) {}

  ngOnInit(): void {
    // Inicializa token/acesso quando aberto pelo menu do Protheus via URL.
    this.protheusDetector.initializeFromUrl();

    // Detecta se está na página de login para não mostrar o menu
    this.router.events.subscribe(() => {
      this.isLoginPage = this.router.url === '/login';
    });
  }
}
