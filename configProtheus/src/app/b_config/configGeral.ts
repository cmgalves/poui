// Arquivo de configuração global usado por todos os fontes
const DEFAULT_API_URL = 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/DPAPIR20/dpk/configPRotheus/';

function extractHostFromApiBaseUrl(value: unknown): string | null {
  if (!value || typeof value !== 'string') return null;
  try {
    const asStr = value as string;
    const m = /https?:\/\/([^./]+)\.protheus/.exec(asStr);
    if (m && m[1]) return m[1];
    const parts = asStr.split('/');
    return parts[0] || null;
  } catch {
    return null;
  }
}

function isInsideProtheus(): boolean {
  try {
    if (sessionStorage.getItem('ProAppConfig')) {
      return true;
    }
    const w = window as any;
    if (w && w.proAppConfigService && typeof w.proAppConfigService.insideProtheus === 'function') {
      return !!w.proAppConfigService.insideProtheus();
    }
  } catch {
    // ignore
  }
  return false;
}




function resolveProtheusInstance(): string | null {
  try {
    const raw = sessionStorage.getItem('ProAppConfig');
    console.log('Função de início executada. API URL:', DEFAULT_API_URL);
    console.log(raw);
    if (!raw) return null;
    const cfg = JSON.parse(raw);
    console.log(cfg);
    const api_baseurl = cfg?.api_baseurl || cfg?.apiBaseUrl || cfg?.apiBaseURL || cfg?.api_base_url;
    return extractHostFromApiBaseUrl(api_baseurl);
  } catch {
    return null;
  }
}

function resolveApiUrl(): string {
  try {
    const origin = window.location.origin;
    if (origin === 'https://descarpack144404.protheus.cloudtotvs.com.br:3503') {
      return 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/DPAPIR20/dpk/configPRotheus/';
    }
    if (origin === 'https://descarpack144406.protheus.cloudtotvs.com.br:3553') {
      return 'https://descarpack144406.protheus.cloudtotvs.com.br:3557/rest/DPAPIR20/dpk/configPRotheus/';
    }
    if (origin === 'https://protheus-prd.descarpack.com.br:4010') {
      return 'https://descarpack144403.protheus.cloudtotvs.com.br:4050/rest/DPAPIR20/dpk/configPRotheus/';
    }
  } catch {
    // ignore
  }

  if (isInsideProtheus()) {
    const instance = resolveProtheusInstance();
    console.log('Função de início executada. API URL:', DEFAULT_API_URL, 'Instância Protheus:', instance);
    // Regra específica solicitada pelo usuário
    if (instance === 'descarpack144404') {
      return 'https://descarpack144406.protheus.cloudtotvs.com.br:35562/rest/DPAPIR20/dpk/configPRotheus/';
    }
  }
  return DEFAULT_API_URL;
}

export const protheusInstance = isInsideProtheus() ? resolveProtheusInstance() : null;
export const apiUrl = resolveApiUrl();
export const xcInstance = isInsideProtheus() ? resolveProtheusInstance() : null;

export const configGeral = {
  apiUrl,
  xcInstance,
  protheusInstance,
};

export default configGeral;
