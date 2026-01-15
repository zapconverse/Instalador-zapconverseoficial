#!/bin/bash
# 
# system management

#######################################
# verifica e atualiza Node.js para versão 20.x
# Arguments:
#   None
#######################################
system_check_nodejs() {
  print_banner
  printf "${WHITE} 💻 Verificando versão do Node.js...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 1

  # Verificar versão atual do Node.js
  NODE_VERSION=$(node --version 2>/dev/null | cut -d'v' -f2 | cut -d'.' -f1)
  
  if [ -z "$NODE_VERSION" ]; then
    echo ""
    echo -e "${WARNING_COLOR}⚠️  Node.js não encontrado!${RESET_COLOR}"
    echo ""
    log_message "WARNING" "Node.js não instalado"
    NEED_INSTALL=true
  elif [ "$NODE_VERSION" -lt 20 ]; then
    echo ""
    echo -e "${WARNING_COLOR}⚠️  Node.js v${NODE_VERSION} encontrado (Requer v20+)${RESET_COLOR}"
    echo ""
    log_message "WARNING" "Node.js v${NODE_VERSION} incompatível (requer v20+)"
    NEED_INSTALL=true
  else
    echo ""
    echo -e "${SUCCESS_COLOR}✅ Node.js v${NODE_VERSION} OK${RESET_COLOR}"
    echo ""
    log_message "INFO" "Node.js v${NODE_VERSION} compatível"
    NEED_INSTALL=false
  fi

  # Instalar/Atualizar Node.js se necessário
  if [ "$NEED_INSTALL" = true ]; then
    echo ""
    echo -e "${INFO_COLOR}📦 Instalando Node.js 20.x LTS...${RESET_COLOR}"
    echo ""
    
    log_message "INFO" "Iniciando instalação do Node.js 20.x"
    
    # Remover versões antigas do Node.js
    run_with_check "Limpeza de versões antigas do Node.js" \
      "sudo apt-get remove -y nodejs npm"
    
    # Adicionar repositório NodeSource para Node.js 20.x
    run_with_check "Download do script de instalação NodeSource" \
      "curl -fsSL https://deb.nodesource.com/setup_20.x -o /tmp/nodesource_setup.sh"
    
    run_with_check "Configuração do repositório NodeSource" \
      "sudo bash /tmp/nodesource_setup.sh"
    
    # Instalar Node.js 20.x
    run_with_check "Instalação do Node.js 20.x" \
      "sudo apt-get install -y nodejs"
    
    # IMPORTANTE: Limpar cache de comandos do bash para pegar nova versão
    hash -r
    
    # Usar caminho completo para garantir que pegamos a versão correta
    NODE_VERSION=$(/usr/bin/node --version 2>/dev/null | cut -d'v' -f2 | cut -d'.' -f1)
    NPM_VERSION=$(/usr/bin/npm --version 2>/dev/null | cut -d'.' -f1)
    
    # Se ainda não encontrou, tentar sem caminho completo após hash -r
    if [ -z "$NODE_VERSION" ]; then
      NODE_VERSION=$(node --version 2>/dev/null | cut -d'v' -f2 | cut -d'.' -f1)
      NPM_VERSION=$(npm --version 2>/dev/null | cut -d'.' -f1)
    fi
    
    if [ -z "$NODE_VERSION" ] || [ "$NODE_VERSION" -lt 20 ]; then
      error_exit "Falha ao instalar Node.js 20.x. Versão atual: ${NODE_VERSION}" "Instalação Node.js" "1"
    fi
    
    echo ""
    echo -e "${SUCCESS_COLOR}✅ Node.js v${NODE_VERSION} instalado com sucesso!${RESET_COLOR}"
    echo -e "${SUCCESS_COLOR}✅ npm v${NPM_VERSION} instalado com sucesso!${RESET_COLOR}"
    echo ""
    
    log_message "SUCCESS" "Node.js v${NODE_VERSION} e npm v${NPM_VERSION} instalados"
    
    # Atualizar npm para versão mais recente
    echo ""
    echo -e "${INFO_COLOR}📦 Atualizando npm...${RESET_COLOR}"
    echo ""
    
    run_with_check "Atualização do npm" \
      "sudo npm install -g npm@latest"
    
    NPM_VERSION=$(npm --version 2>/dev/null)
    echo ""
    echo -e "${SUCCESS_COLOR}✅ npm v${NPM_VERSION} atualizado!${RESET_COLOR}"
    echo ""
    
    log_message "SUCCESS" "npm v${NPM_VERSION} atualizado"
  fi

  sleep 2
}

