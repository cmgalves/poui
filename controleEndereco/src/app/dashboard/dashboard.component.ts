import { Component, OnInit } from '@angular/core';
import { EnderecoListService } from '../endereco-list/endereco-list.service';

@Component({
    selector: 'app-dashboard',
    templateUrl: './dashboard.component.html',
    styleUrls: ['./dashboard.component.css']
})
export class DashboardComponent implements OnInit {
    cards = [
        { title: 'Endereços', value: 'Carregando...', icon: 'po-icon-pin', color: '#1d4ed8' }
    ];

    constructor(private enderecoListService: EnderecoListService) {}

    ngOnInit(): void {
        this.enderecoListService.getEnderecoList().subscribe({
            next: (response: any) => {
                const items = Array.isArray(response) ? response : (response.data || response.items || []);
                this.cards = [{
                    title: 'Endereços',
                    value: String(items.length),
                    icon: 'po-icon-pin',
                    color: '#1d4ed8'
                }];
            },
            error: () => {
                this.cards = [{
                    title: 'Endereços',
                    value: 'Erro',
                    icon: 'po-icon-warning',
                    color: '#b91c1c'
                }];
            }
        });
    }
}
