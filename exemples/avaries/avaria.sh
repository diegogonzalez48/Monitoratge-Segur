#!/usr/bin/env bash
# Trenca una cosa del laboratori, o ho torna a posar tot bé.
set -euo pipefail
cd "$(dirname "$0")/.."
dc() { docker compose "$@"; }
case "${1:-}" in
  web)     touch dades/web01/503 ;;                                    # la web respon 503
  copia)   touch -d '3 days ago' dades/copies/copia-* ;;               # fa tres dies que no hi ha còpia
  cert)    ./prepara.sh --web01 5; dc exec web01 nginx -s reload ;;    # el certificat caduca d'aquí a 5 dies
  cable)   dc exec sw01 ip link set equip1 down ;;                     # algú ha estirat el cable del port 1
  agent)   dc stop srv01 ;;                                            # el servidor no contesta
  armari)  dc stop -t 1 sw01 srv01 web01 ;;                            # cau el commutador i tot el que en penja
  sorpresa)                                                            # dues avaries a l'atzar, sense dir quines
    for a in $(shuf -n 2 -e web copia cert cable agent); do "$0" "$a" >/dev/null 2>&1; done
    echo "Fet. Busca-les al monitoratge, no al guió." ;;
  arregla)
    rm -f dades/web01/503; touch dades/copies/copia-*
    ./prepara.sh --web01 90 >/dev/null
    dc start sw01 srv01 web01; sleep 2
    dc exec sw01 ip link set equip1 up; dc exec web01 nginx -s reload ;;
  *) echo "Ús: $0 web|copia|cert|cable|agent|armari|sorpresa|arregla"; exit 1 ;;
esac