#######################################
# creates user
# Arguments:
#   None
#######################################
system_create_user() {
  print_banner
  printf "${WHITE} 💻 Agora, vamos criar o usuário para a instancia...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

  sudo su - root <<EOF
    sudo useradd -m -s /bin/bash -G sudo deploy

  ENCRYPTED_PASS=deploybotmal

  echo "deploy:\${ENCRYPTED_PASS}" | sudo chpasswd
EOF

  sleep 2
}

#######################################
# clones repostories using git
# Arguments:
#   None
#######################################
system_git_clone() {
  print_banner
  printf "${WHITE} 💻 Fazendo download do código ZapConverse...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

  log_message "INFO" "Iniciando clone do repositório Git"

  # Clonar em diretório temporário com verificação
  run_with_check "Clone do repositório Git" \
    "sudo su - deploy -c 'git clone ${link_git} /tmp/zapconverse_temp_${instancia_add}'"

  # Verificar se pasta api_oficial existe
  check_dir_exists "/tmp/zapconverse_temp_${instancia_add}/api_oficial" "Pasta api_oficial no repositório"

  # Criar pasta da instância
  run_with_check "Criação da pasta da instância" \
    "sudo su - deploy -c 'mkdir -p /home/deploy/${instancia_add}'"

  # Copiar backend e frontend do ROOT do repositório
  run_with_check "Cópia do backend" \
    "sudo su - deploy -c 'cp -r /tmp/zapconverse_temp_${instancia_add}/backend /home/deploy/${instancia_add}/'"

  run_with_check "Cópia do frontend" \
    "sudo su - deploy -c 'cp -r /tmp/zapconverse_temp_${instancia_add}/frontend /home/deploy/${instancia_add}/'"

  check_dir_exists "/home/deploy/${instancia_add}/backend" "Pasta backend"
  check_file_exists "/home/deploy/${instancia_add}/backend/package.json" "package.json do backend"

  # Verificar se frontend foi copiado
  check_dir_exists "/home/deploy/${instancia_add}/frontend" "Pasta frontend"
  check_file_exists "/home/deploy/${instancia_add}/frontend/package.json" "package.json do frontend"

  # Limpar pasta temporária
  run_with_check "Limpeza de arquivos temporários" \
    "sudo su - deploy -c 'rm -rf /tmp/zapconverse_temp_${instancia_add}'"

  log_message "SUCCESS" "Clone do repositório concluído com sucesso"

  sleep 2
}

#######################################
# updates system
# Arguments:
#   None
#######################################
system_update() {
  print_banner
  printf "${WHITE} 💻 Vamos atualizar o sistema do ZapConverse...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

  sudo su - root <<EOF
  apt -y update
  sudo apt-get install -y uuid-dev libossp-uuid-dev libxshmfence-dev libgbm-dev wget unzip fontconfig locales gconf-service libasound2 libatk1.0-0 libc6 libcairo2 libcups2 libdbus-1-3 libexpat1 libfontconfig1 libgcc1 libgconf-2-4 libgdk-pixbuf2.0-0 libglib2.0-0 libgtk-3-0 libnspr4 libpango-1.0-0 libpangocairo-1.0-0 libstdc++6 libx11-6 libx11-xcb1 libxcb1 libxcomposite1 libxcursor1 libxdamage1 libxext6 libxfixes3 libxi6 libxrandr2 libxrender1 libxss1 libxtst6 ca-certificates fonts-liberation libappindicator1 libnss3 lsb-release xdg-utils
EOF

  sleep 2
}

