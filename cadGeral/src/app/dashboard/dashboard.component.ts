import { Component, OnInit } from '@angular/core';
import { Zx5ListService } from '../zx5-list/zx5-list.service';
import { PoNotificationService } from '@po-ui/ng-components';

@Component({
    selector: 'app-dashboard',
    templateUrl: './dashboard.component.html',
    styleUrls: ['./dashboard.component.css']
})
export class DashboardComponent implements OnInit {
    cards = [
        { title: 'Total de Registros', value: 'Carregando...', icon: 'po-icon-database', color: '#0f766e' },
        { title: 'Tabelas Distintas', value: 'Carregando...', icon: 'po-icon-list', color: '#1d4ed8' },
        { title: 'Integração', value: 'Aguardando...', icon: 'po-icon-server', color: '#b91c1c' }
    ];

    constructor(
        private zx5ListService: Zx5ListService,
        private poNotification: PoNotificationService
    ) {}

    ngOnInit(): void {
        this.zx5ListService.getZx5List().subscribe({
            next: (data) => {
                const totalRecords = data.length;
                const uniqueTables = new Set(data.map(item => item.tabela)).size;

                this.cards = [
                    { title: 'Total de Registros', value: `${totalRecords} registros (ZX5)`, icon: 'po-icon-database', color: '#0f766e' },
                    { title: 'Tabelas Distintas', value: `${uniqueTables} painéis/grupos criados`, icon: 'po-icon-list', color: '#1d4ed8' },
                    { title: 'Integração ERP', value: 'Conexão REST Ativa', icon: 'po-icon-ok', color: '#166534' }
                ];
            },
            error: (err) => {
                this.poNotification.warning('Dashboard: Não foi possível obter os dados da ZX5 no momento.');
                this.cards[2] = { title: 'Integração ERP', value: 'Falha ou sem conexão', icon: 'po-icon-warning', color: '#b91c1c' };
            }
        });
    }
}
