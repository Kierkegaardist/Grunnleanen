# Tolkninger av Grunnloven

## Selvendring av § 121

[Enkeltsaken](Grunnloven/Grunnlovsendring.lean) gjelder samme forslag fra
fremsettelse til avgjørelse. Vi forutsetter at spørsmålet om endring er reist.
Hvilke erfaringer som tilsier endring, og om teksten bare endrer enkelte
bestemmelser, prøves ikke særskilt. Prinsipper og ånd vurderes utenfor Lean.
Vi leser «neste valg» som det umiddelbart følgende valget. Forslag på tredje
storting kan avgjøres på første storting i neste periode, men selv enstemmighet
kan ikke oppveie at en hel valgperiode er hoppet over.

Vi regner to tredjedeler av de avgitte stemmene, med oppmøte etter § 73.
To tredjedeler av alle 169 ville i stedet kreve 113 ja også når bare 113
møter. Eksempelet med 76 ja avhenger dermed av valget av nevner.

`Endringssak.modellkrav` gjelder vedtaket. Forslaget må være kunngjort
ved trykken før avgjørelsen. Tidspunktet for trykking oppgis ikke.
`Endringssak.fulgtOpp` krever også at Stortingets president og sekretær
har underskrevet, at bestemmelsen er sendt Kongen til kunngjøring og at
den faktisk er kunngjort ved trykken som gjeldende. Vi skiller dermed
oversendelse fra fullført kunngjøring. Rekkefølgen må bekreftes utenfra.
Vi utleder ingen sanksjonsrett og avgjør ikke virkningen av en manglende
underskrift eller kunngjøring for vedtakets gyldighet.

[Modellen](Grunnloven/Selvendring.lean) varierer bare flertallskravet.
§ 73, medlemstallet, tidskravene og selve tolkningen ligger fast. Alle
tilstedeværende stemmer ja eller nei. Alternativet til minst to tredjedeler
er strengt mer enn halvparten. Stemmelikhet er dermed utilstrekkelig.

- Åpen tolkning lar de eksterne vurderingene av ånd og prinsipper avgjøre
  om senking er forenlig med skranken. I eksempelet er begge svar ja.
- Streng tolkning legger i tillegg til grunn at selve to tredjedelskravet
  hører til de vernede prinsippene. Selv en enstemmig senking avvises.
  Vernet er en forutsetning. Det Lean beviser, er følgene av den.

Hvert forslag prøves etter regelen før voteringen. Vi antar umiddelbar
virkning etter vedtaket og følger bare vedtatte saker. Neste forslag må
fremmes på et senere storting enn forrige vedtak, gjerne i samme valgperiode.
Dette er en avgrensning av forsøket. Vi behandler ikke overlappende saker
eller rekkefølgen innen ett storting. Oppfølgingen i andre ledd inngår ikke
i `tillatt`. Med opprinnelig terskel viser `tilleggTilModellkrav` nøyaktig
hva som kommer i tillegg til enkeltsaken. Etter vedtak på første storting
stanser `senere` et nytt forslag på samme storting også ved åpen tolkning.
Flyttes forslaget til andre storting, er rekkefølgen i orden. Bare streng
tolkning har et eget forbud mot å vedta en lavere terskel.

En ordinær endring lar flertallskravet stå. Innholdet ellers modelleres ikke.
[Demonstrasjonen](nettside/selvendring.html) stopper hvis første sak faller.
En ny sak kan da fortsatt vurderes etter opprinnelig regel utenfor denne rekken.
Eksempelet dokumenterer ikke et smutthull i gjeldende rett.

## Oppmøte ved grunnlovsendringer

[Forsøket med § 73](Grunnloven/Oppmote.lean) varierer bare siste punktum
i § 73 i [den registrerte lovteksten](kilder/LESMEG.md). Vi prøver oppmøtet
ved avgjørelsen. Vi har ingen egne opplysninger om oppmøte ved tidligere
behandling. Mer enn halvparten av 169 gir minst 85 fremmøtte. Det oppfyller
også det ordinære kravet om minst halvparten i § 73.

