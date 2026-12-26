# T5 · Quan falla

!!! abstract "En 1 minut"
    Tot s'espatlla. La diferència és què passa els deu minuts següents i què passa la setmana següent. Primer es **torna a posar en marxa**; després, amb calma, es busca la causa. I es busca **què** va fallar, no **qui**.

## Un exemple de cada dia: l'aixeta

Rebenta una canonada a la cuina. Ningú assenyat comença buscant per què s'ha trencat. L'ordre és un altre:

1. **Tancar la clau de pas.** Ja no surt aigua. Encara no està arreglat, però ha deixat d'empitjorar.
2. **Avisar** el veí de sota.
3. **Arreglar** la canonada.
4. **Pensar**, l'endemà: era vella? N'hi ha més d'iguals? Tothom a casa sap on és la clau de pas?

En informàtica costa seguir aquest ordre, perquè la causa és interessant i la clau de pas no. Però mentre en Pol investiga fascinat, la botiga continua tancada.

## Mentre està caigut

| Pas | La pregunta | Error habitual |
| --- | --- | --- |
| **Confirmar** | És de debò? A qui afecta? | Començar a tocar abans de saber-ho |
| **Aturar el mal** | Com ho deixo funcionant, encara que sigui a mitges? | Voler la solució perfecta |
| **Comunicar** | Qui ho ha de saber ara? | Dir-ho quan ja està arreglat |
| **Apuntar** | Què he fet i a quina hora? | «Ja me'n recordaré» |

La primera pregunta útil és gairebé sempre la mateixa: **què ha canviat?** Molts incidents vénen just després d'un canvi: una actualització, una configuració, un certificat nou. Desfer l'últim canvi és la clau de pas de la informàtica, i només funciona si algú ha apuntat quin era.

Si hi ha més d'una persona, cal que **una coordini i no toqui res**. Si tothom arregla, ningú sap què està fent l'altre, i dues solucions alhora en fan una avaria nova.

??? info "Per anar més enllà: papers en un incident"
    Els equips grans copien l'organització dels bombers (*Incident Command System*):

    | Paper | Fa | No fa |
    | --- | --- | --- |
    | **Comandament** | Decideix i reparteix | Tocar sistemes |
    | **Operacions** | És l'únic que canvia coses | Parlar amb clients |
    | **Comunicació** | Informa cada mitja hora, encara que sigui per dir «res de nou» | Prometre hores |
    | **Registre** | Escriu la línia de temps | — |

    En una empresa petita, una persona fa tres papers. No passa res mentre se sàpiga quin fa en cada moment.

    La gravetat (P1, P2…) s'ha de definir **abans**, per l'impacte: quanta gent i quina feina. Durant l'incident tothom la veu segons el seu estrès.

    Si hi ha la mínima sospita que és un **atac**, canvia tot: no s'apaga ni es reinstal·la de seguida, perquè s'esborrarien les proves, i s'ha d'avisar altra gent ([T6](t6-vigilar.md)).

### Què es diu als altres

Un bon missatge durant una caiguda és curt i honest:

> Des de les 9:10 la botiga no accepta pagaments. Es pot navegar i omplir el cistell. Hi estem treballant. Tornarem a informar a les 10:00.

No diu la causa si no se sap, no promet cap hora d'arreglar-se i sí **l'hora del missatge següent**. La gent aguanta molt millor una mala notícia que el silenci.

## Quan ja funciona

Llavors arriba la part que se salta gairebé tothom: aprendre'n. Es fa en una reunió curta i un document d'una o dues pàgines, que en anglès en diuen *postmortem*:

1. **Què va passar**, en dues frases.
2. **La línia de temps**, amb hores reals. Aquí el monitoratge és imprescindible: la memòria s'equivoca.
3. **Per què va passar**, i per què **no es va veure abans**.
4. **Què va anar bé.** També compta.
5. **Què farem**, amb nom i data. Si no, és literatura.

### Buscar què, no qui

En Joan va esborrar la base de dades que no era. Hi ha dues maneres d'explicar-ho:

| Buscant qui | Buscant què |
| --- | --- |
| «En Joan es va equivocar» | «Les dues bases de dades es diuen gairebé igual» |
| «Que vigili més» | «L'eina deixa esborrar producció sense preguntar» |
| Final: la persona amaga el proper error | Final: el proper no es pot equivocar igual |

