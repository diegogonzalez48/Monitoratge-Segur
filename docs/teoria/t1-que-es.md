# T1 · Què és monitorar

!!! abstract "En 1 minut"
    Monitorar és **preguntar sempre el mateix, cada poca estona, i adonar-se de quan canvia la resposta**. No evita les avaries. Fa que duri menys l'estona en què estàs avariat i no ho saps, que és la més cara de totes.

## Un exemple de cada dia: el tauler del cotxe

Quan condueixes no obres el capó cada deu minuts. Mires el tauler, i allà hi ha quatre coses ben diferents:

| Al cotxe | Com es diu en informàtica | Què vol dir |
| --- | --- | --- |
| La velocitat i el nivell de benzina | **Mètrica** | Un número que va canviant |
| El llum vermell de l'oli | **Alerta** | Atura't ara |
| El llum groc de la revisió | **Avís previ** | No és urgent, però no ho deixis passar |
| La llibreta del taller, amb dates | **Historial** | Permet saber si això ja havia passat |

Un bon tauler té **pocs** llums. Si n'hi hagués dos-cents, sempre n'hi hauria algun d'encès i no en miraries cap. I si el llum de l'oli s'encengués cada cop que plou, el taparies amb cinta aïllant. Tot el que veuràs en aquesta secció surt d'aquestes dues idees.

Fixa't també en el que el tauler **no** fa: no arregla el motor. Et dona temps.

## El temps que ningú compta

Una avaria té quatre parts:

[![Detectar, diagnosticar i arreglar, amb monitoratge i sense](../assets/images/quatre-parts.svg){ width="800" loading=lazy }](../assets/images/quatre-parts.svg)

Tothom pensa a arreglar més de pressa. Però a la història d'en Pol, la web va caure dissabte a les onze de la nit i la clienta va trucar dilluns a les nou. Eren **34 hores** de detectar i **vint minuts** d'arreglar. Comprar un servidor millor no hauria canviat gairebé res.

El monitoratge ataca la primera part, que sol ser la més llarga, i ajuda molt a la segona.

??? info "Per anar més enllà: MTTD, MTTR i companyia"
    | Sigla | Mesura | Compte |
    | --- | --- | --- |
    | **MTTD** | Temps mitjà fins a detectar | És el que redueix el monitoratge |
    | **MTTA** | Temps mitjà fins que algú se'n fa càrrec | Mesura la guàrdia, no l'eina |
    | **MTTR** | Temps mitjà fins a… | La R pot ser *repair*, *recover*, *resolve* o *respond*. Pregunta sempre quina |
    | **MTBF** | Temps mitjà entre fallades | Pensat per a maquinari, on les peces es gasten |

    Totes són **mitjanes**, i amb quatre incidents l'any la mitjana no vol dir gaire: un de sol molt llarg la mou tota. Serveixen per veure una tendència de l'equip al llarg del temps, no per comparar empreses.

## Tres preguntes, de fora cap a dins

Hi ha tres nivells, i l'ordre importa:

| Pregunta | Exemple | A qui interessa |
| --- | --- | --- |
| **1. La persona pot fer el que ha vingut a fer?** | Es pot comprar un producte | A tothom |
| **2. Les peces funcionen?** | La web respon, la base de dades també | A informàtica |
| **3. Els recursos arriben?** | Queda disc, queda memòria | A informàtica, per investigar |

El més habitual és començar per la tercera, perquè és la més fàcil de mesurar, i no arribar mai a la primera. El resultat és un tauler ple de verds mentre ningú pot comprar.

!!! example "La pregunta que ho aclareix tot"
    Si ara mateix deixés d'anar el que més importa a l'empresa, **qui se n'adonaria primer: tu o un client?**

??? info "Per anar més enllà: caixa negra i caixa blanca"
    - **Caixa negra**: es mira des de fora, com un usuari. Troba el que està trencat **ara**, encara que no sàpigues per què.
    - **Caixa blanca**: es mira per dins, amb dades que dona el mateix sistema. Troba el que està **a punt** de trencar-se i explica la causa.

    Calen totes dues. Només amb caixa blanca, et perds el tallafocs mal configurat que deixa fora els clients mentre a dins tot és verd. Només amb caixa negra, saps que no va i res més.

    Una prova **sintètica** és una caixa negra que segueix passos: entra, busca, afegeix al cistell. La vigilància d'**usuaris reals** (RUM) mesura què els passa als que hi entren de debò, i per tant tracta dades personals ([T6](t6-vigilar.md)).

## Les absències: el que no fa soroll

