import { HttpInterceptorFn } from '@angular/common/http';

export const apiInterceptor: HttpInterceptorFn = (req, next) => {
  // Se a requisição for para a rota /api/, redireciona para a porta 8090 e caminho /rest funcional em produção
  if (req.url.startsWith('/api/')) {
    const newUrl = req.url.replace('/api/', 'http://172.30.7.11:8090/rest/');
    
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
