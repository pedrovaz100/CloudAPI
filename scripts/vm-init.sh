#!/bin/bash

set -euo pipefail

REPO_URL="https://github.com/pedrovaz100/cloud10"
APP_DIR="/opt/petfamily"
APP_SUBDIR="PetFamily__API"
APP_USER="appuser"

log()     { echo -e "\n\033[1;34m[$(date '+%H:%M:%S')] $1\033[0m"; }
success() { echo -e "\033[1;32m  ✅ $1\033[0m"; }

echo "
╔══════════════════════════════════════════════════════════════╗
║      🐾 Pet Family API — Setup VM Ubuntu 22.04 LTS           ║
║      FIAP | DevOps Tools & Cloud Computing 2026              ║
╚══════════════════════════════════════════════════════════════╝
"

log "PASSO 1/7 — Atualizando pacotes do sistema..."
apt-get update -y && apt-get upgrade -y
success "Sistema atualizado."

log "PASSO 2/7 — Instalando Git, Nano, Curl, Wget..."
apt-get install -y \
  git \
  nano \
  curl \
  wget \
  ca-certificates \
  gnupg \
  lsb-release \
  apt-transport-https \
  unzip \
  net-tools

success "Git, Nano e utilitários instalados."
git --version
nano --version | head -1

log "PASSO 3/7 — Instalando Docker Engine..."

curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] \
  https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
  > /etc/apt/sources.list.d/docker.list

apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

systemctl start docker
systemctl enable docker

success "Docker instalado e iniciado."
docker --version

log "PASSO 4/7 — Instalando Docker Compose..."

COMPOSE_VERSION=$(curl -s https://api.github.com/repos/docker/compose/releases/latest \
  | grep '"tag_name"' | cut -d'"' -f4)

curl -SL "https://github.com/docker/compose/releases/download/${COMPOSE_VERSION}/docker-compose-$(uname -s)-$(uname -m)" \
  -o /usr/local/bin/docker-compose

chmod +x /usr/local/bin/docker-compose
ln -sf /usr/local/bin/docker-compose /usr/bin/docker-compose

success "Docker Compose instalado."
docker-compose --version

log "PASSO 5/7 — Criando usuário '$APP_USER' sem privilégios root..."

if ! id "$APP_USER" &>/dev/null; then
  useradd -m -s /bin/bash "$APP_USER"
  success "Usuário '$APP_USER' criado."
else
  success "Usuário '$APP_USER' já existe."
fi

usermod -aG docker "$APP_USER"
usermod -aG docker "${SUDO_USER:-azureuser}" 2>/dev/null || true

success "Usuário '$APP_USER' adicionado ao grupo docker (sem sudo)."

log "PASSO 6/7 — Clonando repositório Pet Family..."

if [ -d "$APP_DIR" ]; then
  echo "  Repositório já existe. Atualizando..."
  cd "$APP_DIR" && git pull origin main
else
  git clone "$REPO_URL" "$APP_DIR"
fi

chown -R "$APP_USER":"$APP_USER" "$APP_DIR"

success "Repositório clonado em: $APP_DIR"
ls -la "$APP_DIR/$APP_SUBDIR"

log "PASSO 7/7 — Iniciando Pet Family API com Docker Compose..."

cd "$APP_DIR/$APP_SUBDIR"

docker compose up -d --build

success "Docker Compose iniciado em background."

log "Aguardando containers inicializarem (90 segundos)..."
sleep 90

echo ""
echo "==> Status dos containers:"
docker compose ps

echo ""
echo "==> Logs da API (últimas 20 linhas):"
docker compose logs --tail=20 petfamily-api

echo ""
echo "==> Verificando health da API..."
IP_PUBLICO=$(curl -s ifconfig.me 2>/dev/null || hostname -I | awk '{print $1}')

if curl -sf "http://localhost:8080/actuator/health" > /dev/null 2>&1; then
  success "Pet Family API está ONLINE e saudável!"
else
  echo "  API ainda está inicializando. Aguarde mais alguns segundos e acesse:"
fi

echo "
╔══════════════════════════════════════════════════════════════╗
║            🎉 VM CONFIGURADA COM SUCESSO!                    ║
╠══════════════════════════════════════════════════════════════╣
║                                                              ║
║  IP da VM: $IP_PUBLICO
║                                                              ║
║  🌐 Acesse a aplicação:                                      ║
║  ┌─────────────────────────────────────────────────────┐    ║
║  │ Swagger UI → http://$IP_PUBLICO:8080/swagger-ui.html ║
║  │ Health     → http://$IP_PUBLICO:8080/actuator/health ║
║  │ H2 Console → http://$IP_PUBLICO:8080/h2-console      ║
║  └─────────────────────────────────────────────────────┘    ║
║                                                              ║
║  📦 Comandos úteis:                                          ║
║  cd $APP_DIR/$APP_SUBDIR                                     ║
║  docker compose ps           # status                        ║
║  docker compose logs -f      # logs em tempo real            ║
║  docker compose restart      # reiniciar                     ║
║  docker compose down         # parar                         ║
║  docker volume ls            # listar volumes                ║
╚══════════════════════════════════════════════════════════════╝
"
