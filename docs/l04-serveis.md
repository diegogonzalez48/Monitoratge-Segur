# L4 · Webs, certificats i còpies

!!! abstract "En 1 minut"
    Que el servidor respongui al ping no vol dir que la web funcioni. Aquí vigilaràs **el que nota la persona**: que la intranet diu el que ha de dir, que el certificat no caduca i que la còpia d'ahir s'ha fet.

```bash
python3 zabbix/configura.py serveis
```

## 1 · La web

Un *web scenario* obre la pàgina cada 30 segons i comprova **dues** coses:

| Comprovació | Per què no n'hi ha prou amb l'altra |
| --- | --- |
| El codi és `200` | Una pàgina d'error pot dir coses maques amb un 503 |
| Hi surt el text «Tot funciona» | Una aplicació trencada pot respondre 200 amb una pàgina en blanc |

Es demanen **tres** comprovacions fallides seguides abans d'avisar. Un tall d'un segon no ha de despertar ningú.

## 2 · El certificat

L'agent de `srv01` baixa el certificat i el dona en JSON. D'aquí, un **element dependent** en treu només la data:

| Peça | Valor |
| --- | --- |
| Element pare | `web.certificate.get[web01.empresa.lab,443,172.30.60.21]` |
| Element dependent | JSONPath `$.x509.not_after.timestamp` |
| Avís | `last(/srv01/intranet.caducitat)-now()<21d` |

Una sola visita a la web, i en pots treure totes les dades que vulguis. Els certificats públics duren cada cop menys, i una data al calendari ja no és suficient.

## 3 · La còpia que no s'ha fet

Aquest és **el guió central del curs**. Mira quantes hores té l'última còpia, i les quatre eines el faran servir sense canviar-ne ni una línia:

```bash
--8<-- "exemples/comprovacio/check_copia.sh"
```

Prova'l tu primer:

```bash
comprovacio/check_copia.sh dades/copies 26 50; echo "codi: $?"
```

```text
OK - fa 0 h de l'última còpia | hores=0;26;50;0 mida=200000B
codi: 0
```

L'agent l'executa perquè li hem ensenyat una clau nova, amb `UserParameter`:

```ini
UserParameter=copia.hores,/opt/comprovacio/check_copia.sh --hores /srv/copies
```

És una ordre **fixa**: el servidor pot demanar `copia.hores`, però no pot canviar el que s'executa.

!!! tip "26 hores i no 24"
    La còpia d'avui pot trigar una mica més que la d'ahir. Amb 24 hores justes, tindries un avís fals cada dos per tres.

!!! warning "Que hi hagi un fitxer no vol dir que serveixi"
    El guió detecta una còpia buida, però no una còpia corrupta. Això només ho saps **restaurant-la**.

## 4 · Trencar-ho

```bash
avaries/avaria.sh web      # la intranet respon 503
avaries/avaria.sh copia    # l'última còpia té tres dies
avaries/avaria.sh cert     # el certificat caduca d'aquí a 5 dies
python3 zabbix/mira.py
```

```text
Alta        web01  La intranet no funciona
Alta        srv01  Fa més d'un dia que no hi ha còpia
Mitjana     srv01  El certificat de la intranet caduca d'aquí a menys de 21 dies
3 problemes
```

`avaries/avaria.sh arregla` ho torna a posar tot bé.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| L'element surt com a *Not supported* | L'agent no pot executar el guió o llegir la carpeta | Passa el ratolí per l'icona: hi ha l'error exacte |
| `copia.hores` val 9999 | No troba cap fitxer `copia-*` | El guió ho fa a posta: «no n'hi ha cap» també ha d'avisar |

??? question "Per què un 9999 i no un error?"
    Perquè un element amb error **es queda callat**: l'avís no salta. Si algú esborra totes les còpies, ho has de saber.

??? question "Repte"
    Afegeix un avís per si la còpia d'avui és la meitat de petita que la d'ahir. Quina dada et falta i d'on la treus?
