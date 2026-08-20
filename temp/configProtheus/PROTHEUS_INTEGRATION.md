# Integração com Protheus - Exemplos

## 📌 Como o Protheus Deve Chamar a Aplicação

### Exemplo 1: Menu Item no Protheus (.PRW)

```prw
// Na classe ou função que abre o item de menu:
// Assumindo que o Protheus já tem um token/sessão

User Function ABRIRCONFIG()
    Local cToken := FWGetToken()  // Obter token do Protheus
    Local cUrl := "http://localhost:4200"

    // Armazenar token na sessão antes de chamar
    // Isso será passado para a aplicação

    // Opção A: Passar token via URL
    cUrl += "?token=" + Encode64(cToken)

    // Opção B: Abrir em navegador (IE.EXE ou PoUI)
    ShellExecute(cUrl,,,1)

Return Nil
```

### Exemplo 2: Via API REST do Protheus

```prw
// Se estiver usando BA (Business Automation) ou Data API Builder:

User Function AuthWithToken()
    Local cUrl := "http://localhost:4200/dashboard"
    Local cToken := FWGetToken()  // Token do Protheus

    // Headers que serão enviados
    Local aHeaders := {;
        "Authorization: Bearer " + cToken,;
        "Content-Type: application/json"
    }

    // O interceptor da aplicação receberá esse token
    ShellExecute(cUrl,,,1)

Return Nil
```

### Exemplo 3: Via iframe (se embutida no Protheus)

```html
<!-- Dentro de um HTML do Protheus -->
<iframe src="http://localhost:4200/dashboard" style="width:100%; height:100%; border:none;">
</iframe>

<script>
  // Antes de carregar o iframe, armazene o token
  sessionStorage.setItem('auth_token', 'token_do_protheus_aqui');
  sessionStorage.setItem('protheus_access', 'true');
</script>
```

---

## 🔑 Como Obter o Token no Protheus

### Método 1: FWGetToken()

```prw
// Se usando TOTVS.Framework
cMyToken := FWGetToken()
```

### Método 2: Buscar da sessão do usuário

```prw
cMyToken := GetFWToken()  // Função customizada
// ou
cMyToken := GetSessionId()  // ID da sessão
```

### Método 3: Gerar JWT no Backend Protheus

```prw
// Usar uma biblioteca Protheus que gera JWT
#include "protheus.ch"

User Function GenerateJWT()
    Local cSecret := "sua_chave_secreta_aqui"
    Local cPayload := '{"user":"' + GetUser() + '"'
    cPayload += ',"timestamp":"' + DToC(Date()) + '"}'

    // Usar função que gera JWT
    Local cToken := GenerateJWTToken(cPayload, cSecret)

Return cToken
```

---

## 🔗 URLs de Acesso Recomendadas

### Acesso com Token via URL

```
http://localhost:4200/dashboard?token=eyJhbGciOiJIUzI1NiIs...
```

### Acesso direto (para Protheus que já controla auth)

```
http://localhost:4200/dashboard
```

### Acesso com parâmetro customizado

```
http://localhost:4200/dashboard?from=protheus&user=seu_usuario
```

---

## 🧪 Teste Rápido (Sem Protheus)

### No console JavaScript do navegador:

```javascript
// Simular acesso do Protheus
sessionStorage.setItem('auth_token', 'fake_token_12345');
sessionStorage.setItem('protheus_access', 'true');
location.href = 'http://localhost:4200/dashboard';
```

### Ou simular login normal:

```javascript
// Token fictício para teste
localStorage.setItem('auth_token', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...');
location.reload();
```

---

## 📋 Checklist de Integração

- [ ] Protheus obtém token da sessão do usuário
- [ ] Protheus passa token via URL ou header
- [ ] Backend valida token e responde com dados
- [ ] Aplicação recebe token e armazena
- [ ] AuthGuard verifica autenticação
- [ ] Interceptor adiciona token nas requisições
- [ ] API `/api/zx5` retorna sucesso com token válido
- [ ] Logout limpa token e sessionStorage

---

## 🚨 Troubleshooting

### Problema: Sempre vai para login mesmo acessando do Protheus

**Solução:** Certifique-se de que:

1. O token está sendo armazenado em `localStorage` ou `sessionStorage`
2. Ou `sessionStorage.setItem('protheus_access', 'true')` está sendo executado
3. URL contém `?token=...` ou `?from=protheus`

### Problema: 401 Unauthorized ao salvar

**Solução:**

1. Verifique se o token está sendo enviado no header `Authorization`
2. Confirme se o token é válido no backend
3. Veja console para logs do `AuthInterceptor`

### Problema: Logout não funciona

**Solução:**

1. Chame `this.authService.logout()` em vez de apenas remover localStorage
2. Chame `this.protheuDetector.clearProtheusAccess()` também
