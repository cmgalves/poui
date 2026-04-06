export const environments = {
    hom: {
        active: true,
        name: 'Homologacao',
        baseUrl: 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/api/crm/v1/customerVendor',
        zx5Url: 'https://descarpack144404.protheus.cloudtotvs.com.br:3507/rest/cfgzx5api/zx5',
        username: 'TOTALIT.CALVES',
        password: 'ca1971@#Descarpack'
    },
    loc: {
        active: false,
        name: 'Local',
        baseUrl: 'http://localhost:4044/rest/api/crm/v1/customerVendor',
        zx5Url: 'http://localhost:4044/rest/cfgzx5api/zx5',
        username: 'calves',
        password: 'ca2026@#Totvs'
    },
    tst: {
        active: false,
        name: 'Teste',
        baseUrl: 'https://descarpack-tst.protheus.cloudtotvs.com.br:3507/rest/api/crm/v1/customerVendor',
        zx5Url: 'https://descarpack-tst.protheus.cloudtotvs.com.br:3507/rest/cfgzx5api/zx5',
        username: 'TOTALIT.CALVES',
        password: 'senha-teste'
    },
    prd: {
        active: false,
        name: 'Producao',
        baseUrl: 'https://descarpack-prd.protheus.cloudtotvs.com.br:3507/rest/api/crm/v1/customerVendor',
        zx5Url: 'https://descarpack-prd.protheus.cloudtotvs.com.br:3507/rest/cfgzx5api/zx5',
        username: 'TOTALIT.CALVES',
        password: 'senha-producao'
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