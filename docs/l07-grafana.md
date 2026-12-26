# L7 · Taulers sobre Zabbix

!!! abstract "En 1 minut"
    **Grafana no recull res**: dibuixa el que tenen els altres. Per això pot ensenyar, en una sola pantalla, dades de Zabbix i de Prometheus. És la pantalla que mira l'equip, i la que entén la direcció.

## 1 · Engegar

Cal haver fet la [L6](l06-seguretat.md): Grafana entra a Zabbix amb aquell testimoni de només lectura.

```bash
docker compose --profile metriques up -d
cat secrets/grafana; echo          # la contrasenya de l'usuari admin
```

Obre `https://mon01.empresa.lab:3000`. El tauler ja hi és: *Dashboards ‣ Laboratori*.

![El tauler amb dues avaries: tres dies sense còpia i la intranet caiguda](assets/captures/grafana-tauler.jpg)

La captura és del laboratori amb dues avaries posades. Es veu en un segon **què** passa. La línia de sota de cada número diu **des de quan**.

## 2 · D'on surt cada cosa

Ningú ha fet clic per configurar-ho. Són fitxers que Grafana llegeix en engegar, i que pots guardar a git:

```yaml
--8<-- "exemples/grafana/datasources/fonts.yaml"
```

| Línia | Per què |
| --- | --- |
| `authType: token` | Entra amb el testimoni, no amb una contrasenya |
| `tlsAuthWithCACert` | Comprova el certificat de Zabbix amb la nostra CA |
| `$__file{…}` | El secret es llegeix d'un fitxer i no surt al YAML |

A *Connections ‣ Data sources ‣ Zabbix ‣ Save & test* ha de dir `Zabbix API version 8.0.1`.

## 3 · El teu primer panell

1. *Dashboards ‣ New ‣ Add visualization ‣ Zabbix*.
2. *Group*: `Laboratori`. *Host*: `srv01`. *Item*: `/memory/i`. Les barres volen dir «qualsevol nom que contingui».
3. A la dreta, posa-li títol, unitat i **llindars** de color.

## 4 · Un bon tauler

| Regla | Exemple |
| --- | --- |
| A dalt, el que nota la persona | La intranet respon: sí o no |
| A baix, el que serveix per investigar | CPU, memòria, trànsit |
| El vermell vol dir «fes alguna cosa» | Si sempre hi ha vermell, ningú el mira |
| Mai només el color | Hi ha persones que no distingeixen vermell i verd: posa-hi també el text o el número |
| Unitats sempre | «3» no diu res. «3 dies», sí |

!!! danger "🔒 Seguretat: qui veu Grafana ho pot preguntar tot"
    Un usuari amb rol *Viewer* no pot canviar el tauler, però **sí que pot consultar tota la font de dades**, no només el que hi ha dibuixat. El límit de debò és el testimoni de Zabbix. No activis l'accés anònim per posar el
    tauler en una tele: crea un usuari per a la tele.

!!! tip "Avisa des d'un sol lloc"
    Grafana també sap enviar avisos. Si en configures aquí, a Zabbix i a Prometheus, rebràs el mateix problema tres vegades. Tria'n un per a cada cosa i escriu-ho.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| *Not authorized* a la font de Zabbix | `zabbix_lectura` era buit quan va engegar | Fes el pas `lectura` i `docker compose restart grafana` |
| No surt cap element per triar | El rol no té aquella crida `.get` | Mira la llista `METODES` de `configura.py` |
| Els teus canvis desapareixen | El tauler ve d'un fitxer | *Save as* amb un altre nom, o exporta el JSON i desa'l a git |

??? question "Repte"
    Fes un tauler per a la direcció amb **tres** números i cap gràfic. Ensenya'l a algú que no sigui d'informàtica i pregunta-li si va tot bé. Si dubta, canvia'l.
