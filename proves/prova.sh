#!/usr/bin/env bash
# Munta el laboratori, el trenca i comprova que cada eina ho veu.
#   prova.sh avisos    Zabbix sencer: avaries, dependències, rols i còpies
#   prova.sh captures  ho deixa tot engegat amb dues avaries, per fotografiar-ho
#   prova.sh eines     Grafana, Prometheus, Nagios, Checkmk i Pandora
set -u
part=${1:?avisos o eines}
cd "$(dirname "$0")/../exemples" || exit 1
be=0; malament=0
be() { echo "  ✔ $*"; be=$((be+1)); }
mal() { echo "  ✘ $*"; malament=$((malament+1)); }
critic() { prova "$@"; [ "$malament" -eq 0 ] || { docker compose logs --tail 15 zabbix web srv01 sw01; exit 1; }; }
prova() { local n=$1; shift; if "$@"; then be "$n"; else mal "$n"; fi; }
espera() { # segons ordre…
  local limit=$((SECONDS+$1)); shift
  until "$@" >/dev/null 2>&1; do [ $SECONDS -lt $limit ] || return 1; sleep 5; done; }
titol() { echo; echo "═══ $* ($(date +%T))"; }
avisos() { curl -s http://127.0.0.1:8088/; }
neteja() { curl -s -X DELETE http://127.0.0.1:8088/ >/dev/null; }
te_avis() { avisos | grep -q "$1"; }
quants() { avisos | grep -c "\"text\": \"$1"; }
z() { python3 - "$@" <<'P'
import sys; sys.path.insert(0,"zabbix")
from zbx import amb_token
z=amb_token(); print(eval(sys.argv[1]))
P
}
valor() { z "z('item.get',host='$1',search={'key_':'$2'},output=['lastclock','lastvalue','state','error'],limit=1,webitems=True)"; }
te_valor() { valor "$1" "$2" | grep -vq "'lastclock': '0'\|\[\]"; }
veu() { python3 zabbix/mira.py | grep -q "$1"; }
no_veu() { ! veu "$1"; }
memoria() { docker stats --no-stream --format '{{.Name}} {{.MemUsage}}' | sort; }

checkmk() {
titol "L9 · Checkmk"
t=$SECONDS; docker compose --profile checkmk up -d --build --quiet-pull 2>&1 | tail -3
prova "Checkmk respon" espera 300 curl -sf -o /dev/null http://127.0.0.1:8086/lab/check_mk/login.py; echo "  $((SECONDS-t)) s"
prova "srv02 es baixa l'agent" espera 120 docker compose exec -T srv02 test -x /usr/lib/check_mk_agent/local/copia; sleep 5
prova "Checkmk configura" checkmk/configura.py
prova "Checkmk veu la còpia" espera 300 bash -c 'checkmk/configura.py estat | grep -q "OK *Copia: OK"'
prova "Checkmk veu els ports" espera 120 bash -c 'checkmk/configura.py estat | grep -q "sw01 .*Interface"'
checkmk/configura.py estat
if [ "$malament" -gt 0 ]; then
  docker compose exec -T srv02 sh -c 'ls -la /usr/local/bin /usr/lib/check_mk_agent/local; check_mk_agent | tail -5'
  curl -sI http://127.0.0.1:8086/lab/check_mk/agents/check_mk_agent.linux | head -5
  docker compose exec -T checkmk su - lab -c 'cmk -vd srv02 | tail -8; cmk --debug -vvII srv02 2>&1 | tail -25; cmk -vII sw01 2>&1 | tail -15; cmk -O; cmk -vn srv02 | tail; omd status'
fi
}

if [ "$part" = checkmk ]; then ./prepara.sh; docker compose up -d --build --quiet-pull sw01 2>&1 | tail -1; checkmk; exit "$malament"; fi

titol "L1 · Zabbix"
./prepara.sh; T0=$SECONDS
docker compose up -d --build --quiet-pull 2>&1 | tail -15
critic "el web respon amb el certificat de la CA" espera 240 curl -sf --cacert secrets/ca.crt https://localhost:8443/ -o /dev/null
espera 60 grep -q . /dev/null; sleep 5
critic "primer cop" python3 ../proves/primer_cop.py
echo "  segons fins a tenir Zabbix a punt: $((SECONDS-T0))"
docker compose exec -T zabbix zabbix_server -V | head -1

titol "L2 · Agent"
critic "configura agent" python3 zabbix/configura.py agent
prova "configura agent (repetit)" python3 zabbix/configura.py agent
critic "arriben dades de srv01" espera 180 te_valor srv01 system.uptime
valor srv01 agent.ping
echo "  sense la clau:"; docker compose exec -T zabbix zabbix_get -s 172.30.60.11 -k agent.ping 2>&1 | head -3

titol "L3 · SNMPv3"
critic "configura snmp" python3 zabbix/configura.py snmp
critic "sw01 respon per SNMPv3" espera 180 te_valor sw01 system.name
docker compose exec -T sw01 sh -c 'snmpwalk -v2c -c public -t1 -r0 127.0.0.1 sysName 2>&1; snmpwalk -v3 -l authPriv -u monitor -a SHA-256 -A "$(cat /run/secrets/snmp_auth)" -x AES -X "$(cat /run/secrets/snmp_priv)" 127.0.0.1 IF-MIB::ifOperStatus 2>&1' | head
z "[z('task.create',type=6,request={'itemid':i['itemid']}) for i in z('item.get',host='sw01',search={'key_':'walk'},output=['itemid'])]"
prova "descobreix els ports" espera 240 te_valor sw01 net.if.status

titol "L4 · Serveis"
critic "configura serveis" python3 zabbix/configura.py serveis
prova "la intranet es comprova" espera 120 te_valor web01 web.test.fail
prova "caducitat del certificat" espera 180 te_valor srv01 intranet.caducitat
prova "mètrica de la còpia" espera 90 te_valor srv01 copia.hores
valor srv01 copia.estat; valor srv01 intranet.caducitat
z "z('item.get',group='Laboratori',filter={'state':1},output=['key_','error'],selectHosts=['host'])"

titol "L5 · Avisos"
critic "configura alertes" python3 zabbix/configura.py alertes
if [ "$part" = avisos ]; then
sleep 15
for a in "web La intranet no funciona" "copia Fa més d'un dia" "cert El certificat de la intranet" "cable Link down"; do
  neteja; t=$SECONDS; avaries/avaria.sh "${a%% *}" >/dev/null 2>&1
  prova "avaria ${a%% *}" espera 240 te_avis "PROBLEMA.*${a#* }"
  [ "$malament" -eq 0 ] || { z "z('alert.get',output=['status','error','subject'],limit=5)"; exit 1; }
  echo "    $((SECONDS-t)) s · $(avisos | grep text | head -2)"
  python3 zabbix/mira.py
  avaries/avaria.sh arregla >/dev/null 2>&1
  prova "  resolt" espera 420 te_avis "RESOLT.*${a#* }"
done
espera 300 bash -c 'python3 zabbix/mira.py | grep -q "^0 problemes"'; python3 zabbix/mira.py

mesura_armari() { neteja; avaries/avaria.sh armari >/dev/null 2>&1; sleep 300; ultim=$(quants PROBLEMA); echo "  $1: $ultim avisos"; avisos | grep -E 'hora|text' | paste - - ; avaries/avaria.sh arregla >/dev/null 2>&1; espera 420 bash -c 'python3 zabbix/mira.py | grep -q "^0 problemes"'; python3 zabbix/mira.py; sleep 30; }
mesura_armari "Armari SENSE dependències"
prova "configura dependències" python3 zabbix/configura.py dependencies
mesura_armari "Armari AMB dependències"
prova "amb dependències, un sol avís" [ "$ultim" -eq 1 ]

fi

titol "L6 · Rols"
prova "configura lectura" python3 zabbix/configura.py lectura
python3 - <<'P'
import sys; sys.path.insert(0,"zabbix")
from zbx import *
l=Zabbix((SECRETS/"zabbix_lectura").read_text())
print("  màquines que veu:",[h["host"] for h in l("host.get",output=["host"])])
for m,p in (("host.create",{"host":"x"}),("user.create",{"username":"x"})):
    try: l.crida(m,p); print("  MALAMENT",m)
    except ErrorZabbix as e: print("  ",e)
print("  macros:",l("usermacro.get",output="extend"))
P
if [ "$part" = avisos ]; then
titol "L6 · Còpies"
c=$(zabbix/copia.sh); echo "  $c"; c=${c%% *}
z "z('hostgroup.create',name='Posterior a la copia')" >/dev/null
head -c 2000 "$c" > copies/trencada.dump.gpg
prova "una còpia malmesa es rebutja" bash -c '! zabbix/restaura.sh copies/trencada.dump.gpg'
prova "restaura" bash -c "zabbix/restaura.sh $c 2>&1 | tail -1"
espera 120 bash -c 'python3 zabbix/mira.py'
z "z('hostgroup.get',output=['name'],filter={'name':['Laboratori','Posterior a la copia']})"
else

if [ "$part" = captures ]; then
  python3 zabbix/configura.py dependencies; prometheus/copia_metrica.sh
  docker compose --profile metriques --profile nagios up -d --build --quiet-pull 2>&1 | tail -3
  critic "Grafana respon" espera 240 curl -sf --cacert secrets/ca.crt https://localhost:3000/api/health
  sleep 300; avaries/avaria.sh web; avaries/avaria.sh copia; prometheus/copia_metrica.sh; sleep 240
  python3 zabbix/mira.py; exit
fi

titol "L7 i L8 · Grafana i Prometheus"
prometheus/copia_metrica.sh; t=$SECONDS
docker compose --profile metriques up -d --quiet-pull 2>&1 | tail -12
G=(curl -s --cacert secrets/ca.crt -u "admin:$(cat secrets/grafana)")
prova "Grafana respon" espera 240 curl -sf --cacert secrets/ca.crt https://localhost:3000/api/health
echo "  $((SECONDS-t)) s"
for f in zabbix prometheus; do echo "  $f: $("${G[@]}" "https://localhost:3000/api/datasources/uid/$f/health")"; done
"${G[@]}" -H 'Content-Type: application/json' https://localhost:3000/api/ds/query -d "$(python3 -c '
import json; d=json.load(open("grafana/dashboards/laboratori.json")); print(json.dumps({"from":"now-30m","to":"now","queries":[{**d["panels"][0]["targets"][0],"intervalMs":15000,"maxDataPoints":100}]}))')" | head -c 700; echo
P() { curl -s --data-urlencode "query=$1" http://127.0.0.1:9090/api/v1/query | python3 -c 'import sys,json; [print("   ",{k:v for k,v in r["metric"].items() if k in("job","name","instance","alertname","alertstate")},r["value"][1]) for r in json.load(sys.stdin)["data"]["result"]]'; }
sleep 60; P up; P 'topk(5,container_memory_working_set_bytes{name!=""})'; P copia_hores; P '(probe_ssl_earliest_cert_expiry-time())/86400'
docker compose exec -T prometheus promtool check config /etc/prometheus/prometheus.yml
neteja; avaries/avaria.sh web; prova "Alertmanager avisa" espera 180 te_avis "firing: La intranet"; avisos; avaries/avaria.sh arregla >/dev/null 2>&1

titol "L9 · Nagios"
docker compose --profile nagios up -d --build --quiet-pull 2>&1 | tail -3
prova "Nagios comprova" espera 180 bash -c 'nagios/estat.sh | grep -q "Intranet *OK"'; sleep 60
nagios/estat.sh; docker compose logs nagios | tail -15
docker compose exec -T nagios sh -c 'nagios4 --version | head -2 | tail -1; dpkg-query -W nagios4'
echo "  web sense contrasenya: $(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8085/nagios4/) $(curl -s -o /dev/null -w '%{http_code}' 'http://127.0.0.1:8085/cgi-bin/nagios4/status.cgi?host=all')"

checkmk

titol "L10 · Pandora"
t=$SECONDS; docker compose --profile pandora up -d --quiet-pull 2>&1 | tail -3
prova "la consola respon" espera 400 curl -sfL -o /dev/null http://127.0.0.1:8087/pandora_console/; echo "  $((SECONDS-t)) s"
sleep 30; prova "envia" pandora/envia.sh
D() { docker compose exec -T pandora-bd sh -c "mariadb -upandora -p\"\$MARIADB_PASSWORD\" pandora -e \"$1\""; }
sleep 45; D 'select a.alias,m.nombre,e.datos,e.estado from tagente a join tagente_modulo m using(id_agente) join tagente_estado e using(id_agente_modulo)'
curl -s -c /tmp/g -b /tmp/g http://127.0.0.1:8087/pandora_console/index.php -o /dev/null
echo "  admin/pandora: $(curl -sL -c /tmp/g -b /tmp/g -d 'nick=admin&pass=pandora&login=1&login_button=Login' 'http://127.0.0.1:8087/pandora_console/index.php?login=1' | grep -ciE 'logout|bye=bye')"
D 'select version()'; docker compose exec -T pandora ls -la /var/spool/pandora/data_in | head; docker compose logs pandora | tail -20

fi

titol "Mesures"
memoria; docker images --format '{{.Repository}}:{{.Tag}} {{.Size}}' | sort; docker compose --profile '*' ps -a --format '{{.Name}} {{.Status}}'
free -m | head -2
[ "$malament" -eq 0 ] || docker compose logs --tail 40 zabbix grafana srv01 sw01
echo; echo "═══ $be bé, $malament malament"; [ "$malament" -eq 0 ]
