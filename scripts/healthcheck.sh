#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${PROJECT_DIR}"

set -a
source .env
set +a

echo "[health] docker services"
docker compose ps

echo "[health] web status"
curl -fsS "http://127.0.0.1:8081/status.php" | sed 's/,/\n/g'

echo "[health] data directory"
df -h "${DATA_DIR}"

echo "[health] redis ping"
docker compose exec -T redis redis-cli -a "${REDIS_HOST_PASSWORD}" ping

echo "[health] done"
