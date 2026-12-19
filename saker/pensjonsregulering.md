# Eksempelsak: endret regulering av løpende pensjon (§ 97)

Fiktiv sak til milepæl 11. Personen, pensjonsordningen og beleggene er
oppdiktet. Rammen ligner saken i Høyesteretts dom HR-2016-389-A, slik at en
leser kan prøve analogien og se hvor den svikter.

Saken er dokumentert før grensesnittet ble bygd. Samme sak ligger som data i
[`nettside/sakdata.js`](../nettside/sakdata.js) og åpnes i
[`nettside/sak.html`](../nettside/sak.html).

## Problemstilling

Er det i strid med Grunnloven § 97 å la en ny og mindre gunstig
reguleringsregel gjelde for As løpende alderspensjon?

## Tidslinje

| Dato | Hendelse | Status | Belegg |
|---|---|---|---|
| 1981-09-01 | A blir ansatt i offentlig tjeneste og medlem av en lovfestet tjenestepensjonsordning. A betaler 2 prosent av lønnen i innskudd. | dokumentert | b1 |
| 1981-09-01 | Pensjonsloven sier at rettigheter etter loven kan endres eller innskrenkes ved senere lov. | dokumentert | b2 |
| 2004-01-15 | En offentlig utredning foreslår at løpende pensjoner ikke lenger skal følge lønnsveksten fullt ut. | dokumentert | b2 |
| 2010-03-01 | A får alderspensjon: 66 prosent av den til enhver tid gjeldende lønnen i stillingen. | dokumentert | b1 |
| 2011-01-01 | Lovendring: løpende pensjoner reguleres med lønnsveksten fratrukket 0,75 prosent. | dokumentert | b2 |
| 2013-05-01 | Pensjonen reguleres etter den nye regelen. A klager og viser til § 97. | dokumentert | b3 |
| 2013-05-01 | A anslår tapet til 900 000 kroner i nåverdi, ordningen til 400 000 kroner. | omstridt | b4 |
| – | Om A har innrettet seg økonomisk i tillit til den gamle reguleringen. | ukjent | – |

## Belegg

