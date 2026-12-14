# Rettsvitenskapelig gjennomgang for funn 137 og 145

Systematisk gjennomgang av lovtekst, forarbeider, rettspraksis (Høyesterett og
EMD) og norsk statsrettslig litteratur for de to funnene av **motstrid under
faste fakta** i [MOTSTRID.md](MOTSTRID.md):

- **Funn 145 (§§ 57 og 59):** intet parti oppfyller kravene til
  utjevningsmandater ([FUNN.md](FUNN.md#145-hva-skjer-med-utjevningsmandatene-hvis-intet-parti-kvalifiserer)).
- **Funn 137 (§§ 90 og 95):** ingen dommer kan avgjøre saken innen rimelig tid
  uten innstilling ([FUNN.md](FUNN.md#137-kan-en-utsatt-utnevnelse-hindre-en-avgjørelse-i-tide)).

Formålet er å prøve om gjeldende norsk rett — utover Grunnlovens ordlyd — har
sikre løsninger som opphever spenningen, eller om motstriden i modellen speiler
en reell mangel på uttrykkelig reserveregel i rettskildebildet. Gjennomgangen
er et ledd i milepæl 6 i [VEIKART.md](VEIKART.md) og danner kildegrunnlaget
for [artikkelen](ARTIKKEL.md).

---

## 1. Funn 145: Utjevningsmandatene når intet parti kvalifiserer (§§ 57 og 59)

### 1.1 Grunnlovstekst og valgloven med forarbeider

- **Grunnloven § 57 første ledd** fastslår uten unntak at Stortinget har 169
  representanter. **§ 59 første ledd** bestemmer at én representant i hvert av
  de 19 valgdistriktene velges som utjevningsmandat, og **§ 59 tredje ledd**
  stiller tre kumulative vilkår for å delta i fordelingen av
  utjevningsmandatene: registrert politisk parti, liste i alle valgdistrikter
  og minst 4 prosent av de godkjente stemmene i hele riket.
- **Valgloven av 16. juni 2023 nr. 62 §§ 11-3, 11-7 og 11-8** gjennomfører
  fordelingen. Etter § 11-7 femte ledd holdes et kvalifisert parti som har
  vunnet flere direktemandater enn landstallet tilsier, utenfor i en ny
  beregning. Regelen forutsetter at minst ett parti har passert sperregrensen
  og har liste i alle distrikter; den inneholder ingen reserveregel dersom
  mengden kvalifiserte partier er tom.
- **Forarbeidene til valgloven 2023:** Verken Valglovutvalgets utredning
  **NOU 2020: 6** (*Frie og hemmelige valg*, bl.a. punkt 5.6.7.2 om
  sperregrensen) eller **Prop. 45 L (2022–2023)** drøfter en reserveregel for
  tilfellet der intet parti når 4 % eller stiller landsdekkende liste.
  Utvalget drøftet endringer i sperregrensen som valgpolitisk virkemiddel mot
  fragmentering, men forutsatte stilltiende at minst ett parti alltid vil
  oppfylle vilkårene.
- **Forholdet mellom vanlig lov og Grunnloven (lex superior):** I
  [Grunnloven/Lovlag.lean](Grunnloven/Lovlag.lean) er det utledet direkte fra
  `Valgoppgjor.GyldigValgoppgjør` og § 59 at både en lovfestet reserveregel som
  tildeler utjevningsmandat uten oppfylte § 59 tredje ledd-vilkår
  (`reserveregelUtenSperre_bryter_59`: uregistrert parti, manglende lister i
  alle 19 distrikter eller under 4 %) og en regel som gjør de 19
  utjevningsmandatene om til direktemandater mot § 59 første ledd eller lar
  plasser stå tomme (`omgjørUtjevningTilDirekte_bryter_59`,
  `omgjørUtjevningTilDirekte169_bryter_59`) bryter `GyldigValgoppgjør`.
  Hovedteoremet `ingenGrunnlovsmessigOppgjørsregelLøser145` beviser generelt og
  uten noe boolsk flaggpremiss at ingen lovfestet oppgjørsregel som overholder
  `GyldigValgoppgjør`, kan gi et gyldig 169-mandaters oppgjør når intet parti
  kvalifiserer (se også `oppgjørsregelFor_oppfyller_59_iff` for de to konkrete
  oppgjørsreglene og `gyldigValglovLøserIkke145`). En sikker reserveregel må
  derfor stå i Grunnloven selv (jf. `reserveregelForslagÅpner59` i
  [Lovlag.lean](Grunnloven/Lovlag.lean)).

### 1.2 Prøving etter § 64, Riksvalgstyret (§ 72) og omvalg (§ 54)

- **Grunnlovsreformen i juni 2022 (§§ 64 og 72)** og ny valglov 2023 endret
  klageordningen i tråd med EMK tilleggsprotokoll 1 artikkel 3: alle som har
  stilt liste kan nå klage på Stortingets avgjørelse om godkjenning av
  stortingsvalget til **Høyesterett** etter **§ 64**, mens riksvalgstyret er
  grunnlovsforankret i **§ 72** og er uavhengig klageorgan etter valgloven.
- Denne reformen skjerper snarere enn fjerner spenningen i funn 145: tidligere
  avgjorde Stortinget selv gyldigheten endelig uten domstolskontroll. Etter
  2022 ville både et valgoppgjør med 19 tomme seter (§ 57) og et oppgjør som
  fraviker 4 %-grensen (§ 59 tredje ledd) kunne prøves rettslig av Høyesterett
  ved klage.
- **Omvalg etter § 54 femte ledd** (jf. valgloven 2023 kapittel 18) forutsetter
  «noe ekstraordinært som har hindret en vesentlig del av velgerne fra å
  stemme», mens omvalg etter **§ 64 tredje ledd** (jf. valgloven 2023 kapittel
  16–17) forutsetter at Stortinget, Høyesterett eller riksvalgstyret har kjent
  valget ugyldig på grunn av feil som kan ha påvirket utfallet. Et fullstendig
  lovlig gjennomført valg — for eksempel der 26 like store partier splitter
  stemmene, eller der ingen registrerte partier stiller liste i alle distrikter
  — oppfyller ingen av delene.

### 1.3 Statsrettslig litteratur og ulovfestet konstitusjonell nødrett

- **Johs. Andenæs og Arne Fliflet**, *Statsforfatningen i Norge* (11. utg.,
  Universitetsforlaget, 2017) og **Eivind Smith**, *Konstitusjonelt demokrati –
  statsforfatningsretten i prinsipielt og komparativt lys* (Fagbokforlaget,
  5. utg. 2021 / 6. utg. 2024) behandler § 59 som en ufravikelig grunnlovsskranke
  for tildeling av utjevningsmandater, der sperregrensen ikke rammer
  distriktsmandatene. Ingen av standardverkene utformer en positiv reserveregel
  innenfor ordlyden av §§ 57 og 59 for tilfellet der intet parti kvalifiserer.
- **Ulovfestet konstitusjonell nødrett** er derimot anerkjent i norsk
  statsrettslig teori — hos Andenæs og Fliflet (*Statsforfatningen i Norge*),
  Smith (*Konstitusjonelt demokrati*) og **Benedikte Moltumyr Høgberg**
  (*Statsrett – kort forklart*, 3. utg., Universitetsforlaget, 2020) — som en snever sikkerhetsventil under et strengt
  nødvendighets- og forholdsmessighetsprinsipp når konstitusjonens egne regler
  ikke gir en lovlig vei for å opprettholde statens grunnlovsfestede organer
  (historisk forankret bl.a. i 1905 og 1940–1945, jf. Elverumsfullmakten).
- **Betydning for funn 145:** Gjennomgangen bekrefter hovedresultatet i
  modellen. I praksis ville norske statsmakter neppe la 19 seter stå tomme
  eller la Stortinget bli handlingslammet; man ville måtte ty til en
  innskrenkende/formålsorientert bortfortolkning av én av bestemmelsene under
  § 64-prøving eller til konstitusjonell nødrett. Nettopp det at løsningen
  krever å sette til side enten § 57 eller § 59 uten hjemmel i teksten, viser
  at funn 145 avdekker et reelt, uregulert randtilfelle i Grunnloven.

### 1.4 Empirisk kontroll mot stortingsvalgene 2009–2025

For å sikre at funn 145 ikke hviler på en forenklet modell av det norske
valgoppgjøret, er hele beregningskjeden i
[Grunnloven/Valgoppgjor.lean](Grunnloven/Valgoppgjor.lean) kontrollert mot
Valgdirektoratets offisielle, endelige oppgjør for alle fem stortingsvalgene
**2009** (24 lister, 2 682 903 stemmer, 2 runder), **2013** (21 lister,
2 836 029 stemmer, 1 runde), **2017** (24 lister, 2 926 836 stemmer, 1 runde),
**2021** (26 lister, 2 984 187 godkjente partistemmer, 3 omregningsrunder;
valgene 2009–2021 ble holdt etter valgloven 2002 med tilsvarende
omregningsregel) og **2025** (22 lister, 3 219 888 godkjente partistemmer,
2 runder etter valgloven 2023 § 11-7) i
[Grunnloven/Valgdata.lean](Grunnloven/Valgdata.lean) og
[kilder/valgdata_2009_2025.json](kilder/valgdata_2009_2025.json). Modellen
reproduserer samtlige 150 direktemandater og samtlige 19 utjevningsmandater
distrikt for distrikt uten ett eneste avvik i samtlige fem valg.

---

## 2. Funn 137: Rimelig tid mot utnevnelseskravet (§§ 90 og 95)

### 2.1 Grunnlovsendringen i 2024 (§§ 90 og 91) og domstolloven

- **Grunnloven § 90 første ledd** (vedtatt av Stortinget 21. mai 2024 på
  grunnlag av **Dokument 12:39 (2019–2020)**, **Innst. 314 S (2023–2024)** og
  Domstolkommisjonens utredning **NOU 2020: 11** *Den tredje statsmakt*) slår
  fast at dommere utnevnes av Kongen etter innstilling fra et uavhengig råd,
  og at nærmere bestemmelser om dommerutnevnelser fastsettes ved lov. **§ 91**
  (endret samme dag) og **§ 95 andre ledd** (vedtatt i 2014) grunnlovfester
  statens plikt til å sikre domstolenes og dommernes uavhengighet og uavhengig
  domstoladministrasjon.
- **Domstolloven §§ 55 e og 55 f** gir i vanlig lov to praktiske utveier når en
  domstol mangler dommer:
  1. Etter **§ 55 e** kan en allerede fast utnevnt dommer konstitueres ved en
     sideordnet domstol (krysskonstituering) ved inhabilitet eller midlertidig
     behov. Dette endrer faktum i modellens forutsetning («ingen annen dommer er
     tilgjengelig»).
  2. Etter **§ 55 f** kan en ny dommer konstitueres midlertidig ved ledighet,
     fravær eller uventet saksmengde. Spørsmålet er om «dommere» i § 90 første
     ledd omfatter bare faste dommerembeter eller også enhver midlertidig
     konstitusjon.
- **NOU 1999: 19** (*Domstolene i samfunnet*), **NOU 2020: 11** (*Den tredje
  statsmakt*) og **Innst. 314 S (2023–2024)** legger til grunn at hovedregelen
  er faste dommere med fullt grunnlovsvern etter §§ 22 og 90, mens lovgiver
  beholder en snever adgang til midlertidig konstituering med lovfestet
  stillingsvern i konstitusjonsperioden. Under den snevre lesningen av § 90
  (bare faste dommere) løser en konstituert dommer situasjonen (jf. funn 139 og
  `domstolloven_gyldig_faste` i [Lovlag.lean](Grunnloven/Lovlag.lean)); under
  den vide lesningen («alle dommere») består motstriden
  (`domstolloven_strider_alle`).

### 2.2 Høyesteretts praksis og EMD om «rimelig tid» (§ 95 og EMK art. 6 nr. 1)

- **HR-2016-225-S (storkammer):** Høyesterett slo fast at retten til
  avgjørelse innen «rimelig tid» etter **Grunnloven § 95 første ledd** har
  samme materielle innhold som **EMK artikkel 6 nr. 1**. Vurderingen er konkret
  og sammensatt (sakens kompleksitet, partenes opptreden, myndighetenes
  saksbehandling og perioder med ugrunnet liggetid), slik også **Rt. 2005 s.
  1210** (om ett års ren liggetid) og forarbeidene om saksstyring i **Prop. 146 L
  (2020–2021)** illustrerer. Modellens faste 30-dagersfrist i
  [Dommervalg.lean](Grunnloven/Dommervalg.lean) er altså en ren abstraksjon av
  et tidspunkt der grensen faktisk er nådd.
- **Statens positive organisatoriske plikt (EMD):** I **Zimmermann og Steiner
  mot Sveits** (1983) og **Frydlender mot Frankrike** (EMD storkammer, 2000)
  har EMD slått fast at statene har en selvstendig plikt til å organisere
  rettsapparatet med tilstrekkelig kapasitet til å overholde «rimelig tid»;
  vedvarende kapasitetsmangel eller budsjettprioriteringer fritar ikke staten.
  Dette peker direkte mot den samme strukturelle lærdommen som modellen viser
  for §§ 91 og 95 andre ledd: plikten til å sikre domstolene må oppfylles *i
  forkant*, før en enkeltsak står uten lovlig dommer ved fristens utløp.
- **Konsekvensen av fristbrudd i praksis:** Høyesteretts praksis (bl.a.
  **HR-2016-225-S**) og EMK artikkel 13 viser at et brudd på «rimelig tid»
  møtes med effektivt rettsmiddel i etterkant (typisk straffenedsettelse,
  erstatning eller konstatering av krenkelse) — det gir ikke hjemmel for å
  utnevne en dommer i strid med utnevnelseskravene.

### 2.3 EMD-praksis om uregelmessige dommerutnevnelser

- **Guðmundur Andri Ástráðsson mot Island** (EMD storkammer, sak nr. 26374/18,
  dom 1. desember 2020): Storkammeret fastslo at når en dommer er utnevnt i
  åpenbar strid med sentrale nasjonale utnevnelsesregler (bl.a. ved å sette til
  side et uavhengig innstillingsorgans vurdering), krenkes retten til en
  «domstol opprettet ved lov» etter EMK artikkel 6 nr. 1.
- **Betydning for funn 137:** Dommen forsterker modellens bilde. Å omgå kravet
  om innstilling i Grunnloven § 90 for å rekke fristen i § 95 er ikke en
  holdbar nødutvei: det risikerer å gjøre selve avgjørelsen avsagt av en
  ulovlig sammensatt domstol, og dermed krenke både § 90 og den andre siden av
  § 95 / EMK artikkel 6 nr. 1.

---

## 3. Samlet rettsvitenskapelig vurdering

| Funn | Styrke i gjeldende rett | Praktisk ventil utenfor Grunnlovens ordlyd | Hva modellen har dokumentert |
|---|---|---|---|
| **145 (§§ 57, 59)** | **Sterkest:** består i alle 4 096 profiler i konsistenskartet (`ingenProfilUtenMotstrid`), med motstriden bevist i `Valgoppgjor.ingenKvalifisererHeleValget`; reproduserer stortingsvalgene 2009–2025 eksakt (`Valgdata.lean`) | Ingen i valgloven 2023 (en lovfestet reserveregel under 4 % bryter etter modellens premiss § 59); bare ulovfestet konstitusjonell nødrett eller innskrenkende tolkning under § 64-prøving | En ekte, uregulert kollisjon mellom resultatplikt (§ 57) og prosedyre-/sperrekrav (§ 59) uten reserveregel |
| **137 (§§ 90, 95)** | **Betinget:** avhenger av at konkret «rimelig tid» faktisk utløper, av at ingen sideordnet fast dommer kan krysskonstitueres (§ 55 e), og av vid lesning av § 90 | Krysskonstituering av fast dommer (§ 55 e), begrenset konstitusjon (§ 55 f) under snever lesning av § 90, og etterfølgende kompensasjon for fristbrudd (HR-2016-225-S); men omgåelse av § 90 stenges også av *Ástráðsson*-doktrinen | Viser nøyaktig hvorfor forebyggende kapasitet (§§ 91, 95 andre ledd; *Zimmermann og Steiner*) og klar avgrensning av konstituering er avgjørende |
