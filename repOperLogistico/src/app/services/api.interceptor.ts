import { HttpInterceptorFn } from '@angular/common/http';
import { configGeral } from '../b_config/configGeral';

export const apiInterceptor: HttpInterceptorFn = (req, next) => {
  // Se a requisição for para a rota /api/, redireciona para a porta 8090 e caminho /rest funcional em produção
  if (req.url.startsWith('/api/')) {
    const baseRestUrl = configGeral.apiUrl.replace('reposicoes/', '');
    const newUrl = req.url.replace('/api/', baseRestUrl);
    
    let headers = req.headers;
    // Adiciona o token de autorização padrão caso a requisição ainda não o possua
    if (!headers.has('Authorization')) {
      headers = headers.set('Authorization', 'Basic d2ViLmFwaTpueDIwMjZAI0FwaU5leG9z');
    }

    const cloneReq = req.clone({
      url: newUrl,
      headers
    });
    return next(cloneReq);
  }

  return next(req);
};
