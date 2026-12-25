#!/usr/bin/env bash
# L'estat de cada servei, llegit del fitxer que Nagios escriu.
cd "$(dirname "$0")/.." || exit 1
docker compose exec -T nagios cat /var/lib/nagios4/status.dat | awk -F= '
  /^servicestatus/ { dins=1 }
  dins && /host_name=/ { h=$2 }
  dins && /service_description=/ { s=$2 }
  dins && /current_state=/ { e=$2 }
  dins && /has_been_checked=/ { fet=$2 }
  dins && /^\tplugin_output=/ { sub(/^[^=]*=/, ""); o=$0 }
  dins && /^\t}/ { split("OK AVIS CRITIC DESCONEGUT", n, " "); printf "%-10s %-20s %-11s %s\n", h, s, fet ? n[e+1] : "PENDENT", o; dins=0 }'
