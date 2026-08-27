#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="${SCRIPT_DIR}/../terraform"

cd "${TF_DIR}"

if [[ ! -f terraform.tfvars ]]; then
  echo "terraform.tfvars not found."
  exit 1
fi

echo "WARNING: This will destroy the entire Azure infrastructure."
terraform plan -destroy -out=tfplan-destroy

read -p "Type 'destroy' to confirm: " CONFIRM
if [[ "${CONFIRM}" != "destroy" ]]; then
  echo "Aborted."
  exit 0
fi

terraform apply tfplan-destroy
echo "Infrastructure destroyed."
