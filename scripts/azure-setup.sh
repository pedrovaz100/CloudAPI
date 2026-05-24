#!/bin/bash

set -euo pipefail

RESOURCE_GROUP="rg-petfamily-fiap"
LOCATION="eastus"
VM_NAME="vm-petfamily"
VM_SIZE="Standard_B2s"
ADMIN_USER="azureuser"
OS_IMAGE="Ubuntu2204"

VNET_NAME="vnet-petfamily"
SUBNET_NAME="subnet-petfamily"
NSG_NAME="nsg-petfamily"
PIP_NAME="pip-petfamily"
NIC_NAME="nic-petfamily"
VNET_PREFIX="10.0.0.0/16"
SUBNET_PREFIX="10.0.1.0/24"

REPO_URL="https://github.com/pedrovaz100/cloud10"
APP_SUBDIR="PetFamily__API"

log()     { echo -e "\n\033[1;34m[$(date '+%H:%M:%S')] $1\033[0m"; }
success() { echo -e "\033[1;32m  ✅ $1\033[0m"; }
warn()    { echo -e "\033[1;33m  ⚠️  $1\033[0m"; }
error()   { echo -e "\033[1;31m  ❌ $1\033[0m"; exit 1; }

log "Verificando pré-requisitos..."
command -v az &>/dev/null || error "Azure CLI não encontrado. Instale em: https://aka.ms/install-azure-cli"
az account show &>/dev/null   || error "Não autenticado. Execute: az login"
SUBSCRIPTION=$(az account show --query name -o tsv)
success "Autenticado na assinatura: $SUBSCRIPTION"

echo "
╔══════════════════════════════════════════════════════════════╗
║      🐾 Pet Family API — Provisionamento Azure Completo      ║
║      FIAP | DevOps Tools & Cloud Computing 2026              ║
╠══════════════════════════════════════════════════════════════╣
║  Resource Group : $RESOURCE_GROUP
║  Localização    : $LOCATION
║  VNet           : $VNET_NAME ($VNET_PREFIX)
║  Subnet         : $SUBNET_NAME ($SUBNET_PREFIX)
║  NSG            : $NSG_NAME
║  VM             : $VM_NAME ($VM_SIZE — Ubuntu 22.04 LTS)
╚══════════════════════════════════════════════════════════════╝
"

log "PASSO 1/9 — Criando Resource Group: $RESOURCE_GROUP..."
az group create \
  --name "$RESOURCE_GROUP" \
  --location "$LOCATION" \
  --output table
success "Resource Group criado."

log "PASSO 2/9 — Criando VNet: $VNET_NAME ($VNET_PREFIX)..."
az network vnet create \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VNET_NAME" \
  --location "$LOCATION" \
  --address-prefix "$VNET_PREFIX" \
  --output table
success "VNet criada: $VNET_NAME"

log "PASSO 3/9 — Criando Subnet: $SUBNET_NAME ($SUBNET_PREFIX)..."
az network vnet subnet create \
  --resource-group "$RESOURCE_GROUP" \
  --vnet-name "$VNET_NAME" \
  --name "$SUBNET_NAME" \
  --address-prefix "$SUBNET_PREFIX" \
  --output table
success "Subnet criada: $SUBNET_NAME"

log "PASSO 4/9 — Criando NSG: $NSG_NAME..."
az network nsg create \
  --resource-group "$RESOURCE_GROUP" \
  --name "$NSG_NAME" \
  --location "$LOCATION" \
  --output table
success "NSG criado: $NSG_NAME"

log "  → Regra SSH (porta 22)..."
az network nsg rule create \
  --resource-group "$RESOURCE_GROUP" \
  --nsg-name "$NSG_NAME" \
  --name "Allow-SSH" \
  --protocol Tcp \
  --priority 1000 \
  --destination-port-range 22 \
  --access Allow \
  --direction Inbound \
  --output none
success "Porta 22 (SSH) liberada."

log "  → Regra API (porta 8080)..."
az network nsg rule create \
  --resource-group "$RESOURCE_GROUP" \
  --nsg-name "$NSG_NAME" \
  --name "Allow-API-8080" \
  --protocol Tcp \
  --priority 1001 \
  --destination-port-range 8080 \
  --access Allow \
  --direction Inbound \
  --output none
success "Porta 8080 (Spring Boot API) liberada."

log "  → Regra Oracle (porta 1521)..."
az network nsg rule create \
  --resource-group "$RESOURCE_GROUP" \
  --nsg-name "$NSG_NAME" \
  --name "Allow-Oracle-1521" \
  --protocol Tcp \
  --priority 1002 \
  --destination-port-range 1521 \
  --access Allow \
  --direction Inbound \
  --output none
success "Porta 1521 (Oracle Listener) liberada."

