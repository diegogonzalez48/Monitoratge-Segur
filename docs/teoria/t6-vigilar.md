# T6 · Vigilar sense espiar

!!! abstract "En 1 minut"
    El sistema de monitoratge sap quines màquines hi ha, de quina versió són, quan treballa cadascú i, sovint, té claus per entrar a tot arreu. És una de les peces **més delicades** de l'empresa. S'ha de protegir com a tal, i s'ha de limitar el que mira de les persones.

## Un exemple de cada dia: el vigilant de la finca

El vigilant d'un edifici té el plànol, sap a quina hora surt cada veí i porta un clauer amb totes les claus. És allà per protegir-te. Però t'agradaria saber tres coses: **qui el va contractar, què apunta a la llibreta i què passa si li roben el clauer.**

Són les tres preguntes d'aquesta pàgina.

## Si li roben el clauer

Què hi trobaria un atacant que entrés al monitoratge?

| Hi ha | Per a què li serviria |
| --- | --- |
| La llista de tots els equips, amb versions | Saber quin és vulnerable, sense fer soroll buscant-ho |
| Contrasenyes i claus per consultar-los | Entrar-hi |
| Agents instal·lats a tot arreu | Si poden executar ordres, ja és a tot arreu |
| Horaris i silencis programats | Saber quan ningú mira |
| El botó d'apagar avisos | Que ningú s'assabenti del que ve després |

No és teoria. El 2020 es va saber que uns atacants havien amagat codi maliciós dins d'una actualització legítima d'**Orion**, un programa de gestió i monitoratge de SolarWinds. La van instal·lar milers d'organitzacions, algunes de governamentals. Van triar aquell programa precisament perquè
**ja tenia permís per arribar a tot**.

Les defenses són les de sempre, aplicades sense excepcions:

1. **Només llegir.** Per saber com està una màquina no cal poder-la canviar.
2. **Una clau per a cada equip.** Si en cau una, no cauen totes.
3. **Xifrat i segon factor**, i que no es pugui entrar des d'internet.
4. **Actualitzat com el que més**, i comprovant d'on ve cada actualització.
5. **Que mirar també quedi apuntat**: qui ha apagat aquell avís, i quan.

??? info "Per anar més enllà: superfície d'atac del monitoratge"
    - **Execució remota.** Moltes eines permeten llançar ordres des del servidor «per arreglar-ho automàticament». Converteix el servidor de monitoratge en un controlador de tota la flota. Si cal, amb una llista tancada d'accions i sense paràmetres lliures.
    - **Mètriques obertes.** Els punts `/metrics` sense contrasenya expliquen versions, rutes internes i noms de clients. Han de ser en una xarxa de gestió.
    - **Injecció pels registres.** El que s'escriu en un registre ho pot haver escrit un atacant: el nom d'usuari d'un intent fallit, per exemple. Si una eina ho interpreta en lloc de mostrar-ho, hi ha un problema. El cas més conegut és **Log4Shell** (CVE-2021-44228).
    - **Secrets als registres.** Contrasenyes a l'adreça, testimonis a les capçaleres. S'han de treure **abans** de desar-los.
    - **Xarxa separada.** L'ideal és que el monitoratge visqui en una xarxa de gestió, i que siguin les connexions d'ell cap als equips, no al revés.
    - **Sortida cap al núvol.** Si l'eina és un servei extern, tot l'inventari és a casa d'un altre. Pot ser correcte, però ha de ser una decisió.

## Qui vigila el vigilant

Si el monitoratge cau, el resultat és una pantalla tranquil·la. Cal **una altra cosa, fora d'ell**, que comprovi que és viu: una altra màquina, un altre lloc, un altre camí per avisar. Pot ser molt senzilla. L'únic que no pot fer és compartir la mateixa avaria: si avisa per la mateixa connexió que ha
caigut, no avisa.

## La llibreta: què apunta de les persones

Vigilar màquines sembla inofensiu, però les màquines les fan servir persones:

| La dada tècnica… | …diu també |
| --- | --- |
| Hora d'engegada de l'ordinador | A quina hora arriba la Marta |
| Pàgines que passen pel tallafocs | Que busca feina, o que està malalta |
| Moviment del ratolí | Si és a la cadira |
| Connexió del mòbil al wifi | Per on camina |

La mateixa dada pot protegir l'empresa o controlar una persona. La diferència és **per a què es fa servir**, i això s'ha de decidir i escriure abans. Cinc preguntes ajuden:

1. **Per a què** la recollim? Si ningú sap contestar, no es recull.
2. N'hi ha prou amb **menys**? Per saber si el wifi va bé no cal saber de qui és cada mòbil.
3. **Quant de temps** la guardem?
4. **Qui** la pot veure?
5. Ho **saben** les persones?

