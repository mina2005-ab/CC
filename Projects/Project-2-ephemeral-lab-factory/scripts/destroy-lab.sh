#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <lab_name> [--auto]"
  exit 1
fi

LAB_NAME="$1"
MODE="${2:-manual}"

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${PROJECT_ROOT}/terraform/environments"
REGISTRY_FILE="${PROJECT_ROOT}/state_registry/${LAB_NAME}.json"

if [ ! -f "${REGISTRY_FILE}" ]; then
  echo "ERROR: Registry record missing for ${LAB_NAME}. Aborting safe destroy."
  exit 1
fi

OWNER=$(jq -r '.owner' "${REGISTRY_FILE}")
ENV=$(jq -r '.environment' "${REGISTRY_FILE}")
PROFILE=$(jq -r '.profile' "${REGISTRY_FILE}")
EXPIRES_AT=$(jq -r '.expires_at' "${REGISTRY_FILE}")
REGION=$(jq -r '.aws_region' "${REGISTRY_FILE}")
WORKSPACE=$(jq -r '.workspace' "${REGISTRY_FILE}")

if [ "${MODE}" != "--auto" ]; then
  read -r -p "Are you sure you want to destroy lab '${LAB_NAME}' (workspace: ${WORKSPACE})? Type 'yes' to confirm: " CONFIRM
  if [ "${CONFIRM}" != "yes" ]; then
    echo "Destruction cancelled."
    exit 0
  fi
fi

echo "=== Destroying Lab: ${LAB_NAME} (Workspace: ${WORKSPACE}) ==="
cd "${TF_DIR}"
terraform workspace select "${WORKSPACE}"

terraform destroy -auto-approve \
  -var="aws_region=${REGION}" \
  -var="owner=${OWNER}" \
  -var="environment=${ENV}" \
  -var="profile=${PROFILE}" \
  -var="expires_at=${EXPIRES_AT}" \
  -var="admin_cidr=0.0.0.0/0" \
  -var="client_cidr=0.0.0.0/0" \
  -var="key_name=placeholder"

terraform workspace select default >/dev/null
terraform workspace delete "${WORKSPACE}"
rm -f "${REGISTRY_FILE}"

echo "=== Successfully Destroyed Lab: ${LAB_NAME} ==="