Hi ha avaries que criden: la web cau i sona el telèfon. I n'hi ha que callen:

- La còpia de seguretat de cada nit fa tres setmanes que no es fa.
- El correu que avisava dels errors va deixar d'enviar-se.
- El certificat de la web caduca diumenge.
- El sensor de temperatura es va quedar sense pila, i per això «no hi ha cap avís de calor».

Cap d'aquestes no molesta ningú **fins al dia que la necessites**. Per això un bon monitoratge no vigila només el que passa: vigila també **el que hauria d'haver passat i no ha passat**.

!!! warning "«No hi ha avisos» no vol dir «tot va bé»"
    Pot voler dir que tot va bé, o que qui havia d'avisar també és mort. Des de fora, el silenci és idèntic. És l'error més vell d'aquest ofici.

## Monitoratge, observabilitat i seguretat

Tres paraules que es barregen sovint:

| Paraula | La pregunta | Exemple |
| --- | --- | --- |
| **Monitoratge** | Passa alguna de les coses que ja sé que poden passar? | El disc és ple |
| **Observabilitat** | Puc entendre una cosa que **no havia previst**? | Per què només va lent als clients de Girona? |
| **Detecció de seguretat** | Hi ha algú que fa el que no hauria de fer? | Una entrada a les quatre de la matinada |

Es toquen i s'ajuden, però no són el mateix. Un sistema de monitoratge que diu que tot és verd no diu res de si hi ha un intrús. Si és discret, tot continuarà verd.

??? info "Per anar més enllà: d'on ve la paraula observabilitat"
    Ve de la teoria de control: un sistema és *observable* si, mirant només el que en surt, pots deduir què passa a dins. Rudolf Kálmán en va fer la definició matemàtica el 1960.

    En informàtica s'explica sovint amb «tres pilars»: mètriques, registres i traces ([T2](t2-dades.md)). És una simplificació útil, amb una trampa: tenir les tres coses no et fa observable. El que compta és si pots respondre preguntes noves **sense haver de canviar el programa**.

    I hi ha una part de màrqueting: moltes eines que abans es deien «de monitoratge» ara es diuen «d'observabilitat» i fan el mateix.

## Per a què serveix i què costa

| Per a… | Què hi guanya |
| --- | --- |
| **Els clients** | Menys estones sense servei |
| **En Pol** | Dormir. I saber on mirar quan falla |
| **La direcció** | Dades per decidir: cal comprar un servidor, o n'hi ha prou d'endreçar? |
| **La seguretat** | Un inventari viu del que hi ha i una línia de base per notar canvis |

I tres costos que val la pena dir abans de començar:

1. **S'ha de cuidar.** Canvia el servidor i ningú actualitza el monitoratge: al cap d'un any vigila màquines que no existeixen.
2. **Ocupa gent.** Cada avís és una interrupció. Si n'hi ha molts, costen més que l'avaria.
3. **És un risc nou.** Un sistema que arriba a tot arreu és molt interessant per a un atacant ([T6](t6-vigilar.md)).

## Tres malentesos habituals

| Es diu… | En realitat… |
| --- | --- |
| «Com més coses vigilem, millor» | Com més avisos, menys se'n llegeixen. Es recull molt i s'avisa poc |
| «Som petits, si cau ja ho veurem» | Ho veureu quan hi sigueu. De nit i el cap de setmana és la major part de la setmana |
| «Hem comprat una eina, ja està» | L'eina no sap què és important per a vosaltres. Això ho ha de dir algú |

??? question "Preguntes de repàs"
    1. En un hospital, quina part és mètrica, quina és alerta i quina és historial? Pensa en un malalt amb un monitor al costat.
    2. La web d'en Pol respon al ping i tothom diu que no va. Com pot ser?
    3. Posa un exemple teu, no informàtic, d'una avaria que no fa soroll.
    4. *(Més difícil)* Una empresa té el 100 % dels indicadors en verd i les vendes han caigut a la meitat des de dimarts. Què falta mirar?

    ??? success "Respostes"
        1. El pols és una mètrica; el xiulet quan baixa massa, una alerta; el gràfic de tota la nit, l'historial.
        2. El ping només diu que la màquina és encesa i arriba a la xarxa. El programa de la web pot estar aturat o donar errors.
        3. N'hi ha moltes: la pila del detector de fum, una assegurança que no es va renovar, una reserva que ningú va confirmar.
        4. El primer nivell: si es pot **comprar** de debò. Potser falla el pagament, que és d'un altre proveïdor i ningú el vigila. Les vendes mateixes són una mètrica excel·lent.
