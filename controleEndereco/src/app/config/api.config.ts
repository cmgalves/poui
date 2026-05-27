export const environments = {
    hom: {
        active: false,
        name: 'Homologacao',
        baseUrl: 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/api/crm/v1/customerVendor',
        zedUrl: 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/DPAPIR12/zed',
        username: 'WEB.API',
        password: 'api2026@#ElfaPack'
    },
    loc: {
        active: false,
        name: 'Local',
        baseUrl: '/rest/api/crm/v1/customerVendor',
        zedUrl: '/rest/DPAPIR12/zed',
        username: 'WEB.API',
        password: 'api2026@#ElfaPack'
    },
    tst: {
        active: false,
        name: 'Teste',
        baseUrl: 'https://descarpack-tst.protheus.cloudtotvs.com.br:3507/rest/api/crm/v1/customerVendor',
        zedUrl: 'https://descarpack-tst.protheus.cloudtotvs.com.br:3507/rest/DPAPIR12/zed',
        username: 'WEB.API',
        password: 'api2026@#ElfaPack'
    },
    prd: {
        active: true,
        name: 'Producao',
        baseUrl: 'https://descarpack144403.protheus.cloudtotvs.com.br:4050/rest/api/crm/v1/customerVendor',
        zedUrl: 'https://descarpack144403.protheus.cloudtotvs.com.br:4050/rest/DPAPIR12/zed',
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
    return environments.prd;
}

export const apiConfig = getApiConfig();