# L6 · Rols, xifratge i còpies

!!! abstract "En 1 minut"
    Un servidor de monitoratge sap on és tot, quina versió té i com entrar-hi a mirar. És dels primers llocs que buscaria un atacant. En aquesta lliçó li dones a cadascú **només el que necessita**, i fas una còpia que saps restaurar.

## 1 · Un usuari que només llegeix

Grafana (L7) necessita llegir les dades de Zabbix, res més. El guió crea un rol, un grup, un usuari i un testimoni:

```bash
python3 zabbix/configura.py lectura
```

| Peça | Límit |
| --- | --- |
| Rol «Només API de lectura» | Catorze crides, totes acabades en `.get` |
| Grup «Lectura per API» | Només veu el grup *Laboratori*, i no pot entrar al web |
| Testimoni | Es pot anul·lar sense tocar res més |

A les proves vam intentar passar-nos de la ratlla amb aquest testimoni:

```text
màquines que veu: ['srv01', 'sw01', 'web01']
host.create: Application error. No permissions to call "host.create".
user.create: Application error. No permissions to call "user.create".
```

I les claus SNMP? Demanant les macros, surten els noms `{$SNMP.AUTH}` i `{$SNMP.PRIV}`, **però no el valor**: per això són macros secretes.

## 2 · Repàs del xifratge

| Camí | Com va | Des de |
| --- | --- | --- |
| Navegador → web | HTTPS amb la CA del laboratori | L1 |
| Agents ↔ servidor | TLS amb clau compartida (PSK) | L2 |
| Commutadors → servidor | SNMPv3 `authPriv` | L3 |
| Servidor → base de dades | Sense xifrar, dins de la xarxa interna de Docker | — |

L'última fila és acceptable mentre siguin a la mateixa màquina. Si un dia separes la base de dades, posa-hi TLS.

## 3 · Còpia xifrada

La base de dades conté la configuració, l'historial, les claus dels agents i les macros secretes. La còpia, doncs, va xifrada:

```bash
zabbix/copia.sh
```

```bash
--8<-- "exemples/zabbix/copia.sh"
```

!!! danger "🔒 Seguretat: la clau, en un altre lloc"
    `secrets/clau_copies` obre totes les còpies. Si la guardes al costat de la còpia, no serveix de res; si la perds, tampoc. Desa'n una al gestor de contrasenyes de l'equip.

## 4 · Restaurar

Crea una cosa qualsevol a Zabbix, per exemple un grup de màquines. Després:

```bash
zabbix/restaura.sh copies/zabbix-<data>.dump.gpg
```

El grup ha de desaparèixer, i la resta ha de ser-hi. El guió **primer desxifra** la còpia i només llavors toca la base de dades. Prova-ho amb una còpia trencada:

```bash
head -c 2000 copies/zabbix-<data>.dump.gpg > copies/trencada.dump.gpg
zabbix/restaura.sh copies/trencada.dump.gpg
```

```text
ATURAT: no es pot obrir la còpia. La base de dades no s'ha tocat.
```

## 5 · Actualitzar

La 8.0 és LTS, amb suport complet fins al novembre de 2029 i limitat fins al novembre de 2031. Dins de la 8.0:

1. Còpia, i comprova que s'obre.
2. Canvia `ZABBIX=` a `exemples/.env`.
3. `docker compose pull && docker compose up -d`.
4. `docker compose logs -f zabbix`, fins que digui que ha engegat.

## Llista de comprovació

- [ ] `Admin` no té la contrasenya de fàbrica, i té segon factor.
- [ ] Cada persona té el seu compte. Ningú fa servir `Admin` cada dia.
- [ ] Cap equip amb SNMP v1 o v2c.
- [ ] Cada agent té la seva pròpia clau.
- [ ] `system.run` desactivat a tot arreu.
- [ ] Una còpia restaurada aquest trimestre.
- [ ] Algú s'assabenta si **Zabbix** cau (L8).

??? question "Repte"
    Crea un rol per als tècnics de primer nivell: han de poder veure els problemes i reconèixer-los, però no canviar cap màquina. Demostra els dos casos.
