# L10 · Pandora

!!! abstract "En 1 minut"
    **Pandora** va néixer a Madrid el 2004 i es troba sobretot en empreses i administracions d'aquí. Avui són **dos productes** amb el mateix origen: un de comercial i un de lliure. Si una oferta en demana, mira quin dels dos.

| | Pandora FMS | Pandora Open |
| --- | --- | --- |
| Qui el fa | L'empresa | El projecte lliure, des de la versió 777 |
| Llicència | Comercial | GPL 2 |
| Al laboratori | No | **Sí**, la 1.0 |

## 1 · Engegar

La imatge és grossa: uns 4 GB.

```bash
docker compose --profile pandora up -d
```

A les proves va trigar un minut a respondre. És a `http://127.0.0.1:8087/pandora_console/`, amb un túnel SSH.

!!! danger "🔒 Seguretat: torna a passar"
    L'usuari és `admin` i la contrasenya, `pandora`: ho vam comprovar. Canvia-la abans de res. A més, la imatge no publica versions numerades (`el9` és una etiqueta que es mou), i el Compose oficial **obre la base de dades a la xarxa**
    amb una contrasenya que és pública. El nostre no ho fa. Compara'ls.

## 2 · Un agent és un XML

A Pandora, l'agent escriu un fitxer XML i l'envia al servidor. Tan senzill que en pots fer un a mà:

```bash
--8<-- "exemples/pandora/envia.sh"
```

```bash
pandora/envia.sh
```

Pocs segons després, `srv01` **apareix sol** a la consola, amb un mòdul: les hores de la nostra còpia. No l'has donat d'alta enlloc.

!!! warning "Que aparegui sol té dues cares"
    És còmode, i també vol dir que qualsevol que pugui enviar un XML pot inventar-se una màquina o dir que tot va bé. En producció, l'enviament (*Tentacle*, port 41121) ha d'anar amb TLS i contrasenya, i l'alta automàtica, vigilada. Al
    laboratori, aquest port no surt enfora.

## 3 · El vocabulari

| Pandora | Zabbix |
| --- | --- |
| Agent | *Host* |
| Mòdul | *Item* |
| Llindars del mòdul | *Trigger* |
| Alerta i acció | *Action* |
| Política | *Template* |

## 4 · Trencar-ho

```bash
avaries/avaria.sh copia
pandora/envia.sh
```

L'agent envia 72 hores. Com que el llindar crític és 50, el mòdul ha de passar a vermell. Compara: a Zabbix, el llindar és al servidor; aquí, viatja **dins del mateix XML**, i només s'aplica quan el mòdul es crea.

!!! note "Quin pes li hem donat"
    Dues hores i no cinc, perquè al recompte d'ofertes de la [L0](l00-que-mirar.md) no en va sortir cap a Barcelona. A Madrid sí que n'hi ha. Si el teu recompte diu una altra cosa, dedica-li més temps.

??? question "Repte"
    Envia un XML que digui que la còpia té 0 hores quan en té 72. Pandora s'ho creu? Escriu dues mesures que ho evitarien.
