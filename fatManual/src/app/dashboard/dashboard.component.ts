import { Component, ChangeDetectionStrategy, inject, signal, computed, OnInit } from '@angular/core';
import { Router } from '@angular/router';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { PoPageModule, PoWidgetModule } from '@po-ui/ng-components';
import { resolveApiUrl } from '../b_config/configGeral';
import { CurrentUserService } from '../a_services/current-user.service';

interface Produto {
  B1_COD: string;
  B1_MSBLQL: string;
}

interface ProdutoMockResponse {
  success: boolean;
  count: number;
  data: Produto[];
}

@Component({
  selector: 'app-dashboard',
  imports: [PoPageModule, PoWidgetModule],
  templateUrl: './dashboard.component.html',
  styleUrls: ['./dashboard.component.css'],
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class DashboardComponent implements OnInit {
  private router = inject(Router);
  private http = inject(HttpClient);
  private currentUserService = inject(CurrentUserService);

  public totalProdutos = signal<number>(0);
  public ativos = signal<number>(0);
  public bloqueados = signal<number>(0);
  public isLoading = signal<boolean>(true);
  
  public userDisplayName = computed(() => this.currentUserService.user().displayName);

  public navigateToProducts(): void {
    this.router.navigate(['/produto']);
  }

  ngOnInit(): void {
    const headers = new HttpHeaders({
      'Authorization': 'Basic ' + btoa('WEB.API:api2026@#ElfaPack')
    });

    const url = resolveApiUrl('DPAPIR14/fatmanual/listarProdutos');
    this.http.get(url, {
      headers,
      responseType: 'arraybuffer'
    }).subscribe({
      next: (arrayBuffer: ArrayBuffer) => {
        try {
          // Decodifica a resposta usando Windows-1252 / ISO-8859-1 (Latin1) para preservar caracteres do Protheus
          const decoder = new TextDecoder('windows-1252');
          const responseText = decoder.decode(arrayBuffer);

          const sanitizedText = responseText.replace(/[\x00-\x1F]+/g, ' ');
          const response = JSON.parse(sanitizedText) as ProdutoMockResponse;

          if (response && response.data) {
            const data = response.data;
            this.totalProdutos.set(data.length);
            
            // B1_MSBLQL === '1' indica Bloqueado, caso contrário está Ativo/Liberado
            const activeCount = data.filter(item => item.B1_MSBLQL !== '1').length;
            const blockedCount = data.filter(item => item.B1_MSBLQL === '1').length;
            
            this.ativos.set(activeCount);
            this.bloqueados.set(blockedCount);
          }
        } catch (parseError) {
          console.error('Erro ao analisar o JSON dos produtos no Dashboard:', parseError);
        } finally {
          this.isLoading.set(false);
        }
      },
      error: (httpError) => {
        console.error('Erro na requisição HTTP no Dashboard:', httpError);
        this.isLoading.set(false);
      }
    });
  }
}
