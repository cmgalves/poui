// Arquivo de configuração global usado por todos os fontes
const DEFAULT_API_URL = '/api/reposicoes/';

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
    console.log(raw, 'Função de início executada. API URL: linha 37');
    if (!raw) return null;
    const cfg = JSON.parse(raw);
    console.log(cfg, 'Função de início executada. API URL: linha 40');
    const api_baseurl = cfg?.api_baseurl || cfg?.apiBaseUrl || cfg?.apiBaseURL || cfg?.api_base_url;
    return extractHostFromApiBaseUrl(api_baseurl);
  } catch {
    return null;
  }
}

function resolveApiUrl(): string {
  try {
    const nxUrlRest = sessionStorage.getItem('NX_URLREST');
    if (nxUrlRest) {
      const base = nxUrlRest.endsWith('/') ? nxUrlRest : nxUrlRest + '/';
      console.log('Função de início executada. API URL: linha 53 - pegou do NX_URLREST', base);
      return base + 'reposicoes/';
    }
  } catch {
    console.log('Função de início executada. API URL: linha 57');

    // ignore
  }


  if (isInsideProtheus()) {
  console.log('é inside');
    const instance = resolveProtheusInstance();
    console.log('Função de início executada. API URL:', DEFAULT_API_URL, 'Instância Protheus:', instance);
    // Regra específica solicitada pelo usuário
    if (instance === 'descarpack144404') {
      console.log('Função de início executada. API URL: linha 82');

      return 'http://172.30.7.11:8090/rest/reposicoes/';
    }
  }else{
    console.log('não é inside');
  }
  console.log('Função de início executada. API URL: linha 87');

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
