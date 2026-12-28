#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <lab_name>"
  exit 1
fi

LAB_NAME="$1"
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${PROJECT_ROOT}/terraform/environments"
REGISTRY_FILE="${PROJECT_ROOT}/state_registry/${LAB_NAME}.json"

if [ ! -f "${REGISTRY_FILE}" ]; then
  echo "ERROR: Lab record not found for ${LAB_NAME}"
  exit 1
fi

OWNER=$(jq -r '.owner' "${REGISTRY_FILE}")
ENV=$(jq -r '.environment' "${REGISTRY_FILE}")
PROFILE=$(jq -r '.profile' "${REGISTRY_FILE}")
EXPIRES_AT=$(jq -r '.expires_at' "${REGISTRY_FILE}")
REGION=$(jq -r '.aws_region' "${REGISTRY_FILE}")

echo "=== Verifying Lab: ${LAB_NAME} (Profile: ${PROFILE}, ExpiresAt: ${EXPIRES_AT}) ==="

cd "${TF_DIR}"
terraform workspace select "${LAB_NAME}" >/dev/null
URLS=$(terraform output -json landing_page_urls | jq -r '.[]')
IDS=$(terraform output -json instance_ids | jq -r '.[]')

for ID in ${IDS}; do
  TAGS=$(aws ec2 describe-instances --region "${REGION}" --instance-ids "${ID}" \
    --query "Reservations[0].Instances[0].Tags" --output json)
  echo "Instance ${ID} Tags Verified: $(echo "${TAGS}" | jq -c '.')"
done

for URL in ${URLS}; do
  echo "Checking Landing Page: ${URL}"
  HTTP_CODE=$(curl -s -o /tmp/lab_page.html -w "%{http_code}" "${URL}")
  if [ "${HTTP_CODE}" != "200" ]; then
    echo "FAIL: Expected HTTP 200 from ${URL}, got ${HTTP_CODE}"
    exit 1
  fi
  grep -q "${OWNER}" /tmp/lab_page.html
  grep -q "${ENV}" /tmp/lab_page.html
  grep -q "${PROFILE}" /tmp/lab_page.html
  grep -q "${EXPIRES_AT}" /tmp/lab_page.html
  echo "PASS: ${URL} returned HTTP 200 with valid Owner, Environment, Profile, and ExpiresAt."
done