#######################################
# delete system
# Arguments:
#   None
#######################################
deletar_tudo() {
  print_banner
  printf "${WHITE} 💻 Vamos deletar o ZapConverse...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

  sudo su - root <<EOF
  docker container rm redis-${empresa_delete} --force
  cd && rm -rf /etc/nginx/sites-enabled/${empresa_delete}-frontend
  cd && rm -rf /etc/nginx/sites-enabled/${empresa_delete}-backend  
  cd && rm -rf /etc/nginx/sites-available/${empresa_delete}-frontend
  cd && rm -rf /etc/nginx/sites-available/${empresa_delete}-backend
  
  sleep 2

  sudo su - postgres
  dropuser ${empresa_delete}
  dropdb ${empresa_delete}
  exit
EOF

sleep 2

sudo su - deploy <<EOF
 rm -rf /home/deploy/${empresa_delete}
 pm2 delete ${empresa_delete}-frontend ${empresa_delete}-backend
 pm2 save
EOF

  sleep 2

  print_banner
  printf "${WHITE} 💻 Remoção da Instancia/Empresa ${empresa_delete} realizado com sucesso ...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

}

#######################################
# bloquear system
# Arguments:
#   None
#######################################
configurar_bloqueio() {
  print_banner
  printf "${WHITE} 💻 Vamos bloquear o ZapConverse...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

sudo su - deploy <<EOF
 pm2 stop ${empresa_bloquear}-backend
 pm2 save
EOF

  sleep 2

  print_banner
  printf "${WHITE} 💻 Bloqueio da Instancia/Empresa ${empresa_bloquear} realizado com sucesso ...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2
}

#######################################
# desbloquear system
# Arguments:
#   None
#######################################
configurar_desbloqueio() {
  print_banner
  printf "${WHITE} 💻 Vamos Desbloquear o ZapConverse...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

sudo su - deploy <<EOF
 pm2 start ${empresa_bloquear}-backend
 pm2 save
EOF

  sleep 2

  print_banner
  printf "${WHITE} 💻 Desbloqueio da Instancia/Empresa ${empresa_desbloquear} realizado com sucesso ...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2
}

#######################################
# alter dominio system
# Arguments:
#   None
#######################################
configurar_dominio() {
  print_banner
  printf "${WHITE} 💻 Vamos Alterar os Dominios do ZapConverse...${GRAY_LIGHT}"
  printf "\n\n"

sleep 2

  sudo su - root <<EOF
  cd && rm -rf /etc/nginx/sites-enabled/${empresa_dominio}-frontend
  cd && rm -rf /etc/nginx/sites-enabled/${empresa_dominio}-backend  
  cd && rm -rf /etc/nginx/sites-available/${empresa_dominio}-frontend
  cd && rm -rf /etc/nginx/sites-available/${empresa_dominio}-backend
EOF

sleep 2

  sudo su - deploy <<EOF
  cd && cd /home/deploy/${empresa_dominio}/frontend
  sed -i "1c\REACT_APP_BACKEND_URL=https://${alter_backend_url}" .env
  cd && cd /home/deploy/${empresa_dominio}/backend
  sed -i "2c\BACKEND_URL=https://${alter_backend_url}" .env
  sed -i "3c\FRONTEND_URL=https://${alter_frontend_url}" .env 
EOF

sleep 2
   
   backend_hostname=$(echo "${alter_backend_url/https:\/\/}")

 sudo su - root <<EOF
  cat > /etc/nginx/sites-available/${empresa_dominio}-backend << 'END'
server {
  server_name $backend_hostname;
  location / {
    proxy_pass http://127.0.0.1:${alter_backend_port};
    proxy_http_version 1.1;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection "Upgrade";
    proxy_set_header Host \$host;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-Proto \$scheme;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_cache_bypass \$http_upgrade;
  }
}
END
ln -s /etc/nginx/sites-available/${empresa_dominio}-backend /etc/nginx/sites-enabled
EOF

sleep 2

frontend_hostname=$(echo "${alter_frontend_url/https:\/\/}")

sudo su - root << EOF
cat > /etc/nginx/sites-available/${empresa_dominio}-frontend << 'END'
server {
  server_name $frontend_hostname;
  location / {
    proxy_pass http://127.0.0.1:${alter_frontend_port};
    proxy_http_version 1.1;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection "Upgrade";
    proxy_set_header Host \$host;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-Proto \$scheme;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_cache_bypass \$http_upgrade;
  }
}
END
ln -s /etc/nginx/sites-available/${empresa_dominio}-frontend /etc/nginx/sites-enabled
EOF

 sleep 2

 sudo su - root <<EOF
  service nginx restart
EOF

  sleep 2

  backend_domain=$(echo "${backend_url/https:\/\/}")
  frontend_domain=$(echo "${frontend_url/https:\/\/}")

  sudo su - root <<EOF
  certbot -m $deploy_email \
          --nginx \
          --agree-tos \
          --non-interactive \
          --domains $backend_domain,$frontend_domain
EOF

  sleep 2

  print_banner
  printf "${WHITE} 💻 Alteração de dominio da Instancia/Empresa ${empresa_dominio} realizado com sucesso ...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2
}

