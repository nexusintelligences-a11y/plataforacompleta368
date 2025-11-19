# 🔄 WhatsApp Auto-Sync Setup - Sistema de Sincronização Automática de Etiquetas

## 📋 Visão Geral

Este documento explica como funciona o sistema de sincronização automática de etiquetas WhatsApp com Supabase e como configurá-lo após exportar/importar o projeto do GitHub.

**✅ Sistema 100% Automático**: Após configurar as credenciais, o sistema funciona automaticamente sem intervenção manual.

---

## 🎯 Como Funciona a Sincronização Automática

### Fluxo Completo

```
1. Usuário preenche formulário
   ↓ (salvo no Supabase: form_submissions)
   
2. Sistema detecta nova submission (polling a cada 60 segundos)
   ↓
   
3. Sistema normaliza dados
   - Telefone: "31991335259" → "+5531991335259"
   - Status: passed=false → qualificationStatus="rejected"
   ↓
   
4. Sistema cria/atualiza lead no PostgreSQL local
   - Tabela: leads
   - Com telefone normalizado
   ↓
   
5. Sistema atribui etiqueta WhatsApp automaticamente
   - Match por formStatus + qualificationStatus
   - 3 níveis de prioridade (exato, parcial, fallback)
   ↓
   
6. Frontend exibe etiqueta colorida
   - Badge ao lado do contato
   - Atualização em tempo real
```

### Intervalo de Sincronização

- **Padrão**: 60 segundos (1 minuto)
- **Customizável**: Variável de ambiente `FORM_SYNC_INTERVAL_MINUTES`
- **Background**: Processo assíncrono que não bloqueia o servidor

---

## 🏷️ Etiquetas Disponíveis e Suas Cores

### 7 Etiquetas Padrão

| Etiqueta | Cor | HSL | Quando é usada |
|----------|-----|-----|----------------|
| **Contato inicial** | ⚪ Cinza | `hsl(0, 0%, 60%)` | Nenhum formulário enviado |
| **Formulário incompleto** | 🟡 Amarelo | `hsl(45, 100%, 51%)` | Formulário iniciado mas não concluído |
| **Aprovado formulário** | 🟢 Verde | `hsl(142, 71%, 45%)` | Formulário concluído + pontuação aprovada |
| **Reprovado formulário** | 🔴 Vermelho | `hsl(0, 84%, 60%)` | Formulário concluído + pontuação reprovada |
| **Reunião pendente** | 🟠 Laranja | `hsl(24, 100%, 50%)` | Reunião precisa ser agendada |
| **Reunião marcada** | 🔵 Azul | `hsl(217, 91%, 60%)` | Reunião já agendada |
| **Consultor** | 🟣 Roxo | `hsl(262, 52%, 47%)` | Lead qualificado como consultor |

### Sistema de Matching (3 Níveis)

#### Nível 1: Match Exato (Prioridade Alta)
```
formStatus + qualificationStatus = Etiqueta Específica

Exemplos:
- "completed" + "approved"  → 🟢 Aprovado formulário
- "completed" + "rejected"  → 🔴 Reprovado formulário
- "sent" + "pending"        → 🟠 Reunião pendente
```

#### Nível 2: Match Parcial (Prioridade Média)
```
Apenas formStatus (qualificationStatus = null)

Exemplos:
- "incomplete" + null → 🟡 Formulário incompleto
- "sent" + null       → 🟡 Formulário enviado
```

#### Nível 3: Fallback Padrão (Prioridade Baixa)
```
Nenhuma correspondência encontrada

- Qualquer caso → ⚪ Contato inicial
```

---

## 🔐 Como Adicionar Credenciais

### 1. Credenciais Supabase (Obrigatório para sincronização)

**Onde configurar**: Secrets do Replit ou variáveis de ambiente

```bash
REACT_APP_SUPABASE_URL=https://seu-projeto.supabase.co
REACT_APP_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Como obter:**
1. Acesse [supabase.com](https://supabase.com)
2. Faça login no seu projeto
3. Vá em Settings → API
4. Copie:
   - Project URL → `REACT_APP_SUPABASE_URL`
   - Anon/Public Key → `REACT_APP_SUPABASE_ANON_KEY`

**Onde adicionar no Replit:**
1. Clique no ícone de 🔒 (Secrets)
2. Adicione as duas variáveis acima
3. Reinicie o servidor

### 2. Evolution API (Obrigatório para exibir no WhatsApp)

**Onde configurar**: Interface web em `/configuracoes`

```
Evolution API URL: https://sua-api.evolution.com
Evolution API Key: sua-chave-aqui
Instance Name: nome-da-instancia
```

**Como obter:**
1. Acesse seu painel da Evolution API
2. Copie a URL base da API
3. Gere uma API Key (se ainda não tiver)
4. Anote o nome da sua instância WhatsApp

**Como configurar:**
1. Acesse `http://localhost:5000/configuracoes` (ou seu domínio)
2. Preencha os campos:
   - **Evolution API URL**
   - **Evolution API Key**
   - **Instance Name**
3. Clique em "Salvar"

---

## ✅ Verificação Pós-Configuração

