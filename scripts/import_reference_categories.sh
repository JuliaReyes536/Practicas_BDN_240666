#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
[[ -f .env ]] || { echo 'Falta .env privado.' >&2; exit 1; }
support_password="$(awk -F= '$1=="JULIA_PW_IVAN_OJEDA" {print substr($0,index($0,"=")+1); exit}' .env)"
support_password=${support_password%$'\r'}
[[ -n "$support_password" ]] || { echo 'Falta JULIA_PW_IVAN_OJEDA en .env.' >&2; exit 1; }

# El SQL corre con el login real de soporte, para que los triggers registren el actor.
sudo docker compose exec -T -e JULIA_SUPPORT_DB_PASSWORD="$support_password" mysql \
  sh -lc 'mysql --default-character-set=utf8mb4 -h127.0.0.1 -uivan.ojeda --password="$JULIA_SUPPORT_DB_PASSWORD" db_test' \
  < sql/sync_category_links_mysql.sql

sudo docker compose exec -T -e PGPASSWORD="$support_password" postgres \
  sh -lc 'psql -v ON_ERROR_STOP=1 -h 127.0.0.1 -U "ivan.ojeda" -d db_test' \
  < sql/sync_category_links_postgresql.sql

echo 'Asociaciones categoria-producto sincronizadas con el usuario de soporte.'
