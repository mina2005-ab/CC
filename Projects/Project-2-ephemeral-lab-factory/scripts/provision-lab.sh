#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 5 ]; then
  echo "Usage: $0 <owner> <environment> <profile> <instance_count> <expires_at_utc>"
  echo "Example: $0 team-03 dev web 1 2026-12-28T15:00:00Z"
  exit 1
fi

OWNER="$1"
ENV="$2"
PROFILE="$3"
COUNT="$4"
EXPIRES_AT="$5"
LAB_NAME="${OWNER}-${ENV}"

ADMIN_CIDR="${ADMIN_CIDR:-0.0.0.0/0}"
CLIENT_CIDR="${CLIENT_CIDR:-0.0.0.0/0}"
KEY_NAME="${KEY_NAME:-lab-factory-key}"
SSH_KEY_PATH="${SSH_KEY_PATH:-$HOME/.ssh/${KEY_NAME}.pem}"
AWS_REGION="${AWS_REGION:-ap-southeast-1}"

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${PROJECT_ROOT}/terraform/environments"
ANSIBLE_DIR="${PROJECT_ROOT}/ansible"
REGISTRY_DIR="${PROJECT_ROOT}/state_registry"

mkdir -p "${REGISTRY_DIR}"

echo "=== [1/4] Selecting Terraform Workspace: ${LAB_NAME} ==="
cd "${TF_DIR}"
terraform init -input=false >/dev/null
terraform workspace select -or-create "${LAB_NAME}"

echo "=== [2/4] Applying Terraform Infrastructure ==="
terraform apply -auto-approve \
  -var="aws_region=${AWS_REGION}" \
  -var="owner=${OWNER}" \
  -var="environment=${ENV}" \
  -var="profile=${PROFILE}" \
  -var="instance_count=${COUNT}" \
  -var="expires_at=${EXPIRES_AT}" \
  -var="admin_cidr=${ADMIN_CIDR}" \
  -var="client_cidr=${CLIENT_CIDR}" \
  -var="key_name=${KEY_NAME}"

echo "=== [3/4] Registering Lab Metadata for Scheduler ==="
cat << JSON > "${REGISTRY_DIR}/${LAB_NAME}.json"
{
  "lab_name": "${LAB_NAME}",
  "owner": "${OWNER}",
  "environment": "${ENV}",
  "profile": "${PROFILE}",
  "instance_count": ${COUNT},
  "expires_at": "${EXPIRES_AT}",
  "workspace": "${LAB_NAME}",
  "aws_region": "${AWS_REGION}"
}
JSON

echo "=== [4/4] Waiting for SSH and Running Ansible Configuration ==="
sleep 25
chmod 755 "${ANSIBLE_DIR}"
export ANSIBLE_CONFIG="${ANSIBLE_DIR}/ansible.cfg"
cd "${ANSIBLE_DIR}"



ansible-playbook -i inventory/aws_ec2.yml site.yml --limit "owner_${OWNER//-/_}:ansible-playbook -i inventory/aws_ec2.yml site.ymlenv_${ENV}" --private-key "${SSH_KEY_PATH}"

echo "=== Provisioning Complete for ${LAB_NAME} ==="
cd "${TF_DIR}"
terraform workspace select "${LAB_NAME}" >/dev/null
terraform output
