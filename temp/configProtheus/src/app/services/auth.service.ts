import { Injectable } from '@angular/core';
import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { Observable, of, throwError } from 'rxjs';
import { tap, catchError, delay } from 'rxjs/operators';
import { BehaviorSubject } from 'rxjs';

export interface LoginRequest {
  username: string;
  password: string;
}

export interface LoginResponse {
  token: string;
  user?: { username: string; role: string };
}

@Injectable({
  providedIn: 'root',
})
export class AuthService {
  private readonly apiUrl = '/api';
  private tokenSubject = new BehaviorSubject<string | null>(this.getToken());

  public token$ = this.tokenSubject.asObservable();

  // 🔴 DESABILITAR QUANDO O BACKEND IMPLEMENTAR /api/auth/login
  private readonly USE_MOCK_LOGIN = true;

  constructor(private http: HttpClient) {}

  /**
   * Realiza login com credenciais e armazena o token
   */
  login(credentials: LoginRequest): Observable<LoginResponse> {
    console.log('[AuthService] Iniciando login para usuário:', credentials.username);
    console.log('[AuthService] Modo:', this.USE_MOCK_LOGIN ? '🔴 MOCK (Backend não pronto)' : '✅ Real');

    if (this.USE_MOCK_LOGIN) {
      return this.mockLogin(credentials);
    }

    return this.http
      .post<LoginResponse>(`${this.apiUrl}/auth/login`, credentials)
      .pipe(
        tap((response) => {
          console.log('[AuthService] ✅ Login bem-sucedido');
          localStorage.setItem('mock_auth', 'false');
          this.setToken(response.token);
        }),
        catchError((error) => {
          console.error('[AuthService] ❌ Erro:', error);
          return throwError(() => error);
        })
      );
  }

  /**
   * ⚠️ MOCK LOGIN - Para testes enquanto o backend não está pronto
   * Remova esta função e USE_MOCK_LOGIN quando o backend implementar /api/auth/login
   */
  private mockLogin(credentials: LoginRequest): Observable<LoginResponse> {
    // Usuários permitidos para teste
    const validUsers: { [key: string]: string } = {
      'calves': 'ca2026@#Totvs',
      'admin': '123456',
      'teste': 'teste',
    };

    const isValid = validUsers[credentials.username] === credentials.password;
    if (!isValid) {
      return throwError(
        () =>
          new HttpErrorResponse({
            error: { message: 'Usuário ou senha inválidos' },
            status: 401,
            statusText: 'Unauthorized',
          })
      );
    }

    const response: LoginResponse = {
      token: this.generateMockToken(credentials.username),
      user: {
        username: credentials.username,
        role: 'user',
      },
    };

    return of(response).pipe(
      delay(500), // Simular latência de rede
      tap((mockResponse) => {
        localStorage.setItem('mock_auth', 'true');
        this.setToken(mockResponse.token);
        console.log('[AuthService] ✅ Mock Login autorizado para', credentials.username);
      }),
      catchError((error) => {
        console.error('[AuthService] ❌ Mock Login falhou:', error);
        return throwError(() => error);
      })
    );
  }

  /**
   * Gera um token mock (base64)
   */
  private generateMockToken(username: string): string {
    const header = btoa(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
    const payload = btoa(
      JSON.stringify({
        sub: username,
        username: username,
        role: 'user',
        iat: Math.floor(Date.now() / 1000),
        exp: Math.floor(Date.now() / 1000) + 86400,
      })
    );
    const signature = btoa('fake-' + username + '-' + Date.now());
    return `${header}.${payload}.${signature}`;
  }

  /**
   * Faz logout removendo o token
   */
  logout(): void {
    console.log('[AuthService] Logout realizado');
    localStorage.removeItem('mock_auth');
    this.clearToken();
    this.tokenSubject.next(null);
  }

  /**
   * Verifica se o usuário está autenticado
   */
  isAuthenticated(): boolean {
    return !!this.getToken();
  }

  /**
   * Obtém o token armazenado
   */
  getToken(): string | null {
    return (
      localStorage.getItem('auth_token') ||
      sessionStorage.getItem('auth_token')
    );
  }

  /**
   * Armazena o token no localStorage
   */
  private setToken(token: string): void {
    localStorage.setItem('auth_token', token);
    this.tokenSubject.next(token);
  }

  /**
   * Remove o token do armazenamento
   */
  private clearToken(): void {
    localStorage.removeItem('auth_token');
    sessionStorage.removeItem('auth_token');
  }

  /**
   * Método auxiliar para login manual (útil para testes)
   */
  static setTokenManually(token: string): void {
    localStorage.setItem('auth_token', token);
    console.log('[AuthService] Token definido manualmente');
    console.log('[AuthService] Execute: location.reload()');
  }
}
