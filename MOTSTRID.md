# Søket etter motstrid

Samlet oversikt over søket etter motstrid i Grunnloven: spørsmål 137 og
145–156 i [FUNN.md](FUNN.md), med Riksretts-hullene i spørsmål 140, 142 og 143
som bakgrunn. Oversikten danner grunnlaget for oversiktsartikkelen
(`nettside/artikkel.html`); ekstern innsending av [ARTIKKEL.md](ARTIKKEL.md)
krever eget klarsignal.

## Hva vi lette etter

Vi kaller en situasjon motstrid når hvert handlingsvalg bryter en regel,
også det å la være å handle. Det kan skje på tre måter: samme aktør både
plikter og er forbudt å gjøre det samme, to plikter kan ikke oppfylles
samtidig, eller alle valg fører til et regelbrudd. Fakta, tidspunkt og
tolkning holdes fast mens reglene sammenlignes. Før vi regner en konflikt
som uløst, prøver vi unntak, regler om forrang og å la være å handle.

Utgangspunktet er den registrerte grunnlovsteksten fra Lovdata, versjon
03.11.2026, uten hypotetiske endringer. Kandidatene ble rangert i
[KANDIDATER.md](KANDIDATER.md). Alle 15 er prøvd eller avsluttet.

**Hva et funn sier:** Under disse fakta og denne lesningen finnes ingen
lovlig handling i modellen. Det sier ikke at gjeldende rett er
selvmotsigende. Funnene bygger på ordlyden og forutsetningene i
[TOLKNINGER.md](TOLKNINGER.md). For 137 og 145 er lover, forarbeider,
rettspraksis (Høyesterett og EMD) og statsrettslig litteratur systematisk
gjennomgått i [RETTSKILDER.md](RETTSKILDER.md) og innarbeidet i
[artikkelutkastet](ARTIKKEL.md).

## Resultat