#######################################
# installs node
# Arguments:
#   None
#######################################
system_node_install() {
  print_banner
  printf "${WHITE} 💻 Instalando nodejs 14.x e npm 9.6.2+...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

  sudo su - root <<EOF
  curl -fsSL https://deb.nodesource.com/setup_14.x | sudo -E bash -
  apt-get install -y nodejs
  sleep 2
  npm install -g npm@9.6.2
  sleep 2
  sudo sh -c 'echo "deb http://apt.postgresql.org/pub/repos/apt \$(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list'
  wget --quiet -O - https://www.postgresql.org/media/keys/ACCC4CF8.asc | sudo apt-key add -
  sudo apt-get update -y && sudo apt-get -y install postgresql postgresql-contrib
  sleep 2
  sudo timedatectl set-timezone America/Sao_Paulo
  sudo npm install -g pm2
  
EOF

  sleep 2
}

#######################################
# installs docker
# Arguments:
#   None
#######################################
system_docker_install() {
  print_banner
  printf "${WHITE} 💻 Instalando docker...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

  sudo su - root <<EOF
  apt install -y apt-transport-https \
                 ca-certificates curl \
                 software-properties-common

  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | apt-key add -
  
  add-apt-repository "deb [arch=amd64] https://download.docker.com/linux/ubuntu bionic stable"

  apt install -y docker-ce
EOF

  sleep 2
}

#######################################
# Ask for file location containing
# multiple URL for streaming.
# Globals:
#   WHITE
#   GRAY_LIGHT
#   BATCH_DIR
#   PROJECT_ROOT
# Arguments:
#   None
#######################################
system_puppeteer_dependencies() {
  print_banner
  printf "${WHITE} 💻 Instalando puppeteer dependencies...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

  sudo su - root <<EOF
  apt-get install -y libxshmfence-dev \
                      libgbm-dev \
                      wget \
                      unzip \
                      fontconfig \
                      locales \
                      gconf-service \
                      libasound2 \
                      libatk1.0-0 \
                      libc6 \
                      libcairo2 \
                      libcups2 \
                      libdbus-1-3 \
                      libexpat1 \
                      libfontconfig1 \
                      libgcc1 \
                      libgconf-2-4 \
                      libgdk-pixbuf2.0-0 \
                      libglib2.0-0 \
                      libgtk-3-0 \
                      libnspr4 \
                      libpango-1.0-0 \
                      libpangocairo-1.0-0 \
                      libstdc++6 \
                      libx11-6 \
                      libx11-xcb1 \
                      libxcb1 \
                      libxcomposite1 \
                      libxcursor1 \
                      libxdamage1 \
                      libxext6 \
                      libxfixes3 \
                      libxi6 \
                      libxrandr2 \
                      libxrender1 \
                      libxss1 \
                      libxtst6 \
                      ca-certificates \
                      fonts-liberation \
                      libappindicator1 \
                      libnss3 \
                      lsb-release \
                      xdg-utils
EOF

  sleep 2
}

