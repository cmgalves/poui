import { Injectable, inject, signal } from '@angular/core';
import { ProAppConfigService } from '@totvs/protheus-lib-core';

export interface CurrentUser {
  id: string;
  userName: string;
  displayName: string;
  email: string;
  group: string;
  title: string;
  department: string;
}

@Injectable({
  providedIn: 'root',
})
export class CurrentUserService {
  private readonly proAppConfigService = inject(ProAppConfigService);

  // Sinal reativo contendo as informações do usuário atual com o mock padrão solicitado pelo usuário
  readonly user = signal<CurrentUser>({
    id: '001410',
    userName: 'TOTALIT.CALVES',
    displayName: 'CLAUDIO MARCIO GONCALVES ALVES',
    email: 'claudio.alves-ext@grupoelfa.com.br',
    group: 'Administradores',
    title: 'Analista Desenvolvedor - Protheus',
    department: 'TI',
  });

  constructor() {
    this.loadUser();
  }

  /**
   * Tenta carregar os dados reais do ProUser da sessionStorage se estiver rodando no Protheus,
   * caindo de volta nos valores padrão caso não estejam disponíveis ou ocorra erro.
   */
  private loadUser(): void {
    try {
      if (this.proAppConfigService.insideProtheus()) {
        const raw = sessionStorage.getItem('ProUser') || sessionStorage.getItem('proUser');
        if (raw) {
          let parsed: unknown = JSON.parse(raw);
          // Tratamento para caso ocorra dupla serialização (string codificada em string JSON)
          if (typeof parsed === 'string') {
            parsed = JSON.parse(parsed);
          }
          
          if (parsed && typeof parsed === 'object') {
            const data = parsed as Record<string, unknown>;
            
            const id = typeof data['id'] === 'string' ? data['id'] : '001410';
            const userName = typeof data['userName'] === 'string' ? data['userName'] : 'TOTALIT.CALVES';
            const displayName = typeof data['displayName'] === 'string' ? data['displayName'] : 'CLAUDIO MARCIO GONCALVES ALVES';

            let email = 'claudio.alves-ext@grupoelfa.com.br';
            if (Array.isArray(data['emails']) && data['emails'].length > 0) {
              const firstEmail = data['emails'][0];
              if (firstEmail && typeof firstEmail === 'object' && 'value' in firstEmail) {
                email = String((firstEmail as Record<string, unknown>)['value']);
              }
            }

            let group = 'Administradores';
            if (Array.isArray(data['groups']) && data['groups'].length > 0) {
              const firstGroup = data['groups'][0];
              if (firstGroup && typeof firstGroup === 'object' && 'display' in firstGroup) {
                group = String((firstGroup as Record<string, unknown>)['display']);
              }
            }

            const title = typeof data['title'] === 'string' ? data['title'] : 'Analista Desenvolvedor - Protheus';
            const department = typeof data['department'] === 'string' ? data['department'] : 'TI';

            this.user.set({
              id,
              userName,
              displayName,
              email,
              group,
              title,
              department,
            });
          }
        }
      }
    } catch (err) {
      console.error('Erro ao ler informações do ProUser do sessionStorage:', err);
    }
  }
}
