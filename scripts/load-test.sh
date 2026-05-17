#!/usr/bin/env bash
set -euo pipefail

HOST="${SHOP_HOST:-http://localhost:8080}"
USERS="${LOCUST_USERS:-200}"
SPAWN_RATE="${LOCUST_SPAWN_RATE:-20}"
RUN_TIME="${LOCUST_RUN_TIME:-5m}"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Load test against $HOST"
echo "Watch HPA in another terminal: kubectl get hpa,pods -n shop -w"

pip install -q locust 2>/dev/null || python3 -m pip install -q locust

locust -f "$ROOT/locust/locustfile.py" \
  --host="$HOST" \
  --users "$USERS" \
  --spawn-rate "$SPAWN_RATE" \
  --run-time "$RUN_TIME" \
  --headless \
  --print-stats
