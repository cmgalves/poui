# Sistema de Autenticação - Login Protheus vs Navegador

## 🔐 Como Funciona

A aplicação agora detecta automaticamente se está sendo acessada:

### 1️⃣ **De dentro do Protheus** (Item de Menu)

- ✅ Protheus é responsável pela autenticação
- ✅ Token é passado automaticamente
- ✅ Login NÃO é mostrado
- ✅ Acesso direto às funcionalidades

### 2️⃣ **Direto do Navegador** (Acesso Externo)

- ❌ Requer autenticação local
- ❌ Tela de login é exibida
- ❌ Usuário precisa fazer login
- ✅ Token é armazenado em `localStorage`

---

## 🔧 Integração com Protheus (Para o Backend)

### Opção A: Via URL Parameter

```url
http://localhost:4200/cadastroTabelas?token=seu_token_jwt_aqui
```

O sistema detectará automaticamente e marcará como acesso Protheus.

### Opção B: Via Header Authorization

Se o Protheus estiver chamando via iframe ou redirect:

```
GET /cadastroTabelas
Authorization: Bearer seu_token_jwt_aqui
```

O interceptor enviará o token para `/api/zx5`.

### Opção C: Marcar Acesso Manualmente

Se o Protheus passar um parâmetro customizado:

```typescript
// No arquivo login.component.ts, adicione após autenticar:
if (urlParams.get('from') === 'protheus') {
  this.protheuDetector.markAsProtheusAccess();
}
```

---

## 📝 Flow Detalhado

### Acesso do Protheus 🔓

```
Protheus Menu Item
    ↓
Abre URL com token (ou sessionStorage já marcado)
    ↓
AuthGuard verifica: isAuthenticated() || isAccessingFromProtheus()
    ↓
✅ PERMITE → Acessa dashboard/funcionalidades direto
```

### Acesso do Navegador 🔒

```
Browser (http://localhost:4200)
    ↓
AuthGuard: sem token, sem marcador Protheus
    ↓
❌ BLOQUEIA → Redireciona para /login
    ↓
Usuário faz login (credenciais)
    ↓
AuthService armazena token em localStorage
    ↓
✅ PERMITE → Acessa funcionalidades
```

---

## 🧪 Testando Localmente

### Teste 1: Login Manual

```javascript
// No console do navegador:
localStorage.setItem('auth_token', 'seu_token_aqui');
location.reload();
```

### Teste 2: Simular Protheus

```javascript
// No console do navegador:
sessionStorage.setItem('protheus_access', 'true');
location.reload();
```

### Teste 3: Login via Formulário

1. Acesse http://localhost:4200/login
2. Digite credenciais
3. Clique "Entrar"
4. Token é salvo automaticamente

---

## 📂 Arquivos Criados/Modificados

| Arquivo                        | Função                                    |
| ------------------------------ | ----------------------------------------- |
| `login.component.ts`           | Componente de login com formulário        |
| `login.component.html`         | Template PO-UI para login                 |
| `auth.guard.ts`                | Guard que protege rotas                   |
| `protheus-detector.service.ts` | Detecta se é acesso Protheus ou navegador |
| `auth.service.ts`              | Gerencia autenticação e token             |
| `auth.interceptor.ts`          | Adiciona token nas requisições HTTP       |
| `app-routing-module.ts`        | Define rotas com proteção                 |
| `app.ts`                       | Esconde menu na página de login           |
| `app.html`                     | Condiciona exibição de menu               |

---

## ⚠️ Pontos Importantes

1. **Token do Protheus vs Navegador**
   - Protheus: armazenado via parâmetro URL ou sessionStorage
   - Navegador: armazenado em localStorage após login

2. **Detecção Automática**
   - Se AuthService detects token válido → Permite acesso
   - Se ProtheusDetector identifica acesso Protheus → Permite acesso
   - Senão → Redireciona para login

3. **URLs Protegidas**
   - `/dashboard` - Requer autenticação
   - `/cadastroTabelas` - Requer autenticação
   - `/login` - Acessível sem autenticação

4. **Logout**
   - Chamar `authService.logout()` para remover token
   - Chamar `protheuDetector.clearProtheusAccess()` para limpar marcador Protheus

---

## 🚀 Próximas Ações

1. **Backend** deve implementar endpoint `/api/auth/login`
   - Receba: `{ username, password }`
   - Retorne: `{ token: 'jwt_token_aqui' }`

2. **Protheus** deve integrar:
   - Passar token via URL ou header quando abrir a aplicação
   - Ou marcar `sessionStorage.setItem('protheus_access', 'true')`

3. **Testes** antes de colocar em produção:
   - Testar login local
   - Testar acesso direto (sem token) → deve redirecionar
   - Testar simulação Protheus via sessionStorage
