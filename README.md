# 🐾 Pet Family API

> **Backend RESTful para acompanhamento contínuo da saúde dos pets**
> Sprint DevOps Tools & Cloud Computing | FIAP Java Advanced 2026

---

## 📌 Descrição do Projeto

A **Pet Family API** é uma solução backend completa para gestão de saúde animal, desenvolvida em **Spring Boot 3 + Java 17**, containerizada com **Docker + Docker Compose** e deployada em uma **VM Ubuntu na Azure Cloud** com banco de dados **Oracle XE 21c** containerizado.

A aplicação oferece CRUD completo para tutores, pets, consultas veterinárias, lembretes preventivos e interações com um assistente de IA simulado. Os dados são persistidos em Oracle XE via volume Docker nomeado, garantindo durabilidade mesmo após reinicializações.

---

## 💼 Benefícios para o Negócio

| Benefício | Descrição |
|-----------|-----------|
| **Continuidade no cuidado** | Histórico completo de consultas e lembretes preventivos |
| **Redução de falhas** | Alertas automáticos de vacinas, vermifugação e retornos |
| **Escalabilidade** | Arquitetura Docker pronta para escalar horizontalmente |
| **Disponibilidade** | Containers com restart automático (`unless-stopped`) |
| **Persistência real** | Oracle XE com volume nomeado — dados sobrevivem reboots |
| **Rastreabilidade** | Dashboard com KPIs de adesão a cuidados preventivos |
| **Segurança** | Aplicação roda como usuário sem privilégios root (`appuser`) |

---

## 🛠️ Tecnologias Utilizadas

| Categoria | Tecnologia | Versão |
|-----------|------------|--------|
| Linguagem | Java | 17 LTS |
| Framework | Spring Boot | 3.2.5 |
| Banco de Dados | Oracle XE | 21c |
| JDBC Driver | ojdbc11 | 23.4.0.24.05 |
| ORM | Spring Data JPA / Hibernate 6 | 3.2.5 |
| Cache | Caffeine | latest |
| Documentação | SpringDoc OpenAPI | 2.3.0 |
| Health Check | Spring Actuator | 3.2.5 |
| Build | Maven | 3.9.6 |
| Containerização | Docker | 24+ |
| Orquestração | Docker Compose | 2+ |
| Cloud | Azure VM Ubuntu 22.04 | Standard_B2s |
| CI/CD | Azure CLI | latest |

---

## 🏗️ Arquitetura Macro

```
         ┌──────────────────────────────────────────────────────┐
         │           USUÁRIO / CLIENTE                          │
         │   (Browser, Postman, App Mobile, cURL)               │
         └───────────────────┬──────────────────────────────────┘
                             │ HTTP (porta 8080)
                             ▼
         ┌──────────────────────────────────────────────────────┐
         │                 INTERNET                             │
         └───────────────────┬──────────────────────────────────┘
                             │
                             ▼
         ┌──────────────────────────────────────────────────────┐
         │         Azure VM — Ubuntu 22.04 LTS                  │
         │  Standard_B2s | 2 vCPU / 4 GB RAM | IP Público       │
         │  NSG: portas 22, 8080, 1521 abertas                  │
         └───────────────────┬──────────────────────────────────┘
                             │
                             ▼
         ┌──────────────────────────────────────────────────────┐
         │              Docker Compose                          │
         │          (rede petfamily-network)                    │
         │                                                      │
         │  ┌────────────────────┐   ┌───────────────────────┐  │
         │  │  petfamily-api     │   │      oracle-db        │  │
         │  │  Spring Boot 3     │──▶│  Oracle XE 21c        │  │
         │  │  Java 17 JRE       │   │  gvenzl/oracle-xe     │  │
         │  │  Porta 8080 (ext)  │   │  Porta 1521           │  │
         │  │  USER: appuser     │   │  XEPDB1               │  │
         │  └────────────────────┘   └──────────┬────────────┘  │
         │                                      │               │
         │                         ┌────────────┘               │
         │                         ▼                            │
         │              ┌─────────────────────┐                 │
         │              │   Volume Nomeado     │                 │
         │              │    oracle_data       │                 │
         │              │  (disco da Azure VM) │                 │
         │              └─────────────────────┘                 │
         └──────────────────────────────────────────────────────┘
```