Som i [forsøket med § 121](#selvendring-av-121) gjelder regelen før vedtaket
for selve endringen. Vi forutsetter samme rekkefølge og umiddelbare virkning.
Nå betegner `nyRegel` oppmøtekravet. Flertallet er hele tiden minst to
tredjedeler av de avgitte stemmene. Alle fremmøtte stemmer ja eller nei.
Tidskrav, kunngjøring av forslaget og vurderingene av prinsipper og ånd
ligger fast. I eksempelet er alle tre eksterne premisser oppfylt.

| Sak under åpen tolkning | Minst til stede | Faktisk til stede | Minst ja |
|---|---:|---:|---:|
| Senking av oppmøtekravet | 113 | 113 | 76 |
| Senere sak med samme oppmøte | 85 | 113 | 76 |
| Senere sak med minste tillatte oppmøte | 85 | 85 | 57 |

Med åpen tolkning tillater vi senking når de vanlige vilkårene er oppfylt.
Med streng tolkning antar vi i tillegg at oppmøtekravet er et vernet
prinsipp. Da avvises selv en enstemmig senking. `strengtForløp` viser at
enhver slik tillatt rekke også oppfyller den strenge modellen fra fase 8.
Begge beholder da de opprinnelige tallkravene. Beviset avgjør ikke om
§ 73 har et slikt vern i gjeldende rett.

## Tre regler og tidligste vedtak

[TreRegler.lean](Grunnloven/TreRegler.lean) kombinerer
[tallkravene](#samspill-mellom-oppmøte-og-flertall) med
[valgkravet](#valgkravet-i-121). Vi antar at begge tallkrav kan senkes,
at ett forslag kan endre flere regler og at nye regler virker straks
etter vedtaket. Hver sak prøves etter reglene før avstemningen.
Kunngjøring ved trykken, samsvar med prinsippene og bevaring av Grunnlovens
ånd må begrunnes utenfor modellen for hver sak i rekken.

I begge eksemplene fremmes første forslag på tredje storting i periode 1.
Det får 76 ja av 113 på første storting i periode 2. Neste forslag fremmes
på andre storting i periode 2 og endrer ingen av de tre reglene.

| Valgkrav | Første vedtak | Tidligste vedtak med 43 ja av 85 |
|---|---|---|
| Kan lempes | Begge tallkrav senkes og valgkravet lempes | Periode 2, tredje storting |
| Fast vern | Bare tallkravene senkes | Periode 3, første storting |

`førsteVedtak` knytter første sak til referansemodellen. `minst43` gjelder
uansett tidspunkt. `sammePeriode` og `tidligst` viser at 43 ja i andre sak
i samme periode krever alle tre endringene i første sak og akkurat denne
rekkefølgen av storting. `medVern` krever minst ett valg mellom vedtakene
ved fast vern. `beggeGrenser` viser at begge tidspunktene kan nås.

`rekke` prøver en endelig liste av forslag i den oppgitte rekkefølgen.
Kravet om et senere storting for neste forslag utelukker parallelle saker.
Etter et vedtak på tredje storting kan derfor neste forslag tidligst
fremmes i neste periode. Det gjelder også når valgkravet er lempet.

`periodegrense` teller vedtak i en vilkårlig valgperiode. Med fast vern
kan det treffes høyst ett vedtak, ellers høyst to. `skarpeGrenser` viser
at eksemplene i tabellen når grensene i periode 2. `heleRekken` viser at
ingen vedtak får færre enn 43 ja, selv om reglene endres flere ganger.
I [grensetesten](tester/TreRegler.lean) gjeninnføres alle tre krav med
43 ja av 85 i tredje sak. I fjerde sak holder igjen 76 av 113, mens 75
er for lite. Bevisene avgjør ikke om §§ 73 og 121 tillater slike endringer.

## Samspill mellom oppmøte og flertall

[Samspill.lean](Grunnloven/Samspill.lean) kombinerer [oppmøtekravet](#oppmøte-ved-grunnlovsendringer)
og [flertallskravet](#selvendring-av-121). Vi antar at ett forslag kan
endre begge reglene. Begge gamle krav gjelder for hele avstemningen.
Det nye regelparet gjelder straks etter vedtaket. Hver regel kan også
settes tilbake til to tredjedeler. Fast vern av en regel utelukker ethvert
vedtak som ville etterlate den på mer enn halvparten som terskel.

| Fast vern | Minste oppmøte som kan nås | Flertall ved laveste terskel | Minst ja |
|---|---:|---|---:|
| Begge regler | 113 | Minst to tredjedeler | 76 |
| Bare oppmøte | 113 | Mer enn halvparten | 57 |
| Bare flertall | 85 | Minst to tredjedeler | 57 |
| Ingen | 85 | Mer enn halvparten | 43 |

Alle fremmøtte stemmer ja eller nei. `heleRekken` gir nedre grense for
ja i alle tillatte vedtaksrekker. I `skarpGrense` får første forslag 76 ja
av 113 og setter begge krav så lavt som vernet tillater. Ved fullt vern
forblir begge uendret. Neste sak når grensen i tabellen. `beggeRekkefølger`
viser separate senkinger uten vern.

Hvert nytt forslag fremmes på et senere storting enn forrige vedtak og
avgjøres i neste valgperiode etter fremsettelsen. Tidsfristene, kunngjøring
av forslaget og vurderingene av prinsipper og ånd gjelder i hver sak.
De tre eksterne premissene er satt til sanne i eksemplene. Verken adgangen
til samlet senking eller valget av vern følger av bevisene. Forsøket
avgjør ikke hva §§ 73 og 121 tillater i gjeldende rett.

## Valgkravet i § 121

[Valgkrav.lean](Grunnloven/Valgkrav.lean) varierer bare «etter neste valg»
i § 121 første ledd i [den registrerte teksten](kilder/LESMEG.md).
Etter en hypotetisk lemping kan Stortinget også avgjøre et forslag på
et senere storting i samme valgperiode. Begge tidspunktene må fortsatt
ligge på første, andre eller tredje storting. Et forslag på tredje storting
må derfor fortsatt vente til neste periode. Ingen periode kan hoppes over.

Vi bruker samme antakelser om umiddelbar virkning og adskilte saker som
ved [selvendring](#selvendring-av-121). Det må gå et stortingsskifte fra
forrige vedtak til neste forslag. Det forklarer hvorfor det bare finnes
én tidsplan for to påfølgende vedtak i samme periode. Modellen sier ikke
hva som skjer med forslag som allerede er fremmet når regelen endres.

Under åpen tolkning forutsetter eksempelet at begge forslag er kunngjort
og forenlige med Grunnlovens ånd og prinsipper. Under streng tolkning
er kravet om et mellomliggende valg i tillegg vernet mot lemping.
`strengtVern` viser ved induksjon at alle vedtak da oppfyller de
opprinnelige modellkravene. Om dette vernet gjelder rettslig, er åpent.

## Vern av flertallskravet

[Regelvern.lean](Grunnloven/Regelvern.lean) skiller mellom to spørsmål.
Kan Stortinget senke flertallskravet mens det er vernet? Vi antar nei.
Kan Stortinget oppheve selve vernet? Vi prøver begge svar. Verken et
eget vedtak om oppheving eller valget mellom fast og opphevbart vern
er utledet av [ordlyden i § 121](kilder/LESMEG.md).

Med fast vern brukes den strenge tolkningen fra
[selvendring](#selvendring-av-121) i hele rekken. Med opphevbart vern
går vi over til åpen tolkning straks etter et gyldig opphevingsvedtak.
Vi modellerer bare én oppheving og ingen gjeninnføring av vernet.
Oppheving endrer ikke i seg selv stemmekravet. Et samlet forslag prøves
som én sak, uten noen mellomliggende regelendring.

| Sak i `treVedtak` | Vern før avstemningen | Minst ja av 113 | Valgperiode for vedtak |
|---|---|---:|---:|
| Oppheve vernet | Ja | 76 | 2 |
| Senke flertallskravet | Nei | 76 | 3 |
| Vedta en ordinær endring | Nei | 57 | 4 |

`opprinneligeKrav` viser at de to første vedtakene i enhver tillatt
rekke oppfyller de opprinnelige modellkravene. Med fast vern gjelder
dette alle vedtak. I begge tilfeller krever `fellesKrav` mer enn
halvparten av stemmene, lovlig oppmøte, mellomliggende valg og de
samme fristene. Hvert forslag må fortsatt være kunngjort og vurdert
som forenlig med Grunnlovens prinsipper og ånd. Eksempelet forutsetter
at disse vurderingene er positive også for opphevingen og senkingen.

## Menneskerettigheter

Modellene bygger på [Grunnloven kapittel E](https://lovdata.no/dokument/NL/lov/1814-05-17/KAPITTEL_5).
Et positivt resultat på [rettighetssiden](nettside/rettigheter.html)
betyr at de valgte vilkårene er oppfylt gitt svarene. Eksemplene inneholder
antatte rettslige vurderinger. Programmet avgjør ikke hva som er nødvendig,
forholdsmessig eller rimelig i en virkelig sak.

### Hva betyr «ukjent»?

Hvis alle vilkårene kreves, avgjør ett nei saken i modellen. Hvis det holder
med ett av flere alternativer, er ett ja nok. Et ukjent svar gir et uavklart
resultat bare når det kan ha betydning for utfallet i disse skjemaene.
Beviset `avgjortBestår` gjelder uttrykk satt sammen med «og», «eller» og
«ikke». Det sier ingenting om kvaliteten på de opprinnelige svarene.

### Avgrensninger etter paragraf

- § 92. Vi leser kildene samlet. En rettighet i bare én av dem er nok til
  å utløse begge plikter. Hvilke traktater som binder Norge og innholdet
  i hver rettighet må vurderes utenfra. I §§ 92, 93 og 96 har vi ikke
  tre svarverdier. Et uavklart premiss må stå åpent i beviset.
- § 93. Fravær av dødsdom utelukker ikke andre krenkelser av retten til
  liv. Vi skiller derfor respekt for liv fra tiltak for å beskytte liv.
  `forekommer` gjelder en handling som rammes av forbudet i den aktuelle
  vurderingen. En privat handling alene avgjør ikke statens ansvar.
  Umenneskelig og nedverdigende omfatter både behandling og straff.
  Fjerde ledd gir ingen egen tiltakskategori for dødsdom i modellen.
- § 94. Ved pågripelse kreves fremstilling snarest mulig. Ellers prøver
  vi om det er adgang til domstolsprøving uten ugrunnet opphold, også
  når adgangen ikke er brukt. Ansvar etter tredje ledd er utenfor skjemaet.
- § 95. Vi forutsetter at retten vurderer å lukke et rettsmøte. Én
  nødvendig grunn kan være nok til å tillate lukking, uten å pålegge den.
  De fire øvrige kravene består. Et ja sier ingenting om myndighetenes
  generelle sikringsplikt etter andre ledd eller administrasjonen i § 91.
- § 96. Vurder dom og skyldbevis på det aktuelle tidspunktet. Ved straff
  må dommen allerede foreligge. Skyld må være bevist etter loven for at
  kravet om å bli ansett som uskyldig skal falle bort i modellen.
  Ved dom om avståelse må bruken eller utbyttet gjelde de samme verdiene
  og knyttes til en straffbar handling. Et unntak gir ingen egen hjemmel.
- § 97 tar den rettslige vurderingen som inndata og knytter et fastslått
  forbud til prøvingen etter § 89. Datoer alene avgjør ikke spørsmålet.
  Se [HR-2025-1203-A, side 10](https://www.domstol.no/globalassets/upload/hret/avgjorelser/2025/juni/hr-2025-1203-a.pdf#page=10)
  om ulike former for tilbakevirkning.
  I `prøvingVedTilbakevirkning` holder vi lovbestemmelsen og den tenkte
  anvendelsen fast. Dersom sak er reist, forutsetter vi at anvendelsen
  er relevant for saken. Vi ser bort fra andre grunnlag for motstrid.
  Bare avklarte svar går til `kanAnvendes`. Motstrid med annen lov har
  ingen betydning for lovbestemmelser i denne testen (se
  `lovPrøvesHerMotGrunnloven`).

  | Forbudt tilbakevirkning? | Prøvingsplikt uten sak | Prøvingsplikt med sak | Tillatt etter § 97 i begge tilfeller? |
  | --- | --- | --- | --- |
  | Ja | Nei | Ja | Nei |
  | Nei | Nei | Ja | Ja |
  | Ukjent | Nei | Ja | Ukjent |

  Siste kolonne uttrykker følgen av den oppgitte vurderingen, ikke en
  rettsavgjørelse eller en generell tillatelse til å anvende loven.
- § 98. Vi leser «usaklig eller uforholdsmessig» slik at hver mangel
  for seg rammer forskjellsbehandlingen. Den som svarer, velger hvem som
  sammenlignes og vurderer om det er en forskjell. Selv om første ledd
  leses som et selvstendig krav om lik lovanvendelse i like saker, kan
  modellen ikke prøve det. Den har ingen opplysninger om to saker.
- §§ 100 og 113. Simulatoren gjelder inngrep i frimodige ytringer etter
  tredje ledd. Brukeren vurderer om de samme særlig tungtveiende hensynene
  gjør grensen forsvarlig målt mot begrunnelsene i andre ledd. Lovkravet
  her kommer fra § 113. Vi tar ikke stilling til «bør» om ansvar i andre ledd.
  De fire ja-svarene i aviseksempelet er antakelser. Beviset viser at
  skjemaet ikke fanger opp forbudet i fjerde ledd, uten å avgjøre om
  antakelsene er rimelige i en virkelig sak.
  For forebyggende tiltak kreves nødvendighet for å beskytte barn og unge
  mot skadelig påvirkning fra levende bilder. For brevsensur prøves bare
  stedsforbudet og hjemmelen. Om også det første forbudet gjelder, står åpent.
  For dokumentinnsyn og adgang til forhandlinger leses personvern og andre
  tungtveiende grunner som alternative grunnlag. En samlet lesning ville
  avvise personvern alene. Begrensningen må i modellen være fastsatt i lov.
  Særvilkårene krever avklarte fakta. Uviss hjemmel kan oppgis separat.
- § 101. Vi leser «herunder» som eksempler og lar «fredelige» gjelde både
  forsamlinger og demonstrasjoner. Kravet overføres ikke til første ledd.
  Hvis et møte ikke er fredelig, gir modellen ingen vurdering av inngrep
  i møtet (`none`). Et inngrep i retten til å melde seg ut av arrangørens
  forening er fortsatt et åpent spørsmål (`some .åpent`). Ingen av svarene
  gir tillatelse til inngrep.
- § 102. Modellen forutsetter at det dreier seg om husransakelse. Den
  trekker ingen grense for «kriminelle tilfeller». Et slikt tilfelle
  fjerner bare sperren i andre punktum. Respekten for hjemmet og eventuell
  lovhjemmel prøves ikke av `husransakelseTillatt`. Andre ledd registreres
  som en plikt for statens myndigheter. Registeret sier ingenting om
  hvilke tiltak som sikrer den personlige integriteten.
- §§ 100 og 102. Vi regner brev som kommunikasjon. For brevsensur utenfor
  anstalt gir `brevvilkår` nei uansett øvrige svar. I anstalt med bekreftet
  hjemmel blir svaret ukjent hvis respekten for kommunikasjonen er uavklart.
  Et nei på dette spørsmålet gir nei også der. Et ja til alle tre krav
  avgjør verken spørsmålet om andre forebyggende tiltak i § 100 eller
  om myndighetene har oppfylt sikringsplikten i § 102.
- § 104. Vi skiller spørsmål som gjelder barnet selv fra handlinger og
  avgjørelser som berører barnet. Det siste kan være aktuelt også ved
  generelle tiltak. Vi knytter både høring og vekting til det første.
  Barnet kan avstå fra å uttale seg (`none`). Har barnet uttrykt en mening,
  vurderes vekten ut fra alder og utvikling utenfor modellen. Uavklart vekt
  (`some .åpent`) påviser ikke brudd. Barnets beste må være et grunnleggende
  hensyn. At hensynet er nevnt, er for lite, og barnets ønske trenger ikke
  avgjøre saken. Menneskeverd og kravene i tredje ledd prøves ikke.
- § 105. Vi leser «bør» som et krav. Full erstatning fastsettes utenfor
  modellen, se [HR-2024-1195-A, avsnitt 27–28](https://www.domstol.no/globalassets/upload/hret/avgjorelser/2024/juni/hr-2024-1195-a.pdf#page=5).
  Vi prøver om minst dette beløpet kan tilskrives statskassen, fordi
  ordlyden angir både beløp og kilde. Hvem som faktisk overfører pengene
  avgjør ikke alene hvem betalingen tilskrives. Fordelingen oppgis utenfra.
  En ren beløpstest ville godtatt 99 fra statskassen og 1 fra andre ved
  et krav på 100. Vår test gir nei. Om andre kan oppfylle forpliktelsen
  på egne vegne, står åpent. Utenfor virkeområdet gir testen `none`.
- § 106. Lovlig opphold avgrenser både fri bevegelse og valg av bosted
  i riket. Utreisevernet gjelder alle. Innreisevernet gjelder norske
  statsborgere. For andre står adgangen åpen som spørsmål.
  `unntakForUtreise` prøver én grunn om gangen. Oppgi om nektelsen er
  nødvendig for effektiv rettsforfølgelse eller for avtjening av verneplikt.
  Bruk `.ingen` bare når begge grunner er utelukket. Ved flere aktuelle
  grunner må hver prøves før man avviser unntaket samlet.
  Et ja kunne leses som tillatelse til å nekte utreise. Vi leser «med mindre»
  som et nødvendig vilkår og lar hjemmel og øvrige krav stå uprøvd.
  Derfor gir `nektUtreiseTillatt` åpent både ved oppfylt unntak og ved
  uavklart nødvendighet for et angitt formål. Uten grunn eller ved manglende
  nødvendighet gir den nei for den prøvde nektelsen.
- § 108. Statens myndigheter skal legge til rette for at det samiske folk
  som urfolk selv kan sikre og utvikle sitt språk, sin kultur og sitt
  samfunnsliv. Vi prøver begge formål på hvert område. En samlet vurdering
  per område kunne skjule at tiltakene bare sikrer det som allerede finnes.
  Samme tiltak kan dekke flere av de seks kombinasjonene. Hvor mye som
  kreves, vurderes utenfra. Vi prøver verken oppnådde resultater eller
  individuelle krav på bestemte tiltak.
- § 109 første ledd. Registeret tar med retten til utdannelse for enhver.
  Et nei for voksne gjelder bare særregelen om grunnleggende opplæring for
  barn. Vi lar det stå åpent hvordan opplæringen skal ivareta evner og behov
  og fremme respekt for demokratiet, rettsstaten og menneskerettighetene.
- § 109 annet ledd. Statens myndigheter skal både sikre adgang til videregående
  opplæring og sikre like muligheter til høyere utdannelse på grunnlag av
  kvalifikasjoner. Begge vurderingene gis utenfra. I opptakseksempelet teller
  bare karakterer og opptaksprøve som kvalifikasjoner. Poenglikhet ved like
  kvalifikasjoner er et krav vi legger inn i `Opptaksregel`. Selv en konstant
  poengsum ville oppfylt kravet. Hvis bare søkere med bostedskode 0 får delta,
  kan to like kvalifiserte søkere ha like poeng og bare én få delta.
  Å gi poeng for bosted i tillegg til karakterer bryter derimot selve
  poengkravet. Ingen av eksemplene avgjør hvilke kriterier eller kvoter
  Grunnloven tillater.
- § 110 første ledd. Statens myndigheter skal legge til rette for at enhver
  arbeidsdyktig kan tjene til livets opphold ved arbeid eller næring.
  Vi prøver én person om gangen. Om tilretteleggingen er tilstrekkelig,
  vurderes utenfra og kan i modellen være oppfylt selv om personen mangler
  en bestemt jobb og ikke kan forsørge seg. Krever man faktisk selvforsørgelse
  for å godta tilretteleggingen, faller moteksempelet bort. Det avgjør ingen
  rett til en bestemt jobb. Bare evnen til selvforsørgelse styrer støtteretten
  etter annet punktum. Andre grunnlag, støttens form og beløp står åpne.
- § 110 annet ledd. Vi leser omtalen av ansattes medbestemmelsesrett på egen
  arbeidsplass som en anerkjennelse av retten. Registeret fører kravet om
  nærmere regler ved lov som en plikt for lovgiver. Leser man dette bare som
  et krav til regelverkets form, følger ingen selvstendig handleplikt av det.
  Registeret avgjør verken direkte håndheving eller ansattes innflytelse i en sak.
- § 112 første ledd. `miljøvilkår` gjelder enhver. Helse, produksjonsevne og
  mangfold vurderes utenfra. `vurder112` prøver bare andre punktum. Vi deler
  én betraktning i langsiktighet, allsidighet og om den ivaretar retten for
  etterslekten. Det siste er et formål med betraktningen. Det holder ikke å
  ha nevnt fremtidige generasjoner. `false` betyr et vurdert avvik, aldri
  manglende opplysninger. Nei gjelder bare delprøven. Tre oppfylte delkrav
  gir åpent. I `helseKanSvikte` vurderes dagens helse uavhengig av fremtidig
  vern. Leser man «også» slik at det siste feltet allerede forutsetter vern
  i dag, faller eksempelet bort. Domstolenes terskel prøves ikke.
- § 112 annet og tredje ledd. Borgerne skal kunne ivareta miljøretten.
  `rettTilKunnskap` prøver emnet, uten å avgjøre hvem som er borger, hvordan
  kunnskapen gis eller om den er tilstrekkelig. `none` betyr at tilknytningen
  til et planlagt eller iverksatt inngrep er uavklart. Vet vi at inngrepet
  er i en av disse fasene, er virkninger omfattet uansett hvilken.
  Naturmiljøets tilstand krever ingen fase. For statens myndigheter skiller
  vi mellom å sette tiltak i verk og at tiltakene gjennomfører grunnsetningene.
  Hvilke tiltak som er tilstrekkelige, står åpent.
- § 113. I `vurder113` klassifiseres aktøren, inngrepet og hvem det retter
  seg mot utenfra. Ved et kjent nei er saken utenfor denne prøven (`none`).
  Uavklart virkeområde må avklares før bruk. Innenfor prøven betyr
  `some ukjent` at lovgrunnlaget er uavklart. Brukeren vurderer om loven
  dekker inngrepet. Skjemaene for §§ 94 og 100 forutsetter at § 113 gjelder.
  Andre delprøver, som forsamlingsfriheten i § 101, må kobles til § 113
  særskilt når de gjelder myndighetsinngrep overfor den enkelte.

## Stortingsvalg

Grunnlaget er [Grunnloven §§ 49–59](https://lovdata.no/dokument/NL/lov/1814-05-17),
[valgloven](https://lovdata.no/dokument/NL/lov/2023-06-16-62) og
[Valgdirektoratets forklaring](https://www.valg.no/om-valg/valgene-i-norge/stortingsvalg/).
Eksemplene er oppdiktet. Samme regelversjon brukes uansett hvilket valgår som angis.

- §§ 49, 51, 55 og 58. I [versjonen fra 03.11.2026](kilder/grunnloven_inventar.json)
  gjelder § 51 hvordan reglene fastsettes. Oppgi for hvert av de to emnene
  om lovgrunnlaget er tilstrekkelig. Samme lov kan dekke begge. Ved et
  konkret valg må brukeren separat vurdere frihet, hemmelighold og om
  valget holdes særskilt for hver kommune. For § 55 må brukeren identifisere
  de aktuelle lovreglene og vurdere om manntallsreglene er fulgt og om
  de øvrige lovbestemte fremgangsmåtene er fulgt. Hold helhetsvurderingen
  av valgets gyldighet utenfor begge svar. Hvis et svar mangler, kan
  den boolske kontrollen ikke uttrykke uvissheten. Se [eksemplet](GJENNOMGANG.md).
- § 50. Vi bruker fødselsår og året valgtinget holdes. Bosted vurderes på
  valgdagen. For utenlandsbosatte oppgis utfallet av lovens vilkår separat.
- § 54. Septemberfristen prøves på den fastsatte ordinære valgdagen.
  Fire år regnes fra forrige ordinære valg. Et omvalg starter ingen ny
  periode i denne prøven. Ved endring vurderes det separat om valgtinget
  avsluttes innen én måned fra valgdagen fastsatt av Kongen i statsråd.
  Brukeren må kontrollere at datoer og oppgitt varighet stemmer overens.
  Vi tolker fristen som en særregel som kan tillate avslutning i oktober.
  En absolutt septembergrense også for unntak ville gi et annet resultat.
- Forlengelse og utsettelse regnes i positive hele dager. Begge organer
  kan forlenge med én dag. Bare Kongen i statsråd har en egen grense på
  sju dager for utsettelse. Henvisningen til samme vilkår i fjerde ledd
  leses som de materielle vilkårene og fristen. Å kreve stortingsvotering
  også her ville forutsette at et storting som ikke kan samles, kan stemme.
  Stortingets egne vedtak krever minst 113 ja uavhengig av oppmøte.
- Vurder særskilt om noe ekstraordinært har skjedd, om en vesentlig del av
  velgerne risikerer å bli hindret eller faktisk ble hindret, og om hele
  tiltaket er nødvendig for å sikre muligheten til å stemme. Bare faktisk
  hindring teller ved omvalg. Vi anvender ikke månedsfristen på omvalg
  fordi femte ledd har egne vilkår uten henvisning til tredje ledd.
- §§ 56–57. For heltallige arealer regnes distriktspoengene i tideler.
  Vi prøver antallet distrikter, samlet antall mandater og minimum fire
  per distrikt. Distriktenes faktiske størrelser beregnes ikke. Ett
  utjevningsmandat i hvert av 19 distrikter gir 150 direktemandater.
- § 59. Lean bruker brøker og JavaScript sammenligner heltall ved
  kryssmultiplikasjon. Etter første mandat brukes 3, 5, 7 og så videre.
  Ved lik kvotient går høyeste stemmetall foran. Når begge er like,
  brukes en oppgitt loddrekkefølge for alle runder. Valgloven supplerer
  Grunnloven her. En virkelig loddtrekning kan gi ulike utfall fra gang
  til gang. Listene har ulike indekser og antas å ha nok kandidater.
- I skjemaet er det fire lister, minst én stemme og 3–30 direktemandater.
  Rammene er valgt for demonstrasjonen. Den separate nasjonale prøven
  gjelder registrering, liste i alle distrikter og minst 4 % av godkjente
  stemmer i hele riket før noen lister holdes utenfor. Lean prøver også
  om partiet har færre direktemandater enn landsberegningen gir. Oppgi
  resultatet av denne beregningen med første delingstall 1,4 etter at
  både stemmer og mandater til ukvalifiserte lister er holdt utenfor.
  Vi forutsetter gyldige, sammenhørende tall og ingen listeforbund.
  Vi beregner ikke selv landsfordelingen eller plasseringen i distriktene.
- §§ 57 og 59 uten kvalifiserte partier. Vi prøver ett utjevningsmandat
  om gangen. En tom plass bryter § 57, og et direktemandat i stedet for
  utjevningsmandatet bryter § 59 første ledd. Landstallet gis utenfra.
  Grunnloven sier ikke hvor mange mandater beregningen i fjerde ledd
  fordeler. Vi forutsetter 169 minus direktemandatene til listene som
  holdes utenfor. Da får de kvalifiserte partiene til sammen 19 flere enn
  de har vunnet direkte. Hvor mange utjevningsmandater hvert parti får,
  avgjøres ikke. Vi har ikke prøvd valgloven i delprøvene i `Valg.lean`. Den kan etter femte ledd
  bestemme distriktene, men ikke fravike første ledd.

### Fullt valgoppgjør med 169 mandater

Punktene over gjelder delprøvene i [Valg.lean](Grunnloven/Valg.lean). Der
de sier at en beregning gis utenfra, gjelder det fortsatt delprøvene.
[Valgoppgjor.lean](Grunnloven/Valgoppgjor.lean) regner i tillegg ut hele
oppgjøret fra distriktstall og stemmer (også med parametrisert sperregrense i
promille), [Valgdata.lean](Grunnloven/Valgdata.lean)
inneholder Valgdirektoratets offisielle, endelige stemmetall for stortingsvalgene
2009, 2013, 2017, 2021 og 2025 ([valgdata_2009_2025.json](kilder/valgdata_2009_2025.json)), og
[landsutforskeren](nettside/valg.html) gjør det samme i nettleseren
(`landsvalgregler.js` og `landsvalg-data.js`). Her prøves også valgloven,
men bare de bestemmelsene som er nevnt nedenfor. De fem øvrige partiscenarioene
i utforskeren og de kalibrerte befolknings-/arealtallene i `VALGDISTRIKTER` er
konstruerte eksempler; de fem offisielle valgene (2009–2025) bruker ekte
stemmetall og offisielle mandattall per distrikt for hvert valgår, uten blanke
stemmer (jf. valgloven § 11-7).

- § 57 og valgloven § 11-3. Grunnloven gir poengvektene og minstekravet,
  men overlater metoden til lov. `fordelDistrikter` fordeler 169 mandater
  på 19 distrikter etter poeng `10 * innbyggere + 18 * km2`, altså
  tideler som i delprøven. Delingstallene er rene oddetall, 1, 3, 5, 7
  og så videre, ikke 1,4. Får et distrikt færre enn fire mandater, settes
  det til fire, og resten fordeles på nytt blant de øvrige. Dette gjentas
  til ingen er under kravet. `fordelDistrikter_krav` beviser 19 distrikter,
  169 mandater og minst fire i hvert.
- § 59 første og andre ledd. Hvert distrikt får `seter - 1`
  direktemandater, fordelt med modifisert Sainte-Laguë: 1,4, 3, 5 og så
  videre. Likhetsregelen er den samme som i delprøven. `direkteForParti`
  gir partiets direktemandater i ett distrikt, og `direkteTotalt150`
  beviser at summen over alle distrikter er 150.
- § 59 tredje og fjerde ledd og valgloven § 11-7 femte ledd.
  `beregnUtjevningskvoter` holder ukvalifiserte lister utenfor og fordeler
  169 minus deres direktemandater på de kvalifiserte med 1,4 som første
  delingstall. Har et kvalifisert parti flere direktemandater enn
  landstallet (`landstall < direkte`), beholder det direktemandatene, holdes
  utenfor og beregningen gjøres på nytt for de øvrige. Dette gjentas til
  ingen gjenstående partier har overskudd. Utjevningsmandatene er
  differansen mellom landstall og direktemandater. `utjevningskvoterSum19`
  beviser at differansene til sammen er 19 når minst ett parti
  kvalifiserer. `beregningStemmerKonstruktiv` viser at forutsetningen
  `Grunnloven.Valg.beregningStemmer` dermed følger av beregningen og ikke
  lenger må tas som premiss utenfra.
- § 59 femte ledd og valgloven § 11-8 andre ledd bokstav b. Grunnloven
  sier bare at loven bestemmer distriktene. Plasseringen er derfor
  valglovens ordning, ikke Grunnlovens. `fordelUtjevning` gir hvert parti
  en vektet restkvotient per distrikt:
  `(stemmer * distriktDirekte) / ((2 * direkte + 1) * distriktStemmer)`.
  Det er partiets stemmer delt på neste delingstall, med 1 og ikke 1,4 som
  første delingstall, og så delt på gjennomsnittlig antall stemmer per
  direktemandat i distriktet. Høyeste kvotient vinner, så lenge partiet
  har kvote igjen og distriktet ikke har fått sitt utjevningsmandat. Ved
  lik kvotient avgjør i rekkefølge: høyeste landsstemmetall, høyeste
  distriktsstemmetall, oppgitt loddrekkefølge og til slutt
  distriktsindeksen. Rekkefølgen etter kvotienten er vårt valg for å få et
  deterministisk resultat. Loven sier loddtrekning. `totalt169Mandater`
  beviser at hvert distrikt får nøyaktig ett utjevningsmandat, og at alle
  169 plasser er fylt.
- Funn 145. `komplettValgoppgjørMulig` viser at hele oppgjøret kan
  gjennomføres med lovlige mandater når minst ett parti kvalifiserer.
  `ingenKvalifisererHeleValget` viser at hvert fullstendige oppgjør bryter
  en regel når ingen kvalifiserer. Se [MOTSTRID.md](MOTSTRID.md).
- Som i delprøven forutsetter vi gyldige tall, ingen listeforbund og nok
  kandidater på listene. Valglovens regler om kandidatkåring, frafall og
  vararepresentanter står utenfor.

## Stortinget og domstolene

- §§ 54 og 64. Vi forutsetter et faktisk vedtak og en opprinnelig valgt
  representant som berøres. Adgang til å vedta omvalg utløser ikke alene
  overgangsregelen. Etter endelig godkjenning legger vi det nye resultatet
  til grunn, uten å beregne det eller prøve andre grunner til fratreden.
  Fravær av omgjøringsforbud etter sjette ledd gir ingen egen hjemmel.
- §§ 62 og 63. I spørsmål 150 står kandidaten på en godkjent liste når
  fristen for melding er ute. Vi prøver to lesninger av når forbudet mot
  å stille til valg gjelder, og om loven kan la et navn strykes. Fristen
  og formen for meldingen gis utenfra. Vi prøver ikke annen lov om hvem
  som kan være dommer og representant samtidig.
- § 64. Klagen gjelder Stortingets avgjørelse om fullmaktenes lovlighet
  ved samme valg som klageren stilte liste ved. `none` betyr at denne
  klageveien ikke er påvist. Andre klagemuligheter holdes åpne.
- §§ 64, 72, 88 og 95. I spørsmål 152 forutsetter vi at en
  høyesterettsdommer med plass i riksvalgstyret, også som varamedlem, er
  inhabil i en klage etter § 64 andre ledd. Hvor mange habile dommere
  loven krever, gis utenfra. Fem er bare et eksempel. Vi prøver ikke om
  riksvalgstyret faktisk har behandlet saken.
- § 65. Vi prøver én ferie og reisen hjem og tilbake. Grensen på 14 dager
  gjelder feriens lengde. En vararepresentant må være innkalt.
- § 66. Vern mot personlig heftelse og vern for meninger prøves hver for
  seg. Vi knytter «der» til Stortingets forsamlinger. En videre lesning
  som også omfatter andre ytringer på Stortinget, ville endre hvilke
  ytringer som får vern. Manglende vern gir ingen hjemmel for inngrep.
- §§ 67–69. Én person har samme identifikator i begge lister. Vi prøver
  sammensetningen ved konstituering, uten midlertidig oppmøte for vara.
  Valg av annen by gjelder en by i riket valgt på grunn av omstendighetene.
  Kunngjøringsplikten prøves separat fra kongens adgang til sammenkalling.
- § 71. Fire år regnes fra felles periodestart. Vi leser §§ 54 og 64
  som særregler for den enkelte innenfor perioden. En ny fireårsperiode
  fra omvalget ville forskyve slutten i forhold til ordinær valgrytme.
  Vi lar det stå åpent hva som skjer hvis godkjenningen fortsatt mangler
  ved periodeskiftet. Da sier prøven bare at den avgrensede perioden er ute.
- §§ 54, 68 og 71 ved utsatt valgting. Vi regner i dager fra første hverdag
  i oktober i valgåret og prøver også at hver representant sitter fire hele
  år. Tiltredelsen kan ikke komme før valgtinget er avsluttet. Godkjenning
  av fullmakter og opptelling legges ikke inn, så oppholdet kan bli lengre.
  Flere enn 169 medlemmer samtidig regner vi som brudd på § 57.
- § 72. Vi teller lederen blant tre dommere og forutsetter ulike personer.
  «To andre» leses som nøyaktig to fordi teksten også skiller mellom to
  grupper med egne felles vara. En minstekravslesning ville tillate en
  fjerde dommer. Gruppene sier hvem varaene erstatter. Vi utleder ikke
  noe krav til varaenes egen dommerstatus av første ledd. Eventuelle krav
  i annen lovgivning må undersøkes separat.
- § 72. Ved oppnevning prøver vi alle oppgitte verv, ved fratreden ett
  kandidatur om gangen. Vi skiller egen anmodning fra personlige grunner.
  Sjuende ledd nevner bare anmodningen i flertallsunntaket. Derfor bruker
  vi vanlig flertall også når et annet grunnlag bærer saken og vedkommende
  selv ber om å gå. En snevrere lesning krever også personlige grunner.
- §§ 72–73. Vi leser «av stemmene» som avgitte ja- og nei-stemmer. Vi
  tillater færre stemmer enn fremmøtte for å synliggjøre valget av nevner.
  Dette avgjør ikke om noen kan avstå. Vanlig flertall krever mer enn
  halvparten. Vi modellerer ikke presidentens utslagsstemme. Oppmøte
  måles mot 169 medlemmer. Løsning fra verv er en ordinær sak.
- § 74. Vi skiller adgangen etter åpning fra deltakelse i deliberasjon.
  Kongens nærvær stanser deliberasjon selv når dørene er åpne. Vi prøver
  ikke hva som regnes som deliberasjon.
- § 75. Året etter vedtaksåret er siste mulige kalenderår for vedtaket
  isolert. En uttrykkelig fornyelse av et nytt storting behandles som et
  eget vedtak. Vi avgjør ikke hva som utgjør et nytt storting. For bokstav h
  gjelder embetsunntaket bare prinser og prinsesser. Vi forutsetter at
  innkallingen gjelder en statssak og lar eventuell nærmere tilknytning
  til embetet stå åpen.
  I spørsmål 103–105 gjelder kravet en statsråd utenfor kongefamilien.
  Vi skiller mellom fullmakt, faktisk krav og bindende virkning. Vi
  antar at hun kan møte for Stortinget før drøftelsen og deretter gå.
  Vi prøver både med og uten samtykke til deltakelse i selve kravet.
  Møtetidene er gitt utenfra. Vi krever fysisk oppmøte på ulike steder,
  uten fjernmøte eller stedfortreder for personen. Utsettelse betyr at
  ett møte faktisk er flyttet langt nok. Vi gir ingen av organene
  automatisk forrang og avgjør ikke hva som er lovlig forfall etter § 27.
  Ved prøving av § 29 andre ledd teller vi nye fremmøtte på ledige
  plasser bare for tallkravet. Ved blandet fravær og høyst halvparten
  til stede lar vi plikten til å konstituere stå åpen.
  For bokstav f leser vi «statsrådets protokoller» som en egen gruppe
  ved siden av «alle offentlige innberetninger og papirer». Vi prøver
  både å ta med og å utelate den egne protokollen etter § 30. Vi skiller
  mellom adgangen til å kreve den, et faktisk krav og om et slikt krav
  innenfor fullmakten binder mottakeren. Vi antar at hemmeligholdet
  fortsatt gjelder overfor allmennheten og varierer om det også gjelder
  overfor Stortinget. Vi prøver hele protokollen på svartidspunktet,
  uten sladding, utsettelse, omgjøring eller særskilt forrangsregel.
- §§ 61–62. Vi prøver én stilling om gangen.
- § 82. Første punktum gjelder regjeringens opplysninger til Stortinget
  i saker regjeringen selv legger frem. Andre punktum gjelder det enkelte
  statsrådsmedlem også i andre saker og overfor stortingsorganer.
  En fortielse kan også gjøre en opplysning villedende. Prøv da begge
  forhold separat. Vi avgjør ikke hvilke utvalg som er stortingsorganer.
- § 83. Partene er gitt. Et nei sier bare at emnet faller utenfor den
  modellerte adgangen til å innhente betenkning fra Høyesterett.
- § 84. Vi bruker ordinært oppmøte og samme stemmeregning som i § 72.
  Et vedtak kan gjelde lukking, unntak fra trykt kunngjøring eller begge.
  Prøv hvert avvik med tallene fra vedtaket som gjelder det. Vi utleder
  ikke at lukking automatisk fritar fra kunngjøring. Om ett vedtak alltid
  omfatter begge, er åpent. Faktisk adgang etter § 74 prøves separat.
- §§ 30, 75 bokstav f, 74, 82 og 84. Fortrolig mottak er avsluttet før
  drøftelsen. Vi varierer to selvstendige premisser, om Stortinget må
  drøfte saken nå og om det er bundet av hemmeligholdet. Åpne dører og
  full kunngjøring røper hver for seg innholdet. Vi ser bort fra sladding,
  ny avstemning og andre lekkasjer. Ved utsettelse er det ingen drøftelse
  av innholdet å kunngjøre nå. Etter åpningen prøver vi samtykke til
  statsrådens deltakelse uavhengig av vedtaket om lukking.
  I en egen variant mangler Stortinget én nødvendig tilleggsopplysning.
  Vi prøver én fast, riktig svartekst uten mulighet for omformulering.
  Fortrolig levering forutsetter en tillatt og tilgjengelig kanal til
  Stortinget. Taushet innebærer ingen annen uttalelse. Vi utleder ingen
  plikt til muntlig svar eller offentliggjøring av selve svaret.
- §§ 84 og 100. I spørsmål 155 prøver vi bare lukkede dører mot retten til
  å følge forhandlingene i § 100 femte ledd, ikke unntak fra trykt
  kunngjøring. Om en lov begrenser retten for akkurat disse forhandlingene,
  og om den oppfyller vilkårene om personvern eller andre tungtveiende
  grunner, oppgis utenfra. Vi avgjør ikke om Stortingets forretningsorden
  eller andre regler kan regnes som lov.
- § 85. Vi leser «og» kumulativt og knytter hensikten til befalingen.
  Hvis frihet og sikkerhet i stedet beskriver ett samlet vern, kan et
  angrep på friheten alene være tilstrekkelig. Vi krever verken oppnådd
  virkning eller en særskilt opplysning om den lydiges eget formål.
- § 86. «Rettsstridig» omfatter også straffbare forhold. Pliktbruddet
  og rettsstriden må gjelde samme forhold. Vi prøver ikke skyld eller
  hvordan påstanden bevises. Fristen gjelder adgangen til å reise tiltale.
- § 86. Vi forutsetter én fast utnevnt justitiarius og tilstrekkelig
  mange andre faste dommere. Listen over de fem fra Høyesterett tar med
  justitiarius først, deretter de øvrige etter embetsalder. Ved likhet
  brukes rekkefølgen i inndata som teknisk forenkling. Vi forutsetter
  ulike personer. En ren rangering av alle fem etter embetsalder kan
  utelate justitiarius og passer dårlig med kravet om forsetet.
  For valgte krever vi at de har tatt sete. For høyesterettsdommere
  bruker vi medlemskap i Riksretten, siden andre punktum i fjerde ledd
  ikke gjentar setekravet. Vi avgrenser begge prøver til pågående sak.
- § 88. Siste instans sier ikke hvilke saker som slipper inn. Vi bruker
  det uttrykkelige ankeforbudet i tredje ledd for dommer fra Høyesterett.
  For dommer fra lavere instanser betyr `none` at spørsmålet står åpent.
  `kravTilHøyesterettsutnevnelse` forutsetter at § 90 også gjelder her.
  Den prøver alder, utnevnelse ved Kongen og forutgående innstilling fra
  et uavhengig råd. Om Kongen kan fravike innstillingen, står åpent.
- § 89. Modellen skiller mellom prøvingsplikten i en konkret sak
  og resultatet av prøvingen. Om det faktisk foreligger motstrid, må
  vurderes separat.
- § 90. Begge vern forutsetter at personen er dommer i bestemmelsens
  forstand. Vi legger ikke inn et krav om fast utnevnelse fra § 86.
  Om eksempelvis en midlertidig dommer omfattes, må begrunnes særskilt.
  Taushet alene avgjør ikke om en forflytning er mot dommerens vilje.
  Ved ukjent vilje må prøven vente. Et nei til forbud ved fylte 70 år
  avgjør ikke hva andre regler tillater.
- § 91. Vi prøver sikringen for hver type i § 87. Ordlyden i § 91
  gjentar ikke avgrensningen til alminnelige domstoler. En videre
  lesning kan kreve flere vurderinger enn modellen kan uttrykke.

## Statsform og øvrige bestemmelser

I [Riket.lean](Grunnloven/Riket.lean) er §§ 1–5, 11, 32, 34–35 og
114–120 a avgrenset til utvalgte kjennetegn, plikter og grenser. Et
formål eller en institusjonell identitet er en definisjon. Den viser ikke
at formålet er nådd i praksis.

### Rikets kjennetegn og Grunnlovens formål

I § 1 leser vi «innskrenket» som en begrensning av kongemakten.
`arveligMonarki` gjelder regjeringsformen. Feltet avgjør ikke hvem som
arver tronen. Modellen forutsetter heller ingen slutning fra et fritt
rike til et selvstendig rike. Hvert kjennetegn må begrunnes særskilt.

I § 2 skiller vi verdigrunnlaget i første punktum fra oppgaven i andre
punktum. Vi leser «skal sikre» som et formål. En påstand om at Grunnloven
faktisk sikrer rettsstaten, krever en egen begrunnelse. Selv om demokratiet
og menneskerettighetene er sikret, gir `sisteFormålAvgjør` da nøyaktig
samme spørsmål tilbake for rettsstaten. Eksempelet med ett utelatt formål
viser at to positive vurderinger kan forenes med et negativt svar på det
tredje i modellen. Manglende kunnskap er ikke et negativt svar.
Ingen av vurderingene utledes fra andre paragrafer.

### Monarken og rådet

I § 3 står `arv`, `valgEtterForslag` og `nyKongestamme` for erverv etter
henholdsvis §§ 6, 7 og 48. Vi forutsetter at dronningen selv har ervervet
kronen og har den utøvende makt. En tittel alene er ikke et ervervsgrunnlag.
Hver regel i sammenligningen angir én rettighet eller én plikt. En tom
regelliste ville gi likhet uten å prøve noe. Fullstendigheten må derfor
begrunnes utenfor modellen.

«Alle» kan leses som et minstekrav fra kongen til dronningen. Vi bruker
likhet i begge retninger for reglene som gjelder monarkens stilling.
Det er strengere dersom dronningen har en særrett innenfor dette utvalget.
Selv minstekravet svikter i `sammeUtelatelse`. Dronningen mangler den
eneste retten i eksempelet uansett hvordan hun fikk kronen.

Vi regner § 4 som en slik plikt også for en regjerende dronning. At
plikten gjelder, sier ikke at den er oppfylt. Vi leser «alltid» som hele
tiden personen innehar kronen, også ved midlertidig fravær. Vi prøver
ikke hele livsløpet eller pliktene til en midlertidig regent. Hvert
naturlig tall betegner et tidspunkt i den valgte inndelingen. Bare
tidspunkter som er med, kan avsløre avvik. Hvis ingen er angitt som
regjeringstid, er kravet trivielt oppfylt.

For arvingen i spørsmål 148 prøver vi fire veier når kronen går over.
Et tap etter § 36 regner vi som brudd på forbudet der, selv om tapet er
virkningen bestemmelsen selv angir. «Med mindre» i § 11 leser vi som en
adgang til å velge tap av kronen, ikke som et brudd. Om arvingen har troen,
oppgis utenfra. Hvordan en bekjennelse konstateres, og hva traktater om
religionsfrihet krever etter § 92, ligger utenfor modellen.

For tronarvingen i spørsmål 151 prøver vi to lesninger av «sete» i § 12
tredje ledd og om § 35 går foran forbudet. Slektskapet oppgis utenfra.
Vi prøver bare sete samtidig med kongen og ser bort fra regentskap. Som
ellers likestiller vi ikke sete med fysisk oppmøte.

I § 5 prøves én sak om utøvelse av kongemakten om gangen. Vi skiller
«lastes» fra «anklages» uten å avgjøre hvor uttrykkene overlapper.
At ingen faktisk har fremsatt en anklage, viser ikke at den er utelukket
rettslig. Rådets ansvar må vurderes for samme sak. Vi utleder det verken
av monarkens vern eller av en kontrasignatur etter § 31. Om vernet også
omfatter private handlinger, står åpent.

I § 11 prøver vi bosted og ett sammenhengende utenlandsopphold hver for
seg. Seks måneder går uten samtykke. Først når oppholdet varer lenger,
har den syvende måneden begynt. Vi summerer ikke flere reiser. Hva som
avbryter et opphold, og hvor Kongen bor, må avgjøres utenfor modellen.
Stortingets samtykke til opphold oppgis direkte. Det fritar ikke fra
bostedskravet. Ved mottak av en annen krone eller regjering prøver vi
to tredjedeler av avgitte stemmer i en egen avstemning. Vi forutsetter
vedtaksførhet og prøver ikke når samtykkene må foreligge.

Gjelder tapet i første ledd bare for langt opphold uten samtykke, eller
også brudd på bostedskravet? Den første lesningen knytter følgen til
nærmeste forbud, den andre til begge krav i samme punktum. `uliktTap`
viser at valget bare gjør utslag når Kongen bor utenfor riket og
oppholdskravet er oppfylt. Begge lesninger gir da brudd på `kongekrav`.
Vi utleder ikke tap av brudd på andre ledd alene. «For sin person» gjør
at vi ikke fører tapet videre til `tapILinjen` i § 36. Hvem som avgjør
tapet, når det inntrer og hvem som overtar, står åpent.

### Embeter og myndighetsoverføring

I § 114 prøver vi bare om paragrafen sperrer for utnevnelse. For et
ordinært statsembete krever vi norsk statsborgerskap og taleferdighet
uansett kjønn. I tillegg må minst ett av alternativene a–d holde.
Ved fødsel i riket legger vi til grunn at begge foreldrene var norske
statsborgere ved fødselen. Bare ved fødsel i utlandet krever vi også at
ingen av dem da hadde annet statsborgerskap. Bokstav d gjelder særskilt
naturalisasjon ved Stortinget, ikke ethvert erverv av statsborgerskap.

Vi leser «heretter» i bokstav c som en tidsangivelse i lovteksten.
Vi teller minst ti fullførte år i riket ved utnevnelsen, i tråd med
[NOU 2023: 21 punkt 9.7](https://www.regjeringen.no/no/dokumenter/nou-2023-21/id2985314/?ch=4).
Et løfte om fremtidig opphold teller ikke. Om to perioder på seks og
fire år kan summeres eller om oppholdet må være sammenhengende, står
åpent. Den som oppgir antall tellende år, må avklare dette først.

Vi leser «andre» i annet ledd som et unntak fra hele første ledd.
En snevrere lesning som bare fritar fra a–d, ville fortsatt kreve norsk
statsborgerskap og språk av en lege. Stillingskategoriene følger teksten.
Om en konkret stilling omfattes eller i dag er et embete, avgjøres utenfor
modellen. Et positivt svar gir ingen rett til stillingen.

I § 115 forutsetter vi en internasjonal sammenslutning. Rent folkerettslig
virkning for Norge er uttrykkelig unntatt i annet ledd. Uten beføyelser
som Grunnloven ellers legger til statens myndigheter, har vi heller ingen
overføring å prøve etter første ledd. Begge gir `utenfor`, også ved lave
stemmetall. Dette avgjør ikke om annet samtykke kreves. Vi prøver ikke
grensen for lite inngripende overføringer etter § 26.

`formål` betyr at minst ett av de to formålene er oppfylt, enten å sikre
internasjonal fred og sikkerhet eller å fremme internasjonal rettsorden
og samarbeid. `tilsluttet` omfatter også at Norge slutter seg til nå.
Om området er saklig begrenset, vurderes eksternt. Innenfor prøven gir
myndighet til å endre Grunnloven alltid `manglerVilkår`.

Vi leser «bør» som et krav om minst to tredjedelers oppmøte, slik også
[Dokument 18 (2023–2024)](https://www.stortinget.no/globalassets/pdf/dokumentserien/2023-2024/dok18-202324.pdf#page=40)
beskriver § 115. Med bare ordinært oppmøte etter § 73 ville 64 ja av 85
vært nok til tre fjerdedeler. Da faller både nedre grense på 85 ja og
slutningen til tallkravene ved grunnlovsendring bort.

Alle fremmøtte antas å stemme ja eller nei som i modellen for § 121.
Med 113 til stede kreves 85 ja. Hvis bare 112 stemte og vi talte avgitte
stemmer, ville 84 ja holde. Dette er et regneeksempel utenfor forutsetningen.
`strengereEnnGrunnlovsendring` sammenligner bare tall ved samme oppmøte
og samme antall ja. Det sier ingenting om blant annet frister og valg.

### Stiftelser, odel og eiendomsformer

I § 116 leser vi «disse» som en henvisning til den enkelte eierstiftelsen.
Hvis A eier eiendommen og bruken bare gagner B, svikter kravet selv om
begge er milde stiftelser. En kollektiv lesning der gagn for en hvilken
som helst mild stiftelse er nok, ville gitt motsatt svar. Vi velger den
første lesningen fordi eiendommen er knyttet til en bestemt eier.
Vi prøver hver bruk for seg. «Bare» krever at hver bruk gagner eieren,
men utelukker ikke at andre også har nytte av den. Uten bruk følger
ingen handleplikt av modellen. Hva som er en mild stiftelse, og om en
indirekte fordel teller som gagn, må vurderes utenfor modellen.

I § 117 første punktum leser vi de to navngitte rettene som vernet hver
for seg. Et rent felles vern ville tillatt at én av dem forsvant så lenge
den andre besto. Hvor langt en innskrenkning kan gå før den innebærer
opphevelse, står åpent. Annet punktum gir det første eller annet følgende
storting i oppgave å fastsette nærmere betingelser til støtte for staten
og til gagn for landallmuen. Vi prøver verken oppfyllelse av dette
tidsbundne oppdraget eller betydningen for senere lovendringer.

I § 118 knytter vi «for ettertiden» til opprettelsen. Et eldre stamhus
rammes ikke av denne prøven bare fordi det består etter at forbudet
begynte å gjelde. Ren videreføring sier heller ingenting om lovligheten
av den opprinnelige opprettelsen. Den som bruker modellen, må plassere
opprettelsen i tid og avgjøre om en omdanning reelt oppretter noe nytt.
I så fall kan en omdanning av et eldre stamhus rammes.

### Forsvarsplikt, flagg og sentralbank

I § 119 første ledd skiller vi mellom den alminnelige plikten til å
verne fedrelandet og kravet om lik behandling. Vi prøver bare det siste.
«Ellers like vilkår» er vår avgrensning. Vi holder for eksempel alder
fast og varierer fødsel og formue i en tenkt regel for borgere. Formue
angis i hele, ikke-negative enheter. Hvilke andre forhold som kan ha
betydning, må begrunnes særskilt. Hvis gruppen allerede er avgrenset
etter formue, kan prøven skjule forskjellsbehandling.

Med én pliktig i en gruppe følger plikt for alle i samme gruppe av
`likPlikt`. Uten dette premisset består også en regel som fritar alle.
En lesning som krever en positiv hovedregel med lovbestemte unntak,
trenger derfor en egen prøve av hvem hovedregelen omfatter. Vi avgjør
heller ikke om plikten varer like lenge for alle eller om anvendelsen
og begrensningene er bestemt ved lov etter annet ledd.

I § 120 krever vi lovsform for både form og farger. De to svarene kan
bygge på samme lov. Hvor detaljert loven må være, står åpent.

I § 120 a gjengir `sentralbank` ordlydens valg av Norges Bank direkte.
At uttrykket har én verdi, følger av måten vi har skrevet definisjonen
på. Det gir ikke et selvstendig bevis for at ingen annen bank kan utføre
sentralbankoppgaver. Oppgaver og uavhengighet er utenfor modellen.

## Arv og regentskap

Modellen følger [Grunnloven på bokmål](https://lovdata.no/dokument/NL/lov/1814-05-17)
med [endringen av § 41 den 3. november 2026](https://www.stortinget.no/no/Saker-og-publikasjoner/Publikasjoner/Referater/Stortinget/2026-2027/refs-202627-11-03/).
Myndighetsalderen i § 8 er satt til 18 år etter [loven om Kongens myndighetsalder](https://lovdata.no/dokument/NL/lov/1921-05-13-2).

- § 6. Vi skiller mellom rett til å arve og plass i rekken. Forelderens
  status som monark eller arveberettiget, lovlig ekteskap ved fødsel og
  slektskapet til siste monark er inndata. For en ufødt forutsetter vi
  et fødselsår og at vilkårene ved fødsel blir oppfylt. `rettFørPlass`
  viser hvorfor vi ikke kan telle arvinger etter § 7 bare ved å telle
  tildelte plasser. `plassVedFødsel` gir det oppgitte fødselsnummeret
  straks barnet er født og har rett. Den beregner ingen samlet rang.
  Melding og protokollføring etter fjerde ledd er egne plikter utenfor
  modellen. De er ikke vilkår for arverett.
- For fødte før 1971 bruker vi bare kravet til mannlig arving i mannslinjen
  fra [den historiske ordningen](https://snl.no/arvef%C3%B8lgen_til_den_norske_tronen).
  Søskenpanelet forutsetter at øvrige vilkår er oppfylt. Vi tolker
  mannsfortrinnet som avgrenset til søsken som begge er født før 1990.
  En annen lesning ville la en kvinne født før 1990 vike også for en
  bror født i 1990. Vi lar ikke en fødsel fra og med grenseåret utløse
  det eldre fortrinnet. Da går søsteren fra 1989 og hele hennes gren
  foran broren fra 1990. Se [eksemplene](tester/Arv.lean). Se også
  [Kongehusets omtale](https://www.kongehuset.no/monarkiet/arverekken).
- Hver generasjon får en gruppe og et unikt fødselsnummer innen søskenflokken.
  Ved første forskjell går hele den prioriterte grenen foran den andre.
  En forelder kommer før egne barn. Bevisene om første linje forutsetter
  at utvalget er avgrenset til arveberettigede og at plassene er riktig kodet.
- § 7. Listen må dekke alle mulige arvinger. En tom liste betyr at ingen
  finnes. Ukjente rettigheter må avklares før bruk. En ufødt med rett
  teller selv om ingen har fått plass. Vi leser «kongens forslag ikke
  bifalles» som et avgjort forslag uten bifall. En videre lesning kunne
  omfatte et fremsatt forslag som blir liggende. Vi krever avslag fordi
  ordlyden viser til et forslag og ikke angir noen frist for behandling.
  Uten forslag utleder vi ingen valgrett etter § 7. Se også § 48.
- § 8. Kongens erklæring skal være offentlig. Det kreves ingen bestemt
  mottaker i modellen. En privat erklæring teller ikke. Vi forutsetter
  at plikten består ved forsinkelse. Fylte år og et svar om erklæringen
  viser ikke om den kom straks. For en som allerede er myndig ved
  tronskiftet, tar vi ikke stilling til en egen frist.
- § 9. Vi skiller mellom å nå aldersgrensen og å tiltre regjeringen.
  Erklæringen i § 8 er ikke et tilleggsvilkår for eden. Vi bruker
  situasjonen ved tiltredelsen, også når en mindreårig konge senere
  overtar styret som myndig. Er Stortinget samlet, avlegges eden der.
  Ellers skal kongen gjenta eden høytidelig på første storting etter
  at den er nedlagt skriftlig i statsrådet. `ingen` betyr at ingen ny
  plikt oppstår nå. En tidligere plikt til gjentakelse kan stå igjen.
- § 34. Vi prøver hvem som fastsetter bestemmelser om titler for
  arveberettigede. Vi utleder verken arverett fra en tittel eller krav på
  en bestemt tittel fra arverett. Utenfor personkretsen stiller
  `tittelkrav` ingen krav. Det gir ingen tillatelse etter § 23.
- § 35. Tronarvingen får rett til å ta sete fra fylte 18 år. Vi utleder
  ingen møteplikt og teller ikke dette setet som et medlem ved oppmøte
  etter § 27. § 30 andre ledd omfatter etter ordlyden enhver med sete.
  Det taler for at også tronarvingen må gi råd når vedkommende tar sete.
  Vi lar det stå åpent om særstillingen begrenser denne plikten.
  Å si sin mening er noe annet enn å stemme. Tredje ledd gjelder medlemmer.
  Vi bruker ikke manglende protest som grunnlag for ansvar i arvingrollen.
- § 36. Vi forutsetter at prinsen eller prinsessen er arveberettiget når
  handlingen skjer. Ekteskap uten Kongens tillatelse er alene nok til tap.
  Ved mottak av en annen krone eller regjering kreves både Kongens samtykke
  og minst to tredjedeler av avgitte stemmer i en ellers gyldig votering.
  Vi leser «dette» som hele første ledd, ikke bare den siste handlingen.
  Tapet rammer personen og alle etterkommere, også i senere generasjoner.
  Listen i `tapILinjen` må inneholde egne og direkte forfedres brudd.
  Et søskens brudd hører ikke hjemme der. En forelder kan beholde retten
  selv om et barn mister sin. Skjemaet prøver bare handlingene til én person.
  Søskenrekkefølge og regentskap beregnes uavhengig av dette svaret.
- § 37. Vi forutsetter en personlig sak mot en kongelig prins eller
  prinsesse. Ordlyden krever ikke uttrykkelig arverett slik § 36 gjør.
  Kongens utpeking må gjelde den aktuelle personen og saken. Vi tar ikke
  stilling til hvilke saker som omfattes av «for sine personer».
- § 48. Plikt til nyvalg ved utdødd kongestamme uten utpekt etterfølger
  behandles separat fra § 7. Vi leser «i mellomtiden» som tiden frem til
  Stortinget har valgt. En lesning som lar statsrådet styre til den valgte
  faktisk tiltrer, ville gitt et annet svar ved utsatt tiltredelse.
  Vi låner utøveren fra § 40. Å kreve en mindreårig konge eller å avslutte
  ved en ordning for mindreårighet ville forutsette en annen situasjon.
  Når grunnlaget faller bort, sier `none` bare at § 48 ikke gir svar.
- §§ 39 og 46. Alderen ved dødsfallet avgjør om innkallingsplikten
  oppstår. Vi regner fire hele uker fra dødsfallet fordi det utløser
  straksplikten. § 46 angir ikke uttrykkelig starttidspunktet. Å regne
  fra et senere konstatert brudd ville kreve en egen grense for «straks».
  Vi forutsetter at innkalling trengs. Vi avgjør ikke hva som skjer hvis
  Stortinget allerede er samlet eller tronfølgeren blir myndig i mellomtiden.
  En sen innkalling bryter straksplikten. «Ubetinget» kan tale for å legge
  selve bruddet til grunn også da. Vi leser «denne sammenkalling» som én
  oppgave og spør om den fortsatt gjenstår. En gyldig innkalling er nok
  selv om møtet ennå ikke har funnet sted. Vi rekonstruerer ikke om
  Høyesterett allerede skulle ha grepet inn før en sen innkalling.
- §§ 40 og 43. Vi spør om Stortinget har trådt sammen og har anordnet
  regjeringen. Et senere møteopphold nullstiller ikke disse hendelsene.
  Vi prøver valgorganet separat fordi § 43 ikke sier at valget alene
  fullfører ordningen. Begge kan skje i samme vedtak. Hvis begge hendelser
  er oppgitt uten at Stortinget har valgt formyndere, lar vi styret stå
  åpent. Ved myndighet forutsettes det at kongen kan styre selv.
  § 48 låner statsrådets mellomstyre frem til nyvalget. Henvisningen gir
  i seg selv verken en mindreårig tronfølger eller plikt etter § 39.
- § 45. Vi prøver om «så snart» ble overholdt for hver mottaker. Sen
  levering kan oppfylle en gjenstående oppgave uten å rette fristbruddet.
  Vi fastsetter ingen frist i antall dager. Før opphøret betyr ja bare
  at det ennå ikke foreligger brudd.
- § 47. Vi leser «bør» som en anbefaling. En sterkere pliktlesning
  ville endre virkningen av passivitet, men ikke hvem regelen gjelder.
  Bare en skriftlig bestemmelse om oppdragelsen teller. Om en uklar
  tekst er tilstrekkelig, må avgjøres før svaret gis. Et nei fra modellen
  innebærer ikke et forbud mot at Stortinget griper inn.
- § 41 forutsetter her en myndig konge. Feltunntaket står i fraværsleddet.
  Er Kongen i felt utenlands og for syk til å styre, utløser sykdommen
  likevel behov for en stedfortreder. Hva som regnes som felt eller
  tilstrekkelig sykdom, må vurderes utenfra.
- «Nærmest» viser til første plass i arverekken før vi prøver alder og
  hindringer. Å hoppe over en 17-åring til fordel for et voksent søsken
  ville gjøre alderskravet i første punktum overflødig. Vi bruker derfor
  den oppgitte rekkefølgen og prøver bare den førstes barn på andre plass.
  Selv om andre punktum bare nevner plass og alder som uttrykkelige vilkår
  for barnet, krever vi også at barnet kan utføre oppgaven. Ellers ville
  selv et forhindret barn på 18 år få oppgaven. Ved dobbelt forfall velger
  vi statsrådet etter siste punktum. Ingen kontroll av slektsdata eller
  kobling til beregningene etter §§ 6 og 36 er gjort.
- § 44 gjelder her begge arverollene etter § 41 under forutsetning av at
  utøveren er prins eller prinsesse. Tittelen prøves ikke. Eden følger
  personen gjennom skifte av rolle. En forelders ed fritar ikke barnet.
  «Holdes ikke storting» prøves som om Stortinget ikke er samlet ved
  tiltredelsen. Vi skiller ikke mellom ulike typer møteopphold.
  Skriftlig ed i statsrådet skal sendes til neste storting. Ingen ny ed
  betyr ikke at en utestående oversendelse bortfaller. Modellen følger
  ikke opp tidligere plikter. Kongens egen ed etter § 9 behandles separat.

## Statsrådet og utøvende myndighet

[Grunnloven §§ 12–32](https://lovdata.no/dokument/NL/lov/1814-05-17)
er grunnlaget. Nettstedet prøver fem av paragrafene. Se også
[Fullmakter.lean](Grunnloven/Fullmakter.lean) og [Riket.lean](Grunnloven/Riket.lean).
En definisjon viser hvordan en regel er tolket. Bare navngitte bevis viser
hvilke følger Lean har kontrollert.

- § 12 første ledd. Vi teller én statsminister blant minst åtte ordinære
  medlemmer. Alle må være norske borgere med stemmerett. Simulatoren
  prøver bare antallet. Kongens valg og fordeling av forretningene i
  andre ledd prøves ikke.
- § 12 andre ledd. Listen over tilkalte inneholder bare andre personer
  enn de ordinære medlemmene. Vi legger «andre norske borgere» til grunn
  uten å overføre stemmerettskravet fra første ledd. En slik overføring
  ville utelukke en tilkalt norsk borger uten stemmerett som ellers kunne
  delta. Vi knytter forbudet mot stortingsmedlemmer til tilkallingen.
  Hva som er en overordentlig anledning og hvem som er medlem av
  Stortinget, må avklares særskilt.
- § 12 tredje ledd. «På samme tid ha sete» omfatter også tilkalte i
  modellen. Oppgi om det finnes ektefeller, forelder og barn eller søsken
  blant alle som har sete samtidig, også på tvers av gruppene. Vi utleder
  ikke slektskap og likestiller ikke sete med fysisk oppmøte etter § 27.
- § 15. Vi forutsetter at vedtaket er et mistillitsvedtak. Vi avgjør
  ikke om kritikk eller et tapt kabinettsspørsmål teller. Vi følger ett
  medlem om gangen. Ved samlet mistillit rammes hvert medlem. Vi utleder
  ingen særvirkning for andre av mistillit til statsministeren alene.
  Søknadsplikten oppstår ved vedtaket. Kongens plikt gjelder først når
  en slik søknad er levert. Simulatoren viser hvilke plikter som oppsto,
  uten å prøve om kongen faktisk innvilget søknaden.
- Tredje ledd nevner vedtaket, men sier ikke uttrykkelig hvem som rammes
  eller når begrensningen slutter. Vi følger personkretsen i første ledd
  og vurderer bare medlemmets egne handlinger. En videre lesning kunne
  omfatte hele rådet eller alle saker i det berørte departementet, også
  når andre handler. Da kunne «Mistillit mot en annen» gi et annet svar.
  Nødvendigheten vurderes utenfra. Begrensningen gjelder fra vedtaket,
  også før søknaden og etter innvilgelse så lenge medlemmet sitter.
  Ved faktisk fratreden opphører rollen. Da gir `driftTillatt` ingen
  vurdering, heller ikke for nødvendige saker.
- §§ 15, 27 og 30 andre ledd. I `forenligEtterMistillit` regner vi
  fysisk oppmøte uten saksbehandling som noe annet enn å utføre en
  forretning. Vi antar at medlemmet må si sin mening i den aktuelle
  saken. Vi regner begge slags råd som forretninger og skiller mellom
  behovet for å be om utsettelse og behovet for å gå inn i realiteten.
  Om utsettelsesrådet alene oppfyller rådsplikten, er et eget premiss.
  Faller et slikt råd helt utenfor tredje ledd i § 15, gir det samme
  handlingsrom som når rådet er nødvendig. Vi avgjør ikke hvilken
  lesning som er riktig. Se [spørsmål 94](FUNN.md#94-kan-en-statsråd-møte-uten-å-gå-inn-i-saken).
- §§ 27 og 29. Vi bruker «over halvdelen», i samsvar med ordlyden og
  [retningslinjene om Kongen i statsråd](https://www.regjeringen.no/contentassets/986cbb8dd1f248da951824883b1be724/no/pdfs/om-kongen-i-statsrad-021026.pdf#page=8).
  Vi forutsetter minst ett medlem og at antall fremmøtte ikke overstiger
  medlemstallet. Ved fullt oppmøte har alle oppfylt møteplikten uansett
  avkrysning. Ellers betyr manglende kryss at minst én er borte uten
  lovlig forfall. Det endrer ikke hvor mange som må møte.
  Konstituerte fyller ledige plasser. Nevneren er fast. Ved for lavt
  oppmøte tallfester vi plikten etter § 29 andre ledd bare når alle
  fraværende har lovlig forfall. Ellers viser vi det aritmetiske underskuddet
  og lar årsakskravet stå åpent. Vi avgjør ikke om lovlig forfall alene
  ville vært nok til å hindre beslutning ved blandet fravær.
- §§ 28 og 29 første ledd. En innstilling om embetsutnevnelse utløser
  foredragsplikt uten egen vurdering av viktighet. Vi tar som gitt om saken
  er en egentlig militær kommandosak og om Kongens unntak omfatter den.
  Vi prøver unntaket før vi velger foredragende. Ved lovlig forfall som
  hindrer fagstatsråden i å møte og foredra, skal en annen statsråd
  konstitueres av Kongen til å foredra. Det kan være en som allerede møter.
  I `klarTilBehandling` betyr utført at Kongen har konstituert en som
  allerede møter, og at denne har foredratt saken. Vi forutsetter minst
  én slik kandidat, lovlig forfall for alle fraværende og nok ledige
  plasser til tillegget. Vi prøver om tillegget er stort nok, ikke om
  flere enn nødvendig kan konstitueres. Ekspedisjon prøves ikke.
  I forsøket etter individuell mistillit regner vi selve foredraget som
  en forretning etter § 15. Vi skiller en eventuell frist før fratreden
  fra vurderingen av nødvendighet. Å vente krever ingen egen beslutning
  i forsøket. Saken følger faget til en etterfølger uten forfall.
  Mistillit gir ikke i seg selv lovlig forfall. Vi forutsetter at en
  konstituert statsråd eller etterfølger selv kan utføre oppgaven.
  Valgene gjelder oppfyllelse av foredragsplikten, ikke adgangen til
  frivillig behandling av en unntatt sak.
- § 30. For hver behandlet sak velger vi protokoll uten å kontrollere at
  saken faktisk ble ført. Egen protokoll krever en diplomatisk sak eller
  militær kommandosak som statsrådet har besluttet å hemmeligholde.
  I `rådVedForedrag` kan den som foredrar gjengi en gitt innstilling
  uten å slutte seg til den. Vi antar at et oppriktig ja eller nei
  uttrykt frimodig er tilstrekkelig i eksempelet. Høring gjelder dette
  personlige rådet før beslutningen. De andre er allerede hørt.
  Vi leser «slik» som krav om både kraftige motforestillinger og medlemmets
  egen mening i protokollen. En ren oppføring av beslutningen teller ikke.
  Protestplikten utløses av medlemmets vurdering av rettsstrid. Uten en
  slik vurdering kan plikten være oppfylt selv om medlemmet tidde.
  I forsøket etter mistillit prøver vi innsigelsen og kravet om innføring
  hver for seg som forretninger etter § 15. Vi antar at medlemmet kan
  gjøre begge deler selv. Om hun får sin mening inn i protokollen når
  hun krever det, er et eget premiss. Vi antar ingen annen vei til
  innføring og avgjør ikke hvem som fører pennen.
  I forsøket med egen protokoll antar vi at saken allerede er ført
  der første ledd krever det. Vi tolker «protokollen» i tredje ledd
  som protokollen for samme sak. Vi prøver én innføring av medlemmets
  mening eller ingen. Vi vurderer verken kopier, innsyn eller publisering.
  Siste punktum knytter antatt enighet til manglende protest. Om dette
  gjelder alle tause medlemmer eller bare dem som så rettsstrid, lar vi
  stå åpent. Vi utleder verken ansvarsfrihet, ansvar eller tiltale.
- § 31. Kongen utferdiger beslutningen. Nærvær gjelder da saken ble
  behandlet. I militære kommandosaker er det avgjørende hvem som foredro
  saken. Om statsministeren selv foredro den, velges «Den som foredro saken».
  `entydigRolle` gjelder rollen, ikke personens identitet. Simulatoren prøver
  dette uavhengig av tallene for oppmøte. I `gyldig` må alle øvrige krav
  vurderes separat.
  I `signaturVedForfall` er statsministeren fraværende. Vi prøver
  den som foredro og én annen. Er de to rollene samlet hos den som
  foredro, er den andre et vilkårlig annet møtende medlem. Ellers er
  den andre det første tilstedeværende medlemmet. Rekkefølgen er gitt.
  I forsøket etter mistillit har statsministeren allerede protestert
  på foreskrevet måte. Vi prøver hennes egen underskrift som en ny
  forretning etter § 15. De andre rollene står her for andre personer.
  Vi utleder ingen personlig signeringsplikt av gyldighetsvilkåret
  og intet signeringsforbud av protesten. Vi avgjør ikke om et brudd
  på § 15 påvirker de øvrige gyldighetskravene.
- § 32. Når regjeringen beslutter i Kongens fravær, prøver vi Kongens navn
  og statsrådets underskrift samlet. Utferdigelse i Kongens navn gir ikke
  i seg selv grunnlag for å bruke § 31. Vi avgjør ikke når regjeringen
  har slik myndighet eller hvordan statsrådet undertegner som organ.

### Stemmelikhet og fullmakt

§ 13. En innenlandsreise medfører ikke i seg selv at statsrådet overtar.
Vi forutsetter at Kongen har overdratt styret. `vedtatt` prøver bare
avstemningen i andre ledd. Et ja sier ikke om rådet styrer i Kongens navn
og på hans vegne, følger Grunnloven og grunnlovsmessige instrukser eller
innberetter saken til Kongen. Innberetning gjelder også saker avgjort med nei.

I spørsmål 112–114 står statsministerens plass tom. Ingen møter i dennes
sted. Derfor må antall stemmer være lavere enn antall plasser. Ved for få
møtende bruker vi tallene som standpunkter og forutsetter at saken utsettes
uten egen beslutning om utsettelse. Innberetningsplikten gjelder her bare
selve saken. Vi prøver ikke virkningen av et forsøk på å avgjøre den uten
tilstrekkelig oppmøte.

For et vedtak skiller vi mellom utferdigelse (§ 32) og at statsrådet
faktisk gir Kongen innberetning (§ 13). Samme dokument kan tjene begge
formål hvis det gir tilstrekkelig informasjon og formidles til Kongen.
Vi forutsetter at en egen innberetning også er mulig.

I spørsmål 114 er dokumentet allerede utferdiget. Etter samlet mistillit
har alle søkt avskjed og sitter ennå. Vi bruker § 15 på alle som må
medvirke, med samme vurdering for hver. Hvis innberetningen kan vente,
forutsetter vi at det nye statsrådet kan oppfylle plikten på institusjonens
vegne. «Senere» i beviset betyr faktisk oppfyllelse da. Vi utleder verken
en slik adgang eller en frist ved fratreden av § 13. Ved en bindende frist
kan nettopp plikten gjøre innberetningen nødvendig etter § 15.

Vi forutsetter to svaralternativer og alminnelig flertall. Vi leser «to
stemmer» som at den ordinære stemmen teller én gang til ved likhet.
Hvis den andre stemmen kunne avgis fritt, ville den ordinære stemmen
ikke bestemme utfallet ved 3 mot 3. Vi bruker statsministerens stemme
når den er oppgitt. Fravær angis med `none`, og da må brukeren vite hvem
som er først blant de tilstedeværende. Vi utleder ikke rekkefølgen.
En oppgitt ja-stemme krever minst ett ja i tallene, tilsvarende for nei.
Dette viser bare at stemmen kan være medregnet. Resultatet `none` betyr
uforenlige inndata, mens `some false` betyr at forslaget falt. Vi ser
bort fra avholdende stemmer.

I `sjetteStemme` prøver vi § 27 særskilt. Alle fraværende har lovlig
forfall. Vi forutsetter at en sjette person kan konstitueres etter § 29
og ta sete før avstemningen uten å endre hvem som er først. Vi avgjør
ikke hvem som kan konstituere under reisen. De fem beholder sine standpunkter.
I `bytteAvFørste` varierer vi oppgitt rang mellom to medlemmer. Når
statsministeren møter i eksemplet, er statsministeren en av de fire andre.

`formVedForfall` sammenligner to forskjellige beslutningstakere.
For Kongens egen ordinære beslutning prøves bare kontrasignaturen.
For regjeringens beslutning angir dokumentet om det bruker Kongens navn
og om statsrådet har undertegnet. En personlig kontrasignatur alene
godskrives ikke som organets underskrift. Vi prøver en beslutning som
skal utferdiges, uten å fastsette frist eller virkning av formfeil.

§ 14. Vi forutsetter at Kongen har utnevnt statssekretæren. Vi leser
«utenfor statsrådet» i første punktum som en grense også for handlinger
på medlemmets vegne i andre punktum. Leser man det bare som en beskrivelse
av bistanden, følger ikke denne grensen av andre punktum alene.
`Tilknytning` gjelder ett tidspunkt. Medlemmet og hvilke handlinger
medlemmet har tillatt, oppgis for samme statssekretær. `innenFullmakt`
prøver hvem handlingen skjer på vegne av, oppgavens art og om handlingen
er omfattet. Vi avgjør ikke hva medlemmet ellers har adgang til å delegere.

I `ingenFullmaktsstemme` har statssekretæren ingen egen plass etter
§§ 12 eller 29. Vi regner forberedelsen som arbeid utenfor statsrådet
og selve avstemningen som arbeid i rådet. For `budOgOppfølging` antar
vi at rådet har latt et medlem sørge for transporten. Budet handler
på oppdragsgiverens vegne utenfor rådet. Mottak av den ferdige
innberetningen registreres uavhengig av budets fullmakt. Vi avgjør
ikke rettsvirkningen av levering uten fullmakt.

I `leveringsvalg` har rett medlem gitt budet oppdraget før mistilliten.
Vi varierer om oppdraget består og om § 15 rammer budets levering på
samme måte som medlemmets egen. Uten slik tilregning forutsetter vi at
ingen ny handling fra medlemmet trengs og at ingen egen sperre gjelder
for budet. Vi holder vurderingen av forretning og nødvendighet fast
for begge leveringsmåtene. Begge når frem straks hvis de velges.
Venting krever ingen handling nå. Senere oppfyllelse er som i spørsmål 114.


### Avskjed etter mistillit

I spørsmål 118–120 rammer vedtaket hele rådet. Alle medlemmene søker
og sitter fortsatt. Vi følger én søknad (sak 1). Uten søknad prøver vi
i stedet Kongens eget initiativ etter samme vedtak. Ingen dom eller
aldersgrense foreligger. Den snevre lesningen av § 22 følger avgrensningen
i delmodellen nedenfor. I den vide lesningen utvider vi høringskravet
til innvilgelse etter § 15. Ingen av lesningene gir Kongen rett til
endelig avslag. Vi utleder ingen bestemt frist av innvilgelsesplikten.

I spørsmål 119 omfatter betenkningen alle søknadene. Vi regner den
som en forretning og varierer nødvendighet og krav om beslutning
uavhengig. Ved lovlig forfall kan én tilgjengelig person konstitueres
og møte før høringen når akkurat én mangler. Vi forutsetter at dette
kan skje lovlig også etter mistilliten. Ved ren rådgivning prøver vi
bare om høringen kan skje før supplering. Plikten etter § 29 består.
Vi forutsetter at selve innvilgelsen kan skje etter høringen med alle
øvrige krav oppfylt, også eventuelle krav til oppmøte ved den avgjørelsen.
Venting teller bare ved senere rettidig høring og innvilgelse. Beviset
prøver høyst én ekstra plass, ikke alle løsninger ved større fravær.

I spørsmål 120 har statssekretæren ikke sete i rådet. Vi prøver bare
søknadsplikt etter § 15 og særskilt avskjed på Kongens initiativ (sak 2).
Medlemmet er i embetet under leveringen. Som i spørsmål 117 er oppdraget
gitt på forhånd. Vi antar at det består til statssekretærens egen
fratreden, som her skjer ved avskjeden. Levering er en forretning.
Vi varierer tilregning og nødvendighet. En senere avskjed endrer ikke
en gjennomført levering. Vi avgjør ikke hva som skjer med tilknytningen
når medlemmet går først.

### Øvrige delmodeller

§ 16 siste punktum. `likeVilkår` sammenligner regler ved alle tall
for samfunn med samme grunnlag. En regel som alltid gir null, består.
Med identitet som grunnlag sammenlignes hvert samfunn bare med seg selv.

I `støttePåLikLinje` prøver vi i stedet utbetalt pengestøtte i én periode.
Forutsett at alle berørte samfunn, også Den norske kirke, er med og at
medlemstallene er sammenlignbare. Vi krever positiv støtte til hvert
samfunn og samme beløp ved samme medlemstall. Medlemstall er valgt som
et målbart felles kriterium. Ordlyden angir ingen slik beregningsregel.
Ved ulike medlemstall prøves bare at begge får støtte. For eksempel
består 10 og 20 medlemmer med én krone hver, selv om lik sats per medlem
ville gitt et annet resultat. Andre støtteformer, saklige forskjeller
og hvem som skal regnes med, er åpne spørsmål.

I § 17 gjelder `kanGi` Kongens adgang til å gi en anordning om handel,
toll, næringsveier eller offentlig regulering. Saksområdet og eventuell
strid med Grunnloven eller lover gitt etter §§ 76–79 vurderes utenfra.
`kanOppheve` krever en eksisterende anordning i saksområdet, også når
innholdet ikke kunne vært gitt på nytt. Adgang til å oppheve er ikke
det samme som faktisk oppheving. For én utstedt anordning forutsetter
`anordning` uendret rettsgrunnlag og prøvetidspunkt tidligst ved utstedelsen.
Et nei avgjør ikke om det finnes annen hjemmel.

Vi leser «til neste Storting» som frem til neste årlige sammentreden
etter § 68. Det gir en grense også uten nytt valg. Er tolv storting
trådt sammen siden et felles utgangspunkt, står telleren på tolv både
under den tolvte sesjonen og i oppholdet etterpå. En anordning gitt
i oppholdet faller dermed bort straks det trettende trer sammen.
Med slutten av den trettende sesjonen som grense kunne den fortsatt
gjelde under sesjonen. Vi lar ikke en sammenkalling etter § 69 alene
øke telleren. Både dette valget og adgangen til gjentatt utstedelse
av samme innhold er åpne spørsmål.

I § 18 var `ordinær → pålagt → innkrevd` sann selv uten innkreving
dersom ett av de to første vilkårene manglet. Nå betyr `none` at vi
ikke vurderer saken. Det gir verken fritak eller tillatelse til å kreve
inn penger. Pålegget må fortsatt gjelde (se tidsprøven `innenSkattefrist`
i § 75 bokstav a). Dette oppgis utenfra. «I alminnelighet» avgrenser
prøven til ordinære tilfeller. Grunnen til et unntak må vurderes uavhengig
av om innkreving fant sted. Forbeholdet kan også gjelde hvem som står
for innkrevingen. Da kan andre ha oppgaven selv om modellen svarer
`none`. Vi prøver om Kongen har sørget for innkreving, ikke om den
enkelte har betalt.

§ 19 pålegger Kongen å føre tilsyn. Vi prøver det tilsynet skal sikre.
Stortingets bestemmelser avgrenser handlingsrommet. Innenfor dette rommet
sammenligner vi alle gjennomførbare måter å bruke og forvalte eiendommen
eller regaliet på. Listen og vurderingen av samfunnsnytte må begrunnes
uavhengig av valget. Bare rekkefølgen på heltallene teller. Ved lik nytte
kan flere valg bestå. En tom liste gir ingen godkjente valg.

Hvis Stortinget bare tillater tiltaket med nytte 1, består det selv om
et tiltak utenfor rammen har nytte 2. Krever man i stedet størst nytte
blant alle gjennomførbare tiltak og samtidig samsvar med vedtaket, består
ingen av de to. Vi velger den første lesningen fordi Kongen da kan følge
vedtaket uten selv å sette det til side. Prøven avgjør verken om Kongen
har ført tilstrekkelig tilsyn eller om en disposisjon er gyldig.

§ 20 første ledd gir Kongen adgang til å benåde i statsrådet etter at
dom er falt. Vi forutsetter en domfelt person og krever ikke et eget
svar om rettskraft. For en truffet beslutning skiller `mottattNåde`
mellom å ta imot nåden og å velge den idømte straffen. Et nei opphever
ikke adgangen. Vi modellerer ikke ventetiden før valget.

Andre ledd gjelder saker Stortinget har anlagt for Riksretten. Samtykke
må dekke det konkrete forslaget i saken. Ett samtykke kan dekke flere
forslag hvis rekkevidden tilsier det. Vi avgjør ikke om et særskilt
vedtak for hvert forslag er nødvendig. Bare rent fritak for idømt
dødsstraff går utenom samtykkekravet. Et forslag som også gir annen
lettelse, behandles som `Nåde.annen`.

Isolert kan § 20 prøves på en tenkt dødsdom. Ved samtidig prøve av § 93
må en slik dom registreres som `Handling.dødsdom` i samme vurdering.
Da utelukker allerede første ledd i § 93 særtilfellet. Beviset sier
ingenting om adgangen til å avhjelpe en dom som selv bryter § 93.

I §§ 21–22 identifiserer sakstype og nummer ett konkret forslag om én
person i ett embete. Ny kandidat eller ny behandling får nytt nummer.
Høring betyr at Kongen på forhånd har hørt statsrådet om nettopp dette
forslaget. Vi krever ikke tilslutning. Selve tidsrekkefølgen oppgis utenfra.

§ 21 gjelder her sivile og militære embetsmenn. Kongens valg og beskikkelse
prøves samlet. En riktig behandlet utnevnelse avgjør ikke hvem som kan
bekle embetet. Ved endret prinsestatus prøves forbudet på nytt uten ny
utnevnelse. Hvem «kongelige prinser» omfatter, også spørsmålet om
prinsesser, står åpent.

I § 22 oppgis tilhørighet til oppregningen i første ledd utenfra.
Det gjelder også hvordan eldre stillingsbetegnelser skal forstås i dag.
Utenfor gruppen prøves bare andre embetsmenn. Vi ser på avskjed mot
vedkommendes vilje ved Kongen. Egen søknad og utløpt åremål faller utenfor.

Vi leser tredje ledd som en selvstendig adgang til avskjed uten dom
fra og med den lovbestemte aldersgrensen. Den pålegger ingen avskjed.
`none` betyr at ingen lovgrense gjelder, ikke at grensen er ukjent.
Alder og grense må måles i samme enhet på avgjørelsestidspunktet.
Ved nådd grense krever vi ikke første ledds høring for å fravike domskravet.
Et krav om fortsatt høring for særgruppen ville gitt et annet svar akkurat
når grensen er nådd og høringen mangler. Andre saksbehandlingskrav og
selvstendig dommervern etter § 90 må prøves særskilt.

Vi lar «andre embetsmenn» avgrense hele andre ledd. Ved suspensjon
må Kongen ha handlet og tiltale være reist straks. Hva som er straks,
vurderes utenfra. Forflytning mot egen vilje rammes selv etter nådd
aldersgrense. For særgruppen gir leddet i vår lesning ingen konklusjon
om suspensjon eller generell adgang til forflytning. Åremål krever
lovhjemmel for det aktuelle embetet og er utelukket for dommere.
Vi tar ikke stilling til konstitusjon av dommere.

I § 23 prøver vi Kongens tildeling som belønning for utmerkede
fortjenester. Vurderingen av fortjenestene ligger utenfor modellen.
Vi legger ingen begrensning på hvem Kongen kan velge. For hver faktisk
tildeling spør vi særskilt om nettopp den er offentlig kunngjort.
En annen kunngjøring er ikke nok. Vi leser «må» som en plikt til
oppfølging. Dersom kunngjøring også er et vilkår for rettsvirkning,
kan tildelingen ennå mangle virkning selv om den består prøven i
`orden`. Vi avgjør verken virkning, frist eller kunngjøringsmåte.

Forbudet mot at Kongen gir rang eller tittel som ikke følger med
embetet, gjelder i modellen også uten ordensutdeling. Derimot prøver
vi bare fritak fra felles plikter og byrder og fortrinn til statens
embeter som skyldes ordenen. Andre ledd prøves ved ny tilståelse av
et privilegium. Vi leser «arvelige» som et krav for både personlige
og blandede privilegier. Klassifiseringen og eldre rettigheter står åpne.

Ved avskjed i nåde beholder en embetsmann rang og tittel fra det
aktuelle embetet. Vi bruker stillingen avskjeden gjelder. For medlemmer
av statsrådet og statssekretærer gir § 23 ingen slik rett. Det betyr
ikke at de må miste enhver tittel. Vi utleder ikke avskjed i nåde
av at avskjed uten dom er mulig etter § 22.

I § 24 leser vi «velger» som valg av person til stillingen og
«etter eget omdømme» som Kongens skjønnsrom. Vi prøver hvem som
avgjør saken, uten å vurdere begrunnelsen. Tilhørighet til Kongens
hoffstat eller hoffbetjenter oppgis utenfra. Om gruppene overlapper,
gir begge valg samme svar. Arbeid på slottet alene er ikke nok.
Et negativt svar betyr at den prøvde avgjørelsen faller utenfor denne
fullmakten. Delegasjon, kontrasignatur og annet stillingsvern er åpne.

§ 25. Vi skiller mellom tre spørsmål i ordlyden fra 03.11.2026.

- Andre ledd forbyr å overlate forsvarsmakten til fremmede makter.
  `kommandounntak` gjelder bare tildeling av begrenset kommandomyndighet
  til en alliert mens Norge deltar i en operasjon sammen med allierte.
  Ved fortsatt tildeling må vilkårene holde hele tiden. Vi prøver ett
  tidspunkt om gangen. Om mottakeren selv må delta i operasjonen, står
  åpent. Grensen mellom begrenset kommando og overlatelse vurderes utenfra.
- Tredje til femte ledd krever samtykke ved både økning og reduksjon,
  ved utsending av norske styrker ut av riket som medfører vesentlig
  svekkelse av rikets forsvar, og ved adgang til riket for fremmede
  styrker som ikke er allierte. Svekkelsen må skyldes utsendingen.
  Ved blandede styrker prøves hver gruppe for seg. For alliertes adgang
  krever vi ingen felles operasjon. Det vilkåret står bare i andre ledd.
- Sjette ledd krever lovgrunnlag når Kongen bruker militær makt mot
  innbyggerne. Et samtykke etter tredje til femte ledd erstatter verken
  lovgrunnlaget eller vilkårene i andre ledd. Hvem som er innbyggere,
  og om loven dekker bruken, må vurderes utenfra.

§ 26. Kongens rett til å inngå en folkerettslig avtale etter første ledd
avgjør ikke om avtalen binder Norge. For en slik avtale prøver vi bare
samtykkevilkåret i andre ledd. Særlig stor viktighet er ett selvstendig
grunnlag. For ny lov og stortingsvedtak spør vi om Grunnloven gjør
tiltaket nødvendig for å iverksette avtalen. Et politisk ønske om ny lov
er ikke nok. Vi teller ikke selve samtykket som et slikt stortingsvedtak.
Samtykket må gjelde samme avtale og være gitt ved vurderingstidspunktet.
Et positivt svar fra `avtalekrav` kan også bety at samtykke ikke kreves.
Andre vilkår for binding og forholdet til § 115 avgjøres ikke her.

### Avskjed og tittel

I [spørsmål 121–123](FUNN.md#121-gir-innvilgelsesplikten-rett-til-tittelen)
gjelder § 15 bare medlemmets egen søknad etter mistillit. Om avskjeden
gis i nåde, er et eget premiss også når Kongen må innvilge søknaden.
Vi ser bort fra rettigheter som følger av andre embeter personen har.

I sammenligningen etter § 22 tar Kongen initiativet. Vi forutsetter at
begge personene er embetsmenn i første ledd. Ved statsrådets kontorer
velger vi en som verken er medlem eller statssekretær. Dermed hører
vedkommende til gruppen `annenEmbetsmann` i § 23, selv om andre ledd
i § 22 ikke gjelder. Vi holder alder og nåde like, men angir lovgrense
og høring for hver sak. 70 er et tenkt eksempel for begge stillinger.

Vi leser det å beholde en tittel som en følge av avskjeden i nåde.
Kongen trenger ikke tildele tittelen på nytt. I `tittelvalg` krever vi
både rett til den gamle tittelen og fravær av en forbudt ny tildeling.
Et negativt svar på den samlede prøven opphever ingen tidligere rett.
Om en ny tittel følger med det konkrete nye embetet, avgjøres utenfor
modellen. Vi prøver ikke selve utnevnelsen.

### Prinsen i en statssak

I [Prins.lean](Grunnloven/Prins.lean) gjelder høringen utnevnelsen
i samme sak (§ 21). Vi forutsetter at øvrige vilkår er oppfylt.
Tiltredelse og fratreden gis utenfra. Et tidligere brudd på forbudet
mot å bekle sivilt embete blir ikke borte ved fratreden. Vi undersøker
ett sammenhengende forløp og utleder ingen plikt til å tiltre.

Vi leser «bekle embeter» i § 75 bokstav h som et nåværende forhold.
Statssaken gjelder embetet. Vi tar ikke stilling til andre statssaker,
svarplikt eller tvang. Vi skiller innhenting av opplysninger fra
personlig pådømmelse. § 37 kan ha videre rekkevidde enn pådømmelse.
Vi forutsetter at akkurat denne høringen faller utenfor.

I den personlige saken prøver vi bare to enedommere, ikke Kongen selv.
Utpeking i saken er gitt særskilt fra utnevnelse til dommerembetet.
Tilgjengelighet, uavhengighet og upartiskhet vurderes hver for seg
på samme tidspunkt. Ukjent gir ingen bekreftelse og beviser heller
ingen krenkelse. Vi prøver bare to egenskaper ved domstolen i § 95.
Vi avgjør ikke om § 37 gir hjemmel til å opprette en domstol, om
andre dommere kan tre inn eller hvordan en eventuell konflikt skal løses.

### Dommerutnevnelse og saksfordeling

I [Dommerbytte.lean](Grunnloven/Dommerbytte.lean) gjelder høringen etter
§ 21 og innstillingen etter § 90 samme kandidat og samme embete.
Begge må foreligge før vedtaket. Saksnummeret i statsrådet angir embetet.
Vi prøver ikke lovens nærmere regler om rådet eller om andre vilkår.
Utsettelse er et lovlig valg. Vi tar ikke stilling til hvor lenge
Kongen kan vente.

Utnevnelse til dommerembetet og utpeking i en bestemt sak er to trinn.
I spørsmål 134 forutsetter vi at saken krever en ordinær dommer, altså
en dommer utnevnt etter § 90. Vi tar ikke stilling til om § 37 alene
kan gi noen mandat.

I spørsmål 135 er utpeking av B saksfordeling. Vi forutsetter at det
ikke er en forflytning av A, fordi A beholder embetet og tjenestestedet.
Vi prøver bare avsetting uten dom og forflytning mot As vilje.
At § 90 ikke forbyr et inngrep etter 70 år, gir ingen hjemmel for det.

### Prinsens sak, frister og uavhengighet

I [Dommervalg.lean](Grunnloven/Dommervalg.lean) prøver vi to lesninger
av «dømmer i siste instans» i § 88. Etter den svake lesningen er
Høyesterett øverste instans når en sak kommer dit. Etter den sterke skal
en anket sak avgjøres der, med mindre loven begrenser adgangen. Vi
forutsetter at § 37 også gjelder for Høyesterett som ankeinstans, og at
Kongen kan utpeke Høyesterett. Om en lov faktisk begrenser anken,
gis utenfra. Vi tar ikke stilling til ankefrister eller andre ankegrunner.

«Rimelig tid» i § 95 gir vi som en fast frist i dager for den konkrete
saken. Dagen da både høring og innstilling foreligger, og om en annen
utnevnt dommer kan ta saken, er faste fakta. Den andre dommeren antas
å ha mandat i saken. Vi prøver bare én ny utnevnelse og ser bort fra
saksbehandlingstiden etter utnevnelsen.

Etter § 95 andre ledd forutsetter vi at uavhengigheten bare er sikret når
dommeren ikke er Kongen selv, har vern mot avsetting fra den som utpeker,
og ikke får instruks i saken. Dette er en forutsetning, ikke en lesning
av ordlyden. Med en svakere forutsetning kan Kongen også dømme selv.
Vi tar ikke stilling til om Kongen er en domstol etter § 95.

### Konstitusjon, riksrett og dom

I [Dommerkrav.lean](Grunnloven/Dommerkrav.lean) prøver vi to lesninger
av «dommere» i § 90. Etter den vide gjelder innstilling og vern også for
en konstituert dommer. Etter den snevre gjelder § 90 bare fast utnevnte,
og konstitusjonen følger loven. Den konstituerte antas å være under 70 år
og å ha mandat i saken. Om loven gir vern, gis utenfra. Vi prøver ikke
hvem som konstituerer eller hvor lenge.

I Riksretten forutsetter vi at ingen kan dømme i egen sak etter § 95.
Etter den strenge lesningen er sammensetningen i § 86 tredje ledd fast.
Etter den andre kan loven om sammensetningen sette inn en stedfortreder
for en tiltalt dommer. Vi forutsetter at riksrettsdommen bare gjelder
dommerens ansvar og ikke er en anke over høyesterettsdommen. Om forholdet
er straffbart eller rettsstridig, og om foreldelse, gis utenfra.

I § 96 prøver vi to lesninger av «dom». Etter den ene er bare en domstols
avgjørelse en dom. Etter den andre er også Kongens avgjørelse etter § 37
en dom. Skyld anses bevist etter loven, og lovhjemmel gis utenfra.

### Riksrettens sammensetning og dommervern

I [Riksrettsvern.lean](Grunnloven/Riksrettsvern.lean) prøver vi to lesninger
av kretsen i § 86 første ledd. Etter den ene er det nok at personen var
medlem av Høyesterett da pliktbruddet skjedde. Etter den andre må personen
fortsatt være medlem når saken anlegges. Justitiarius er alltid blant de
fem. Vi ser bort fra en ny justitiarius og fra hvem som ellers rykker inn.

Med fast sammensetning krever § 86 tredje ledd elleve dommere. Under den
andre lesningen kan loven etter femte ledd sette inn en stedfortreder for
et medlem fra Høyesterett eller la retten settes med færre. Inhabilitet
gis utenfra. Vi forutsetter bare at et inhabilt medlem ikke kan sitte.

Vi forutsetter at en dommer omfattes av «Andre embetsmenn» i § 22 andre ledd,
og at en lovfastsatt aldersgrense gjelder dommerembetet. Avskjed etter
aldersgrensen og avsetting prøves samlet. En lovgrense under 70 år
fjerner ikke vernet i § 90. Vi prøver ikke åremål eller pensjon.

For Riksrettens valgte medlemmer bruker vi lesningene av «dommere» fra
spørsmål 139. Under den vide lesningen må både Stortingets valg og
Kongens utnevnelse etter innstilling foreligge, slik at begge bestemmelsene
beholder sin virkning. Vi leser § 22 tredje ledd som en grense for hva
loven kan bestemme, ikke for Grunnloven selv. Vi regner heller ikke en
konstitusjon som utnevnelse på åremål. Dekker «utnevnes» i § 90 også
konstitusjon, kan samme ord i § 22 tredje ledd gjøre det. Da kunne loven
ikke gi en tidsbegrenset konstitusjon av en dommer. Vi prøver ikke den
lesningen.

For et valgt medlem som blir valgt til Stortinget i spørsmål 149, prøver
vi to lesninger av tredje ledd og to av fjerde ledd i § 86. Den vedvarende
lesningen av forbudet dekker også at § 95 kan hindre et medlem av den
anklagende forsamlingen i å dømme. Et medlem som trer ut, erstattes av en
stedfortreder. Vi prøver ikke om loven etter femte ledd regulerer dette.
Permisjon fra Stortinget er ikke modellert.

I spørsmål 153 skiller vi meninger ytret i Stortingets forsamlinger,
stemmegivning der og alle andre forhold. Vi regner Riksretten som utenfor
forsamlingene. Hvilke konstitusjonelle plikter et medlem av Stortinget har,
og om et forhold er straffbart eller rettsstridig, avgjøres utenfor
modellen. Stortinget har ingen plikt til å anlegge sak.

I spørsmål 156 måler vi tid i hele år etter handlingen. Personen fratrer
høyst én gang og kommer ikke tilbake i perioden vi ser på. Vi leser § 86
andre ledd slik at fristen skal gi adgang til tiltale i minst 15 år etter
handlingen. Lovens frist regnes enten fra handlingen eller fra fratreden.
Andre vilkår for sak, som rettsstrid og pliktbrudd, og andre regler om
avbrudd eller stans i fristen ligger utenfor modellen.

### Titler og tiltredelse

For en arveberettiget leser vi § 34 som en regel om hvem som kan
fastsette bestemmelser. Vi utleder ingen plikt til å gi nye bestemmelser
nå eller til å meddele en bestemt person en tittel. Vi prøver selve
tildelingen etter § 23 også når Kongen har fastsatt bestemmelsene.
Dersom § 34 i stedet gir særskilt hjemmel til å meddele en dynastisk
tittel uten embete, faller grunnlaget for å avvise en slik tildeling
bort i forsøket. Heller ikke en slik adgang innebærer i seg selv en plikt.

Arverett og prinsestatus er to separate premisser. Vi legger begge til
grunn for samme person i det samlede forsøket. Embetstittelen følger
her et embete som prinsen faktisk tiltrer. Vi prøver ikke om en tittel
kan følge av utnevnelsen alene. Vi antar at Kongen og prinsen kan avstå
fra henholdsvis tildeling og tiltredelse. Ingen plikt til å fylle
embetet med akkurat denne kandidaten er lagt inn.

### Ordener og utnevnelse

I spørsmål 124–126 skiller vi ordenstegnet fra en eventuell ny tittel.
Om tittelen følger med et embete, er oppgitt. Vi forutsetter at én
offentlig kunngjøring kan identifisere flere tildelinger. Hvert nummer
står for én tildeling, også når samme person mottar flere ordener.
Listen beskriver hva som allerede er offentlig kunngjort. Den avgjør
ikke hva en melding må inneholde for å identifisere en tildeling.

Ved utnevnelsen er kandidaten ellers kvalifisert og kan bekle embetet.
Vi får oppgitt om ordenen gir fortrinnsrett eller fritak. At mottakeren
velges, sier i seg selv ingenting om en slik rett. Vi vurderer ikke
hvordan Kongen sammenlignet kandidatenes fortjenester.

### Lydighet mot Kongens befalinger

I spørsmål 154 leser vi lydighetsplikten til konstitusjonen i § 21 som et
forbud mot å følge en befaling som strider mot Grunnloven. Hva som strider
mot Grunnloven, og om befalingen er kontrasignert og ellers gyldig i form
etter § 31, oppgis utenfra. En befaling som ikke er gyldig, binder ikke.
Å la være å handle regnes som å nekte. Vi prøver to lesninger av forholdet
mellom pliktene til konstitusjonen og Kongen. § 85 går foran som særregel
under begge, og vi leser «og» kumulativt som i spørsmål 34. Straffansvar,
lydighet mot andre overordnede enn Kongen og plikter etter vanlig lov ligger
utenfor modellen.


## Lovgangen

Grunnlaget er [Grunnloven §§ 76–81 på Lovdata](https://lovdata.no/dokument/NL/lov/1814-05-17)
i [den registrerte versjonen](kilder/grunnloven_inventar.json) og
[Stortingets beskrivelse av lovarbeidet](https://www.stortinget.no/no/Stortinget-og-demokratiet/Arbeidet/Lovarbeidet/).
Bevisene gjelder den forenklede modellen. Rettslige vurderinger og faktiske
opplysninger om en bestemt sak må kontrolleres særskilt.

## Fra forslag til foreleggelse

- §§ 76–77. Forslagsrett og første vedtak oppgis hver for seg. Ved
  manglende forslagsrett stanser prøven uansett hva som er oppgitt om vedtaket.
  Første behandling regnes som avsluttet. Feltet dekker ikke en utsatt sak.
  Mellomrom oppgis i hele dager. Ved merknader teller vi andre behandling
  som tilslutning til den endrede teksten hvis tredje behandling godtar
  teksten med disse merknadene. Dette følger Stortingets beskrivelse av
  tredje behandling. En lesning som bare teller uendret bifall til det
  opprinnelige forslaget, ville stenge denne veien til foreleggelse.
  Modellen forutsetter korrekt oversendelse med anmodning om sanksjon
  når den parlamentariske behandlingen er fullført. Den prøver ikke
  komitébehandling, oppmøte eller stemmetall ved hvert vedtak.
- § 78. Svar «ja» betyr underskrift. «Nei» omfatter retur med erklæring.
  Beviset `returBinder` viser at ingen følge av hendelser før endelig
  avslutning kan oppheve returen i samme sesjon. Endring av et valg i
  simulatoren beregner en ny sak fra starten.

## Når svar uteblir eller er negativt

- § 79. Vi skiller mellom behandlingene av ett forslag og to vedtak etter
  påfølgende valg. Brukeren bekrefter selv valghistorikk, antall mellomliggende
  storting, uendret ordlyd, fravær av avvikende vedtak og riktig begjæring.
  Modellen kontrollerer ikke historiske arkiver eller om opplysningene passer
  med en bestemt kalender. En tidligere sanksjonsnektelse er ikke lagt inn
  som et selvstendig tilleggsvilkår. Begjæringen omfatter også
  Stortingets vurdering av nytten etter grundig overveielse.
- § 80. Vi regner endelig avslutning som tidspunktet da manglende sanksjon
  får endelig virkning. En pause der forhandlingene kan gjenopptas er ikke
  tilstrekkelig. Fristen siste hverdag i september beregnes ikke. Ved retur
  og ved taushet regnes beslutningen da som forkastet av Kongen.
  Det gjelder også når den blir lov etter § 79 (`forkastetAvKongenMenLov`).
  Åpent om en tidligere innstilling kan være avgjørende for § 79 dersom
  forhandlingene aldri gjenopptas.
  Beviset `avsluttetSak` utelukker en uavklart forelagt sak etter dette
  tidspunktet. Uten en avslutningshendelse garanterer modellen ingen fremdrift.
- § 81. Vi klassifiserer kravet til utferdigelse i kongens navn med rikets
  segl og fast formel. Vi tolker unntaket som lover som er blitt til uten
  sanksjon etter § 79. Dokumentets faktiske ordlyd og segl kontrolleres ikke.

At en beslutning blir lov sier her ingenting om tidspunkt for ikrafttredelse,
kontrasignatur, domstolskontroll eller hvordan kongemakten utøves i praksis.


## Felles grunnlovskjerne og tilstandsmaskin

[Kjerne.lean](Grunnloven/Kjerne.lean) samler grunntypene `Person`, `Verv`,
`Embete`, `Organ`, `Dato`, `Valgperiode`, `Frist`, `Tid` og `Akt` i én global
tilstandsmaskin (`Tilstand`, `Handling`, `utførSteg`, `lovligSteg`, `Sti`,
`Nåbar`). Formålet er å undersøke samspill, livlighet og vranglåser på tvers
av paragrafene uten å endre definisjonene i de eksisterende enkeltmodulene.

- **Én sak av gangen.** Tilstanden følger ett valg/storting, én regjering, én
  lovsak, én aktiv rettssak, én riksrettssak og ett grunnlovsforslag om gangen.
  Parallelle lovsaker og parallelle grunnlovsforslag er holdt utenfor.
- **Kryssparagraf-sanksjon (§§ 12, 15, 27, 29, 31, 78).** Sanksjon av en
  forelagt lov krever gyldig statsrådsstørrelse, beslutningsdyktig oppmøte,
  riktig kontrasignatur, og enten at statsrådet ikke er rammet av mistillit
  eller at sanksjonen oppgis som en nødvendig forretning. Ved mistillit eller
  underbemanning med lovlig forfall viser [Vranglaas.lean](Grunnloven/Vranglaas.lean)
  og [Livlighet.lean](Grunnloven/Livlighet.lean) at sperren er en `LøsbarSperre`:
  avskjedssøknad, innvilgelse og nytt statsråd, eller konstituering etter § 29,
  åpner veien til sanksjon.
- **Klokke og frist (§ 95 og § 46).** `gåTilNesteDag` er bare lovlig så lenge
  en aktiv rettssak ikke passerer fristen (`dag < frist`). Dermed stanser en
  pågående rettssak uten dommer og uten innstilling innen fristen både
  avgjørelse, utnevnelse og videre tidsgang på fristdagen (funn 137). Samme
  mekanisme viser at en aktiv sak med frist under 28 dager stanser tidsfremgang
  til Høyesteretts fireukersfrist etter § 46 (modellert som 28 dager) inntil
  saken er avgjort.
- **Vranglås vs. oppnåelige mål.** `VranglåsFor Mål s` betyr at ingen lovlig
  handlingsrekke fra `s` kan nå `Mål`. `vranglåsValg145` og `vranglåsDommer137`
  viser at funn 145 og funn 137 er globale tilstandsinvarianter over alle 28
  handlinger (inkludert `utstedProvisorisk17`, `utstedBeredskapsforskrift3` og
  `opphevKrisetiltak`, der overgangsreglene bare endrer `krise`; ulovfestet
  konstitusjonell nødrett holdes uttrykkelig utenfor `Kjerne.Handling`).
  `totalVranglås_eksempel` viser en konkret tilstand der ingen av de 28
  handlingene har noen lovlig etterfølger (`TotalVranglås`); her er to
  modellavgrensninger eksplisitte: én enkelt boolsk plass (`provisorisk17Aktiv`)
  for § 17-anordninger, og at Kongens egen opphevelsesadgang (§ 17 /
  beredskapsloven § 3 andre ledd, modellert i `Fullmakter.kanOppheve`) ikke er
  egen overgang i `Kjerne.Handling`. Streng riksrettssammensetning når tiltalte
  sitter blant de fem (§§ 86, 95) sperrer tiltale, men gir ikke vranglås fordi
  Stortinget ikke har plikt til å anlegge sak (`riksrettStrengSperreIkkeVranglås`).
- **Bevarte korollarer.** [KjerneBro.lean](Grunnloven/KjerneBro.lean) knytter
  kjernen til `Grunnlovsendring`, `Statsraad`, `Lovgang`, `Domstoler`,
  `Dommervalg`, `Arv` og `Valgoppgjor` og viser at eksisterende hovedteoremer
  (blant annet `minsteAntallJa`, `minsteTillegg`, `ingenVarigBlokkering`,
  `rimeligTidMulig`, `komplettValgoppgjørMulig` og `ingenKvalifisererHeleValget`)
  består som korollarer av den felles tilstandsmaskinen.
- **Klassifisering og nettside.** `klassifiserTilstand` i
  [Vranglaas.lean](Grunnloven/Vranglaas.lean) og
  [kjerneregler.js](nettside/kjerneregler.js) bruker samme femdelte prioritering:
  `vranglåsValg145`, `vranglåsFristBrutt`, `vranglåsDommer137`, `løsbarSperre`
  og `livlig`. [tester/kontroller.cjs](tester/kontroller.cjs) sammenligner 1 500
  overganger og klassifiseringer direkte mot [tester/Kjerne.lean](tester/Kjerne.lean).

## Normativt rammeverk og tolkningsprofiler

[Normer.lean](Grunnloven/Normer.lean),
[Tolkningsprofiler.lean](Grunnloven/Tolkningsprofiler.lean) og
[Konsistenskart.lean](Grunnloven/Konsistenskart.lean) skiller eksplisitt mellom
fem førsteordens normtyper (`plikt`, `forbud`, `tillatelse`, `kompetanse` og
`vern`) og samler 12 dokumenterte tolkningsakser i `Tolkningsprofil`
(4 096 profiler totalt).

- **Motstrid krever bindende kollisjon.** `adgangEndrerIkkeLovlighet` og
  `unnlatelseLøserUtenPlikt` i [Normer.lean](Grunnloven/Normer.lean) viser at
  tillatelser og kompetanser alene aldri skaper motstrid; når en bindende norm
  stenger en adgang uten samtidig plikt, oppstår i stedet en `tomRegel`.
  `pliktSkillerMotstridFraTomRegel` i [Konsistenskart.lean](Grunnloven/Konsistenskart.lean)
  viser dette konkret for §§ 84 og 100 (funn 155).
- **Broteoremer mot enkeltmodulene.** Alle 14 situasjonene i konsistenskartet
  kobles med eksakte bro- og ekvivalensbevis (`bro_s145_utjevning`,
  `bro_s145_komplettValgoppgjør_iff`, `bro_s145_valgoppgjør` … `bro_s1_selvendring`)
  til de opprinnelige bevisene i `Valgoppgjor` (`komplettValgoppgjørMulig` og
  `ingenKvalifisererHeleValget`), `Dommervalg`, `Dommerkrav`,
  `Riket`, `Riksrettsvern`, `Fullmakter`, `Storting` og `Selvendring`.
- **Global nedre grense.** `ingenProfilUtenMotstrid` og `nærliggendeErMinimal`
  viser at funn 145 (§§ 57 og 59) forblir `motstrid` under alle 4 096 profiler,
  slik at én motstrid er det beviste globalminimumet i kartet. Kartet avgjør
  ikke hvilken tolkningsprofil som er gjeldende rett.
- **Fullstendig sammenligning mot nettsiden.** [tester/kontroller.cjs](tester/kontroller.cjs)
  sammenligner alle 4 096 profiler over alle 14 situasjoner (57 344 vurderinger)
  i [profilregler.js](nettside/profilregler.js) direkte mot
  [tester/Konsistenskart.lean](tester/Konsistenskart.lean).

## Lovlaget under Grunnloven og historiske snitt

[Lovlag.lean](Grunnloven/Lovlag.lean) og [Historikk.lean](Grunnloven/Historikk.lean)
bygger videre på de 28 `lov`-delegerte punktumene i [punktum_dekning.json](kilder/punktum_dekning.json)
og konsistenskartet i [Konsistenskart.lean](Grunnloven/Konsistenskart.lean).

- **Fem typeklasser/grensesnitt under Grunnloven.** `Valglov` (§§ 50, 51, 55, 56, 57, 59),
  `Domstollov` (§§ 88–91), `Forretningsorden` (Stortingets forretningsorden, §§ 72–84),
  `Riksrettslov` (§ 86) og `Menneskerettslov` (§ 92) samler utvalgte, presise skranker
  Grunnloven stiller til det underliggende lovverket. Hvert grensesnitt har både et
  `Prop`-predikat og en beregnbar `Bool`-kontroll med ekvivalensbevis (`prøv*_iff`).
- **Avgrensning av lovinstansene og strukturell utledning for valgloven.** De 15
  navngitte instansene (gjeldende hovedlover og hypotetiske varianter)
  representerer ikke hele lovteksten i hver enkelt lov, bare de
  grunnlovsrelevante vilkårene som er trukket inn i grensesnittet. For valgloven
  utleder [Lovlag.lean](Grunnloven/Lovlag.lean) direkte fra
  `Valgoppgjor.GyldigValgoppgjør` og § 59 — uten å forutsette et boolsk flagg —
  både at tildeling av utjevningsmandat uten oppfylte § 59 tredje ledd-vilkår
  (`reserveregelUtenSperre_bryter_59`, med egne korollarer for uregistrert parti,
  manglende lister i alle distrikter og under 4 %) og omgjøring av de 19
  utjevningsmandatene til direktemandater mot § 59 første ledd eller tomme
  plasser (`omgjørUtjevningTilDirekte_bryter_59`,
  `omgjørUtjevningTilDirekte169_bryter_59`) bryter `GyldigValgoppgjør`, og
  generelt i `ingenGrunnlovsmessigOppgjørsregelLøser145` (et rent sunnhetskrav
  der `fun _ => none` er lovlig, men ingen regel kan gi et gyldig 169-mandaters
  oppgjør når intet parti kvalifiserer). `oppgjørsregelFor_oppfyller_59_iff`
  knytter de to konkrete lovreglene (`valgloven2023Oppgjørsregel` og
  `reserveOppgjørUtenSperre`) til flagget i `Valglov`, mens
  `gyldigValglovLøserIkke145` samler `ValglovKrav` med det generelle resultatet.
  `domstolloven_gyldig_faste` og `domstolloven_strider_alle` (samt tilsvarende
  for `riksrettergangslovenGjeldende`) viser at gjeldende lovs grunnlovsmessighet
  i modellen avhenger av tolkningslesningen i §§ 90 og 86.
- **Konsekvenskontroll av grunnlovsforslag.** `vurderForslagEffekt` prøver åtte scenarier
  (`ingenEndring` og sju konkrete grunnlovsforslag) mot alle 15 lovinstanser under alle
  fire kombinasjoner av `Dommerbegrep` og `Sammensetning` (480 tilfeller) og viser hvilke
  eksisterende lover som rokkes (`blirUgyldig`) eller åpnes (`blirGyldig`).
- **Seks historiske grunnlovssnitt.** [Historikk.lean](Grunnloven/Historikk.lean) og
  [historiske_snitt.json](kilder/historiske_snitt.json) modellerer 1814 (17. mai), 1884
  (1. juli, statsrådenes møterett), 1905 (18. november, unionsoppløsningen), 1990 (29. mai,
  165 representanter med 8 utjevningsmandater fra 1988, religionsfrihet fra 1964 og
  kjønnsnøytral arvefølge), 2014 (13. mai, 169 representanter med 19 utjevningsmandater,
  ettkammer-Storting, ny Riksrett 6+5, kapittel E og § 121) og 2026 (gjeldende versjon,
  inkludert § 89 fra 2015, domstolreformen i §§ 86–91 fra 21. mai 2024 og
  grunnlovsvedtakene 3. november 2026).
- **Diakron analyse og bro til milepæl 4.** `funn145_oppsto_i_1990`,
  `funn137_oppsto_etter_2014`, `funn148_oppsto_mellom_1905_og_1990` og
  `riksrettSpenninger_oppsto_etter_1990` viser når de sentrale motstridene og hullene oppsto
  i grunnlovsteksten. `snitt2026_samsvarer_med_konsistenskart` beviser at 2026-snittet på
  samtlige åtte delte situasjoner og for alle 4 096 profiler samsvarer eksakt med
  [Konsistenskart.lean](Grunnloven/Konsistenskart.lean).
- **Fullstendig sammenligning mot nettsiden.** [tester/kontroller.cjs](tester/kontroller.cjs)
  kontrollerer [historiske_snitt.json](kilder/historiske_snitt.json) og sammenligner
  480 forslagstester, 264 parametriske grensesnittester, 300 historiske temaceller og alle
  4 096 profiler over samtlige 6 snitt (24 576 vurderinger) i
  [lovlagregler.js](nettside/lovlagregler.js) direkte mot
  [tester/Lovlag.lean](tester/Lovlag.lean).

## Rettsvitenskapelig forankring, valgdata 2009–2025 og sporbar bevisvisning

- **Offisielle valgdata for 2009–2025.**
  [kilder/valgdata_2009_2025.json](kilder/valgdata_2009_2025.json) og
  [Grunnloven/Valgdata.lean](Grunnloven/Valgdata.lean) lagrer Valgdirektoratets
  endelige oppgjør fra `valgresultat.no/api/{2009,2013,2017,2021,2025}/st` over
  alle 19 valgdistrikter med hvert valgårs historiske distriktsfordeling (2009:
  24 lister, 2 682 903 stemmer, 2 omregningsrunder; 2013: 21 lister, 2 836 029
  stemmer, 1 runde; 2017: 24 lister, 2 926 836 stemmer, 1 runde; 2021: 26 lister,
  2 984 187 stemmer, 3 runder; 2025: 22 lister, 3 219 888 stemmer, 2 runder).
  Blanke stemmer holdes utenfor tilsvarende valgloven 2023 § 11-7 (valgene
  2009–2021 ble holdt etter valgloven 2002; for 2009 oppgir
  Valgdirektoratets API ikke blanke stemmer separat, og lokale lister er kodet
  under `partikategori 2`, uten betydning for oppgjøret fordi ingen stilte i alle
  19 distrikter). For 2009–2017 anvendes gjeldende vilkår i § 59 (registrert
  parti og liste i alle valgdistrikter) likt på samtlige fem valg; det påvirker
  ingen partier over 2 % i noe år. Uregistrerte lister (`partikategori 3`, som Pasientfokus i
  2021 og 2025) registreres med `registrert = false`. Både
  `tester/Valgoppgjor.lean` (`#guard`) og `tester/kontroller.cjs` bekrefter 0
  avvik over samtlige 150 direktemandater og samtlige 19 utjevningsmandater
  distrikt for distrikt i alle fem valg.
- **Kontrafaktisk sperregrense (2 %–6 %, jf. NOU 2020: 6 og Dokument 12:27).**
  [Grunnloven/Valgoppgjor.lean](Grunnloven/Valgoppgjor.lean) generaliserer
  utjevningsreglene til en heltallig terskel i promille (`sperrePromille`,
  `kvalifisertMedSperre`, `komplettValgoppgjørMuligMedSperre`), beviser eksakt
  sammenfall med § 59 ved 40 ‰ (`kvalifisertMedSperre_40`,
  `fordelUtjevningMedSperre_40`) samt antitonisitet og at høyere sperregrense
  aldri løser funn 145 (`høyereSperreBevarerMotstrid145`). Kontrafaktiske
  terskler i [nettside/valg.html#panel-landsvalg](nettside/valg.html#panel-landsvalg)
  holder velgernes avgitte stemmer fast og simulerer ikke endret strategisk
  stemmegivning.
- **Frakoblet Lean-bevisviser (`nettside/bevis.html`, `kilder/lag_kildeviser.py`).**
  `tester/Dekning.lean` eksporterer eksakte linjeintervall (`DeclarationRanges`)
  og brukte standardaksiomer (`collectAxioms`, alltid innenfor `propext`,
  `Classical.choice` og `Quot.sound`, uten `sorry` eller egne aksiomer) for alle
  deklarasjoner i `Grunnloven.*`. `kilder/lag_kildeviser.py` pakker samtlige
  41 Lean-kildefiler og oppslagsindeks til `nettside/lean-kilder.js` og
  `nettside/bevis-indeks.js`, slik at [nettside/bevisspor.js](nettside/bevisspor.js)
  og [nettside/oversikt.js](nettside/oversikt.js) lenker direkte til eksakt
  linjenummer uten nettforbindelse eller `fetch`.
- **Sporbar bevisvisning (`nettside/bevisspor.js`).** Alle ti interaktive
  utforskersider viser et utvidbart bevisspor (`details.bevisspor`) koblet til
  det gjeldende svaret i utforskeren, med Lean-teorem, definisjon, aksiomstatus
  og forutsetninger. Hver definisjon, hvert hovedteorem, hvert ekstra teorem og
  hver filhenvisning i `BEVISSPOR` kontrolleres maskinelt mot det kompilerte
  Lean-miljøet (uten egne aksiomer eller `sorry`) i `tester/kontroller.cjs`.
- **Rettsvitenskapelig gjennomgang for funn 137 og 145.**
  [RETTSKILDER.md](RETTSKILDER.md) samler gjennomgangen av lover, forarbeider,
  høyesteretts- og EMD-praksis og norsk statsrettslig litteratur for de to
  funnene av motstrid under faste fakta, innarbeidet i [MOTSTRID.md](MOTSTRID.md)
  og [ARTIKKEL.md](ARTIKKEL.md). Gjennomgangen avklarer rettskildebildet, men er
  ingen uttømmende kommentarutgave.

## Dokument 12-laboratorium for 2025–2029

[Dokument12.lean](Grunnloven/Dokument12.lean) og
[dokument12_2025_2029.json](kilder/dokument12_2025_2029.json) sporer ti reelle,
fremsatte *Dokument 12*-grunnlovsforslag fra stortingssesjonen 2023–2024 til
behandling i stortingsperioden 2025–2029, hentet fra Stortingets åpne data
(`data.stortinget.no`) med direkte lenker til sak og publikasjon på
`stortinget.no`.

- **Utvalg og avgrensning.** Det ble fremsatt 41 Dokument 12-forslag på det
  167. og 168. storting for avgjørelse i perioden 2025–2029 (Dokument 12:1
  (2022–2023) og Dokument 12:2–12:41 (2023–2024)). Laboratoriet modellerer ti
  sentrale forslag som direkte berører lovgrensesnittene i
  [Lovlag.lean](Grunnloven/Lovlag.lean), situasjonene i
  [Konsistenskart.lean](Grunnloven/Konsistenskart.lean), eller tjener som
  kontrollforslag (språklig endring i Dokument 12:39 og allerede vedtatt
  endring i Dokument 12:16).
- **Behandlingsstatus per desember 2026.** Seks av de ti forslagene står til
  behandling i perioden 2025–2029 (12:35, 12:27, 12:39, 12:41, 12:17 og 12:19),
  tre er behandlet og ikke bifalt i 2026 (12:13 og 12:15 den 3. februar 2026,
  12:34 den 3. november 2026), og ett er enstemmig vedtatt 3. november 2026
  (12:16 om § 41, allerede innarbeidet i Grunnleanens 2026-modell).
- **Lovlagsvirkning og eksplisitte forutsetninger.**
  - *Dokument 12:35 (§§ 12, 50, 61)* og *Dokument 12:27 (§ 59)* rokker direkte
    ved gjeldende `valgloven2023` (henholdsvis 18 → 16 års stemmerett og
    4 % → 5 % sperregrense). For Dokument 12:27 viser
    `dok12_27_skjerper145Grense` både monotonitet (`20 * s ≥ t → 25 * s ≥ t`)
    og de skarpe grensene ved like store partier: 20 klarer 5 %, 21 faller
    under 5 %, mens 21–25 klarer dagens 4 % og først 26 faller under 4 %.
  - *Dokument 12:41 (§ 89 nytt annet ledd)* gir Høyesterett kompetanse til
    abstrakt prøving på eget initiativ eller etter borgerhenvendelse, og
    *Dokument 12:17 (§§ 49, 76 nytt fjerde ledd)* innfører vedtakssperre i
    Stortinget inntil en krevd rådgivende folkeavstemning er avholdt. En taus
    vanlig lov eller forretningsorden blir ikke automatisk ugyldig i sin helhet,
    men krever prosessuell lovtilpasning og viker ved motstrid. Modellen fanger
    dette gjennom egenskapene `harAbstraktPrøvingshjemmel` og
    `harFolkeavstemningSperre` (begge `false` for dagens lovinstanser).
  - *Dokument 12:13 (republikk)* (som berører ca. 70 paragrafer, inkludert
    §§ 86, 90 og 121) og *Dokument 12:15 (§ 121-prosedyre)* krever omfattende
    følgelover og endringer utenfor de fem strukturskrankene i `Lovlag.lean`;
    i modellen prøves bare de fem definerte grensesnittene, og det forutsettes
    at de redaksjonelle endringene i §§ 86, 90 og 121 i 12:13 ikke endrer
    strukturen i funn 137, 146, 149 eller s1.
- **Virkning på konsistenskartet og derogasjon (§ 113 b).**
  - `ingenDok12LøserFunn145` viser at funn 145 (§§ 57 og 59) forblir `motstrid`
    under samtlige ti forslag og alle 4 096 tolkningsprofiler.
  - `dok12_34_løser148` viser at oppheving av § 4 gjør funn 148 konsistent i
    alle 4 096 profiler og løser motstriden i alle 2 048 profiler med likt
    religionsfrihetsvern (`strengOrdlyd`: 6 → 5 motstrider).
  - `dok12_13_løserTreFunn` viser at republikkforslaget gjør funn 148 (§ 4),
    funn 151 (§ 35) og funn 154 (§ 21, «og kongen» fjernes) konsistente i alle
    4 096 profiler og gir eksakte ekvivalenser for hvilke profiler som får hver
    spenning løst (`strengOrdlyd`: 6 → 4 motstrider, 2 → 1 tomme regler), mens
    funn 145 og funn 137 består.
  - `dok12_15_stengerToVedtakISammePeriode` bygger på samme forutsetninger som
    i `Valgkrav.lean` (strengt ordnet rekke `v1 < f2 < v2`, umiddelbar virkning,
    selv under en hypotetisk oppheving av valgkravet, og uten å modellere
    4.-stortings-tilrådingen som krever 2/3 flertall): ved å begrense både
    fremsettelse og avgjørelse til 1. eller 2. storting stenges to påfølgende
    grunnlovsvedtak i én valgperiode, mens selvendringsspenningen
    (`s1_selvendring`) består.
  - `dok12_19_derogasjonSkiller95Fra16Og145` modellerer **Alternativ 1** av
    Dokument 12:19 (dokumentet har fire alternativer, bl.a. Alt. 2 med
    «offentlig bekjentgjort krig» og rådgivende uttalelse fra Høyesterett på
    krav fra 20 representanter, samt Alt. 3–4 nummerert § 113 a). I normal
    drift (`normal`) løses ingen motstrid. Under vedtatt 2/3-derogasjon (inntil
    30 dager om gangen; Kongens nødvedtak og kravet om «strengt nødvendig» er
    ikke modellert) kan § 95 første ledd (`fravikeligRettighet`, funn 137)
    midlertidig fravikes i Grunnloven (EMK art. 6 gjennom menneskerettsloven
    krever likevel egen derogasjon etter EMK art. 15). Derimot freder § 113 b
    uttrykkelig §§ 16 første punktum, 49 første ledd andre punktum, 93 med
    unntak av tvangsarbeid, 95 andre ledd, 96 og 97 i spørsmål om straff
    (`ufravikeligRettighet`, funn 148), mens §§ 57 og 59 (`strukturregelUtenfor113b`,
    funn 145) er statsrettslige strukturregler som faller utenfor
    rettighetsderogasjonen i § 113 b.
- **Fullstendig kryssjekk mot nettsiden.** [tester/kontroller.cjs](tester/kontroller.cjs)
  kontrollerer alle felt i [dokument12_2025_2029.json](kilder/dokument12_2025_2029.json)
  og sammenligner 10 metadata-rader, 600 lovlagskombinasjoner, 1 400 detaljerte
  situasjonsceller (5 hovedprofiler × 2 modi × 10 forslag) og 81 920 fullstendige
  kartvurderinger (alle 4 096 profiler × 2 modi × 10 forslag) i
  [dok12regler.js](nettside/dok12regler.js) direkte mot
  [tester/Dokument12.lean](tester/Dokument12.lean).

## Krise, parlamentarisme og rettighetssamspill

Milepæl 8 utvider kjernen og rettighetsmodellen i tre nye moduler:
[Krise.lean](Grunnloven/Krise.lean),
[Parlamentarisme.lean](Grunnloven/Parlamentarisme.lean) og
[Rettighetssamspill.lean](Grunnloven/Rettighetssamspill.lean).

- **Beredskap og krisefullmakter ([Krise.lean](Grunnloven/Krise.lean)):**
  - *Beredskapsloven* (lov 15. desember 1950 nr. 7 §§ 1 og 3) er modellert som
    et eksplisitt lovgrensesnitt (`Beredskapslov` og `BeredskapslovKrav`,
    ekvivalent med `prøvBeredskapslov`) i samme mønster som i
    [Lovlag.lean](Grunnloven/Lovlag.lean). Forbudet mot grunnlovsfravik følger
    direkte av Grunnloven (§§ 113 og 121), mens krig/krigsfare, straks
    meddelelse til Stortinget, Stortingets opphevelsesrett og tidsbegrensning
    gjenspeiler lovens egen utforming og den statsrettslige fullmaktslæren.
    `stortingAvskåret` (§ 1) inngår her som høyeste krisegrad sammen med § 3.
  - *Provisoriske anordninger (§ 17)* kobles direkte til
    `Fullmakter.anordning` (`provisorisk_bro_fullmakter`): de gjelder handel,
    toll, næringsveier og offentlig regulering, kan ikke stride mot Grunnloven
    eller gjeldende lov, og bortfaller ved oppheving eller nytt storting.
    Merk to eksplisitte valg: (1) `vurderProvisorisk17` krever `harLovhjemmel113`
    som en streng, omstridt lesning av § 113 (ettersom § 17 selv gir
    grunnlovshjemmel innen sitt saklige område), og (2) fast konstitusjonell
    praksis om at § 17 bare brukes når Stortinget ikke er samlet håndheves i
    `Kjerne.utstedProvisorisk17`, `Parlamentarisme.utstedProvisorisk17` og
    `samleStortinget`, mens `vurderProvisorisk17` i `Krise.lean` følger selve
    ordlyden i `Fullmakter.anordning`.
  - *Form- og ansvarskrav (`statsrådFormOk`)*: Modellen samler både
    gyldighetsvilkår (§§ 27–28) og konstitusjonelle ansvarsplikter (§ 30
    protestplikt, § 82 opplysningsplikt og meddelelse til Stortinget) i én
    kontroll. I gjeldende norsk rett fører brudd på §§ 30 og 82 eller for sen
    meddelelse primært til politisk eller konstitusjonelt ansvar (mistillit
    § 15 / riksrett § 86), ikke automatisk ugyldighet for forskriften.
  - *Forsvars- og traktatfullmakter (§§ 25–26)* kobles til
    `Fullmakter.kommandounntak`, `Fullmakter.manglerLovgrunnlag25` og
    `Fullmakter.avtalekrav`: bruk av militær makt mot rikets innbyggere krever
    lovhjemmel (§ 25 sjette ledd og § 113), forsvarsmakten som sådan kan ikke
    overlates til fremmed makt (§ 25 andre ledd), og traktater av særlig stor
    viktighet eller som krever ny lov eller stortingsvedtak binder ikke uten
    Stortingets samtykke (§ 26 andre ledd; § 75 bokstav g gjelder Stortingets
    rett til å bli meddelt inngåtte traktater).
  - *Konstitusjonell nødrett* modelleres som en eksplisitt ekstraordinær kategori
    (`gyldigKunSomNødrett`) med strenge kumulative skranker: krever at
    Stortinget er avskåret fra å tre sammen i tide (`nivå = stortingAvskåret` og
    `stortingSamlet = false` — en ordinær stortingsferie i fredstid holder
    ikke), kan aldri overstyre det absolutte forbudet i § 93
    (`nødrett_aldri_over_93`), og krever beslutningsdyktig statsråd,
    protokoll/protest, oppfylte eksterne nødrettsvilkår og meddelelse til
    Stortinget.
  - *Bro til `Kjerne.lean` og `Vranglaas.lean`*: Provisoriske anordninger (§ 17,
    `utstedProvisorisk17`), forskrifter etter beredskapsloven § 3
    (`utstedBeredskapsforskrift3`) og Stortingets oppheving (`opphevKrisetiltak`,
    jf. beredskapsloven § 3 andre ledd) er bygget direkte inn i `Kjerne.Handling`
    (28 handlinger) med tilstandsdel `KriseTilstand`. I `Kjerne.utførSteg` endrer
    disse krisehandlingene bare `krise`-feltet (`kjerneProvisorisk17_vilkår`,
    `kjerneBeredskap3_vilkår`): for funn 145 speiler dette den generelle
    umuligheten i `Lovlag.ingenGrunnlovsmessigOppgjørsregelLøser145`, og for funn
    137 gjelder det under den vide lesningen av § 90 og fast dommertall i kjernen
    (under den snevre lesningen kan beredskapsloven § 3 fravike vanlig lov som
    domstolloven §§ 55 e–f). `krisefullmakter_løser_ikke_kjerneVranglås145` og
    `krisefullmakter_løser_ikke_kjerneVranglås137` viser da ved global invariant
    over alle 28 handlinger at ingen lovlig handlingsrekke i `Kjerne` opphever
    vranglåsene, og ikke-vakuum-vitnene
    `krisefullmakter_kan_utstedes_i_vranglås145` og `…137` viser at begge
    krisefullmaktene lovlig kan utstedes i krigstid mens vranglåsene består.
    Forenklinger i kjernemodellen: vilkåret «fare ved opphold» og plikten til
    straks å innkalle Stortinget i beredskapsloven § 3 er ikke modellert,
    `opphevKrisetiltak` opphever begge tiltak samlet, Kongens egen
    opphevelsesadgang (§ 17 / § 3 andre ledd) er modellert separat i
    `Fullmakter.kanOppheve`, og `krigEllerKrigsfare` er en ytre tilstandsparameter
    som ingen handling endrer. `kjerneProvisorisk17_bro_krise` og
    `kjerneBeredskap3_bro_krise` knytter kjerneovergangene til `vurderKriseSak`
    og `Fullmakter.anordning`. Ulovfestet konstitusjonell nødrett når Stortinget
    er avskåret holdes uttrykkelig utenfor `Kjerne.Handling` (og prøves separat
    under skrankene i `vurderNødrett`).
- **Parlamentarisme og budsjettlås ([Parlamentarisme.lean](Grunnloven/Parlamentarisme.lean)):**
  - Modellen forutsetter **fullt oppmøte (169 avgitte stemmer)**, slik at
    `harFlertall` samsvarer eksakt med `Storting.flertall _ 169`
    (`harFlertall_bro_storting`, ≥ 85 stemmer). Ved lavere lovlig oppmøte
    (minst 85 fremmøtte etter § 73) avgjør vanlig flertall av avgitte stemmer,
    slik at f.eks. 84 mot 76 ved 160 fremmøtte også gir flertall.
  - Under *negativ parlamentarisme* (§ 15) trenger en regjering ikke eget
    flertall for å bli utnevnt eller styre (`mindretallsregjering_lovlig_uten_flertall`),
    men flertall feller den ved mistillit (`mistillit_krever_flertall`), og
    tapt kabinettspørsmål (fast parlamentarisk praksis knyttet til § 15)
    modelleres likt med avgangsplikt (`tapt_kabinettspørsmål_utløser_avgang`).
  - *Budsjett og skatt (§§ 75 d og 75 a)*: Ordinære utbetalinger krever vedtatt
    budsjett eller midlertidig bevilgningsfullmakt (`utbetaling_sperret_ved_budsjettlås`).
    Skattevedtak utløper etter neste kalenderår, direkte koblet til
    `Storting.innenSkattefrist` (`skatt_utløper_etter_neste_år`). Lovbundne
    utbetalinger og flerårige tilsagnsfullmakter holdes utenfor, og
    `gåTilNesteÅr` nullstiller budsjettet som en forenkling for å prøve
    skatteutløp (i norsk praksis vedtas budsjettet før årsskiftet).
  - *Budsjettlås som løsbar sperre*: `budsjettlås_løsbar_generell` beviser
    generelt for enhver samlet stortingstilstand uten urettet § 82-mangel at
    budsjettlås er en løsbar sperre ved budsjettforlik, og for det kuraterte
    mindretallsscenarioet bevises i tillegg midlertidig bevilgningsfullmakt
    (`budsjettlås_er_løsbar_ved_midlertidig`) og mistillit/regjeringsskifte
    (`budsjettlås_er_løsbar_ved_regjeringsskifte`). `samleStortinget` lar et
    ikke-samlet Storting tre sammen (som bortfaller § 17-anordninger og åpner
    for å oppheve § 3-forskrifter). Forretningsregjeringens grense i § 15 tredje
    ledd (de forretninger som er nødvendige) prøves separat i `Statsraad.lean` og
    `Kjerne.lean`.
  - *Opplysningsplikt (§ 82)* kobles til `Storting.bruddPåOpplysningsplikt`:
    tilbakeholdte nødvendige opplysninger sperrer budsjettvedtak inntil de
    rettes (`opplysningsbrudd82_sperrer_og_kan_rettes`). Både `søkAvskjed` og
    `innvilgAvskjed` speiles direkte mot `Kjerne.Tilstand` i
    `bro_til_kjerne_mistillit`.
- **Samspill mellom menneskerettigheter ([Rettighetssamspill.lean](Grunnloven/Rettighetssamspill.lean)):**
  - Utvider de isolerte treverdige sjekklistene i `Rettigheter.lean` til fire
    flerrettighetskonflikter med parallell vurdering av Grunnloven og EMK
    (`kombinerUtfall`):
    1. § 100 ytringsfrihet × § 102 privatliv × § 95 offentlig rettergang × § 113 × EMK art. 6/8/10
       (skiller lukking av rettsmøte, referatforbud og forhåndssensur etter § 100 fjerde ledd).
       Lukking prøves her mot § 95 første ledd; § 100 femte ledd og domstolloven
       § 125 stiller i tillegg lovkrav for begrensninger i retten til å følge
       rettsmøter, og EMK art. 10s klarhetskrav inngår i den eksterne
       EMK-vurderingen.
    2. § 112 miljørett × § 89 domstolsprøving × § 92 / EMK art. 8. Høyesterett i
       plenum (HR-2020-2472-P *Klimasøksmålet*) fastslo en høy terskel («grovt
       tilsidesatt») for overprøving etter § 112 tredje ledd når Stortinget selv
       har tatt stilling; `vanligForholdsmessighet` er tatt med som en
       kontrafaktisk / *de lege ferenda*-akse for å vise standardens utslag.
       § 112 første og andre ledd (disponering/etterslekt, projisert direkte til
       `Vern.vurder112` i `miljøEtterslektBro`, og utredning/kunnskap) samt EMK
       art. 8 (jf. EMD *KlimaSeniorinnen* 2024 og *Greenpeace Nordic mot Norge*
       2025) prøves selvstendig.
    3. § 94 frihetsberøvelse × § 104 barns beste × § 102 familieliv × § 93 absolutt vern × EMK art. 3/5/8.
    4. § 105 eiendomsvern × § 97 tilbakevirkning × § 98 likebehandling × § 113 × § 89 × EMK P1-1
       (med direkte projeksjonsbroer til `Domstoler.kanAnvendes` og
       `Vern.oppfylt105` i `reguleringTilbakevirkningOgErstatning`).
  - For alle fire konfliktene er det bevist treverdig stabilitet
    (`presisererUtfall` / `sperreBestår`): å fylle ut ukjente svar fjerner
    aldri et påvist brudd og endrer aldri et fullstendig avklart positivt
    utfall. Åpne avveiningsstandarder (forholdsmessighet, barnets beste,
    tilbakevirkningsklassifisering, miljøfaglige vurderinger) forblir typede
    inndata utenfra.
