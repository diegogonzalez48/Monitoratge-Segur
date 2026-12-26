"""Fa les captures del web amb el Chrome del runner. Només s'executa a mà (captures.yml)."""
import base64
import subprocess
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

S = Path("exemples/secrets")
desti = Path("captures")
desti.mkdir(exist_ok=True)


def llegeix(n):
    return (S / n).read_text().strip()


with sync_playwright() as p:
    n = p.chromium.launch(channel="chrome", args=["--no-sandbox"])
    c = n.new_context(viewport={"width": 1360, "height": 760}, ignore_https_errors=True, locale="en-GB", timezone_id="Europe/Madrid")
    g = c.new_page()

    def foto(nom, url=None, espera=4000):
        try:
            if url:
                g.goto(url, wait_until="load", timeout=60000)
            g.wait_for_timeout(espera)
            g.screenshot(path=desti / f"{nom}.jpg", type="jpeg", quality=72)
        except Exception as e:                       # una captura que falla no atura les altres
            print("FALLA", nom, str(e)[:200])

    Z = "https://localhost:8443/"
    g.goto(Z)
    g.fill("input[name=name]", "Admin")
    g.fill("input[name=password]", llegeix("zabbix_admin_contrasenya"))
    g.click("button[name=enter]")
    g.goto(Z + "zabbix.php?action=problem.view", wait_until="load")
    g.wait_for_timeout(5000)
    g.locator("table.list-table").first.screenshot(path=desti / "zabbix-problemes.jpg", type="jpeg", quality=80)
    foto("zabbix-inici", Z + "zabbix.php?action=dashboard.view")

    G = "https://localhost:3000/"
    g.goto(G + "login")
    g.fill("input[name=user]", "admin")
    g.fill("input[name=password]", llegeix("grafana"))
    g.click("button[type=submit]")
    g.wait_for_timeout(5000)
    foto("grafana-tauler", G + "d/laboratori/laboratori?kiosk&theme=light", 9000)
    foto("prometheus-alertes", "http://127.0.0.1:9090/alerts")
    c2 = n.new_context(viewport={"width": 1200, "height": 640})
    g = c2.new_page()
    foto("nagios-serveis", "http://127.0.0.1:8085/cgi-bin/nagios4/status.cgi?host=all")
    n.close()

for f in sorted(desti.glob("*.jpg")):
    print(f"@@{f.name} {base64.b64encode(f.read_bytes()).decode()}")
