#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

cd "${PROJECT_DIR}"

if [ ! -f .env ]; then
  echo ".env not found in ${PROJECT_DIR}"
  exit 1
fi

set -a
source .env
set +a

TARGET_BASE="${1:-${BACKUP_DIR:-/srv/mini-cloud/backups}}"
STAMP="$(date +%Y%m%d-%H%M%S)"
TARGET_DIR="${TARGET_BASE}/${STAMP}"

mkdir -p "${TARGET_DIR}"

echo "[mini-cloud] dumping database"
docker compose exec -T db mariadb-dump -u root -p"${MYSQL_ROOT_PASSWORD}" "${MYSQL_DATABASE}" > "${TARGET_DIR}/db.sql"

echo "[mini-cloud] archiving app config and metadata"
tar -czf "${TARGET_DIR}/nextcloud-app.tgz" -C "${PROJECT_DIR}/data" nextcloud

echo "[mini-cloud] archiving user data"
tar -czf "${TARGET_DIR}/user-data.tgz" -C "$(dirname "${DATA_DIR}")" "$(basename "${DATA_DIR}")"

echo "[mini-cloud] writing checksum"
sha256sum "${TARGET_DIR}/"* > "${TARGET_DIR}/SHA256SUMS"

echo "[mini-cloud] cleaning backups older than 14 days"
find "${TARGET_BASE}" -mindepth 1 -maxdepth 1 -type d -mtime +14 -exec rm -rf {} +

echo "[mini-cloud] backup completed: ${TARGET_DIR}"
