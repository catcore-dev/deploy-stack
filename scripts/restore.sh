#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: RESTORE_CONFIRMED=yes $0 <backup_dir>"
  exit 1
fi

if [ "${RESTORE_CONFIRMED:-no}" != "yes" ]; then
  echo "Refusing to restore without RESTORE_CONFIRMED=yes"
  exit 1
fi

BACKUP_DIR_PATH="$1"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${PROJECT_DIR}"

set -a
source .env
set +a

echo "[mini-cloud] stopping stack"
docker compose down

echo "[mini-cloud] restoring app metadata"
rm -rf "${PROJECT_DIR}/data/nextcloud"
mkdir -p "${PROJECT_DIR}/data"
tar -xzf "${BACKUP_DIR_PATH}/nextcloud-app.tgz" -C "${PROJECT_DIR}/data"

echo "[mini-cloud] restoring user data"
rm -rf "${DATA_DIR}"
mkdir -p "$(dirname "${DATA_DIR}")"
tar -xzf "${BACKUP_DIR_PATH}/user-data.tgz" -C "$(dirname "${DATA_DIR}")"

echo "[mini-cloud] starting db only"
docker compose up -d db redis

echo "[mini-cloud] waiting 10 seconds for db"
sleep 10

echo "[mini-cloud] importing database"
docker compose exec -T db mariadb -u root -p"${MYSQL_ROOT_PASSWORD}" "${MYSQL_DATABASE}" < "${BACKUP_DIR_PATH}/db.sql"

echo "[mini-cloud] starting full stack"
docker compose up -d

echo "[mini-cloud] restore completed"
