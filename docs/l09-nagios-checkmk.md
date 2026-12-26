# L9 · Nagios i Checkmk

!!! abstract "En 1 minut"
    **Nagios** és l'avi de tots: fitxers de text i ordres que tornen 0, 1, 2 o 3. Encara n'hi ha molts en marxa, i un dia potser n'heretaràs un. **Checkmk** Community porta el nucli de Nagios a dins, però ho descobreix gairebé tot sol.

## Nagios: el conveni que ha sobreviscut

| Codi | Estat |
| --- | --- |
| 0 | OK |
| 1 | WARNING |
| 2 | CRITICAL |
| 3 | UNKNOWN |

Un connector de Nagios és **qualsevol programa** que escrigui una línia i acabi amb un d'aquests codis. El `check_copia.sh` de la L4 ja ho és, i per això aquí funciona sense tocar res.

```bash
docker compose --profile nagios up -d --build
nagios/estat.sh
```

```text
localhost  Copia                OK          OK - fa 0 h de l'última còpia
web01      Certificat           OK          OK - Certificate 'web01.empresa.lab' will expire on Thu Mar 25 23:48:49 2027 +0000.
web01      Intranet             OK          HTTP OK: HTTP/1.1 200 OK - 369 bytes in 0.004 second response time
```

La configuració és text. Fixa't en `parents`: és la dependència de la [L5](l05-avisos.md), escrita en una línia.

??? example "lab.cfg"
    ```text
    --8<-- "exemples/nagios/lab.cfg"
    ```

El web és a `http://127.0.0.1:8085/nagios4/`, amb un túnel SSH. Així es veia amb dues avaries:

![Nagios amb la còpia i la intranet en vermell](assets/captures/nagios-serveis.jpg)

L'error d'SSH **no és cap avaria nostra**: Ubuntu porta uns exemples que vigilen un SSH que aquí no hi és. Un vermell que «ja se sap» és el primer pas perquè ningú miri els altres.

### Si n'heretes un

!!! danger "🔒 Seguretat: dues coses que vam trobar"
    1. **El web no demana contrasenya.** Amb el paquet d'Ubuntu 26.04 tal com ve, vam poder obrir l'estat de tot des d'una adreça privada sense identificar-nos: la configuració dona permís a totes les xarxes privades. A la teva xarxa,
       això és tothom.
    2. **És una versió antiga.** El paquet és la 4.4.6, i l'agost de 2026 es van publicar vulnerabilitats que es corregeixen a la 4.5.13 i la 4.5.14. Consulta l'[estat a Ubuntu](https://ubuntu.com/security/CVE-2026-48554) abans de fer-lo servir.

Pla per heretar-lo bé: còpia de `/etc/nagios4`, contrasenya i HTTPS al web, llista de comprovacions que encara importen, i passar-les a poc a poc a l'eina nova. Els connectors propis es poden reaprofitar.

## Checkmk: descobrir en lloc d'escriure

```bash
docker compose --profile checkmk up -d --build
checkmk/configura.py
```

El guió dona d'alta `sw01`, amb SNMPv3, i `srv02`, amb l'agent. A `srv02` va trobar 9 serveis i a `sw01`, 24, sense que n'escrivíssim cap. Entre ells, la nostra còpia, que aquí és una **comprovació local**: el mateix guió, amb la
sortida en una sola línia.

```text
0 Copia hores=0;26;50 OK - fa 0 h de l'última còpia
```

El web és a `http://127.0.0.1:8086/lab/`, amb l'usuari `cmkadmin` i la contrasenya de `secrets/checkmk.env`.

!!! warning "L'agent d'aquest laboratori no xifra"
    `srv02` és un contenidor i serveix l'agent en clar, només a l'adreça de Checkmk. En una màquina de debò, instal·la el paquet i registra-la, que ho xifra amb TLS:

    ```bash
    sudo cmk-agent-ctl register --hostname srv02 --server mon01.empresa.lab --site lab --user agent_registration
    ```

!!! note "Noms nous"
    El que ara es diu *Checkmk Community* es deia *Checkmk Raw*. Als tutorials vells el trobaràs amb aquell nom. Algunes funcions són només a les edicions de pagament: mira-ho abans de prometre res a un client.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| Nagios no engega | Una errada en un fitxer | `docker compose exec nagios nagios4 -v /etc/nagios4/nagios.cfg` diu la línia |
| Checkmk: *Services unmonitored* | Ha trobat serveis i ningú els ha acceptat | *Setup ‣ Hosts ‣ Run service discovery ‣ Accept all* |
| Canvies coses a Checkmk i no passa res | Falta activar | El botó groc *Changes ‣ Activate* |

??? question "Repte"
    Escriu un connector de Nagios que avisi si queden menys de 5 GB al disc. Prova els quatre codis de sortida i fes-lo servir també a Zabbix.
