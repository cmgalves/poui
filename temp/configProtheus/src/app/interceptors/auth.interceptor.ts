import { Injectable } from '@angular/core';
import {
  HttpInterceptor,
  HttpRequest,
  HttpHandler,
  HttpEvent,
} from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable()
export class AuthInterceptor implements HttpInterceptor {
  intercept(
    req: HttpRequest<any>,
    next: HttpHandler
  ): Observable<HttpEvent<any>> {
    const token = this.getAuthToken();

    if (token) {
      // Clona a requisição e adiciona o header Authorization
      req = req.clone({
        setHeaders: {
          Authorization: `Bearer ${token}`,
        },
      });
      console.log('[AuthInterceptor] ✅ Token encontrado e adicionado ao header');
    } else {
      console.warn('[AuthInterceptor] ⚠️ AVISO: Nenhum token de autenticação encontrado!');
      console.warn('[AuthInterceptor] Para corrigir, armazene o token com:');
      console.warn('[AuthInterceptor] localStorage.setItem("auth_token", seu_token_aqui)');
    }

    return next.handle(req);
  }

  private getAuthToken(): string | null {
    // Tenta obter o token do localStorage primeiro, depois sessionStorage
    const token =
      localStorage.getItem('auth_token') ||
      sessionStorage.getItem('auth_token');
    return token;
  }
}
