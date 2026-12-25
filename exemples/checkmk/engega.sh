#!/usr/bin/env bash
# L'agent de Checkmk és un guió de Bash que escriu text. Aquí se serveix sense xifrar, i només
# a la xarxa interna del laboratori: en una màquina de debò, s'instal·la el paquet i es registra
# amb «cmk-agent-ctl register», que ho xifra amb TLS (L9).
set -e
until curl -sf -o /usr/local/bin/check_mk_agent http://172.30.60.40:5000/lab/check_mk/agents/check_mk_agent.linux; do sleep 5; done
chmod +x /usr/local/bin/check_mk_agent
mkdir -p /usr/lib/check_mk_agent/local
cat > /usr/lib/check_mk_agent/local/copia <<'FI'
#!/bin/sh
# Format d'una comprovació local: ESTAT NOM MÈTRIQUES TEXT
sortida=$(/opt/comprovacio/check_copia.sh /srv/copies 26 50); estat=$?
hores=$(/opt/comprovacio/check_copia.sh --hores /srv/copies)
echo "$estat Copia hores=$hores;26;50 ${sortida%% |*}"
FI
chmod +x /usr/lib/check_mk_agent/local/copia
exec socat TCP-LISTEN:6556,reuseaddr,fork,range=172.30.60.40/32 EXEC:/usr/local/bin/check_mk_agent