---

## 🗄️ DER — Diagrama Entidade-Relacionamento

```
┌────────────────────┐          ┌────────────────────────┐
│       TUTORES      │          │          PETS          │
├────────────────────┤          ├────────────────────────┤
│ ID          NUMBER │◀────┐    │ ID             NUMBER  │
│ NOME        VARCHAR│     │    │ NOME           VARCHAR │
│ EMAIL       VARCHAR│     └───▶│ TUTOR_ID (FK)  NUMBER  │
│ TELEFONE    VARCHAR│    1:N   │ ESPECIE        VARCHAR │
└────────────────────┘          │ RACA           VARCHAR │
                                │ IDADE          NUMBER  │
                                │ PESO           NUMBER  │
                                │ OBSERVACOES    VARCHAR │
                                └───────────┬────────────┘
                                            │ 1
                          ┌─────────────────┼──────────────────┐
                          │N                │N                 │N
               ┌──────────┴───────┐ ┌───────┴──────────┐ ┌────┴───────────────┐
               │    CONSULTAS     │ │    LEMBRETES     │ │   INTERACOES_IA    │
               ├──────────────────┤ ├──────────────────┤ ├────────────────────┤
               │ ID        NUMBER │ │ ID        NUMBER │ │ ID          NUMBER  │
               │ PET_ID(FK)NUMBER │ │ PET_ID(FK)NUMBER │ │ PET_ID(FK)  NUMBER  │
               │ DATA      DATE   │ │ TITULO    VARCHAR│ │ PERGUNTA    VARCHAR │
               │ HORARIO   VARCHAR│ │ DESCRICAO VARCHAR│ │ RESPOSTA    VARCHAR │
               │ TIPO      VARCHAR│ │ DATA_LEM  DATE   │ │ DATA_HORA   TIMESTAMP│
               │ STATUS    VARCHAR│ │ TIPO      VARCHAR│ │ CATEGORIA   VARCHAR │
               │ OBSERV    VARCHAR│ │ STATUS    VARCHAR│ └────────────────────┘
               └──────────────────┘ └──────────────────┘
```

**Enums:**
- `STATUS` em CONSULTAS: `AGENDADA` | `REALIZADA` | `CANCELADA`
- `STATUS` em LEMBRETES: `PENDENTE` | `CONCLUIDO` | `CANCELADO`

---

## 📡 Rotas da API

### Tutores — `/tutores`

| Método | Rota | Descrição | HTTP Status |
|--------|------|-----------|-------------|
| `POST` | `/tutores` | Criar novo tutor | `201 Created` |
| `GET` | `/tutores` | Listar tutores (paginado, filtro nome) | `200 OK` |
| `GET` | `/tutores/{id}` | Buscar tutor por ID | `200 OK` |
| `PUT` | `/tutores/{id}` | Atualizar tutor | `200 OK` |
| `DELETE` | `/tutores/{id}` | Remover tutor (e seus pets em cascata) | `204 No Content` |

**Exemplo body POST/PUT /tutores:**
```json
{
  "nome": "Pedro Vaz Ferreira",
  "email": "pedro@petfamily.com",
  "telefone": "(11) 99999-0001"
}
```

---

### Pets — `/pets`

| Método | Rota | Descrição | HTTP Status |
|--------|------|-----------|-------------|
| `POST` | `/pets` | Criar pet | `201 Created` |
| `GET` | `/pets` | Listar pets (filtros: tutorId, especie) | `200 OK` |
| `GET` | `/pets/{id}` | Buscar pet por ID | `200 OK` |
| `PUT` | `/pets/{id}` | Atualizar pet | `200 OK` |
| `DELETE` | `/pets/{id}` | Remover pet | `204 No Content` |

**Exemplo body POST /pets:**
```json
{
  "nome": "Thor",
  "especie": "Cachorro",
  "raca": "Golden Retriever",
  "idade": 3,
  "peso": 28.5,
  "observacoesSaude": "Alergia a ração com frango.",
  "tutorId": 1
}
```

---

### Consultas — `/consultas`

