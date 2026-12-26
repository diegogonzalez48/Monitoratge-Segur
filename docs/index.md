# Monitoratge segur

Saber que alguna cosa falla **abans que truquin**. CFGS ASIX, perfil professional en ciberseguretat. Curs 2026-27.

!!! abstract "En 1 minut"
    Muntaràs un **Zabbix 8.0** que vigila servidors, commutadors, webs i còpies, amb **Grafana** i **Prometheus** al costat. Després el trencaràs a posta, i veuràs com ho expliquen **Nagios**, **Checkmk** i **Pandora**. Acabaràs sabent
    triar-ne un amb arguments.

## La sorpresa del curs

A les proves vam «desendollar» un armari amb un commutador i dos servidors. Va passar **una** cosa:

| | Missatges que arriben |
| --- | --- |
| Zabbix tal com ve | **5** |
| Amb les dependències, però mal ordenades | **3** |
| Ben configurat | **1** |

Eren només tres equips. En una empresa de debò, el primer cas són desenes de missatges, i la gent acaba silenciant el mòbil. Un bon monitoratge no és el que avisa més. A la [L5](l05-avisos.md) ho fas tu.

## Primer, entendre-ho

Si no ets d'informàtica, o vols les idees abans que les ordres, comença per la [**Teoria**](teoria/index.md): sis pàgines que es llegeixen soles, amb exemples de cada dia i el detall tècnic en desplegables. No depenen de cap eina. Unes 3 hores, a banda de les 20 del curs.

## Ruta d'aprenentatge

| Bloc | Lliçó | Aprendràs a… | Temps |
| --- | --- | --- | --- |
| 1 · Entendre-ho | [L0 · Què mirar](l00-que-mirar.md) | Triar què val la pena vigilar, i què demanen les ofertes | 60 min |
| 2 · Zabbix | [L1 · Instal·lar-lo](l01-installa.md) | Engegar-lo amb HTTPS i sense contrasenyes a la vista | 90 min |
| | [L2 · Agents](l02-agents.md) | Llegir servidors amb xifratge | 90 min |
| | [L3 · SNMPv3](l03-snmp.md) | Vigilar commutadors i encaminadors | 90 min |
| | [L4 · Serveis](l04-serveis.md) | Comprovar webs, certificats i còpies | 90 min |
| | [L5 · Avisos](l05-avisos.md) | Que arribi un missatge, i no cinc | 2 h |
| | [L6 · Seguretat](l06-seguretat.md) | Donar els permisos justos, copiar i restaurar | 60 min |
| 3 · Mètriques | [L7 · Grafana](l07-grafana.md) | Fer un tauler que s'entén d'un cop d'ull | 2 h |
| | [L8 · Prometheus](l08-prometheus.md) | Vigilar contenidors i preguntar amb PromQL | 3 h |
| 4 · Altres eines | [L9 · Nagios i Checkmk](l09-nagios-checkmk.md) | Heretar-ne un i no fer-li mal | 2 h |
| | [L10 · Pandora](l10-pandora.md) | Distingir els dos productes i fer-ne un agent a mà | 60 min |
| 5 · Triar | [L11 · La matriu](l11-matriu.md) | Recomanar una eina amb proves | 60 min |
| | [Repte](repte.md) | Trobar dues avaries que no saps quines són | 60 min |

Unes **20 hores**. Curs curt, de 7 i mitja: L0, L1, L2, L4 i L5, amb `mon01` ja preparada.

## Per què Zabbix al centre

Perquè és l'eina que vam trobar a més ofertes de Barcelona el 25 de desembre de 2026, i les que la demanaven eren de sistemes i suport. Són pocs anuncis i en dates de Nadal: a la [L0](l00-que-mirar.md) hi ha els números, i **repeteixes
el recompte** tu mateix.

## Què necessites

| Màquina | Sistema | Memòria | Disc |
| --- | --- | --- | --- |
| `mon01` | Ubuntu 26.04 amb Docker CE | 4 GB (6 GB des de la L9) | 30 GB |

Els equips que vigilaràs són **simulats** i van a dins: no cal cap commutador ni cap Windows. A l'aula, cada grup pot tenir la seva `mon01` al Proxmox i només li cal un navegador i SSH.

Abans, convé haver fet [Docker CE segur](https://diegogonzalez48.github.io/Docker-CE-Segur/), de la L0 a la L7.

## Versió de referència (desembre de 2026)

| Component | Versió | Suport |
| --- | --- | --- |
| **Zabbix** | 8.0.1 LTS | Complet fins al 30/11/2029, limitat fins al 30/11/2031 |
| **Prometheus** | 3.13.7 LTS | Fins al 31/7/2027 |
| Grafana | 13.4.0 | Actualització manual a `exemples/.env` |
| Checkmk Community | 2.5.0p24 | Actualització manual |
| Pandora Open | 1.0 | Projecte jove |
| Nagios | 4.4.6, el paquet d'Ubuntu 26.04 | Només per aprendre a heretar-lo |

!!! note "Llicència i autoria"
    Material docent de Diego González (curs 2026-27), amb llicència [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca). Zabbix, Grafana, Prometheus, Nagios, Checkmk i Pandora són marques dels seus propietaris;
    aquest curs no hi té cap relació.