### Logs que Você Deve Ver no Startup

```bash
# 1. Criação das labels
✅ [SEED] 7 labels padrão criadas com sucesso!

# 2. Conexão com Supabase
✅ Supabase configurado: https://seu-projeto.supabase.co

# 3. Sincronização inicial
📊 3 submissions encontradas - sincronizando...
✅ Sincronização automática concluída: 3 leads sincronizados

# 4. Background jobs iniciados
✅ Todas as filas de background jobs inicializadas
🚀 Automação de detecção de novos clientes iniciada
⏰ [FormSync] Sincronização automática iniciada - verificação a cada 60 segundos
```

### Testar via API

```bash
# Ver todos os leads com etiquetas
curl http://localhost:5000/api/leads/whatsapp-status

# Forçar sincronização manual
curl -X POST http://localhost:5000/api/whatsapp-complete/sync-labels-manual

# Ver etiquetas disponíveis
curl http://localhost:5000/api/whatsapp/labels
```

---

## 🔘 Sincronização Manual

### Endpoint Disponível

**POST** `/api/whatsapp-complete/sync-labels-manual`

**Descrição**: Força uma sincronização imediata de todas as submissions do Supabase para leads com etiquetas.

**Resposta de Sucesso**:
```json
{
  "success": true,
  "message": "Sincronização manual concluída: 15 leads sincronizados com etiquetas",
  "totalSynced": 15,
  "totalErrors": 0,
  "duration": "2.34s",
  "details": [...],
  "timestamp": "2025-11-16T10:30:00.000Z"
}
```

**Uso via cURL**:
```bash
curl -X POST http://localhost:5000/api/whatsapp-complete/sync-labels-manual
```

### Quando Usar a Sincronização Manual

1. **Primeira configuração**: Após adicionar credenciais Supabase
2. **Importação de dados**: Após importar submissions antigas
3. **Troubleshooting**: Quando etiquetas não aparecem automaticamente
4. **Verificação**: Para confirmar que tudo está sincronizado

### Botão de Sincronização Manual (Frontend)

**📌 A SER IMPLEMENTADO NO FRONTEND**

O botão estará disponível em:
- **Página de Configurações** (`/configuracoes`)
- **Dashboard WhatsApp** (na seção de etiquetas)

**Funcionalidade**:
- Clique único para sincronizar tudo
- Feedback visual de progresso
- Notificação de sucesso/erro
- Mostra quantos leads foram sincronizados

**Implementação sugerida**:
```typescript
// Exemplo de código para o botão
const handleManualSync = async () => {
  setLoading(true);
  try {
    const response = await fetch('/api/whatsapp-complete/sync-labels-manual', {
      method: 'POST'
    });
    const data = await response.json();
    
    if (data.success) {
      toast.success(`${data.totalSynced} leads sincronizados!`);
    } else {
      toast.error('Erro na sincronização');
    }
  } catch (error) {
    toast.error('Erro ao conectar com o servidor');
  } finally {
    setLoading(false);
  }
};
```

---

## 📂 Estrutura de Dados

### Tabela Supabase: `form_submissions`

