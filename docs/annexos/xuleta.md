# A · Full de referència

## El laboratori

Des de la carpeta `exemples/`:

| Vull… | Ordre |
| --- | --- |
| Engegar Zabbix | `docker compose up -d` |
| Afegir Grafana i Prometheus | `docker compose --profile metriques up -d` |
| Afegir una altra eina | `docker compose --profile nagios up -d --build` (o `checkmk`, `pandora`) |
| Parar-ho tot sense perdre dades | `docker compose --profile '*' stop` |
| **Esborrar-ho tot**, dades incloses | `docker compose --profile '*' down -v` |
| Veure els problemes | `python3 zabbix/mira.py` |
| Veure els avisos rebuts | `curl -s http://127.0.0.1:8088/` |
| Fer una còpia de Zabbix | `zabbix/copia.sh` |

## Els passos de Zabbix

`python3 zabbix/configura.py` seguit de: `agent` (L2), `snmp` (L3), `serveis` (L4), `alertes` i `dependencies` (L5), `lectura` (L6). Cada pas es pot repetir.

## Avaries

`avaries/avaria.sh` seguit de: `web`, `copia`, `cert`, `cable`, `agent`, `armari`, `sorpresa` o `arregla`.

## On és cada web

| Eina | Adreça | Usuari | Contrasenya |
| --- | --- | --- | --- |
| Zabbix | `https://mon01.empresa.lab:8443` | `Admin` | La que has posat a la L1 |
| Grafana | `https://mon01.empresa.lab:3000` | `admin` | `secrets/grafana` |
| Prometheus | `127.0.0.1:9090`, amb túnel | — | — |
| Nagios | `127.0.0.1:8085/nagios4/`, amb túnel | — | — |
| Checkmk | `127.0.0.1:8086/lab/`, amb túnel | `cmkadmin` | `secrets/checkmk.env` |
| Pandora | `127.0.0.1:8087/pandora_console/`, amb túnel | `admin` | `pandora`: canvia-la |

Tots els túnels de cop: `ssh -L 9090:127.0.0.1:9090 -L 8085:127.0.0.1:8085 -L 8086:127.0.0.1:8086 -L 8087:127.0.0.1:8087 usuari@mon01`

## Expressions de Zabbix

| Vull avisar si… | Expressió |
| --- | --- |
| Cinc pings seguits fallen | `max(/web01/icmpping,#5)=0` |
| La mitjana de 5 minuts passa de 90 | `avg(/srv01/system.cpu.util,5m)>90` |
| Fa 10 minuts que no arriba cap dada | `nodata(/srv01/agent.ping,10m)=1` |
| Falten menys de 21 dies per a una data | `last(/srv01/intranet.caducitat)-now()<21d` |

## PromQL

| Pregunta | Expressió |
| --- | --- |
| Ritme d'un comptador | `rate(comptador_total[2m])` |
| Els cinc primers | `topk(5, mètrica)` |
| Suma per etiqueta | `sum by (name) (mètrica)` |
| La dada ha desaparegut | `absent(mètrica)` |

## Ports

| Port | Què | Qui truca a qui |
| --- | --- | --- |
| 10050/tcp | Agent de Zabbix, passiu | Servidor → agent |
| 10051/tcp | Agent de Zabbix, actiu | Agent → servidor |
| 161/udp | SNMP | Servidor → equip |
| 162/udp | *Traps* SNMP | Equip → servidor |
| 6556/tcp | Agent de Checkmk | Servidor → agent |
| 9100/tcp | `node-exporter` | Prometheus → màquina |
| 41121/tcp | Tentacle, de Pandora | Agent → servidor |
