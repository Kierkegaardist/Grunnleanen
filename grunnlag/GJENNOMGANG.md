# Hvilke spørsmål kan modellen besvare?

Alle radene bygger på [Grunnloven på bokmål hos Lovdata](https://lovdata.no/dokument/NL/lov/1814-05-17),
LOV-1814-05-17, versjonen etter stortingsvedtaket 03.11.2026. Ordlyden er
lest i den lokale HTML-kopien hentet 11.12.2026. [Inventaret](kilder/grunnloven_inventar.json)
angir anker, ledd og kontrollsum. Nettlenken kan vise en nyere tekst.
Dette er en intern kontroll av delmodellene. Ingen konkret valgsak eller
domstolssak er vurdert. Henvisninger til lovgivning utenfor Grunnloven
er ikke kontrollert mot en bestemt utgave av den lovgivningen her.

## Statsformen

Begge paragrafene har ett ledd med to punktum. Se [Riket.lean](Grunnloven/Riket.lean)
og [tolkningene](TOLKNINGER.md#statsform-og-øvrige-bestemmelser).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 1 første | Første punktum beskriver riket som fritt, selvstendig, udelelig og uavhendelig. Andre punktum gjelder regjeringsformen. `Statsform`, `statsformkrav` | Vurder de fire kjennetegnene hver for seg, samt om monarkiet er arvelig og kongemakten innskrenket. | `manglendeKjennetegn` viser at ett avkreftet kjennetegn er nok til at kravet svikter. Alle seks sammen er tilstrekkelige. | Behold seks premisser. «Innskrenket» tolkes som en begrensning av kongemakten. Ingen utledning fra konkrete fullmakter eller arveregler. |
| 2 første | Første punktum om kristen og humanistisk arv angir verdigrunnlaget. Andre punktum angir hva Grunnloven skal sikre. `Formål`, `formålOppfylt` | Oppgi særskilt om demokratiet, rettsstaten og menneskerettighetene er sikret. | `sisteFormålAvgjør` viser at når to er sikret, er samlekravet likeverdig med vurderingen av det tredje, uansett hvilket. | Avgrens oversikten til andre punktum. Verdigrunnlaget er ikke et fjerde sikringsformål. Åpent spørsmål er hvilke konkrete garantier som er tilstrekkelige for hvert formål. |

## Monarken og rådet

Se [Riket.lean](Grunnloven/Riket.lean) og [tolkningene](TOLKNINGER.md#monarken-og-rådet).
Hver paragraf har ett ledd.

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 3 første | Første punktum plasserer den utøvende makt. Andre punktum gir den regjerende dronningen kongens rettigheter og plikter. `Grunnlag`, `likStilling` | Forutsett erverv etter § 6, 7 eller 48. Oppgi hvilke rettigheter og plikter etter Grunnloven og landets lover som gjelder for hver av dem. | `uavhengigAvErverv` følger av lik stilling. `sammeUtelatelse` motbeviser det omvendte ved å utelate én rett for alle tre grunnlag. | Behold sammenligningen med kongen for hver regel. Avgrens oversikten til andre punktum. Ingen kontroll av ervervet eller av hvem som utøver makten. |
| 4 første | Vedvarende evangelisk-luthersk bekjennelse. `bekjennelsesplikt` | Oppgi når personen er monark og når vedkommende bekjenner seg til religionen. | `ettAvvikNok` utelukker oppfyllelse ved ett avvik i regjeringstiden. Et eksempel tillater avvik på begge sider av perioden. | Avgrens «alltid» til tiden som monark. Hva som utgjør bekjennelse, og følgene av brudd, står åpne. |
| 5 første | Første punktum verner kongens person mot å lastes eller anklages. Andre punktum legger ansvaret på rådet. `personligVern`, `ansvarsdeling` | Vurder hver av de to rettslige adgangene og rådets ansvar i samme sak. | `vernAleneIkkeNok` viser at vernet kan bestå uten at rådet bærer ansvaret. Selv med rådsansvar bryter hver adgang alene vernet. | Erstatt faktisk anklage med to adskilte spørsmål om adgang. Verken privatansvar eller fordeling mellom rådsmedlemmer avgjøres. |

## Arvefølge, myndighet og ed

Se [Arv.lean](Grunnloven/Arv.lean), [grenseeksemplene](tester/Arv.lean)
og [tolkningene](TOLKNINGER.md#arv-og-regentskap).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 6 første til femte | Første og tredje avgrenser arvingene og første ordner linjene. Andre skiller ufødtes rett fra plass ved fødsel. Fjerde gjelder melding og protokoll. Femte gir overgangsregler. `historisk`, `arverett`, `plassVedFødsel`, `gruppe`, `gren`, `søsken` | Oppgi år, kjønn, mannslinje, lovlig ekteskap, forelderens stilling, slekt til siste monark, tap etter § 36, fødselsstatus og nummer i søskenflokken. | `rettFørPlass` viser at en ufødt med rett og en født uten rett begge kan mangle plass. `eldreGrenFørYngre` gir hele den eldre grenen forrang ved lik gruppe. Søster fra 1970 faller ut mot bror fra 1971. Søster fra 1989 beholder plassen foran bror fra 1990. | Presiser begrunnelsen i skjemaet for blandede årskull. Bare kjønn og mannslinje prøves fra 1905-regelen. Fjerde ledds melding om navn og fødselstid til førstholdende storting og innføring i protokollen er ikke modellert. |
| 7 første | Kongen kan foreslå sin etterfølger for Stortinget når ingen er arveberettiget. Stortinget har rett til å bestemme valget hvis forslaget ikke bifalles. `kanForeslå`, `Forslag`, `kanVelge` | Oppgi arveretten etter § 6 for alle mulige arvinger og status for kongens forslag. | `ufødtHindrerForslag` viser at én ufødt med rett, men uten plass, stenger begge muligheter. Uten arving gir avslag valgrett, mens manglende forslag ikke gjør det. | Erstatt samlet svar om arving med en liste over rettigheter. Skill avslag fra uavgjort sak. Det er åpent hvordan langvarig passivitet skal behandles. Ingen plikt til å velge utledes her. |
| 8 første og andre | Første ledd viser til lov. Andre ledd krever at kongen straks erklærer seg myndig offentlig ved oppnådd alder. `myndig`, `måErklære` | Bruk 18 år fra særloven, alder i fylte år og om kongen allerede har gitt den offentlige erklæringen etter fylte 18 år. | `erklæringsplikt` viser at plikten står igjen fra og med 18 år til erklæringen er gitt. Myndighet følger av alder i modellen. | Presiser offentlighet. Ingen bestemt mottaker er angitt. Et senere ja sier ikke om erklæringen kom i tide. |
| 9 første og andre | Første fastsetter edens ordlyd og krever ed for Stortinget straks kongen tiltrer regjeringen som myndig. Andre gir en særregel når Stortinget ikke er samlet. `kongeed`, `Ed` | Oppgi alder, om kongen tiltrer nå og om Stortinget da er samlet. | `måGjentaEden` gir nøyaktig når det kreves både skriftlig nedleggelse i statsrådet og høytidelig gjentakelse ved kongen på første storting. | Utled myndighet fra § 8. Angi begge trinn i resultatet. Modellen kontrollerer verken edens ordlyd eller faktisk gjennomføring. |

## Kongens bosted og statsrådets sammensetning

Se [Riket.lean](Grunnloven/Riket.lean), [Statsraad.lean](Grunnloven/Statsraad.lean)
og tolkningene av [§ 11](TOLKNINGER.md#monarken-og-rådet) og
[§ 12](TOLKNINGER.md#statsrådet-og-utøvende-myndighet).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 11 første og andre | Bosted, opphold og personlig tap i første ledd. Mottak av annen krone eller regjering i andre. `kongekrav`, `utenlandsgrense`, `annenKrone`, `personligTap` | Oppgi bosted, påbegynte måneder per reise, samtykke til opphold, mottak og stemmetall for mottaket. | `samtykkerErUavhengige` krever begge samtykker ved mottak og opphold over seks måneder med bosted i riket. 60 av 90 holder for mottaket, 59 gjør det ikke. | Samlet prøvene. `uliktTap` avgrenser det åpne spørsmålet om bostedsbrudd alene utløser tap. Ingen overføring til arvelinjen etter § 36. |
| 12 første til tredje | Kongens valg, rådets størrelse og kvalifikasjoner, fordeling av forretninger, ekstraordinær tilkalling og samtidig sete. `sammensetning`, `størrelse` | Oppgi ordinært antall, antall statsministre, statsborgerskap, ordinæres stemmerett, anledning, tilkaltes stortingsverv og tre typer familiepar. | `tilkalteTellerIkke` utelukker sju ordinære selv med tilkalte. `stortingsmedlemUtelukket` gjelder enhver plass i tilkallingslisten. Ett forbudt par er nok til avslag. | Skilte gruppene og krevde nøyaktig én statsminister. Åpent om stemmerettskravet også gjelder tilkalte. Kongens eget valg og saksfordeling er utenfor prøven. |

## Styre under reise og statssekretærens fullmakt

Se [Fullmakter.lean](Grunnloven/Fullmakter.lean), [grenseprøvene](tester/Statsraad.lean)
og [tolkningene](TOLKNINGER.md#stemmelikhet-og-fullmakt).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 13 første til tredje | Overdragelse under innenlandsreise, styre på Kongens vegne, instrukser, avstemning og innberetning. `vedtatt` | Forutsett overdragelse. Oppgi ja og nei med ordinær stemme, statsministerens stemme eller fravær og ved fravær første tilstedeværendes stemme. | `ingenStemmer` utelukker 0 mot 0. `dobbeltstemme` avgjør positiv stemmelikhet. Ved 3 mot 3 gir statsministerens nei avslag, men ved fravær gir første tilstedeværendes ja vedtak. `bareVedLikhet` gir vanlig flertall ellers ved forenlige tall. | Før kunne 0 mot 0 gi ja. Skilte uforenlige tall fra avslag. Åpent hvordan første medlem identifiseres. Første og tredje ledd prøves ikke av stemmetallene. |
| 14 eneste | Utnevning til bistand utenfor statsrådet og handling på et medlems vegne. `Tilknytning`, `innenFullmakt` | Forutsett utnevning. Oppgi fast tilknytning, tillatte handlinger, konkret handling, hvem den skjer for og om oppgaven ligger utenfor statsrådet. | `bareEgetMedlem` viser at to handlinger innen samme fullmakt må gjelde samme medlem. Bytte av medlem, oppgave i statsrådet eller overskridelse av oppdraget er hver for seg nok til avslag. | Erstattet ferdige svar om rett medlem og delegasjon med identitet og en regel for handlinger. Rekkevidden av «utenfor statsrådet» i andre punktum er et tolkningsvalg. |

## Mistillit og støtte til tros- og livssynssamfunn

Se [Statsraad.lean](Grunnloven/Statsraad.lean), [Fullmakter.lean](Grunnloven/Fullmakter.lean)
og [tolkningene](TOLKNINGER.md#statsrådet-og-utøvende-myndighet).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
| --- | --- | --- | --- | --- |
| 15 første til tredje | Avskjedssøknad, innvilgelse og nødvendige forretninger. `måSøke`, `måInnvilge`, `driftTillatt` | Hvem vedtaket gjelder, levert søknad, faktisk fratreden og nødvendig sak. | `plikterVedMistillit` gjelder hvert berørt medlem. Kongens plikt forutsetter søknad, driftsbegrensningen gjelder allerede ved vedtaket. `bareEnAnnen` viser forskjellen fra samlet mistillit. | Lagt til `etterFratreden` og tilsvarende grense i simulatoren. Tredje ledds personkrets og sluttidspunkt er tolket. Ingen vurdering av andres handlinger i samme departement. |
| 16 eneste | Fri religionsutøvelse, folkekirken, lovregulering og støtte på lik linje. `likeVilkår`, `støttePåLikLinje` | Alle berørte samfunn, medlemstall og beløp i samme periode. | `nullregel` og `egetGrunnlag` viser at den gamle prøven godtar null til alle eller vilkårlige regler ved eget grunnlag. `utenStøtte` utelukker null til ett samfunn i den nye prøven. | Bare siste punktum prøves. Lik støtte ved likt medlemstall er en forsøkstolkning. Ingen kontroll av lik sats ved ulike medlemstall, religionsfriheten, kirkens særstilling eller lovkravet. |

## Anordninger, innkreving, forvaltning og benådning

Se [Fullmakter.lean](Grunnloven/Fullmakter.lean), [grensetestene](tester/Statsraad.lean)
og [tolkningene](TOLKNINGER.md#statsrådet-og-utøvende-myndighet).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 17 eneste | Gi og oppheve provisoriske anordninger. `kanGi`, `kanOppheve`, `anordning` | Saksområde, strid med Grunnloven eller lover gitt etter §§ 76–79, eksistens, oppheving og antall årlige storting som har trådt sammen. | `vilkårForAnordning` angir alle vilkårene. `opphevetFørUtløp` og `utløpt` utelukker fortsatt virkning ved oppheving eller økt teller. | Skilt oppheving fra utstedelse. Før kunne en opphevet anordning bestå prøven. Vi velger neste årlige sammentreden også mellom sesjoner. Virkningen av særskilt sammenkalling er åpen. |
| 18 eneste | Kongen lar i alminnelighet innkreve skatter og avgifter. `innkrevingsplikt` | Ordinært tilfelle, gjeldende pålegg fra Stortinget og om Kongen har sørget for innkreving. | `pliktOppfylt` krever tre ja. Uten innkreving i et ordinært tilfelle med pålegg blir svaret nei. | Erstattet implikasjonen som var sann også uten pålegg. Ingen vurdering uten pålegg eller utenfor hovedregelen. Åpent om forbeholdet gjelder hvem som krever inn. Ingen hjemmelskontroll. |
| 19 eneste | Kongens tilsyn med bruk og forvaltning av statens eiendommer og regalier. `forsvarligForvaltning` | Gjennomførbare tiltak innenfor Stortingets bestemmelser, nytte for hvert tiltak og faktisk valg. | `bedreAlternativ` utelukker et valg når et annet innenfor rammen gir større nytte. Flere kan være like gode. | Erstattet ferdig konklusjon om nytte med sammenligning. Åpent om også tiltak utenfor rammen skal sammenlignes. Prøver målet for tilsynet, ikke tilsynet selv eller disposisjonens gyldighet. |
| 20 første og andre | Kongens benådningsrett, domfeltes valg og særregel for Riksretten. `benådning`, `mottattNåde` | Avsagt dom og straffetype, behandling i statsrådet, sak anlagt av Stortinget for Riksretten, forslag, samtykkets rekkevidde og domfeltes valg. | Avslag fra domfelte endrer ikke adgangen. `riksrettKreverSamtykke` krever dekning for det aktuelle forslaget når `vern93` gjelder samme dom. | Skilt valg fra adgang og knyttet unntaket til idømt dødsstraff. Samtykkets form og tolkning er åpne. Ingen prøve av fullbyrdelse. |

## Utnevnelse og stillingsvern

Se [Fullmakter.lean](Grunnloven/Fullmakter.lean), [grensetestene](tester/Statsraad.lean)
og [tolkningene](TOLKNINGER.md#statsrådet-og-utøvende-myndighet).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 21 eneste | Valg og beskikkelse, lydighet og troskap, sivile embeter. `utnevnelse`, `forbudMotÅBekle` | Sivilt eller militært embete, Kongens avgjørelse, forutgående høring per `Embetssak`, prinsestatus mens embetet bekles. | `kreverRettHøring` utelukker at høring bare om en annen kandidat er nok. Selv ved riktig fremgangsmåte rammes en kongelig prins som bekler et sivilt embete. | Skilt prosedyre fra løpende forbud. Personkretsen står åpen. Ingen prøve av lydighet og troskap eller samlet vurdering med §§ 28, 31, 90 og 114. |
| 22 første til tredje | Avskjed, økonomiske følger, suspensjon, tiltale, forflytning og åremål. `avskjedUtenDom`, `suspensjonFulgtOpp`, `forflytningForbudtEtter22`, `åremål` | Gruppe, høring om denne avskjeden, alder og lovgrense, hvem som suspenderte, straks tiltalt, motvilje, dommerstatus og lovhjemmel. | `vernFørAldersgrensen` gir nøyaktig grense for andre embetsmenn med lovgrense. Høring om utnevnelse teller ikke ved avskjed. Suspensjon utløser krav om straks å reise tiltale. Dommere faller utenfor åremålsregelen. | Skilt tiltakene. Dagens plassering i særgruppen og forholdet til § 90 står åpne. Ingen prøve av neste stortings pensjonsavgjørelse, to tredjedeler av tidligere gasje i mellomtiden eller grunnlaget for dom. |

## Ordener og hoffet

Se [Fullmakter.lean](Grunnloven/Fullmakter.lean), [grensetestene](tester/Statsraad.lean)
og [tolkningene](TOLKNINGER.md#statsrådet-og-utøvende-myndighet).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 23 første og andre | Ordener, rang, tittel og privilegier. `orden`, `kunngjøringGjenstår`, `rangEllerTittelForbudt`, `ulovligOrdensfordel`, `beholderRangOgTittel`, `arveprivilegiumForbudt` | Tildeler, belønningsformål, offentlig kunngjøring per tildeling, tilknytning til embetet, ordensfordeler, stilling, avskjed i nåde og privilegiets art og arvelighet. | `tildelingUtenKunngjøring` skiller tildeling fra uoppfylt plikt. Fritak eller fortrinn alene rammes. Bare andre embetsmenn beholder rang og tittel etter denne regelen ved avskjed i nåde. | Skilt ut forbud som gjelder også uten orden. Prøvd begge unntakene for statsrådsmedlemmer og statssekretærer. Virkning før kunngjøring og eldre privilegier står åpne. |
| 24 eneste | Kongen velger og avskjediger etter eget omdømme. `hoffmyndighet` | Beslutningstaker, tilhørighet til hoffstat eller hoffbetjenter og type avgjørelse. | `grenseForHoffmyndighet` avgrenser fullmakten til Kongens valg og avskjed i begge grupper. | Erstattet «ved hoffet» med personkrets. En ekstern håndverker på slottet faller utenfor hvis vedkommende ikke tilhører noen av gruppene. Ingen prøve av skjønnet, delegasjon eller øvrige prosedyrekrav. |

## Forsvarsmakten og folkerettslige avtaler

Se [Lovdata, 03.11.2026](kilder/grunnloven_inventar.json) under
`PARAGRAF_25` og `PARAGRAF_26`, [Fullmakter.lean](Grunnloven/Fullmakter.lean),
[grensetestene](tester/Statsraad.lean) og [tolkningene](TOLKNINGER.md#statsrådet-og-utøvende-myndighet).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 25 første til sjette | Høyeste befaling, overlatelse, samtykke og lovgrunnlag. `kommandounntak`, `kreverSamtykke25`, `manglerLovgrunnlag25` | Alliert status, begrenset myndighet, samtidig norsk deltakelse i felles operasjon, størrelsesendring, utsending og dens vesentlige virkning, fremmed adgang, makt mot innbyggere og lovhjemmel. | `alliertAdgang` viser at unntaket i femte ledd lar tredje og fjerde stå urørt. Etter at norsk deltakelse er slutt, kan alliert adgang fortsatt være unntatt mens kommandounntaket faller bort. | Lagt til egne prøver for andre og sjette ledd. Ingen generell tillatelse. Første ledd om høyeste befaling, mobilisering, forsvarskrig og fredsslutning er ikke modellert. Hva som er begrenset kommando, står åpent. |
| 26 første og andre | Avtaleinngåelse og vilkår for binding. `avtalekrav`, `nyLovKreverSamtykke` | Særlig stor viktighet, grunnlovskrav om ny lov eller stortingsvedtak for iverksettelse og samtykke til avtalen. | `samtykkeMangler` viser nøyaktig når prøven feiler. Minst ett grunnlag foreligger og samtykke mangler. Alle tre grunnlag er prøvd alene. | Avgrenset prøven til andre ledd. Den avgjør verken inngåelse eller faktisk binding. Opphevelse av avtaler og sending og mottak av diplomatiske representanter er ikke modellert. |

## Møteplikt, foredrag og konstituering

Se [Lovdata, 03.11.2026](kilder/grunnloven_inventar.json) under
`PARAGRAF_27`–`PARAGRAF_29`, [Statsraad.lean](Grunnloven/Statsraad.lean),
[Fullmakter.lean](Grunnloven/Fullmakter.lean), [grensetestene](tester/Statsraad.lean)
og [tolkningene](TOLKNINGER.md#statsrådet-og-utøvende-myndighet).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 27 første | Nærvær og beslutningsdyktighet. `møtepliktOppfylt`, `beslutningsdyktig` | Medlemstall, oppmøte og om alle fraværende har lovlig forfall. | Fem av ti med lovlig forfall hos resten oppfyller møteplikten samlet, men `akkuratHalvparten` utelukker beslutning. Seks av ti kan oppfylle tallkravet selv ved pliktbrudd. | Skilt svarene i Lean og simulatoren. Hvem som uteblir og hva som gir lovlig forfall, avgjøres ikke. |
| 28 første | Foredrag, ekspedisjon og unntak. `foredrag` | Innstilling om embetsutnevnelse, viktighet, egentlig militær kommandosak, rekkevidden av Kongens unntak og fagstatsrådens lovlige forfall. | `unntakFraForedrag` viser at når plikten ellers gjelder, må både sakstypen og Kongens unntak dekke saken for at plikten skal falle bort. | Presisert inngangsvilkårene. Det står åpent hva som er viktig. Ekspedisjon i samsvar med beslutningen prøves ikke. |
| 29 første og andre | Stedfortreder og nødvendige plasser. `foredrag`, `mangler`, `måKonstituere` | Forfall som hindrer foredrag, oppmøte før konstituering, fast medlemstall og lovlig forfall ved fravær. | Ved seks av ti og fagstatsrådens lovlige forfall kan en annen statsråd måtte foredra selv om ingen ekstra plass trengs. `minsteTillegg` gir minste antall som når tallkravet. | Testet begge ledd sammen. Simulatoren prøver bare andre ledd. Ved for lavt oppmøte og minst ett ulovlig fravær står plikten åpen i modellen. |

## Protokoll, protest og underskrift

Se [Lovdata, 03.11.2026](kilder/grunnloven_inventar.json) under
`PARAGRAF_30`–`PARAGRAF_32`, [Fullmakter.lean](Grunnloven/Fullmakter.lean),
[Statsraad.lean](Grunnloven/Statsraad.lean), [Riket.lean](Grunnloven/Riket.lean)
og [grensetestene](tester/Statsraad.lean).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 30 første til tredje | Protokoll, råd og protest. `protokoll`, `protestert`, `protestpliktOppfylt` | Sakstype, statsrådets vedtak om hemmelighold, medlemmets vurdering av strid med statsformen eller rikets lover, kraftige motforestillinger og egen mening i protokollen. | `egenProtokoll` krever både rett sakstype og vedtak. `pliktUtenProtest` viser at plikten kan være oppfylt uten protest når medlemmet ikke ser rettsstrid. | Skilt protest fra pliktoppfyllelse. Andre ledds frie råd, Kongens lytteplikt og egen avgjørelse prøves ikke. Enighet etter ordlyden, ansvar og mulig tiltale holdes utenfor. |
| 31 første | Kontrasignatur ved Kongens utferdigelse. `kontrasignert`, `gyldig` | Militær kommandosak, statsministerens nærvær ved behandlingen, signaturrolle og øvrige gyldighetskrav. | `stedfortreder` tillater første tilstedeværende bare utenfor kommandosaker når statsministeren var borte. `kommandosak` krever den foredragende uansett nærvær. | Testet at rett rolle ikke oppveier svikt i øvrige krav. Simulatoren prøver rollen alene. Hvem som er først, må oppgis utenfra. |
| 32 første | Regjeringens beslutninger i Kongens fravær. `utferdiget` | Situasjonen forutsettes. To svar om Kongens navn og statsrådets underskrift. | `beggeFormkrav` viser at ingen av delene alene er nok. | Prøvd alle fire svarpar. Ingen slutning fra statsministerens fravær til Kongens fravær. Hvilke enkeltpersoner som må skrive under for statsrådet, står åpent. |

## Titler, rådssete, tap av arverett og dommer

Se [Lovdata, 03.11.2026](kilder/grunnloven_inventar.json) under
`PARAGRAF_34`–`PARAGRAF_37` og `PARAGRAF_30`, [Riket.lean](Grunnloven/Riket.lean),
[Arv.lean](Grunnloven/Arv.lean) og [grensetestene](tester/Arv.lean).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 34 første | Bestemmelser om titler. `tittelkrav` | Arverett og om Kongen har fastsatt bestemmelsen. | For en arveberettiget kreves kongelig fastsettelse. Uten arverett er implikasjonen alltid sann. | Prøvd også uten arverett. Da gir svaret ingen hjemmel. Verken tittelens innhold eller forholdet til § 23 avgjøres. |
| 35 første | Tronarvingens sete. `rettTilSete`, `rådssete` | Rollen som tronarving forutsettes. Fylte år, stemme og ansvar i denne rollen. | `seteUtenStemmeEllerAnsvar` krever minst 18 år og utelukker både stemme og ansvar. | Skilt retten fra deltakelsen. Prøvd 17 og 18 år. Setet gir ikke i seg selv medlemskap. Rådsplikten etter § 30 andre ledd står åpen. |
| 36 første og andre | Ekteskap og mottak av annen krone eller regjering. `taper`, `tapILinjen` | Arveberettiget prins eller prinsesse ved handlingen, manglende ekteskapstillatelse, mottak, kongelig samtykke, stemmer og direkte slektslinje. | `samtykkekrav` krever begge samtykker ved mottak. `tapIBarnetsGren` skiller barnet som bryter regelen og dets barn fra et søsken uten eget brudd. | Prøvd 75 og 76 av 114 og enstemmighet uten kongelig samtykke. Rettet simulatorens slutning om etterkommere. Tidspunkt for samtykke og eventuell gjenoppretting står åpne. |
| 37 første | Personlig ansvar. `rettDommer` | Kongelig prins eller prinsesse og personlig sak forutsettes. Er dommeren Kongen eller utpekt av ham i saken? | Ett av grunnlagene er nok. Uten begge grunnlag avvises dommeren. | Prøvd alle fire svarpar. Ingen test av arverett, faktisk ansvar, sakstype eller saksbehandling. |

## Innkalling og styre under mindreårighet

Se [Lovdata, 03.11.2026](kilder/grunnloven_inventar.json) under
`PARAGRAF_39`, `PARAGRAF_40`, `PARAGRAF_43` og `PARAGRAF_46`, samt
henvisningen i `PARAGRAF_48`. Se [Arv.lean](Grunnloven/Arv.lean),
[grensetestene](tester/Arv.lean) og [tolkningene](TOLKNINGER.md#arv-og-regentskap).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 39 første | Statsrådets straksinnkalling. `straksinnkalling`, `bruddPåStrakskrav` | Kongens død, tronfølgerens alder da og om innkalling skjedde straks, sent eller ennå ikke. | `innkallingsvilkår` viser at dødsfall og alder under 18 er nødvendige og tilstrekkelige for plikten. | Skiller nå plikt fra brudd. «Straks» vurderes utenfra. Ingen frist for selve møtet utledes. |
| 40 første | Statsrådets midlertidige styre. `underMindreårighet` | Alder nå, om Stortinget har møtt og anordnet regjeringen, samt hvem som valgte formyndere. | Under 18 fortsetter statsrådet så lenge ett av de to første stortingstrinnene mangler. `formynderstyre` gir alle vilkårene for overgang til formyndere. | Tidligere ga møte og ordning alene formynderstyre. Nå står resultatet åpent ved manglende eller feil valg etter begge trinn. Ingen prøving av styrets grunnlovsmessighet. § 48 viser til mellomstyret ved nyvalg. |
| 43 første | Stortinget velger formyndere. `rettValgorgan` | Valg foretatt av Stortinget, av andre eller ennå ikke foretatt. | `bareStortinget` utelukker formynderstyre i modellen ved valg av andre. | Egen kontroll av valgorganet. Valget alene beviser ikke at regjeringen er anordnet. Valgmåte og valgbarhet står åpne. |
| 46 første | Høyesteretts plikt til å sørge for innkalling. `høyesterett` | Situasjonen etter § 39, innkallingsstatus og hele uker fra dødsfallet. | `fireUker` krever plikt etter § 39, fortsatt uteblitt innkalling og minst fire uker. | Prøvd tre, fire og fem uker. Sen innkalling bryter straksplikten, men etterlater ingen ny innkalling i modellen. Friststart og virkningen av forsinkelse er tolkningsvalg. |

## Midlertidig utøver og regentens ed

Se [Lovdata, 03.11.2026](kilder/grunnloven_inventar.json) under
`PARAGRAF_41` og `PARAGRAF_44`, [Arv.lean](Grunnloven/Arv.lean),
[grensetestene](tester/Arv.lean) og [simulatoren](nettside/arv.html#panel-regent).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 41 eneste | Fravær, sykdom og rekkefølge. `behov`, `regent`, `førsteKlar`, `barnKlar` | Myndig konge, fravær fra riket, felt, hindrende sykdom, fast arverekkefølge, alder og øvrige hindringer. | `feltunntak` lar sykdom virke også i felt. `nærmestFørst` og `barnetsVilkår` krever myndighet og evne for den som overtar. Barnet må stå som nummer to. `rådetsVilkår` gir statsrådet når begge faller fra ved behov. | Rettet oversiktens «nærmeste myndige». Ingen leting etter neste voksne. Barnets faktiske evne er et tolkningsvalg. Prøvd begge forhindret og barn på 17 og 18 år. |
| 44 første til tredje | Skriftlig ed, oversendelse og fritak fra gjentakelse. `regented` | Utøver etter § 41, om denne personen har avlagt eden, og om Stortinget er samlet. Begge arverollene forutsettes å gjelde en prins eller prinsesse. | `edsplikt` avgrenser personkretsen. `edssted` gir Stortinget eller statsrådet med oversendelse til neste storting. `ingenGjentakelse` gjelder også ved nytt fravær. | Simulatoren viste alltid Stortinget i overskriften for begge arveroller. Nå prøves sted og tidligere ed per person. Ordlyden vises, men faktisk avleggelse, innhold og oversendelse kontrolleres ikke. |

## Regnskap, oppdragelse og nyvalg

Se [Lovdata, 03.11.2026](kilder/grunnloven_inventar.json) under
`PARAGRAF_45`, `PARAGRAF_47` og `PARAGRAF_48`, jf. `PARAGRAF_40`.
Se [Arv.lean](Grunnloven/Arv.lean) og [grensetestene](tester/Arv.lean).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 45 første | Formyndernes regnskap så snart statsstyrelsen opphører. `regnskapspliktOppfylt` | Opphør og status for regnskapet overfor kongen og Stortinget hver for seg. | `beggeMottakere` krever rettidig regnskap til begge etter opphør. Før det foreligger ingen forsømmelse etter denne testen. | Tidligere kunne to leveranser gi ja selv om én var sen. Skiller nå sen fra manglende levering. Hva som er tidsnok og hva regnskapet må inneholde, vurderes utenfra. |
| 47 første | Stortinget bør fastsette bestyrelsen av oppdragelsen. `børOrdneOppdragelse` | Alder, begge foreldres død og skriftlig bestemmelse om oppdragelsen fra hver av dem. | `vilkårForOppdragelse` krever alder under 18, begge døde og ingen slik bestemmelse. | Delte det felles svaret. Hver forelder kan alene avskjære anbefalingen. Prøver verken bindende virkning eller motstrid mellom bestemmelser. |
| 48 første | Stortinget skal velge ny konge eller dronning. Utøvende makt etter § 40 i mellomtiden. `stortingetMåVelge`, `nyvalg` | Utdødd kongestamme og utkåret tronfølger ved tronskiftet, deretter om Stortinget har valgt. | `mellomstyreVedNyvalg` gir statsrådet bare ved utdødd stamme uten utkåret etterfølger mens valget gjenstår. | La til fullført valg. Et møte alene avslutter ikke mellomstyret. Hvem som styrer etter valget og om valget er gyldig, prøves ikke. |

## Stortingsvalg

I [Valg.lean](Grunnloven/Valg.lean) gjelder `manntallsregler` regelverket.
`gjennomført` sammenstiller fem svar om ett valg. Et negativt svar på
samlekontrollen sier alene ingenting om hvilket krav som sviktet.

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 49 første og andre | Første ledd andre punktum om frie og hemmelige valg. `Gjennomføring.fritt`, `hemmelig`, `gjennomført` | Frihet og hemmelighold vurderes hver for seg. | Begge kreves. Ingen av dem kan oppveies av øvrige svar. | Behold som delkrav. Første punktum om lovgivende makt og andre ledd om lokalt selvstyre og lovregulering faller utenfor. |
| 50 første og andre | Statsborgerskap, alder i valgåret og lovvilkår ved bosted utenfor riket. `stemmerett` | Oppgi norsk statsborgerskap, fødselsår, året valgtinget holdes, bosted på valgdagen og utfallet av lovprøven. | `fyllerAtten` dekker en norsk borger bosatt i riket som fyller 18 i valgåret. Lovsvaret påvirker bare utenlandsbosatte og kan aldri erstatte alderskravet. | Behold årsberegningen. Ingen prøving av bostedsbegrepet, innholdet i loven eller manntallet. |
| 51 eneste | Regler om manntallsføring og innføring av stemmeberettigede fastsettes ved lov. `manntallsregler` | Vurder lovgrunnlaget for hvert emne. | `beggeEmnerKreves` viser at begge svar må være ja og at de sammen er nok for denne testen. | Skilt fra faktisk etterlevelse. Åpent hvor detaljert loven selv må være ved delegasjon. |
| 54 første til sjette | Ordinær rytme, endret valgting og omvalg. `ordinærtValg`, `kanEndreValgting`, `kanVedtaOmvalg` | År og måned, organ, stemmer eller samlingsmulighet, tiltak og varighet. Vurder hendelsen, virkningen for velgerne, nødvendighet og eventuell månedsfrist. | `alleMedlemmerTeller` gir 113–169 ja. `kongensUtsettelsesgrense` gir 1–7 dager når Stortinget ikke kan samles. Omvalg krever faktisk hindring. | Delt i tre prøver. Fristberegning står utenfor. I Storting.lean dekker `sitterIVervet` femte ledd og `omgjøringsforbud` et nyvalgt stortings omgjøring av et tidligere stortings omvalgsvedtak. Se forholdet til § 64 nedenfor. |
| 55 eneste | Valget følger den lovbestemte fremgangsmåten. `gjennomført` | `manntallsreglerFulgt` og `øvrigeFremgangsmåterFulgt` gjelder praksis. | Hvert avvik gir nei i samlekontrollen. | Behold eksterne vurderinger. Paragrafen gir ingen liste over fremgangsmåtene. Åpent hvilke avvik som påvirker gyldigheten. |
| 56 første og andre | Antall distrikter og lovgrunnlaget for grensene. `distrikter`, `distriktskrav` | Ett mandattall per faktisk distrikt i fast rekkefølge. | Listen må ha 19 elementer. | Behold antall som konstant. Uten identiteter kan testen ikke oppdage duplikater av distrikter eller prøve om grensene er fastsatt ved lov. |
| 57 første til femte | [`medlemstall`](Grunnloven/Grunnlovsendring.lean), `poengTideler`, `distriktskrav`. I [Valgoppgjor.lean](Grunnloven/Valgoppgjor.lean) `fordelDistrikter`, `fordelDistrikter_krav` | Innbyggertall og hele km² for poeng. I Valg.lean oppgis mandattall separat. | 169 seter, minst fire per distrikt. `direkteTotalt` gir 150 når ett trekkes fra hvert distrikt etter § 59. `fordelDistrikter_krav` beviser at fordelingen etter valgloven § 11-3, med rene oddetall og minstekravskorreksjon, gir 19 distrikter, 169 seter og minst fire i hvert. | I Valg.lean brukes poengene ikke til å fordele setene, og `flereFordelingerMulige` viser begrensningen. Valgoppgjor.lean fordeler setene etter valglovens metode, som Grunnloven overlater til lov. Fireårsrytmen prøves ikke. |
| 58 eneste | Særskilt valg for hver kommune. `Gjennomføring.særskiltPerKommune`, `gjennomført` | Brukeren vurderer kravet for alle berørte kommuner. | Nei stopper samlekontrollen. | Ingen kommuneliste eller kontroll av enkeltkommuner. Behold samlet svar så lenge slike data mangler. |
| 59 første til sjette | Direktevalg og utjevning. `direkte`, `fordel`, `kvalifisert`, `kanFåUtjevning`. I [Valgoppgjor.lean](Grunnloven/Valgoppgjor.lean) `direkteForParti`, `direkteTotalt150`, `beregnUtjevningskvoter`, `beregningStemmerKonstruktiv`, `utjevningskvoterSum19`, `fordelUtjevning`, `totalt169Mandater`, `komplettValgoppgjørMulig`, `ingenKvalifisererHeleValget` | Distriktsstemmer, loddrekkefølge og antall direktemandater. Nasjonalt kreves partistatus, listedekning, stemmetall og, i Valg.lean, separat beregnede mandattall. | `høyesteKvotient` gjelder hvert valg av vinner. `sperregrense` gir minste hele stemmetall. Selv ved 4 % kreves et underskudd i fjerde ledd. Det fulle oppgjøret gir 150 direktemandater og 19 utjevningsmandater, ett i hvert distrikt, til sammen 169. `komplettValgoppgjørMulig` gir et lovlig oppgjør når minst ett parti kvalifiserer, og `ingenKvalifisererHeleValget` gir motstrid når ingen gjør det. | Tilføyd underskuddsprøve. Omregningen følger valgloven § 11-7 femte ledd og plasseringen § 11-8, som femte ledd overlater til lov. Ved likhet etter vektet restkvotient brukes en fast rekkefølge i stedet for loddtrekning. Det forutsettes at listene ikke inngår i listeforbund, og at de har nok kandidater. |

### Når er en fare nok etter § 54?

Anta at en ekstraordinær hendelse truer stemmegivningen for en vesentlig
del av velgerne. Åtte dagers utsettelse er nødvendig, valgtinget avsluttes
innen månedsfristen og 113 stemmer for. Stortinget får ja i modellen.
Kongen i statsråd får nei selv om Stortinget ikke kan samles, fordi åtte
dager overskrider grensen i fjerde ledd. Dersom ingen faktisk ble hindret,
gir også prøven av omvalg nei (`fareAleneErIkkeNokTilOmvalg`).

### Hvem blir sittende ved omvalg?

I [Storting.lean](Grunnloven/Storting.lean) ga tidligere
`sitterIVervet false true` ja også til en representant som tapte
omvalget etter § 54. Ved ugyldighet etter § 64 ga prøven derimot nei
selv ved gjenvalg. Begge feil skyldtes at resultatet manglet.
Nå gir begge grunnlag fortsatt verv mens man venter. Etter endelig
godkjenning bruker vi utfallet for personen. Selve overgangsregelen
sier bare hvor lenge det gamle valget sikrer vervet.

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 61 eneste | Stemmerett som vilkår for valg. `valgbar`, `utenStemmerett` | Bruk svaret fra § 50 og oppgi stilling. | Uten stemmerett får alle nei. `stemmerettErIkkeNok` gir et moteksempel til den omvendte slutningen for en som fyller 18 i valgåret. | Prøven omfatter bare §§ 61–62. Valglovens øvrige vilkår står utenfor. |
| 62 første og andre | Forbud mot å stille og mot å møte. `kanStille`, `utenMøteforbud` | Én stilling på det aktuelle tidspunktet. | En statsråd med stemmerett består valgbarhetsprøven, men kan ikke møte som representant. `politiskLedelse` viser unntaket fra stillingsforbudet for statssekretærer og politiske rådgivere. | Endret navn fra `kanMøte`. En tjenestemann i utenrikstjenesten rammes bare av første ledd. Fravær av møteforbud gir ingen fullmakt. |
| 63 første til tredje | Listeføring, mottak og melding. `pliktTilÅFøresOpp`, `pliktTilÅMotta`, `pliktTilMelding` | Gyldig skriftlig reservasjon for den aktuelle listen og antall ulike distrikter der personen er valgt. | Ved ett distrikt kreves mottak. Fra to kreves også melding om hvilket valg som mottas. `meldingForutsetterValg` viser sammenhengen. | Presisert hvilken liste reservasjonen gjelder. Frister, formkrav, valg av distrikt og faktisk etterlevelse prøves ikke. |
| 64 første til tredje | Fullmakter, klage og ugyldighet. `avgjørFullmaktenesLovlighet`, `klageinstans`, `sitterIVervet` | Oppgi om klageren stilte liste ved valget, klagens gjenstand, grunnlag for omvalg, godkjenning og eventuelt gjenvalg. | Stortinget prøver lovligheten. `beggeKlagevilkår` krever både liste og klage på denne avgjørelsen for å peke ut Høyesterett. `vervVedOmvalg` gjelder alle tre organer og § 54. | Rettet begge prøver. Tildeling av fullmakter, lovbestemte klagegrunner og vilkår for ugyldighet står utenfor. Åpent hvilke mandater et delvis omvalg berører. |

### Hva viser mandattallene?

La 17 distrikter få ni seter hver. De to siste kan få åtte hver eller
henholdsvis sju og ni. Begge lister består `distriktskrav` uansett hvilke
poeng distriktene har. Kontroll av forholdsmessighet krever en egen
beregning etter § 57. Tilsvarende kan et parti med 400 av 10 000 stemmer
oppfylle tredje ledd i § 59 og likevel stå uten underskudd. Har partiet
allerede like mange direktevalgte som landsberegningen gir, svarer
`kanFåUtjevning` nei (`kvalifisertUtenUnderskudd`).

### Når blir svaret lagt inn på forhånd?

På `3890605` ga disse to kjøringene i navnerommet `Grunnloven.Valg` ulike svar.

```lean
#eval gjennomført ⟨true, true, true, true,  true⟩ -- true
#eval gjennomført ⟨true, true, true, false, true⟩ -- false
```

Bare `lovligGjennomføring` varierte. Forsøket viser avhengighet. Det blir
sirkelargumentasjon hvis brukeren må svare på om valget samlet er lovlig
for å få svar på det samme. Leser man feltet snevrere som etterlevelse av
øvrige lovbestemte prosedyrer, kan svaret begrunnes separat. Denne lesningen
er nå uttrykkelig valgt. `øvrigeReglerAvgjørNårRestenErOppfylt` beviser
begge utfallene for det presiserte feltet.

Det gamle `lovligManntall` kunne heller ikke skille to spørsmål. Tenk at
loven regulerer begge emner, men at valgmyndigheten bryter en slik regel.
Da svarer § 51-kontrollen ja og gjennomføringskontrollen nei, som vist i
`lovreguleringSikrerIkkeEtterlevelse`. Å regne praksis ved manntallsføringen
som del av § 55 er et tolkningsvalg. En snevrere lesning som avgrenser mot
forberedelser ville kreve en egen kontroll av denne praksisen.

## Representantene og Stortingets møter

Alle seks prøver ligger i [Storting.lean](Grunnloven/Storting.lean).
Grensetilfellene kjøres i [Valg.lean](tester/Valg.lean).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 65 første og andre | Reise fra Stortinget til hjemmet og tilbake i ferien. `feriereiseDekkes` | Rolle, eventuell innkalling og varigheten av én ferie. | Fra og med 14 dager for representanter. `ferieForVara` krever også innkalling for vara. | Tilføyd personkrets. Ordinære reiser til og fra Stortinget, godtgjørelse for deltakelse, lovgrunnlag og utbetaling fra statskassen står utenfor. |
| 66 eneste | Personlig heftelse og ansvar for ytrede meninger. `vernMotHeftelse`, `ansvarsvernUtenfor` | Vurder reise til eller fra Stortinget eller opphold der, om personen gripes i offentlig forbrytelse, og hvor meningen ble ytret. | `unntaketGjelderBareHeftelse` viser at unntaket i første punktum lar vernet i andre punktum stå. | Fjernet slutning til ansvar utenfor vernet. Åpent hvilke ytringer og forsamlinger som omfattes. Plikten til å følge vedtatt orden står utenfor. |
| 67 eneste | De valgte utgjør Stortinget. `rettSammensatt` | To fullstendige lister med samme personidentifikasjon ved konstituering. | `sammePersonerUtenDuplikater` gir entydig medlemskap i begge retninger. Rekkefølgen er fri. | Behold permutasjonskravet. Selv to tomme lister består. Antall etter § 57, valgprosessen og fullmaktene må prøves separat. |
| 68 eneste | Ordinært møtested og kunngjøring. `møtested`, `måBekjentgjøres` | Overordentlige omstendigheter og kongens valg av en annen by i riket på grunn av dem. | `kunngjøringsplikt` viser nøyaktig når unntaket utløser plikt. Ellers er hovedstaden møtested. | Presisert geografisk premiss. Første hverdag i oktober hvert år, betimelighet og virkningen av manglende kunngjøring prøves ikke. |
| 69 eneste | Kongens adgang til sammenkalling. `kanSammenkalle` | Er Stortinget samlet, og finner kongen sammenkalling nødvendig? | `vilkårForSammenkalling` krever nei på det første og ja på det andre. | Behold som adgang. Ingen plikt eller selvstendig prøving av nødvendighet. Åpent hva som regnes som samlet. |
| 71 eneste | Fire sammenhengende år. `iValgperioden`, `vervIPeriodenVedOmvalg` | Periodestart, årstrinn og for en berørt representant omvalgsgrunnlag og status. | `fireÅr` dekker alle årstrinn. `tapVedOmvalg` skiller ventetid fra tap innen samme periode. | Skilt periodens lengde fra den enkeltes verv. Ingen datoer, ny periode ved omvalg eller avgjørelse om ventetid utover periodens slutt. |

### Hva om en mening ytres utenfor forsamlingen?

På `75bdb9f` ga `kanHoldesAnsvarligUtenfor false` ja. Det samme
svaret kom enten det fantes et selvstendig ansvarsgrunnlag eller ikke.
§ 66 andre punktum gir ingen slik prøve. For et krav utenfor forsamlingene
gir modellen nå `vernet` for en mening ytret der og ellers `uavklart`.

### Kan en representant miste vervet i det andre året?

Med start på årstrinn 1 er årstrinn 2 innenfor perioden i begge tilfeller.
Mens omvalget avventes, sitter representanten fortsatt. Når tapet er
endelig godkjent, gir den samme prøven av vervet nei. Den gamle
`medlemI 1 2` ga ja i begge tilfeller. Ved gjenvalg teller modellen
fortsatt fra 1, slik at årstrinn 5 ligger utenfor det vurderte vervet.

## Riksvalgstyret og Stortingets arbeid

Se [Storting.lean](Grunnloven/Storting.lean), [Grunnlovsendring.lean](Grunnloven/Grunnlovsendring.lean)
og [grensetestene](tester/Valg.lean).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 72 første til åttende | Sammensetning, funksjonstid, oppnevning, fratreden og løsning. `gyldigSammensetning`, `fungerer`, `kanOppnevnes`, `blirSittende`, `gyldigLøsning` | Rolleantall, lederstatus, valgår, alle verv, kandidatur, egen anmodning, grunner, oppmøte og stemmer. Grovhet og nødvendighet vurderes utenfra. | `gyldigGirTreDommere` dekker nå også lederen og begge varagruppene. Valg i 2025 gir 2027–2030. Vara i folkevalgte organer utelukkes. Bare kandidatur til de tre angitte organene utløser fratreden. | Rettet personkrets og skilt grunnlag fra flertall. Én person per prøve. Ingen identitetskontroll, faktisk oppnevning etter hvert valg, kollektiv løsning eller kontroll av utfyllende lov. |
| 73 eneste | Ordinært møte og behandling av grunnlovsforslag. `ordinærtOppmøte`, `vedtaksført` | Tilstedeværende og sakstype. Medlemstallet følger § 57. | `ordinærGrense` gir 85–169. `oppmøtegrense` gir minst 113 ved grunnlovsforslag. | Lagt til ordinært krav. Ved grunnlovsforslag avviser først `tallkrav` oppmøte over 169. Utnevning av president, fem visepresidenter og to sekretærer står utenfor. |
| 74 første og andre | Åpning og deltakelse. `adgangEtterÅpning`, `statsrådKanDelta`, `statsrådKanStemme` | Åpning, åpne dører, tillatelse i saken og kongens nærvær. | `lukketKreverSamtykke` og `kongensNærværStanserDebatt` gjelder også statsministeren. Ingen stemmerett i denne rollen. | Koblet forbudet til deltakelse i debatten. Konstituering, tidspunkt, hvem som åpner, talens innhold og faktisk fremmøte prøves ikke. |
| 75 eneste, a–m | `Myndighet` navngir fullmakter. `innenSkattefrist`, `gyldigApanasje`, `kanInnkalles`, `antallRevisorer`, `regnskapIRettTid`, `kanVæreOmbud` | Vedtaksår, prøveår, fast eiendom, familierolle og embete, måneder fra bevilgningsårets slutt og medlemskap. | `skattUtløper` utelukker år to og senere for ett vedtak. Ingen fast eiendom i apanasjen. Kongen er unntatt fra innkalling. Fem revisorer, inntil seks måneder og ombud uten stortingsverv. | Avgrenset a til tidsgrense og presisert restgruppen i h. Ingen prøving av lovgivning, b–d, hoffstat, f–g, i, m eller øvrige oppgaver og prosedyrer i k–l. |

### Hvor mange må stemme for å løse et medlem fra vervet?

Tidligere besto én ja-stemme av én avgitt selv om bare én møtte.
Nå avviser `løsningKreverOppmøte` også 84 enstemmige fremmøtte.
Ved grov pliktkrenkelse uten egen anmodning og 85 fremmøtte holder
56 ja av 84 avgitte. Avgir alle 85 stemme, kreves 57. Med fremmøtte
som nevner ville begge tilfellene krevd 57. Ved egen anmodning uten
personlige grunner, men med grov pliktkrenkelse, holder 43 av 85 i
valgt lesning. Uten noe selvstendig grunnlag hjelper ikke enstemmighet.

### Hva viser skattefristen?

Et vedtak fra 2025 kan gjelde bare i 2025 selv om 2026 ligger innenfor
fristen. Den gamle prøven svarte likevel at skatten gjaldt i 2026.
For 2027 feiler fristprøven for 2025, mens et eget fornyelsesvedtak
fra 2026 består. Ikrafttredelse, kortere varighet og selve fornyelsen
må dokumenteres utenfor modellen.

## Lovgangen

Se [Lovgang.lean](Grunnloven/Lovgang.lean), [grensetestene](tester/Lovgang.lean)
og [simulatoren](nettside/lovgang.html). Hver prøve gjelder én lovbeslutning.
Ved merknader følger vi [Stortingets omtale av tredje behandling](https://www.stortinget.no/no/Stortinget-og-demokratiet/Arbeidet/Lovarbeidet/).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 76 alle tre | Forslagsrett, ny behandling og minst tre dager mellom behandlingene. `Behandling`, `forelegg` | Medlem eller regjeringen ved statsråd, første vedtak, antall dager, merknader og eventuelt tredje vedtak. | To dager i ett påkrevd mellomrom gir `forTidlig`. Etter tre dager gir avslag ved tredje behandling `henlagt`. | Skilt manglende forslagsrett fra nederlag ved første behandling. Ingen datoer, oppmøte eller stemmetall. |
| 77 eneste | To påfølgende bifall og oversendelse med anmodning om sanksjon. `vilkårForForeleggelse` | Andre behandling godkjenner første vedtak eller fastlegger merknadene som tredje behandling tar stilling til. | Ved tre dager i begge mellomrom gir vedtatte merknader `venter`. Uten merknader ignoreres tredje behandling. | Bifall til endret tekst er en tolkning. Korrekt oversendelse forutsettes. |
| 78 begge | Underskrift eller retur med erklæring. `steg`, `returBinder` | Svar og identitet på saken og det samlede stortinget. | Underskrift fra `venter` gir lov. Etter retur hjelper verken ny foreleggelse eller underskrift i samme åpne sesjon. | Behold sperren. Ingen kontroll av erklæringens ordlyd, kontrasignatur eller hva som utgjør en ny sak. |
| 79 eneste | Gjentatt vedtak og særlig begjæring. `unntak`, `utenSanksjon` | Påfølgende valg, antall mellomliggende storting, uendret tekst, avvikende vedtak og begjæring. | Uten sanksjon kreves foreleggelse, avslutning og alle fem vilkår, deriblant minst to mellomliggende storting. | Behold som betinget resultat. Historikken verifiseres ikke. To behandlinger i samme sesjon er utilstrekkelig. |
| 80 alle tre | Samling, innstilling, gjenopptakelse og kongens svar. `steg`, `regnesSomForkastetAvKongen` | Endelig avslutning og svar. | Ved avslutning teller taushet som kongelig avslag. `avsluttetSak` utelukker fortsatt venting etter foreleggelse. | Skilt kongelig avslag fra lovstatus. Siste hverdag i september beregnes ikke. Åpent når en innstilling er endelig. |
| 81 eneste | Kongens navn, rikets segl og fast formel. `kreverKongeligForm`, `formkrav` | Utfallet av lovgangen. | Bare `sanksjonert` utløser formkravet, også når historikken oppfyller § 79. | Unntaket tolkes som lov uten sanksjon. Ingen kontroll av dokumentet eller virkningen av formfeil. |

### Hva skiller avslagene?

Et forslag fra en representant kan falle ved første behandling. Tidligere
ga simulatoren «Ikke gyldig fremsatt». Nå gir `avslagVedFørsteBehandling`
utfallet `ikkeAntatt` selv med tilstrekkelig ventetid og senere underskrift
angitt i skjemaet.

Prøv «Vedtatt etter to valg (§ 79)». Både retur og taushet gir kongelig
avslag ved sesjonsslutt. Med to mellomliggende storting og resten av
vilkårene oppfylt blir beslutningen likevel lov (`forkastetAvKongenMenLov`).
Med ett mellomliggende storting blir den ikke lov. Ved underskrift blir
den lov i begge tilfeller, da med formkravet etter § 81.

## Opplysninger, offentlighet og Riksretten

Se [Storting.lean](Grunnloven/Storting.lean), [Domstoler.lean](Grunnloven/Domstoler.lean)
og [grensetestene](tester/StortingOgRiksrett.lean).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 82 eneste | Regjeringens meddelelsesplikt og statsrådsmedlemmers opplysninger. `bruddPåOpplysningsplikt` | Hvem la frem saken, hva mangler overfor Stortinget, eller hvem ga hvilken opplysning til hvem? | Mangler rammes i regjeringens egne saker. `bruddVedOpplysning` omfatter også villedende opplysninger til et stortingsorgan uten krav om egen sak. | Delt prøven etter punktum. Nødvendighet, uriktighet og villedning vurderes utenfra. Ingen automatisk ugyldighet eller riksrettssak. |
| 83 eneste | Stortingets adgang til å be Høyesterett om betenkning. `kanInnhenteBetenkning` | Er emnet juridisk? | Svaret gjengir klassifiseringen. | Behold med faste parter. Ingen plikt til å spørre eller konklusjon om svarplikt og bindende virkning. |
| 84 eneste | Åpne dører og trykt kunngjøring med unntak ved stemmeflertall. `vedtattUnntak`, `avvikUtenVedtak` | Fremmøtte, ja, avgitte og faktisk avvik for hvert krav. | 84 av 84 er utilstrekkelig ved 84 fremmøtte. 43 av 85 holder ved 85 fremmøtte. | Skilt vedtak fra gjennomføring. Åpent hvilke krav vedtaket omfatter og hva som teller som trykt kunngjøring. |
| 85 eneste | Lydighet mot en befaling med angitt hensikt. `forræderi` | Er befalingen fulgt, og er formålet å forstyrre Stortingets frihet og sikkerhet? | `beggeFormålKreves` utelukker en befaling rettet bare mot friheten. | Presisert mål og objekt. Samlet vern er en alternativ lesning. Ingen prøving av straffansvar. |
| 86 første til femte | Sak, instans, frist, sammensetning og videreføring. `riksrettssak`, `gyldigForeldelsesfrist`, `høyesterettsmedlemmer`, `sitterIRiksretten` | Rolle, Stortingets søksmål, rettsstrid, konstitusjonelt pliktbrudd, år, dommerliste, verv og saksstatus. | Utenfor de tre gruppene blir svaret nei. 14 år faller under minstekravet, 15 består. Fratreden alene avslutter ikke deltakelse. | Skilt grunnlagene i fjerde ledd. Lovreglene om påtale, sammensetning og saksbehandling i andre og femte ledd står utenfor. |

### Hva viser en stemmelikhet?

På `49d259f` ga `lukkedeDører 43 86` nei også om møtet faktisk ble
lukket. Med 86 til stede gir `vedtattUnntak` fortsatt nei, men nå
slår `avvikUtenVedtak` ut hvis dørene ble lukket. Ved åpne dører kan
det fortsatt foreligge et eget avvik ved manglende kunngjøring.

### Hva sier tallene om Riksretten?

`riksrettsdomKanAnkes` gjengir siste instans. `fristMonoton` gjelder
lengden av en lovbestemt frist og beregner ingen foreldelsesdato.
`elleveDommere` summerer seks valgte og fem fra Høyesterett. Selv en
tom liste oppfyller `høyestFem` og `bareFaste`. Prøven med sju navn
setter justitiarius først selv med kortest embetsalder, utelater en
midlertidig dommer og lar listeorden avgjøre siste plass ved likhet.
Den kontrollerer ikke hvem som faktisk leder retten.

`kanVelgesTilRiksretten` prøver bare de to uttrykkelige vervshindrene
for valgte medlemmer. `valgperiodeRiksretten` angir seks år for medlemmer
og stedfortredere uten å kontrollere et valg. Tidligere krevde begge
grupper i `sitterIRiksretten` at de hadde tatt sete. Nå kan en dommer
fra Høyesterett som allerede er medlem av Riksretten, fortsette etter
fratreden uten at vi også må oppgi at dommeren har tatt sete.

## Domstoler og menneskerettigheter

Se [Domstoler.lean](Grunnloven/Domstoler.lean), [Rettigheter.lean](Grunnloven/Rettigheter.lean)
og [Vern.lean](Grunnloven/Vern.lean).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 87 eneste | Alminnelige domstoler behandler og avgjør sivile saker og straffesaker. `Domstol`, `Sak`, `behandler` | Velg én av tre domstolstyper og én av to sakstyper. | Alle seks kombinasjoner gir ja. | Behold konstanten for sakstyper. Den skiller ikke behandling fra avgjørelse og fordeler ingen enkeltsak til en instans. |
| 88 første til tredje | Siste instans, lovbestemte begrensninger, sammensetning, alder og ankeforbud. `domKanAnkes`, `gyldigStørrelse`, `oppfyllerAlderskrav` | Oppgi hvilken domstol som avsa dommen, antall medlemmer i hver rolle og fylte år ved utnevnelsen. | Bare dom fra Høyesterett gir uttrykkelig nei til anke. Én justitiarius og 4–21 andre gir 5–22 medlemmer. En søker på 30 oppfyller alderskravet. | Avgrenset ankeprøven til dommer. Adgangen til å få en sak behandlet i Høyesterett er åpen. Fem medlemmer uten justitiarius er et moteksempel til at totalen er nok. Se også § 90. |
| 89 eneste | Rett og plikt til prøving i saker reist for domstolene. `pliktTilPrøving`, `målestokker`, `kanAnvendes` | Oppgi om sak er reist, type beslutning og vurdert motstrid ved anvendelse. | Pliktflagget gjengir saksvilkåret. For lov prøves grunnlovsstrid, for andre myndighetsbeslutninger også lovstrid. `målestokkSamsvar` viser samsvaret. | Behold adskilt. Retten har ingen egen variabel. Åpent hvordan relevans for saken skal uttrykkes. `ingenAbstraktPrøving` viser bare fravær av modellert plikt uten sak. |
| 90 første og andre | Utnevnelse, lovregulering og dommervern. `utnevnelseskrav`, `grunnlovenForbyrAvsetting`, `forflytningForbudtEtter90` | Forutsett en dommer omfattet av regelen. Oppgi hvem som utnevner, forutgående innstilling fra uavhengig råd, alder ved tiltaket, dom ved avsetting og motvilje ved forflytning. | `alderErIkkeNok` viser at manglende innstilling slår ut selv ved oppfylt alderskrav i § 88. `vernTil70` viser begge forbud før 70 når henholdsvis dom mangler og forflytningen er mot dommerens vilje. | Skilt motvilje fra manglende samtykke. Ingen prøving av nærmere lovregler, personkrets i tvilstilfeller eller positiv tillatelse fra fylte 70. |
| 91 eneste | Statens myndigheter skal sikre uavhengig administrasjon. `uavhengigAdministrasjon` | Vurder sikringen for hver av de tre alminnelige domstolstypene i § 87. | `treDomstolstyper` viser at alle tre svar må være positive. Svikt bare for lagmannsrettene er nok til å avkrefte vilkåret. | Avgrenset til typene i modellen. Verken organisering, uavhengighetskriterier eller rekkevidden utenfor § 87 avgjøres. |
| 92 eneste | Respekt og sikring. `myndighetsplikt` | Oppgi for én rettighet om den følger av Grunnloven eller en bindende menneskerettighetstraktat, og vurder respekt og sikring separat. | Hver kilde utløser begge krav. `respektAleneIkkeNok` utelukker respekt uten sikring når en kilde gjelder. | Uten noen kilde er implikasjonen sann uten å påvise oppfyllelse. Ukjent grunnlag må ikke settes til usant. Rekkevidde og traktatstatus avgjøres utenfor modellen. |
| 93 første til fjerde | Liv, forbud og verneplikter. `Handling`, `vern93` | Vurder respekt for liv, beskyttelse av liv, hvert forbud og tiltak mot hver kategori i fjerde ledd. | `forbudUavhengigAvTiltak` utelukker at tiltak oppveier en forbudt handling. `vernKreverTiltak` viser blant annet at tortur må motarbeides. | Lagt til selvstendig premiss for respekt for liv. `beskyttelseErIkkeRespekt` avviser et tilfelle som før besto uten noen av de seks handlingene. Statens ansvar for andres handlinger må vurderes særskilt. |
| 94 første til tredje | Frihetsberøvelse, domstolskontroll og ansvar. `frihet`, `lovgrunnlag` | Vurder hjemmel, fremgangsmåte, nødvendighet og forholdsmessighet. Velg rett kontrollkrav etter typen frihetsberøvelse. | `utenHjemmel` gir nei selv med ukjente svar ellers. Med fire ja bevarer `frihetAvhengerAvPrøving` alle tre svar på kontrollspørsmålet. | Presisert forskjellen mellom fremstilling og adgang til prøving i skjemaet. Tredje ledd om ansvar ved uberettiget arrest eller ulovlig fengsling er utelatt. |
| 95 første og andre | Lukket rettsmøte. `lukking`, `enten` | Vurder uavhengighet, upartiskhet, rimelig tid og rettferdighet samt nødvendighet av lukking for hvert av to hensyn. | Med fire ja viser `lukkingAvhengerAvGrunn` at ja og ukjent gir ja, mens nei og ukjent gir ukjent. `lukkingTrengerGrunn` avviser to nei. | Gjelder bare lukking. Adgang til avgjørelse, offentlighet ellers og myndighetenes sikring av domstolenes og dommernes uavhengighet og upartiskhet prøves ikke. |
| 96 første til tredje | Dom, straff, uskyld og avståelse. `straffekrav`, `avståelseForbudt` | Oppgi dom, hjemmel, straff, lovlig skyldbevis og behandling som uskyldig. Vurder verdienes art og tilknytning til straffbar handling separat. | `straffKreverHjemmel` går via dom. `domErIkkeBevispremiss` avviser at dom alene fritar fra uskyldskravet. `utenTilknytning` viser forbudet for begge verdityper. | Presisert at skyld må være bevist etter loven. Ingen tidslinje eller bevisvurdering. Unntaket gir ingen hjemmel. Åpent hvordan delvis tilknytning skal vurderes. |
| 97 eneste | Forbud mot tilbakevirkende kraft. `tilbakevirkning`, `prøv`, `motsatt` | Brukeren klassifiserer om tilbakevirkningen er forbudt, med ja, nei eller ukjent. | Ja gir brudd, nei gir oppfylt krav, ukjent forblir ukjent. `tilbakevirkningHindrerAnvendelse` viser at brudd sperrer anvendelse av lovbestemmelsen i § 89-modellen. | Behold skjønnet synlig. Verken klassifiseringen eller at sak er reist følger av beviset. Unngå å behandle ukjent som fravær av motstrid. |
| 98 første og andre | Likhet for loven og vern mot forskjellsbehandling. `likebehandling` | Oppgi om et menneske forskjellsbehandles, om forskjellen er saklig og om den er forholdsmessig. | `saklighetIkkeNok` avviser en saklig, men uforholdsmessig forskjell. `utenForskjell` viser at begge vurderingene er uten betydning når forskjellsbehandling er utelukket. | Avgrenset oversikten til andre ledd. Ingen sammenligning av personer eller lovanvendelse. Åpent hva første ledd krever selvstendig. |
| 100 første til sjette | Ytringsfrihet, ansvar, grenser, sensur, innsyn og offentlig samtale. `ytring`, `særvilkår`, `inngrepsvilkår` | Oppgi lovgrunnlag, klarhet, hensynenes vekt og avveiningen. For fjerde og femte ledd velges tiltak og aktuell grunn eller sted. | `ytringAleneIkkeNok` gir fire ja og samtidig nei til et forebyggende tiltak. `hjemmelAleneIkkeNok` og `særvilkårErIkkeHjemmel` skiller kravene. `uavklartHjemmel` bevarer ukjent ved oppfylt særvilkår. | Avgrenset skjemaet til tredje ledd og § 113. Første ledds prinsipp, ansvar etter andre ledd og tilretteleggingsplikten i sjette prøves ikke. Fjerde og femte er delprøver. Se [tolkningene](TOLKNINGER.md#menneskerettigheter). |
| 101 første og andre | Danne, slutte seg til og melde seg ut av foreninger. Fredelige forsamlinger og demonstrasjoner. `omfattetForening`, `omfattetForsamling`, `inngrepEtter101` | Klassifiser handlingen og foreningen. Vurder særskilt om møtet er fredelig. | `foreningUavhengigAvMøtet` viser at alle tre handlinger omfattes også når møtet faller utenfor andre ledd. | Presisert forskjellen mellom åpent inngrepsspørsmål og ingen vurdering. Åpent hvordan enkeltpersoners handlinger påvirker klassifiseringen av møtet. |
| 102 første og andre | Respekt for privatliv, familieliv, hjem og kommunikasjon. Husransakelse og personlig integritet. `rettTilRespekt`, `husransakelseTillatt`, `pliktIntegritet`, `brevvilkår` | Forutsett husransakelse og oppgi om tilfellet er kriminelt. For brevsensur oppgis sted, hjemmel og en egen vurdering av respekten for kommunikasjonen. | Utenfor kriminelle tilfeller gir modellen nei, ellers åpent. `åpentVedKrimineltTilfelle` viser at hjemmet fortsatt omfattes. `stedOgHjemmelIkkeNok` bevarer også ukjent svar. | `integritetErPlikt` viser bare at plikten er registrert hos statens myndigheter. Hvilke tiltak som kreves og om de er gjennomført, står åpent. Se [tolkningene](TOLKNINGER.md#menneskerettigheter). |
| 104 første til tredje | Menneskeverd, høring, vekt, barnets beste, integritet og utvikling. `Barnesak`, `bruddPåHøring`, `bruddPåVekting`, `bruddPåBarnetsBeste`, `vurder104` | Oppgi om spørsmålet gjelder barnet selv, om tiltaket berører barnet, om høringsretten er ivaretatt og om barnets beste er et grunnleggende hensyn. Vurder en uttrykt menings vekt ut fra alder og utvikling. | Før manglet en egen prøve av vekten. `hørtErIkkeNok` viser at feil vekting alene gir nei. `berørtUtenEgetSpørsmål` prøver andre ledd uavhengig av første. Ellers gir fravær av påvist brudd åpent. | Vi krever ingen uttalelse. Menneskeverd, integritet og tilrettelegging for utvikling med økonomisk, sosial og helsemessig trygghet, helst i egen familie, prøves ikke. `barnetsUtviklingErPlikt` viser bare at en statlig plikt er registrert. |
| 105 eneste | Full erstatning av statskassen. `omfattet105`, `erstatningskrav`, `oppfylt105` | Forutsett tvungen avståelse av egen eiendom. Oppgi statens tarv, offentlig bruk, full verdi og beløp fra statskassen og andre. | `utenfor105` skiller manglende virkeområde fra oppfyllelse. `fullErstatningOppfyller` krever begge vilkår og minst full verdi fra statskassen. `likeForAlleEiendommer` dekker rørlig og urørlig eiendom. | Før ga manglende krav ja, og kilden var ukjent. `totalsumIkkeNok` skiller 99 pluss 1 fra 100 fra statskassen. Se [tolkningene](TOLKNINGER.md#menneskerettigheter) om «bør» og hvem betalingen tilskrives. |
| 106 første og annet | Bevegelse og bostedsvalg i riket, utreise og adgang til riket. `rettTilBevegelse`, `rettTilBostedsvalg`, `unntakForUtreise`, `nektUtreiseTillatt`, `nektInnreiseTillatt` | Oppgi lovlig opphold for første ledd, grunn og nødvendighet for utreisenekt og norsk statsborgerskap for innreise. | `sammePersonkrets` knytter begge frihetene til lovlig opphold. `utreiseVidereEnnBevegelse` viser vern også uten slikt opphold. `statsborgerAlltidInn` utelukker innreisenekt for norske statsborgere. For andre gir `utlendingÅpent` åpent. | Før ga nødvendig nektelse for en angitt grunn ja. Nå avgrenser `unntakForUtreiseIff` unntaket til effektiv rettsforfølgelse eller avtjening av verneplikt. `unntakGirIkkeTillatelse` lar lovligheten stå åpen. Se [tolkningene](TOLKNINGER.md#menneskerettigheter) om flere grunner. |
| 108 eneste | Statens myndigheter skal legge til rette for det samiske folk som urfolk. `normer`, `SamiskOmråde`, `Formål108`, `dekker108` | Vurder om folket selv får mulighet til å sikre og utvikle henholdsvis språk, kultur og samfunnsliv. | `språkAleneIkkeNok` utelukker tiltak begrenset til språk. `ettHullErNok` viser at selv fem av seks kombinasjoner ikke er nok, uansett hvilken som svikter. | Før var begge formål samlet i ett premiss per område. Nå prøves de hver for seg. Tiltakenes tilstrekkelighet står åpen. `paragraf108BarePlikt` beskriver bare registeret og avgjør ingen individuelle krav. |
| 109 første og annet | Utdannelse for enhver, grunnleggende opplæring for barn og statens to plikter. `normer`, `rettTilGrunnleggendeOpplæring`, `oppfylt109AndreLedd`, `Opptaksregel` | Oppgi om personen er barn. Vurder adgang til videregående og like muligheter til høyere utdannelse hver for seg. I eksempelet er bare karakterer og opptaksprøve kvalifikasjoner. | `likeKvalifiserteLikePoeng` gjentar et vilkår i regelen. `likePoengUlikAdgang` viser at et separat bostedskrav kan skille like kvalifiserte søkere uansett poengregel. `bostedspoengBryterPoenglikhet` gjelder derimot selve poengberegningen. | Før antydet bevisnavnet like sjanser. Nå skilles poeng fra adgang. Kravene til opplæringens innhold og hvilke opptaksvilkår som er lovlige, står åpne. Se [tolkningene](TOLKNINGER.md#menneskerettigheter). |
| 110 første og annet | Statens myndigheter skal legge til rette for livsopphold ved arbeid eller næring. Offentlig støtte og ansattes medbestemmelse på egen arbeidsplass. `Livsopphold`, `oppfyltForPerson`, `rettTilStøtte`, `normer` | Oppgi arbeidsevne, tilrettelegging, faktisk jobb og evne til selvforsørgelse uavhengig. | `ingenJobbgaranti` gir en arbeidsdyktig person uten en bestemt jobb som omfattes av støtteretten selv med tilrettelegging. `støttevilkår` avgrenser grunnlaget. `medbestemmelseVedLov` kontrollerer bare registeret. | Før var fravær av jobbkrav lagt inn som konstant. Nå gjelder eksempelet faktisk arbeid. Krav på en bestemt jobb og støttenivå står åpne. Ansatte er ført inn ved siden av lovgiver. Se [tolkningene](TOLKNINGER.md#menneskerettigheter) om lovkravet. |
| 112 første til tredje | Enhvers miljørett, disponering av naturressurser, borgernes kunnskapsrett og statens tiltaksplikt. `miljøvilkår`, `vurder112`, `rettTilKunnskap`, `oppfyltTiltaksplikt` | Vurder helse, produksjonsevne og mangfold, betraktningens bredde, tidshorisont og vern av etterslekten. Oppgi emne, eventuell inngrepsfase og om iverksatte tiltak gjennomfører grunnsetningene. | `utenEtterslektenBrudd` gir nei i delprøven. `helseKanSvikte` skiller den fra dagens miljøvilkår. `kunnskapFørOgEtter` dekker begge faser. `iverksettingAleneIkkeNok` skiller handling fra innhold. | Før ga alle emner ja. Nå gir virkninger uten avklart tilknytning til et inngrep åpent, mens tilstand gir ja (`utenAngittFase`). `tiltaksplikt` kontrollerer bare registeret. Se [tolkningene](TOLKNINGER.md#menneskerettigheter) om «også» og kunnskapens formål. |
| 113 eneste | Myndighetenes inngrep overfor den enkelte krever grunnlag i lov. `vurder113`, `lovgrunnlag`, `frihet`, `ytring` | Klassifiser aktør, handling og adressat. Vurder lovgrunnlaget for det aktuelle inngrepet. | `virkeområde113` viser når hjemmelssvaret brukes. `utenHjemmel` gir nei i begge skjemaer ved kjent manglende hjemmel uansett øvrige svar. I `lovgrunnlagAleneIkkeNok` svikter fremgangsmåten og kravet til klarhet selv med hjemmel. | Skilt utenfor virkeområdet fra ukjent hjemmel. Skjemaene forutsetter fortsatt myndighetsinngrep overfor den enkelte. Beviset gjelder hvert skjema med dets egne opplysninger. Modellen tolker ikke hjemmelsloven. |

Beviset for § 97 forutsetter påvist brudd. Uten dette premisset ville
`decide (s .tilbakevirkning = ja)` gi `false` også ved `ukjent`.
`prøvingVedTilbakevirkning` lar derfor ukjent stå åpent før den toveis
testen i § 89. `sperreUtenPrøvingsplikt` viser at samme sperre kan
foreligge både før og etter at sak er reist.

## Embeter og myndighetsoverføring

Se [Riket.lean](Grunnloven/Riket.lean) og [tolkningene](TOLKNINGER.md#embeter-og-myndighetsoverføring).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 114 første a–d og annet | Statsborgerskap, språk, alternativ tilknytning og unntatte stillinger. `Stilling`, `embetskrav` | Klassifiser stillingen. Oppgi statsborgerskap, språk, fødested med foreldrenes statsborgerskap ved fødselen, tellende hele år i riket og eventuell naturalisasjon ved Stortinget. | `oppholdSomEnesteTilknytning` krever minst ti år i tillegg til statsborgerskap og språk når a, b og d faller bort i et ordinært embete. `unntakFraAlleKrav` fritar de oppregnede gruppene fra hele første ledd. | Erstattet fritt unntak med stillingskategori. Prøvd ni og ti år. Sammenlegging av oppholdsperioder står åpen. Ingen rett til utnevnelse utledes. |
| 115 første og annet | Samtykke til myndighetsoverføring og unntak for rent folkerettslig virkning. `overføring`, `tallkrav115` | Vurder virkningen for Norge, statlig beføyelse, formål, norsk tilslutning, saklig avgrensning og endringsmyndighet. Oppgi oppmøte og ja. | `utenfor115` avgrenser prøven. `ingenEndringsmyndighet` utelukker positivt svar ved endringsmyndighet. `endringInnenforPrøven` gir da manglende vilkår innenfor prøven. `minsteAntallJa115` gir 85 ja ved minste oppmøte. | Før kunne prøven gi ja uten statlig beføyelse. Nå gir det utenfor. `særskiltOppmøteAvgjør` prøver en svakere lesning av «bør». `stemmegrunnlagAvgjør` viser både følsomheten for nevneren og at det omvendte av `strengereEnnGrunnlovsendring` ikke holder. |

## Stiftelser, odel og eiendomsformer

Se [Riket.lean](Grunnloven/Riket.lean) og [tolkningene](TOLKNINGER.md#stiftelser-odel-og-eiendomsformer).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 116 eneste | Bruk av milde stiftelsers eiendommer til gagn for disse. `stiftelsesbruk` | Oppgi eieren, som forutsettes å være en mild stiftelse, om eiendommen brukes og hvilke stiftelser bruken gagner. | `annenStiftelseIkkeNok` viser at bruk som bare gagner en annen stiftelse, ikke oppfyller kravet. | Knyttet gagn til eier i stedet for å overlate koblingen til ett premiss. Samtidig gagn for andre godtas. Indirekte gagn står åpent. |
| 117 eneste, begge punktum | Forbud mot opphevelse og oppdrag om nærmere betingelser. `vern` | Vurder opphevelse for hver rett, også ved omfattende innskrenkninger. | `énOpphevelseNok` prøver alle fire kombinasjoner. Opphevelse av odelsretten alene eller åsetesretten alene bryter vernet. | Beholdt særskilt vern for hver rett. Avgrenset prøven til første punktum. Frist, formål og oppfyllelse av oppdraget i annet punktum er utenfor. |
| 118 eneste | Forbud mot opprettelse for ettertiden. `Eiendomsform`, `Handling`, `forbudtNyopprettelse` | Klassifiser formen og skill mellom tidligere opprettelse, senere opprettelse og ren videreføring. | `bareSenereOpprettelse` viser at forbudet rammer nøyaktig senere opprettelse av grevskap, baroni, stamhus eller fideikommiss. | Før avgjorde formen alene. Nå prøves alle 15 kombinasjoner. Grensen mellom omdanning og nyopprettelse står åpen. |

## Forsvarsplikt, flagg og sentralbank

Se [Riket.lean](Grunnloven/Riket.lean) og [tolkningene](TOLKNINGER.md#forsvarsplikt-flagg-og-sentralbank).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 119 første og andre | Alminnelig forsvarsplikt for en viss tid uten hensyn til fødsel eller formue. Lovbestemt anvendelse og begrensninger. `likPlikt` | Oppgi en pliktregel for borgere og begrunn hvilke øvrige vilkår som holdes faste. | `likhetUtenPlikt` viser at alle kan være fritatt. `pliktForSammeVilkår` viser at én pliktig er nok til å utlede plikt for hele gruppen ved lik behandling. | Gjorde øvrige vilkår til en egen parameter. Bare likhet i om plikten gjelder prøves. Hovedregel, varighet og lovskravet i andre ledd gjenstår. |
| 120 eneste | Flaggets form og farger bestemmes ved lov. `flaggkrav` | Vurder lovsformen for hvert kjennetegn. | `bareFargerIkkeNok` utelukker at det holder å fastsette bare fargene ved lov. | Beholdt begge krav. Hvor mye som kan overlates til forskrift, står åpent. |
| 120 a eneste | Norges Bank er landets sentralbank. `Bank`, `sentralbank` | Ingen inndata. Institusjonen er gitt i ordlyden. | Uttrykket har verdien `Bank.norgesBank` per definisjon. | Presiserte at konstanten bare navngir banken. Den prøver ingen faktisk ordning og sier ingenting om enerett til bestemte oppgaver. |

## Grunnlovsendring

Se [enkeltsaken](Grunnloven/Grunnlovsendring.lean), [selvendring](Grunnloven/Selvendring.lean)
og [tolkningene](TOLKNINGER.md#selvendring-av-121).

| § og ledd | Ordlyd og Lean-navn | Opplysninger eller vurderinger utenfra | Hva følger i modellen? | Avgrensning og tiltak |
|---|---|---|---|---|
| 121 første og andre | Forslag og avgjørelse på første til tredje storting i påfølgende valgperioder, trykt forslag, materielle skranker og to tredjedeler. Underskrifter og kunngjøring etter vedtak. `Endringssak.modellkrav`, `Endringssak.fulgtOpp`, `tillatt` | Samme sak, tidspunkter, oppmøte, stemmer, prinsipper og ånd. Bekreft begge kunngjøringene, begge underskriftene og oversendelsen hver for seg. | `ingenUtsattAvgjørelse` utelukker å hoppe over en valgperiode. `kunngjøringeneErUavhengige` viser at ingen av kunngjøringene erstatter den andre. `tilleggTilModellkrav` skiller rekkefølge fra strengt vern ved opprinnelig terskel. | La til egen kontroll av oppfølgingen og prøvde fristgrensene. 76 ja av 113 holder med avgitte stemmer som nevner, men ikke med 169 som nevner. Endringens omfang, vern av selve terskelen og ikrafttredelse står åpne. |
