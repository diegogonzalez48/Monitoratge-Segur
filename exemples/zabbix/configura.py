#!/usr/bin/env python3
"""Configura Zabbix per passos, un per lliçó. Es poden repetir.

    configura.py agent | snmp | serveis | alertes | dependencies | lectura
"""
import sys

from zbx import SECRETS, amb_token

z = amb_token()
MITJANA, ALTA = 3, 4      # gravetats


def secret(nom):
    return (SECRETS / nom).read_text().strip()


def grup():
    return z.assegura("hostgroup", "groupid", {"name": "Laboratori"}, {"name": "Laboratori"})


def plantilla(nom):
    return {"templateid": z.id("template", "templateid", {"host": nom})}


def maquina(nom, ip, tipus=1, port="10050", detalls=None, **mes):
    interficie = {"type": tipus, "main": 1, "useip": 1, "ip": ip, "dns": "", "port": port}
    if detalls:
        interficie["details"] = detalls
    return z.assegura("host", "hostid", {"host": nom},
                      {"host": nom, "groups": [{"groupid": grup()}], "interfaces": [interficie], **mes})


def interficie(hostid):
    return z("hostinterface.get", hostids=hostid, output=["interfaceid"])[0]["interfaceid"]


def element(hostid, nom, clau, **mes):
    return z.assegura("item", "itemid", {"key_": clau, "hostid": hostid},
                      {"hostid": hostid, "name": nom, "key_": clau, **mes})


def disparador(nom, expressio, gravetat, **mes):
    return z.assegura("trigger", "triggerid", {"description": nom},
                      {"description": nom, "expression": expressio, "priority": gravetat, **mes})


def ping(hostid, nom):
    # 3 = comprovació simple: la fa el servidor, sense agent. Cinc pings perduts (75 s) i avisa.
    # El commutador avisa amb tres (45 s): si cau ell, s'ha de saber abans que tot el que en penja.
    element(hostid, "Respon al ping", "icmpping", type=3, value_type=3, delay="15s", interfaceid=interficie(hostid))
    disparador(f"{nom} no respon", f"max(/{nom}/icmpping,#5)=0", ALTA)


def agent():
    h = maquina("srv01", "172.30.60.11", templates=[plantilla("Linux by Zabbix agent")],
                tls_connect=2, tls_accept=2, tls_psk_identity="psk-srv01", tls_psk=secret("agent/psk"))
    ping(h, "srv01")


def snmp():
    detalls = {"version": 3, "bulk": 1, "securityname": "monitor", "securitylevel": 2,      # 2 = authPriv
               "authprotocol": 3, "authpassphrase": "{$SNMP.AUTH}",                         # 3 = SHA-256
               "privprotocol": 1, "privpassphrase": "{$SNMP.PRIV}", "contextname": ""}      # 1 = AES-128
    h = maquina("sw01", "172.30.60.2", tipus=2, port="161", detalls=detalls,
                templates=[plantilla("Network Generic Device by SNMP")],
                # type 1 = macro secreta: es pot fer servir però no es pot tornar a llegir
                macros=[{"macro": "{$SNMP.AUTH}", "value": secret("snmp_auth"), "type": 1},
                        {"macro": "{$SNMP.PRIV}", "value": secret("snmp_priv"), "type": 1}])
    i = z.id("item", "itemid", {"hostid": h, "key_": "icmpping"})
    z("item.update", itemid=i, delay="15s")


def serveis():
    w = maquina("web01", "172.30.60.21")
    ping(w, "web01")
    z.assegura("httptest", "httptestid", {"name": "Intranet"}, {
        "name": "Intranet", "hostid": w, "delay": "30s", "retries": 1,
        "steps": [{"name": "Portada", "no": 1, "url": "https://172.30.60.21/", "status_codes": "200",
                   "required": "Tot funciona", "timeout": "5s"}]})
    disparador("La intranet no funciona", "min(/web01/web.test.fail[Intranet],#3)>0", ALTA)

    s = z.id("host", "hostid", {"host": "srv01"})
    # Des de srv01: el certificat sencer en JSON, i d'aquí només la data de caducitat
    pare = element(s, "Certificat de la intranet", "web.certificate.get[web01.empresa.lab,443,172.30.60.21]",
                   type=0, value_type=4, delay="1m", interfaceid=interficie(s))
    element(s, "Caducitat del certificat", "intranet.caducitat", type=18, value_type=3, delay="0", master_itemid=pare,
            units="unixtime", preprocessing=[{"type": 12, "params": "$.x509.not_after.timestamp",
                                              "error_handler": 0, "error_handler_params": ""}])
    disparador("El certificat de la intranet caduca d'aquí a menys de 21 dies",
               "last(/srv01/intranet.caducitat)-now()<21d", MITJANA)

    # Una mètrica pròpia: el guió de comprovacio/, que l'agent executa
    element(s, "Hores des de l'última còpia", "copia.hores", type=0, value_type=3, delay="30s", units="h",
            interfaceid=interficie(s))
    element(s, "Estat de la còpia", "copia.estat", type=0, value_type=4, delay="30s", interfaceid=interficie(s))
    disparador("Fa més d'un dia que no hi ha còpia", "last(/srv01/copia.hores)>26", ALTA)


