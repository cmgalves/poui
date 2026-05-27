import { Component, OnInit } from '@angular/core';
import { ProdutoListService } from '../produto-list/produto-list.service';

@Component({
    selector: 'app-dashboard',
    templateUrl: './dashboard.component.html',
    styleUrls: ['./dashboard.component.css']
})
export class DashboardComponent implements OnInit {
    cards = [
        { title: 'Produtos', value: 'Carregando...', icon: 'po-icon-box', color: '#1d4ed8' }
    ];

    constructor(private produtoListService: ProdutoListService) { }

    ngOnInit(): void {
        this.produtoListService.getProdutos().subscribe({
            next: (response: any) => {
                const items = Array.isArray(response) ? response : (response.data || response.items || []);
                this.cards = [{
                    title: 'Produtos',
                    value: String(items.length),
                    icon: 'po-icon-box',
                    color: '#1d4ed8'
                }];
            },
            error: () => {
                this.cards = [{
                    title: 'Produtos',
                    value: 'Erro',
                    icon: 'po-icon-warning',
                    color: '#b91c1c'
                }];
            }
        });
    }
}