No és una qüestió de ser amable. Si la gent té por, **deixa d'explicar coses**, i sense la informació no s'arregla res. Un procés que només funciona si ningú s'equivoca mai no funciona.

??? info "Per anar més enllà: la «causa arrel» no existeix"
    La tècnica dels **cinc perquès** consisteix a preguntar «per què?» fins arribar al fons:

    > La web va caure. Per què? El disc era ple. Per què? Els registres no s'esborraven. Per què? La tasca es va perdre en canviar de servidor. Per què? No era a la llista. Per què? No hi ha llista.

    És útil i té un defecte: dona **un** camí, i els accidents en tenen uns quants alhora. En el mateix cas també és cert que ningú vigilava el disc i que l'avís anava a una persona que ja no hi treballa. James Reason ho explicava amb el **formatge suís**: cada defensa té
    forats, i l'accident passa quan s'alineen.

    Per això es prefereix parlar de **factors que hi van contribuir**. I convé desconfiar de l'«error humà» com a conclusió: sol ser el punt on hem deixat de preguntar.

    Compte també amb el **biaix retrospectiu**: sabent el final, el senyal era evident. En aquell moment n'hi havia quaranta de semblants.

## Què s'ha promès

Quan una empresa contracta un servei, algú promet alguna cosa. Hi ha tres sigles que es confonen contínuament:

| Sigla | Què és | Exemple |
| --- | --- | --- |
| **SLI** | El que **mesures** | Aquest mes, el 99,95 % dels pagaments han anat bé |
| **SLO** | El que **vols** | Volem que sigui, com a mínim, el 99,9 % |
| **SLA** | El que has **signat**, amb conseqüències | Si baixa del 99,5 %, et tornem el 10 % |

L'objectiu intern ha de ser **més exigent** que el contracte. Si no, t'assabentes que has fallat el dia que ja has de pagar.

??? info "Per anar més enllà: el pressupost d'errors"
    Si l'objectiu és el 99,9 %, estàs dient que el 0,1 % **pot fallar**. En un mes de 30 dies són uns 43 minuts. Aquesta idea es diu **pressupost d'errors**, i canvia les discussions:

    - Si en queda, es poden fer canvis i provar coses.
    - Si s'ha gastat, es frena i es dedica el temps a la fiabilitat.

    Deixa de ser una baralla d'opinions entre qui vol novetats i qui vol estabilitat.

    També dona una manera millor d'avisar: en lloc de «hi ha errors», s'avisa si **a aquest ritme el pressupost s'acaba**. Si es gasta 14 vegades més de pressa del compte, es desperta algú. Si és només una mica, es crea una tasca. Es diu *burn rate*.

## Assajar

El pla que ningú ha provat no és un pla. Hi ha empreses que apaguen màquines a posta, en horari de feina i amb tothom avisat, per veure si passa el que està escrit. No cal arribar a tant: **restaurar una còpia un cop al trimestre** o fer un simulacre de mitja hora ja descobreix gairebé sempre alguna
cosa.

El [repte](../repte.md) d'aquest curs és exactament això.

??? question "Preguntes de repàs"
    1. La web cau just després d'una actualització. Què fas primer, investigar l'error o tornar enrere?
    2. Escriu el missatge que enviaries als clients als deu minuts de caure, sense saber encara la causa.
    3. «L'incident es va produir perquè en Joan no va seguir el procediment.» Quines tres preguntes li falten?
    4. Una empresa signa el 99,9 % i el seu objectiu intern també és el 99,9 %. Quin problema té?
    5. *(Més difícil)* En vuit mesos no heu tingut cap incident. Dona una explicació bona i una de dolenta.

    ??? success "Respostes"
        1. Tornar enrere, després de guardar els registres. La causa es busca amb la botiga oberta.
        2. Ha de dir què no funciona, què sí, que s'hi treballa i **quan tornaràs a escriure**. No ha de prometre l'hora de la solució.
        3. Per exemple: el procediment es podia seguir? L'havia vist algú? Per què l'eina va deixar continuar?
        4. No té marge: quan nota que falla l'objectiu, ja ha incomplert el contracte.
        5. La bona: s'han arreglat les causes i es canvia amb cura. La dolenta: n'hi ha hagut i ningú els ha apuntat, o ningú s'atreveix a tocar res.
