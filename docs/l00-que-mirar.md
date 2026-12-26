# L0 · Què mirar i per què

!!! abstract "En 1 minut"
    Monitorar és **fer-se una pregunta cada pocs segons i avisar quan la resposta canvia**. El difícil no és recollir dades: és triar quines, i que l'avís arribi a algú que hi pugui fer alguna cosa.

## Les quatre peces

Totes les eines d'aquest curs fan el mateix amb noms diferents:

| Peça | Què fa | Zabbix | Prometheus | Nagios | Pandora |
| --- | --- | --- | --- | --- | --- |
| **Recollir** | Obtenir una dada | *item* | mètrica | *check* | mòdul |
| **Desar** | Guardar-la amb l'hora | Base de dades SQL | Base de dades pròpia | Gairebé no en guarda | Base de dades SQL |
| **Decidir** | Està bé o malament? | *trigger* | regla d'alerta | codi de sortida | llindar del mòdul |
| **Avisar** | Dir-ho a algú | *action* | Alertmanager | *notification* | alerta |

Si entens la taula, canviar d'eina és aprendre paraules noves.

## Qui pregunta a qui

| Model | Com va | Quan va bé |
| --- | --- | --- |
| **Agent** | Un programa a la màquina llegeix el que passa a dins | Servidors: CPU, disc, serveis |
| **Sense agent** | Es pregunta per la xarxa: ping, SNMP, HTTP | Commutadors, impressores, webs |
| **L'eina demana** (*pull*) | El servidor passa a buscar les dades | Si el servidor pot arribar a tot arreu |
| **La màquina envia** (*push*) | La màquina truca al servidor | Portàtils, xarxes darrere d'un NAT |

## Què mirar primer

Comença per **el que nota la persona** i baixa després cap a la màquina:

1. **El servei va?** La web obre i diu el que ha de dir.
2. **Què està a punt de fallar?** El disc s'omple, el certificat caduca.
3. **Què ha deixat de passar?** La còpia d'ahir no s'ha fet. És l'error més car, perquè **no fa soroll**: ningú truca per dir que avui no hi ha hagut còpia.
4. **Per què?** CPU, memòria, trànsit. Serveixen per investigar, no per despertar ningú.

!!! tip "La prova de les tres del matí"
    Abans de crear un avís, pregunta't: si sona a les tres del matí, què farà qui el rebi? Si la resposta és «mirar-s'ho demà», no és un avís: és un gràfic.

## Monitoratge no és detecció

Aquest curs mira si **una cosa falla**. Si algú **t'ataca**, ho miren eines com Wazuh o Suricata. Es toquen: un disc que s'omple pot ser una avaria o un atac, i un monitoratge mal protegit és un regal per a un atacant,
perquè té l'inventari de tot i claus per entrar-hi. Per això el curs es diu *segur*.

## Què demanen les ofertes

La tria de les eines ve d'aquí. Recompte d'ofertes amb cada paraula, filtrades per Barcelona a [Tecnoempleo](https://www.tecnoempleo.com/), el 25 de desembre de 2026:

| Eina | Ofertes a Barcelona |
| --- | --- |
| Zabbix | 3 |
| Grafana | 2 |
| Prometheus | 1 |
| Nagios | 1 |
| Checkmk | 1 |
| Pandora | 0 |

!!! warning "Llegeix-ho amb pinces"
    Són molt poques, era Nadal, i una mateixa oferta surt a més d'una fila. Serveix per decidir per on començar, no per dir quina eina és «la millor». Les ofertes de Zabbix eren de sistemes i suport; les de Grafana i
    Prometheus solen anar amb Kubernetes i núvol.

## Prova-ho: el teu recompte

Per parelles, 25 minuts. Busca cada eina a InfoJobs, LinkedIn i Tecnoempleo, filtrant per Catalunya, i anota:

| Eina | Portal | Data | Ofertes | Quin perfil demana? |
| --- | --- | --- | --- | --- |
| | | | | |

Escriu «Pandora FMS», no «Pandora»: si no, et sortiran botigues de joies. Guarda la taula, que la faràs servir a la [L11](l11-matriu.md).

??? question "Per què la còpia que no s'ha fet és més perillosa que un servidor caigut?"
    Perquè un servidor caigut es nota de seguida i una còpia que falta es descobreix el dia que la necessites. El monitoratge ha de vigilar també les **absències**.

??? question "Una màquina té la CPU al 95 % des de fa una hora. És un problema?"
    Depèn. Si està fent la còpia o renderitzant, és la seva feina. Si la web va lenta, sí. Per això s'avisa del servei i la CPU es mira per entendre la causa.
