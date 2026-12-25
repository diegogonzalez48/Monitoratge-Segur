#!/bin/sh
# Quantes hores té l'última còpia? Segueix el conveni de Nagios, que entenen totes les eines:
#   0 = bé   1 = avís   2 = crític   3 = no ho sé
# Ús: check_copia.sh CARPETA HORES_AVÍS HORES_CRÍTIC
#     check_copia.sh --hores CARPETA         (només el número)
nomes=""
[ "$1" = "--hores" ] && { nomes=1; shift; }
dir=$1; avis=${2:-26}; critic=${3:-50}

ultima=$(find "$dir" -name 'copia-*' -type f -exec stat -c '%Y %s %n' {} + 2>/dev/null | sort -n | tail -1)
if [ -z "$ultima" ]; then
  [ -n "$nomes" ] && { echo 9999; exit 0; }
  echo "DESCONEGUT - cap còpia a $dir"; exit 3
fi
quan=${ultima%% *}; resta=${ultima#* }; mida=${resta%% *}
hores=$(( ($(date +%s) - quan) / 3600 ))
[ -n "$nomes" ] && { echo "$hores"; exit 0; }

dades="hores=$hores;$avis;$critic;0 mida=${mida}B"
if [ "$mida" -eq 0 ]; then echo "CRITIC - la còpia és buida | $dades"; exit 2; fi
if [ "$hores" -ge "$critic" ]; then echo "CRITIC - fa $hores h de l'última còpia | $dades"; exit 2; fi
if [ "$hores" -ge "$avis" ]; then echo "AVIS - fa $hores h de l'última còpia | $dades"; exit 1; fi
echo "OK - fa $hores h de l'última còpia | $dades"
