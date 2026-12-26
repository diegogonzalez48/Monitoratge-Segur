# Repte · Dilluns al matí

!!! abstract "En 1 minut"
    Són les 8:05 i el telèfon comença a sonar. Hi ha **dues avaries** i ningú et dirà quines. Troba-les amb el monitoratge, arregla-les i explica-ho. Temps: 45 minuts, per parelles.

## 1 · Preparar-ho

Una altra parella, o el docent, executa a la teva màquina:

```bash
avaries/avaria.sh sorpresa
```

El guió tria dues avaries a l'atzar i no diu quines. Espera **cinc minuts** abans de començar: el monitoratge també necessita el seu temps.

!!! warning "Regles"
    No es pot llegir `avaria.sh` ni fer `docker compose ps` fins que hagis escrit la teva hipòtesi. En una empresa no hi ha cap guió per mirar.

## 2 · Investigar

Per a cada avaria, omple una fila **abans** d'arreglar res:

| Hora de l'avís | Qui ho ha vist primer? | Què nota la persona? | Hipòtesi | Com l'has comprovada |
| --- | --- | --- | --- | --- |
| | Zabbix, Prometheus, Nagios… | | | |

## 3 · Arreglar

Arregla cada causa a mà. `avaria.sh arregla` no val, tret que se t'acabi el temps. Després, espera el «RESOLT» de cada una: **fins que no arriba, no està arreglat**.

## 4 · Explicar-ho

Un informe d'una pàgina, sense buscar culpables:

1. **Què va passar**, en dues frases que la direcció entengui.
2. **Línia de temps**: quan va començar, quan es va detectar, quan es va resoldre.
3. **La causa.**
4. **Què canviaríem** perquè no torni a passar, o perquè es detecti abans.

| Criteri | Pes |
| --- | --- |
| Hipòtesi escrita i comprovada abans de tocar res | 30 % |
| Les dues avaries, resoltes i amb el «RESOLT» rebut | 30 % |
| Informe clar, amb hores reals | 25 % |
| Millora concreta i aplicada al laboratori | 15 % |

??? tip "Pista, si portes 15 minuts encallat"
    Comença per `python3 zabbix/mira.py`. Si no surt res, pregunta't què **no** està vigilat, o si l'eina mateixa rep dades: mira l'hora de l'última dada a *Latest data*.

??? success "Per al docent: com es veu cada avaria"
    | Avaria | Zabbix | Arreglar-ho |
    | --- | --- | --- |
    | `web` | *La intranet no funciona* | Esborrar `dades/web01/503` |
    | `copia` | *Fa més d'un dia que no hi ha còpia* | Fer una còpia nova a `dades/copies` |
    | `cert` | *El certificat […] caduca* | `prepara.sh --web01 90` i recarregar Nginx |
    | `cable` | *Interface gi0-1(): Link down* | `docker compose exec sw01 ip link set veth1 up` |
    | `agent` | *srv01 no respon* | `docker compose start srv01` |

    `cert` i `copia` depenen de `srv01`: si surt també `agent`, l'alumnat no les veurà fins que l'hagi arreglat. És una bona conversa per tancar la sessió.
