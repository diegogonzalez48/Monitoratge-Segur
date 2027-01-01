# L2 · Agents

!!! abstract "En 1 minut"
    L'**agent** és un programa petit que viu a cada servidor i respon preguntes: quanta memòria queda, quin procés corre. Parlarà **xifrat** amb el servidor, amb una clau que només tenen tots dos.

## 1 · Donar d'alta srv01

[![Zabbix pregunta a un agent, per SNMP i visitant el web](assets/images/agent-snmp-web.svg){ width="800" loading=lazy }](assets/images/agent-snmp-web.svg)

```bash
python3 zabbix/configura.py agent
```

```text
  + hostgroup Laboratori
  + host srv01
  + item icmpping
  + trigger srv01 no respon
Fet
```

El guió fa el mateix que faries a *Data collection ‣ Hosts ‣ Create host*. Obre-la i mira què hi ha a cada lloc:

| Camp | Valor | Què vol dir |
| --- | --- | --- |
| Templates | *Linux by Zabbix agent* | Centenars d'elements i avisos ja fets |
| Interfaces | Agent, 172.30.60.11:10050 | On ha de preguntar |
| Encryption | PSK, `psk-srv01` | Sense la clau no es parla |

Al cap d'un minut, a *Monitoring ‣ Latest data* hi ha dades.

## 2 · Comprovar el xifratge

Pregunta a l'agent **sense** la clau, des del mateix servidor:

```bash
docker compose exec zabbix zabbix_get -s 172.30.60.11 -k agent.ping
```

```text
zabbix_get [115]: Get value error: cannot read from socket: [104] Connection reset by peer
```

L'agent penja. Sense xifratge, qualsevol equip que es fes passar pel servidor podria llegir què hi corre.

## 3 · En un Ubuntu de debò

Els equips del laboratori són contenidors. En un servidor teu, l'agent s'instal·la amb el paquet oficial del [repositori de Zabbix](https://www.zabbix.com/download) i es configura a `/etc/zabbix/zabbix_agent2.d/laboratori.conf`:

```ini
Server=10.10.10.50
ServerActive=10.10.10.50
Hostname=ubu01
TLSConnect=psk
TLSAccept=psk
TLSPSKIdentity=psk-ubu01
TLSPSKFile=/etc/zabbix/psk
```

```bash
openssl rand -hex 32 | sudo tee /etc/zabbix/psk >/dev/null
sudo chown root:zabbix /etc/zabbix/psk && sudo chmod 640 /etc/zabbix/psk
sudo systemctl restart zabbix-agent2
sudo ufw allow from 10.10.10.50 to any port 10050 proto tcp
```

Una clau **diferent per a cada màquina**: si en roben una, les altres no cauen.

## 4 · A Windows Server

Amb l'instal·lador MSI, des d'un PowerShell d'administrador (comprova el nom exacte del fitxer que has baixat):

```powershell
$clau = '<els 64 caràcters de la clau>'
msiexec.exe /i zabbix_agent2-8.0.1-windows-amd64-openssl.msi /qn SERVER=10.10.10.50 SERVERACTIVE=10.10.10.50 `
  HOSTNAME=dc01 TLSCONNECT=psk TLSACCEPT=psk TLSPSKIDENTITY=psk-dc01 TLSPSKVALUE=$clau
```

La plantilla és *Windows by Zabbix agent*.

!!! warning "No provat"
    Aquest apartat i l'anterior surten de la documentació oficial. Les proves automàtiques només fan servir l'agent en contenidor.

!!! danger "🔒 Seguretat: l'agent no ha d'executar ordres"
    L'element `system.run[…]` permet executar qualsevol ordre des del servidor. Ve **desactivat**: no l'activis. Si algú entrés a Zabbix, entraria a totes les màquines. Quan necessitis una dada nova, fes una ordre concreta amb
    `UserParameter`, com a la [L4](l04-serveis.md).

## Actiu o passiu

- **Passiu**: el servidor truca a l'agent (port 10050). Cal obrir el port a cada màquina.
- **Actiu**: l'agent truca al servidor (port 10051). Va bé per a portàtils i xarxes amb NAT, perquè no cal obrir res a la màquina.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `cannot find requested PSK identity` al registre del servidor | L'agent ja truca però la màquina encara no és d'alta | Normal fins que executes el guió |
| Quadre ZBX en vermell | Tallafocs, adreça o clau | Passa-hi el ratolí: hi surt l'error |
| La clau és bona i falla igualment | Identitat diferent a cada costat | `TLSPSKIdentity` distingeix majúscules |

??? question "Repte"
    Dona d'alta la teva màquina virtual amb la seva pròpia clau. Després canvia-li un caràcter a la clau i busca on surt l'error, al servidor i a l'agent.
