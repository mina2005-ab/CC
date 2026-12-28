#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REGISTRY_DIR="${PROJECT_ROOT}/state_registry"
DESTROY_SCRIPT="${PROJECT_ROOT}/scripts/destroy-lab.sh"
LOCK_DIR="/tmp/lab_factory_locks"

mkdir -p "${REGISTRY_DIR}" "${LOCK_DIR}"

NOW_EPOCH=$(date -u +%s)
NOW_UTC=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

shopt -s nullglob
for REG_FILE in "${REGISTRY_DIR}"/*.json; do
  LAB_NAME=$(jq -r '.lab_name // empty' "${REG_FILE}")
  EXPIRES_AT=$(jq -r '.expires_at // empty' "${REG_FILE}")
  WORKSPACE=$(jq -r '.workspace // empty' "${REG_FILE}")

  if [ -z "${LAB_NAME}" ] || [ -z "${EXPIRES_AT}" ] || [ -z "${WORKSPACE}" ]; then
    echo "[${NOW_UTC}] SKIP: Invalid or incomplete metadata in ${REG_FILE}"
    continue
  fi

  if ! EXP_EPOCH=$(date -u -d "${EXPIRES_AT}" +%s 2>/dev/null); then
    echo "[${NOW_UTC}] SKIP: Unparseable ExpiresAt '${EXPIRES_AT}' for ${LAB_NAME}"
    continue
  fi

  if [ "${NOW_EPOCH}" -ge "${EXP_EPOCH}" ]; then
    LOCK_FILE="${LOCK_DIR}/${LAB_NAME}.lock"
    (
      if ! flock -n 9; then
        echo "[${NOW_UTC}] SKIP: Teardown already in progress for ${LAB_NAME}"
        exit 0
      fi
      echo "[${NOW_UTC}] EXPIRED: Starting scheduled teardown for ${LAB_NAME} (ExpiresAt: ${EXPIRES_AT})"
      if "${DESTROY_SCRIPT}" "${LAB_NAME}" --auto; then
        echo "[${NOW_UTC}] SUCCESS: Teardown completed for ${LAB_NAME}"
      else
        echo "[${NOW_UTC}] ERROR: Teardown failed for ${LAB_NAME}"
      fi
    ) 9>"${LOCK_FILE}"
  else
    echo "[${NOW_UTC}] ACTIVE: ${LAB_NAME} valid until ${EXPIRES_AT}"
  fi
done
