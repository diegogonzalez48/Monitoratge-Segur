# T2 · D'on surten les dades

!!! abstract "En 1 minut"
    Hi ha tres maneres de saber com està una màquina: **que ho digui un programa que hi viu a dins**, **preguntar-li per la xarxa** o **fer servir el servei com un client més**. Cap ho veu tot. Saber quin és el punt cec de cadascuna és mitja feina.

## Un exemple de cada dia: el metge

Per saber com estàs, el metge pot:

| Què fa el metge | En informàtica | Què no veu |
| --- | --- | --- |
| Posar-te un aparell que mesura tota la nit | **Agent**: un programa a dins de la màquina | Si t'apagues tu, s'apaga l'aparell |
| Fer-te preguntes i esperar resposta | **Consulta per la xarxa**, com SNMP | Només sap el que tu li saps respondre |
| Fer-te pujar escales i mirar com arribes | **Prova des de fora**: obrir la web | Sap que t'ofegues, però no per què |
| Llegir el teu diari | **Registres** (*logs*) | Només hi ha el que vas voler escriure |

Un bon diagnòstic en combina unes quantes. Un termòmetre no substitueix la conversa, ni al revés.

## Tres menes de dada

| Mena | Com és | Pregunta que respon | Exemple |
| --- | --- | --- | --- |
| **Mètrica** | Un número amb una hora | Quant? | `12:00 · disc ple al 82 %` |
| **Registre** | Una frase amb una hora | Què va passar? | `12:00 · la Marta no ha pogut entrar: contrasenya incorrecta` |
| **Traça** | El camí d'una petició | On es perd el temps? | `web 20 ms → comandes 35 ms → pagament 4.100 ms` |

La mètrica ocupa poc i es pot guardar anys. El registre ocupa molt i explica els detalls. La traça serveix quan un clic passa per molts programes i un d'ells va lent.

L'ordre habitual en una avaria és aquest: la **mètrica** diu que alguna cosa va malament, la **traça** diu on i el **registre** diu per què.

??? info "Per anar més enllà: comptadors, indicadors i histogrames"
    No tots els números són iguals, i confondre'ls dona gràfics absurds:

    | Tipus | Com es comporta | Com es llegeix |
    | --- | --- | --- |
    | **Indicador** (*gauge*) | Puja i baixa: temperatura, memòria | Tal com és |
    | **Comptador** (*counter*) | Només puja: visites des que va engegar | Mai tal com és: es mira **a quin ritme** puja |
    | **Histograma** | Quants valors han caigut a cada franja | Per calcular percentils ([T3](t3-numeros.md)) |

    Un comptador torna a zero quan el programa es reinicia. Les eines ho detecten («ha baixat, per tant ha reiniciat») i ho corregeixen. A més, un comptador petit pot **donar la volta**: a SNMP, un de 32 bits en un enllaç d'1 Gbit/s ple la dona cada **34 segons**. Si es mira cada
    minut, el resultat és inventat. Per això hi ha els de 64 bits (`ifHCInOctets`).

## Agent o sense agent

Posar un programa a cada màquina dona molt detall, però s'ha d'instal·lar, actualitzar i vigilar. I hi ha aparells on no es pot: un commutador, una impressora, una càmera.

Aquests aparells acostumen a parlar un idioma antic i molt estès, **SNMP**. Funciona com un qüestionari numerat: totes les preguntes tenen un número, i l'aparell respon. «La 1.3.6.1.2.1.1.5?» «Em dic sw01.»

!!! danger "El qüestionari sense porta"
    Les versions antigues d'SNMP, la 1 i la 2c, demanen només una paraula, i aquesta paraula viatja **sense xifrar**. Moltes vegades és `public`. Qui sigui a la xarxa la pot llegir i demanar-ho tot. La versió 3 té usuari, contrasenya i xifratge: és l'única que s'hauria de fer servir.

??? info "Per anar més enllà: OID, MIB i les tres seguretats de v3"
    - Un **OID** és el número de la pregunta. Forma un arbre mundial: `1.3.6.1.2.1` són les preguntes estàndard, i `1.3.6.1.4.1.9`, les pròpies de Cisco.
    - Una **MIB** és el diccionari que tradueix números a noms. Sense la MIB del fabricant, reps el valor però no saps què vol dir.
    - Una **trap** és al revés: l'aparell crida sense que li preguntin. És ràpida, però va per UDP i **es pot perdre sense que ningú ho sàpiga**. Serveix de complement, mai d'únic camí. La variant *inform* demana confirmació.

    SNMPv3 té tres nivells: `noAuthNoPriv` (només un nom, i no protegeix de res), `authNoPriv` (demostra qui ets, però es pot llegir) i **`authPriv`** (demostra i xifra). El model és a la RFC 3414.

    L'alternativa moderna és la **telemetria en flux** (gNMI, NETCONF): l'aparell envia les dades contínuament i amb un model clar. Encara no la tenen tots els equips.