| Método | Rota | Descrição | HTTP Status |
|--------|------|-----------|-------------|
| `POST` | `/consultas` | Criar consulta | `201 Created` |
| `GET` | `/consultas` | Listar (filtro: status) | `200 OK` |
| `GET` | `/consultas/{id}` | Buscar por ID | `200 OK` |
| `GET` | `/consultas/futuras` | Listar consultas futuras | `200 OK` |
| `PUT` | `/consultas/{id}` | Atualizar consulta | `200 OK` |
| `DELETE` | `/consultas/{id}` | Cancelar consulta | `204 No Content` |

---

### Lembretes — `/lembretes`

| Método | Rota | Descrição | HTTP Status |
|--------|------|-----------|-------------|
| `POST` | `/lembretes` | Criar lembrete | `201 Created` |
| `GET` | `/lembretes` | Listar (filtro: status) | `200 OK` |
| `GET` | `/lembretes/{id}` | Buscar por ID | `200 OK` |
| `GET` | `/lembretes/pet/{petId}/pendentes` | Lembretes pendentes do pet | `200 OK` |
| `PUT` | `/lembretes/{id}` | Atualizar lembrete | `200 OK` |
| `DELETE` | `/lembretes/{id}` | Remover lembrete | `204 No Content` |

---

### Interações IA — `/interacoes-ia`

| Método | Rota | Descrição | HTTP Status |
|--------|------|-----------|-------------|
| `POST` | `/interacoes-ia` | Criar interação | `201 Created` |
| `GET` | `/interacoes-ia` | Listar (paginado) | `200 OK` |
| `GET` | `/interacoes-ia/{id}` | Buscar por ID | `200 OK` |
| `GET` | `/interacoes-ia/pet/{petId}` | Interações por pet | `200 OK` |

---

### Dashboard / Utilitários

| Método | Rota | Descrição |
|--------|------|-----------|
| `GET` | `/dashboard/resumo` | KPIs gerais da plataforma |
| `GET` | `/swagger-ui.html` | Swagger UI interativo |
| `GET` | `/api-docs` | OpenAPI 3.0 JSON |
| `GET` | `/actuator/health` | Health check (Docker/Azure) |
| `GET` | `/actuator/info` | Informações da aplicação |

---

## 📂 Estrutura de Pastas

```
PetFamily__API/
├── Dockerfile                            # Multi-stage build (Maven + JRE Alpine)
├── docker-compose.yml                    # Oracle XE + Spring Boot + Volume + Rede
├── .dockerignore                         # Exclusões do contexto de build
├── pom.xml                               # ojdbc11 + Spring Boot + Actuator
├── README.md                             # Este arquivo
│
├── scripts/
│   ├── azure-setup.sh                    # Azure CLI: RG + VNet + Subnet + NSG + VM
│   └── vm-init.sh                        # Setup manual da VM Ubuntu
│
└── src/main/
    ├── java/br/com/fiap/petfamily/
    │   ├── config/
    │   │   ├── CacheConfig.java          # Caffeine cache manager
    │   │   ├── DataInitializer.java      # Seed de dados iniciais (guard: count > 0)
    │   │   └── OpenApiConfig.java        # Swagger/OpenAPI 3.0
    │   ├── controller/                   # 6 controllers REST
    │   ├── dto/request/                  # 5 DTOs de entrada
    │   ├── dto/response/                 # 6 DTOs de saída
    │   ├── entity/                       # 5 entidades JPA (Oracle-compatíveis)
    │   ├── exception/                    # Handler global + ErrorResponse
    │   ├── repository/                   # 5 interfaces JPA Repository
    │   └── service/                      # 6 services com Caffeine cache
    └── resources/
        ├── application.properties        # Perfil local (Oracle localhost:1521)
        └── application-docker.properties # Perfil Docker (Oracle oracle-db:1521)
```

---

## 🚀 Como Rodar Localmente (sem Docker Compose)

> O projeto usa **Oracle XE** como banco. Para desenvolvimento local, suba o Oracle em container isolado:

