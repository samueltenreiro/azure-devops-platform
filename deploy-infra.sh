#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="${SCRIPT_DIR}/../terraform"

cd "${TF_DIR}"

if [[ ! -f terraform.tfvars ]]; then
  echo "terraform.tfvars not found. Copy the example first:"
  echo "  cp terraform.tfvars.example terraform.tfvars"
  exit 1
fi

if ! az account show &>/dev/null; then
  echo "Not logged in to Azure. Run: az login"
  exit 1
fi

echo "Initializing Terraform..."
terraform init

echo "Validating..."
terraform validate

echo "Planning..."
terraform plan -out=tfplan

read -p "Apply? (yes/no): " CONFIRM
if [[ "${CONFIRM}" != "yes" ]]; then
  echo "Aborted."
  exit 0
fi

terraform apply tfplan

echo ""
echo "Infrastructure deployed."
echo ""
terraform output
echo ""
echo "Save these values as GitHub Secrets:"
echo "  ACR_NAME              = $(terraform output -raw acr_name)"
echo "  ACR_LOGIN_SERVER      = $(terraform output -raw acr_login_server)"
echo "  CONTAINER_APP_NAME    = $(terraform output -raw container_app_name)"
echo "  RESOURCE_GROUP        = $(terraform output -raw resource_group_name)"
echo ""
echo "Also create AZURE_CREDENTIALS (service principal JSON)."
