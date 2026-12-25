#!/usr/bin/env bash
# Desa la mètrica de la còpia on node-exporter la troba. Cada 5 minuts amb cron o un temporitzador.
set -euo pipefail
cd "$(dirname "$0")/.."
hores=$(comprovacio/check_copia.sh --hores dades/copies)
printf '# HELP copia_hores Hores des de l\047última còpia\n# TYPE copia_hores gauge\ncopia_hores %s\n' "$hores" > dades/textfile/copia.tmp
mv dades/textfile/copia.tmp dades/textfile/copia.prom      # d'un sol cop: ningú llegeix mig fitxer
