# L3 · Commutadors amb SNMPv3

!!! abstract "En 1 minut"
    En un commutador no s'hi pot instal·lar cap agent. Però gairebé tots parlen **SNMP**: Zabbix pregunta per un número (un **OID**) i l'equip respon. Fes servir sempre la **versió 3**: les anteriors envien la contrasenya sense xifrar.

| Versió | Com s'identifica | Xifrat? |
| --- | --- | --- |
| v1 i v2c | Una paraula, la *community*. Sovint, `public` | **No** |
| v3 `authPriv` | Usuari i dues claus | Sí |

## 1 · Preguntar a mà

`sw01` és un commutador simulat, amb dos ports: `gi0-1` i `gi0-2`. Primer amb la versió vella i després amb la nova:

```bash
docker compose exec sw01 snmpwalk -v2c -c public 127.0.0.1 sysName
```

```text
Timeout: No Response from 127.0.0.1
```

```bash
docker compose exec sw01 sh -c 'snmpwalk -v3 -l authPriv -u monitor \
  -a SHA-256 -A "$(cat /run/secrets/snmp_auth)" \
  -x AES     -X "$(cat /run/secrets/snmp_priv)" 127.0.0.1 IF-MIB::ifOperStatus'
```

```text
IF-MIB::ifOperStatus.1 = INTEGER: up(1)
IF-MIB::ifOperStatus.2 = INTEGER: up(1)
…
```

Un `up(1)` per cada interfície. Zabbix fa això mateix cada pocs minuts.

## 2 · Donar-lo d'alta

```bash
python3 zabbix/configura.py snmp
```

Fa servir la plantilla *Network Generic Device by SNMP*, que **descobreix sola els ports**: no els has d'escriure. Mira'ls a *Latest data*, filtrant per `sw01`.

Les dues claus són **macros secretes**, `{$SNMP.AUTH}` i `{$SNMP.PRIV}`: Zabbix les fa servir, però ni tu les pots tornar a llegir.

## 3 · Un Catalyst de debò

```text
ip access-list standard GESTIO
 permit 10.10.10.50
!
snmp-server view LECTURA iso included
snmp-server group MONITOR v3 priv read LECTURA access GESTIO
snmp-server user monitor MONITOR v3 auth sha <clau-1> priv aes 128 <clau-2>
snmp-server location Armari 2
no snmp-server community public
no snmp-server community private
```

- `read` sense `write`: qui robi les claus podrà mirar, però no canviar res.
- `access GESTIO`: només contesta a `mon01`.
- L'usuari **no surt** a `show running-config`. Es comprova amb `show snmp user`.
- A Zabbix, tria **SHA1**, que és el que ofereix `auth sha` en molts IOS; el laboratori fa servir SHA-256.

Per a un MikroTik, a *IP ‣ SNMP*, crea una comunitat amb seguretat *private* i les dues claus, i desactiva `public`.

!!! warning "No provat en equips reals"
    La configuració de Cisco i MikroTik surt de la seva documentació. Els 2900/3500 XL són massa vells: comprova si la teva imatge té SNMPv3 amb xifratge i, si no, no els monitoris fora d'una xarxa aïllada. El DGS-1100-05 B1 tampoc
    no té SNMPv3.

## 4 · Estirar un cable

```bash
avaries/avaria.sh cable
```

Espera uns minuts i mira els problemes, al web o amb:

```bash
python3 zabbix/mira.py
```

Hi surt *Interface gi0-1(): Link down*. Torna-ho a connectar amb `avaries/avaria.sh arregla`.

!!! tip "No tots els ports mereixen un avís"
    El port d'un portàtil es desconnecta cada dia. La macro `{$IFCONTROL:"gi0-1"}` amb valor `0` apaga l'avís d'aquell port. Deixa'l encès als enllaços entre commutadors i als servidors.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| *Timeout* amb v3 | Clau, algorisme o llista d'accés | Prova-ho amb `snmpwalk` des de `mon01` abans de tocar Zabbix |
| *Unsupported security level* | L'equip exigeix `authPriv` i tu demanes menys | Posa *authPriv* |
| Dos equips es barregen | Tenen el mateix *engineID* (màquines clonades) | Canvia'l en un dels dos |

??? question "Repte"
    Captura amb `tcpdump -ni any udp port 161 -A` una pregunta v2c i una v3. Què hi pots llegir a cadascuna?
