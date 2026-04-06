import { Injectable } from '@angular/core';

@Injectable({
  providedIn: 'root',
})
export class ProtheusDetectorService {
  /**
   * Inicializa o contexto de autenticação quando a app abre por URL do Protheus.
   * Captura token de querystring e marca sessão como acesso interno.
   */
  initializeFromUrl(): void {
    const urlParams = new URLSearchParams(window.location.search);
    const queryToken =
      urlParams.get('token') ||
      urlParams.get('auth_token') ||
      urlParams.get('access_token');
    const fromParam = (urlParams.get('from') || '').toLowerCase();

    if (queryToken && queryToken.trim()) {
      sessionStorage.setItem('auth_token', queryToken.trim());
      this.markAsProtheusAccess();
      localStorage.setItem('mock_auth', 'false');
      this.cleanSensitiveQueryParams();
      console.log('[ProtheusDetector] Token recebido pela URL e aplicado na sessão.');
      return;
    }

    if (fromParam === 'protheus') {
      this.markAsProtheusAccess();
      localStorage.setItem('mock_auth', 'false');
      this.cleanSensitiveQueryParams();
      console.log('[ProtheusDetector] Acesso identificado via parâmetro from=protheus.');
      return;
    }

    // Fallback para quando o Protheus abre o app sem token/parâmetros.
    if (this.hasRuntimeProtheusHints()) {
      this.markAsProtheusAccess();
      localStorage.setItem('mock_auth', 'false');
      console.log('[ProtheusDetector] Acesso Protheus detectado por contexto de execução.');
    }
  }

  /**
   * Detecta se a aplicação está sendo acessada de dentro do Protheus
   * ou diretamente pelo navegador
   */
  isAccessingFromProtheus(): boolean {
    // Verifica se há indicadores de acesso via Protheus
    const fromProtheus =
      this.hasProtheusMarker() ||
      this.wasAccessedViaProtheusUrl() ||
      this.hasRuntimeProtheusHints();

    console.log(
      `[ProtheusDetector] Acessando de dentro do Protheus: ${fromProtheus}`
    );
    return fromProtheus;
  }

  /**
   * Verifica se há marcador no localStorage/sessionStorage indicando Protheus
   */
  private hasProtheusMarker(): boolean {
    return (
      !!localStorage.getItem('protheus_access') ||
      !!sessionStorage.getItem('protheus_access') ||
      !!localStorage.getItem('auth_token') || // Token do Protheus pode estar aqui
      !!sessionStorage.getItem('auth_token')
    );
  }

  /**
   * Verifica URL para parâmetros específicos do Protheus
   */
  private wasAccessedViaProtheusUrl(): boolean {
    const urlParams = new URLSearchParams(window.location.search);
    // Protheus pode passar parâmetros como ?from=protheus, ?token=xxx, ?auth_token=xxx
    const fromParam = (urlParams.get('from') || '').toLowerCase();
    const hasProtheusToken =
      urlParams.get('token') !== null ||
      urlParams.get('auth_token') !== null ||
      urlParams.get('access_token') !== null;

    return fromParam === 'protheus' || hasProtheusToken;
  }

  /**
   * Marca que o acesso está sendo feito pelo Protheus
   * Chame isto após receber o token do Protheus
   */
  markAsProtheusAccess(): void {
    sessionStorage.setItem('protheus_access', 'true');
    console.log('[ProtheusDetector] Acesso via Protheus marcado');
  }

  private hasRuntimeProtheusHints(): boolean {
    const userAgent = (navigator.userAgent || '').toLowerCase();
    const referrer = (document.referrer || '').toLowerCase();
    const host = (window.location.host || '').toLowerCase();
    const path = (window.location.pathname || '').toLowerCase();
    const windowName = (window.name || '').toLowerCase();

    const hasProtheusWords =
      /protheus|totvs|smartclient/.test(userAgent) ||
      /protheus|totvs|smartclient/.test(referrer) ||
      /protheus|totvs|smartclient/.test(windowName);

    // "configtp" é o app id chamado via fwcallapp("configtp") no Protheus.
    const hasConfigTpPath = path.includes('configtp') || host.includes('configtp');

    return hasProtheusWords || hasConfigTpPath;
  }

  private cleanSensitiveQueryParams(): void {
    const url = new URL(window.location.href);
    let changed = false;

    ['token', 'auth_token', 'access_token', 'from'].forEach((param) => {
      if (url.searchParams.has(param)) {
        url.searchParams.delete(param);
        changed = true;
      }
    });

    if (changed) {
      const nextUrl = `${url.pathname}${url.search}${url.hash}`;
      window.history.replaceState({}, '', nextUrl);
    }
  }

  /**
   * Remove marcador de acesso Protheus (para logout)
   */
  clearProtheusAccess(): void {
    sessionStorage.removeItem('protheus_access');
    localStorage.removeItem('protheus_access');
    sessionStorage.removeItem('auth_token');
    console.log('[ProtheusDetector] Marcador de acesso Protheus removido');
  }
}