log "  → Regra HTTP (porta 80)..."
az network nsg rule create \
  --resource-group "$RESOURCE_GROUP" \
  --nsg-name "$NSG_NAME" \
  --name "Allow-HTTP-80" \
  --protocol Tcp \
  --priority 1003 \
  --destination-port-range 80 \
  --access Allow \
  --direction Inbound \
  --output none
success "Porta 80 (HTTP) liberada."

log "PASSO 5/9 — Criando IP Público estático: $PIP_NAME..."
az network public-ip create \
  --resource-group "$RESOURCE_GROUP" \
  --name "$PIP_NAME" \
  --location "$LOCATION" \
  --sku Standard \
  --allocation-method Static \
  --output table
success "IP Público criado: $PIP_NAME"

log "PASSO 6/9 — Criando NIC: $NIC_NAME (VNet + Subnet + NSG + IP Público)..."
az network nic create \
  --resource-group "$RESOURCE_GROUP" \
  --name "$NIC_NAME" \
  --location "$LOCATION" \
  --vnet-name "$VNET_NAME" \
  --subnet "$SUBNET_NAME" \
  --network-security-group "$NSG_NAME" \
  --public-ip-address "$PIP_NAME" \
  --output table
success "NIC criada: $NIC_NAME"

log "PASSO 7/9 — Criando VM Ubuntu ($VM_SIZE)..."
az vm create \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME" \
  --location "$LOCATION" \
  --nics "$NIC_NAME" \
  --image "$OS_IMAGE" \
  --size "$VM_SIZE" \
  --admin-username "$ADMIN_USER" \
  --generate-ssh-keys \
  --output table

VM_IP=$(az network public-ip show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$PIP_NAME" \
  --query ipAddress \
  --output tsv)

success "VM criada! IP Público: $VM_IP"

log "PASSO 8/9 — Instalando Docker, Git, Nano, Curl na VM via run-command..."
az vm run-command invoke \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME" \
  --command-id RunShellScript \
  --scripts '
#!/bin/bash
set -e
echo "==> Atualizando sistema..."
apt-get update -y && apt-get upgrade -y

echo "==> Instalando Git, Nano, Curl, Wget..."
apt-get install -y git nano curl wget ca-certificates gnupg lsb-release apt-transport-https

echo "==> Instalando Docker Engine..."
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" > /etc/apt/sources.list.d/docker.list
apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

echo "==> Iniciando Docker..."
systemctl start docker && systemctl enable docker

echo "==> Criando usuário appuser (sem root)..."
useradd -m -s /bin/bash appuser 2>/dev/null || true
usermod -aG docker appuser
usermod -aG docker azureuser

echo "==> Instalando Docker Compose standalone..."
COMPOSE_VER=$(curl -s https://api.github.com/repos/docker/compose/releases/latest | grep -oP "\"tag_name\":\s*\"\K[^\"]+")
curl -SL "https://github.com/docker/compose/releases/download/${COMPOSE_VER}/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

echo "==> Versões instaladas:"
docker --version && git --version && nano --version | head -1 && curl --version | head -1
echo "==> Setup completo!"
' \
  --output table
success "Docker, Git, Nano, Curl instalados na VM."

log "PASSO 9/9 — Provisionamento concluído!"

echo "
╔══════════════════════════════════════════════════════════════╗
║           🎉 INFRAESTRUTURA AZURE PRONTA!                    ║
╠══════════════════════════════════════════════════════════════╣
║                                                              ║
║  🌐 IP PÚBLICO DA VM: $VM_IP
║                                                              ║
║  📋 Infraestrutura criada:                                   ║
║  ├─ Resource Group : $RESOURCE_GROUP
║  ├─ VNet           : $VNET_NAME ($VNET_PREFIX)
║  ├─ Subnet         : $SUBNET_NAME ($SUBNET_PREFIX)
║  ├─ NSG            : $NSG_NAME
║  │   ├─ Porta 22   (SSH)         ✅
║  │   ├─ Porta 8080 (API)         ✅
║  │   ├─ Porta 1521 (Oracle)      ✅
║  │   └─ Porta 80   (HTTP)        ✅
║  ├─ IP Público     : $PIP_NAME ($VM_IP)
║  └─ VM             : $VM_NAME ($VM_SIZE)
║                                                              ║
║  🔐 Conectar via SSH:                                        ║
║  ssh $ADMIN_USER@$VM_IP                                      ║
║                                                              ║
║  📦 Próximos passos (na VM):                                 ║
║  git clone $REPO_URL /opt/petfamily                          ║
║  cd /opt/petfamily/$APP_SUBDIR                               ║
║  docker compose up -d --build                                ║
║                                                              ║
║  🌐 Após o deploy:                                           ║
║  http://$VM_IP:8080/swagger-ui.html                          ║
║  http://$VM_IP:8080/actuator/health                          ║
║                                                              ║
║  🗑️  Remover recursos (pós-vídeo):                           ║
║  az group delete --name $RESOURCE_GROUP --yes --no-wait      ║
╚══════════════════════════════════════════════════════════════╝
"
