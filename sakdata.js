/* Saksarbeid etter § 97 (milepæl 11): kilde, domsavsnitt, momenter og eksempelsak.
   Sitatene er ordrett hentet fra kilder/rettspraksis/sak2015-1740.txt.
   tester/kontroller.cjs avviser et sitat som ikke står i kilden. */
(function (rot) {
  "use strict";

  var KILDE = {
    id: "HR-2016-389-A",
    tittel: "Høyesteretts dom 19. februar 2016, HR-2016-389-A (sak nr. 2015/1740)",
    kort: "HR-2016-389-A",
    parter: "Carl-Ivar Hagen mot staten v/Statens pensjonskasse",
    tema: "Ny regulering av løpende stortingspensjon prøvd mot Grunnloven § 97 og EMK P1-1",
    resultat: "Anken forkastet enstemmig. Ikke strid med § 97 (avsnitt 116) eller EMK P1-1 (avsnitt 126).",
    url: "https://www.domstol.no/globalassets/upload/hret/avgjorelser/2016/avgjorelser-februar-2016/sak2015-1740.pdf",
    lokal: "grunnlag/kilder/rettspraksis/sak2015-1740.pdf",
    tekst: "grunnlag/kilder/rettspraksis/sak2015-1740.txt",
    sha256: "fb02f609f72ee4fda38e6e196cf2d3bd59a1f3a5d9bb28a73b73c3dfbedef33c",
    kontrollert: "2026-12-19"
  };

  /* Avsnitt med ordrette utdrag. «rolle» sier hva avsnittet brukes til. */
  var AVSNITT = {
    63: { rolle: "Partenes utgangspunkt", sitat: "Partene er enige om at Hagens rettsposisjon i prinsippet er vernet av Grunnloven § 97, at det er tale om en tilbakevirkning, og at denne tilbakevirkningen er til skade for ham." },
    64: { rolle: "Inngang til tidligere praksis", sitat: "Plenumsdommen om strukturkvoter inntatt i Rt. 2013 side 1345 er den siste avgjørelsen fra Høyesterett som drøfter tilbakevirkningsspørsmålet i sin fulle bredde." },
    65: { rolle: "Borthen-dommen om trygd", sitat: "må anses for å rette seg mot særlig urimelig eller urettferdig tilbakevirkning." },
    66: { rolle: "Momentene i avveiningen", sitat: "Inn i avveiningen vil blant annet komme hvilke rettigheter eller posisjoner inngrepet gjelder, hvilket grunnlag den enkelte eller en gruppe har for sine forventninger, om inngrepet er plutselig og betydelig og om fordelingen av byrdene rammer den enkelte eller en gruppe særlig hardt." },
    67: { rolle: "Thunheim-dommen", sitat: "Flertallet bygget på den samme normen i Thunheim-dommen Rt. 1996 side 1440, som også gjaldt trygderettigheter." },
    69: { rolle: "Arves trafikkskole, annen norm", sitat: "åpner for mellomvarianter mellom et absolutt forbud og en helhetsvurdering hvor bare den særlig urimelige eller urettferdige tilbakevirkning er forbudt" },
    72: { rolle: "Strukturkvotedommen og mindretallets norm", sitat: "Et mindretall mente at normen måtte være \"sterke samfunnsmessige hensyn\", jf. avsnitt 217." },
    76: { rolle: "Kjernespørsmålet", sitat: "Fra denne gjennomgåelsen slutter jeg at kjernespørsmålet er hvor sterkt tilbakevirkningselementet er." },
    76.1: { avsnitt: 76, rolle: "Hovedregel ved direkte tilbakevirkning", sitat: "Hvis loven direkte knytter tyngende rettsvirkninger til tidligere hendelser, er loven som hovedregel grunnlovsstridig." },
    76.2: { avsnitt: 76, rolle: "Hovedregel ved utøvelse fremover", sitat: "Gir loven derimot bare regler om hvordan en allerede etablert posisjon skal utøves, er hovedregelen den motsatte." },
    77: { rolle: "Konkret vurdering og helhet", sitat: "Vurderingen må skje konkret for dem som er parter i saken, men det må kunne tas hensyn til helheten ved lovreguleringen" },
    83: { rolle: "Avledet ytelse", sitat: "Blant annet på bakgrunn av at ektefellepensjonen ble ansett å ha en mer avledet karakter, kom Høyesterett enstemmig til at det ikke var tale om en grunnlovsstridig tilbakevirkning." },
    86: { rolle: "Sterkere vern for statspensjon", sitat: "Jeg ser det slik at disse pensjonene dermed nyter et sterkere vern mot inngrep enn det som gjelder for trygderettigheter og sosiale ytelser for øvrig." },
    87: { rolle: "Normvalget i saken", sitat: "Det dreier seg om en lovendring som griper inn i utøvelsen av en etablert rettsposisjon, hvor tilbakevirkningselementet er lite fremtredende." },
    87.1: { avsnitt: 87, rolle: "Borthen-normen legges til grunn", sitat: "Jeg tar derfor utgangspunkt i \"Borthen-normen\"." },
    91: { rolle: "Inngrepets art", sitat: "Dette fremstår ikke som et omfattende inngrep." },
    93: { rolle: "Fradraget er kjernen i tapet", sitat: "Fratrekket på 0,75 prosentpoeng er dermed det sentrale elementet i tapsvurderingen." },
    92: { rolle: "Departementets vurdering av virkningen", sitat: "Dette betyr samtidig at det må forventes at en omlegging av reguleringen ikke vil slå sterkere ut for de særskilte ordningene enn for pensjonister i sin alminnelighet." },
    95: { rolle: "Tapets størrelse", sitat: "Slik jeg ser det, er det tilstrekkelig å slå fast at tapet ligger i størrelsesorden 600 000 til 1,3 millioner kroner for hele tapsperioden." },
    96: { rolle: "Gradvis virkning", sitat: "I denne sammenhengen nevner jeg også at virkningen av endringen inntrer gradvis." },
    98: { rolle: "Ikke plutselig", sitat: "På denne bakgrunn konstaterer jeg at inngrepet ikke har kommet brått og uventet." },
    99: { rolle: "Forventning bygd på lov", sitat: "Hagen kan derfor ikke bygge sine forventninger på en avtale." },
    100: { rolle: "Pensjonsinnskuddet", sitat: "Innskuddet har vært beskjedent og finansierer bare en liten del av de løpende pensjonsutbetalingene." },
    103: { rolle: "Forbehold om endring i loven", sitat: "Da har det en viss betydning for styrken i forventningen at den samme loven inneholder et uttrykkelig forbehold om endringer." },
    105: { rolle: "Forventningens kjerne", sitat: "Jeg kan ikke se at de har hatt grunnlag for en særlig sterk forventning om at reguleringsmekanismen skulle bestå uendret, og i hvert fall ikke selv om alle andre grupper måtte tåle endringer." },
    106: { rolle: "Samfunnsmessige hensyn", sitat: "For meg veier de samfunnsmessige hensynene bak endringene tungt i helhetsvurderingen." },
    110: { rolle: "Politiske vurderinger", sitat: "Disse politiske vurderingene kan ikke overprøves av domstolene, jf. Rt. 2006 side 293 Arves trafikkskole avsnitt 74." },
    112: { rolle: "Isolert besparelse", sitat: "Etter mitt syn kan man ikke på denne måten vurdere effekten bare for ett enkelt element." },
    115: { rolle: "Sammenfatning", sitat: "Når jeg så skal samle trådene, konstaterer jeg at tilbakevirkningselementet ikke er spesielt sterkt." },
    116: { rolle: "Konklusjon om § 97", sitat: "Jeg har på denne bakgrunn kommet til at vi ikke har å gjøre med en tilbakevirkning som strider mot Grunnloven § 97." }
  };

  /* Normvalg er tolkningsavhengig og går ikke inn i Lean-modellen. */
  var NORMER = [
    { id: "borthen", tekst: "Klart urimelig eller urettferdig tilbakevirkning (Borthen-normen)", avsnitt: [65, 66, 87.1] },
    { id: "sterke", tekst: "Sterke samfunnsmessige hensyn må begrunne tilbakevirkningen", avsnitt: [69, 72] },
    { id: "ukjent", tekst: "Ikke valgt", avsnitt: [] }
  ];

  /* Momentene i avveiningen (avsnitt 66 og 77). retning: «for» betyr at verdien
     taler for brudd på § 97, «mot» at den taler mot. «referanse» er verdien
     Høyesterett la til grunn for Hagen. */
  var MOMENTER = [
    {
      id: "element", tittel: "Tilbakevirkningselementet",
      spørsmål: "Hvor sterkt er tilbakevirkningselementet?",
      alternativer: [
        { id: "utovelse", tekst: "Endrer bare hvordan en etablert posisjon utøves fremover", retning: "mot" },
        { id: "overgang", tekst: "Overgangsform mellom ytterpunktene", retning: "nøytral" },
        { id: "tidligere", tekst: "Knytter tyngende virkninger direkte til tidligere hendelser", retning: "for" }
      ],
      referanse: "utovelse", referanseAvsnitt: [87, 115],
      for: { tekst: "Knytter loven tyngende virkninger direkte til tidligere hendelser, er den som hovedregel grunnlovsstridig.", avsnitt: [76.1] },
      mot: { tekst: "Gjelder loven bare utøvelsen av en etablert posisjon fremover, er hovedregelen at den ikke er grunnlovsstridig.", avsnitt: [76.2, 87] }
    },
    {
      id: "rettighet", tittel: "Rettighetens art",
      spørsmål: "Hvilken rettighet eller posisjon gjelder inngrepet?",
      alternativer: [
        { id: "tjeneste", tekst: "Tjenestepensjon nært knyttet til arbeidsforholdet", retning: "for" },
        { id: "trygd", tekst: "Trygdeytelse eller annen sosial ytelse", retning: "mot" },
        { id: "avledet", tekst: "Avledet ytelse, for eksempel ektefellepensjon", retning: "mot" }
      ],
      referanse: "tjeneste", referanseAvsnitt: [86],
      for: { tekst: "En pensjon som er en del av motytelsen for arbeid, har sterkere vern enn trygd og sosiale ytelser.", avsnitt: [86] },
      mot: { tekst: "Trygd og avledede ytelser har svakere vern. I ektefellepensjonsdommen førte den avledede karakteren til at inngrepet ble godtatt.", avsnitt: [65, 83] }
    },
    {
      id: "forventning", tittel: "Grunnlaget for forventningene",
      spørsmål: "Hva bygger pensjonistens forventning om reguleringen på?",
      alternativer: [
        { id: "lovForbehold", tekst: "Lov med uttrykkelig forbehold om senere endring", retning: "mot" },
        { id: "lov", tekst: "Lov uten forbehold om endring", retning: "nøytral" },
        { id: "avtale", tekst: "Avtale eller uttrykkelig løfte om reguleringen", retning: "for" }
      ],
      referanse: "lovForbehold", referanseAvsnitt: [99, 103, 105],
      for: { tekst: "En forventning bygd på avtale eller uttrykkelig løfte veier tyngre enn en forventning bygd på lov.", avsnitt: [99] },
      mot: { tekst: "Et forbehold om endring i samme lov svekker forventningen om at reguleringen skal bestå uendret.", avsnitt: [103, 105] }
    },
    {
      id: "varsel", tittel: "Plutselig eller varslet",
      spørsmål: "Kom inngrepet plutselig?",
      alternativer: [
        { id: "varslet", tekst: "Varslet gjennom offentlige utredninger i forkant", retning: "mot" },
        { id: "plutselig", tekst: "Kom brått og uten forvarsel", retning: "for" }
      ],
      referanse: "varslet", referanseAvsnitt: [98],
      for: { tekst: "Et plutselig inngrep gir ingen mulighet til å innrette seg og taler for strid med § 97.", avsnitt: [66] },
      mot: { tekst: "Når inngrepet ikke kom brått og uventet, var det mulig å innrette seg.", avsnitt: [98] }
    },
    {
      id: "omfang", tittel: "Inngrepets art og tapets størrelse",
      spørsmål: "Hvor stort er tapet?",
      alternativer: [
        { id: "merkbar", tekst: "Merkbart, men retten til pensjon består og virkningen kommer gradvis", retning: "mot" },
        { id: "betydelig", tekst: "Betydelig, eller rammer selve retten til pensjon", retning: "for" }
      ],
      referanse: "merkbar", referanseAvsnitt: [91, 95, 96],
      for: { tekst: "Et betydelig inngrep taler for strid med § 97.", avsnitt: [66] },
      mot: { tekst: "Et merkbart tap på 600 000 til 1,3 millioner kroner med gradvis virkning ble ikke regnet som et omfattende inngrep.", avsnitt: [91, 95, 96] }
    },
    {
      id: "byrde", tittel: "Fordelingen av byrdene",
      spørsmål: "Rammer endringen enkelte særlig hardt?",
      alternativer: [
        { id: "likt", tekst: "Rammer pensjonistene om lag likt", retning: "mot" },
        { id: "hardt", tekst: "Rammer den enkelte eller en gruppe særlig hardt", retning: "for" }
      ],
      referanse: "likt", referanseAvsnitt: [92, 93],
      for: { tekst: "Rammer byrden den enkelte eller en gruppe særlig hardt, taler det for strid med § 97.", avsnitt: [66] },
      mot: { tekst: "Når omleggingen ikke slår sterkere ut for gruppen enn for pensjonister ellers, er byrden jevnt fordelt.", avsnitt: [92, 93] }
    },
    {
      id: "samfunn", tittel: "Samfunnsmessige hensyn",
      spørsmål: "Hvor tunge er hensynene bak endringen?",
      alternativer: [
        { id: "tunge", tekst: "Tunge, som bærekraft og likebehandling i en større reform", retning: "mot" },
        { id: "svake", tekst: "Svake, eller bare en liten isolert besparelse", retning: "for" }
      ],
      referanse: "tunge", referanseAvsnitt: [106, 110, 112],
      for: { tekst: "Svake samfunnshensyn kan ikke veie opp for inngrepet i den vernede posisjonen.", avsnitt: [77] },
      mot: { tekst: "Tunge samfunnshensyn veier tungt, og domstolene overprøver ikke de politiske vurderingene bak dem. Besparelsen skal ikke vurderes isolert.", avsnitt: [106, 110, 112] }
    }
  ];

  /* Fiktiv eksempelsak. Personen, ordningen og beleggene er oppdiktet.
     Rammen ligner saken i HR-2016-389-A, slik at analogien kan prøves. */
  var EKSEMPEL = {
    skjema: "grunnleanen-sak",
    versjon: 1,
    id: "eksempel-pensjonist-a",
    fiktiv: true,
    tittel: "Pensjonist A: endret regulering av løpende pensjon",
    problemstilling: "Er det i strid med Grunnloven § 97 å la en ny og mindre gunstig reguleringsregel gjelde for As løpende alderspensjon?",
    hendelser: [
      { id: "h1", dato: "1981-09-01", tekst: "A blir ansatt i offentlig tjeneste og medlem av en lovfestet tjenestepensjonsordning. A betaler 2 prosent av lønnen i innskudd.", status: "dokumentert", belegg: ["b1"] },
      { id: "h2", dato: "1981-09-01", tekst: "Pensjonsloven sier at rettigheter etter loven kan endres eller innskrenkes ved senere lov.", status: "dokumentert", belegg: ["b2"] },
      { id: "h3", dato: "2004-01-15", tekst: "En offentlig utredning foreslår at løpende pensjoner ikke lenger skal følge lønnsveksten fullt ut.", status: "dokumentert", belegg: ["b2"] },
      { id: "h4", dato: "2010-03-01", tekst: "A får alderspensjon. Pensjonen utgjør 66 prosent av den til enhver tid gjeldende lønnen i stillingen.", status: "dokumentert", belegg: ["b1"] },
      { id: "h5", dato: "2011-01-01", tekst: "Lovendring: løpende pensjoner reguleres med lønnsveksten fratrukket 0,75 prosent. Endringen gjelder også pensjoner under utbetaling.", status: "dokumentert", belegg: ["b2"] },
      { id: "h6", dato: "2013-05-01", tekst: "Pensjonen reguleres etter den nye regelen. A klager på vedtaket og viser til § 97.", status: "dokumentert", belegg: ["b3"] },
      { id: "h7", dato: "2013-05-01", tekst: "A anslår tapet til 900 000 kroner i nåverdi. Pensjonsordningen anslår 400 000 kroner.", status: "omstridt", belegg: ["b4"] },
      { id: "h8", dato: "", tekst: "Om A har innrettet seg økonomisk i tillit til den gamle reguleringen, er ikke opplyst.", status: "ukjent", belegg: [] }
    ],
    belegg: [
      { id: "b1", tittel: "Pensjonsbevis 2010 (fiktivt)", lenke: "grunnlag/saker/pensjonist-a/pensjonsbevis-2010.md", merknad: "Viser medlemstid, innskudd og pensjonsgrunnlag." },
      { id: "b2", tittel: "Lovtekst og forarbeider (fiktiv gjengivelse)", lenke: "grunnlag/saker/pensjonist-a/lov-og-forarbeider.md", merknad: "Forbeholdet i loven, utredningen fra 2004 og endringen i 2011." },
      { id: "b3", tittel: "Reguleringsvedtak og klage 2013 (fiktive)", lenke: "grunnlag/saker/pensjonist-a/vedtak-og-klage-2013.md", merknad: "Vedtaket A klager på." },
      { id: "b4", tittel: "Tapsberegninger fra begge parter (fiktive)", lenke: "grunnlag/saker/pensjonist-a/tapsberegninger.md", merknad: "Partene bruker ulik levealder og lønnsvekst." },
      { id: "b5", tittel: KILDE.tittel, lenke: KILDE.url, merknad: "Rettskilden. Lokal kopi: kilder/rettspraksis/sak2015-1740.pdf" }
    ],
    momenter: {
      element: { verdi: "utovelse", status: "dokumentert", merknad: "Endringen gjelder reguleringen fremover, ikke pensjon som allerede er utbetalt.", belegg: ["b2"] },
      rettighet: { verdi: "tjeneste", status: "dokumentert", merknad: "Pensjonen er en del av motytelsen for As arbeid.", belegg: ["b1"] },
      forventning: { verdi: "lovForbehold", status: "dokumentert", merknad: "Reguleringen fulgte av loven, som hadde forbehold om endring.", belegg: ["b2"] },
      varsel: { verdi: "varslet", status: "dokumentert", merknad: "Utredningen i 2004 varslet endringen.", belegg: ["b2"] },
      omfang: { verdi: "merkbar", status: "omstridt", merknad: "Tapet er anslått til mellom 400 000 og 900 000 kroner. Grunnpensjonen på 66 prosent består.", belegg: ["b4"] },
      byrde: { verdi: "likt", status: "dokumentert", merknad: "Den samme regelen gjelder alle offentlige tjenestepensjoner.", belegg: ["b2"] },
      samfunn: { verdi: "tunge", status: "dokumentert", merknad: "Endringen er en del av en bred pensjonsreform begrunnet i bærekraft og likebehandling.", belegg: ["b2"] }
    },
    norm: "borthen",
    vurdering: "nei",
    begrunnelse: "Alle momentene er like som i HR-2016-389-A, men tapet er omstridt. Følger man dommen, taler analogien for at reguleringsendringen ikke er forbudt tilbakevirkning.",
    sakReist: false,
    åpneSpørsmål: [
      "Hvor stort er tapet? Partenes anslag spriker.",
      "Har A innrettet seg økonomisk i tillit til den gamle reguleringen?",
      "Gjelder Borthen-normen, eller bør normen være sterke samfunnsmessige hensyn?"
    ]
  };

  /* Ukjent variant: ett faktum er endret. Endringen kom brått, uten
     forutgående utredning. Brukeren har ikke vurdert § 97 på nytt. */
  function lagVariant() {
    var v = JSON.parse(JSON.stringify(EKSEMPEL));
    v.id = "variant-pensjonist-a-uvarslet";
    v.tittel = "Pensjonist A, variant: endringen kom uten forvarsel";
    v.hendelser = v.hendelser.filter(function (h) { return h.id !== "h3"; });
    v.hendelser.push({ id: "h9", dato: "2010-12-10", tekst: "Lovendringen vedtas uten forutgående utredning og settes i kraft tre uker senere.", status: "dokumentert", belegg: ["b2"] });
    v.momenter.varsel = { verdi: "plutselig", status: "dokumentert", merknad: "Ingen utredning varslet endringen.", belegg: ["b2"] };
    v.vurdering = "ukjent";
    v.begrunnelse = "Endringen kom brått. Dermed svikter analogien på et moment Høyesterett la vekt på (avsnitt 98). Vurderingen er ikke gjort på nytt.";
    v.åpneSpørsmål = v.åpneSpørsmål.concat(["Veier et plutselig inngrep tyngre enn de øvrige momentene som er like som i dommen?"]);
    return v;
  }

  var api = { KILDE: KILDE, AVSNITT: AVSNITT, NORMER: NORMER, MOMENTER: MOMENTER, EKSEMPEL: EKSEMPEL, VARIANT: lagVariant() };
  rot.Sakdata = api;
  if (typeof module !== "undefined" && module.exports) module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);
