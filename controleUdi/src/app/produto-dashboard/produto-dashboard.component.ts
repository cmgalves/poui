import { Component, OnInit } from '@angular/core';
import { PoChartSerie, PoChartType } from '@po-ui/ng-components';
import { ProdutoDashboardService } from './produto-dashboard.service';

@Component({
    selector: 'app-produto-dashboard',
    templateUrl: './produto-dashboard.component.html',
    styleUrls: ['./produto-dashboard.component.css']
})
export class ProdutoDashboardComponent implements OnInit { 
    chartTypeDonut: PoChartType = PoChartType.Donut;
    
    udiSeries: Array<PoChartSerie> = [];
    situacaoSeries: Array<PoChartSerie> = [];

    isLoading = false;

    constructor(private dashboardService: ProdutoDashboardService) { }

    private normalizeUdiCode(value: any): string {
        const normalized = String(value || '').trim();
        return normalized === '' ? '2' : normalized;
    }

    private normalizeUdiLabel(value: any): string {
        return this.normalizeUdiCode(value) === '1' ? 'SIM' : 'NAO';
    }

    private normalizeSituacao(value: any): string {
        const normalized = String(value || '').trim();
        return normalized || 'LIBERADO';
    }

    ngOnInit() {
        this.isLoading = true;
        this.dashboardService.getResumo().subscribe((res: any) => {
            const data = Array.isArray(res) ? res : (res.items || res.data || res.produtos || []);
            const udiCount = new Map<string, number>();
            const situacaoCount = new Map<string, number>();

            data.forEach((item: any) => {
                const udi = this.normalizeUdiLabel(item.B1_XREQUDI);
                const situacao = this.normalizeSituacao(item.B1_MSBLQL);
                const quantidade = Number(item.QTDE) || 0;

                udiCount.set(udi, (udiCount.get(udi) || 0) + quantidade);
                situacaoCount.set(situacao, (situacaoCount.get(situacao) || 0) + quantidade);
            });

            this.udiSeries = Array.from(udiCount.entries()).map(([label, total]) => ({
                label,
                data: total,
                tooltip: `Quantidade: ${total}`
            }));

            this.situacaoSeries = Array.from(situacaoCount.entries()).map(([label, total]) => ({
                label,
                data: total,
                tooltip: `Quantidade: ${total}`
            }));

            this.isLoading = false;
        }, err => {
            console.error('Erro ao buscar dados do dashboard:', err);
            this.isLoading = false;
        });
    }
}
