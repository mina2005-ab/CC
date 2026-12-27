#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="/var/log/backend-health.log"
BACKENDS=("10.0.10.151" "10.0.10.139" "10.0.10.206")

while true; do
  TIMESTAMP=$(date -u '+%Y-%m-%d %H:%M:%S UTC')
  for IP in "${BACKENDS[@]}"; do
    STATUS=$(curl -s -o /dev/null -w "%{http_code}" --max-time 3 "http://$IP/" || echo "000")
    if [[ "$STATUS" == "200" ]]; then
      echo "[$TIMESTAMP] HEALTHY: Backend $IP returned HTTP $STATUS" | sudo tee -a "$LOG_FILE" > /dev/null
    else
      echo "[$TIMESTAMP] ALERT: Backend $IP is DOWN (HTTP $STATUS)" | sudo tee -a "$LOG_FILE" > /dev/null
    fi
  done
  sleep 30
done
