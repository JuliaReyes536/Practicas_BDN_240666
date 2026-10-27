#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
[[ -f .env ]] || { echo 'Falta .env privado.' >&2; exit 1; }
[[ -s seeds/product_category_links.csv ]] || { echo 'Falta el CSV de relaciones.' >&2; exit 1; }

# El CSV contiene solo pares category_id,product_id. La precarga se hace como
# administrador; la sustitucion final se ejecuta como el login real de soporte.
sudo docker compose cp seeds/product_category_links.csv mysql:/tmp/category_links.csv
sudo docker compose cp seeds/product_category_links.csv postgres:/tmp/category_links.csv

sudo docker compose exec -T mysql sh -lc 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql --local-infile=1 -uroot db_test' \
  < sql/stage_category_links_mysql.sql
sudo docker compose exec -T postgres sh -lc 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d db_test' \
  < sql/stage_category_links_postgresql.sql

./scripts/import_reference_categories.sh