```bash
# 1. Subir Oracle localmente (aguardar ~3 minutos para inicializar)
docker run -d \
  --name oracle-dev \
  -e ORACLE_PASSWORD=Oracle123 \
  -e APP_USER=APP_USER \
  -e APP_USER_PASSWORD=AppPassword123 \
  -p 1521:1521 \
  gvenzl/oracle-xe:21-slim

# 2. Clonar o repositório
git clone https://github.com/pedrovaz100/cloud10.git
cd cloud10/PetFamily__API

# 3. Compilar e executar
mvn spring-boot:run

# 4. Acessar
# Swagger: http://localhost:9090/swagger-ui.html
# Health:  http://localhost:9090/actuator/health
```

---

## 🐳 Docker

### Build com TAGs (versionamento semântico)

```bash
# Navegar para o diretório do projeto
cd cloud10/PetFamily__API

# Build com diferentes tags
docker build -t challenge-clyvo:v1 .
docker build -t challenge-clyvo:v2 .
docker build -t challenge-clyvo:v5 .

# Listar imagens geradas
docker image ls | grep challenge-clyvo
```

Saída esperada:
```
REPOSITORY        TAG   IMAGE ID       CREATED         SIZE
challenge-clyvo   v5    abc123def456   2 minutes ago   ~200MB
challenge-clyvo   v2    ...
challenge-clyvo   v1    ...
```

---

### Testar que a aplicação NÃO roda como root

```bash
# Verificar usuário dentro do container
docker run --rm --entrypoint whoami challenge-clyvo:v1

# Saída ESPERADA: appuser   (nunca "root")
```

```bash
# Confirmação adicional via exec
docker run -d --name test-user challenge-clyvo:v1 sleep 30
docker exec test-user id
# uid=100(appuser) gid=101(appgroup) groups=101(appgroup)
docker rm -f test-user
```

---

### Docker Compose (Oracle XE + API)

```bash
# Subir todos os containers em background
docker compose up -d --build

# Verificar status dos containers
docker compose ps

# Saída esperada:
# NAME             IMAGE                  STATUS                    PORTS
# oracle-db        gvenzl/oracle-xe:21-slim  Up (healthy)           0.0.0.0:1521->1521/tcp
# petfamily-api    petfamily-api:1.0.0       Up (healthy)           0.0.0.0:8080->8080/tcp

# Acompanhar logs em tempo real
docker compose logs -f

# Logs de container específico
docker compose logs -f oracle-db
docker compose logs -f petfamily-api
```

> **IMPORTANTE:** O Oracle XE demora ~3 minutos para inicializar no primeiro boot.
> A API só sobe após o Oracle estar `healthy` (graças ao `depends_on: condition: service_healthy`).

---

### Comandos úteis Docker

```bash
# Parar sem remover dados
docker compose down

# Parar e remover volumes (apaga dados Oracle!)
docker compose down -v

# Reiniciar apenas a API (sem rebuild)
docker compose restart petfamily-api

# Ver uso de recursos em tempo real
docker stats

# Listar volumes nomeados
docker volume ls

# Inspecionar o volume Oracle
docker volume inspect oracle_data

# Ver tamanho real dos dados
docker system df -v
```

---

## 📦 Docker Hub

### Autenticar, Taguear e Publicar

```bash
# 1. Login no Docker Hub
docker login
# Informe seu usuário e senha do Docker Hub

# 2. Builds com tags de versão
docker build -t challenge-clyvo:v1 .
docker build -t challenge-clyvo:v2 .
docker build -t challenge-clyvo:v5 .

# 3. Taguear para o Docker Hub (substitua SEU_USUARIO pelo seu login)
docker tag challenge-clyvo:v1 SEU_USUARIO/challenge-clyvo:v1
docker tag challenge-clyvo:v2 SEU_USUARIO/challenge-clyvo:v2
docker tag challenge-clyvo:v5 SEU_USUARIO/challenge-clyvo:v5
docker tag challenge-clyvo:v5 SEU_USUARIO/challenge-clyvo:latest

# 4. Push para Docker Hub
docker push SEU_USUARIO/challenge-clyvo:v1
docker push SEU_USUARIO/challenge-clyvo:v2
docker push SEU_USUARIO/challenge-clyvo:v5
docker push SEU_USUARIO/challenge-clyvo:latest

# 5. Verificar no Docker Hub
# https://hub.docker.com/r/SEU_USUARIO/challenge-clyvo
```

