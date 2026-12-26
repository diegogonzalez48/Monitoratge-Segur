# L5 · Avisos que es llegeixen

!!! abstract "En 1 minut"
    El problema del monitoratge no és que no avisi: és que **avisa massa** i la gent el silencia. En aquesta lliçó faràs que arribi el missatge que importa, a qui toca, i que els altres callin.

## 1 · Qui rep què

```bash
python3 zabbix/configura.py alertes
```

| Peça | Què decideix | Al laboratori |
| --- | --- | --- |
| *Media type* | **Per on** s'envia | Un receptor de proves |
| Usuari i *media* | **Qui** el rep i a quines hores | `guardia`, sempre |
| *Action* | **Quan** s'envia | Gravetat mitjana o més, i grup *Laboratori* |

L'usuari `guardia` no pot entrar al web: només existeix per rebre avisos.

Prova-ho. El receptor ensenya tot el que rep:

```bash
docker compose logs -f receptor &
avaries/avaria.sh copia
```

```text
zabbix | PROBLEMA srv01: Fa més d'un dia que no hi ha còpia
```

![Els problemes a Zabbix](assets/captures/zabbix-problemes.jpg)

A les proves, cada avaria va trigar entre 20 i 90 segons a convertir-se en un missatge.

## 2 · Cau l'armari

Ara la prova important. Algú desendolla l'armari: cauen el commutador i els dos servidors que en pengen.

```bash
avaries/avaria.sh armari
```

Va passar **una** cosa. Això és el que va arribar a les proves:

```text
PROBLEMA sw01: Network Generic Device: Unavailable by ICMP ping
PROBLEMA web01: web01 no respon
PROBLEMA srv01: srv01 no respon
PROBLEMA web01: La intranet no funciona
PROBLEMA srv01: Linux: Zabbix agent is not available (for 3m)
```

**Cinc missatges amb només tres equips.** Amb un commutador de 48 ports, en serien desenes, i el que importa quedaria enterrat a sota.

## 3 · Dependències

Si `sw01` no respon, ja sabem que `srv01` i `web01` tampoc: no cal dir-ho.

```bash
avaries/avaria.sh arregla
python3 zabbix/configura.py dependencies
avaries/avaria.sh armari
```

Ara arriba **un sol missatge**, el del commutador. El guió ha omplert la pestanya *Dependencies* de cada avís.

!!! warning "L'ordre importa, i ho vam aprendre fallant"
    El primer cop, amb les dependències posades, encara en van arribar **tres**. La web es comprovava més de pressa que el commutador, i el seu avís sortia abans que Zabbix sabés que `sw01` havia caigut. La regla: **el que és a dalt s'ha
    de detectar abans que el que en penja**. Per això `sw01` avisa amb 45 segons i les màquines, amb 75.

!!! note "Els avisos descoberts"
    Zabbix no deixa posar dependències a mà als avisos que ha creat una regla de descobriment, com els de cada targeta de xarxa. S'han de posar a la plantilla.

## 4 · Telegram

Aquest pas és opcional i necessita un compte. A Zabbix, *Alerts ‣ Media types* ja porta **Telegram** preparat:

1. A Telegram, parla amb `@BotFather`, envia `/newbot` i guarda el testimoni.
2. Crea un **grup** per a la guàrdia i afegeix-hi el bot.
3. A *Media types ‣ Telegram*, posa el testimoni a `api_token` i **activa'l**.
4. A l'usuari `guardia`, afegeix un *media* de tipus Telegram amb l'identificador del grup, i a l'*action*, afegeix-hi aquest canal.

!!! danger "🔒 Seguretat: què surt de l'empresa"
    Un missatge com «dc01, Windows Server 2025, disc C: ple» viatja a una empresa de fora i es queda als mòbils. Envia el mínim: quin servei, quina gravetat i un enllaç. El detall, a Zabbix, amb contrasenya. I el testimoni del bot és una
    contrasenya: si es filtra, qualsevol pot escriure al grup fent-se passar pel monitoratge.

!!! warning "No provat"
    Telegram no entra a les proves automàtiques. El receptor del laboratori fa el mateix paper sense cap compte.

## 5 · Un avís ben fet

| Malament | Bé |
| --- | --- |
| `Trigger 13562: PROBLEM` | «Fa 3 dies que no hi ha còpia de srv01» |
| Tothom ho rep tot | Cada equip rep el seu |
| Avisa cada 5 minuts fins que algú plora | Un avís, i un altre al cap d'una hora si ningú l'ha reconegut |
| No diu quan s'acaba | També envia el «RESOLT» |
| Sona durant una actualització prevista | *Data collection ‣ Maintenance* |

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| Hi ha el problema però no arriba res | *Media type disabled*: els canals creats per l'API **neixen desactivats** | *Alerts ‣ Media types*, activa'l |
| *No media defined for user* | L'usuari no té cap canal | Pestanya *Media* de l'usuari |
| No arriba i no hi ha cap error | L'usuari no té permís de lectura sobre la màquina | Mira els permisos del seu grup |

Els errors d'enviament són a *Reports ‣ Action log*. El primer d'aquesta taula ens va passar de debò: Zabbix veia les quatre avaries i no n'explicava cap.

??? question "Repte"
    Fes que, si ningú reconeix un problema de gravetat alta en 15 minuts, l'avís vagi també a una segona persona. Prova-ho amb `avaria.sh web`.
