"""Rep avisos per HTTP i els escriu, un per línia. GET / els torna tots; DELETE / els esborra."""
import json
from datetime import datetime
from http.server import BaseHTTPRequestHandler, HTTPServer

avisos = []


class Receptor(BaseHTTPRequestHandler):
    def resposta(self, dades):
        cos = json.dumps(dades, ensure_ascii=False, indent=1).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(cos)))
        self.end_headers()
        self.wfile.write(cos)

    def do_GET(self):
        self.resposta(avisos)

    def do_DELETE(self):
        avisos.clear()
        self.resposta(avisos)

    def do_POST(self):
        dades = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        # Alertmanager envia una llista a «alerts»; Zabbix, un sol avís.
        for a in dades.get("alerts", [dades]):
            text = a.get("text") or f"{a['status']}: {a['annotations'].get('summary', a['labels'])}"
            avisos.append({"hora": datetime.now().strftime("%H:%M:%S"), "de": self.path.strip("/"), "text": text})
            print(avisos[-1]["hora"], avisos[-1]["de"], "|", text)
        self.resposta("rebut")

    def log_message(self, *_):
        pass


HTTPServer(("", 8080), Receptor).serve_forever()
