#!/usr/bin/env bash
set -euo pipefail

echo "[mini-cloud] enabling production settings"
docker compose exec -u www-data app php occ background:cron
docker compose exec -u www-data app php occ app:enable files_sharing
docker compose exec -u www-data app php occ app:enable files_trashbin
docker compose exec -u www-data app php occ app:enable files_versions
docker compose exec -u www-data app php occ app:enable twofactor_totp

docker compose exec -u www-data app php occ config:system:set defaultapp --value=files
docker compose exec -u www-data app php occ config:system:set auth.bruteforce.protection.enabled --value=true --type=boolean
docker compose exec -u www-data app php occ config:system:set ratelimit.protection.enabled --value=true --type=boolean
docker compose exec -u www-data app php occ config:system:set trashbin_retention_obligation --value="auto, 30"
docker compose exec -u www-data app php occ config:system:set versions_retention_obligation --value="auto, 30"

echo "[mini-cloud] done"
