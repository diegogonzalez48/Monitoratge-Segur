#!/usr/bin/env python3
"""Dona d'alta sw01 i srv02 a Checkmk, descobreix què tenen i ho activa. Després n'ensenya l'estat."""
import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

SECRETS = Path(__file__).resolve().parent.parent / "secrets"
API = "http://localhost:8086/lab/check_mk/api/1.0"
clau = re.search(r"CMK_PASSWORD=(\S+)", (SECRETS / "checkmk.env").read_text())[1]


def crida(metode, cami, dades=None, **capcaleres):
    p = urllib.request.Request(API + cami, method=metode, data=json.dumps(dades).encode() if dades is not None else None,
                               headers={"Authorization": f"Bearer cmkadmin {clau}", "Accept": "application/json",
                                        "Content-Type": "application/json", **capcaleres})
    try:
        with urllib.request.urlopen(p, timeout=120) as r:
            return json.loads(r.read() or b"null")
    except urllib.error.HTTPError as e:
        if e.code in (302, 303):          # «ho estic fent»: el resultat es consulta després
            return None
        raise SystemExit(f"{metode} {cami}: {e.code} {e.read().decode()[:600]}")


def configura():
    secret = {n: (SECRETS / n).read_text().strip() for n in ("snmp_auth", "snmp_priv")}
    hi_ha = {h["id"] for h in crida("GET", "/domain-types/host_config/collections/all")["value"]}
    maquines = {
        "srv02": {"ipaddress": "172.30.60.12"},
        "sw01": {"ipaddress": "172.30.60.2", "tag_agent": "no-agent", "tag_snmp_ds": "snmp-v2",
                 "snmp_community": {"type": "v3_auth_privacy", "security_name": "monitor",
                                    "auth_protocol": "SHA-2-256", "auth_password": secret["snmp_auth"],
                                    "privacy_protocol": "AES-128", "privacy_password": secret["snmp_priv"]}}}
    for nom, atributs in maquines.items():
        if nom not in hi_ha:
            crida("POST", "/domain-types/host_config/collections/all", {"host_name": nom, "folder": "/", "attributes": atributs})
            print("+", nom)
        # Primer mira què hi ha i després ho accepta: si s'accepta d'entrada, la llista encara és buida.
        for mode in ("refresh", "fix_all"):
            crida("POST", "/domain-types/service_discovery_run/actions/start/invoke", {"host_name": nom, "mode": mode})
            for _ in range(45):
                if crida("GET", f"/objects/service_discovery_run/{nom}")["extensions"]["state"] in ("finished", "stopped"):
                    break
                time.sleep(2)
    crida("POST", "/domain-types/activation_run/actions/activate-changes/invoke",
          {"redirect": False, "sites": ["lab"], "force_foreign_changes": True}, **{"If-Match": "*"})


def mostra():
    q = urllib.parse.urlencode([("columns", c) for c in ("host_name", "description", "state", "plugin_output")])
    for s in crida("GET", f"/domain-types/service/collections/all?{q}")["value"]:
        e = s["extensions"]
        # Sense text encara no s'ha comprovat mai: Checkmk hi posa un 0, però no vol dir que vagi bé
        estat = ['OK', 'AVIS', 'CRITIC', 'DESCONEGUT'][e['state']] if e['plugin_output'] else 'PENDENT'
        print(f"{e['host_name']:<6} {estat:<10} {e['description']}: {e['plugin_output'][:90]}")


if "estat" not in sys.argv:
    configura()
    time.sleep(15)
mostra()