!!! warning "El desplaçament silenciós"
    El risc no sol ser un pla malèvol. És que les dades ja hi són, i un dia algú demana: «ja que ho tens, em pots dir a quina hora entra aquest?». Es va posar per saber si els ordinadors funcionaven. Aquell dia ha canviat de propòsit sense que ningú ho decidís.

## Què hi diu la llei

No cal ser jurista, però sí saber que hi ha normes:

| Norma | Idea principal per a aquest tema |
| --- | --- |
| **RGPD** i **LOPDGDD** | Un registre que permet saber qui és algú conté dades personals: calen una finalitat, el mínim de dades i un termini |
| **LOPDGDD, article 87** | Els treballadors tenen dret a la intimitat als aparells de l'empresa. S'han d'establir criteris d'ús i **informar-ne** |
| **ENS** (RD 311/2022) | A l'administració pública i als seus proveïdors: la **vigilància contínua** és un dels principis bàsics |
| **NIS2** | A sectors importants: gestionar els riscos i notificar els incidents greus en terminis curts |

L'ENS i la NIS2 **demanen** vigilar. El RGPD i la LOPDGDD **limiten** com. No es contradiuen: vigila el que cal, digues-ho i protegeix el que reculls.

!!! note "Això és una introducció"
    Aquesta pàgina no és assessorament legal. Per a un cas concret, pregunta al delegat de protecció de dades de l'organització o consulta l'[APDCAT](https://apdcat.gencat.cat/) o l'[AEPD](https://www.aepd.es/).

??? info "Per anar més enllà: terminis, i per què el monitoratge hi té un paper"
    | Situació | Termini | El rellotge comença |
    | --- | --- | --- |
    | Violació de seguretat amb dades personals (RGPD, art. 33) | 72 hores, a l'autoritat de protecció de dades, tret que sigui improbable que hi hagi risc | Quan se'n té constància |
    | Incident significatiu (NIS2, art. 23) | 24 h l'avís previ, 72 h la notificació, un mes l'informe final | Quan se'n té constància |

    **Estat a finals de desembre de 2026:** Espanya encara no ha transposat la NIS2, tot i que el termini era l'octubre de 2024. Mentrestant continua vigent el Reial decret llei 12/2018. S'ha de tornar a mirar cada curs, i també les propostes europees per canviar els terminis del RGPD.

    Per complir-los cal saber **quan va començar** i **què es va tocar**. Sense hores fiables ni registres conservats, l'informe és una suposició. Per això els registres importants s'envien a **una altra màquina**, on qui entri a la primera no els pugui esborrar.

    A l'ENS, les mesures sobre el monitoratge són al grup `op.mon` de l'annex II, i les de registre de l'activitat, a `op.exp`. El que s'exigeix depèn de la categoria del sistema.

## Decidir abans de comprar

Amb tot el que has llegit, aquestes són les preguntes d'una organització que comença. Cap parla de marques:

1. Quines **tres coses** no poden fallar?
2. Qui ho ha de saber, i com, si fallen **un dissabte a la nit**?
3. Qui **cuidarà** el sistema, i quantes hores a la setmana?
4. On **viuran** les dades?
5. Què **no** mirarem?

Amb les respostes, triar l'eina és la part curta. És el que fa la [L11](../l11-matriu.md).

??? question "Preguntes de repàs"
    1. Per què un servidor de monitoratge és un objectiu tan bo per a un atacant?
    2. La direcció demana un informe setmanal amb l'hora d'engegada de cada ordinador «per veure qui arriba tard». Què contestes?
    3. L'eina que avisa que ha caigut la connexió a internet envia els avisos per internet. Quin problema hi veus?
    4. Es guarden tots els registres «per si de cas», sense límit. Dona dos motius per no fer-ho.
    5. *(Més difícil)* Vols saber si el wifi del pati arriba bé. Dissenya una mesura que no permeti saber qui hi era.

    ??? success "Respostes"
        1. Perquè té el mapa, les claus i el poder de fer callar les alarmes, tot al mateix lloc.
        2. Que aquelles dades es recullen per a una altra cosa. Canviar-ne la finalitat no ho decideix informàtica: cal parlar-ho amb qui porta la protecció de dades i amb la representació dels treballadors, i informar la plantilla.
        3. Que el dia que caigui no avisarà. Li cal un segon camí, com una connexió mòbil, o que ho miri algú de fora.
        4. Es guarden dades de persones sense motiu, i si algú entra se'n porta anys sencers. A més, costa diners i fa més difícil trobar res.
        5. Comptar aparells i intensitat mitjana per franges de 15 minuts, sense desar cap identificador. Si n'hi ha molt pocs, no publicar la xifra: amb un de sol, potser se sap qui és.