---

## ☁️ Azure CLI — Provisionamento Completo

### Pré-requisitos

```bash
# Instalar Azure CLI
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# Autenticar
az login

# Verificar assinatura ativa
az account show
```

### Executar o Script Automatizado

```bash
chmod +x scripts/azure-setup.sh
./scripts/azure-setup.sh
```

### O que o script cria:

| Recurso | Nome | Configuração |
|---------|------|--------------|
| Resource Group | `rg-petfamily-fiap` | East US |
| Virtual Network | `vnet-petfamily` | `10.0.0.0/16` |
| Subnet | `subnet-petfamily` | `10.0.1.0/24` |
| NSG | `nsg-petfamily` | Portas 22, 8080, 1521, 80 |
| IP Público | `pip-petfamily` | Estático (Standard SKU) |
| NIC | `nic-petfamily` | VNet + Subnet + NSG + IP |
| VM Ubuntu | `vm-petfamily` | Standard_B2s (2 vCPU / 4 GB) |

### Regras NSG criadas:

```
Allow-SSH        → porta  22  (TCP) — acesso SSH
Allow-API-8080   → porta 8080 (TCP) — Spring Boot API
Allow-Oracle-1521→ porta 1521 (TCP) — Oracle Listener
Allow-HTTP-80    → porta  80  (TCP) — HTTP
```

### Comandos individuais (passo a passo alternativo):

```bash
# Resource Group
az group create --name rg-petfamily-fiap --location eastus

# VNet
az network vnet create \
  --resource-group rg-petfamily-fiap \
  --name vnet-petfamily \
  --address-prefix 10.0.0.0/16

# Subnet
az network vnet subnet create \
  --resource-group rg-petfamily-fiap \
  --vnet-name vnet-petfamily \
  --name subnet-petfamily \
  --address-prefix 10.0.1.0/24

# NSG
az network nsg create \
  --resource-group rg-petfamily-fiap \
  --name nsg-petfamily

# Regras NSG
az network nsg rule create --resource-group rg-petfamily-fiap --nsg-name nsg-petfamily \
  --name Allow-SSH --protocol Tcp --priority 1000 --destination-port-range 22 --access Allow

az network nsg rule create --resource-group rg-petfamily-fiap --nsg-name nsg-petfamily \
  --name Allow-API --protocol Tcp --priority 1001 --destination-port-range 8080 --access Allow

az network nsg rule create --resource-group rg-petfamily-fiap --nsg-name nsg-petfamily \
  --name Allow-Oracle --protocol Tcp --priority 1002 --destination-port-range 1521 --access Allow

# IP Público
az network public-ip create \
  --resource-group rg-petfamily-fiap \
  --name pip-petfamily \
  --sku Standard --allocation-method Static

# NIC
az network nic create \
  --resource-group rg-petfamily-fiap \
  --name nic-petfamily \
  --vnet-name vnet-petfamily \
  --subnet subnet-petfamily \
  --network-security-group nsg-petfamily \
  --public-ip-address pip-petfamily

# VM
az vm create \
  --resource-group rg-petfamily-fiap \
  --name vm-petfamily \
  --nics nic-petfamily \
  --image Ubuntu2204 \
  --size Standard_B2s \
  --admin-username azureuser \
  --generate-ssh-keys

# Obter IP
az network public-ip show \
  --resource-group rg-petfamily-fiap \
  --name pip-petfamily \
  --query ipAddress --output tsv
```

---

## 🖥️ Deploy na VM Azure

Após o script Azure CLI criar a VM e instalar o Docker:

```bash
# 1. Conectar via SSH
ssh azureuser@<VM_IP>

# 2. Clonar o repositório
git clone https://github.com/pedrovaz100/cloud10.git /opt/petfamily
cd /opt/petfamily/PetFamily__API

# 3. Baixar imagem da aplicação do Docker Hub
docker pull SEU_USUARIO/challenge-clyvo:latest

# 4. Baixar imagem do Oracle XE
docker pull gvenzl/oracle-xe:21-slim

# 5. (Opcional) Usar imagem do Docker Hub no compose
# Edite o docker-compose.yml, troque "build: ." por:
# image: SEU_USUARIO/challenge-clyvo:latest

# 6. Subir com Docker Compose
docker compose up -d

# 7. Acompanhar inicialização (Oracle demora ~3 min)
docker compose logs -f

# 8. Verificar status
docker compose ps

# 9. Testar externamente
curl http://localhost:8080/actuator/health
```

