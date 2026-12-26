# T4 · Avisar persones

!!! abstract "En 1 minut"
    Un avís és una interrupció a la vida d'algú. Si massa sovint resulta que no era res, la persona aprèn a no fer-ne cas, i **el dia que és de debò tampoc en farà**. Avisar bé és, sobretot, saber callar.

## Un exemple de cada dia: el detector de fum

El detector de la cuina sona cada cop que fas torrades. La primera setmana corres. La segona, obres la finestra sense aixecar-te gaire de pressa. La tercera, **li treus la pila**.

Ningú ha decidit viure sense detector. Hi ha arribat a poc a poc, i de manera raonable: un aparell que s'equivoca nou vegades de cada deu ensenya que no val la pena escoltar-lo.

En una empresa, la pila es treu silenciant un grup de xat o creant una regla que envia els correus del monitoratge a una carpeta. Pregunta quanta gent en té una.

## Els dos errors possibles

| | Hi ha foc | No hi ha foc |
| --- | --- | --- |
| **Sona** | Bé | **Fals positiu**: torrades |
| **No sona** | **Fals negatiu**: el pitjor | Bé |

Tots dos fan mal, i estan lligats: si el fas més sensible, tindràs més torrades; si el fas menys sensible, potser algun dia no sonarà. No existeix la posició perfecta. Hi ha la que tria l'equip, sabent què hi perd.

L'escala ho empitjora. Dues-centes comprovacions fetes cada minut són 288.000 al dia. Si només s'equivoquen **una de cada mil**, són **288 avisos falsos diaris**: un cada cinc minuts, dia i nit.

??? info "Per anar més enllà: per què un detector molt bo sembla dolent"
    Suposa una comprovació que encerta el 99 % de les vegades, tant si hi ha problema com si no, i que els problemes de debò són un de cada mil casos. De 100.000 mirades:

    - 100 tenen problema: en detecta 99.
    - 99.900 no en tenen: s'equivoca en 999.

    Dels 1.098 avisos, només 99 són bons: **un 9 %**. L'eina no és dolenta; és que el que busca és rar. Es diu *fal·làcia de la taxa base*, i val igual per a les proves mèdiques i per a la detecció d'intrusos.

    La manera més barata de millorar-ho és exigir **més d'una comprovació seguida**. Si els errors fossin independents, amb tres seguides la probabilitat de fallar totes tres seria d'una entre un milió. No són del tot independents, però ajuda moltíssim. El preu és trigar una mica més a saber-ho.

## Què mereix un avís

Una sola pregunta ho filtra gairebé tot: **què ha de fer, ara, la persona que el rebi?**

| Resposta | Llavors és… | On va |
| --- | --- | --- |
| «Arreglar-ho ara mateix» | Una **alarma** | Al mòbil, també de nit |
| «Mirar-s'ho aquesta setmana» | Una **tasca** | A la llista de feina |
| «Res, però va bé saber-ho» | Una **dada** | Al gràfic |
| «No ho sé» | Encara no està pensat | Enlloc, fins que se sàpiga |

I una regla que se'n deriva: **avisa dels símptomes, no de les causes**. «La gent no pot pagar» és un símptoma, i sempre importa. «El processador és al 95 %» és una possible causa, i sovint no passa res. Les causes es miren després, quan ja saps que hi ha un problema.

L'excepció són les coses que **s'acaben**: el disc, un certificat, una llicència. Encara no hi ha símptoma, però en saps la data.

## Una avaria, cent missatges

Cau l'aparell que connecta una planta sencera. Per al monitoratge, de cop, quaranta màquines no responen. En Pol rep quaranta missatges, i el que explica què ha passat és el número disset.

Hi ha tres maneres d'arreglar-ho:

| Tècnica | Què fa | Exemple de cada dia |
| --- | --- | --- |
| **Dependències** | Si cau el de dalt, els de baix callen | Si no hi ha llum a l'edifici, no cal informar de cada bombeta |
| **Agrupar** | Ajunta els que arriben alhora | «Quaranta màquines de la planta 2» |
| **Inhibir** | Un avís greu en tapa de menors | Si la casa crema, no m'avisis que la bombeta és fosa |