## Demanar o rebre

| | L'eina demana (*pull*) | La màquina envia (*push*) |
| --- | --- | --- |
| Com va | El mestre passa llista | Els alumnes avisen quan arriben |
| Avantatge | Si algú no respon, **es nota** | Funciona encara que la màquina sigui darrere d'un encaminador |
| Inconvenient | Ha de poder arribar a tot arreu | Si algú calla, cal fixar-se que falta |

Cap és millor. El que és important és entendre la tercera fila: amb el segon model, **el silenci és ambigu**. S'arregla exigint un batec: «si en cinc minuts no dius res, dono per fet que no hi ets».

??? info "Per anar més enllà: el batec, o l'interruptor de l'home mort"
    La tècnica es diu *dead man's switch*, com el pedal que el maquinista del tren ha d'anar prement. S'aplica a dos llocs:

    - **Tasques programades.** La còpia, quan acaba **bé**, envia un batec. Si a les vuit del matí no n'ha arribat cap, s'avisa. Això detecta la còpia que falla i també la que no ha ni començat, perquè algú va esborrar la tasca.
    - **El mateix monitoratge.** Envia un avís permanent a un sistema extern. Quan aquest avís **deixa** d'arribar, és que el monitoratge ha caigut.

    Detall habitual: el batec s'ha d'enviar al final i només si tot ha anat bé. Si s'envia al principi, vigiles que comença, no que acaba.

## Cada quant?

Mirar més sovint detecta abans, però gasta més. La freqüència depèn de dues preguntes: **com de ràpid canvia** i **com de ràpid hi reaccionaries**.

| Què | Cada quant té sentit | Per què |
| --- | --- | --- |
| La web | 30 o 60 segons | Si cau, cada minut compta |
| La memòria | 1 minut | Canvia de pressa |
| L'espai de disc | 5 minuts o més | Gairebé mai s'omple en segons |
| La data d'un certificat | Un cop al dia | Es mou un dia cada dia |

I un límit que cal tenir present: si mires cada minut, una caiguda de 40 segons **pot no existir** per a tu. No és un error de l'eina. És que ningú mirava.

??? info "Per anar més enllà: guardar-ho, i quant"
    Mil elements mirats cada minut són **1.440.000 valors al dia**. Ningú necessita saber la temperatura minut a minut de fa dos anys, i per això es resumeix:

    | Dada | Mil elements, al dia | Quant es guarda |
    | --- | --- | --- |
    | Detall, un valor per minut | 1.440.000 | Setmanes |
    | Resum per hora: mínim, mitjana i màxim | 24.000 resums | Anys |

    Compte amb el que es perd: si un resum guarda **només la mitjana**, els pics desapareixen per sempre. Un processador al 100 % durant cinc minuts queda en un modest 8 % quan es reparteix per una hora buida. Cal guardar també el màxim.

    Les bases de dades de sèries temporals comprimeixen molt perquè els valors veïns s'assemblen. El que les fa patir no és el nombre de valors, sinó el nombre de **sèries diferents** (la *cardinalitat*). Posar l'identificador de cada client com a etiqueta crea una sèrie per client: és la manera més habitual de tombar-ne
    una.

## Que tothom sigui a la mateixa hora

Sembla un detall. No ho és. Si el rellotge d'un servidor va quatre minuts endarrerit, quan ajuntis els registres de dues màquines veuràs l'efecte **abans** que la causa. Totes les màquines han de sincronitzar l'hora amb la mateixa font, i els registres han de dir de quin fus horari parlen.

??? question "Preguntes de repàs"
    1. Una impressora no deixa instal·lar res. Com pots saber que es queda sense tòner?
    2. Per què un gràfic de «visites totals» que sempre puja no serveix gaire?
    3. En Pol rep un correu cada matí que diu «còpia feta». Fa quatre dies que no en rep cap i no se n'ha adonat. Què li recomanes?
    4. L'eina mira la web cada cinc minuts i diu que ahir no hi va haver cap caiguda. Un client jura que sí. Qui té raó?
    5. *(Més difícil)* Un agent respon perfectament i la web de la mateixa màquina no va. Digues dues causes que l'agent no pot veure.

    ??? success "Respostes"
        1. Preguntant-li per la xarxa amb SNMP, que gairebé totes les impressores entenen.
        2. És un comptador. El que interessa és el ritme: visites per minut.
        3. Que ho giri: que l'avisin quan **no** arriba. Una persona no nota les absències; un programa, sí.
        4. Poden tenir raó tots dos. Una caiguda de tres minuts hi cap entre dues mirades.
        5. Per exemple, un tallafocs que talla els clients de fora, un nom de domini mal posat o un certificat caducat. Tot això només es veu des de fora.
