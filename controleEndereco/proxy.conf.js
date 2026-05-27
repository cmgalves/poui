const PROXY_CONFIG = [
    {
        context: [
            "/rest"
        ],
        target: "https://descarpack144404.protheus.cloudtotvs.com.br:3507",
        secure: false,
        changeOrigin: true,
        logLevel: "debug"
    }
];
module.exports = PROXY_CONFIG;