| Id | Belegg | Fil |
|---|---|---|
| b1 | Pensjonsbevis 2010 (fiktivt) | [pensjonsbevis-2010.md](pensjonist-a/pensjonsbevis-2010.md) |
| b2 | Lovtekst og forarbeider (fiktiv gjengivelse) | [lov-og-forarbeider.md](pensjonist-a/lov-og-forarbeider.md) |
| b3 | Reguleringsvedtak og klage 2013 (fiktive) | [vedtak-og-klage-2013.md](pensjonist-a/vedtak-og-klage-2013.md) |
| b4 | Tapsberegninger fra begge parter (fiktive) | [tapsberegninger.md](pensjonist-a/tapsberegninger.md) |
| b5 | HR-2016-389-A | [domstol.no](https://www.domstol.no/globalassets/upload/hret/avgjorelser/2016/avgjorelser-februar-2016/sak2015-1740.pdf), lokal kopi [sak2015-1740.pdf](../kilder/rettspraksis/sak2015-1740.pdf) |

## Kilde og kontroll

- **Dom:** Høyesteretts dom 19. februar 2016, HR-2016-389-A (sak nr.
  2015/1740), Carl-Ivar Hagen mot staten v/Statens pensjonskasse. Enstemmig.
  Ny regulering av løpende stortingspensjon strider ikke mot § 97
  (avsnitt 116) eller EMK P1-1 (avsnitt 126).
- **Lokal kopi:** `kilder/rettspraksis/sak2015-1740.pdf`, SHA-256
  `fb02f609f72ee4fda38e6e196cf2d3bd59a1f3a5d9bb28a73b73c3dfbedef33c`, hentet
  2026-12-19. Teksten i `sak2015-1740.txt` er trukket ut med
  `pdftotext -enc UTF-8 -layout`.
- **Kontroll:** `tester/kontroller.cjs` krever at hvert sitat i
  `nettside/sakdata.js` står ordrett i teksten, innenfor det avsnittet det
  tilskrives.

### Avsnitt 64–67: inngang til tidligere praksis

| Avsnitt | Innhold |
|---|---|
| 64 | Strukturkvotedommen (Rt. 2013 s. 1345) er siste plenumsdom som drøfter tilbakevirkning i full bredde. Retten trekker også ut eldre dommer. |
| 65 | Borthen (Rt. 1996 s. 1415): forbudet retter seg mot «særlig urimelig eller urettferdig tilbakevirkning» på trygdeområdet. |
| 66 | Normen «klart urimelig eller urettferdig» og momentene: hvilke rettigheter inngrepet gjelder, grunnlaget for forventningene, om inngrepet er plutselig og betydelig, og om byrdene rammer noen særlig hardt. Lovgivers spillerom er vesentlig. |
| 67 | Thunheim (Rt. 1996 s. 1440) bygger på samme norm for tilleggspensjon. |

### Rettens konkrete vurdering (avsnitt 88–116)

| Moment | Høyesteretts vurdering for Hagen | Avsnitt |
|---|---|---|
| Tilbakevirkningselementet | Endringen gjelder utøvelsen av en etablert posisjon. Elementet er «lite fremtredende». | 76, 87, 115 |
| Rettighetens art | Statspensjon nært knyttet til arbeidsforholdet har sterkere vern enn trygd. | 85–86, 99 |
| Grunnlaget for forventningene | Reguleringen fulgte av lov med forbehold om endring, ikke av avtale. | 99–105 |
| Plutselig eller varslet | Varslet gjennom utredninger fra 2001. Ikke «brått og uventet». | 97–98 |
| Tapets størrelse | Merkbart, 600 000 til 1,3 millioner kroner. Gradvis virkning. Retten til pensjon består. | 91–96 |
| Fordelingen av byrdene | Omleggingen slår ikke sterkere ut for gruppen enn for pensjonister ellers. | 92–93 |
| Samfunnsmessige hensyn | Bærekraft og likebehandling veier tungt. Besparelsen vurderes ikke isolert. | 106–112 |
| Normvalg | Borthen-normen, «relativ, fleksibel og skjønnsmessig». Mindretallet i strukturkvotedommen brukte «sterke samfunnsmessige hensyn». | 72, 87 |

## Argumenter og forskjeller fra dommen

For hvert moment viser siden ett argument for og ett mot brudd, hver med
domsavsnitt. Eksempelsaken har samme verdi som dommen på alle sju momenter,
men tapet er omstridt. Analogien er derfor sterk, men ikke fullstendig.

**Ukjent variant.** Ett faktum er endret: utredningen i 2004 finnes ikke, og
lovendringen kom brått. Momentet «Plutselig eller varslet» skiller seg da fra
dommen (avsnitt 98). Brukeren har ikke vurdert § 97 på nytt, så vurderingen
står som ukjent.

## Forventede utfall

Lean-modellen bruker bare brukerens vurdering av om anvendelsen er forbudt
tilbakevirkning. Tidslinje, belegg, momenter og normvalg brukes ikke av
modellen (`faktaBrukesIkke` i [Saksnotat.lean](../Grunnloven/Saksnotat.lean)).

| Vurdering (forbudt tilbakevirkning?) | Sak for domstolen | Prøvingsplikt etter § 89 | Tillater § 97 anvendelsen? |
|---|---|---|---|
| ja | ja | ja | nei |
| ja | nei | nei | nei |
| nei | ja | ja | ja |
| nei | nei | nei | ja |
| ukjent | ja | ja | ukjent |
| ukjent | nei | nei | ukjent |

Et søksmål endrer bare prøvingsplikten, aldri vurderingen etter § 97
(`søksmålEndrerIkkeVurderingen`). Teoremet `seksUtfall` beviser tabellen.

- **Eksempelsaken** har vurderingen nei. Forventet: § 97 tillater anvendelsen,
  med og uten søksmål. Merking: tolkningsavhengig (følger analogien og
  Borthen-normen) og formelt bevist (slutningen fra vurderingen).
- **Den ukjente varianten** har vurderingen ukjent. Forventet: ukjent, med og
  uten søksmål. Forskjellen fra dommen er nøyaktig momentet «varsel»
  (`ettEndretPremiss`).

## Merking i saksnotatet

| Merking | Hva leseren skal kunne kontrollere |
|---|---|
| Formelt bevist | Hvilken slutning Lean har kontrollert gitt premissene |
| Rettskildestøttet | Hvilket sted i kilden som støtter påstanden |
| Tolkningsavhengig | Hvilket valg som kan endre utfallet |
| Uavklart | Hvilke opplysninger eller vurderinger som mangler |

## Det modellen ikke avgjør

- Om reguleringsendringen faktisk er forbudt tilbakevirkning. Det er
  brukerens vurdering, og den står i notatet som tolkningsavhengig.
- Normvalget, vektingen av momentene og om analogien holder.
- EMK P1-1, som dommen også prøver (avsnitt 117–126).
- Andre grunnlag for motstrid enn § 97.
