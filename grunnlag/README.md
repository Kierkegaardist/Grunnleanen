# Grunnleanen

[Åpne Grunnleanen på nett](https://kierkegaardist.github.io/Grunnleanen/)

En norsk modell av Grunnloven i Lean 4. Åpne [forsiden](nettside/index.html),
[Enkelt forklart for klasserom og nysgjerrige](nettside/enkelt.html) eller [funnene](nettside/funn.html)
lokalt i en nettleser. [Paragrafoversikten](nettside/oversikt.html), [lovgangen](nettside/lovgang.html),
[stemmesimulatoren](nettside/votering.html), [statsrådet](nettside/statsrad.html),
[arvefølgen](nettside/arv.html), [stortingsvalget](nettside/valg.html),
[rettighetssiden](nettside/rettigheter.html), [selvendring](nettside/selvendring.html),
[tilstandsmaskinen](nettside/tilstand.html),
[tolkningsprofilene](nettside/profiler.html),
[lovlaget, Dokument 12-laboratoriet og historikken](nettside/lovlag.html),
[Lean-bevisviseren](nettside/bevis.html),
[oversiktsartikkelen](nettside/artikkel.html) og
[den engelske innføringssiden](nettside/en.html)
virker uten nettforbindelse.

[Katalogen over funn](FUNN.md) viser hvordan 76, 57 og 43 ja kan være nok
under ulike forutsetninger om selvendring. Den viser også [hva som endres
når sak reises](FUNN.md#8-hva-endres-når-sak-reises) etter §§ 89 og 97.
Hvert spørsmål har et eksempel
du kan etterprøve i Lean. [Søket etter motstrid](MOTSTRID.md) samler
spørsmål 137 og 145–156 og skiller motstrid under faste fakta fra
motstrid under én lesning og fra hull.

## Bruk og deling

Prosjektets egen kode, inkludert Lean-bevis og tester, følger [MIT-lisensen](LICENSE).
Egne tekster, inkludert artikler, funn og forklaringer på nettsidene, følger
[CC BY 4.0](CC-BY-4.0.txt). Oppgi «Grunnleanen contributors», oppgi kilden,
lenk til [lisensen](https://creativecommons.org/licenses/by/4.0/) og merk endringer.
Dette omfatter ikke eksterne kilder, sitater, bilder eller skrifter.

## Bilder og skrift

Sidene viser utsnitt av Oscar Wergelands [Eidsvold 1814](https://commons.wikimedia.org/wiki/File:Eidsvoll_riksraad_1814.jpeg)
(falt i det fri) og Guy Delsauts [Norwegian Parliament – Oslo](https://commons.wikimedia.org/wiki/File:Norwegian_Parliament_-_Oslo.jpg)
([CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), samme lisens for utsnittet).
Prosjektets egne merker ([bevisseglet](nettside/logo.svg),
[flertallsbuen](nettside/merke-flertall.svg) og
[paragrafseglet](nettside/merke-paragraf.svg)) følger [CC BY 4.0](CC-BY-4.0.txt).
Skriftene [Cormorant Garamond](nettside/Cormorant-LICENSE.txt) og
[Source Sans 3](nettside/SourceSans-LICENSE.txt) følger med under SIL Open Font License 1.1.

## English overview

**Grunnleanen** is a formal partial model of the Constitution of the Kingdom of
Norway (*Kongeriket Norges Grunnlov*) written in **Lean 4.36.0** (`Std` only,
zero Mathlib dependency, **0 `sorry`**, **0 custom axioms**). Across **41 Lean
files** (**2,186 declarations**, including **981 theorems**), it tracks all
**110 in-force articles** and **323 clauses** (*punktum*: 250 formally modeled,
28 delegated to statutory law, and 45 open legal standards represented as typed
premises). Headline machine-checked results include the §§ 57 & 59 electoral
threshold conflict proven across all **4,096 interpretation profiles** and
verified against all five official Storting elections **2009–2025** with zero
discrepancies, judicial-appointment deadlocks (§§ 90 & 95), § 121
self-amendment thresholds, a global constitutional state machine with liveness
and deadlock proofs, real 2025–2029 *Dokument 12* amendment bills, and
emergency-powers / parliamentarism / multi-right ECHR interplay.

Read the standalone offline English companion page at
[nettside/en.html](nettside/en.html) (or live at
[grunnleanen.no/en.html](https://grunnleanen.no/en.html)), try the interactive
visual guide in English at [nettside/explore.html](nettside/explore.html)
([grunnleanen.no/explore.html](https://grunnleanen.no/explore.html)), inspect
every proof
in the offline Lean viewer ([nettside/bevis.html](nettside/bevis.html)), or
verify locally with `lake build` and `node tester/kontroller.cjs`.


## Kan § 97 være til hinder for en anvendelse før noen reiser sak?

Ja, i modellen. Anta at en bestemt bruk av en lov er vurdert som forbudt
tilbakevirkning. Før noen reiser sak, har domstolen ingen prøvingsplikt
etter § 89. Reises det en sak der samme anvendelse er relevant, får
domstolen prøvingsplikt. Vurderingen etter § 97 er den samme.

I [Rettigheter.lean](Grunnloven/Rettigheter.lean) viser
`sperreUtenPrøvingsplikt` dette eksempelet. `sammeVurdering` viser også
at et uavklart spørsmål forblir uavklart når saken reises.
Se [forutsetningene](TOLKNINGER.md#menneskerettigheter).

## Når er en vurdering avklart?

Velg [lukket rettsmøte](nettside/rettigheter.html#lukking) og eksempelet
«Barnefordeling». Én av de to alternative grunnene til lukking er oppfylt.
Endre svaret om privatliv til «Nei». Nå er vurderingen åpen til du svarer
på spørsmålet om allmenne interesser. Se [alle ni svarpar](FUNN.md#46-er-én-grunn-nok-til-å-lukke-et-rettsmøte).

Prøv også [«Forhåndssensur av en avis»](nettside/rettigheter.html#ytring).
Alle fire svar er ja. Likevel faller tiltaket utenfor unntaket i § 100
fjerde ledd. Beviset `ytringAleneIkkeNok` viser hvorfor skjemaet alene
ikke kan avgjøre om tiltaket er lovlig.

I [Rettigheter.lean](Grunnloven/Rettigheter.lean) viser `avgjortBestår` at
et avgjort resultat står fast når bare ukjente svar fylles ut. Korrigerer
du derimot et tidligere ja eller nei, kan utfallet endre seg.
[Vern.lean](Grunnloven/Vern.lean) inneholder blant annet modeller for barns
rettigheter, erstatning, utdanning og miljø. Se [avgrensningene](TOLKNINGER.md#menneskerettigheter).

## Kan en liste få et mandat med under fire prosent?

Velg «Lite parti, 3,6 % i distriktet» i [valgsimulatoren](nettside/valg.html).
Tindelaget får ett av 20 direktemandater. Den nasjonale sperregrensen
gjelder bare utjevning. Se [hvorfor Tindelaget vinner siste mandat](FUNN.md#10-kan-en-liste-få-mandat-med-under-fire-prosent).
Prøv så «Lik kvotient: 15 mot 7». Det andre
mandatet avgjøres av stemmetallet fordi 15 / 3 og 7 / 1,4 begge er 5.
Velg «Likt stemmetall» og bytt loddrekkefølge. Se [hvorfor loddet
avgjør første og fjerde mandat](FUNN.md#17-når-avgjør-loddet).

[Valg.lean](Grunnloven/Valg.lean) viser at en deltakende liste med høyeste
kvotient får mandatet i hver runde, og at ingen mister et mandat når
antallet økes med én ved uendret stemmetall og loddrekkefølge.
Se [fordelingen ved tre, fire og fem mandater](FUNN.md#18-kan-en-liste-miste-et-direktemandat-når-distriktet-får-ett-til).
I [Valgoppgjor.lean](Grunnloven/Valgoppgjor.lean) utvides dette til hele
oppgjøret med 169 mandater i alle 19 valgdistrikter (150 direktemandater,
omregning etter § 11-7 og plassering av de 19 utjevningsmandatene etter
§ 11-8), og i [Valgdata.lean](Grunnloven/Valgdata.lean) og
[landsutforskeren](nettside/valg.html#panel-landsvalg) er modellen kontrollert
mot Valgdirektoratets offisielle oppgjør for alle fem stortingsvalgene 2009,
2013, 2017, 2021 og 2025 (0 avvik over alle 169 mandater i samtlige valg), med
en interaktiv sperregrense-glider (2–6 %, jf. NOU 2020: 6). Alle ti
interaktive utforskersider har sporbar bevisvisning
([bevisspor.js](nettside/bevisspor.js)) koblet rett til eksakt linjenummer i den
frakoblede, syntaksfargede [Lean-bevisviseren](nettside/bevis.html) med
aksiommerker fra `Dekning.lean`, og [RETTSKILDER.md](RETTSKILDER.md) samler den
rettsvitenskapelige gjennomgangen av rettspraksis og litteratur for funn 137
og 145.
Se også [Stortinget](Grunnloven/Storting.lean), [domstolene](Grunnloven/Domstoler.lean),
[rikets øvrige institusjoner](Grunnloven/Riket.lean) og den samlede
[grunnlovskjernen og tilstandsmaskinen](Grunnloven/Kjerne.lean)
([livlighet](Grunnloven/Livlighet.lean), [vranglåser](Grunnloven/Vranglaas.lean),
[broer](Grunnloven/KjerneBro.lean) og [tilstandsmaskinen på nettsiden](nettside/tilstand.html)),
samt det [normative rammeverket og konsistenskartet](Grunnloven/Normer.lean)
([tolkningsprofiler](Grunnloven/Tolkningsprofiler.lean),
[konsistenskart](Grunnloven/Konsistenskart.lean) og
[profilutforskeren](nettside/profiler.html)), og
[lovlaget under Grunnloven](Grunnloven/Lovlag.lean) med
[historiske grunnlovssnitt for 1814–2026](Grunnloven/Historikk.lean) og
[Dokument 12-laboratoriet for 2025–2029](Grunnloven/Dokument12.lean)
([lovlag, Dokument 12 og historikk på nettsiden](nettside/lovlag.html#panel-dok12)), samt
[beredskap og krisefullmakter](Grunnloven/Krise.lean),
[parlamentarisme og budsjettlås](Grunnloven/Parlamentarisme.lean)
([tilstandsmaskinen på nettsiden](nettside/tilstand.html#panel-parl-krise)) og
[samspill mellom menneskerettigheter og EMK](Grunnloven/Rettighetssamspill.lean)
([rettighetssiden](nettside/rettigheter.html#panel-samspill)).

## Saksnotat om § 97

Åpne [saksnotatet](nettside/sak.html). Eksempelsaken gjelder en fiktiv
pensjonist som får en mindre gunstig regulering av en løpende pensjon. Sju
momenter fra Høyesteretts dom [HR-2016-389-A](kilder/rettspraksis/sak2015-1740.pdf)
står side om side med sakens fakta, hvert med ett argument for og ett mot
brudd og lenker til domsavsnittene. Velg «Ukjent variant». Bare momentet
«Plutselig eller varslet» skiller seg nå fra dommen, og vurderingen står som
ukjent. Tabellen viser alle seks kombinasjoner av vurdering og sak for
domstolen. Et søksmål endrer bare prøvingsplikten etter § 89.

«Ny sak» starter med alle momenter ukjent. Du velger selv om saken lagres i
nettleseren, og du kan laste ned og åpne saksfilen. «Eksporter saksnotat» gir
én HTML-fil uten skript som kan leses uten nett, med kilder, premisser, åpne
spørsmål og lenker til beleggene. Modellen bruker bare din vurdering av om
anvendelsen er forbudt tilbakevirkning
([`faktaBrukesIkke`](Grunnloven/Saksnotat.lean)). Saken og forventede utfall
er dokumentert i [saker/pensjonsregulering.md](saker/pensjonsregulering.md).
Kontrollen krever at hvert sitat står ordrett i riktig avsnitt i dommen, og
prøver lagrede og gjenåpnede saksfiler mot Lean.

## Hvem mister arveretten?

Velg «Akkurat to tredjedeler» i [arvefølgen](nettside/arv.html#panel-taper).
Med Kongens samtykke holder 76 av 114 stemmer for å ta imot en annen krone.
Endre til 75. Tapet rammer også etterkommerne. Sett tilbake 76 og kryss av
for ekteskap uten tillatelse. Samtykket til kronen dekker ikke ekteskapet.
Se [hvorfor tapet ikke rammer søsken](FUNN.md#11-hvem-mister-arveretten)
og hva `tapIBarnetsGren` i [Arv.lean](Grunnloven/Arv.lean) viser om
brudd hos felles forfedre.

## Hvem overtar når tronarvingen er forhindret?

Velg «Arvingen syk, barnet voksent» i [arvefølgen](nettside/arv.html#panel-regent).
Fjern krysset for at barnet er neste arveberettigede. Nå går oppgaven
til statsrådet selv om barnet er myndig.

Sett krysset tilbake og fjern krysset for at Stortinget er samlet.
Barnet skal nå avlegge skriftlig ed i statsrådet. Kryss av for at den
nærmeste har avlagt eden før. Barnets plikt endres først når du krysser
av for barnets egen ed. Se [hva som skjer når barnet overtar](FUNN.md#16-fritar-forelderens-ed-barnet).

Velg «Søster 1989, bror 1990». Endre brorens fødselsår til 1989.
Begge beholder arveretten, men nå går broren først. Endre så søsterens
år til 1970. Nå står bare broren igjen.

[Arv.lean](Grunnloven/Arv.lean) viser blant annet at en ikke-tom, endelig
liste med arveberettigede har én første linje. Entydighet for personer krever
at hver person har en unik plass i slektstreet. Se [tolkningene](TOLKNINGER.md#arv-og-regentskap).

## Når kan en statsråd behandle en ny sak?

Velg «Mistillit, ikke søkt» i [statsrådet](nettside/statsrad.html).
Fjern krysset for nødvendig sak. Saken er sperret allerede ved vedtaket.
Kryss av for levert søknad. Kongen må nå innvilge den, men saken er
fortsatt sperret. Etter fratreden vurderer vi ikke lenger saken for dette
medlemmet. Prøv også «Mistillit mot en annen». Se [begge sakstyper før
og etter søknaden](FUNN.md#12-hvilke-saker-kan-en-statsråd-behandle-etter-mistillit).

## Hvem skal kontrasignere?

Velg «Statsministeren borte» i [statsrådet](nettside/statsrad.html).
Det første tilstedeværende medlemmet er riktig rolle. Kryss av for militær
kommandosak. Nå må du velge «Den som foredro saken», også om du krysser
av for at statsministeren var til stede. Når regjeringen beslutter i
Kongens fravær, prøver [Riket.lean](Grunnloven/Riket.lean) i stedet de to
formkravene i § 32.

## Hvor mange må møte i statsrådet?

Velg «Halvparten borte (§ 29)» i statsrådet. Med fem av ti til stede
mangler én for å oppfylle § 27. Ved lovlig forfall må én konstitueres.
Endre medlemstallet til ni og behold fem til stede. Nå er oppmøtet tilstrekkelig.
Velg «Fravær uten lovlig forfall». Seks av ti møter. Rådet er
beslutningsdyktig selv om minst én har brutt møteplikten. Se
[alle fire tilfellene](FUNN.md#13-kan-statsrådet-fatte-beslutninger-ved-brudd-på-møteplikten).
Simulatoren teller bare ekstra plasser. Hvem som skal foredra saken ved lovlig
forfall, prøves separat i Lean.

[Statsraad.lean](Grunnloven/Statsraad.lean) viser blant annet hvorfor antallet
er minimalt, hvordan mistillit utløser plikter og hvem som skal kontrasignere.
[Fullmakter.lean](Grunnloven/Fullmakter.lean) inneholder flere regler om
utøvende myndighet. Se [avgrensningene](TOLKNINGER.md#statsrådet-og-utøvende-myndighet).

## Kan Kongen stanse en lov for alltid?

I [modellen for §§ 76–81](Grunnloven/Lovgang.lean) kan Kongen utsette en
lovbeslutning. Velg eksempelet «Vedtatt etter to valg (§ 79)» i lovgangen.
Fjern krysset for endelig sesjonsslutt og sett det tilbake. Prøv så å
endre antallet mellomliggende storting fra to til ett.

Beviset `utenSanksjon` gir nødvendige og tilstrekkelige vilkår i modellen.
Beviset `ingenVarigBlokkering` viser at utfallet ved sesjonsslutt er lov
uansett svar dersom beslutningen er forelagt og vilkårene i § 79 er oppfylt.
Det gjentatte vedtaket inngår i vilkårene. Bevisene sier ingenting om
et senere storting vil vedta samme tekst. Se [eksempelet med retur og
manglende svar](FUNN.md#9-når-blir-en-lovbeslutning-lov-uten-sanksjon).

## Hvor få ja-stemmer kan være nok?

Av 169 representanter (§ 57) må minst 113 være til stede (§ 73).
Hvis alle som er til stede stemmer ja eller nei, holder 76 ja-stemmer ved
minste lovlige oppmøte. Ved fullt oppmøte kreves 113 ja-stemmer.
Se [Stortingets forklaring av voteringer](https://www.stortinget.no/no/stortinget-og-demokratiet/arbeidet/voteringer/).

[Lean-bevisene](Grunnloven/Grunnlovsendring.lean) viser både at færre enn 76
aldri er nok og at 76 kan oppfylle tallkravene. Uten avgitte stemmer regner vi
ikke noe flertall som oppnådd.

## Hvor mange vedtak kan treffes i én valgperiode?

I [modellen med tre regler](Grunnloven/TreRegler.lean) kan det treffes
høyst to vedtak i samme valgperiode. Det første må da treffes på første
storting. Neste forslag må fremmes på andre storting og vedtas på tredje.
Med fast vern av valgkravet er det bare plass til ett vedtak per periode.

Begge grensene kan nås. De gjelder uansett hvor lang rekken er, fordi
[modellen utelukker parallelle saker](TOLKNINGER.md#tre-regler-og-tidligste-vedtak).
Hvert vedtak krever minst 43 ja.

## Hvor raskt kan 43 ja av 85 bli nok?

I [forsøket med tre regler](Grunnloven/TreRegler.lean) fremmes et forslag
før valget. På første storting etter valget senker 76 av 113 både oppmøte-
og flertallskravet og åpner for vedtak i samme valgperiode. Et nytt forslag
fremmes på andre storting. Først på tredje storting kan 43 av 85 vedta det.

Med fast vern av valgkravet kan bare de to tallkravene senkes. Da må det
nye forslaget vente til første storting etter neste valg. Begge tidsplanene
er [hypotetiske](TOLKNINGER.md#tre-regler-og-tidligste-vedtak).

## Kan 43 ja av 85 være nok?

Ja, i [forsøket med to regler](Grunnloven/Samspill.lean). Først må minst
76 av 113 stemme for å senke begge kravene. I neste sak holder det da at
85 møter og 43 stemmer ja. Møter én til, gir 43 bare halvparten.

Senker man ett krav om gangen, trengs 57 ja i den andre saken. Senkes
oppmøtekravet først, holder det at 85 møter. Senkes flertallskravet først,
må fortsatt 113 møte. Først i tredje sak holder 43 ja.

`heleRekken` og `skarpGrense` viser hvordan [fast vern av reglene](TOLKNINGER.md#samspill-mellom-oppmøte-og-flertall)
avgjør hvor få ja som er mulig. Senkingene er hypotetiske.

## Kan vernet av flertallskravet selv oppheves?

I [forsøket med opphevbart vern](Grunnloven/Regelvern.lean) møter 113
representanter hver gang. Først opphever 76 vernet. Så senker 76 kravet
fra minst to tredjedeler til mer enn halvparten. Først i tredje sak
holder 57 ja. Selv 113 ja er for lite til å oppheve vernet og senke
kravet i samme sak, fordi vernet fortsatt gjelder ved avstemningen.

Med fast vern må alle vedtak oppfylle de opprinnelige kravene.
Begge formene for vern er [hypoteser](TOLKNINGER.md#vern-av-flertallskravet).
Se også [grensetestene](tester/Regelvern.lean).

## Kan to grunnlovsendringer vedtas i samme valgperiode?

I [forsøket med valgkravet](Grunnloven/Valgkrav.lean) fremmes først et
forslag på tredje storting om å tillate avgjørelse i samme valgperiode.
Selve endringen må vente til etter valget. Vedtas den på første storting,
kan et nytt forslag fremmes på andre og vedtas på tredje. Begge vedtak
får 76 ja av 113 fremmøtte.

`enesteTidsplan` viser hvorfor det ikke går om første vedtak utsettes til
andre storting. Med særskilt vern av valgkravet må hvert forslag vente
til etter neste valg. Se [forutsetningene](TOLKNINGER.md#valgkravet-i--121).

## Kan 57 ja være nok uten å endre flertallskravet?

Ja, i et hypotetisk forsøk med [oppmøte etter § 73](Grunnloven/Oppmote.lean).
Først møter 113 representanter. Med 76 ja senker de oppmøtekravet til mer
enn halvparten av 169. I neste sak møter 85. Da er 57 ja nok til å oppnå
to tredjedeler av stemmene. Med 56 ja faller forslaget.

`førSenking` viser hvorfor 85 fremmøtte ikke selv kan innføre den lavere
grensen. `minst57` og `åpentEksempel` viser at 57 er det laveste mulige
antallet ja etter senkingen. Med særskilt vern av oppmøtekravet gjelder
fortsatt minst 76 ja i hele rekken. Se [forutsetningene](TOLKNINGER.md#oppmøte-ved-grunnlovsendringer)
og [grensetestene](tester/Oppmote.lean).

## Kan § 121 endre seg selv?

I [forsøket med selvendring](nettside/selvendring.html) møter 113 i begge saker.
Med åpen tolkning kan 76 ja først senke kravet til mer enn halvparten.
Da holder 57 ja i neste sak. Prøv 57 i begge saker. Nå faller selve senkingen.

I [Selvendring.lean](Grunnloven/Selvendring.lean) viser `åpenStart` at første
sak under åpen tolkning har nøyaktig de opprinnelige kravene. Under streng
tolkning er to tredjedeler vernet. Induksjonsbeviset `strengtVern` viser at
alle vedtak i enhver tillatt rekke da oppfyller den opprinnelige modellen.
`ordinærMulig` gir et eksempel på en tillatt ordinær endring.
Se [forutsetningene](TOLKNINGER.md#selvendring-av--121).

## Hva gjenstår ved en grunnlovsendring?

Modellen for § 121 krever at forslaget fremmes på første, andre eller tredje
storting i én valgperiode og avgjøres på første, andre eller tredje storting
i den neste. Kunngjøring av forslaget og vurderingene av Grunnlovens ånd og
prinsipper er uttrykkelige forutsetninger. En egen kontroll i
[Grunnlovsendring.lean](Grunnloven/Grunnlovsendring.lean), `Endringssak.fulgtOpp`,
krever i tillegg begge underskriftene, oversendelse til Kongen og kunngjøring
av den vedtatte bestemmelsen. Den avgjør ikke når endringen trer i kraft.
Stemmesimulatoren viser bare tallkravene.

## Hva er kontrollert?

[Kildeoversikten](kilder/LESMEG.md) skiller mellom 110 gjeldende, ti opphevede
og to tomme paragrafer i den registrerte versjonen. I
[paragrafoversikten](nettside/oversikt.html) kan du søke etter `åpenStart`
og finne både demonstrasjonen og Lean-filen for § 121.

- Alle 110 gjeldende paragrafer har en valgt definisjon. Det er 106 ulike
  definisjoner. §§ 49, 55 og 58 deler `gjennomført`. § 51 har en egen
  kontroll av lovgrunnlaget. Se [gjennomgangen av premissene](GJENNOMGANG.md).
- Alle 209 ledd og 323 punktum/bokstavpunkter har status i
  [inventaret](kilder/grunnloven_inventar.json) og i
  [paragrafoversikten](nettside/oversikt.html): 250 formelt modellert (med
  Lean-definisjon og teorem), 28 delegert til lov og 45 åpne rettslige
  standarder (med typet premiss i Lean og henvisning til tolkningsnotatene).
- «Med valgt bevis» viser 103 paragrafer med til sammen 101 ulike teoremer.
  Eksempelvis gjelder `utenHjemmel` både frihetsberøvelse og ytringer.
  Utvalget er ikke uttømmende. Et bevis kan gjelde bare ett grensetilfelle.
- «Med simulator» viser 25 paragrafer. En simulator kan prøve færre vilkår
  enn Lean-filen. For § 12 prøver den bare størrelsen på statsrådet.

Tallene sier ingenting om andelen av lovteksten som er bevist.
[Tolkningene](TOLKNINGER.md) beskriver forenklinger og eksterne premisser.
En kontroll mot den lokale kilden bekrefter inventaret, ikke den juridiske
tolkningen eller om lovteksten senere er endret.

## Oppdater funn og lag en lokal nettutgave

[Funnsiden](nettside/funn.html) bygger på [FUNN.md](FUNN.md).
Et rent nummer søker etter spørsmålsnummer. Skriv for eksempel «§ 95»
for å søke i teksten. Lenken `funn.html#137` åpner svaret direkte.
Etter endringer i FUNN.md kan du lage datafilen på nytt i PowerShell.
Bare dette steget trenger Markdown-verktøyet Marked.

~~~powershell
npm.cmd install --prefix .lake/funn --no-save --ignore-scripts marked@15.0.12
$env:NODE_PATH = Join-Path $PWD ".lake/funn/node_modules"
node kilder/lag_funn.cjs
node tester/kontroller.cjs
~~~

Etter lokal commit lager `python -I kilder/lag_nettpakke.py` en zip-fil i
`.lake` fra siste commit. Pakk den ut og åpne `index.html`. Kildehenvisninger
går til mappen `grunnlag`. Sett `NETTSIDE` til den utpakkede mappen for å
kjøre nettleserkontrollen mot utgaven. Pakken har ingen Git-historikk,
lokal kopi av Lovdata eller artikkelutkast. GitHub Actions kjører kontroll og pakking uten publisering.

## Kontroller arbeidet

Bruk Elan med versjonen i `lean-toolchain`. Kjør fra prosjektmappen.
På Windows kan du gjøre Elan tilgjengelig i den aktive PowerShell-økten med
`$env:Path = "$env:USERPROFILE\.elan\bin;$env:Path"`.

~~~powershell
lake build
node tester/kontroller.cjs
~~~

Den andre kommandoen bygger modellen, sjekker nettsidens skript og data og
sammenligner JavaScript med Lean for alle 14 535 mulige grunnlovsvoteringer
og 12 288 lovsaker rundt tallgrensene. For statsrådet prøves 1 772 deltilfeller
fordelt på oppmøte (1–40 medlemmer), mistillit og kontrasignatur.
For arvefølge og regentskap sammenlignes 144 søskenpar, 116 272 kombinasjoner
av handlinger og stemmetall, 576 situasjoner rundt myndighetsalderen og alle 16 tilfeller for regentens ed.
Valgtesten prøver 20 624 kombinasjoner for stemmerett og utjevning
og sammenligner 1 248 mandatfordelinger runde for runde med Lean.
På rettighetssiden prøves alle 1 056 kombinasjoner av ja, nei og ukjent.
For selvendring prøves 4 224 kombinasjoner av regel, tolkning, stemmetall,
tidspunkter og eksterne premisser. For tilstandsmaskinen prøves 1 500 overganger
og klassifiseringer over de åtte scenariene og grensetilfellene mot Lean.
For tolkningsprofilene prøves alle 4 096 profiler over alle 14 situasjoner
(57 344 vurderinger) mot Lean. For lovlaget og de seks historiske snittene
(1814–2026) prøves 480 forslagstester, 264 grensesnittester, 300 historiske
temaceller og alle 4 096 profiler over samtlige 6 snitt (24 576 vurderinger)
mot Lean. For Dokument 12-laboratoriet (ti reelle grunnlovsforslag fra
2023–2024 for perioden 2025–2029) prøves 10 metadata-rader, 600 lovlagstester,
1 400 detaljerte situasjonsceller og 81 920 profil-forslag-vurderinger
(4 096 profiler × 2 nødmodi × 10 forslag) mot Lean. For beredskap,
krisefullmakter, parlamentarisme og samspill mellom menneskerettigheter og EMK
prøves 35 beredskapslovprøver, 1 507 krisevurderinger, 720
parlamentarisme-overganger/klassifiseringer og 9 737 flerrettighetsprøver mot
[tester/Krise.lean](tester/Krise.lean) og
[tester/Rettighetssamspill.lean](tester/Rettighetssamspill.lean). I tillegg kontrolleres Valgdirektoratets offisielle valgdata for
2009, 2013, 2017, 2021 og 2025 ([valgdata_2009_2025.json](kilder/valgdata_2009_2025.json)),
parametriserte sperregrenseprøver (2–6 %) mot [tester/Valgoppgjor.lean](tester/Valgoppgjor.lean),
den frakoblede Lean-bevisviseren ([lean_indeks.json](kilder/lean_indeks.json),
[lean-kilder.js](nettside/lean-kilder.js), [bevis-indeks.js](nettside/bevis-indeks.js))
mot direkte `DeclarationRanges` og `collectAxioms` fra Lean, og
samtlige sporbare bevisvisninger i [bevisspor.js](nettside/bevisspor.js) mot
Lean-miljøet. Testen kontrollerer også inventaret hvis
den lokale HTML-kopien finnes. Du trenger Node.js og Python 3.9 eller nyere.
Prosjektet har ingen avhengigheter utenfor Lean. En ren klone uten
Lovdata-kopien bygger og består kontrollen. Da hoppes bare kildekontrollen over,
mens den frakoblede kontrollen av overvåkningsskriptet
[kilder/sjekk_lovdata.py](kilder/sjekk_lovdata.py) alltid kjøres mot syntetiske
eksempler uten lovtekst. I tillegg kontrollerer GitHub Actions ukentlig
(`.github/workflows/lovdata-overvaakning.yml`) om Lovdatas tekst avviker fra
kontrollsummene i `kilder/grunnloven_inventar.json`, uten å lagre lovtekst i
repositoriet. Merk at GitHub pauser planlagte arbeidsflyter etter 60 dager uten
aktivitet i repositoriet; kontrollen kan da alltid startes manuelt med
`workflow_dispatch`.

[Dekningskontrollen](tester/Dekning.lean) leser det kompilerte biblioteket og
[grunnlovsinventaret](kilder/grunnloven_inventar.json).
Den avviser egne aksiomer og avhengigheter utenfor `propext`, `Classical.choice`
og `Quot.sound` blant aksiomene som brukes av definisjoner og teoremer, og den
feiler hvis et punktum mangler status eller viser til et Lean-navn eller en
typet premiss som ikke finnes.
For hvert valgt bevis kontrollerer [testprogrammet](tester/kontroller.cjs)
at utsagnet viser til den valgte definisjonen direkte eller via andre
definisjoner i samme modul, og kjører negative tester som bekrefter at
dekningstesten avviser manglende status og ukjente Lean-navn. Paragrafkoblingen vurderes manuelt.
Vedlikehold utvalget i `MODELLER` i [lag_oversikt.py](kilder/lag_oversikt.py)
og punktumdekningen i [punktum_dekning.json](kilder/punktum_dekning.json),
og kjør `python -I kilder/lag_grunnlovsinventar.py kilder/grunnloven_lovdata.html`
og `python -I kilder/lag_oversikt.py` etter endringer.

### Valgfri nettleserkontroll

Med Edge installert kan du kjøre [nettsidetesten](tester/nettside.cjs)
med en midlertidig installasjon av Playwright uten å endre prosjektets avhengigheter.

~~~powershell
$mappe = Join-Path $env:TEMP "grunnleanen-$([guid]::NewGuid())"
npm.cmd install --prefix $mappe --ignore-scripts playwright-core
$env:NODE_PATH = Join-Path $mappe "node_modules"
node tester/nettside.cjs
Remove-Item -Recurse -Force $mappe
~~~

Testen åpner alle nitten sider uten nett ved 360, 1251 og 1280 pikslers bredde.
Den ser etter skriptfeil, mislykkede ressurskall og horisontal rulling.
Den prøver også søk, filtrering, oppmøte i statsrådet, mistillit, fratreden,
kontrasignatur med og uten statsministeren,
søsken ved grensene i 1971 og 1990,
samtykke og tap av arverett, sykdom i felt, bytte av regent og personlig ed,
begge loddrekkefølgene ved lik kvotient, tre til fem mandater ved likt stemmetall,
alle fire temalenkene til rettighetssiden,
[domstolskontroll med og uten lovhjemmel](FUNN.md#45-er-lovhjemmel-nok-ved-frihetsberøvelse),
de alternative grunnene til lukking med en upartisk og en partisk domstol,
aviseksempelet med endrede svar, en vedtaksrekke i selvendring og saksnotatet:
varianten, lagring i nettleseren, nedlasting og gjenåpning av saksfilen og
åpning av det eksporterte notatet uten nett.
Den prøver ikke alle skjemafelt.
