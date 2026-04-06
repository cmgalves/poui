const PROXY_CONFIG = {

    "/api": {
        "target": "https://localhost:9999/app-root",
        "secure": false,
        "bypass": function(req,res,proxyOptions){
            req.headers["Authorization"] = "Basic dakjsldkjaslkdjaksdjl";
        }
    }
}

module.exports = PROXY_CONFIG;