```sql
CREATE TABLE form_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  form_id UUID REFERENCES forms(id),
  contact_phone TEXT NOT NULL,
  contact_name TEXT,
  contact_email TEXT,
  total_score INTEGER DEFAULT 0,
  passed BOOLEAN DEFAULT false,
  answers JSONB,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

### Tabela PostgreSQL Local: `leads`

```sql
CREATE TABLE leads (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  telefone TEXT,
  telefone_normalizado TEXT UNIQUE,
  nome TEXT,
  email TEXT,
  origem TEXT DEFAULT 'formulario',
  form_status TEXT,
  qualification_status TEXT,
  status_qualificacao TEXT,
  pontuacao INTEGER,
  whatsapp_label_id UUID REFERENCES whatsapp_labels(id),
  formulario_concluido BOOLEAN DEFAULT false,
  formulario_concluido_em TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

### Tabela PostgreSQL Local: `whatsapp_labels`

```sql
CREATE TABLE whatsapp_labels (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nome TEXT NOT NULL,
  cor TEXT NOT NULL,
  form_status TEXT,
  qualification_status TEXT,
  ordem INTEGER,
  ativo BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

---

## 🔧 Configurações Avançadas

### Variáveis de Ambiente Opcionais

```bash
# Intervalo de sincronização (padrão: 1 minuto)
FORM_SYNC_INTERVAL_MINUTES=1

# Habilitar/desabilitar sync (padrão: true)
FORM_SYNC_ENABLED=true

# Intervalo de detecção de novos clientes (padrão: 2 minutos)
CLIENT_DETECTION_INTERVAL_MINUTES=2

# Habilitar processamento automático (padrão: true)
AUTOMATION_PROCESSING_ENABLED=true

# Persistir estado da automação (padrão: true)
AUTOMATION_PERSIST_STATE=true

# Máximo de tentativas em caso de erro (padrão: 3)
AUTOMATION_MAX_RETRIES=3
```

### Personalizar Intervalo de Sincronização

**30 segundos**:
```bash
FORM_SYNC_INTERVAL_MINUTES=0.5
```

**2 minutos**:
```bash
FORM_SYNC_INTERVAL_MINUTES=2
```

**5 minutos**:
```bash
FORM_SYNC_INTERVAL_MINUTES=5
```

⚠️ **Atenção**: Intervalos muito curtos (<30s) podem sobrecarregar o Supabase e causar rate limiting.

---

## 🐛 Troubleshooting

### ❌ "Etiquetas não aparecem"

**Causa possível**: Supabase não configurado ou sem dados

**Solução**:
1. Verificar secrets configurados:
   ```bash
   # No console do servidor, deve aparecer:
   ✅ Supabase configurado: https://...
   ```

2. Verificar se há submissions no Supabase:
   ```sql
   SELECT COUNT(*) FROM form_submissions;
   ```

3. Forçar sincronização manual:
   ```bash
   curl -X POST http://localhost:5000/api/whatsapp-complete/sync-labels-manual
   ```

### ❌ "Erro: Connection timeout"

**Causa**: Supabase demorando para responder

**Solução**: O sistema já tem timeout de 5s e tentará novamente em background. Aguarde o próximo ciclo (60s).

### ❌ "Etiqueta errada aparece"

**Causa**: Prioridade de matching

**Solução**: Verificar a lógica de 3 níveis:
1. Match Exato tem prioridade sobre Match Parcial
2. Match Parcial tem prioridade sobre Fallback
3. Se você quer uma etiqueta específica, configure formStatus + qualificationStatus exato

**Exemplo**:
```
Lead: formStatus="completed", qualificationStatus="rejected"

Etiquetas disponíveis:
1. "Reprovado formulário" (completed + rejected) ✅ ESCOLHIDA
2. "Formulário enviado" (completed + null)      ❌ Ignorada
3. "Contato inicial" (not_sent + null)          ❌ Ignorada
```

### ❌ "Sincronização parou de funcionar"

**Causa**: Erro não tratado ou servidor reiniciado

**Solução**:
1. Verificar logs do servidor
2. Reiniciar o servidor
3. Executar sincronização manual

---

## 📚 Arquivos Importantes do Código

| Arquivo | Função |
|---------|--------|
| `server/lib/automationManager.ts` | Gerencia background job de sincronização (60s) |
| `server/formularios/services/leadSync.ts` | Lógica de sincronização e atribuição de etiquetas |
| `server/lib/databaseSeed.js` | Cria 7 etiquetas padrão no startup |
| `server/routes/formularios-complete.ts` | APIs de etiquetas e sincronização manual |
| `server/index.ts` (linha 195-306) | Sincronização no startup |

---

## 💾 Persistência Após Export/Import

### ✅ O que é preservado automaticamente

1. **Código-fonte**: Todos os arquivos `.ts`, `.js`, `.tsx`
2. **Documentação**: Arquivos `.md` na raiz do projeto
3. **Configuração**: `package.json`, `tsconfig.json`, etc.

### ⚠️ O que NÃO é preservado (precisa reconfigurar)

1. **Secrets**: `REACT_APP_SUPABASE_URL` e `REACT_APP_SUPABASE_ANON_KEY`
2. **Banco de dados local**: Tabelas PostgreSQL (leads, whatsapp_labels)
3. **Estado da automação**: `data/automation_state.json`

### 📝 Checklist Pós-Import

- [ ] Adicionar secrets do Supabase no Replit
- [ ] Iniciar servidor (`npm run dev`)
- [ ] Verificar criação das 7 etiquetas padrão
- [ ] Testar conexão com Supabase
- [ ] Executar sincronização manual
- [ ] Configurar Evolution API em `/configuracoes`
- [ ] Verificar que etiquetas aparecem no frontend

**Tempo estimado**: 5-10 minutos

---

## 🎉 Resumo

### 3 Passos para Sistema Funcionar

1. **Adicione credenciais Supabase** nos Secrets
2. **Inicie o servidor** (`npm run dev`)
3. **Pronto!** Sistema sincroniza automaticamente a cada 60 segundos

### Funcionalidades Automáticas

- ✅ Criação de 7 etiquetas padrão
- ✅ Sincronização automática a cada 60 segundos
- ✅ Normalização de telefones
- ✅ Atribuição inteligente de etiquetas (3 níveis)
- ✅ Tolerância a falhas e retry automático
- ✅ Logs detalhados para debugging

### Funcionalidades Manuais Disponíveis

- 🔘 Endpoint de sincronização manual
- 🔧 Configuração via variáveis de ambiente
- 📊 API para consultar etiquetas e leads
- 🎨 Customização de cores e nomes de etiquetas

---

**Documentação Relacionada:**
- [QUICK_START_WHATSAPP_LABELS.md](QUICK_START_WHATSAPP_LABELS.md) - Guia rápido de inicialização
- [WHATSAPP_LABELS_AUTO_SYNC.md](WHATSAPP_LABELS_AUTO_SYNC.md) - Documentação técnica completa

**Última Atualização:** 16 de Novembro de 2025  
**Versão do Sistema:** 2.0 (60 segundos)  
**Status:** ✅ Produção