ENVIA = """var p = JSON.parse(value), r = new HttpRequest();
r.addHeader('Content-Type: application/json');
r.post(p.url, JSON.stringify({text: p.text}));
if (r.getStatus() !== 200) { throw 'El receptor ha respost ' + r.getStatus(); }
return 'OK';"""


def alertes():
    mitja = z.assegura("mediatype", "mediatypeid", {"name": "Receptor del laboratori"}, {
        "name": "Receptor del laboratori", "type": 4, "script": ENVIA, "timeout": "10s",
        "status": 0,                                     # els canals nous neixen desactivats
        "parameters": [{"name": "url", "value": "http://172.30.60.30:8080/zabbix"},
                       {"name": "text", "value": "{ALERT.SUBJECT}"}],
        "message_templates": [
            {"eventsource": 0, "recovery": 0, "subject": "PROBLEMA {HOST.NAME}: {EVENT.NAME}", "message": "{EVENT.SEVERITY}"},
            {"eventsource": 0, "recovery": 1, "subject": "RESOLT {HOST.NAME}: {EVENT.NAME}", "message": "{EVENT.DURATION}"}]})
    g = grup()
    equip = z.assegura("usergroup", "usrgrpid", {"name": "Guàrdia"},
                       {"name": "Guàrdia", "gui_access": 3,                          # sense accés al web
                        "hostgroup_rights": [{"id": g, "permission": 2}]})           # 2 = només lectura
    u = z.assegura("user", "userid", {"username": "guardia"}, {
        "username": "guardia", "roleid": z.id("role", "roleid", {"name": "User role"}), "usrgrps": [{"usrgrpid": equip}],
        "medias": [{"mediatypeid": mitja, "sendto": "receptor", "active": 0, "severity": 63, "period": "1-7,00:00-24:00"}]})
    envia = {"opmessage": {"default_msg": 1, "mediatypeid": mitja}, "opmessage_usr": [{"userid": u}]}
    z.assegura("action", "actionid", {"name": "Avisa la guàrdia"}, {
        "name": "Avisa la guàrdia", "eventsource": 0, "esc_period": "1h",
        "filter": {"evaltype": 1, "conditions": [
            {"conditiontype": 4, "operator": 5, "value": str(MITJANA)},      # gravetat mitjana o més
            {"conditiontype": 0, "operator": 0, "value": g}]},               # i del grup Laboratori
        "operations": [{"operationtype": 0, **envia}],
        "recovery_operations": [{"operationtype": 0, **envia}]})


def dependencies():
    """Tot el que penja de sw01 calla quan sw01 cau."""
    dalt = z("trigger.get", host="sw01", search={"description": "Unavailable by ICMP"}, output=["triggerid"])[0]["triggerid"]
    for nom in ("srv01", "web01"):
        # flags 0: els que ha creat una regla de descobriment no admeten dependències a mà
        for t in z("trigger.get", host=nom, output=["description"], filter={"priority": [3, 4, 5], "flags": 0},
                   selectDependencies=["triggerid"]):
            ja = [{"triggerid": d["triggerid"]} for d in t["dependencies"]]
            if {"triggerid": dalt} in ja:
                continue
            z("trigger.update", triggerid=t["triggerid"], dependencies=[*ja, {"triggerid": dalt}])
            print(f"  {nom}: «{t['description']}» depèn de sw01")


METODES = ["hostgroup.get", "host.get", "item.get", "history.get", "trend.get", "trigger.get", "problem.get",
           "event.get", "httptest.get", "valuemap.get", "usermacro.get", "user.get", "service.get", "sla.get"]


def lectura():
    """L'usuari de Grafana: només aquestes crides, només llegir i només el grup Laboratori."""
    rol = z.assegura("role", "roleid", {"name": "Només API de lectura"}, {
        "name": "Només API de lectura", "type": 1,
        "rules": {"ui.default_access": 0, "ui": [{"name": "monitoring.dashboard", "status": 1}],
                  "api.access": 1, "api.mode": 1, "api": METODES}})
    g = z.assegura("usergroup", "usrgrpid", {"name": "Lectura per API"},
                   {"name": "Lectura per API", "gui_access": 3, "hostgroup_rights": [{"id": grup(), "permission": 2}]})
    u = z.assegura("user", "userid", {"username": "grafana"},
                   {"username": "grafana", "roleid": rol, "usrgrps": [{"usrgrpid": g}]})
    t = z.assegura("token", "tokenid", {"name": "grafana"}, {"name": "grafana", "userid": u})
    (SECRETS / "zabbix_lectura").write_text(z.crida("token.generate", [t])[0]["token"])
    print("  testimoni nou a secrets/zabbix_lectura")


PASSOS = {f.__name__: f for f in (agent, snmp, serveis, alertes, dependencies, lectura)}
if len(sys.argv) != 2 or sys.argv[1] not in PASSOS:
    raise SystemExit(__doc__)
PASSOS[sys.argv[1]]()
print("Fet")
