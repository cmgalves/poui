import { Component } from '@angular/core';

@Component({
    selector: 'app-dashboard',
    templateUrl: './dashboard.component.html',
    styleUrls: ['./dashboard.component.css']
})
export class DashboardComponent {
    cards = [
        { title: 'Fornecedores', value: 'Cadastro e manutencao', icon: 'po-icon-users', color: '#0f766e' },
        { title: 'Ambiente', value: 'Configurado no api.config', icon: 'po-icon-settings', color: '#1d4ed8' },
        { title: 'Status', value: 'Aplicacao pronta', icon: 'po-icon-ok', color: '#166534' }
    ];
}
