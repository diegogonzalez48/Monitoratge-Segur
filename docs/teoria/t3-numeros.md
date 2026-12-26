# T3 · Els números enganyen

!!! abstract "En 1 minut"
    Un número sol no diu res: cal saber **comparat amb què**. I la mitjana, que és el primer que tothom mira, és justament la que amaga els que ho passen malament. En aquesta pàgina aprendràs a desconfiar bé.

## Un exemple de cada dia: el restaurant

Un restaurant diu que serveix els plats en **dotze minuts de mitjana**. Sona bé. Però ahir va passar això: divuit taules van esperar cinc minuts i dues, setanta-cinc.

La mitjana és certa: `(18 × 5 + 2 × 75) / 20 = 12`. I **no descriu ningú**: cap taula va esperar dotze minuts. Les dues de setanta-cinc no tornaran, i a internet no escriuran «la mitjana era correcta».

## La mitjana i els altres

Imagina cent visites a la botiga d'en Pol: 95 tarden 0,2 segons i 5 en tarden 8.

| Mesura | Com es diu | Valor | Què et fa pensar |
| --- | --- | --- | --- |
| La suma entre cent | **Mitjana** | 0,59 s | «Una mica lenta» |
| La del mig, si les poses en fila | **Mediana** o p50 | 0,2 s | «Va perfecta» |
| La que deixa 99 per sota o igual | **Percentil 99** o p99 | 8 s | «Hi ha gent patint» |

Les tres són certes. La que t'avisa del problema és l'última. Per això les webs serioses miren **percentils**: el p95 i el p99 expliquen com ho passen els que ho passen pitjor.

I no són sempre els mateixos desgraciats. Si comprar demana vint clics, la probabilitat que **almenys un** et surti lent és molt més alta que un cinc per cent.

??? info "Per anar més enllà: percentils sense prendre mal"
    - Amb un 5 % de clics lents i independents, una compra de 20 clics en té almenys un de lent amb probabilitat `1 − 0,95²⁰ ≈ 64 %`. El «5 % d'infeliços» són, en realitat, dos de cada tres compradors.
    - **Els percentils no es poden mitjanar.** La mitjana del p99 de tres servidors no és el p99 de tots tres. Per ajuntar-los cal tenir l'histograma, no el resultat.
    - Amb poques dades enganyen: el p99 de 50 visites és, simplement, la pitjor.
    - Els histogrames calculen el percentil **aproximadament**, segons les franges triades. Si l'última franja és «més de 5 s», no sabràs mai si eren 6 o 60.
    - *Omissió coordinada*: si la prova espera que acabi una petició per fer la següent, quan el sistema s'encalla deixa de preguntar, i les pitjors esperes **no surten** a l'estadística.

## Comparat amb què?

«El processador és al 80 %.» És dolent? Depèn:

| Comparat amb… | Potser vol dir |
| --- | --- |
| El límit de la màquina | Encara hi ha marge |
| Ell mateix, ahir a la mateixa hora | Si ahir era al 20 %, ha passat alguna cosa |
| El dilluns passat a les nou | Si sempre és així els dilluns, és normal |
| El que nota la gent | Si la web va ràpida, és una màquina ben aprofitada |

El que és habitual en un sistema es diu **línia de base**. Sense ella, qualsevol número pot semblar un desastre o una festa. S'obté d'una manera molt poc sofisticada: **mirant durant unes setmanes abans de posar cap avís**.

Les activitats de les persones tenen ritme: de dia, de nit, dilluns, agost, Nadal. Un llindar fix que va bé a l'agost serà un malson al novembre.

??? info "Per anar més enllà: llindars, tendències i anomalies"
    | Mètode | Va bé per a | Falla quan |
    | --- | --- | --- |
    | **Llindar fix** | Límits de debò: disc, dates, temperatura | El valor normal canvia amb l'hora |
    | **Comparació amb la setmana passada** | Activitat amb ritme setmanal | Hi ha festius, o la setmana passada ja anava malament |
    | **Predicció lineal** | «A aquest ritme, el disc s'omple en 3 dies» | El creixement no és recte |
    | **Desviació típica** (*z-score*) | Valors que es reparteixen de manera regular | Hi ha pics naturals. El trànsit gairebé mai és regular |
    | **Aprenentatge automàtic** | Moltes sèries i ningú que les miri | No et sap dir per què avisa, i aprèn com a normal el que ja era dolent |

    La predicció és infravalorada. Un disc al 82 % no diu res. Si en tres setmanes ha passat de 410 a 500 GB, creix uns **4,3 GB al dia**, i amb 26 GB lliures en queden sis dies. Això sí que és una frase útil.

    Un sistema d'anomalies avisa del que és **estrany**, que no és el mateix que el que és **dolent**. El dia de més vendes de l'any és molt estrany.

## Què mirar d'un servei

