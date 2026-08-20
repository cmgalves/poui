import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import { Router } from '@angular/router';
import { PoNotificationService } from '@po-ui/ng-components';

import { AuthService } from '../../services/auth.service';
import { ProtheusDetectorService } from '../../services/protheus-detector.service';

@Component({
  selector: 'app-login',
  templateUrl: './login.component.html',
  styleUrls: ['./login.component.css'],
  standalone: false,
})
export class LoginComponent implements OnInit {
  username = '';
  password = '';
  isLoading = false;

  constructor(
    private authService: AuthService,
    private protheuDetector: ProtheusDetectorService,
    private notification: PoNotificationService,
    private router: Router,
    private cdr: ChangeDetectorRef
  ) {}

  ngOnInit(): void {
    // Garante inicialização de token/marcadores vindos da URL/contexto Protheus.
    this.protheuDetector.initializeFromUrl();

    // Se já está autenticado ou veio de dentro do Protheus, não exibe login.
    if (
      this.authService.isAuthenticated() ||
      this.protheuDetector.isAccessingFromProtheus()
    ) {
      this.router.navigate(['/dashboard']);
    }
  }

  login(): void {
    if (!this.validateForm()) {
      return;
    }

    this.isLoading = true;
    this.cdr.markForCheck();

    this.authService
      .login({ username: this.username, password: this.password })
      .subscribe({
        next: () => {
          this.notification.success('Login realizado com sucesso!');
          this.protheuDetector.markAsProtheusAccess();
          // Usar setTimeout para evitar ExpressionChangedAfterItHasBeenCheckedError
          setTimeout(() => {
            this.router.navigate(['/dashboard']);
          }, 500);
        },
        error: (error) => {
          console.error('Erro ao fazer login:', error);
          this.notification.error(this.getErrorMessage(error));
          // Resetar isLoading após o erro
          setTimeout(() => {
            this.isLoading = false;
            this.cdr.markForCheck();
          }, 100);
        },
      });
  }

  private validateForm(): boolean {
    if (!this.username.trim()) {
      this.notification.warning('Digite seu usuário');
      return false;
    }

    if (!this.password.trim()) {
      this.notification.warning('Digite sua senha');
      return false;
    }

    return true;
  }

  private getErrorMessage(error: any): string {
    console.error('[LoginComponent] Erro completo:', error);
    
    if (error?.error?.message) {
      return error.error.message;
    }
    if (error?.status === 0) {
      console.error('[LoginComponent] ❌ Erro de conexão - Servidor não está respondendo');
      return 'Erro de conexão. Verifique se o servidor está rodando em http://localhost:4044';
    }
    if (error?.status === 401) {
      return 'Usuário ou senha inválidos';
    }
    if (error?.status === 404) {
      console.error('[LoginComponent] ❌ Endpoint não encontrado - /api/auth/login retorna 404');
      return 'Endpoint de login não encontrado no servidor';
    }
    if (error?.status === 500) {
      return 'Erro interno do servidor. Contate o administrador.';
    }
    
    return 'Erro ao fazer login. Tente novamente.';
  }
}
