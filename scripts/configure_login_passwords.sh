#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
[[ -f .env ]] || { echo 'Falta .env privado.' >&2; exit 1; }
# Read only the six expected keys; do not source the Compose .env as shell code.
while IFS='=' read -r key value; do
  value=${value%$'\r'}
  case "$key" in
    JULIA_PW_LUIS_DAVID|JULIA_PW_MARCO_RAMIREZ|JULIA_PW_IVAN_OJEDA|\
    JULIA_PW_ALAN_CRUZ|JULIA_PW_JOSE_LUIS|JULIA_PW_IVAN_MACIN)
      printf -v "$key" '%s' "$value" ;;
  esac
done < .env

required=(JULIA_PW_LUIS_DAVID JULIA_PW_MARCO_RAMIREZ JULIA_PW_IVAN_OJEDA
  JULIA_PW_ALAN_CRUZ JULIA_PW_JOSE_LUIS JULIA_PW_IVAN_MACIN)
for key in "${required[@]}"; do
  [[ -n "${!key:-}" && "${!key}" != SET_PRIVATELY ]] || {
    echo "Completa $key en .env privado antes de continuar." >&2; exit 1;
  }
done

# Limit accepted characters so SQL literal handling is predictable.
sql_literal() {
  [[ "$1" =~ ^[A-Za-z0-9_@.!-]+$ ]] || {
    echo 'Una clave tiene caracteres no admitidos por este script.' >&2; exit 1;
  }
  printf "'%s'" "$1"
}

mysql_sql="$(cat <<SQL
CREATE USER IF NOT EXISTS 'luis.david'@'%' IDENTIFIED BY $(sql_literal "$JULIA_PW_LUIS_DAVID");
CREATE USER IF NOT EXISTS 'marco.ramirez'@'%' IDENTIFIED BY $(sql_literal "$JULIA_PW_MARCO_RAMIREZ");
CREATE USER IF NOT EXISTS 'ivan.ojeda'@'%' IDENTIFIED BY $(sql_literal "$JULIA_PW_IVAN_OJEDA");
CREATE USER IF NOT EXISTS 'alan.cruz'@'%' IDENTIFIED BY $(sql_literal "$JULIA_PW_ALAN_CRUZ");
CREATE USER IF NOT EXISTS 'jose.luis'@'%' IDENTIFIED BY $(sql_literal "$JULIA_PW_JOSE_LUIS");
CREATE USER IF NOT EXISTS 'ivan.macin'@'%' IDENTIFIED BY $(sql_literal "$JULIA_PW_IVAN_MACIN");
ALTER USER 'luis.david'@'%' IDENTIFIED BY $(sql_literal "$JULIA_PW_LUIS_DAVID");
ALTER USER 'marco.ramirez'@'%' IDENTIFIED BY $(sql_literal "$JULIA_PW_MARCO_RAMIREZ");
ALTER USER 'ivan.ojeda'@'%' IDENTIFIED BY $(sql_literal "$JULIA_PW_IVAN_OJEDA");
ALTER USER 'alan.cruz'@'%' IDENTIFIED BY $(sql_literal "$JULIA_PW_ALAN_CRUZ");
ALTER USER 'jose.luis'@'%' IDENTIFIED BY $(sql_literal "$JULIA_PW_JOSE_LUIS");
ALTER USER 'ivan.macin'@'%' IDENTIFIED BY $(sql_literal "$JULIA_PW_IVAN_MACIN");
SQL
)"
printf '%s\n' "$mysql_sql" | sudo docker compose exec -T mysql sh -lc 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" db_test'

pg_sql="$(cat <<SQL
ALTER ROLE "luis.david" LOGIN PASSWORD $(sql_literal "$JULIA_PW_LUIS_DAVID");
ALTER ROLE "marco.ramirez" LOGIN PASSWORD $(sql_literal "$JULIA_PW_MARCO_RAMIREZ");
ALTER ROLE "ivan.ojeda" LOGIN PASSWORD $(sql_literal "$JULIA_PW_IVAN_OJEDA");
ALTER ROLE "alan.cruz" LOGIN PASSWORD $(sql_literal "$JULIA_PW_ALAN_CRUZ");
ALTER ROLE "jose.luis" LOGIN PASSWORD $(sql_literal "$JULIA_PW_JOSE_LUIS");
ALTER ROLE "ivan.macin" LOGIN PASSWORD $(sql_literal "$JULIA_PW_IVAN_MACIN");
SQL
)"
printf '%s\n' "$pg_sql" | sudo docker compose exec -T postgres sh -lc 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
echo 'Se actualizaron los seis accesos de Julia en MySQL y PostgreSQL.'
