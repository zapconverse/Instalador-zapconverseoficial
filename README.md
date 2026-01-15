# 🚀 INSTALADOR ZAPCONVERSE - MULTI-INSTÂNCIA

Sistema completo de instalação e gerenciamento do ZapConverse com suporte a múltiplas instâncias no mesmo servidor.

---

## ⚡ Início Rápido

### 1. Primeira Instalação
```bash
chmod +x install_primaria
./install_primaria
```

### 2. Gerenciar Instâncias
```bash
chmod +x install_instancia
./install_instancia
```

### 3. Opções Disponíveis
- `[0]` Instalar nova instância
- `[1]` Atualizar instância existente
- `[2]` Deletar instância
- `[3]` Bloquear instância
- `[4]` Desbloquear instância
- `[5]` Alterar domínios

---

## 🎯 Características Principais

✅ **Instalação Automatizada**
- Zero configuração manual
- SSL automático via Certbot
- Tudo configurado automaticamente

✅ **Multi-Instância**
- Múltiplos clientes no mesmo servidor
- Isolamento completo entre instâncias
- Gerenciamento individual por PM2

✅ **Tecnologias**
- Node.js 20+
- PostgreSQL com uuid-ossp
- Redis via Docker
- Nginx com WebSocket
- PM2 para processos

✅ **API Oficial WhatsApp (Opcional)**
- Suporte a API oficial do WhatsApp
- Configuração automatizada
- Integração com backend

---

## 📋 Requisitos

- **Sistema Operacional**: Ubuntu 20.04 LTS ou superior
- **Acesso**: Root via SSH
- **Recursos**: Mínimo 2GB RAM, 20GB disco
- **DNS**: Domínios configurados e apontando para o servidor
- **Git**: Token de acesso ao repositório configurado

---

## 📁 Estrutura do Projeto

```
instalador_zapconverse/
│
├── 🔧 Scripts Principais
│   ├── install_primaria          → Primeira instalação
│   ├── install_instancia         → Gerenciamento
│   └── config                    → Configurações (gerado)
│
├── 📚 Bibliotecas (lib/)
│   ├── _backend.sh               → Funções backend
│   ├── _frontend.sh              → Funções frontend
│   ├── _system.sh                → Funções sistema
│   ├── _api_oficial.sh           → Funções API Oficial
│   ├── _inquiry.sh               → Interação usuário
│   └── _error_check.sh           → Validações e logs
│
├── 🎨 Utilitários (utils/)
│   └── _banner.sh                → Banner ASCII
│
├── ⚙️ Variáveis (variables/)
│   ├── _app.sh                   → Configurações da aplicação
│   ├── _fonts.sh                 → Cores e fontes
│   ├── _background.sh            → Backgrounds
│   └── _general.sh               → Variáveis gerais
│
└── 🔌 API Oficial (api_oficial/)
    └── src/                      → Código fonte NestJS
```

---

## 🚀 Exemplo de Instalação

```bash
# 1. Clone ou faça upload do instalador
cd /root
git clone seu-repositorio instalador

# 2. Entre no diretório
cd instalador

# 3. Execute a instalação primária
./install_primaria

# 4. Siga o menu interativo:
# - Opção [0] para instalar
# - Nome da instância: empresa1
# - Conexões WhatsApp: 10
# - Usuários: 5
# - Frontend URL: https://app.empresa1.com
# - Backend URL: https://api.empresa1.com
# - Porta frontend: 3000
# - Porta backend: 8080
# - Porta redis: 6379
# - (Opcional) API Oficial: sim/não

# 5. Aguarde 10-15 minutos

# 6. Acesse: https://app.empresa1.com
# Login: zapconverse123@gmail.com
# Senha: chatbot123
```

---

## 📊 O que é Instalado

### Por Servidor (Uma Vez)
- ✅ Node.js 20+
- ✅ PostgreSQL
- ✅ Docker (para Redis)
- ✅ Nginx
- ✅ Certbot (SSL)
- ✅ PM2 Global
- ✅ Usuário `deploy`
- ✅ Dependências do sistema

