# Monitoratge segur

**🌐 Web: <https://diegogonzalez48.github.io/Monitoratge-Segur/>**

Saber que alguna cosa falla abans que truquin: Zabbix 8.0 LTS amb Grafana i Prometheus, comparats amb Nagios, Checkmk i Pandora. CFGS ASIX, perfil professional en ciberseguretat (material de suport per a 0370, 0374, 0377, C037 i 0379).

| Part | Contingut |
| --- | --- |
| [Teoria T1–T6](docs/teoria/index.md) | Què és, per a què serveix i què aporta, sense muntar res i per a dos nivells |
| [L0](docs/l00-que-mirar.md) | Què val la pena vigilar i què demanen les ofertes |
| [L1–L6](docs/l01-installa.md) | Zabbix: agents xifrats, SNMPv3, webs i còpies, avisos, rols i restauració |
| [L7–L8](docs/l07-grafana.md) | Grafana i Prometheus |
| [L9–L10](docs/l09-nagios-checkmk.md) | Nagios, Checkmk i Pandora |
| [L11 i repte](docs/l11-matriu.md) | Triar amb una matriu i trobar dues avaries |

## El laboratori

```bash
cd exemples
./prepara.sh            # contrasenyes, claus i certificats, a secrets/ (git els ignora)
docker compose up -d
```

`exemples/avaries/avaria.sh` trenca coses a posta. Fes-ho servir només al laboratori.

## Proves

```bash
proves/prova.sh avisos      # Zabbix: avaries, dependències, rols i còpies
proves/prova.sh eines       # les altres eines
```

**Provat el 26/12/2026** a GitHub, amb Ubuntu 26.04 i les imatges oficials: les quatre avaries arriben com a avís i com a «resolt», la caiguda de l'armari passa de cinc missatges a un, el testimoni de lectura no pot escriure, la còpia xifrada
es restaura, i cada eina veu la mateixa còpia.

**No provat:** commutadors reals (Cisco, MikroTik), l'agent en Windows i amb paquets, Telegram, el registre TLS de l'agent de Checkmk, ni el laboratori en un Proxmox amb diversos grups alhora.

## Web i manteniment

Es genera amb [Zensical](https://zensical.org/) i es publica a GitHub Pages amb cada `push` a `main` (Settings → Pages → Source: GitHub Actions).

| Component | On es canvia | Fi de suport |
| --- | --- | --- |
| Zabbix 8.0 LTS | `exemples/.env` | 30/11/2029 (complet) |
| Prometheus 3.13 LTS | `exemples/.env` | 31/7/2027 |
| Grafana, Checkmk i la resta | `exemples/.env` | Actualització manual cada curs |
| Zensical 0.1.8 (beta, MIT) | `requirements.in` | — |

- `exemples.yml`: el laboratori sencer, quan canvien els exemples i l'1 de cada mes. `tros.yml` en repeteix una part i `captures.yml` refà les imatges, tots dos a mà. `auditoria.yml`: `pip-audit`, ShellCheck i enllaços. Dependabot, cada dilluns.

Els dibuixos són a `docs/assets/images/` i es generen amb `python3 eines/dibuixos/genera.py` (només biblioteca estàndard). No es retoquen a mà.

Contingut: [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca).
