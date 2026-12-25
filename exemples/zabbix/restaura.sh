#!/usr/bin/env bash
# Torna una còpia a la base de dades. ESBORRA el que hi hagi ara.
set -euo pipefail
cd "$(dirname "$0")/.."
f=${1:?Quina còpia?}
clar=$(mktemp -p copies); trap 'rm -f "$clar"' EXIT
# Primer es desxifra sencera: si està malmesa, gpg falla i encara no s'ha tocat res.
gpg --batch --quiet --yes --pinentry-mode loopback --passphrase-file secrets/clau_copies -o "$clar" -d "$f" ||
  { echo "ATURAT: no es pot obrir la còpia. La base de dades no s'ha tocat."; exit 1; }
docker compose stop zabbix web
docker compose exec -T bd psql -q -U zabbix -d postgres -c "DROP DATABASE zabbix WITH (FORCE)" -c "CREATE DATABASE zabbix"
docker compose exec -T bd pg_restore -U zabbix -d zabbix --exit-on-error < "$clar"
docker compose start zabbix web
echo "Restaurada: $f"
