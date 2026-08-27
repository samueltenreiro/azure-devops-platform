# Azure DevOps Platform

## Sobre o projecto

Plataforma end-to-end de DevOps na Azure. Inclui infraestrutura como código (Terraform), API Python containerizada (Docker), pipeline CI/CD completo (GitHub Actions) e deploy automático para Azure Container Apps.

Stack:

- **Python** (FastAPI)
- **Docker**
- **Terraform**
- **Azure** (VNet, NSG, ACR, Container Apps, Log Analytics)
- **GitHub Actions**
- **Linux**

## Arquitectura

```
Código → Testes → Docker Build → Push ACR → Deploy Container Apps
```

Infraestrutura:

- Resource Group
- Virtual Network + Subnets + Network Security Group
- Azure Container Registry
- Azure Container Apps Environment + Container App
- Log Analytics Workspace
- Action Group (alertas)

Diagrama detalhado: [docs/architecture.md](docs/architecture.md)

## Estrutura

```
azure-devops-platform/
├── app/                    # API FastAPI
├── tests/                  # Testes pytest
├── terraform/              # Infraestrutura Azure
├── scripts/                # Deploy / destroy
├── docs/                   # Arquitectura
├── .github/workflows/      # CI/CD
├── Dockerfile
├── requirements.txt
└── README.md
```

## Pré-requisitos

- Conta Azure + Azure CLI (`az login`)
- Terraform >= 1.5
- Docker
- Conta GitHub

## 1. Provisionar a infraestrutura

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edita alert_email se quiseres
```

```bash
chmod +x scripts/*.sh
./scripts/deploy-infra.sh
```

Guarda os outputs (ACR name, login server, container app name, resource group).

## 2. Criar Service Principal para o GitHub Actions

```bash
az ad sp create-for-rbac \
  --name "sp-azure-devops-platform" \
  --role contributor \
  --scopes /subscriptions/<SUBSCRIPTION_ID>/resourceGroups/rg-azure-devops-platform \
  --sdk-auth
```

Copia o JSON completo.

## 3. Configurar GitHub Secrets

No repositório → Settings → Secrets and variables → Actions:

| Secret               | Valor                                      |
|----------------------|--------------------------------------------|
| `AZURE_CREDENTIALS`  | JSON do service principal                  |
| `ACR_NAME`           | Nome do ACR (output `acr_name`)            |
| `ACR_LOGIN_SERVER`   | Output `acr_login_server`                  |
| `CONTAINER_APP_NAME` | Output `container_app_name`                |
| `RESOURCE_GROUP`     | Output `resource_group_name`               |

## 4. Push do código e deploy automático

```bash
git init
git add .
git commit -m "Initial commit: Azure DevOps Platform"
git branch -M main
git remote add origin https://github.com/TEU-USER/azure-devops-platform.git
git push -u origin main
```

O pipeline corre automaticamente:

1. Testes
2. Build da imagem Docker
3. Push para ACR
4. Update do Container App

## 5. Verificar

Depois do deploy:

```bash
# URL da aplicação (também no output do Terraform)
terraform -chdir=terraform output -raw container_app_url
```

Abre a URL + `/health` ou `/docs`.

## Desenvolvimento local

```bash
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
pytest tests/ -v
uvicorn app.main:app --reload
```

Docker local:

```bash
docker build -t azure-devops-api .
docker run -p 8000:8000 azure-devops-api
```

## Destruir infraestrutura

```bash
./scripts/destroy-infra.sh
```

## O que este projecto demonstra

- Infrastructure as Code com Terraform na Azure
- Networking e segurança (VNet, NSG)
- Containerização multi-stage e best practices
- CI/CD completo com GitHub Actions
- Deploy automático para Azure Container Apps
- Monitorização com Log Analytics
- API REST production-ready em Python

## Licença

MIT