Quan no saps per on començar, hi ha quatre preguntes que serveixen per a gairebé qualsevol servei. Les va popularitzar l'equip de fiabilitat de Google amb el nom de **senyals d'or**:

| Senyal | La pregunta | A la botiga d'en Pol |
| --- | --- | --- |
| **Latència** | Quant triga? | Temps fins que surt la pàgina |
| **Trànsit** | Quanta gent hi ha? | Visites per minut |
| **Errors** | Quants no se'n surten? | Pagaments fallits |
| **Saturació** | Com de ple està? | Connexions que queden lliures |

Juntes expliquen històries. Si puja la latència i també el trànsit, hi ha molta gent. Si puja la latència i el trànsit és igual, s'ha espatllat alguna cosa. I si **baixa el trànsit de cop**, potser és que no hi poden arribar.

??? info "Per anar més enllà: RED, USE i un parany amb els errors"
    - **RED** (*Rate, Errors, Duration*): per a serveis que reben peticions. Són els senyals d'or sense la saturació.
    - **USE** (*Utilization, Saturation, Errors*), de Brendan Gregg: per a recursos, com un disc o un processador. Per a cada recurs, tres preguntes.

    *Utilització* i *saturació* no són el mateix. Un caixer de supermercat al 100 % d'utilització sense cua va perfecte. Amb deu persones esperant, està saturat. El temps d'espera no creix en línia recta: del 50 al 80 % es nota una mica, i del 90 al 99 % es dispara.

    El parany: separa la latència dels errors de la de les respostes bones. Un error instantani **millora** la mitjana. Un servei completament trencat pot tenir la millor latència de la seva història.

## Quant és «funciona»?

Es parla molt de «tres nous» o «quatre nous». Volen dir quina part del temps funciona, i la diferència entre un i altre és enorme:

| Disponibilitat | Caigut en un mes de 30 dies | Caigut en un any |
| --- | --- | --- |
| 99 % | 7 h 12 min | 3 dies i 16 h |
| 99,9 % | 43 min | 8 h 46 min |
| 99,99 % | 4 min 19 s | 53 min |

Amb 99,99 %, si l'avís arriba a algú que dorm, ja has perdut el mes abans que obri el portàtil. Prometre'l vol dir que s'arreglarà **sol**, i això costa molts diners. Ningú necessita el 100 %, i ningú el pot vendre honestament.

??? info "Per anar més enllà: sumar peces, i el 100 % fals"
    - **En sèrie**: si la botiga necessita tres peces i cadascuna funciona el 99,9 % del temps, el conjunt funciona el `0,999³ ≈ 99,7 %`: unes 2 hores i 10 minuts de caiguda al mes. Cada dependència resta.
    - **En paral·lel**: dues màquines del 99 % que es poden substituir donen `1 − 0,01² = 99,99 %`, **només si fallen per causes independents**. Si comparteixen el corrent o el mateix error de programa, no.
    - **Compte com es mesura.** «Va estar disponible el 100 %» pot excloure el manteniment, les caigudes de menys de cinc minuts i els errors que retornaven una pàgina. Pregunta sempre què s'ha descomptat.
    - Una alternativa és comptar **peticions bones entre totals**. Una caiguda a les quatre de la matinada afecta poques persones, i una a les dotze, moltes.

## Gràfics que menteixen sense voler

- **L'eix que no comença a zero.** De 98 a 99 sembla un precipici.
- **El període triat.** En una hora sembla una catàstrofe; en un mes, un dimarts.
- **Dues línies que pugen juntes.** Potser l'una causa l'altra, potser totes dues depenen d'una tercera, potser és casualitat.
- **El forat pintat com a zero.** «No tinc la dada» i «val zero» són coses molt diferents.

??? question "Preguntes de repàs"
    1. Una línia d'atenció diu que respon en tres minuts de mitjana. Quines dues preguntes faries?
    2. El disc fa mesos que és al 88 %. Un altre, en una setmana, ha passat del 40 al 60 %. Quin et preocupa més?
    3. La botiga va més ràpida que mai i no es ven res. Dona'n una explicació amb els senyals d'or.
    4. Un proveïdor promet el 99,9 % i en un mes ha caigut 50 minuts. Ha complert?
    5. *(Més difícil)* Dos servidors tenen un p99 de 2 s i de 6 s. Quin és el p99 del conjunt?

    ??? success "Respostes"
        1. Quant va esperar el que va esperar més (o el percentil 95), i si s'hi compten els que van penjar.
        2. El segon: a aquest ritme és ple en dues setmanes. El primer és estable, i només cal saber per què.
        3. Els errors: si la pàgina falla de seguida, triga poquíssim. La latència s'ha de mirar només de les respostes bones.
        4. No: en un mes de 30 dies en tenia 43. Però mira el contracte, que potser no compta els primers minuts o el manteniment.
        5. No es pot saber amb aquestes dues dades. Depèn de quantes peticions atén cadascun: calen les dades de base.
