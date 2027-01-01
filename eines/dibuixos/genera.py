"""Genera els dibuixos del web.

    python3 eines/dibuixos/genera.py    ->  docs/assets/images/*.svg

Els SVG es desen al repositori: el web no carrega cap script ni cap CDN.
Per canviar un dibuix, edita aquest fitxer i torna'l a executar; no retoquis
els SVG a mà. L'estil (estil.py) és el mateix a tots els mòduls.
"""
from estil import *


def temps():
    d = Dibuix("quatre-parts", 370, "El temps que ningú compta",
        "Una avaria té tres trams: detectar, diagnosticar i arreglar. Sense monitoratge, detectar pot trigar 34 hores. Amb monitoratge, un minut.")
    for y, t, c, trams in ((66, "Sense monitoratge", "v", ((28, 500, "detectar: 34 hores", "v"), (530, 130, "diagnosticar", "o"), (662, 110, "arreglar", "b"))), (176, "Amb monitoratge", "t", ((28, 26, "", "v"), (56, 90, "diagnosticar", "o"), (148, 110, "arreglar", "b")))):
        d.text(28, y + 14, t, 16, C[c][0], "start", 700)
        for x, w, n, k in trams: d.caixa(x, y + 24, w, 44, C[k][1], C[k][0], 6, 1.7); d.text(x + w / 2, y + 51, n, 14 if w > 120 else 13, C[k][0], pes=700)
    d.text(28, 154, "S'espatlla dissabte a les 23 h. La clienta truca dilluns a les 9 h.", 13, SUAU, "start"); d.text(276, 218, "detectar: un minut. I l'avís ja diu quina comprovació ha fallat.", 14, TEAL, "start", 600)
    d.nota(264, "Arreglar més de pressa costa molt. Detectar abans costa poc, i és el tram més llarg.", "Amb una condició: que l'avís arribi a algú que se'l llegeixi. Pocs avisos, i tots importants.", "Les amplades són una orientació.")
    return d


def agent():
    d = Dibuix("agent-snmp-web", 410, "Tres maneres de saber si va bé",
        "El servidor Zabbix pregunta a un agent instal·lat al servidor, per SNMP a un commutador i visita el web com ho faria una persona. L'agent va xifrat amb una clau; SNMP ha de ser versió 3.")
    d.servidor(110, 178, TEAL); d.text(110, 224, "Zabbix", 16, TEAL, pes=700); d.text(110, 243, "pregunta i apunta", 13, SUAU)
    for y, n, ic, t, s, p, c in ((100, "srv01", d.servidor, "Agent", "memòria, disc, processos", "10050 · PSK", "b"), (190, "sw01", d.commutador, "SNMPv3", "ports, trànsit, errors", "161/UDP", "l"), (280, "web", d.nuvol, "Visita", "respon? en quant? diu el que toca?", "HTTPS", "o")):
        col = C[c][0]; d.linia([(146, 178 + (y - 178) * .25), (356, y)], col, 3, fletxa=True); d.etiqueta(262, 178 + (y - 178) * .62, p, col, FONS, 13); ic(402, y, col); d.text(458, y - 4, n + " · " + t, 15, col, "start", 700); d.text(458, y + 16, s, 14, anc="start")
    d.nota(326, "L'agent veu el servidor per dins. La visita veu el que veu la clienta: pot fallar amb tots els llums verds.", "SNMPv1 i v2c envien la «comunitat» en clar: és una contrasenya que tothom pot llegir.")
    return d


def prometheus():
    d = Dibuix("prometheus-peces", 410, "Prometheus va a buscar els números",
        "Cada quinze segons Prometheus llegeix les pàgines de mètriques de node-exporter, cadvisor i blackbox, les desa, avalua les regles i envia avisos a alertmanager. Grafana hi consulta per dibuixar.")
    for y, n, s in ((96, "node-exporter", "la màquina"), (172, "cadvisor", "cada contenidor"), (248, "blackbox", "visita webs")): d.caixa(28, y - 27, 190, 54, BLAU_C, BLAU, 8, 1.7); d.text(123, y - 4, n, 14, BLAU, pes=700, mono=True); d.text(123, y + 15, s, 13); d.linia([(318, 172 + (y - 172) * .3), (222, y)], BLAU, 2.6, fletxa=True)
    d.text(270, 88, "cada 15 s", 13, BLAU, pes=600); d.bloc(400, 172, 156, 110, "Prometheus", "recull i desa", "avalua regles", c="t", ple=True, mida=17)
    for y, n, s, c in ((112, "Alertmanager", "agrupa, calla i envia", "v"), (232, "Grafana", "dibuixa", "l")): d.bloc(672, y, 200, 60, n, s, c=c)
    d.linia([(480, 156), (568, 118)], VERMELL, 3, fletxa=True); d.text(520, 112, "avisos", 13, VERMELL, pes=600); d.linia([(568, 226), (480, 190)], LILA, 3, fletxa=True); d.text(520, 232, "consultes", 13, LILA, pes=600)
    d.nota(296, "És Prometheus qui truca: si una pàgina no respon, ja és una dada (up = 0).", "Cap d'aquestes pàgines demana contrasenya de fàbrica: que no es vegin des de fora.", "Si cau el mateix Prometheus, qui avisa? Cal algú de fora que el miri.")
    return d


desa(temps, agent, prometheus)
