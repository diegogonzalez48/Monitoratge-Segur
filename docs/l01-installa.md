# L1 · Instal·lar-lo bé

!!! abstract "En 1 minut"
    Zabbix són tres peces: una **base de dades**, un **servidor** que pregunta i decideix, i un **web**. Les engegaràs amb Docker Compose, amb HTTPS des del primer minut i sense cap contrasenya escrita al repositori.

## 1 · Preparar mon01

Una màquina amb Ubuntu 26.04 i Docker CE instal·lat com a [Docker CE segur](https://diegogonzalez48.github.io/Docker-CE-Segur/). Amb 4 GB de memòria n'hi ha prou fins a la L8.

```bash
git clone https://github.com/diegogonzalez48/Monitoratge-Segur.git
cd Monitoratge-Segur/exemples
./prepara.sh
```

El guió crea, a `secrets/`, tot el que no pot ser públic: contrasenyes a l'atzar, la clau dels agents, les de SNMP, una CA de laboratori i els certificats. Llegeix-lo abans d'executar-lo.

??? example "prepara.sh"
    ```bash
    --8<-- "exemples/prepara.sh"
    ```

## 2 · Engegar

```bash
docker compose up -d
docker compose ps
```

A les proves, entre baixar les imatges i tenir el web a punt van passar uns 100 segons. Tot plegat ocupa uns 400 MB de memòria.

| Contenidor | Què és | Port |
| --- | --- | --- |
| `bd` | PostgreSQL 18 | Cap: només hi arriben el servidor i el web |
| `zabbix` | El servidor | 10051, on truquen els agents |
| `web` | La pàgina | 8443, HTTPS |
| `sw01`, `srv01`, `web01` | Els equips simulats, a 172.30.60.0/24 | Cap |
| `receptor` | Rep els avisos i els ensenya (L5) | 8088, només des de `mon01` |

## 3 · Entrar-hi

Importa `secrets/ca.crt` al navegador com a autoritat, i obre `https://mon01.empresa.lab:8443` (abans, posa el nom al DNS o al fitxer `hosts`). Si acceptes l'avís del certificat en lloc d'importar la CA, t'acostumes
a acceptar-los tots.

L'usuari és `Admin` i la contrasenya, `zabbix`. **Tothom la sap**, i és el primer que prova un atacant. Abans de res:

1. *User settings ‣ Profile ‣ Change password*.
2. *Users ‣ Authentication ‣ Multi-factor authentication*: activa el segon factor amb codi i aplica'l al grup dels administradors.

## 4 · Un testimoni per als guions

A les lliçons següents, uns guions curts parlen amb l'**API** de Zabbix. Per no donar-los la teva contrasenya, en crees un testimoni:

*Users ‣ API tokens ‣ Create API token*: usuari `Admin`, nom `guions`, caducitat el final del curs. Copia'l, que només es mostra una vegada:

```bash
( umask 077; read -rsp "Testimoni: " t; printf %s "$t" > secrets/zabbix_admin )
```

!!! note "Nou a la 8.0"
    En una instal·lació nova, l'API ve **tancada** per a tots els rols excepte el de superadministrador. És una bona decisió: a la [L6](l06-seguretat.md) l'obriràs només una mica, per a Grafana.

## Què ha quedat protegit

| Mesura | On és |
| --- | --- |
| Web només amb HTTPS | `web`, port 8443 |
| La base de dades no surt a la xarxa | `bd` no té `ports:` |
| Contrasenyes en fitxers, no en variables | `secrets:` del Compose |
| Els contenidors no poden guanyar privilegis | `no-new-privileges`, tret dels que ho necessiten, amb el motiu escrit al costat |
| Versions exactes | `exemples/.env` |

!!! danger "🔒 Seguretat: `secrets/` és la clau de tot"
    Conté la clau de la CA i les contrasenyes de tots els equips. La carpeta té permisos 700 i git la ignora. No la copiïs mai a un USB ni la pengis enlloc.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| El web diu *Database error* | Encara crea les taules | Espera un minut i mira `docker compose logs zabbix` |
| *CA cert does not include key usage extension* | CA feta amb una versió vella del guió | Python 3.13 i posteriors són més estrictes: esborra `secrets/*.crt` i `secrets/web*/ssl.*` i repeteix `prepara.sh` |
| *Zabbix server* surt en vermell: «agent is not available» | Ve d'alta de fàbrica amb un agent que aquí no hi és | A *Data collection ‣ Hosts*, desactiva-la o treu-li la plantilla de Linux |

??? question "Repte"
    Des d'una altra màquina, prova `nc -zv mon01 5432` i `nc -zv mon01 8443`. Què respon cada port i quina línia del Compose ho explica?
