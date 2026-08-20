// Arquivo de configuração global da API do Protheus
const DEFAULT_REST_URL = 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/';

/**
 * Resolve a URL final da API concatenando com a URL obtida dinamicamente do Protheus.
 * @param path Caminho do endpoint (ex: 'DPAPIR14/udi/listarProdutos')
 */
export function resolveApiUrl(path: string = ''): string {
  try {
    const sessionStorageUrl = sessionStorage.getItem('urlRest');
    if (sessionStorageUrl) {
      // Garante que o endereço base termine com barra
      const baseUrl = sessionStorageUrl.endsWith('/') ? sessionStorageUrl : `${sessionStorageUrl}/`;
      return `${baseUrl}${path}`;
    }
  } catch (e) {
    console.error('Erro ao ler a urlRest do sessionStorage:', e);
  }

  // Fallback padrão se não encontrar a URL gravada (ex: desenvolvimento local)
  return `${DEFAULT_REST_URL}${path}`;
}

/**
 * Retorna as configurações da API montadas em tempo de execução
 */
export function getApiConfig() {
  return {
    active: true,
    name: 'Protheus API Config',
    get baseUrl() { return resolveApiUrl('DPAPIR14/udi/listarProdutos'); },
    get amarracoesUrl() { return resolveApiUrl('DPAPIR14/udi/listarAmarracoes'); },
    get zedUrl() { return resolveApiUrl('DPAPIR12/zed'); },
    username: 'WEB.API',
    password: 'api2026@#ElfaPack'
  };
}

// Exportações de compatibilidade para o restante da aplicação
export const apiConfig = getApiConfig();
export const apiUrl = resolveApiUrl();
export const protheusInstance = null;
export const xcInstance = null;

export const configGeral = {
  apiUrl,
  xcInstance,
  protheusInstance,
};

export default configGeral;