### Por Instância
- ✅ Container Redis dedicado (porta única)
- ✅ Banco PostgreSQL dedicado
- ✅ 2 processos PM2 (frontend + backend)
- ✅ Configuração Nginx (2 sites)
- ✅ Certificado SSL
- ✅ Arquivos em `/home/deploy/[instancia]`
- ✅ (Opcional) API Oficial WhatsApp

---

## 🔧 Comandos Úteis

### Verificar Processos
```bash
sudo su - deploy
pm2 list
pm2 monit
```

### Ver Logs
```bash
sudo su - deploy
pm2 logs instancia-backend
pm2 logs instancia-frontend
```

### Restart Manual
```bash
sudo su - deploy
pm2 restart instancia-backend
pm2 restart instancia-frontend
pm2 save
```

### Verificar Nginx
```bash
nginx -t
systemctl status nginx
systemctl restart nginx
```

### Verificar PostgreSQL
```bash
sudo su - postgres
psql -l | grep instancia
```

### Verificar Redis
```bash
docker ps | grep redis
```

---

## 💡 Dicas de Sucesso

### 1. Planejamento de Portas
Use um padrão consistente:
- **Frontend**: 3000, 3001, 3002...
- **Backend**: 8080, 8081, 8082...
- **Redis**: 6379, 6380, 6381...

### 2. Nomenclatura
Use nomes simples e descritivos:
- empresa1, empresa2, cliente1, teste1...
- Evite caracteres especiais

### 3. DNS
Configure os domínios ANTES de instalar:
- Tipo A apontando para o IP do servidor
- Aguarde propagação (pode levar até 24h)

### 4. Backup
Configure backup automático do PostgreSQL:
```bash
# Backup manual
sudo su - postgres
pg_dump instancia > backup_instancia.sql
```

### 5. Monitoramento
Use PM2 para monitorar:
```bash
sudo su - deploy
pm2 monit
```

---

## ⚠️ Solução de Problemas

### PM2 não encontrado
```bash
# Verificar instalação
which pm2
/usr/local/bin/pm2

# Se não encontrar, reinstalar
sudo npm install -g pm2
```

### Erro de porta em uso
```bash
# Ver o que está usando a porta
sudo lsof -i :3000
sudo netstat -tulpn | grep 3000

# Matar processo
sudo kill -9 PID
```

### SSL não funciona
```bash
# Verificar Certbot
sudo certbot certificates

# Renovar manualmente
sudo certbot renew --dry-run
```

### Banco não conecta
```bash
# Verificar PostgreSQL
sudo systemctl status postgresql

# Ver bancos
sudo su - postgres
psql -l
```

---

## 🔐 Credenciais Padrão

**Usuário Master (criado na instalação):**
- Email: `zapconverse123@gmail.com`
- Senha: `chatbot123`
- Perfil: Admin (acesso total)

⚠️ **IMPORTANTE:** Altere a senha após o primeiro login!

---

## 📈 Status do Projeto

- **Versão**: 2.0.0
- **Status**: ✅ Produção
- **Compatibilidade**: Ubuntu 20.04+, Node 20+
- **Última Atualização**: Janeiro 2026
- **Suporte**: Multi-instância + API Oficial

---

## 🆘 Precisa de Ajuda?

### Logs do Instalador
Os logs são salvos em:
```bash
/var/log/instalador_zapconverse_INSTANCIA_DATA.log
```

### Ver último log
```bash
ls -lt /var/log/instalador_zapconverse_* | head -1
cat /var/log/instalador_zapconverse_*.log
```

### PM2 Logs
```bash
sudo su - deploy
pm2 logs --lines 100
```

---

## 📞 Informações

- **Projeto**: Instalador ZapConverse Multi-Instância
- **Versão**: 2.0.0
- **Website**: https://zapconverse.com
- **Suporte**: contato@zapconverse.com
- **Data**: Janeiro 2026

---

**🔥 Dica**: Use portas sequenciais para facilitar o gerenciamento!

**✨ Importante**: Sempre faça backup antes de atualizar ou deletar instâncias!

**🚀 Sucesso**: Configure DNS antes de instalar para evitar problemas!

---

Made with ❤️ by ZapConverse Team