---

## 🧪 Testes Externos com cURL

> Substitua `<VM_IP>` pelo IP público da VM Azure.

### Health Check
```bash
curl -s http://<VM_IP>:8080/actuator/health | python3 -m json.tool
```

### GET — Listar Tutores
```bash
curl -s http://<VM_IP>:8080/tutores | python3 -m json.tool
```

### GET — Buscar Tutor por ID
```bash
curl -s http://<VM_IP>:8080/tutores/1 | python3 -m json.tool
```

### GET — Listar Pets
```bash
curl -s http://<VM_IP>:8080/pets | python3 -m json.tool
```

### GET — Dashboard KPIs
```bash
curl -s http://<VM_IP>:8080/dashboard/resumo | python3 -m json.tool
```

### GET — Consultas Futuras
```bash
curl -s http://<VM_IP>:8080/consultas/futuras | python3 -m json.tool
```

### POST — Criar Tutor
```bash
curl -s -X POST http://<VM_IP>:8080/tutores \
  -H "Content-Type: application/json" \
  -d '{
    "nome": "Ana Lima",
    "email": "ana.lima@petfamily.com",
    "telefone": "(11) 98765-4321"
  }' | python3 -m json.tool
```

### POST — Criar Pet
```bash
curl -s -X POST http://<VM_IP>:8080/pets \
  -H "Content-Type: application/json" \
  -d '{
    "nome": "Rex",
    "especie": "Cachorro",
    "raca": "Labrador",
    "idade": 2,
    "peso": 25.0,
    "observacoesSaude": "Saudável. Vacinação em dia.",
    "tutorId": 1
  }' | python3 -m json.tool
```

### POST — Criar Consulta
```bash
curl -s -X POST http://<VM_IP>:8080/consultas \
  -H "Content-Type: application/json" \
  -d '{
    "data": "2026-07-15",
    "horario": "10:00:00",
    "tipoConsulta": "Rotina",
    "status": "AGENDADA",
    "observacoes": "Check-up anual completo.",
    "petId": 1
  }' | python3 -m json.tool
```

### PUT — Atualizar Tutor
```bash
curl -s -X PUT http://<VM_IP>:8080/tutores/1 \
  -H "Content-Type: application/json" \
  -d '{
    "nome": "Pedro Vaz Ferreira (atualizado)",
    "email": "pedro@petfamily.com",
    "telefone": "(11) 99999-9999"
  }' | python3 -m json.tool
```

### DELETE — Remover Lembrete
```bash
curl -s -X DELETE http://<VM_IP>:8080/lembretes/1 -w "\nHTTP Status: %{http_code}\n"
```

---

## 🗃️ Provar Dados no Oracle

```bash
# Entrar no container Oracle via sqlplus
docker exec -it oracle-db sqlplus APP_USER/AppPassword123@XEPDB1
```

Uma vez no prompt `SQL>`:

```sql
-- Listar tabelas da aplicação
SELECT table_name FROM user_tables ORDER BY table_name;

-- Saída esperada:
-- TABLE_NAME
-- ---------------------
-- CONSULTAS
-- INTERACOES_IA
-- LEMBRETES
-- PETS
-- TUTORES

-- Consultar tutores
SELECT id, nome, email, telefone FROM tutores;

-- Consultar pets
SELECT id, nome, especie, raca, idade, peso FROM pets;

-- Consultar consultas com status
SELECT id, tipo_consulta, status, data FROM consultas ORDER BY data;

-- Consultar lembretes pendentes
SELECT id, titulo, tipo, status, data_lembrete FROM lembretes WHERE status = 'PENDENTE';

-- Contar registros por tabela
SELECT 'TUTORES' AS tabela, COUNT(*) AS total FROM tutores UNION ALL
SELECT 'PETS',       COUNT(*) FROM pets UNION ALL
SELECT 'CONSULTAS',  COUNT(*) FROM consultas UNION ALL
SELECT 'LEMBRETES',  COUNT(*) FROM lembretes UNION ALL
SELECT 'INTERACOES', COUNT(*) FROM interacoes_ia;

-- Sair do sqlplus
EXIT;
```

