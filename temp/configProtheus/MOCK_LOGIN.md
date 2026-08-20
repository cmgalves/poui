# ⚠️ Mock Login - Configuração e Uso

## 🛈 O Que É Isto?

Como o endpoint `/api/auth/login` não está implementado no servidor (localhost:4044), foi criado um **sistema de Mock Login** para permitir testes locais da aplicação.

---

## 🧪 Como Usar o Mock Login

### Credenciais Válidas (Teste)

Configure no arquivo [auth.service.ts](src/app/services/auth.service.ts) - linha 58:

```javascript
const validUsers: { [key: string]: string } = {
  'calves': '123',           // ✅ Username: calves | Senha: 123
  'admin': '123456',         // ✅ Username: admin  | Senha: 123456
  'teste': 'teste',          // ✅ Username: teste  | Senha: teste
};
```

**Teste agora com qualquer uma dessas credenciais!**

---

## 🔴 Como Remover o Mock (Quando Backend Estiver Pronto)

### Passo 1: Implementar o Endpoint no Backend

Seu backend em `http://localhost:4044/rest/cfgzx5api` deve implementar:

```
POST /rest/cfgzx5api/auth/login

Body (JSON):
{
  "username": "seu_usuario",
  "password": "sua_senha"
}

Response (JSON):
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": {
    "username": "seu_usuario",
    "role": "user"
  }
}
```

### Passo 2: Desabilitar o Mock

Em [auth.service.ts](src/app/services/auth.service.ts) - **Linha 27**:

**De:**

```typescript
private readonly USE_MOCK_LOGIN = true;  // 🔴 Mock ativado
```

**Para:**

```typescript
private readonly USE_MOCK_LOGIN = false;  // ✅ Backend real
```

### Passo 3: Teste

Reinicie o servidor (`ng serve`) e teste novamente com credenciais reais.

---

## 📝 Status Atual

| Item              | Status                | Ação                                            |
| ----------------- | --------------------- | ----------------------------------------------- |
| **Mock Login**    | ✅ Ativado            | Remover quando backend ficar pronto             |
| **Endpoint Real** | ❌ Não Implementado   | Implementar em `localhost:4044`                 |
| **URL do Proxy**  | ✅ Configurada        | `/api` → `http://localhost:4044/rest/cfgzx5api` |
| **Aplicação**     | ✅ Pronta para Testes | Pode testar com mock                            |

---

## 🔍 Depuração

Se o login não funcionar mesmo com mock:

1. **Abra DevTools** (F12 → Console)
2. **Procure por logs** `[AuthService]`
3. Verifique se mostra: `🔴 MOCK (Backend não pronto)` ou `✅ Real`
4. Se for Mock, deve aparecer: `✅ Mock Login autorizado para <username>`

---

## 📌 Checklist

- [ ] Mock Login está funcionando com credenciais de teste
- [ ] Consegue acessar o Dashboard após login
- [ ] Console mostra `🔴 MOCK` (indicando que está usando mock)
- [ ] Aguardando implementação do backend
- [ ] Quando backend ficar pronto, alterar `USE_MOCK_LOGIN` para `false`
- [ ] Testar com endpoint real

---

## ❓ Dúvidas

**P: Quando remover o mock?**  
R: Quando o backend implementar e disponibilizar o endpoint `/rest/cfgzx5api/auth/login` real.

**P: O que fazer com as credenciais de teste?**  
R: São apenas para desenvolvimento. Substitua `validUsers` com as credenciais reais quando for usar em produção.

**P: Preciso seguir exatamente esse formato de resposta?**  
R: Sim! O backend deve retornar `{ token: "...", user: { username: "...", role: "..." } }`

---

**Tente fazer login agora!** 🚀  
Credencial padrão: `admin` / `123456`
