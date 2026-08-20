import { Injectable } from '@angular/core';
import { Router, CanActivateFn } from '@angular/router';
import { inject } from '@angular/core';

import { AuthService } from './auth.service';
import { ProtheusDetectorService } from './protheus-detector.service';

/**
 * Guard para proteger rotas quando o usuário não está autenticado
 * Se não estiver autenticado e não estiver acessando do Protheus, redireciona para login
 */
export const authGuard: CanActivateFn = (route, state) => {
  const authService = inject(AuthService);
  const protheuDetector = inject(ProtheusDetectorService);
  const router = inject(Router);

  // Garante captura de token/parâmetros no primeiro acesso via Protheus.
  protheuDetector.initializeFromUrl();

  const isAuthenticated = authService.isAuthenticated();
  const isFromProtheus = protheuDetector.isAccessingFromProtheus();

  console.log(`[AuthGuard] isAuthenticated: ${isAuthenticated}`);
  console.log(`[AuthGuard] isFromProtheus: ${isFromProtheus}`);

  // Se está autenticado, permite acesso
  if (isAuthenticated) {
    return true;
  }

  // Se está acessando de dentro do Protheus, permite (Protheus cuida da auth)
  if (isFromProtheus) {
    console.log('[AuthGuard] ✅ Acesso de dentro do Protheus - permitido');
    return true;
  }

  // Caso contrário, redireciona para login
  console.log('[AuthGuard] ❌ Acesso direto do navegador - redirecionando para login');
  router.navigate(['/login'], {
    queryParams: { returnUrl: state.url },
  });

  return false;
};
