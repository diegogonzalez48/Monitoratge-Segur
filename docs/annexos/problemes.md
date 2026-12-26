# B · Resolució de problemes

## Per ordre

1. `docker compose ps`: algun contenidor es reinicia?
2. `docker compose logs --tail 30 <nom>`: què diu l'última línia?
3. L'eina rep dades? Mira l'**hora** de l'última, no el valor.
4. La màquina respon a mà? `zabbix_get`, `snmpwalk`, `curl`.

## Del laboratori

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `Falta secrets/zabbix_admin` | No has desat el testimoni | [L1, pas 4](../l01-installa.md) |
| `Not authorized` als guions | Testimoni caducat o anul·lat | Crea'n un de nou |
| `CERTIFICATE_VERIFY_FAILED` | Has refet la CA i el web encara té el certificat vell | `docker compose restart web grafana` |
| `Address already in use` en engegar | Una altra xarxa de Docker fa servir 172.30.60.0/24 | `docker network ls` i esborra la que sobri |
| `port is already allocated` | El port 3000 o el 8443 és ocupat | Canvia el primer número a `ports:` |
| La màquina es queda sense memòria | Checkmk en necessita més d'1 GB | Atura el perfil que no facis servir |
| Poc disc | Amb totes les eines són uns 12 GB d'imatges | `docker image rm` de les que ja hagis fet |

## Avisos

| Símptoma | Mira |
| --- | --- |
| No arriba cap avís | *Reports ‣ Action log*, columna *Status* |
| N'arriben massa | Dependències i gravetat mínima de l'*action* ([L5](../l05-avisos.md)) |
| Arriben tard | L'interval de l'element per les vegades que n'exigeix l'expressió |
| Va i ve tota l'estona (*flapping*) | Demana més comprovacions seguides, o un llindar diferent per tancar-lo |

## Tornar a començar

```bash
docker compose --profile '*' down -v
rm -rf secrets dades copies
./prepara.sh && docker compose up -d
```

Esborra **també** les còpies i les claus. Si vols conservar res, copia-ho abans.