#######################################
# installs pm2
# Arguments:
#   None
#######################################
system_pm2_install() {
  print_banner
  printf "${WHITE} 💻 Instalando pm2...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

  # Instalar PM2 globalmente como root
  sudo npm install -g pm2

  # Garantir que PM2 está acessível em /usr/local/bin para todos os usuários
  PM2_PATH=$(which pm2 2>/dev/null || sudo which pm2 2>/dev/null)

  if [ -n "$PM2_PATH" ]; then
    echo "📦 Configurando PM2 globalmente em /usr/local/bin..."

    # Criar link simbólico em /usr/local/bin se não existir
    if [ ! -f "/usr/local/bin/pm2" ]; then
      sudo ln -sf "$PM2_PATH" /usr/local/bin/pm2
      echo "✅ Link simbólico criado: /usr/local/bin/pm2 -> $PM2_PATH"
    fi

    # Garantir que /usr/local/bin está no PATH
    if [ -d "/usr/local/bin" ]; then
      export PATH="/usr/local/bin:$PATH"
    fi
  else
    echo "⚠️  PM2 instalado mas não encontrado no PATH. Tentando localizar..."

    # Tentar encontrar pm2 em locais comuns
    for npm_path in /usr/local/lib/node_modules/pm2/bin/pm2 /usr/lib/node_modules/pm2/bin/pm2 ~/.npm-global/lib/node_modules/pm2/bin/pm2; do
      if [ -f "$npm_path" ]; then
        echo "✅ PM2 encontrado em: $npm_path"
        sudo ln -sf "$npm_path" /usr/local/bin/pm2
        echo "✅ Link simbólico criado: /usr/local/bin/pm2"
        break
      fi
    done
  fi

  sleep 2
}

#######################################
# installs snapd
# Arguments:
#   None
#######################################
system_snapd_install() {
  print_banner
  printf "${WHITE} 💻 Instalando snapd...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

  sudo su - root <<EOF
  apt install -y snapd
  snap install core
  snap refresh core
EOF

  sleep 2
}

#######################################
# installs certbot
# Arguments:
#   None
#######################################
system_certbot_install() {
  print_banner
  printf "${WHITE} 💻 Instalando certbot...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

  sudo su - root <<EOF
  apt-get remove certbot
  snap install --classic certbot
  ln -s /snap/bin/certbot /usr/bin/certbot
EOF

  sleep 2
}

#######################################
# installs nginx
# Arguments:
#   None
#######################################
system_nginx_install() {
  print_banner
  printf "${WHITE} 💻 Instalando nginx...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

  sudo su - root <<EOF
  apt install -y nginx
  rm /etc/nginx/sites-enabled/default
EOF

  sleep 2
}

#######################################
# restarts nginx
# Arguments:
#   None
#######################################
system_nginx_restart() {
  print_banner
  printf "${WHITE} 💻 reiniciando nginx...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

  sudo su - root <<EOF
  service nginx restart
EOF

  sleep 2
}

#######################################
# setup for nginx.conf
# Arguments:
#   None
#######################################
system_nginx_conf() {
  print_banner
  printf "${WHITE} 💻 configurando nginx...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

sudo su - root << EOF

cat > /etc/nginx/conf.d/deploy.conf << 'END'
client_max_body_size 100M;
END

EOF

  sleep 2
}

#######################################
# installs nginx
# Arguments:
#   None
#######################################
system_certbot_setup() {
  print_banner
  printf "${WHITE} 💻 Configurando certbot...${GRAY_LIGHT}"
  printf "\n\n"

  sleep 2

  backend_domain=$(echo "${backend_url/https:\/\/}")
  frontend_domain=$(echo "${frontend_url/https:\/\/}")

  sudo su - root <<EOF
  certbot -m $deploy_email \
          --nginx \
          --agree-tos \
          --non-interactive \
          --domains $backend_domain,$frontend_domain

EOF

  sleep 2
}
