# Debug - Erro ao Fazer Login

## 🔍 Passos para Diagnosticar o Erro

### 1. Verificar se o Servidor está Rodando

O proxy está configurado para redirecionar para: `http://localhost:4044/rest/cfgzx5api`

```powershell
# No PowerShell, teste se o servidor está acessível:
Test-NetConnection -ComputerName localhost -Port 4044

# Ou abra no navegador:
http://localhost:4044
```

### 2. Abrir DevTools do Navegador

1. Pressione **F12** ou **Ctrl+Shift+I**
2. Vá para a aba **Console**
3. Tente fazer login novamente
4. Procure por mensagens `[AuthService]` ou `[LoginComponent]`

### 3. Verificar Requisição HTTP

1. No DevTools, vá para aba **Network**
2. Tente fazer login
3. Procure pela requisição **POST api/auth/login** ou a URL redirecionada
4. Clique nela e verifique:
   - **Status**: deve ser 200 (sucesso) ou outro status indicando o erro
   - **Response**: o que o servidor respondeu

## 📋 Possíveis Erros e Soluções

### Erro: "Erro de conexão. Verifique se o servidor está rodando em http://localhost:4044"

**Causa**: O servidor não está respondendo na porta 4044

**Solução**:

1. Certifique-se de que o backend está rodando
2. Confirme a porta correta (4044? 8080? outra?)
3. Edite `proxy.conf.json` se a porta estiver errada:

```json
{
  "/api": {
    "target": "http://localhost:PORTA_CORRETA/rest/cfgzx5api",
    "secure": false,
    "changeOrigin": true,
    "logLevel": "debug"
  }
}
```

4. Reinicie o ng serve

---

### Erro: "Endpoint de login não encontrado no servidor"

**Causa**: A URL completa não existe

**O que está sendo chamado**:

```
POST http://localhost:4044/rest/cfgzx5api/auth/login
```

**Soluções**:

1. Verifique se o endpoint existe no seu backend
2. Se a URL é diferente, edite [auth.service.ts](src/app/services/auth.service.ts):

```typescript
export class AuthService {
  private readonly apiUrl = '/api/auth';  // Edite aqui se necessário
```

Exemplos:

- Se é `/api/login` (sem /auth):

  ```typescript
  private readonly apiUrl = '/api';
  // Depois chame: `${this.apiUrl}/login`
  ```

- Se é um endpoint completamente diferente:
  ```typescript
  private readonly apiUrl = '/api/meu-endpoint-de-autenticacao';
  ```

---

### Erro: "Usuário ou senha inválidos" (401)

**Causa**: As credenciais estão erradas

**Solução**:

1. Confirme o usuário e senha corretos
2. Se precisar de testes, use credenciais de teste conhecidas

---

### Erro na Console: CORS

```
Access to XMLHttpRequest at 'http://localhost:4044/...' from origin 'http://localhost:4200'
has been blocked by CORS policy
```

**Causa**: Servidor não permite requisições do frontend

**Solução**: O `proxy.conf.json` já está configurado para contornar isso:

```json
"changeOrigin": true
```

Se o erro persiste, o backend precisa estar configurado com CORS correto.

---

## 🧪 Teste Rápido (Sem Servidor Real)

Se o servidor real ainda não está pronto, você pode simular um login:

### No console do navegador (F12):

```javascript
// Armazene um token fictício
localStorage.setItem('auth_token', 'fake_token_for_testing');
sessionStorage.setItem('protheus_access', 'true');

// Recarregue a página
location.reload();
```

Isso vai permitir acessar a aplicação sem fazer login de verdade.

---

## 📝 Informações Importantes

| Item                | Valor                                                                |
| ------------------- | -------------------------------------------------------------------- |
| **Frontend**        | http://localhost:4200                                                |
| **Backend**         | http://localhost:4044/rest/cfgzx5api                                 |
| **Proxy Config**    | [proxy.conf.json](proxy.conf.json)                                   |
| **Auth Service**    | [src/app/services/auth.service.ts](src/app/services/auth.service.ts) |
| **Login Component** | [src/app/pages/login/](src/app/pages/login/)                         |

---

## ✅ Checklist para Resolver

- [ ] Servidor backend está rodando em localhost:4044?
- [ ] Endpoint `/rest/cfgzx5api/auth/login` existe?
- [ ] Credenciais estão corretas?
- [ ] DevTools mostra qual erro específico?
- [ ] Proxy está apontando para a porta correta?
- [ ] AuthService está apontando para o endpoint correto?

**Compartilhe o erro exato do console (F12 → Console) e poderei ajudar! 🔍**
