export const environments = {
    hom: {
        active: true,
        name: 'Homologacao',
        baseUrl: 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/DPAPIR14/udi/listarProdutos',
        amarracoesUrl: 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/DPAPIR14/udi/listarAmarracoes',
        username: 'WEB.API',
        password: 'api2026@#ElfaPack'
    },
    loc: {
        active: false,
        name: 'Local',
        baseUrl: 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/DPAPIR14/udi/listarProdutos',
        amarracoesUrl: 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/DPAPIR14/udi/listarAmarracoes',
        username: 'WEB.API',
        password: 'api2026@#ElfaPack'
    },
    tst: {
        active: false,
        name: 'Teste',
        baseUrl: 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/DPAPIR14/udi/listarProdutos',
        amarracoesUrl: 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/DPAPIR14/udi/listarAmarracoes',
        username: 'WEB.API',
        password: 'api2026@#ElfaPack'
    },
    prd: {
        active: true,
        name: 'Producao',
        baseUrl: 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/DPAPIR14/udi/listarProdutos',
        amarracoesUrl: 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/DPAPIR14/udi/listarAmarracoes',
        username: 'WEB.API',
        password: 'api2026@#ElfaPack'
    }
};



export function getApiConfig() {
    const foundActive = Object.values(environments).find(environment => environment.active);

    if (foundActive) {
        return foundActive;
    }

    // fallback de seguranca caso nenhum ambiente esteja ativo
    return environments.hom;
}

export const apiConfig = getApiConfig();