---

## 🌍 Variáveis de Ambiente (Docker)

| Variável | Valor | Descrição |
|----------|-------|-----------|
| `SPRING_PROFILES_ACTIVE` | `docker` | Ativa perfil Docker |
| `SERVER_PORT` | `8080` | Porta da API |
| `SPRING_DATASOURCE_URL` | `jdbc:oracle:thin:@oracle-db:1521/XEPDB1` | JDBC Oracle |
| `SPRING_DATASOURCE_DRIVER_CLASS_NAME` | `oracle.jdbc.OracleDriver` | Driver ojdbc11 |
| `SPRING_DATASOURCE_USERNAME` | `APP_USER` | Usuário Oracle |
| `SPRING_DATASOURCE_PASSWORD` | `AppPassword123` | Senha Oracle |
| `SPRING_JPA_HIBERNATE_DDL_AUTO` | `update` | Schema preservado |
| `SPRING_JPA_DATABASE_PLATFORM` | `org.hibernate.dialect.OracleDialect` | Dialeto Oracle |

---

## 🔒 Segurança

```dockerfile
# Trecho do Dockerfile — usuário não-root
RUN addgroup -S appgroup && \
    adduser -S appuser -G appgroup
...
USER appuser
```

```bash
# Confirmar que NÃO roda como root
docker run --rm --entrypoint whoami challenge-clyvo:v1
# Saída: appuser

# Nunca "root"!
```

---

## 💾 Persistência de Dados

Os dados sobrevivem a:
- Restart do container: `docker compose restart`
- Rebuild: `docker compose up -d --build`
- Reboot da VM Azure

```bash
# Localização do volume na VM
docker volume inspect oracle_data
# "Mountpoint": "/var/lib/docker/volumes/oracle_data/_data"

# Listar arquivos do banco Oracle no volume
ls -la /var/lib/docker/volumes/oracle_data/_data/
# Contém: XE/ (diretório com os datafiles do Oracle)
```

---

## 🗑️ Remover Recursos Azure (pós-vídeo)

```bash
# Remove TUDO do Resource Group (VM, VNet, NSG, IP, NIC, discos)
az group delete --name rg-petfamily-fiap --yes --no-wait

# Confirmar remoção
az group list --output table
```

---

## 🎬 Roteiro Completo do Vídeo de Entrega

### Parte 1 — Build e Verificações Locais

```bash
# 1.1 Mostrar Dockerfile (usuário não-root)
cat Dockerfile | grep -A5 "adduser\|USER"

# 1.2 Build com tags
docker build -t challenge-clyvo:v1 .
docker build -t challenge-clyvo:v2 .
docker build -t challenge-clyvo:v5 .

# 1.3 Listar imagens criadas
docker image ls | grep challenge-clyvo

# 1.4 Testar usuário não-root
docker run --rm --entrypoint whoami challenge-clyvo:v1
# Mostrar que retorna "appuser"
```

### Parte 2 — Docker Compose Local

```bash
# 2.1 Subir todos os containers
docker compose up -d --build

# 2.2 Mostrar containers rodando
docker compose ps

# 2.3 Acompanhar logs do Oracle inicializando
docker compose logs -f oracle-db
# Aguardar mensagem: "DATABASE IS READY TO USE!"

# 2.4 Verificar health
curl http://localhost:8080/actuator/health

# 2.5 Abrir Swagger no browser
# http://localhost:8080/swagger-ui.html
# Demonstrar algumas rotas GET

# 2.6 Mostrar volume nomeado
docker volume ls
docker volume inspect oracle_data
```

### Parte 3 — Docker Hub

```bash
# 3.1 Login
docker login

# 3.2 Tag e push
docker tag challenge-clyvo:v5 SEU_USUARIO/challenge-clyvo:v5
docker tag challenge-clyvo:v5 SEU_USUARIO/challenge-clyvo:latest
docker push SEU_USUARIO/challenge-clyvo:v5
docker push SEU_USUARIO/challenge-clyvo:latest

# 3.3 Mostrar no browser
# https://hub.docker.com/r/SEU_USUARIO/challenge-clyvo
```

