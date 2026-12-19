/* Sporbar bevisvisning for Grunnleanen (milepæl 6).
   Kobler svar i de interaktive utforskerne til teoremet og definisjonen i Lean som
   bærer resultatet, sammen med de eksplisitte forutsetningene.
   Hver oppføring i BEVISSPOR kontrolleres maskinelt mot det kompilerte Lean-miljøet
   (uten egne aksiomer eller sorry) av tester/Dekning.lean og tester/kontroller.cjs. */
(function (rot) {
  "use strict";

  var BEVISSPOR = {
    /* ---------- Votering (§§ 73 og 121) ---------- */
    "votering.begge": {
      tittel: "Tallkravene i §§ 73 og 121 er oppfylt",
      fil: "grunnlag/Grunnloven/Grunnlovsendring.lean",
      modul: "Grunnloven.Grunnlovsendring",
      definisjon: "Grunnloven.flertall",
      teorem: "Grunnloven.minsteAntallJa",
      ekstraTeoremer: ["Grunnloven.oppmøtegrense", "Grunnloven.stemmegrense", "Grunnloven.fulltOppmøte"],
      utsagn: "Minst 113 fremmøtte (⅔ av 169) og minst ⅔ ja av de avgitte stemmene oppfyller tallkravene; færre enn 76 ja er aldri nok.",
      forutsetninger: [
        "Stortinget har 169 representanter (§ 57).",
        "Alle tilstedeværende avgir enten ja- eller nei-stemme (blanke og avstående regnes ikke som avgitte stemmer).",
        "Gjelder bare tallkravene; fremsettelse, mellomliggende valg, kunngjøring og Grunnlovens ånd og prinsipper prøves ikke her."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#oppmøte-ved-grunnlovsendringer",
      funn: "funn.html#1"
    },
    "votering.manglerOppmote": {
      tittel: "Stortinget er ikke vedtaksført (§ 73)",
      fil: "grunnlag/Grunnloven/Grunnlovsendring.lean",
      modul: "Grunnloven.Grunnlovsendring",
      definisjon: "Grunnloven.vedtaksført",
      teorem: "Grunnloven.oppmøtegrense",
      ekstraTeoremer: ["Grunnloven.minsteAntallJa"],
      utsagn: "Vedtaksførhet ved grunnlovsendring gjelder nøyaktig når minst 113 av 169 representanter er til stede (3 × tilStede ≥ 338).",
      forutsetninger: [
        "Medlemstallet er 169 (§ 57).",
        "Grunnlovssaker krever to tredjedelers oppmøte etter § 73, ikke bare halvparten som i vanlige saker."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#oppmøte-ved-grunnlovsendringer",
      funn: "funn.html#1"
    },
    "votering.manglerFlertall": {
      tittel: "To tredjedels flertall er ikke oppnådd (§ 121)",
      fil: "grunnlag/Grunnloven/Grunnlovsendring.lean",
      modul: "Grunnloven.Grunnlovsendring",
      definisjon: "Grunnloven.flertall",
      teorem: "Grunnloven.stemmegrense",
      ekstraTeoremer: ["Grunnloven.minsteAntallJa"],
      utsagn: "Kravet om to tredjedels flertall krever både at minst ett medlem er til stede og stemmer, og at 3 × ja ≥ 2 × avgitte.",
      forutsetninger: [
        "Nevneren i flertallskravet er de avgitte stemmene, ikke samtlige 169 representanter.",
        "Uten avgitte stemmer regnes ikke noe flertall som oppnådd."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#oppmøte-ved-grunnlovsendringer",
      funn: "funn.html#1"
    },

    /* ---------- Selvendring (§ 121) ---------- */
    "selvendring.streng": {
      tittel: "Streng tolkning: to tredjedeler er vernet",
      fil: "grunnlag/Grunnloven/Selvendring.lean",
      modul: "Grunnloven.Selvendring",
      definisjon: "Grunnloven.Selvendring.tillatt",
      teorem: "Grunnloven.Selvendring.strengtVern",
      ekstraTeoremer: ["Grunnloven.Selvendring.ordinærMulig"],
      utsagn: "Under streng tolkning bevares to tredjedels flertallskrav i hele enhver tillatt vedtaksrekke ved induksjon.",
      forutsetninger: [
        "Streng tolkning er en hypotese om at flertallskravet i § 121 hører til de vernede prinsippene.",
        "Beviset gjelder enhver endelig rekke av tillatte vedtak (nettstedets simulator viser to på rad); begge tolkningene er hypoteser, ikke en påstand om gjeldende rett."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#selvendring-av--121",
      funn: "funn.html#1"
    },
    "selvendring.aapen": {
      tittel: "Åpen tolkning: først 76 ja, deretter 57 ja",
      fil: "grunnlag/Grunnloven/Selvendring.lean",
      modul: "Grunnloven.Selvendring",
      definisjon: "Grunnloven.Selvendring.tillatt",
      teorem: "Grunnloven.Selvendring.åpenStart",
      ekstraTeoremer: ["Grunnloven.Selvendring.kanIkkeSenkeSegSelv", "Grunnloven.Selvendring.åpentEksempel"],
      utsagn: "Første vedtak krever alltid de opprinnelige reglene (76 av 113); en senking kan ikke bruke sin egen lavere terskel, men etter vedtatt senking holder 57 ja i neste sak.",
      forutsetninger: [
        "Åpen tolkning forutsetter at flertallskravet kan endres etter § 121 uten å stride mot Grunnlovens ånd og prinsipper.",
        "Hver sak må fortsatt fremmes på 1.–3. storting og avgjøres på 1.–3. storting etter neste valg."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#selvendring-av--121",
      funn: "funn.html#1"
    },

    /* ---------- Lovgang (§§ 76–81) ---------- */
    "lovgang.sanksjonert": {
      tittel: "Lov vedtatt med Kongens sanksjon (§§ 78 og 81)",
      fil: "grunnlag/Grunnloven/Lovgang.lean",
      modul: "Grunnloven.Lovgang",
      definisjon: "Grunnloven.Lovgang.vurder",
      teorem: "Grunnloven.Lovgang.formkrav",
      ekstraTeoremer: ["Grunnloven.Lovgang.vilkårForForeleggelse"],
      utsagn: "Når forslagsrett, to (eller tre) stortingsbehandlinger med minst tre dagers mellomrom og Kongens sanksjon foreligger, er vedtaket lov med utferdigelsesformelen i § 81.",
      forutsetninger: [
        "Stortinget er vedtaksført etter § 73 i hver behandling.",
        "Utferdigelse og kunngjøring etter § 81 følger lovvedtaket når det sanksjoneres."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#lovgangen",
      funn: "funn.html#9"
    },
    "lovgang.lov79": {
      tittel: "Lov uten sanksjon etter § 79",
      fil: "grunnlag/Grunnloven/Lovgang.lean",
      modul: "Grunnloven.Lovgang",
      definisjon: "Grunnloven.Lovgang.vurder",
      teorem: "Grunnloven.Lovgang.utenSanksjon",
      ekstraTeoremer: ["Grunnloven.Lovgang.ingenVarigBlokkering", "Grunnloven.Lovgang.forkastetAvKongenMenLov"],
      utsagn: "Når en lovbeslutning er forelagt og vilkårene i § 79 er oppfylt (uendret vedtak etter nytt valg, minst to storting mellom, ingen avvikende beslutning og begjæring), blir den lov ved sesjonsslutt uansett Kongens svar.",
      forutsetninger: [
        "Det gjentatte vedtaket i det senere stortinget inngår som forutsetning; beviset sier ikke om et senere storting vil gjenta vedtaket.",
        "Lover etter § 79 unntas fra sanksjonsformelen i § 81."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#lovgangen",
      funn: "funn.html#9"
    },
    "lovgang.stanset": {
      tittel: "Lovsaken stanses i Stortinget (§ 76)",
      fil: "grunnlag/Grunnloven/Lovgang.lean",
      modul: "Grunnloven.Lovgang",
      definisjon: "Grunnloven.Lovgang.vurder",
      teorem: "Grunnloven.Lovgang.vilkårForForeleggelse",
      ekstraTeoremer: ["Grunnloven.Lovgang.avslagVedFørsteBehandling"],
      utsagn: "En sak kan bare forelegges Kongen etter gyldig forslagsrett, antagelse ved første behandling, minst tre dagers opphold og vedtak ved andre (eller tredje) behandling.",
      forutsetninger: [
        "Bare forslagsrett, tredagersfristen og vedtaksrekkefølgen i § 76 er modellert.",
        "Komitébehandling og forretningsordenens detaljer ligger utenfor § 76-modellen."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#lovgangen",
      funn: "funn.html#9"
    },
    "lovgang.veto": {
      tittel: "Utsettende veto, retur eller passivitet (§§ 78 og 80)",
      fil: "grunnlag/Grunnloven/Lovgang.lean",
      modul: "Grunnloven.Lovgang",
      definisjon: "Grunnloven.Lovgang.vurder",
      teorem: "Grunnloven.Lovgang.utsettendeVeto",
      ekstraTeoremer: ["Grunnloven.Lovgang.returBinder", "Grunnloven.Lovgang.passivitetUtenUnntak"],
      utsagn: "Uten oppfylt § 79 stanser Kongens sanksjonsnektelse eller manglende svar ved sesjonsslutt lovbeslutningen i denne sesjonen, og retur binder samme storting.",
      forutsetninger: [
        "Passivitet ved sesjonsslutt regnes som forkastelse etter § 80.",
        "Samme storting kan ikke legge en returnert beslutning frem for Kongen på nytt (§ 78)."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#lovgangen",
      funn: "funn.html#9"
    },

    /* ---------- Statsrådet (§§ 12, 15, 27, 29, 31) ---------- */
    "statsrad.samlet": {
      tittel: "Oppmøte, mistillit og kontrasignatur i statsrådet (§§ 12, 15, 27, 29 og 31)",
      fil: "grunnlag/Grunnloven/Statsraad.lean",
      modul: "Grunnloven.Statsraad",
      definisjon: "Grunnloven.Statsråd.beslutningsdyktig",
      teorem: "Grunnloven.Statsråd.minsteLovligeTillegg",
      ekstraTeoremer: [
        "Grunnloven.Statsråd.akkuratHalvparten",
        "Grunnloven.Statsråd.plikterVedMistillit",
        "Grunnloven.Statsråd.kommandosak",
        "Grunnloven.Statsråd.entydigRolle"
      ],
      utsagn: "Statsrådet er beslutningsdyktig når mer enn halvparten møter (minst ⌊n/2⌋ + 1), antall nødvendige konstitueringer ved lovlig forfall er eksakt minimalt, mistillit utløser avskjedsplikt og begrenser driften til nødvendige saker, og kontrasignaturrollen er entydig bestemt.",
      forutsetninger: [
        "Statsrådet forutsettes å ha minst åtte medlemmer (§ 12).",
        "Møteplikten (§ 27 første ledd) og beslutningsdyktigheten (§ 27 annet ledd) vurderes hver for seg.",
        "Hva som er «nødvendige forretninger» etter § 15, tas inn som en vurdering utenfra.",
        "Konstitueringstellingen i § 29 forutsetter at alle fraværende har lovlig forfall."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#statsrådet-og-utøvende-myndighet",
      funn: "funn.html#12"
    },

    /* ---------- Arvefølge og regentskap (§§ 6, 36, 41, 44) ---------- */
    "arv.sosken": {
      tittel: "Arvefølgen mellom to søsken (§ 6)",
      fil: "grunnlag/Grunnloven/Arv.lean",
      modul: "Grunnloven.Arv",
      definisjon: "Grunnloven.Arv.søsken",
      teorem: "Grunnloven.Arv.likestilt",
      ekstraTeoremer: ["Grunnloven.Arv.entydigFørste", "Grunnloven.Arv.eldreGrenFørYngre"],
      utsagn: "Fra og med 1990 avgjør fødselsrekkefølgen uavhengig av kjønn; mellom 1971 og 1989 har menn fortrinn foran kvinner i samme søskenflokk; før 1971 arver bare mannslinjen.",
      forutsetninger: [
        "Modellen sammenligner to søsken med ellers oppfylte arvevilkår (født i lovlig ekteskap, av rett slekt).",
        "Overgangsreglene i § 6 siste ledd tolkes slik at fortrinnet for menn gjelder når begge søsken er født før 1990."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#arv-og-regentskap",
      funn: "funn.html#11"
    },
    "arv.tap": {
      tittel: "Tap av arverett for egen person og etterkommere (§ 36)",
      fil: "grunnlag/Grunnloven/Arv.lean",
      modul: "Grunnloven.Arv",
      definisjon: "Grunnloven.Arv.taper",
      teorem: "Grunnloven.Arv.samtykkekrav",
      ekstraTeoremer: ["Grunnloven.Arv.tapGårIArv", "Grunnloven.Arv.tapIBarnetsGren"],
      utsagn: "Ekteskap uten Kongens tillatelse, eller mottak av annen krone/regjering uten både Kongens samtykke og to tredjedels flertall i Stortinget, medfører tap av arveretten for både personen og etterkommerne.",
      forutsetninger: [
        "Stortingets avstemning forutsettes å være ellers gyldig og vedtaksført.",
        "Samtykke til en annen krone dekker ikke manglende tillatelse til ekteskap."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#arv-og-regentskap",
      funn: "funn.html#11"
    },
    "arv.regent": {
      tittel: "Midlertidig utøver av kongemakten og regented (§§ 41 og 44)",
      fil: "grunnlag/Grunnloven/Arv.lean",
      modul: "Grunnloven.Arv",
      definisjon: "Grunnloven.Arv.regent",
      teorem: "Grunnloven.Arv.nærmestFørst",
      ekstraTeoremer: [
        "Grunnloven.Arv.feltunntak",
        "Grunnloven.Arv.barnetsVilkår",
        "Grunnloven.Arv.edsplikt",
        "Grunnloven.Arv.ingenGjentakelse"
      ],
      utsagn: "Når Kongen ikke er i felt men er utenlands eller for syk, går regjeringen til nærmeste myndige arving, deretter dennes myndige barn hvis barnet er neste arveberettigede, ellers statsrådet; hver regent avlegger egen ed én gang.",
      forutsetninger: [
        "Myndighetsalderen (18 år) fastsettes ved særskilt lov etter § 8; modellen tar den inn som parameter.",
        "Eden etter § 44 er personlig; forelderens tidligere ed fritar ikke barnet når barnet overtar."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#arv-og-regentskap",
      funn: "funn.html#16"
    },

    /* ---------- Stortingsvalg (§§ 50, 57, 59 + valgloven §§ 11-7, 11-8) ---------- */
    "valg.direkte": {
      tittel: "Modifisert Sainte-Laguë for direktemandater (§ 59 annet ledd)",
      fil: "grunnlag/Grunnloven/Valg.lean",
      modul: "Grunnloven.Valg",
      definisjon: "Grunnloven.Valg.fordel",
      teorem: "Grunnloven.Valg.høyesteKvotient",
      ekstraTeoremer: ["Grunnloven.Valg.vedLikKvotient", "Grunnloven.Valg.ingenMisterMandat"],
      utsagn: "I hver runde vinner deltakerlisten med høyest kvotient (første delingstall 1,4, deretter 3, 5, 7, …), ved likhet høyest stemmetall og deretter antatt loddrekkefølge; ingen liste mister et mandat når mandattallet øker med én.",
      forutsetninger: [
        "Loddtrekning ved full likhet representeres med en valgt loddrekkefølge, ikke tilfeldig trekning.",
        "Sperregrensen på 4 % gjelder ikke for direktemandater."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#stortingsvalg",
      funn: "funn.html#10"
    },
    "valg.sperre": {
      tittel: "Kvalifikasjon til utjevningsmandater (§ 59 tredje ledd)",
      fil: "grunnlag/Grunnloven/Valg.lean",
      modul: "Grunnloven.Valg",
      definisjon: "Grunnloven.Valg.kvalifisert",
      teorem: "Grunnloven.Valg.sperregrense",
      ekstraTeoremer: ["Grunnloven.Valg.utjevningMulig"],
      utsagn: "Et parti er kvalifisert til utjevningsmandater nøyaktig når det er registrert, har stilt liste i alle valgdistrikter og har fått minst 4 % av de godkjente stemmene i hele riket (25 × stemmer ≥ totalt).",
      forutsetninger: [
        "Sammenligningen skjer eksakt med heltall (25 × partiStemmer ≥ totaltStemmer), uten avrundingsfeil.",
        "Å kvalifisere gir rett til å delta i landsberegningen, men garanterer ikke utjevningsmandat uten underskudd."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#stortingsvalg",
      funn: "funn.html#10"
    },
    "valg.stemmerett": {
      tittel: "Stemmerett ved stortingsvalg (§ 50)",
      fil: "grunnlag/Grunnloven/Valg.lean",
      modul: "Grunnloven.Valg",
      definisjon: "Grunnloven.Valg.stemmerett",
      teorem: "Grunnloven.Valg.fyllerAtten",
      utsagn: "Norske borgere har stemmerett når de har fylt eller fyller 18 år i valgåret; for bosatte utenfor riket avgjøres omfanget av vilkårene i valgloven.",
      forutsetninger: [
        "Manntallsregistrering (§ 51) er modellert separat; tidligere § 53 om tap av stemmerett er opphevet.",
        "Om lovens vilkår for utenlandsboende er oppfylt, oppgis som premiss utenfra."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#stortingsvalg"
    },
    "valg.lands.ok": {
      tittel: "Fullstendig 169-mandaters valgoppgjør (§§ 57 og 59)",
      fil: "grunnlag/Grunnloven/Valgoppgjor.lean",
      modul: "Grunnloven.Valgoppgjor",
      definisjon: "Grunnloven.Valgoppgjor.GyldigValgoppgjør",
      teorem: "Grunnloven.Valgoppgjor.komplettValgoppgjørMulig",
      ekstraTeoremer: [
        "Grunnloven.Valgoppgjor.direkteTotalt150",
        "Grunnloven.Valgoppgjor.utjevningskvoterSum19",
        "Grunnloven.Valgoppgjor.totalt169Mandater"
      ],
      utsagn: "Når minst ett parti oppfyller § 59 tredje ledd, gir metoden alltid et fullstendig og lovlig oppgjør: 150 direktemandater, 19 utjevningsmandater etter omregning (§ 11-7) og nøyaktig ett utjevningsmandat i hvert av de 19 distriktene (§ 11-8).",
      forutsetninger: [
        "Distriktsfordelingen oppfyller § 57 (19 distrikter, 169 mandater, minst fire i hvert).",
        "Landsberegning med utelukkelse av overrepresenterte og distriktsplassering følger valgloven §§ 11-7 og 11-8.",
        "Kandidatlistene forutsettes å ha nok valgbare kandidater i hvert distrikt."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#stortingsvalg",
      funn: "funn.html#145"
    },
    "valg.lands.2025": {
      tittel: "Stortingsvalget 2025 kontrollert mot offisielt oppgjør",
      fil: "grunnlag/Grunnloven/Valgdata.lean",
      modul: "Grunnloven.Valgdata",
      definisjon: "Grunnloven.Valgdata.stortingsvalg2025",
      teorem: "Grunnloven.Valgdata.stortingsvalg2025_oppgjørMulig",
      ekstraTeoremer: ["Grunnloven.Valgdata.stortingsvalg2025_gyldig", "Grunnloven.Valgoppgjor.komplettValgoppgjørMulig"],
      utsagn: "Med Valgdirektoratets endelige 2025-tall (22 lister, 3 219 888 godkjente partistemmer) gir Lean-modellen eksakt alle 150 direktemandater, 2 omregningsrunder og alle 19 utjevningsmandater distrikt for distrikt uten ett eneste avvik.",
      forutsetninger: [
        "Tallgrunnlaget er Valgdirektoratets endelige oppgjør fra valgresultat.no/api/2025/st (lagret i kilder/valgdata_2009_2025.json).",
        "26 430 blanke stemmer holdes utenfor partistemmene i tråd med valgloven § 11-7.",
        "Distriktsmandatene følger 2025-fordelingen (bl.a. Akershus 20, Finnmark 4)."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#stortingsvalg",
      funn: "funn.html#145"
    },
    "valg.lands.2021": {
      tittel: "Stortingsvalget 2021 kontrollert mot offisielt oppgjør",
      fil: "grunnlag/Grunnloven/Valgdata.lean",
      modul: "Grunnloven.Valgdata",
      definisjon: "Grunnloven.Valgdata.stortingsvalg2021",
      teorem: "Grunnloven.Valgdata.stortingsvalg2021_oppgjørMulig",
      ekstraTeoremer: ["Grunnloven.Valgdata.distriktSeter2021_krav", "Grunnloven.Valgdata.stortingsvalg2021_gyldig"],
      utsagn: "Med Valgdirektoratets endelige 2021-tall (26 lister inkl. uregistrerte Pasientfokus i Finnmark, 2 984 187 godkjente partistemmer) gir Lean-modellen eksakt alle 150 direktemandater, 3 omregningsrunder og alle 19 utjevningsmandater distrikt for distrikt.",
      forutsetninger: [
        "Tallgrunnlaget er Valgdirektoratets endelige oppgjør fra valgresultat.no/api/2021/st (lagret i kilder/valgdata_2009_2025.json).",
        "19 103 blanke stemmer holdes utenfor partistemmene i tråd med valgloven § 11-7.",
        "Distriktsmandatene følger 2021-fordelingen (Akershus 19, Finnmark 5)."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#stortingsvalg",
      funn: "funn.html#145"
    },
    "valg.lands.2017": {
      tittel: "Stortingsvalget 2017 kontrollert mot offisielt oppgjør",
      fil: "grunnlag/Grunnloven/Valgdata.lean",
      modul: "Grunnloven.Valgdata",
      definisjon: "Grunnloven.Valgdata.stortingsvalg2017",
      teorem: "Grunnloven.Valgdata.stortingsvalg2017_oppgjørMulig",
      ekstraTeoremer: ["Grunnloven.Valgdata.distriktSeter2013_2017_krav", "Grunnloven.Valgdata.stortingsvalg2017_gyldig", "Grunnloven.Valgdata.valg2017_sperre5_utelukkerKrFOgVenstre"],
      utsagn: "Med Valgdirektoratets endelige 2017-tall (24 lister, 2 926 836 godkjente partistemmer) gir Lean-modellen eksakt alle 150 direktemandater, 1 omregningsrunde og alle 19 utjevningsmandater distrikt for distrikt uten ett eneste avvik.",
      forutsetninger: [
        "Tallgrunnlaget er Valgdirektoratets endelige oppgjør fra valgresultat.no/api/2017/st (lagret i kilder/valgdata_2009_2025.json).",
        "18 516 blanke stemmer holdes utenfor partistemmene i tråd med valgloven § 11-7.",
        "Distriktsmandatene følger 2013–2017-fordelingen (bl.a. Akershus 17, Oslo 19, Finnmark 5)."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#stortingsvalg",
      funn: "funn.html#145"
    },
    "valg.lands.2013": {
      tittel: "Stortingsvalget 2013 kontrollert mot offisielt oppgjør",
      fil: "grunnlag/Grunnloven/Valgdata.lean",
      modul: "Grunnloven.Valgdata",
      definisjon: "Grunnloven.Valgdata.stortingsvalg2013",
      teorem: "Grunnloven.Valgdata.stortingsvalg2013_oppgjørMulig",
      ekstraTeoremer: ["Grunnloven.Valgdata.distriktSeter2013_2017_krav", "Grunnloven.Valgdata.stortingsvalg2013_gyldig", "Grunnloven.Valgdata.valg2013_sperre5_utelukkerSV"],
      utsagn: "Med Valgdirektoratets endelige 2013-tall (21 lister, 2 836 029 godkjente partistemmer) gir Lean-modellen eksakt alle 150 direktemandater, 1 omregningsrunde og alle 19 utjevningsmandater distrikt for distrikt uten ett eneste avvik.",
      forutsetninger: [
        "Tallgrunnlaget er Valgdirektoratets endelige oppgjør fra valgresultat.no/api/2013/st (lagret i kilder/valgdata_2009_2025.json).",
        "12 874 blanke stemmer holdes utenfor partistemmene i tråd med valgloven § 11-7.",
        "Distriktsmandatene følger 2013–2017-fordelingen (19 tradisjonelle valgdistrikter)."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#stortingsvalg",
      funn: "funn.html#145"
    },
    "valg.lands.2009": {
      tittel: "Stortingsvalget 2009 kontrollert mot offisielt oppgjør",
      fil: "grunnlag/Grunnloven/Valgdata.lean",
      modul: "Grunnloven.Valgdata",
      definisjon: "Grunnloven.Valgdata.stortingsvalg2009",
      teorem: "Grunnloven.Valgdata.stortingsvalg2009_oppgjørMulig",
      ekstraTeoremer: ["Grunnloven.Valgdata.distriktSeter2009_krav", "Grunnloven.Valgdata.stortingsvalg2009_gyldig", "Grunnloven.Valgdata.valg2009_sperre3_kvalifisererVenstre"],
      utsagn: "Med Valgdirektoratets endelige 2009-tall (24 lister, 2 682 903 godkjente partistemmer) gir Lean-modellen eksakt alle 150 direktemandater, 2 omregningsrunder (Ap overrepresentert i runde 1) og alle 19 utjevningsmandater distrikt for distrikt.",
      forutsetninger: [
        "Tallgrunnlaget er Valgdirektoratets endelige oppgjør fra valgresultat.no/api/2009/st (lagret i kilder/valgdata_2009_2025.json).",
        "Valgdirektoratets 2009-API oppgir bare godkjente partistemmer (blanke stemmer føres ikke separat).",
        "Distriktsmandatene følger 2005–2009-fordelingen (bl.a. Akershus 16, Oslo 17, Nordland 10, Troms 7)."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#stortingsvalg",
      funn: "funn.html#145"
    },
    "valg.lands.sperreKontrafaktisk": {
      tittel: "Kontrafaktisk sperregrense (parametrisert promillemodell, jf. NOU 2020: 6)",
      fil: "grunnlag/Grunnloven/Valgoppgjor.lean",
      modul: "Grunnloven.Valgoppgjor",
      definisjon: "Grunnloven.Valgoppgjor.GyldigValgoppgjørMedSperre",
      teorem: "Grunnloven.Valgoppgjor.komplettValgoppgjørMuligMedSperre",
      ekstraTeoremer: [
        "Grunnloven.Valgoppgjor.kvalifisertMedSperre_40",
        "Grunnloven.Valgoppgjor.kvalifisertMedSperre_antiton",
        "Grunnloven.Valgoppgjor.totalt169MandaterMedSperre",
        "Grunnloven.Valgoppgjor.høyereSperreBevarerMotstrid145"
      ],
      utsagn: "For enhver heltallig sperregrense i promille (glideren dekker 20–60 ‰, tilsvarende 2,0 %–6,0 %) finnes et fullstendig 169-mandaters oppgjør nøyaktig når minst ett parti kvalifiserer. Ved 40 ‰ (4,0 %) faller modellen eksakt sammen med § 59 tredje ledd; heving av sperregrensen (f.eks. 5,0 % som i Dokument 12:27) kan aldri kvalifisere nye partier eller løse funn 145.",
      forutsetninger: [
        "Gjeldende Grunnloven § 59 tredje ledd fastsetter 4,0 %; andre terskler (som 3 % eller 5 % i NOU 2020: 6 og Dokument 12:27) er kontrafaktiske og krever grunnlovsendring etter § 121.",
        "Kontrafaktiske beregninger holder velgernes stemmegivning fast og sier ikke hvordan velgerne ville stemt strategisk under en annen sperregrense.",
        "Kvalifikasjonen prøves eksakt med heltallsaritmetikk (sperrePromille × totalt ≤ 1000 × partiStemmer) i både Lean og JavaScript."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#stortingsvalg",
      funn: "funn.html#145"
    },
    "valg.lands.motstrid145": {
      tittel: "Funn 145: ingen lovlig fordeling når intet parti kvalifiserer",
      fil: "grunnlag/Grunnloven/Valgoppgjor.lean",
      modul: "Grunnloven.Valgoppgjor",
      definisjon: "Grunnloven.Valgoppgjor.GyldigValgoppgjør",
      teorem: "Grunnloven.Valgoppgjor.ingenKvalifisererHeleValget",
      ekstraTeoremer: ["Grunnloven.Valgoppgjor.komplettValgoppgjørMulig", "Grunnloven.Lovlag.gyldigValglovLøserIkke145"],
      utsagn: "Når intet parti oppfyller § 59 tredje ledd, finnes det ikke noe fullstendig og lovlig oppgjør av de 169 mandatene — og under premissen i ValglovKrav (at vanlig lov ikke kan fravike 4 %-kravet) løser heller ingen gyldig valglov motstriden.",
      forutsetninger: [
        "Motstriden bygger direkte på ordlyden i §§ 57 og 59 uten ulovfestet konstitusjonell nødrett.",
        "Omvalg etter § 54 femte ledd forutsetter ekstraordinære hindringer for stemmegivning, og § 64 tredje ledd / valgloven kap. 16–17 forutsetter ugyldig valg ved feil — ikke oppsplittede velgerstemmer.",
        "Rettsvitenskapelig vurdering av § 64-prøving og nødrett er dokumentert i RETTSKILDER.md."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#stortingsvalg",
      funn: "funn.html#145",
      rettskilder: "grunnlag/RETTSKILDER.md#1-funn-145-utjevningsmandatene-når-intet-parti-kvalifiserer-57-og-59"
    },

    /* ---------- Menneskerettigheter (§§ 94, 95, 97, 100, 113) ---------- */
    "rettigheter.frihet": {
      tittel: "Frihetsberøvelse: kumulative vilkår og treverdig stabilitet (§§ 94 og 113)",
      fil: "grunnlag/Grunnloven/Rettigheter.lean",
      modul: "Grunnloven.Rettigheter",
      definisjon: "Grunnloven.Rettigheter.frihet",
      teorem: "Grunnloven.Rettigheter.frihetAvhengerAvPrøving",
      ekstraTeoremer: ["Grunnloven.Rettigheter.hjemmelAleneIkkeNok", "Grunnloven.Rettigheter.avgjortBestår"],
      utsagn: "Lovhjemmel alene er ikke nok: alle fem vilkårene må være oppfylt, manglende domstolskontroll velter vurderingen, og et avgjort utfall står fast når ukjente felt senere fylles ut.",
      forutsetninger: [
        "Hvert delvilkår («nødvendig», «forholdsmessig», «snarest mulig») er en åpen rettslig standard som oppgis utenfra.",
        "Særregler som varetektsfrister og EMK art. 5 vurderes ikke i skjemaet."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#menneskerettigheter",
      funn: "funn.html#45"
    },
    "rettigheter.lukking": {
      tittel: "Lukket rettsmøte: faste domstolskrav og to alternative grunner (§ 95)",
      fil: "grunnlag/Grunnloven/Rettigheter.lean",
      modul: "Grunnloven.Rettigheter",
      definisjon: "Grunnloven.Rettigheter.lukking",
      teorem: "Grunnloven.Rettigheter.lukkingAvhengerAvGrunn",
      ekstraTeoremer: ["Grunnloven.Rettigheter.lukkingTrengerGrunn", "Grunnloven.Rettigheter.avgjortBestår"],
      utsagn: "Én av de to alternative lukkingsgrunnene (privatliv eller tungtveiende allmenne interesser) er tilstrekkelig dersom de fire grunnkravene til rettergangen er oppfylt; svikter begge, er lukking ikke tillatt.",
      forutsetninger: [
        "Vurderingene av uavhengighet, upartiskhet, rimelig tid og nødvendighet tas inn som typede premisser utenfra.",
        "Prosesslovens nærmere vilkår for lukkede dører (domstolloven § 125) kommer i tillegg."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#menneskerettigheter",
      funn: "funn.html#46"
    },
    "rettigheter.ytring": {
      tittel: "Begrensning av frimodige ytringer: nødvendige, ikke tilstrekkelige vilkår (§§ 100 og 113)",
      fil: "grunnlag/Grunnloven/Rettigheter.lean",
      modul: "Grunnloven.Rettigheter",
      definisjon: "Grunnloven.Rettigheter.ytring",
      teorem: "Grunnloven.Rettigheter.ytringAleneIkkeNok",
      ekstraTeoremer: ["Grunnloven.Rettigheter.utenHjemmel", "Grunnloven.Rettigheter.avgjortBestår"],
      utsagn: "Alle fire vilkår i tredje ledd og § 113 må være oppfylt, men fire «ja» avgjør ikke lovligheten alene fordi f.eks. forbudet mot forhåndssensur i § 100 fjerde ledd gjelder ved siden av.",
      forutsetninger: [
        "Skjemaet prøver bare nødvendige vilkår i § 100 tredje ledd og § 113.",
        "Avveiningen mot ytringsfrihetens begrunnelser er en åpen rettslig standard utenfor Lean."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#menneskerettigheter"
    },
    "rettigheter.tilbakevirkning": {
      tittel: "Forbudet mot tilbakevirkende lover og prøvingsplikt (§§ 89 og 97)",
      fil: "grunnlag/Grunnloven/Rettigheter.lean",
      modul: "Grunnloven.Rettigheter",
      definisjon: "Grunnloven.Rettigheter.tilbakevirkning",
      teorem: "Grunnloven.Rettigheter.tilbakevirkningHindrerAnvendelse",
      ekstraTeoremer: ["Grunnloven.Rettigheter.sperreUtenPrøvingsplikt", "Grunnloven.Rettigheter.sammeVurdering"],
      utsagn: "Er anvendelsen vurdert som forbudt tilbakevirkning, sperrer § 97 uavhengig av om sak er reist; når sak reises, utløses domstolens prøvingsplikt etter § 89 med uendret § 97-vurdering.",
      forutsetninger: [
        "Selve den rettslige klassifiseringen av om tilbakevirkningen er «særlig urimelig eller urettferdig» (uegentlig) eller ulovlig (egentlig), ligger utenfor modellen.",
        "Skjemaet vurderer ikke datoer eller overgangsordninger."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#menneskerettigheter",
      funn: "funn.html#8"
    },
    "sak.tilbakevirkning": {
      tittel: "Saksnotatet om § 97: vurdering, prøvingsplikt og ubrukte opplysninger",
      fil: "grunnlag/Grunnloven/Saksnotat.lean",
      modul: "Grunnloven.Saksnotat",
      definisjon: "Grunnloven.Saksnotat.vurderSak",
      teorem: "Grunnloven.Saksnotat.faktaBrukesIkke",
      ekstraTeoremer: ["Grunnloven.Saksnotat.seksUtfall", "Grunnloven.Saksnotat.søksmålEndrerIkkeVurderingen", "Grunnloven.Saksnotat.presiseringBevares", "Grunnloven.Saksnotat.ettEndretPremiss"],
      utsagn: "Utfallet følger bare av brukerens vurdering av om anvendelsen er forbudt tilbakevirkning. Tidslinje, belegg, momenter og normvalg endrer det ikke, og et søksmål endrer bare prøvingsplikten.",
      forutsetninger: [
        "Om anvendelsen er forbudt tilbakevirkning, er brukerens rettslige vurdering og inndata til modellen.",
        "Bare §§ 89 og 97 prøves. EMK P1-1, andre grunnlag for motstrid og overgangsregler holdes utenfor.",
        "Momentene og domsavsnittene fra HR-2016-389-A styrer argumentene i notatet, ikke utfallet."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#menneskerettigheter",
      rettskilder: "grunnlag/saker/pensjonsregulering.md"
    },

    /* ---------- Tilstandsmaskinen (Kjerne, Livlighet, Vranglaas) ---------- */
    "tilstand.livlig": {
      tittel: "Livlig statstilstand: konstruktive stier videre",
      fil: "grunnlag/Grunnloven/Livlighet.lean",
      modul: "Grunnloven.Livlighet",
      definisjon: "Grunnloven.Kjerne.KanNå",
      teorem: "Grunnloven.Livlighet.samletLivlighet",
      ekstraTeoremer: [
        "Grunnloven.Vranglås.klassifiser_livlig_har_handling",
        "Grunnloven.Livlighet.livlighetLovTilAvslutning",
        "Grunnloven.Livlighet.livlighetInnkallingVedDød",
        "Grunnloven.Livlighet.livlighetGrunnlovsendring"
      ],
      utsagn: "Fra en grunntilstand som oppfyller RenForutsetning finnes eksplisitte, lovlige handlingsstier for Stortinget, regjeringen og domstolene (samletLivlighet), samt egne livlighetsbevis for lovgang, regentskap og grunnlovsendring.",
      forutsetninger: [
        "Tilstandsmaskinen modellerer 25 utvalgte grunnlovshandlinger over én felles global tilstand.",
        "samletLivlighet forutsetter RenForutsetning (Storting gjenopprettbart, regjering gjenopprettbar, sak løsbar).",
        "Livlighet forutsetter at aktørene faktisk velger lovlige handlinger langs den konstruktive stien."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#felles-grunnlovskjerne-og-tilstandsmaskin"
    },
    "tilstand.løsbarSperre": {
      tittel: "Løsbar kryssparagraf-sperre (ikke vranglås)",
      fil: "grunnlag/Grunnloven/Vranglaas.lean",
      modul: "Grunnloven.Vranglaas",
      definisjon: "Grunnloven.Kjerne.LøsbarSperre",
      teorem: "Grunnloven.Vranglås.løsbarSperreMistillitSanksjon",
      ekstraTeoremer: [
        "Grunnloven.Vranglås.løsbarSperreUnderbemanningSanksjon",
        "Grunnloven.Vranglås.sperreKlasse_ikke_vranglås",
        "Grunnloven.Vranglås.sperreKlasse_livlig"
      ],
      utsagn: "Én konkret handling (som lovsanksjon) er sperret i gjeldende tilstand, men en endelig sekvens av lovlige handlinger (avskjed, nytt statsråd, konstituering eller ed) gjenoppretter handlefriheten.",
      forutsetninger: [
        "Klassifiseringen skiller mellom midlertidige sperrer med lovlig omvei og uløselige vranglåser.",
        "Overgangsreglene i kjerneregler.js er kryssjekket i 1 500 overganger mot tester/Kjerne.lean."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#felles-grunnlovskjerne-og-tilstandsmaskin"
    },
    "tilstand.vranglåsValg145": {
      tittel: "Global vranglås i valgoppgjøret (funn 145)",
      fil: "grunnlag/Grunnloven/Vranglaas.lean",
      modul: "Grunnloven.Vranglaas",
      definisjon: "Grunnloven.Kjerne.VranglåsFor",
      teorem: "Grunnloven.Vranglås.vranglåsValg145",
      ekstraTeoremer: [
        "Grunnloven.Vranglås.valgKanFullføres_iff",
        "Grunnloven.Vranglås.klassifiser_valg145_gir_vranglås",
        "Grunnloven.Krise.krisefullmakter_løser_ikke_kjerneVranglås145",
        "Grunnloven.Krise.krisefullmakter_kan_utstedes_i_vranglås145"
      ],
      utsagn: "Når stemmene er avgitt med 0 kvalifiserte partier, er mangelen på kvalifiserte partier en global invariant over alle 28 handlinger — inkludert provisorisk anordning (§ 17) og forskrift etter beredskapsloven § 3: ingen lovlig sti kan noen gang fullføre valgoppgjøret eller konstituere Stortinget.",
      forutsetninger: [
        "Overgangsreglene i Kjerne.utførSteg gir ingen av de 28 handlingene (inkludert § 17 og beredskapsloven § 3) adgang til å omfordele stemmer eller fravike § 59 tredje ledd (rettslig underbygget av Lovlag.ingenGrunnlovsmessigOppgjørsregelLøser145).",
        "Ulovfestet konstitusjonell nødrett inngår ikke som lovlig handling i tilstandsmaskinen."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#felles-grunnlovskjerne-og-tilstandsmaskin",
      funn: "funn.html#145",
      rettskilder: "grunnlag/RETTSKILDER.md#1-funn-145-utjevningsmandatene-når-intet-parti-kvalifiserer-57-og-59"
    },
    "tilstand.vranglåsDommer137": {
      tittel: "Global vranglås i domstolene (funn 137)",
      fil: "grunnlag/Grunnloven/Vranglaas.lean",
      modul: "Grunnloven.Vranglaas",
      definisjon: "Grunnloven.Kjerne.VranglåsFor",
      teorem: "Grunnloven.Vranglås.vranglåsDommer137",
      ekstraTeoremer: [
        "Grunnloven.Vranglås.sakKanAvgjøresITide_iff",
        "Grunnloven.Vranglås.klassifiser_dommer137_gir_vranglås",
        "Grunnloven.Krise.krisefullmakter_løser_ikke_kjerneVranglås137",
        "Grunnloven.Krise.krisefullmakter_kan_utstedes_i_vranglås137"
      ],
      utsagn: "Under den vide lesningen av § 90 og med fast dommertall i kjernen kan ingen lovlig handlingsrekke over noen av de 28 handlingene — heller ikke de innebygde overgangene for § 17 og beredskapsloven § 3 — avgjøre saken innen fristen uten å bryte enten § 90 eller § 95.",
      forutsetninger: [
        "Fristen representerer en konkret overskridelse av «rimelig tid» (§ 95).",
        "Modellen forutsetter den vide lesningen av § 90 (dommer90 = alle) og fast dommertall uten tilgjengelig sideordnet eller konstituert dommer (under den snevre lesningen kan beredskapsloven § 3 fravike vanlig lov som domstolloven §§ 55 e–f), og ulovfestet konstitusjonell nødrett inngår ikke i tilstandsmaskinen."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#felles-grunnlovskjerne-og-tilstandsmaskin",
      funn: "funn.html#137",
      rettskilder: "grunnlag/RETTSKILDER.md#2-funn-137-rimelig-tid-mot-utnevnelseskravet-90-og-95"
    },
    "tilstand.vranglåsFristBrutt": {
      tittel: "Global vranglås: fristen for rimelig tid er allerede passert (§ 95)",
      fil: "grunnlag/Grunnloven/Vranglaas.lean",
      modul: "Grunnloven.Vranglaas",
      definisjon: "Grunnloven.Kjerne.VranglåsFor",
      teorem: "Grunnloven.Vranglås.vranglåsFristAlleredeBrutt",
      ekstraTeoremer: ["Grunnloven.Vranglås.klassifiser_fristBrutt_gir_vranglås"],
      utsagn: "Fordi klokken bare går fremover i tilstandsmaskinen, kan en sak hvis frist allerede er overskredet, ikke lenger bringes tilbake innenfor fristen av noen lovlig handling.",
      forutsetninger: [
        "Tidsklokken er monotont voksende i alle 28 handlinger.",
        "I praksis møtes et inntrådt fristbrudd med kompensasjon i etterkant (jf. HR-2016-225-S i RETTSKILDER.md)."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#felles-grunnlovskjerne-og-tilstandsmaskin",
      funn: "funn.html#137",
      rettskilder: "grunnlag/RETTSKILDER.md#2-funn-137-rimelig-tid-mot-utnevnelseskravet-90-og-95"
    },

    /* ---------- Tolkningsprofiler og konsistenskart ---------- */
    "profiler.minimal": {
      tittel: "Globalminimum over alle 4 096 tolkningsprofiler",
      fil: "grunnlag/Grunnloven/Konsistenskart.lean",
      modul: "Grunnloven.Konsistenskart",
      definisjon: "Grunnloven.Konsistenskart.evaluerSituasjon",
      teorem: "Grunnloven.Konsistenskart.nærliggendeErMinimal",
      ekstraTeoremer: [
        "Grunnloven.Konsistenskart.ingenProfilUtenMotstrid",
        "Grunnloven.Konsistenskart.bro_s145_komplettValgoppgjør_iff",
        "Grunnloven.Konsistenskart.bro_s145_valgoppgjør",
        "Grunnloven.Konsistenskart.kartSumFjorten"
      ],
      utsagn: "Den nærliggende profilen gir nøyaktig 1 motstrid (funn 145), 0 hull og 0 tomme regler — og ingen av de 4 096 tolkningsprofilene fjerner funn 145.",
      forutsetninger: [
        "Alle 4 096 profiler er evaluert over de 14 dokumenterte grunnlovssituasjonene (57 344 vurderinger kryssjekket mot Lean).",
        "Konsistenskartet viser hvilke konsekvenser hver tolkningsprofil har, ikke hvilken profil som er gjeldende rett."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#normativt-rammeverk-og-tolkningsprofiler",
      funn: "funn.html#145"
    },
    "profiler.generell": {
      tittel: "Konsistenskart for valgt tolkningsprofil (14 situasjoner)",
      fil: "grunnlag/Grunnloven/Konsistenskart.lean",
      modul: "Grunnloven.Konsistenskart",
      definisjon: "Grunnloven.Konsistenskart.evaluerSituasjon",
      teorem: "Grunnloven.Konsistenskart.ingenProfilUtenMotstrid",
      ekstraTeoremer: [
        "Grunnloven.Konsistenskart.bro_s145_komplettValgoppgjør_iff",
        "Grunnloven.Konsistenskart.kartSumFjorten",
        "Grunnloven.Konsistenskart.pliktSkillerMotstridFraTomRegel",
        "Grunnloven.Konsistenskart.strengOrdlydProfil"
      ],
      utsagn: "Hver av de 14 situasjonene klassifiseres entydig som motstrid, hull, tom regel eller konsistent ut fra normsettet under den valgte tolkningsprofilen, og minst én motstrid (funn 145) består alltid.",
      forutsetninger: [
        "Normsettet skiller førsteordens mellom plikt, forbud, tillatelse, kompetanse og vern (Normer.lean).",
        "Hver situasjon har et eget broteorem som knytter den til den opprinnelige enkeltmodulen."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#normativt-rammeverk-og-tolkningsprofiler",
      funn: "funn.html#145"
    },

    /* ---------- Lovlaget og historiske snitt ---------- */
    "lovlag.valg": {
      tittel: "Valglov-grensesnittet under §§ 50, 51, 55, 57 og 59",
      fil: "grunnlag/Grunnloven/Lovlag.lean",
      modul: "Grunnloven.Lovlag",
      definisjon: "Grunnloven.Lovlag.prøvValglov",
      teorem: "Grunnloven.Lovlag.prøvValglov_iff",
      ekstraTeoremer: [
        "Grunnloven.Lovlag.valgloven2023_gyldig",
        "Grunnloven.Lovlag.reserveregelBryterGrunnloven",
        "Grunnloven.Lovlag.gyldigValglovLøserIkke145",
        "Grunnloven.Lovlag.reserveregelUtenSperre_bryter_59",
        "Grunnloven.Lovlag.omgjørUtjevningTilDirekte_bryter_59",
        "Grunnloven.Lovlag.ingenGrunnlovsmessigOppgjørsregelLøser145",
        "Grunnloven.Lovlag.oppgjørsregelFor_oppfyller_59_iff"
      ],
      utsagn: "Den beregnbare kontrollen samsvarer eksakt med Prop-kravet ValglovKrav. I tillegg beviser ingenGrunnlovsmessigOppgjørsregelLøser145 generelt og uten boolsk flagg — direkte fra Valgoppgjor.GyldigValgoppgjør og § 59 — at ingen lovfestet oppgjørsregel kan gi et gyldig oppgjør når intet parti kvalifiserer (verken ved utjevning under § 59 tredje ledd eller ved omgjøring av de 19 utjevningsmandatene til direktemandater).",
      forutsetninger: [
        "Grensesnittet kontrollerer de grunnlovsfestede rammene (alder, 169 mandater, 19 distrikter, 4 %-sperre), ikke detaljer i valglovens forskrifter.",
        "For å tillate en reserveregel for funn 145 kreves en grunnlovsendring etter § 121."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#lovlaget-under-grunnloven-og-historiske-snitt",
      funn: "funn.html#145"
    },
    "lovlag.domstol": {
      tittel: "Domstollov-grensesnittet under §§ 88, 89, 90 og 91",
      fil: "grunnlag/Grunnloven/Lovlag.lean",
      modul: "Grunnloven.Lovlag",
      definisjon: "Grunnloven.Lovlag.prøvDomstollov",
      teorem: "Grunnloven.Lovlag.prøvDomstollov_iff",
      ekstraTeoremer: [
        "Grunnloven.Lovlag.domstolloven_gyldig_faste",
        "Grunnloven.Lovlag.domstolloven_strider_alle",
        "Grunnloven.Lovlag.domstollov_verner_under_70"
      ],
      utsagn: "Om gjeldende domstollov (§ 55 f) er forenlig med § 90, avhenger eksakt av om «dommere» leses om bare fast utnevnte eller også om konstituerte dommere; aldersgrensen kan aldri settes under 70 år.",
      forutsetninger: [
        "Domstollovens øvrige regler om habilitet og sideordnet dommer (§ 55 e) ligger utenfor typeklassen.",
        "Se RETTSKILDER.md for Innst. 314 S (2023–2024), NOU 2020: 11 og EMD-praksis."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#lovlaget-under-grunnloven-og-historiske-snitt",
      funn: "funn.html#137",
      rettskilder: "grunnlag/RETTSKILDER.md#2-funn-137-rimelig-tid-mot-utnevnelseskravet-90-og-95"
    },
    "lovlag.orden": {
      tittel: "Forretningsorden-grensesnittet under §§ 73, 74, 76 og 84",
      fil: "grunnlag/Grunnloven/Lovlag.lean",
      modul: "Grunnloven.Lovlag",
      definisjon: "Grunnloven.Lovlag.prøvForretningsorden",
      teorem: "Grunnloven.Lovlag.prøvForretningsorden_iff",
      ekstraTeoremer: [
        "Grunnloven.Lovlag.forretningsordenGjeldende_gyldig",
        "Grunnloven.Lovlag.hurtiglovBryter76",
        "Grunnloven.Lovlag.forretningsorden_sikrer_oppmøte"
      ],
      utsagn: "Stortingets forretningsorden må overholde minstegrensene for oppmøte (85 vanlig / 113 grunnlov), to gangers lovbehandling med minst tre dagers mellomrom, statsrådenes møterett og åpne møter som hovedregel.",
      forutsetninger: [
        "Gjelder forretningsordenens skranker direkte mot Grunnlovens tekst, ikke interne komité- og debattregler."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#lovlaget-under-grunnloven-og-historiske-snitt"
    },
    "lovlag.riksrett": {
      tittel: "Riksrettslov-grensesnittet under § 86",
      fil: "grunnlag/Grunnloven/Lovlag.lean",
      modul: "Grunnloven.Lovlag",
      definisjon: "Grunnloven.Lovlag.prøvRiksrettslov",
      teorem: "Grunnloven.Lovlag.prøvRiksrettslov_iff",
      ekstraTeoremer: [
        "Grunnloven.Lovlag.riksrettergangsloven_gyldig_lovKanErstatte",
        "Grunnloven.Lovlag.riksrettergangsloven_strider_streng",
        "Grunnloven.Lovlag.riksrettslov_streng_gir_hull143"
      ],
      utsagn: "Riksretten må ha seks stortingsvalgte og fem høyesterettsdommere, ingen anke og minst 15 års foreldelse; om loven kan gi stedfortredere for høyesterettsdommere, avhenger av lesningen av § 86 tredje ledd.",
      forutsetninger: [
        "Streng lesning av § 86 tredje ledd utelukker lovfestede stedfortredere og leder direkte til hull 143."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#lovlaget-under-grunnloven-og-historiske-snitt",
      funn: "funn.html#143"
    },
    "lovlag.menneskerett": {
      tittel: "Menneskerettslov-grensesnittet under § 92",
      fil: "grunnlag/Grunnloven/Lovlag.lean",
      modul: "Grunnloven.Lovlag",
      definisjon: "Grunnloven.Lovlag.prøvMenneskerettslov",
      teorem: "Grunnloven.Lovlag.prøvMenneskerettslov_iff",
      ekstraTeoremer: [
        "Grunnloven.Lovlag.menneskerettsloven1999_gyldig",
        "Grunnloven.Lovlag.utenSikringBryter92",
        "Grunnloven.Lovlag.menneskerettslov_oppfyller_92"
      ],
      utsagn: "En gyldig menneskerettslov etter § 92 må sikre både respekt og effektiv gjennomføring uten å svekke Grunnlovens eget kapittel E.",
      forutsetninger: [
        "§ 92 tolkes her som en grunnlovsplikt til respekt og sikring uten å gi konvensjoner grunnlovs rang (jf. HR-2016-2554-P)."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#lovlaget-under-grunnloven-og-historiske-snitt"
    },
    "lovlag.forslag": {
      tittel: "Konsekvenskontroll av grunnlovsforslag mot alle 15 lovinstanser",
      fil: "grunnlag/Grunnloven/Lovlag.lean",
      modul: "Grunnloven.Lovlag",
      definisjon: "Grunnloven.Lovlag.vurderForslagEffekt",
      teorem: "Grunnloven.Lovlag.reserveregelForslagÅpner59",
      ekstraTeoremer: [
        "Grunnloven.Lovlag.stemmerett16RokkerValgloven",
        "Grunnloven.Lovlag.innstillingAlleRokkerDomstolloven",
        "Grunnloven.Lovlag.stedfortrederForslagRedderRiksrettslov"
      ],
      utsagn: "Alle 480 kombinasjoner av lesning, grunnlovsforslag og lovinstans er kryssjekket mot Lean: modellen viser nøyaktig hvilke gjeldende lover som rokkes eller åpnes av hvert forslag.",
      forutsetninger: [
        "Forslagene modellerer isolerte endringer i enkeltkrav; overgangsbestemmelser og følgelover er ikke modellert."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#lovlaget-under-grunnloven-og-historiske-snitt"
    },
    "lovlag.historikk": {
      tittel: "Diakron konsistensanalyse 1814–2026 (seks grunnlovssnitt)",
      fil: "grunnlag/Grunnloven/Historikk.lean",
      modul: "Grunnloven.Historikk",
      definisjon: "Grunnloven.Historikk.vurderHistorisk",
      teorem: "Grunnloven.Historikk.snitt2026_samsvarer_med_konsistenskart",
      ekstraTeoremer: [
        "Grunnloven.Historikk.funn145_oppsto_i_1990",
        "Grunnloven.Historikk.funn137_oppsto_etter_2014",
        "Grunnloven.Historikk.motstridsutvikling_nærliggende",
        "Grunnloven.Historikk.motstridsutvikling_streng"
      ],
      utsagn: "2026-snittet samsvarer eksakt med konsistenskartet, funn 145 oppsto først da 4 %-sperren og utjevningsmandatene kom inn før 1990-snittet, og funn 137 oppsto først med § 90-reformen etter 2014.",
      forutsetninger: [
        "De seks tidssnittene (1814, 1884, 1905, 1990, 2014, 2026) modellerer utvalgte strukturelle grunnlovsregler, ikke den fullstendige historiske ordlyden.",
        "Alle 24 576 kombinasjoner av 6 snitt × 4 096 profiler er kryssjekket mot tester/Lovlag.lean."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#lovlaget-under-grunnloven-og-historiske-snitt"
    },

    /* ---------- Dokument 12-laboratoriet 2025–2029 (milepæl 7) ---------- */
    "lovlag.dok12": {
      tittel: "Ti reelle Dokument 12-forslag mot lovlaget og konsistenskartet",
      fil: "grunnlag/Grunnloven/Dokument12.lean",
      modul: "Grunnloven.Dokument12",
      definisjon: "Grunnloven.Dokument12.evaluerDok12Situasjon",
      teorem: "Grunnloven.Dokument12.ingenDok12LøserFunn145",
      ekstraTeoremer: [
        "Grunnloven.Dokument12.dok12_35_rokkerValgloven",
        "Grunnloven.Dokument12.dok12_27_rokkerValgloven",
        "Grunnloven.Dokument12.dok12_34_løser148",
        "Grunnloven.Dokument12.dok12_13_løserTreFunn",
        "Grunnloven.Dokument12.dok12_19_derogasjonSkiller95Fra16Og145",
        "Grunnloven.Dokument12.dok12_15_stengerToVedtakISammePeriode"
      ],
      utsagn: "Intet av de ti reelle Dokument 12-forslagene fra 2023–2024 løser funn 145 (§§ 57 og 59) under noen av de 4 096 tolkningsprofilene — heller ikke ved vedtatt nødderogasjon etter ny § 113 b, fordi §§ 57 og 59 er strukturregler utenfor rettighetsderogasjonen. 12:35 og 12:27 rokker ved gjeldende valglov, 12:34 gjør funn 148 konsistent, og 12:13 gjør funn 148, 151 og 154 konsistente.",
      forutsetninger: [
        "Status og voteringer er registrert per desember 2026 fra Stortingets åpne data (kilder/dokument12_2025_2029.json).",
        "Bare de grunnlovsrelevante vilkårene som er formalisert i Lovlag.lean og Konsistenskart.lean prøves; overgangsregler og følgelover er ikke modellert.",
        "For 12:41 (§ 89) og 12:17 (§ 76) markerer modellen lovtilpasningsbehov (en taus lov blir ikke automatisk ugyldig i sin helhet).",
        "Under 12:19 modelleres Alternativ 1 (vedtatt derogasjon inntil 30 dager om gangen med 2/3 flertall); skillet i dok12_19_derogasjonSkiller95Fra16Og145 er bevist for profiler med dommer90 = alle og religion = likVern, og EMK art. 6 krever fortsatt egen derogasjon etter EMK art. 15.",
        "dok12_15_stengerToVedtakISammePeriode er et rent tidsaritmetisk bevis over stortingssesjonene under forutsetningene fra Valgkrav.lean.",
        "Modellen avgjør verken politiske vurderinger eller gjeldende lovtolkning."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#dokument-12-laboratorium-for-20252029",
      funn: "funn.html#145"
    },

    /* ---------- Parlamentarisme, budsjettlås og krise (milepæl 8) ---------- */
    "tilstand.parl.livlig": {
      tittel: "Livlig parlamentarisk drift med flertallsgrunnlag (§§ 15, 73, 75 a, 75 d)",
      fil: "grunnlag/Grunnloven/Parlamentarisme.lean",
      modul: "Grunnloven.Parlamentarisme",
      definisjon: "Grunnloven.Parlamentarisme.klassifiserParl",
      teorem: "Grunnloven.Parlamentarisme.klassifiserParl_livlig_eksempel",
      ekstraTeoremer: [
        "Grunnloven.Parlamentarisme.harFlertall_bro_storting",
        "Grunnloven.Parlamentarisme.mistillit_krever_flertall"
      ],
      utsagn: "En flertallsregjering (≥ 85 av 169) med vedtatt budsjett, gyldig skattevedtak innen § 75 a-fristen og ingen åpen krise eller opplysningsmangel klassifiseres som livlig; flertallskravet samsvarer med `Storting.flertall` ved fullt oppmøte (169).",
      forutsetninger: [
        "Modellen forutsetter fullt oppmøte på Stortinget (169 avgitte stemmer), slik at vanlig flertall etter § 73 er minst 85 stemmer (ved lavere lovlig oppmøte avgjør flertall av avgitte stemmer, jf. Storting.flertall).",
        "Modellen skiller rettslige vedtaksgrenser fra politiske forhandlinger."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#krise-parlamentarisme-og-rettighetssamspill"
    },
    "tilstand.parl.mindretallsstyre": {
      tittel: "Negativ parlamentarisme: lovlig mindretallsregjering uten eget flertall (§ 15)",
      fil: "grunnlag/Grunnloven/Parlamentarisme.lean",
      modul: "Grunnloven.Parlamentarisme",
      definisjon: "Grunnloven.Parlamentarisme.klassifiserParl",
      teorem: "Grunnloven.Parlamentarisme.mindretallsregjering_lovlig_uten_flertall",
      ekstraTeoremer: [
        "Grunnloven.Parlamentarisme.harFlertall_bro_storting",
        "Grunnloven.Parlamentarisme.mistillit_krever_flertall",
        "Grunnloven.Parlamentarisme.tapt_kabinettspørsmål_utløser_avgang"
      ],
      utsagn: "Under negativ parlamentarisme (vist i modellen på konkrete eksempeltilstander, bl.a. 60 av 169 mandater) kan en mindretallsregjering styre lovlig så lenge intet flertall vedtar mistillit (§ 15) og intet kabinettspørsmål tapes.",
      forutsetninger: [
        "Regjeringen trenger ikke positivt tillitsvotum ved tiltredelsen, men må søke flertall i Stortinget for budsjett- og skattevedtak (§§ 75 d og 75 a).",
        "Flertallsgrensen på 85 gjelder ved fullt oppmøte (169); ved lavere lovlig oppmøte gjelder vanlig flertall av avgitte stemmer (§ 73).",
        "Kabinettspørsmål bygger på fast parlamentarisk praksis knyttet til § 15."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#krise-parlamentarisme-og-rettighetssamspill"
    },
    "tilstand.parl.budsjettlås": {
      tittel: "Budsjettlås og skatteutløp er løsbare sperrer, ikke vranglåser (§§ 15, 75 a, 75 d)",
      fil: "grunnlag/Grunnloven/Parlamentarisme.lean",
      modul: "Grunnloven.Parlamentarisme",
      definisjon: "Grunnloven.Parlamentarisme.ParlLøsbarSperre",
      teorem: "Grunnloven.Parlamentarisme.budsjettlås_løsbar_generell",
      ekstraTeoremer: [
        "Grunnloven.Parlamentarisme.utbetaling_sperret_ved_budsjettlås",
        "Grunnloven.Parlamentarisme.budsjettlås_er_løsbar_ved_forlik",
        "Grunnloven.Parlamentarisme.budsjettlås_er_løsbar_ved_midlertidig",
        "Grunnloven.Parlamentarisme.budsjettlås_er_løsbar_ved_regjeringsskifte",
        "Grunnloven.Parlamentarisme.skatt_utløper_etter_neste_år",
        "Grunnloven.Parlamentarisme.provisorisk17_kan_ikke_løse_budsjettlås"
      ],
      utsagn: "Uten vedtatt budsjett eller midlertidig fullmakt er ordinære utbetalinger sperret (§ 75 d), og skattevedtak utløper etter neste kalenderår (§ 75 a). `budsjettlås_løsbar_generell` viser generelt for enhver samlet stortingstilstand uten urettet § 82-mangel at sperren er løsbar ved budsjettforlik, og de kuraterte stiene viser i tillegg midlertidig fullmakt og regjeringsskifte, mens provisorisk anordning (§ 17) er sperret når Stortinget er samlet.",
      forutsetninger: [
        "Lovbundne utbetalinger og tidligere flerårige fullmakter holdes utenfor den forenklede budsjettmodellen.",
        "I praksis vedtas statsbudsjettet før årsskiftet; årsskiftet i modellen nullstiller budsjettet for å prøve skatteutløpet i § 75 a."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#krise-parlamentarisme-og-rettighetssamspill"
    },
    "tilstand.parl.regjeringskrise": {
      tittel: "Regjeringskrise etter mistillit eller tapt kabinettspørsmål (§ 15)",
      fil: "grunnlag/Grunnloven/Parlamentarisme.lean",
      modul: "Grunnloven.Parlamentarisme",
      definisjon: "Grunnloven.Parlamentarisme.utførParlSteg",
      teorem: "Grunnloven.Parlamentarisme.bro_til_kjerne_mistillit",
      ekstraTeoremer: [
        "Grunnloven.Parlamentarisme.tapt_kabinettspørsmål_utløser_avgang",
        "Grunnloven.Parlamentarisme.budsjettlås_er_løsbar_ved_regjeringsskifte"
      ],
      utsagn: "Vedtatt mistillit (§ 15) eller tapt kabinettspørsmål utløser plikt til å søke avskjed og Kongens plikt til å innvilge søknaden; både `søkAvskjed` og `innvilgAvskjed` speiler direkte `Kjerne.utførSteg`, før ny regjering utnevnes etter § 12.",
      forutsetninger: [
        "Oppgaver for en forretningsregjering («nødvendige forretninger» etter § 15 tredje ledd) vurderes som i Statsraad.lean og Kjerne.lean.",
        "Kabinettspørsmål hviler på fast parlamentarisk praksis og er modellert på linje med § 15."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#krise-parlamentarisme-og-rettighetssamspill"
    },
    "tilstand.parl.opplysningsbrudd82": {
      tittel: "Brudd på regjeringens opplysningsplikt (§ 82) sperrer budsjettvedtak til retting",
      fil: "grunnlag/Grunnloven/Parlamentarisme.lean",
      modul: "Grunnloven.Parlamentarisme",
      definisjon: "Grunnloven.Parlamentarisme.utførParlSteg",
      teorem: "Grunnloven.Parlamentarisme.opplysningsbrudd82_sperrer_og_kan_rettes",
      utsagn: "Et budsjettfremlegg som tilbakeholder nødvendige opplysninger bryter § 82 (`Storting.bruddPåOpplysningsplikt`); sperren er løsbar ved å gi fullstendige opplysninger eller ved regjeringsskifte.",
      forutsetninger: [
        "Om en opplysning er «nødvendig» etter § 82, gis som premiss utenfra.",
        "I gjeldende rett utløser brudd på § 82 primært politisk eller konstitusjonelt ansvar (mistillit § 15 / riksrett § 86); i denne modellen sperrer bruddet også vedtak inntil retting."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#krise-parlamentarisme-og-rettighetssamspill"
    },
    "tilstand.parl.kriseBeredskap": {
      tittel: "Krise- og beredskapstilstand: grenser for § 17 og beredskapsloven § 3",
      fil: "grunnlag/Grunnloven/Parlamentarisme.lean",
      modul: "Grunnloven.Parlamentarisme",
      definisjon: "Grunnloven.Parlamentarisme.utførParlSteg",
      teorem: "Grunnloven.Parlamentarisme.beredskap3_grenser",
      ekstraTeoremer: [
        "Grunnloven.Parlamentarisme.provisorisk17_kan_ikke_løse_budsjettlås",
        "Grunnloven.Krise.beredskap_kan_fravike_lov_ikke_grunnlov"
      ],
      utsagn: "Beredskapsloven § 3 kan fravike vanlig lov ved krig eller krigsfare, men aldri Grunnloven; samlet Storting kan oppheve både beredskapsforskrifter og provisoriske anordninger, og når et ikke-samlet Storting trer sammen (`samleStortinget`), bortfaller en § 17-anordning.",
      forutsetninger: [
        "Modellen bygger på beredskapsloven (lov 15. desember 1950 nr. 7) §§ 1 og 3 og Grunnloven §§ 17 og 75.",
        "Vurderingen av om krig eller krigsfare foreligger, er et premiss utenfra."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#krise-parlamentarisme-og-rettighetssamspill"
    },
    "tilstand.krise": {
      tittel: "Beredskapsloven, §§ 17, 25–28, 30, 75, 82, 93, 113 og konstitusjonell nødrett",
      fil: "grunnlag/Grunnloven/Krise.lean",
      modul: "Grunnloven.Krise",
      definisjon: "Grunnloven.Krise.vurderKriseSak",
      teorem: "Grunnloven.Krise.krisefullmakter_løser_ikke_kjerneVranglås145",
      ekstraTeoremer: [
        "Grunnloven.Krise.prøvBeredskapslov_iff",
        "Grunnloven.Krise.provisorisk_bro_fullmakter",
        "Grunnloven.Krise.beredskap_kan_fravike_lov_ikke_grunnlov",
        "Grunnloven.Krise.militær_mot_innbyggere_krever_lov",
        "Grunnloven.Krise.traktat26_krever_samtykke",
        "Grunnloven.Krise.nødrett_aldri_over_93",
        "Grunnloven.Krise.nødrett_krever_alle_skranker",
        "Grunnloven.Krise.krisefullmakter_løser_ikke_kjerneVranglås137",
        "Grunnloven.Krise.krisefullmakter_kan_utstedes_i_vranglås145",
        "Grunnloven.Krise.krisefullmakter_kan_utstedes_i_vranglås137",
        "Grunnloven.Krise.kjerneProvisorisk17_bro_krise",
        "Grunnloven.Krise.kjerneBeredskap3_bro_krise"
      ],
      utsagn: "§ 17 kan aldri fravike lov eller Grunnloven; beredskapsloven § 3 kan bare fravike vanlig lov ved krig/krigsfare, aldri Grunnloven; begge er bygget inn som egne handlinger i kjernemaskinen (Kjerne.Handling, der overgangene ikke kan endre valg- eller domstolstilstanden), og ikke-vakuum-vitner viser at begge kan utstedes i krigstid mens vranglåsene består (for funn 137 under den vide lesningen av § 90 og fast dommertall). Militær makt mot innbyggere krever lov (§ 25/§ 113); viktige traktater krever stortingssamtykke (§ 26); ulovfestet nødrett ligger utenfor Kjerne.Handling, krever avskåret Storting og kan aldri overstyre § 93.",
      forutsetninger: [
        "Åpne standarder («krigsfare», «særlig stor viktighet», nødrettens nødvendighet og forholdsmessighet) tas inn som eksplisitte boolske premisser.",
        "Formkontrollen samler gyldighetsvilkår (§§ 27–28) og ansvarsplikter (§§ 30, 82); i gjeldende rett utløser §§ 30 og 82 primært politisk/konstitusjonelt ansvar.",
        "Kravet om § 113-hjemmel ved § 17-anordninger er en streng, omstridt lesning (ettersom § 17 selv gir grunnlovshjemmel innen sitt saklige område)."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#krise-parlamentarisme-og-rettighetssamspill",
      funn: "funn.html#145"
    },

    /* ---------- Samspill mellom menneskerettigheter (milepæl 8) ---------- */
    "rettigheter.samspill.ytringPrivatliv": {
      tittel: "Samspill: § 100 ytringsfrihet, § 102 privatliv, § 95 offentlig rettergang og EMK",
      fil: "grunnlag/Grunnloven/Rettighetssamspill.lean",
      modul: "Grunnloven.Rettighetssamspill",
      definisjon: "Grunnloven.Rettighetssamspill.vurderYtringPrivatliv",
      teorem: "Grunnloven.Rettighetssamspill.forhåndssensurSperrerAlltid",
      ekstraTeoremer: [
        "Grunnloven.Rettighetssamspill.ytringKreverHjemmel113",
        "Grunnloven.Rettighetssamspill.lukkingOgReferatforbudSkiller",
        "Grunnloven.Rettighetssamspill.samspillStabil_ytring"
      ],
      utsagn: "Et rettsmøte kan lovlig lukkes etter § 95 av hensyn til privatliv (§ 102) mens et parallelt referatforbud svikter på § 100/§ 113; forhåndssensur utenfor barnevernunntaket i § 100 fjerde ledd sperres alltid, og et påvist brudd består ved videre presisering av ukjente svar.",
      forutsetninger: [
        "Konkret avveining mellom privatliv (§ 102 / EMK art. 8) og ytringsfrihet (§ 100 / EMK art. 10, jf. Axel Springer), samt EMKs klarhetskrav i «foreskrevet ved lov», tas inn gjennom de treverdige premissene.",
        "Lukking av rettsmøte prøves mot § 95 første ledd; § 100 femte ledd og domstolloven § 125 stiller i tillegg lovkrav for begrensninger i retten til å følge forhandlingene."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#krise-parlamentarisme-og-rettighetssamspill",
      funn: "funn.html#46"
    },
    "rettigheter.samspill.miljøPrøving": {
      tittel: "Samspill: § 112 miljørett, § 89 domstolsprøving og EMK art. 8 (§ 92)",
      fil: "grunnlag/Grunnloven/Rettighetssamspill.lean",
      modul: "Grunnloven.Rettighetssamspill",
      definisjon: "Grunnloven.Rettighetssamspill.vurderMiljøPrøving",
      teorem: "Grunnloven.Rettighetssamspill.miljøEMK8KanFelleSelvOm112Passerer",
      ekstraTeoremer: [
        "Grunnloven.Rettighetssamspill.miljøPrøvingspliktFra89",
        "Grunnloven.Rettighetssamspill.miljøPrøvingAvhengerAvStandard",
        "Grunnloven.Rettighetssamspill.miljøKunnskapSelvstendig",
        "Grunnloven.Rettighetssamspill.miljøEtterslektBro",
        "Grunnloven.Rettighetssamspill.samspillStabil_miljø"
      ],
      utsagn: "Om sak er reist styrer domstolens prøvingsplikt etter § 89 uten å endre den materielle vurderingen; Høyesterett i plenum (HR-2020-2472-P) fastslo høy terskel («grovt tilsidesatt») ved stortingsbehandling, men kontrafaktisk vanlig prøving viser standardens betydning, og EMK art. 8 (§ 92) samt § 112 første og andre ledd prøves selvstendig.",
      forutsetninger: [
        "HR-2020-2472-P (Klimasøksmålet) la til grunn høy prøvingsterskel ved stortingsbehandling; «vanlig forholdsmessighet» er tatt med som kontrafaktisk sammenligningsakse.",
        "EMK art. 8-konteksten omfatter EMD-praksis som KlimaSeniorinnen (2024) og Greenpeace Nordic mot Norge (2025); de faglige vurderingene gis utenfra som treverdige svar."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#krise-parlamentarisme-og-rettighetssamspill"
    },
    "rettigheter.samspill.tvangBarn": {
      tittel: "Samspill: § 94 frihetsberøvelse, § 104 barn, § 102 familieliv og absolutt § 93",
      fil: "grunnlag/Grunnloven/Rettighetssamspill.lean",
      modul: "Grunnloven.Rettighetssamspill",
      definisjon: "Grunnloven.Rettighetssamspill.vurderTvangBarnFamilie",
      teorem: "Grunnloven.Rettighetssamspill.absolutt93OverstyrerAlleVilkår",
      ekstraTeoremer: [
        "Grunnloven.Rettighetssamspill.barn104SkjerperFrihetsberøvelse",
        "Grunnloven.Rettighetssamspill.tvang94BroTilRettigheter",
        "Grunnloven.Rettighetssamspill.samspillStabil_tvang"
      ],
      utsagn: "Et brudd på den ufravikelige kjernen i § 93 (dødsstraff, tortur, umenneskelig behandling og slaveri) / EMK art. 3 sperrer alltid i begge normsett uavhengig av alle øvrige vilkår; og når et inngrep berører et barn, skjerper § 104 kravene ut over det isolerte § 94-skjemaet.",
      forutsetninger: [
        "§ 94-delen speiler eksakt `Rettigheter.frihet` (bevist i `tvang94BroTilRettigheter`).",
        "Vurderinger av barnets beste og forholdsmessighet i familieliv tas inn som premisser utenfra."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#krise-parlamentarisme-og-rettighetssamspill",
      funn: "funn.html#45"
    },
    "rettigheter.samspill.reguleringEiendom": {
      tittel: "Samspill: § 105 eiendom, § 97 tilbakevirkning, § 98 likhet, § 113 og § 89",
      fil: "grunnlag/Grunnloven/Rettighetssamspill.lean",
      modul: "Grunnloven.Rettighetssamspill",
      definisjon: "Grunnloven.Rettighetssamspill.vurderReguleringEiendom",
      teorem: "Grunnloven.Rettighetssamspill.reguleringTilbakevirkningOgErstatning",
      ekstraTeoremer: [
        "Grunnloven.Rettighetssamspill.samspillStabil_regulering",
        "Grunnloven.Rettighetssamspill.sperreBestår"
      ],
      utsagn: "Selv med lovhjemmel (§ 113) sperrer forbudt tilbakevirkning (§ 97, koblet direkte til `Domstoler.kanAnvendes`), manglende full erstatning ved avståelse (§ 105, koblet direkte til `Vern.oppfylt105`), usaklig/uforholdsmessig forskjellsbehandling (§ 98) eller uforholdsmessig inngrep under EMK P1-1.",
      forutsetninger: [
        "Rettslig klassifisering av forbudt tilbakevirkning (§ 97) og ekspropriasjonsgrensen (§ 105) gis utenfra.",
        "Sak reist utløser prøvingsplikt etter § 89 uten å endre den materielle vurderingen."
      ],
      tolkning: "grunnlag/TOLKNINGER.md#krise-parlamentarisme-og-rettighetssamspill",
      funn: "funn.html#8"
    }
  };

  var STANDARD_AKSIOMER = ["propext", "Classical.choice", "Quot.sound"];

  function kortNavn(fullt) {
    var i = String(fullt).lastIndexOf(".");
    return i >= 0 ? fullt.slice(i + 1) : String(fullt);
  }

  function hentIndeks() {
    if (rot && rot.BEVIS_INDEKS && rot.BEVIS_INDEKS.symboler) return rot.BEVIS_INDEKS.symboler;
    return null;
  }

  function slåOppSymbol(fullt) {
    var idx = hentIndeks();
    if (!idx || !fullt) return null;
    var r = idx[fullt];
    if (!r) return null;
    return { fil: r[0], linje: r[1], slutt: r[2], slag: r[3], aksiomMaske: r[4] };
  }

  function bevisLenke(fullt, standardFil) {
    var info = slåOppSymbol(fullt);
    var fil = info ? info.fil : (standardFil ? String(standardFil).replace(/^\.\.\//, "").replace(/^grunnlag\//, "") : "");
    var params = [];
    if (fil) params.push("fil=" + encodeURIComponent(fil));
    if (fullt) params.push("symbol=" + encodeURIComponent(fullt));
    var hash = info && info.linje ? "#L" + info.linje : "";
    return "bevis.html" + (params.length ? "?" + params.join("&") : "") + hash;
  }

  function aksiomTekst(maske) {
    if (maske == null) return "Verifisert i Lean uten egne aksiomer eller sorry (Dekning.lean)";
    var liste = [];
    for (var b = 0; b < STANDARD_AKSIOMER.length; b++) {
      if (maske & (1 << b)) liste.push(STANDARD_AKSIOMER[b]);
    }
    if (!liste.length) return "✓ 0 egne aksiomer · 0 sorry · ingen standardaksiomer";
    return "✓ 0 egne aksiomer · 0 sorry · standardaksiomer: " + liste.join(", ");
  }

  function el(tag, klasse, tekst) {
    var n = document.createElement(tag);
    if (klasse) n.className = klasse;
    if (tekst != null) n.textContent = tekst;
    return n;
  }

  function bygg(sporId, opts) {
    var s = BEVISSPOR[sporId];
    if (!s) return null;
    opts = opts || {};

    var teoremInfo = slåOppSymbol(s.teorem);
    var defInfo = slåOppSymbol(s.definisjon);

    var det = el("details", "bevisspor");
    det.setAttribute("data-spor", sporId);
    if (opts.åpen) det.open = true;

    var sum = el("summary", "bevisspor-hode");
    sum.appendChild(el("span", "bevisspor-merke", "Lean-bevis"));
    sum.appendChild(el("code", "bevisspor-kode", kortNavn(s.teorem)));
    if (teoremInfo && teoremInfo.linje) {
      sum.appendChild(el("span", "bevisspor-linje", "linje " + teoremInfo.linje));
    }
    sum.appendChild(el("span", "bevisspor-hint", " · spor og forutsetninger"));
    det.appendChild(sum);

    var kropp = el("div", "bevisspor-kropp");
    kropp.appendChild(el("p", "bevisspor-tittel", s.tittel));
    kropp.appendChild(el("p", "bevisspor-utsagn", opts.detalj ? s.utsagn + " " + opts.detalj : s.utsagn));

    var meta = el("dl", "bevisspor-meta");
    function rad(k, noder) {
      var d = el("div");
      d.appendChild(el("dt", null, k));
      var dd = el("dd");
      noder.forEach(function (x) { dd.appendChild(typeof x === "string" ? document.createTextNode(x) : x); });
      d.appendChild(dd);
      meta.appendChild(d);
    }

    var teoremLenke = el("a", null, s.teorem);
    teoremLenke.href = bevisLenke(s.teorem, s.fil);
    var teoremNoder = [teoremLenke];
    if (teoremInfo && teoremInfo.linje) {
      teoremNoder.push(" (linje " + teoremInfo.linje + ")");
    }
    if (Array.isArray(s.ekstraTeoremer) && s.ekstraTeoremer.length) {
      teoremNoder.push(" · se også ");
      s.ekstraTeoremer.forEach(function (t, idx) {
        if (idx > 0) teoremNoder.push(", ");
        var ea = el("a", null);
        ea.href = bevisLenke(t, s.fil);
        ea.appendChild(el("code", null, kortNavn(t)));
        teoremNoder.push(ea);
      });
    }
    rad("Teorem", teoremNoder);

    var defLenke = el("a", null);
    defLenke.href = bevisLenke(s.definisjon, s.fil);
    defLenke.appendChild(el("code", null, s.definisjon));
    var defNoder = [defLenke];
    if (defInfo && defInfo.linje) {
      defNoder.push(" (linje " + defInfo.linje + ")");
    }
    rad("Definisjon", defNoder);
    rad("Kontroll", [el("span", "bevisspor-aksiom", aksiomTekst(teoremInfo ? teoremInfo.aksiomMaske : null))]);
    kropp.appendChild(meta);

    if (Array.isArray(s.forutsetninger) && s.forutsetninger.length) {
      kropp.appendChild(el("p", "bevisspor-under", "Forutsetninger"));
      var ul = el("ul", "bevisspor-liste");
      s.forutsetninger.forEach(function (f) { ul.appendChild(el("li", null, f)); });
      kropp.appendChild(ul);
    }

    var lenker = el("p", "bevisspor-lenker");
    var viserA = el("a", null, "Åpne i bevisviser" + (teoremInfo && teoremInfo.linje ? " (linje " + teoremInfo.linje + ")" : ""));
    viserA.href = bevisLenke(s.teorem, s.fil);
    lenker.appendChild(viserA);
    lenker.appendChild(document.createTextNode(" · "));
    var kildeA = el("a", null, s.fil.split("/").pop() + " (råfil)");
    kildeA.href = s.fil;
    lenker.appendChild(kildeA);
    if (s.tolkning) {
      lenker.appendChild(document.createTextNode(" · "));
      var tolkA = el("a", null, "Forutsetninger (TOLKNINGER.md)");
      tolkA.href = s.tolkning;
      lenker.appendChild(tolkA);
    }
    if (s.funn) {
      lenker.appendChild(document.createTextNode(" · "));
      var nr = s.funn.split("#")[1];
      var funnA = el("a", null, nr ? "Funn " + nr : "Funn");
      funnA.href = s.funn;
      lenker.appendChild(funnA);
    }
    if (s.rettskilder) {
      lenker.appendChild(document.createTextNode(" · "));
      var rkA = el("a", null, "Rettspraksis og litteratur");
      rkA.href = s.rettskilder;
      lenker.appendChild(rkA);
    }
    kropp.appendChild(lenker);
    det.appendChild(kropp);
    return det;
  }

  /* Oppdaterer eller legger til ett bevisspor i en beholder, og bevarer åpen/lukket-tilstand. */
  function oppdater(beholder, sporId, opts) {
    if (!beholder) return null;
    var eksisterende = beholder.querySelector(":scope > details.bevisspor");
    var åpen = eksisterende ? eksisterende.open : Boolean(opts && opts.åpen);
    var ny = bygg(sporId, Object.assign({}, opts || {}, { åpen: åpen }));
    if (!ny) {
      if (eksisterende) eksisterende.remove();
      return null;
    }
    if (eksisterende) beholder.replaceChild(ny, eksisterende);
    else beholder.appendChild(ny);
    return ny;
  }

  var api = { BEVISSPOR: BEVISSPOR, bygg: bygg, oppdater: oppdater, bevisLenke: bevisLenke };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  if (rot) rot.Bevisspor = api;
})(typeof window !== "undefined" ? window : null);
