# Solução do erro 401 (Unauthorized)

## O Problema

A requisição POST para `/api/zx5` está retornando **401 (Unauthorized)** porque o token de autenticação não está sendo enviado.

## Soluções Disponíveis

### Opção 1: Usar o AuthService para fazer Login (Recomendado)

Se sua aplicação tem um endpoint de login em `/api/auth/login`:

```typescript
import { AuthService } from './services/auth.service';

constructor(private authService: AuthService) {}

fazerLogin() {
  this.authService.login({
    username: 'seu_usuario',
    password: 'sua_senha'
  }).subscribe({
    next: (response) => {
      console.log('Login bem-sucedido!');
      // Agora o token está armazenado e será enviado automaticamente
    },
    error: (error) => {
      console.error('Erro ao fazer login:', error);
    }
  });
}
```

### Opção 2: Definir o Token Manualmente (Para Testes/Debug)

No **console do navegador** (F12 → Console), execute:

```javascript
// Copie e cole seu token aqui:
localStorage.setItem('auth_token', 'seu_token_jwt_aqui');

// Depois recarregue a página:
location.reload();
```

Ou use o método auxiliar do AuthService:

```javascript
// No console do navegador:
AuthService.setTokenManually('seu_token_aqui');
location.reload();
```

### Opção 3: Se o Protheus/Backend Usa Outro Tipo de Autenticação

Modifique o `auth.interceptor.ts` para enviar a autenticação no formato esperado:

```typescript
// Exemplo para Bearer Token (atual):
Authorization: `Bearer ${token}`

// Exemplo para Basic Auth:
Authorization: `Basic ${btoa(username + ':' + password)}`

// Exemplo para Custom Header:
'X-Auth-Token': token
```

## Verificação

1. Abra o **DevTools do navegador** (F12)
2. Vá para a aba **Console**
3. O interceptor vai mostrar uma mensagem indicando se o token foi encontrado
4. No **Network**, verifique se o header `Authorization` está sendo enviado

## Próximo Passo

Compartilhe como a autenticação é feita no seu backend (qual endpoint, qual formato de resposta) para eu criar uma solução completa! 🔐