### Parte 4 — Azure CLI

```bash
# 4.1 Mostrar que está autenticado
az account show

# 4.2 Executar script completo
chmod +x scripts/azure-setup.sh
./scripts/azure-setup.sh

# O script exibe o passo a passo:
# Passo 1: Resource Group
# Passo 2: VNet
# Passo 3: Subnet
# Passo 4: NSG + regras (22, 8080, 1521)
# Passo 5: IP Público
# Passo 6: NIC
# Passo 7: VM Ubuntu
# Passo 8: Docker + Git + Nano instalados
# Passo 9: IP público exibido no banner final

# 4.3 Mostrar VM criada no portal Azure (browser)
az vm list --output table
```

### Parte 5 — Deploy na VM

```bash
# 5.1 Conectar via SSH
ssh azureuser@<VM_IP>

# 5.2 Verificar Docker instalado
docker --version

# 5.3 Pull da imagem do Docker Hub
docker pull SEU_USUARIO/challenge-clyvo:latest
docker pull gvenzl/oracle-xe:21-slim

# 5.4 Clonar repositório
git clone https://github.com/pedrovaz100/cloud10.git /opt/petfamily
cd /opt/petfamily/PetFamily__API

# 5.5 Subir com Docker Compose
docker compose up -d

# 5.6 Verificar containers rodando na VM
docker compose ps
```

### Parte 6 — CRUD Externo (IP Público da Azure)

```bash
# Executar do seu computador local (não da VM!)
# Provar que a aplicação é acessível externamente

# Health check
curl http://<VM_IP>:8080/actuator/health

# GET - listar tutores (dados do seed)
curl http://<VM_IP>:8080/tutores

# POST - criar novo tutor
curl -X POST http://<VM_IP>:8080/tutores \
  -H "Content-Type: application/json" \
  -d '{"nome":"Novo Tutor","email":"novo@test.com","telefone":"(11) 99999-9999"}'

# PUT - atualizar
curl -X PUT http://<VM_IP>:8080/tutores/1 \
  -H "Content-Type: application/json" \
  -d '{"nome":"Pedro Vaz ATUALIZADO","email":"pedro@petfamily.com","telefone":"(11) 99999-0001"}'

# DELETE
curl -X DELETE http://<VM_IP>:8080/tutores/6

# GET Dashboard
curl http://<VM_IP>:8080/dashboard/resumo
```

### Parte 7 — Consulta Oracle (provar dados)

```bash
# Na VM, entrar no container Oracle
docker exec -it oracle-db sqlplus APP_USER/AppPassword123@XEPDB1

# SQL> mostrar tabelas
SELECT table_name FROM user_tables ORDER BY table_name;

# SQL> mostrar dados
SELECT id, nome, email FROM tutores;
SELECT id, nome, especie, raca FROM pets;
SELECT COUNT(*) AS total_consultas FROM consultas;

# SQL> sair
EXIT;
```

### Parte 8 — Volume e Usuário Não-Root

```bash
# Volume nomeado persistindo dados
docker volume ls
docker volume inspect oracle_data

# Usuário não-root
docker exec petfamily-api whoami
# Retorna: appuser
```

### Parte 9 — Remoção da VM (fim do vídeo)

```bash
# Remover todos os recursos para não gerar custo
az group delete --name rg-petfamily-fiap --yes --no-wait

# Confirmar
az group list --output table
# rg-petfamily-fiap não deve mais aparecer
```

---

## 👥 Time

| Nome | RM | Papel |
|------|----|-------|
| Pedro Vaz Ferreira | 566551 | Backend, Arquitetura, Docker, Oracle, Azure |
| João Victor Luiz Oliveira Resende | 565139 | Testes, Validação de Endpoints |

**Turma:** Java Advanced 2026 — FIAP
**Challenge:** CLYVO VET 2026
**Sprint:** DevOps Tools & Cloud Computing

---

*Desenvolvido com Java 17 + Spring Boot 3 + Oracle XE 21c + Docker + Azure*
