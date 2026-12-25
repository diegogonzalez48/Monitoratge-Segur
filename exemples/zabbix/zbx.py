"""Un client mínim de l'API de Zabbix: només la biblioteca de Python, i el certificat sempre es comprova."""
import json
import os
import ssl
import urllib.request
from pathlib import Path

SECRETS = Path(__file__).resolve().parent.parent / "secrets"
URL = os.environ.get("ZABBIX_URL", "https://localhost:8443/api_jsonrpc.php")


class ErrorZabbix(Exception):
    pass


class Zabbix:
    def __init__(self, token=None):
        self.token = token
        self.tls = ssl.create_default_context(cafile=SECRETS / "ca.crt")

    def __call__(self, metode, **params):
        return self.crida(metode, params)

    def crida(self, metode, params):
        capcalera = {"Content-Type": "application/json-rpc"}
        if self.token:
            capcalera["Authorization"] = f"Bearer {self.token}"
        cos = json.dumps({"jsonrpc": "2.0", "method": metode, "params": params, "id": 1}).encode()
        with urllib.request.urlopen(urllib.request.Request(URL, cos, capcalera), context=self.tls, timeout=30) as r:
            d = json.load(r)
        if "error" in d:
            raise ErrorZabbix(f"{metode}: {d['error']['message']} {d['error']['data']}")
        return d["result"]

    def id(self, objecte, camp_id, filtre):
        """L'identificador del que ja existeix, o None. Així els guions es poden repetir."""
        r = self.crida(f"{objecte}.get", {"filter": filtre, "output": [camp_id]})
        return r[0][camp_id] if r else None

    def assegura(self, objecte, camp_id, filtre, dades):
        existent = self.id(objecte, camp_id, filtre)
        if existent:
            print(f"  ja hi era: {objecte} {next(iter(filtre.values()))}")
            return existent
        print(f"  + {objecte} {next(iter(filtre.values()))}")
        return self.crida(f"{objecte}.create", dades)[f"{camp_id}s"][0]


def amb_token():
    fitxer = SECRETS / "zabbix_admin"
    if not fitxer.exists():
        raise SystemExit("Falta secrets/zabbix_admin: crea'l amb el testimoni de la L1")
    return Zabbix(fitxer.read_text().strip())
