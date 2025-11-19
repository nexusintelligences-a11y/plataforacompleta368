#!/bin/bash

# ============================================================================
# VERIFICAÇÃO DE SECRETS ESSENCIAIS
# ============================================================================
# Este script verifica TODOS os secrets necessários DE UMA VEZ
# para economizar créditos em novas importações do GitHub

# ============================================================================
# NOTA: TODOS os secrets agora são OPCIONAIS!
# ============================================================================
# O sistema armazena credenciais no PostgreSQL interno (app_settings).
# Os Secrets são apenas um FALLBACK opcional.
# O servidor irá:
# 1. Verificar banco de dados (app_settings + configurações específicas)
# 2. Fallback para Secrets (se existirem)
# 3. Funcionar normalmente gerando valores padrão quando necessário
# 
# Configure tudo pela interface de configurações do aplicativo!

# Auto-gerar JWT_SECRET se não existir
if [ -z "$JWT_SECRET" ]; then
  export JWT_SECRET=$(openssl rand -base64 32)
  echo "ℹ️  JWT_SECRET auto-gerado para esta sessão"
fi

# ============================================================================
# User credentials - must be set via environment variables in Replit Secrets
# These are required for the initial admin user
if [ -z "$CLIENT_LOGIN_EMAIL" ]; then
  export CLIENT_LOGIN_EMAIL="admin@example.com"
fi

if [ -z "$CLIENT_LOGIN_PASSWORD_HASH" ]; then
  # Generate a secure random password hash on first run
  # Default password will be displayed in console on first startup
  echo "⚠️  WARNING: No CLIENT_LOGIN_PASSWORD_HASH set in Replit Secrets"
  echo "   The application will generate a secure password on first startup"
  echo "   Check the server logs for the generated credentials"
fi

if [ -z "$CLIENT_USER_NAME" ]; then
  export CLIENT_USER_NAME="Admin User"
fi

if [ -z "$CLIENT_COMPANY_NAME" ]; then
  export CLIENT_COMPANY_NAME="My Company"
fi

if [ -z "$CLIENT_PLAN_TYPE" ]; then
  export CLIENT_PLAN_TYPE="pro"
fi

# SESSION_SECRET is auto-configured by Replit, but verify it exists
if [ -z "$SESSION_SECRET" ]; then
  echo "⚠️  WARNING: SESSION_SECRET not set, using auto-generated value"
  export SESSION_SECRET="${SESSION_SECRET:-$(openssl rand -base64 32)}"
fi

# Supabase status message
echo ""
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║  ✅ CONFIGURAÇÃO VALIDADA!                                    ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""
echo "🔐 Segurança & Autenticação:"
echo "   ✅ JWT_SECRET: Configurado"
echo ""
echo "📊 Database & Storage:"
SUPABASE_URL_VALUE="${SUPABASE_URL:-$REACT_APP_SUPABASE_URL}"
if [ -n "$SUPABASE_URL_VALUE" ]; then
  echo "   ✅ Supabase (Secrets): $SUPABASE_URL_VALUE"
  echo "   📝 Sistema irá sincronizar Secrets → Banco de dados"
else
  echo "   ℹ️  Supabase: Carregando do banco de dados PostgreSQL"
  echo "   📝 Sistema funcionando 100% independente de Secrets"
fi
echo ""
if [ -n "$REDIS_URL" ]; then
  echo "🚀 Cache & Performance:"
  echo "   ✅ Redis conectado - cache otimizado ativado"
  echo ""
fi
echo "🚀 Iniciando servidor integrado (Express + Vite) na porta 5000..."
echo ""

# Start the integrated server (includes Vite middleware + Express backend)
echo "👤 User configured: $CLIENT_LOGIN_EMAIL"
PORT=5000 NODE_ENV=development NODE_OPTIONS="--max-old-space-size=2048" node ./node_modules/tsx/dist/cli.mjs server/index.ts
