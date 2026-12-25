#!/usr/bin/env bash
# Còpia xifrada de la base de dades de Zabbix: configuració, usuaris, claus i historial.
set -euo pipefail
cd "$(dirname "$0")/.."
desti="copies/zabbix-$(date +%F-%H%M%S).dump.gpg"
docker compose exec -T bd pg_dump -U zabbix -Fc zabbix |
  gpg --batch --quiet --symmetric --cipher-algo AES256 --pinentry-mode loopback --passphrase-file secrets/clau_copies -o "$desti"
echo "$desti ($(du -h "$desti" | cut -f1))"