??? info "Per anar més enllà: l'ordre en què es descobreix"
    Les dependències només funcionen si el sistema **s'assabenta abans** de la caiguda del pare que de la dels fills. Si les màquines es miren cada 30 segons i el commutador cada 3 minuts, els avisos dels fills ja hauran sortit.

    A les proves d'aquest curs ens va passar: amb les dependències ben posades, en van arribar tres en lloc d'un, fins que vam fer que el commutador es detectés primer ([L5](../l05-avisos.md)).

    Altres detalls: el **flapping** (va i ve tota l'estona) s'arregla amb dos llindars diferents, un per obrir i un altre per tancar, com el termòstat de la calefacció. Es diu *histèresi*. I una dependència mal dibuixada pot fer callar una avaria independent: el mapa ha de ser
    el de debò, no el de fa dos anys.

## Un missatge que serveixi

Són les tres de la matinada i la persona s'acaba de despertar. Compara:

> `CRITICAL: trigger 13562 srv-prd-03 val=1`

> **La botiga no deixa pagar** des de les 2:51. Afecta tots els clients. Què fer: guia «Pagaments», pas 1.

El segon diu quatre coses: **què** passa, **des de quan**, **a qui** afecta i **per on començar**. I quan s'arregli, n'ha d'arribar un altre que ho digui, perquè si no la persona es queda desperta esperant.

La guia no ha de ser gaire llarga. Una pàgina amb les tres comprovacions que faria qui en sap més val més que cap eina. En anglès se'n diu *runbook*.

## Les persones que reben els avisos

Estar de guàrdia és feina, encara que no soni. No pots allunyar-te, no pots beure, dorms pitjor. Algunes condicions mínimes:

1. **Torns escrits**, amb una segona persona si la primera no respon.
2. **Compensació**, en temps o en diners. No és cap favor.
3. **Descans** després d'una nit dolenta.
4. **Dret a arreglar la causa.** Qui es desperta per un avís inútil ha de tenir temps, l'endemà, per eliminar-lo.

La quarta és la que fa que el sistema millori. Sense ella, la persona que pateix el soroll no és la que el pot treure.

!!! tip "La revisió mensual"
    Un cop al mes, mireu junts els avisos rebuts. Per a cadascun: vam fer alguna cosa? Si no, s'esborra, es canvia o es converteix en tasca. És la reunió de mitja hora més rendible de tota aquesta secció.

??? info "Per anar més enllà: mesurar els avisos"
    | Mesura | Què indica |
    | --- | --- |
    | Avisos per torn | Més de dos incidents per guàrdia ja no deixen temps per aprendre res de cap |
    | Percentatge amb acció | Si la meitat s'ignoren, la meitat sobren |
    | Avisos de nit | La mesura que més nota la gent |
    | Incidents que va descobrir un client | Els falsos negatius. Són la dada més valuosa i la menys apuntada |

    La primera i l'última s'han de mirar **juntes**. Si només es premia tenir pocs avisos, la manera fàcil d'aconseguir-ho és apagar-los.

??? question "Preguntes de repàs"
    1. Reps cada nit un avís perquè la còpia fa pujar el processador. Què en fas?
    2. Quin dels dos errors, fals positiu o fals negatiu, és pitjor en una central nuclear? I en un comptador de visites?
    3. Reescriu aquest avís: `DISK /var 91% WARN srv12`.
    4. Una empresa celebra que ha baixat de 300 avisos al mes a 10. Quina pregunta faries?
    5. *(Més difícil)* Un sensor de porta d'un magatzem avisa quan s'obre fora d'hores. El vent el fa saltar tres cops per setmana. Dona dues solucions sense treure'l.

    ??? success "Respostes"
        1. Treure'l: és normal i no demana cap acció. Es pot avisar si la còpia **no** fa pujar res, o si dura el doble.
        2. A la central, el fals negatiu, sense dubte. Al comptador, el fals positiu: no paga la pena molestar ningú.
        3. Per exemple: «A srv12 li queden 9 GB. A aquest ritme s'omple dijous. Primer pas: esborrar registres vells».
        4. Quantes avaries ha descobert un client. Potser ho han arreglat, o potser han apagat el detector.
        5. Demanar que estigui oberta uns segons seguits; combinar-lo amb un sensor de moviment. També val fixar la porta, que és la causa.
