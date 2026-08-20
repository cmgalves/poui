import { Component } from '@angular/core';

interface DashboardCard {
  title: string;
  description: string;
  route: string;
  buttonLabel: string;
}

@Component({
  selector: 'app-dashboard',
  templateUrl: './dashboard.component.html',
  styleUrls: ['./dashboard.component.css'],
  standalone: false,
})
export class DashboardComponent {
  readonly cards: DashboardCard[] = [
    {
      title: 'Cadastro de Tabelas',
      description: 'Acesse a manutencao de tabelas.',
      route: '/cadastroTabelas',
      buttonLabel: 'Abrir Cadastro',
    },
  ];
}
