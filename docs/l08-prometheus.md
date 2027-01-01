# L8 · Contenidors amb Prometheus

!!! abstract "En 1 minut"
    Els contenidors neixen i moren sols: donar-los d'alta un per un no té sentit. **Prometheus** va cada 15 segons a buscar números a unes adreces, els desa amb etiquetes i deixa fer preguntes amb un llenguatge propi, **PromQL**.

## Les peces

[![Prometheus llegeix tres exportadors, envia avisos a Alertmanager i Grafana hi consulta](assets/images/prometheus-peces.svg){ width="800" loading=lazy }](assets/images/prometheus-peces.svg)

| Contenidor | Què fa |
| --- | --- |
| `prometheus` | Recull, desa i avalua les regles |
| `node-exporter` | Dona els números de la màquina |
| `cadvisor` | Dona els números de cada contenidor |
| `blackbox` | Visita webs i explica com ha anat |
| `alertmanager` | Agrupa, fa callar i envia els avisos |

Un **exportador** és una pàgina web amb números. Mira'n una:

```bash
docker compose exec prometheus wget -qO- http://node-exporter:9100/metrics | grep ^node_load
```

## 1 · Primeres preguntes

Prometheus no demana contrasenya, i per això aquí només escolta a la mateixa màquina. Entra-hi amb un túnel, des del teu ordinador:

```bash
ssh -L 9090:127.0.0.1:9090 usuari@mon01      # i obre http://localhost:9090
```

| Pregunta | PromQL |
| --- | --- |
| A qui puc llegir? | `up` |
| Quins cinc contenidors gasten més memòria? | `topk(5, container_memory_working_set_bytes{name!=""})` |
| Quanta CPU gasta cadascun? | `rate(container_cpu_usage_seconds_total{name!=""}[2m])` |
| Quants dies queden de certificat? | `(probe_ssl_earliest_cert_expiry - time()) / 86400` |

Resposta real a la segona, al laboratori:

```text
monitoratge-grafana-1    276643840
monitoratge-bd-1         192688128
monitoratge-zabbix-1     116965376
monitoratge-cadvisor-1    91320320
monitoratge-web-1         72237056
```

!!! tip "Per què `rate`"
    Un comptador només puja: «segons de CPU des que va engegar». Sol no diu res. `rate(…[2m])` et dona **a quin ritme** puja, que és el que vols saber.

## 2 · La nostra còpia, també aquí

El mateix guió de la L4, desat com un número que `node-exporter` llegeix:

```bash
prometheus/copia_metrica.sh
```

Posa'l en un temporitzador cada 5 minuts. Després, `copia_hores` ja es pot consultar.

## 3 · Regles i avisos

```yaml
--8<-- "exemples/prometheus/regles.yml"
```

`for: 30s` vol dir que ha de durar 30 segons: és el «tres vegades seguides» de Zabbix. Prova-ho:

```bash
avaries/avaria.sh web
curl -s http://127.0.0.1:8088/
```

```json
{ "hora": "23:48:48", "de": "alertmanager", "text": "firing: La intranet no funciona (https://172.30.60.21/)" }
```

!!! warning "El silenci no vol dir que vagi bé"
    Si `blackbox` s'atura, `probe_success` **deixa d'existir**, i una regla sobre una dada que no hi és no salta mai. Per això hi ha `ObjectiuPerdut`, que mira `up`. És l'error més perillós de Prometheus.

## 4 · Qui vigila el vigilant

Si `mon01` cau, cauen Zabbix, Prometheus i tots els avisos alhora, i no te n'assabentes. Cal una comprovació **des de fora**: una altra màquina que miri cada minut si `https://mon01.empresa.lab:8443` respon i que avisi per un camí
diferent.

!!! danger "🔒 Seguretat: el preu de cAdvisor"
    Per veure tots els contenidors, `cadvisor` llegeix el disc sencer i el sòcol de Docker. Qui el controlés podria veure-ho gairebé tot. Per això no té cap port obert, només el llegeix Prometheus, i la versió és fixa. El mateix val per
    a `node-exporter`: les mètriques diuen quin sistema tens i de quina versió.

## Zabbix o Prometheus?

| | Zabbix | Prometheus |
| --- | --- | --- |
| Pensat per a | Màquines que duren anys | Contenidors que duren hores |
| Es configura | Al web o per API | En fitxers, a git |
| Commutadors | Molt bé, amb plantilles | Es pot, amb més feina |
| Usuaris i permisos | Sí | No en té |
| Historial llarg | Sí | Pensat per a setmanes |

No cal triar: moltes empreses tenen tots dos i un Grafana al damunt.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `up` val 0 | No hi arriba o l'adreça és dolenta | *Status ‣ Target health* diu l'error |
| Una regla no salta mai | L'expressió no torna res | Prova-la sola al web |
| Canvies `prometheus.yml` i no passa res | No s'ha rellegit | `docker compose restart prometheus` |

Abans de reiniciar, comprova el fitxer: `docker compose exec prometheus promtool check config /etc/prometheus/prometheus.yml`.

??? question "Repte"
    Escriu una regla que avisi si un contenidor del projecte passa de 500 MB durant 5 minuts. Demostra que funciona sense esperar que passi de debò.
