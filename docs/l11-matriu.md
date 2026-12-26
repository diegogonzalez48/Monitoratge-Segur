# L11 · La matriu

!!! abstract "En 1 minut"
    «Quina és la millor?» no té resposta. «Quina és la millor **per a aquest client**?», sí. Es demostra amb una taula de criteris, uns pesos que decideixes **abans** de puntuar, i una recomanació que s'entén.

## El que hem mesurat

Tot al mateix laboratori, amb les màquines de GitHub, el 26 de desembre de 2026:

| | Memòria | Imatges | Fins que respon | Llicència |
| --- | --- | --- | --- | --- |
| **Zabbix** 8.0.1 (servidor, web i base de dades) | 370 MB | 1,4 GB | 100 s | AGPL 3 |
| **Grafana i Prometheus** (les sis peces) | 640 MB | 2,7 GB | 25 s | AGPL 3 i Apache 2.0 |
| **Nagios** 4.4.6 | 15 MB | 0,4 GB | — | GPL 2 |
| **Checkmk** Community 2.5 | 1,2 GB | 2,9 GB | 45–75 s | GPL 2 |
| **Pandora Open** 1.0 (amb base de dades) | 530 MB | 4,5 GB | 50–60 s | GPL 2 |

!!! warning "Són números d'un laboratori"
    Quatre equips, sense historial i acabats d'engegar. No diuen quina va més ràpida amb 500 màquines. El temps inclou baixar les imatges, i per tant depèn de la xarxa. Torna-ho a mesurar a la teva màquina:

    ```bash
    docker stats --no-stream
    ```

## El que hem vist

| | Zabbix | Prometheus | Nagios | Checkmk | Pandora Open |
| --- | --- | --- | --- | --- | --- |
| Troba sol què vigilar | Amb plantilles | Amb etiquetes | No | **El millor** | A mitges |
| Commutadors | **Molt bé** | Amb feina | Amb connectors | **Molt bé** | Sí |
| Contenidors | Sí | **El millor** | No | Sí | Poc |
| Configuració a git | Exportant | **Tot** | **Tot** | Per API | Poc |
| Permisos per persona | **Fins a cada crida** | No en té | Bàsics | Sí | Sí |
| De fàbrica, el risc | `Admin`/`zabbix` | Sense contrasenya | Web obert a la xarxa | Contrasenya pròpia | `admin`/`pandora` |

## Fer-ne una

1. **Criteris**: entre cinc i set. Si tots puntuen igual en un criteri, treu-lo.
2. **Pesos**: sumen 100. Es pacten amb el client i **no es toquen** després de veure el resultat.
3. **Notes**, de l'1 al 5, cadascuna amb una prova: una captura, una ordre, una pàgina de documentació.
4. **Suma**: nota × pes.

### Un exemple

Un institut amb 40 commutadors i punts d'accés, 6 servidors i una persona que hi dedica dues hores a la setmana:

| Criteri | Pes | Zabbix | Prometheus | Checkmk |
| --- | --- | --- | --- | --- |
| Commutadors per SNMP | 30 | 5 | 2 | 5 |
| Hores de manteniment | 25 | 3 | 2 | 4 |
| Que el substitut el conegui | 20 | 4 | 3 | 2 |
| Avisos amb dependències | 15 | 5 | 4 | 4 |
| Memòria | 10 | 4 | 4 | 2 |
| **Total sobre 5** | **100** | **4,20** | **2,70** | **3,70** |

Les notes són **opinions raonades de l'exemple**, no mesures. Guanya Zabbix. Però si el manteniment pesés 40 i el substitut 5, quedarien 4,05 a 4,00: pràcticament empatats. Quan el resultat depèn d'un pes discutible, digues-ho al client: vol dir que totes dues són bones.

!!! tip "La demanda laboral, com a criteri"
    «Que el substitut el conegui» és un criteri de debò: una eina que ningú sap portar és un risc. Fes servir aquí el recompte que vas fer a la [L0](l00-que-mirar.md).

## Lliurament: tres clients

Per a **cada** client, la matriu i una recomanació de mitja pàgina sense paraules tècniques.

| Client | Què té |
| --- | --- |
| **Una gestoria** de 12 persones | Un Windows Server, un NAS i un encaminador. Cap informàtic: hi passes un cop al mes |
| **Un institut** | L'exemple de dalt, però amb **els teus** pesos i les teves notes |
| **Una empresa de programari** | 60 contenidors que canvien cada setmana i un equip que ho té tot a git |

| Criteri d'avaluació | Pes |
| --- | --- |
| Els pesos responen al client i són anteriors a les notes | 30 % |
| Cada nota té una prova | 30 % |
| La recomanació s'entén i en diu els inconvenients | 25 % |
| Hi ha riscos i com es resolen | 15 % |

??? question "Pot ser que la resposta sigui «cap d'aquestes»?"
    Sí. Per a la gestoria, un servei contractat que avisi de tres coses pot ser millor que un servidor que ningú mirarà. Si ho recomanes, explica quines dades sortirien de l'empresa.