| Spørsmål | Paragrafer | Situasjon | Kategori | Løses av |
|---|---|---|---|---|
| [137](FUNN.md#137-kan-en-utsatt-utnevnelse-hindre-en-avgjørelse-i-tide) | §§ 90, 95 | Ingen dommer kan avgjøre saken innen rimelig tid uten innstilling | **Motstrid under faste fakta** | Plikten til å sikre domstolene oppfylt i forkant, eller en konstituert dommer under den snevre lesningen i 139 |
| [145](FUNN.md#145-hva-skjer-med-utjevningsmandatene-hvis-intet-parti-kvalifiserer) | §§ 57, 59 | Intet parti kvalifiserer til utjevning | **Motstrid under faste fakta** | Ingenting i Grunnloven |
| [148](FUNN.md#148-må-arvingen-bekjenne-seg-til-den-evangelisk-lutherske-religion) | §§ 4, 6, 16 | Arving uten evangelisk-luthersk tro | Motstrid under én lesning | § 4 som særregel |
| [149](FUNN.md#149-må-et-riksrettsmedlem-som-velges-til-stortinget-tre-ut-av-retten) | §§ 63, 86 | Riksrettsmedlem valgt til Stortinget | Motstrid under én lesning | Forbudet gjelder bare valget, eller fjerde ledd bare varigheten |
| [154](FUNN.md#154-må-en-embetsmann-adlyde-en-kontrasignert-befaling-som-strider-mot-grunnloven) | §§ 21, 30, 31 | Kontrasignert befaling som strider mot Grunnloven | Motstrid under én lesning | Konstitusjonen går foran kongen |
| [155](FUNN.md#155-må-lukkede-dører-i-stortinget-ha-hjemmel-i-lov) | §§ 84, 100 | Lukkede dører uten lov | Motstrid under én lesning og to plikter utenfra | § 84 som særregel, eller en lov |
| [146](FUNN.md#146-må-kongen-utnevne-riksrettens-valgte-dommere) | §§ 22, 86, 90 | Kongen må utnevne Riksrettens valgte | Hull under én lesning | Ingen motstrid |
| [147](FUNN.md#147-hvem-er-storting-når-valgtinget-slutter-i-oktober) | §§ 54, 68, 71 | Valgtinget slutter i oktober | Opphold uten storting | Ingen motstrid |
| [150](FUNN.md#150-kan-en-kandidat-som-utnevnes-til-høyesterett-bli-stående-på-listen) | §§ 62, 63 | Kandidat utnevnes til Høyesterett | Hull | Ingen motstrid |
| [151](FUNN.md#151-kan-tronarvingen-ha-sete-i-statsrådet-sammen-med-kongen) | §§ 12, 30, 35 | Tronarvingen og kongen i statsrådet | Tom regel under én lesning | Ingen motstrid |
| [152](FUNN.md#152-kan-riksvalgstyret-gjøre-høyesterett-inhabil-i-en-valgklage) | §§ 64, 72, 88, 95 | Inhabil Høyesterett i en valgklage | Hull | Ingen motstrid |
| [153](FUNN.md#153-kan-riksretten-dømme-en-representant-for-det-som-ble-sagt-i-stortinget) | §§ 66, 86 | Riksrettssak for ytringer i Stortinget | Innsnevring | Ingen motstrid |
| [156](FUNN.md#156-hvor-lenge-kan-en-tidligere-statsråd-stilles-for-riksretten) | § 86 | Foreldelse og fratreden | Hull under én lesning | Ingen motstrid |

Kandidat 12 (§§ 22 og 90), 14 (§§ 25 og 26) og 15 (§§ 20 og 93) ble
avsluttet uten eget spørsmål. Ingen av dem gir en plikt som kan kollidere.
Se [KANDIDATER.md](KANDIDATER.md).

## 1. Motstrid under faste fakta

Her trengs ingen omstridt lesning. Det holder at fakta er som beskrevet.
Begge funnene avhenger av forhold Grunnloven ikke styrer selv: når et råd
gir innstilling, hvor mange dommere som finnes, og hvordan velgerne
stemmer.

**137. Utsatt utnevnelse.** Etter § 95 har enhver rett til å få saken
avgjort innen rimelig tid. Etter § 90 utnevnes dommere etter innstilling.
Mangler både innstilling og en annen dommer når fristen løper ut, bryter
hvert valg en regel: å utnevne uten innstilling bryter § 90, og å vente
bryter § 95. `rimeligTidMulig` i [Dommervalg.lean](Grunnloven/Dommervalg.lean)
viser at saken kan avgjøres i tide nøyaktig når en annen dommer er
tilgjengelig, eller høring og innstilling foreligger innen fristen. Fristen
på 30 dager er en forutsetning. Etter §§ 91 og 95 andre ledd skal staten
sikre domstolene. Plikten må altså oppfylles før saken står fast.
[Spørsmål 139](FUNN.md#139-kan-en-konstituert-dommer-fylle-hullet-før-fristen)
viser at en konstituert dommer med vern i loven løser situasjonen hvis
«dommere» i § 90 bare gjelder fast utnevnte.

**145. Intet parti kvalifiserer.** Etter § 57 skal det velges 169
representanter. Etter § 59 skal hvert distrikt ha ett utjevningsmandat, men
bare partier med liste i alle distrikter og minst 4 % av stemmene kan få
det. Får intet parti det, bryter hvert valg en regel: tom plass, direktemandat,
mandat til et parti som ikke kvalifiserer, eller mandat til et parti uten
underskudd. `ingenKvalifiserer` i [Valg.lean](Grunnloven/Valg.lean) viser
dette. `utjevningMulig` gjelder én plass. Når de kvalifiserte partienes landstall
samlet overstiger direktemandatene deres med 19, har minst ett av dem
underskudd.

Tidligere dekket beviset bare én plass under en forutsetning om
landstallene, ikke hele valgoppgjøret. Det forbeholdet er nå løftet i
modellen. [Valgoppgjor.lean](Grunnloven/Valgoppgjor.lean) regner ut hele
oppgjøret over alle 19 distrikter og 169 mandater: fordeling på distrikter
(`fordelDistrikter`), 150 direktemandater (`direkteTotalt150`), landsberegning
med omregning etter valgloven § 11-7 femte ledd (`beregnUtjevningskvoter`,
`utjevningskvoterSum19`) og plassering i distriktene etter § 11-8
(`fordelUtjevning`, `utjevningPerDistrikt`, `totalt169Mandater`). Forutsetningen om landstallene
følger nå av beregningen (`beregningStemmerKonstruktiv`).
`komplettValgoppgjørMulig` viser at et fullstendig, lovlig oppgjør finnes
når minst ett parti kvalifiserer, og `ingenKvalifisererHeleValget` viser at
hvert fullstendige oppgjør bryter en regel når ingen gjør det.

Plasseringen i distriktene følger av valgloven, ikke av Grunnloven. § 59
femte ledd overlater den til lov. Motstriden avhenger ikke av den: når
ingen kvalifiserer, finnes ingen lovlig mottaker uansett hvilket distrikt
plassen står i.
Vi finner ingen uttrykkelig reserveregel i §§ 57 og 59, og omvalg etter § 54 forutsetter at
velgere er hindret. Situasjonen kan oppstå ved et svært oppsplittet valg (for eksempel 26 like
store partier), eller dersom ingen registrerte partier stiller liste i alle
distrikter; ingen bestemmelse utelukker dette.

Funn 145 er det sterkeste i søket. Det avhenger bare av stemmetallene og av
hvordan landstallet beregnes, og beregningen er nå modellert etter valgloven
§ 11-7. Funn 137 avhenger i tillegg av en fastsatt
frist, av at bare en utnevnt dommer kan avgjøre saken
([spørsmål 134](FUNN.md#134-kan-en-utpeking-bøte-på-en-manglende-innstilling)),
og av lesningen av «dommere».

## 2. Motstrid under én lesning

Her finnes en lovlig vei under den lesningen vi regner som nærliggende.
Motstriden oppstår bare under den andre. Lean viser hvilken lesning som
gir motstrid, ikke hvilken som er riktig.

| Spørsmål | Lesningen som gir motstrid | Den nærliggende lesningen | Lean |
|---|---|---|---|
| 148 | § 16 gjelder fullt også for monarken | § 4 er en særregel for monarken | `ingenVeiUtenTro`, `arvingensVei` i [Riket.lean](Grunnloven/Riket.lean) |
| 149 | Forbudet i § 86 tredje ledd varer, og fjerde ledd forbyr å tre ut | «Velges» gjelder selve valget, og fjerde ledd gjelder at perioden utløper | `medlemsvalg` i [Riksrettsvern.lean](Grunnloven/Riksrettsvern.lean) |
| 154 | Lydighet mot konstitusjonen og mot kongen er sideordnet i § 21 | Konstitusjonen går først | `sideordnetMotstrid`, `lydighetsvalg` i [Fullmakter.lean](Grunnloven/Fullmakter.lean) |
| 155 | § 100 krever lov også for lukkede dører i Stortinget | § 84 er en særregel for Stortingets forhandlinger | `lukkingKreverLov`, `muligMedInnsynsrett` i [Storting.lean](Grunnloven/Storting.lean) |

**148.** Grunnloven har ingen regel om å frasi seg kronen. Veiene ut av
arvefølgen etter § 36 er selv forbudt, og veien etter § 11 går gjennom tiden
som monark. Under særregelen er bekjennelsen den eneste lovlige veien.

**149.** Å nekte valget bryter alltid § 63. Gjelder begge de strenge
lesningene, bryter både å bli sittende og å tre ut en regel. Under den
nærliggende lesningen er begge lovlige, og et medlem av anklageren kan da
dømme i saken med mindre § 95 eller loven etter § 86 femte ledd hindrer det.

**154.** § 30 lar et statsrådsmedlem både protestere og kontrasignere.
Dermed kan en befaling være formelt gyldig og likevel stride mot
Grunnloven. Under sideordnede plikter bryter både å adlyde og å nekte en
plikt. § 85, «innskrenket» i § 1 og rekkefølgen i § 21 taler for at
konstitusjonen går først.

**155.** Motstriden krever i tillegg to plikter fra
[spørsmål 100](FUNN.md#100-er-lukkede-dører-nok): å drøfte nå og å holde
innholdet hemmelig. De følger ikke av Grunnloven alene. Uten dem gjør
lovkravet bare adgangen i § 84 tom til en lov gir hjemmel.

## 3. Hull og tomme regler

Her har hver aktør en lovlig vei, men en regel kan miste virkning, eller
en oppgave kan bli umulig å utføre. Det vanligste lovlige valget er å la
være å handle. Det er lovlig fordi den andre regelen gir en rett eller en
adgang, ikke en plikt.

- **Riksretten (140, 142, 143, 146, 156).** Under fast sammensetning etter § 86
  tredje ledd kan justitiarius aldri stilles for Riksretten (140), og ett
  inhabilt medlem fra Høyesterett kan stanse enhver sak (143). Bestemmes
  kretsen ved anlegget, stenger fratreden for tiltale uansett foreldelsesfrist
  (156), men åpner for tiltale av justitiarius (142). Under den vide
  lesningen av «dommere» kan Kongen stanse Stortingets valg ved å la være å
  utnevne (146). Stortinget har ingen plikt til å anlegge sak, så ingen av
  disse er motstrid.
- **Stortinget (147, 150, 152, 153).** Et utsatt valgting gir dager uten
  storting (147). En representant kan bli høyesterettsdommer, selv om en
  dommer ikke kan stille til valg (150). Stortinget og lovgiveren kan
  sammen gjøre Høyesterett for liten til å avgjøre en valgklage (152).
  § 66 snevrer inn hva Riksretten kan dømme representantene for (153).
- **Statsrådet (151).** Gjelder § 12 tredje ledd også kongen, uten særregel,
  blir tronarvingens rett i § 35 tom i det vanlige tilfellet der arvingen er
  kongens barn.

## Mønstre

1. **Rettigheter og adganger løser de fleste kandidatene.** I 146, 150, 151,
   153, 156 og kandidatene 14 og 15 er den ene siden en rett eller en adgang.
   Aktøren kan alltid la være å bruke den. Motstrid krever to plikter, eller
   en plikt og et forbud.
2. **Særregler løser lesningene.** I 148, 151 og 155 forsvinner problemet når
   den spesielle regelen går foran den generelle. Det er også den
   nærliggende lesningen i hvert tilfelle.
3. **Motstrid under faste fakta oppstår der en resultatplikt møter et
   prosedyrekrav uten reserveregel.** § 95 krever avgjørelse i tide, § 90
   krever innstilling. § 57 krever 169 representanter, § 59 krever et
   kvalifisert parti. Ingen av paragrafene sier hva som skjer når kravet ikke
   kan oppfylles.
4. **§ 86 bærer de fleste hullene.** Sju av spørsmålene gjelder Riksretten.
   Hvor mange som blir hull, avhenger av om sammensetningen i tredje ledd er
   fast, og om kretsen i første ledd bestemmes ved handlingen eller ved
   anlegget.

## Hvordan funnene er bevist

Hvert spørsmål har en Lean-modell av de relevante leddene, et teorem som
karakteriserer når et lovlig valg finnes, og en test med konkrete tall eller
datoer. Teoremene er formulert som «det finnes et lovlig valg nøyaktig når
…», så de viser både motstriden og hva som løser den. Kjernebevisene bruker
ingen egne aksiomer og ingen `sorry`. `#print axioms` viser bare
standardaksiomene `propext`, `Classical.choice` og `Quot.sound` (eller færre).

Modellen avgjør ikke hvilken lesning som er riktig, hva som strider mot
Grunnloven i et konkret tilfelle, eller om noen kan straffes. Fristen i 137
er en forutsetning. Beregningen av landstallet i 145 er en forutsetning i
[Valg.lean](Grunnloven/Valg.lean), men regnes ut etter valgloven § 11-7 i
[Valgoppgjor.lean](Grunnloven/Valgoppgjor.lean). Der er det valglovens
ordning, ikke Grunnlovens tekst alene, som er lagt til grunn.

| Spørsmål | Test |
|---|---|
| 137, 146, 148–154, 156 | [tester/Arv.lean](tester/Arv.lean) |
| 145, 147 | [tester/Valg.lean](tester/Valg.lean), [tester/Valgoppgjor.lean](tester/Valgoppgjor.lean) |
| 155 | [tester/StortingOgRiksrett.lean](tester/StortingOgRiksrett.lean) |

Kjør `node tester/kontroller.cjs` fra prosjektroten for full kontroll, eller
`lake env lean tester/Arv.lean` for de fleste testene over.

## Til artikkelutkastet

Forslag til oppbygging:

1. Spørsmålet: Kan Grunnloven sette noen i en situasjon der hvert valg er
   ulovlig? Hvorfor en maskinkontrollert modell egner seg til å lete.
2. Metoden: hva som regnes som motstrid, faste fakta og lesninger, å la være
   å handle, og skillet mellom modell og gjeldende rett.
3. Hovedfunnet: utjevningsmandatene (145), med eksempelet med 26 partier.
4. Det andre funnet under faste fakta: frist og innstilling (137).
5. Fire lesninger som ville gi motstrid, og hvorfor vi avviser dem.
6. Hullene i Riksretten.
7. Mønstrene og begrensningene.

Den rettsvitenskapelige gjennomgangen av rettspraksis og statsrettslig
litteratur for 137 og 145 står nå i [RETTSKILDER.md](RETTSKILDER.md), og
modellen for valgoppgjøret er kontrollert mot Valgdirektoratets offisielle
oppgjør for alle fem stortingsvalgene 2009–2025 i
[Valgdata.lean](Grunnloven/Valgdata.lean). Oversiktsartikkelen er publisert på
nettsiden (`nettside/artikkel.html`); eventuell ekstern innsending av
[ARTIKKEL.md](ARTIKKEL.md) krever eget klarsignal. I
[Lovlag.lean](Grunnloven/Lovlag.lean) utleder strukturelt direkte fra
`Valgoppgjor.GyldigValgoppgjør` og § 59 at ingen lovfestet oppgjørsregel kan
omgå § 59 første eller tredje ledd for å løse funn 145
(`ingenGrunnlovsmessigOppgjørsregelLøser145`,
`reserveregelUtenSperre_bryter_59`, `omgjørUtjevningTilDirekte_bryter_59`,
`reserveregelBryterGrunnloven_strukturelt`).
