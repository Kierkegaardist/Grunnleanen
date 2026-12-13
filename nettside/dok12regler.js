// Speiler Grunnloven/Dokument12.lean og kilder/dokument12_2025_2029.json (milepæl 7).
// Kryssjekkes mot oraklet i tester/Dokument12.lean (lake env lean --run tester/Dokument12.lean).
(function (root, factory) {
  if (typeof module === "object" && module.exports) {
    const ProfilRegler = require("./profilregler.js");
    const LovlagRegler = require("./lovlagregler.js");
    module.exports = factory(ProfilRegler, LovlagRegler);
  } else {
    root.Dok12Regler = factory(root.ProfilRegler, root.LovlagRegler);
  }
}(typeof globalThis !== "undefined" ? globalThis : this, function (ProfilRegler, LovlagRegler) {
  "use strict";

  // --- 1. De ti reelle Dokument 12-forslagene (rekkefølge = alleDokument12) ---

  const DOKUMENT12 = [
    {
      id: "dok12_35_stemmerett16",
      dokumentNr: "Dokument 12:35 (2023–2024)",
      sakId: 100034,
      kortTittel: "16 års stemmerettsalder (§§ 12, 50, 61)",
      fullTittel: "Grunnlovsforslag fra Audun Lysbakken og Kari Elisabeth Kaski om endring i §§ 12, 50 og 61 (om innføring av 16 års stemmerettsalder)",
      forslagsstillere: ["Audun Lysbakken", "Kari Elisabeth Kaski"],
      paragrafer: ["§ 12", "§ 50", "§ 61"],
      fremsattDato: "2024-09-30",
      status: "tilBehandling",
      statusTekst: "Til behandling i perioden 2025–2029",
      innstilling: null,
      votering: null,
      sakUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Saker/Sak/?p=100034",
      dokumentUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Publikasjoner/Grunnlovsforslag/2023-2024/dok12-202324-035/",
      sammendrag: "Senker stemmerettsalderen ved stortingsvalg i § 50 fra 18 til 16 år, men beholder 18-årsgrensen for statsråder i § 12. Rokker ved gjeldende valglov (18 år) og åpner for en 16-års valglov. Endrer ingen av de 14 situasjonene i konsistenskartet.",
      merknadLovlag: "Samsvarer eksakt med forslaget «senkStemmerettTil16» i Lovlag.lean (dok12_35_samsvarerMedLovlag).",
      merknadKart: "Ingen av de 14 situasjonene endres."
    },
    {
      id: "dok12_27_sperregrense5",
      dokumentNr: "Dokument 12:27 (2023–2024)",
      sakId: 100026,
      kortTittel: "5 % sperregrense for utjevning (§ 59)",
      fullTittel: "Grunnlovsforslag fra Carl I. Hagen om endring i § 59 (om høyere sperregrense for utjevningsmandater)",
      forslagsstillere: ["Carl I. Hagen"],
      paragrafer: ["§ 59"],
      fremsattDato: "2024-09-30",
      status: "tilBehandling",
      statusTekst: "Til behandling i perioden 2025–2029",
      innstilling: null,
      votering: null,
      sakUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Saker/Sak/?p=100026",
      dokumentUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Publikasjoner/Grunnlovsforslag/2023-2024/dok12-202324-027/",
      sammendrag: "Hever sperregrensen i § 59 tredje ledd fra fire til fem prosent av godkjente stemmer i hele riket. Rokker ved gjeldende valglov (4 %-sperre) og løser ikke funn 145 — tvert imot utløses motstriden allerede med 21 like store partier (20 klarer 5 %) mot 26 under dagens 4 %.",
      merknadLovlag: "Alle tre valglovinstansene feiler under 5 %; en tilpasset valglov (valglovFemProsent) ville vært gyldig under forslaget, men strider mot dagens § 59.",
      merknadKart: "Funn 145 består og skjerpes: 21 like store partier utløser motstrid mot 26 i dag (dok12_27_skjerper145Grense)."
    },
    {
      id: "dok12_39_nynorsk90",
      dokumentNr: "Dokument 12:39 (2023–2024)",
      sakId: 100038,
      kortTittel: "Språklig rettelse i nynorsk § 90",
      fullTittel: "Grunnlovsforslag fra Peter Frølich og Audun Lysbakken om endring i § 90 (om dommerutnevnelser)",
      forslagsstillere: ["Peter Frølich", "Audun Lysbakken"],
      paragrafer: ["§ 90"],
      fremsattDato: "2024-09-30",
      status: "tilBehandling",
      statusTekst: "Til behandling i perioden 2025–2029",
      innstilling: null,
      votering: null,
      sakUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Saker/Sak/?p=100038",
      dokumentUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Publikasjoner/Grunnlovsforslag/2023-2024/dok12-202324-039/",
      sammendrag: "Endrer bare nynorskversjonen av § 90 første ledd slik at «Kongen» skrives med stor forbokstav som på bokmål. Kontrollforslag uten materiell virkning: rokker ingen lovinstans og løser verken funn 137 eller funn 146.",
      merknadLovlag: "Kontrollforslag: ren språklig endring uten virkning på lovlaget (dok12_39_renSpråkEndring).",
      merknadKart: "Kontrollforslag: alle 14 situasjoner er uendret."
    },
    {
      id: "dok12_41_initiativ89",
      dokumentNr: "Dokument 12:41 (2023–2024)",
      sakId: 100055,
      kortTittel: "Høyesteretts initiativrett (§ 89)",
      fullTittel: "Grunnlovsforslag fra Carl I. Hagen om endring i § 89 (om Høyesteretts initiativrett)",
      forslagsstillere: ["Carl I. Hagen"],
      paragrafer: ["§ 89"],
      fremsattDato: "2024-09-30",
      status: "tilBehandling",
      statusTekst: "Til behandling i perioden 2025–2029",
      innstilling: null,
      votering: null,
      sakUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Saker/Sak/?p=100055",
      dokumentUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Publikasjoner/Grunnlovsforslag/2023-2024/dok12-202324-041/",
      sammendrag: "Nytt annet ledd i § 89 gir Høyesterett kompetanse til å prøve lover på eget initiativ eller etter borgerhenvendelse uten konkret rettssak. En taus prosesslov blir ikke automatisk ugyldig, men krever tilpasning for abstrakt prøving (modellert som tilpasningskrav mot dagens domstollov). Endrer ingen av de 14 situasjonene i konsistenskartet.",
      merknadLovlag: "Forutsetning: dagens domstollovs- og tvistelovsramme avgrenser prøving til konkrete saker, så alle tre domstollovinstansene må tilpasses.",
      merknadKart: "Ingen av de 14 situasjonene endres."
    },
    {
      id: "dok12_17_folkeavstemning76",
      dokumentNr: "Dokument 12:17 (2023–2024)",
      sakId: 100016,
      kortTittel: "Rådgivende folkeavstemning (§§ 49, 76)",
      fullTittel: "Grunnlovsforslag fra Marie Sneve Martinussen og Seher Aydar om endring i § 49 og § 76 (om rådgivende folkeavstemninger)",
      forslagsstillere: ["Marie Sneve Martinussen", "Seher Aydar"],
      paragrafer: ["§ 49", "§ 76"],
      fremsattDato: "2024-09-30",
      status: "tilBehandling",
      statusTekst: "Til behandling i perioden 2025–2029",
      innstilling: null,
      votering: null,
      sakUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Saker/Sak/?p=100016",
      dokumentUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Publikasjoner/Grunnlovsforslag/2023-2024/dok12-202324-017/",
      sammendrag: "Nytt fjerde ledd i § 76 gir én tredjedel av Stortingets medlemmer rett til å kreve rådgivende folkeavstemning, og sperrer stortingsvedtak inntil utfallet foreligger. Krever tilpasning i Stortingets forretningsorden (ny utsettelsesregel i lovgangen). Endrer ingen av de 14 situasjonene i konsistenskartet.",
      merknadLovlag: "Forutsetning: dagens forretningsorden mangler vedtakssperre ved krevd folkeavstemning, så alle tre forretningsordeninstansene må tilpasses.",
      merknadKart: "Ingen av de 14 situasjonene endres."
    },
    {
      id: "dok12_19_derogasjon113b",
      dokumentNr: "Dokument 12:19 (2023–2024)",
      sakId: 100018,
      kortTittel: "Derogasjon ved nødtilstand (ny § 113 b)",
      fullTittel: "Grunnlovsforslag fra Grunde Almeland, Frode Jacobsen og Rasmus Hansson om ny § 113 b (grunnlovfesting av derogasjon)",
      forslagsstillere: ["Grunde Almeland", "Frode Jacobsen", "Rasmus Hansson"],
      paragrafer: ["§ 113 b"],
      fremsattDato: "2024-09-30",
      status: "tilBehandling",
      statusTekst: "Til behandling i perioden 2025–2029",
      innstilling: null,
      votering: null,
      sakUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Saker/Sak/?p=100018",
      dokumentUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Publikasjoner/Grunnlovsforslag/2023-2024/dok12-202324-019/",
      sammendrag: "Alternativ 1 lar Stortinget med 2/3 flertall fravike rettigheter i inntil 30 dager om gangen ved krig eller grunnleggende nødtilstand, men freder §§ 16 første punktum, 49 første ledd andre punktum, 93 med unntak av tvangsarbeid, 95 andre ledd, 96 og 97 i spørsmål om straff. I normalsituasjon løses ingen motstrid; ved vedtatt nødderogasjon kan § 95 første ledd (funn 137) midlertidig fravikes (EMK art. 6 krever egen derogasjon etter art. 15), mens § 16 første punktum (funn 148) er ufravikelig og §§ 57 og 59 (funn 145) er strukturregler utenfor § 113 b.",
      merknadLovlag: "Rokker ingen av de fem lovgrensesnittene (men EMK art. 6 i menneskerettsloven krever egen derogasjon etter EMK art. 15).",
      merknadKart: "Modellerer Alternativ 1 (inntil 30 dager om gangen). Slå på nødderogasjon for å se § 95 første ledd midlertidig fraveket (funn 137 under «alle dommere»); § 16 første punktum og §§ 57 og 59 berøres ikke."
    },
    {
      id: "dok12_15_prosedyre121",
      dokumentNr: "Dokument 12:15 (2023–2024)",
      sakId: 100014,
      kortTittel: "Endringsprosedyren i § 121 (2. storting)",
      fullTittel: "Grunnlovsforslag fra Peter Frølich, Svein Harberg, Frode Jacobsen, Nils T. Bjørke, Carl I. Hagen, Audun Lysbakken, Seher Aydar, Grunde Almeland og Lan Marie Nguyen Berg om endring i § 121 (om prosedyren for grunnlovsendringer)",
      forslagsstillere: ["Peter Frølich", "Svein Harberg", "Frode Jacobsen", "Nils T. Bjørke", "Carl I. Hagen", "Audun Lysbakken", "Seher Aydar", "Grunde Almeland", "Lan Marie Nguyen Berg"],
      paragrafer: ["§ 121"],
      fremsattDato: "2024-09-30",
      status: "forkastet",
      statusTekst: "Ikke bifalt 3. februar 2026 (57 for, 109 mot)",
      innstilling: "Innst. 88 S (2025–2026)",
      votering: { dato: "2026-02-03", for: 57, mot: 109, ikkeTilstede: 3, vedtatt: false },
      sakUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Saker/Sak/?p=100014",
      dokumentUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Publikasjoner/Grunnlovsforslag/2023-2024/dok12-202324-015/",
      sammendrag: "Tverrpolitisk forslag som flytter fristene for både fremsettelse og vedtak til 2. storting og innfører en 2/3-tilråding på 4. storting. Rokker ingen av de fem lovgrensesnittene og løser ikke selvendringsspenningen (s1), men utelukker to påfølgende vedtak i samme valgperiode under forutsetningene i Valgkrav.lean.",
      merknadLovlag: "Rokker ingen av de fem lovgrensesnittene.",
      merknadKart: "Selvendringsspenningen (s1) består; to vedtak i samme valgperiode er utelukket (dok12_15_stengerToVedtakISammePeriode)."
    },
    {
      id: "dok12_34_statKirke",
      dokumentNr: "Dokument 12:34 (2023–2024)",
      sakId: 100033,
      kortTittel: "Skille stat og kirke – opphev § 4",
      fullTittel: "Grunnlovsforslag fra Grete Wold, Kari Elisabeth Kaski, Guri Melby og Grunde Almeland om endring i §§ 2, 4, 9, 16 og 44, ny § 99 og endring i tittel på kapittel B (om å fullføre skillet mellom staten og Den norske kirke)",
      forslagsstillere: ["Grete Wold", "Kari Elisabeth Kaski", "Guri Melby", "Grunde Almeland"],
      paragrafer: ["§ 2", "§ 4", "§ 9", "§ 16", "§ 44", "§ 99"],
      fremsattDato: "2024-09-30",
      status: "forkastet",
      statusTekst: "Ikke bifalt 3. november 2026 (27 for, 140 mot)",
      innstilling: "Innst. 467 S (2025–2026)",
      votering: { dato: "2026-11-03", for: 27, mot: 140, ikkeTilstede: 2, vedtatt: false },
      sakUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Saker/Sak/?p=100033",
      dokumentUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Publikasjoner/Grunnlovsforslag/2023-2024/dok12-202324-034/",
      sammendrag: "Opphever § 4 om kongens evangelisk-lutherske bekjennelsesplikt. Rokker ingen av de fem lovgrensesnittene, men løser funn 148 (§ 4 mot § 16) i alle 2 048 tolkningsprofiler med likt religionsfrihetsvern. Funn 145 består.",
      merknadLovlag: "Rokker ingen av de fem lovgrensesnittene.",
      merknadKart: "Funn 148 blir konsistent i alle profiler; det teller som «løst» når § 16 gir likt vern (dok12_34_løser148)."
    },
    {
      id: "dok12_13_republikk",
      dokumentNr: "Dokument 12:13 (2023–2024)",
      sakId: 100012,
      kortTittel: "Innføring av republikk (opphev §§ 4, 35; endre § 21)",
      fullTittel: "Grunnlovsforslag fra Grete Wold, Tobias Drevland Lund, Une Bastholm, Sivert Bjørnstad, Heidi Nordby Lunde, Åsmund Aukrust og Ingvild Wetrhus Thorsvik om endring i §§ 1, 3 til 9, 11 til 15, 17 til 32, 34 til 37, 39 til 41, 43 til 48, 62, 67 til 69, 74 til 82, 86, 90 og 121 (om republikk)",
      forslagsstillere: ["Grete Wold", "Tobias Drevland Lund", "Une Bastholm", "Sivert Bjørnstad", "Heidi Nordby Lunde", "Åsmund Aukrust", "Ingvild Wetrhus Thorsvik"],
      paragrafer: ["§ 1", "§ 4", "§ 12", "§ 21", "§ 35", "§ 86", "§ 90", "§ 121", "m.fl. (ca. 70 §§)"],
      fremsattDato: "2024-09-30",
      status: "forkastet",
      statusTekst: "Ikke bifalt 3. februar 2026 (26 for, 141 mot)",
      innstilling: "Innst. 87 S (2025–2026)",
      votering: { dato: "2026-02-03", for: 26, mot: 141, ikkeTilstede: 2, vedtatt: false },
      sakUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Saker/Sak/?p=100012",
      dokumentUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Publikasjoner/Grunnlovsforslag/2023-2024/dok12-202324-013/",
      sammendrag: "Opphever §§ 4 og 35 og endrer § 21 til bare «lydighets- og troskapsplikt til konstitusjonen». Gjør dermed funn 148, 151 og 154 konsistente i alle profiler (løser opptil tre spenninger under streng ordlyd), mens både funn 145 (§§ 57, 59) og funn 137 (§§ 90, 95) består. De fem lovgrensesnittenes strukturskranker rokkes ikke.",
      merknadLovlag: "Rokker ingen av de fem lovgrensesnittene.",
      merknadKart: "Funn 148, 151 og 154 blir konsistente i alle profiler (dok12_13_løserTreFunn); funn 145 og 137 består."
    },
    {
      id: "dok12_16_regent41",
      dokumentNr: "Dokument 12:16 (2023–2024)",
      sakId: 100015,
      kortTittel: "Tronfølgerens barn som regent (§ 41)",
      fullTittel: "Grunnlovsforslag fra Sverre Myrli, Carl I. Hagen, Marit Arnstad, Trond Helleland, André N. Skjelstad og Kjell Ingolf Ropstad om endring i § 41 (om at tronfølgerens førstefødte kan fungere som regent etter oppnådd myndighetsalder)",
      forslagsstillere: ["Sverre Myrli", "Carl I. Hagen", "Marit Arnstad", "Trond Helleland", "André N. Skjelstad", "Kjell Ingolf Ropstad"],
      paragrafer: ["§ 41"],
      fremsattDato: "2024-09-30",
      status: "vedtatt",
      statusTekst: "Vedtatt 3. november 2026 (167 for, 0 mot)",
      innstilling: "Innst. 465 S (2025–2026)",
      votering: { dato: "2026-11-03", for: 167, mot: 0, ikkeTilstede: 2, vedtatt: true },
      sakUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Saker/Sak/?p=100015",
      dokumentUrl: "https://www.stortinget.no/no/Saker-og-publikasjoner/Publikasjoner/Grunnlovsforslag/2023-2024/dok12-202324-016/",
      sammendrag: "Nytt annet punktum i § 41 lar tronfølgerens myndige barn som er neste arveberettigede fungere som midlertidig regent. Enstemmig vedtatt 3. november 2026 og allerede modellert i Arv.lean og Kjerne.lean. Rokker ingen av de fem lovgrensesnittene og endrer ingen av de 14 situasjonene i konsistenskartet.",
      merknadLovlag: "Allerede del av 2026-grunnlinjen: rokker ingen lovinstans (dok12_16_alleredeGjeldende).",
      merknadKart: "Allerede del av 2026-grunnlinjen: alle 14 situasjoner er uendret."
    }
  ];

  const DOKUMENT12_KART = Object.fromEntries(DOKUMENT12.map(d => [d.id, d]));

  const STATUS_TEKST = {
    tilBehandling: { kort: "Til behandling", klasse: "st-behandling" },
    forkastet: { kort: "Ikke bifalt", klasse: "st-forkastet" },
    vedtatt: { kort: "Vedtatt", klasse: "st-vedtatt" }
  };

  // Speiler endringKode (KartEndring) i tester/Dokument12.lean.
  const ENDRING_TEKST = {
    ".": { kort: "Uendret", klasse: "en-uendret" },
    L: { kort: "Løst", klasse: "en-lost" },
    N: { kort: "Ny spenning", klasse: "en-ny" },
    E: { kort: "Endret spenning", klasse: "en-endret" }
  };

  // Speiler NødtilstandModus: "normal" ↔ .normal, "derogasjon" ↔ .vedtattDerogasjon30Dager.
  const MODUS = {
    normal: { kort: "Normal statsdrift", lean: "normal" },
    derogasjon: { kort: "Vedtatt 30-dagers nødderogasjon (§ 113 b)", lean: "vedtattDerogasjon30Dager" }
  };

  // Speiler utfallKode i tester/Dokument12.lean.
  const UTFALL_KODE = { konsistent: "K", motstrid: "M", hull: "H", tomRegel: "T" };

  function hentDok(dokId) {
    const d = DOKUMENT12_KART[dokId];
    if (!d) throw new Error("Ukjent Dokument 12-forslag: " + dokId);
    return d;
  }

  function normaliserModus(modus) {
    if (modus === "derogasjon" || modus === "vedtattDerogasjon30Dager") return "derogasjon";
    if (modus === "normal" || modus === undefined || modus === null) return "normal";
    throw new Error("Ukjent nødtilstandsmodus: " + modus);
  }

  // Godtar et profilobjekt eller id-en til en navngitt profil i ProfilRegler.PROFILER.
  function hentProfil(profil) {
    if (typeof profil === "string") {
      const p = ProfilRegler.PROFILER.find(x => x.id === profil);
      if (!p) throw new Error("Ukjent tolkningsprofil: " + profil);
      return p.profil;
    }
    return profil;
  }

  // Lovlagslesningen (t90, sam) som følger av en tolkningsprofil.
  function lesningFraProfil(profil) {
    const p = hentProfil(profil);
    return {
      t90: p.dommer90 === "alle" ? "alle" : "faste",
      sam: p.riksrettSammensetning === "streng" ? "streng" : "lov"
    };
  }

  // --- 2. Konsekvenskontroll mot de fem lovgrensesnittene (Lovlag.lean) ---

  // Hypotetisk valglov tilpasset Dokument 12:27 (valglovFemProsent).
  const VALGLOV_FEM_PROSENT = {
    navn: "Valglov med 5 % sperregrense (tilpasset Dok. 12:27)",
    stemmerettsalder: 18,
    manntallVedLov: true,
    fremgangsmåteVedLov: true,
    harUtenlandsregler: true,
    totaltAntallMandater: 169,
    antallValgdistrikter: 19,
    utjevningsmandater: 19,
    sperregrenseProsent: 5,
    kreverAlleDistrikter: true,
    reserveregelUtjevningUtenSperre: false
  };

  function prøvValglovUnderDok12(dokId, L) {
    const kravAlder = dokId === "dok12_35_stemmerett16" ? 16 : 18;
    const kravSperre = dokId === "dok12_27_sperregrense5" ? 5 : 4;
    return (
      L.stemmerettsalder === kravAlder &&
      Boolean(L.manntallVedLov) &&
      Boolean(L.fremgangsmåteVedLov) &&
      L.totaltAntallMandater === 169 &&
      L.antallValgdistrikter === 19 &&
      L.utjevningsmandater === 19 &&
      L.sperregrenseProsent === kravSperre &&
      Boolean(L.kreverAlleDistrikter) &&
      !L.reserveregelUtjevningUtenSperre
    );
  }

  const DOMSTOL_INSTANSER = ["domstolGjeldende", "domstolStrengInnstilling", "domstolAlder67"];
  const ORDEN_INSTANSER = ["ordenGjeldende", "ordenHurtiglov", "ordenLavtOppmøte"];
  const VALG_INSTANSER = ["valgGjeldende", "valgReserveregel", "valgAlder16"];

  function prøvInstansUnderDok12(t90, sam, dokId, instansId) {
    hentDok(dokId);
    if (dokId === "dok12_35_stemmerett16") {
      return LovlagRegler.prøvInstansUnder(t90, sam, "senkStemmerettTil16", instansId);
    }
    if (dokId === "dok12_27_sperregrense5" && VALG_INSTANSER.includes(instansId)) {
      return prøvValglovUnderDok12(dokId, LovlagRegler.INSTANS_KART[instansId].data);
    }
    if (dokId === "dok12_41_initiativ89" && DOMSTOL_INSTANSER.includes(instansId)) return false;
    if (dokId === "dok12_17_folkeavstemning76" && ORDEN_INSTANSER.includes(instansId)) return false;
    return LovlagRegler.prøvInstansUnder(t90, sam, "ingenEndring", instansId);
  }

  function vurderDok12LovEffekt(t90, sam, dokId, instansId) {
    const før = LovlagRegler.prøvInstansUnder(t90, sam, "ingenEndring", instansId);
    const etter = prøvInstansUnderDok12(t90, sam, dokId, instansId);
    if (før && etter) return "UG";
    if (før && !etter) return "BU";
    if (!før && etter) return "BG";
    return "FU";
  }

  // Alle 15 lovinstanser under forslaget, med telling per effekt.
  function evaluerDok12Lov(t90, sam, dokId) {
    const antall = { UG: 0, BU: 0, BG: 0, FU: 0 };
    const rader = LovlagRegler.LOV_INSTANSER.map(inst => {
      const ok = prøvInstansUnderDok12(t90, sam, dokId, inst.id);
      const effekt = vurderDok12LovEffekt(t90, sam, dokId, inst.id);
      antall[effekt]++;
      return { instans: inst, ok, effekt };
    });
    return { rader, antall };
  }

  // --- 3. Konsekvenskontroll mot konsistenskartet (Konsistenskart.lean) ---

  // Samme normform som lagNorm i profilregler.js (som ikke eksporterer den).
  function lagNorm(id, paragraf, normtype, aktør, etikett, gjelder, rang) {
    return { id, paragraf, normtype, aktør, etikett, gjelder, rang: rang || 0 };
  }

  function normsettUnderDok12(modus, p, dokId, sitId) {
    const m = normaliserModus(modus);
    if ((dokId === "dok12_34_statKirke" || dokId === "dok12_13_republikk") && sitId === "s148_religion") {
      // § 4 oppheves: bekjennelsesplikten forsvinner, mens § 16 religionsfrihet består.
      return [lagNorm("p16_religionsfrihet", "§ 16", "vern", "Monarken", "Fri religionsutøvelse", h => h === "primær", 0)];
    }
    if (dokId === "dok12_13_republikk" && sitId === "s151_tronarvingSete") {
      // § 35 oppheves sammen med monarkiet.
      return [];
    }
    if (dokId === "dok12_13_republikk" && sitId === "s154_lydighet") {
      // § 21 endres til bare lydighets- og troskapsplikt til konstitusjonen.
      return [lagNorm("p21_grunnlov", "§ 21", "forbud", "Embetsmann", "Adlyde en befaling som strider mot konstitusjonen", h => h === "primær", 1)];
    }
    if (dokId === "dok12_19_derogasjon113b" && sitId === "s137_dommerfrist" && m === "derogasjon") {
      // § 95 første ledd fravikes i inntil 30 dager; bare § 90-forbudene består.
      const normer = [lagNorm("p90_innstilling", "§ 90", "forbud", "Kongen i statsråd", "Utnevne fast dommer uten forutgående innstilling", h => h === "primær", 0)];
      if (p.dommer90 === "alle") {
        normer.push(lagNorm("p90_konstituert", "§ 90", "forbud", "Kongen i statsråd", "Sette inn konstituert dommer uten innstilling etter § 90", h => h === "alternativ", 0));
      }
      return normer;
    }
    return hentSituasjon(sitId).normsett(p);
  }

  function hentSituasjon(sitId) {
    const sit = ProfilRegler.SITUASJONER.find(s => s.id === sitId);
    if (!sit) throw new Error("Ukjent situasjon: " + sitId);
    return sit;
  }

  function evaluerDok12Situasjon(modus, profil, dokId, sitId) {
    hentDok(dokId);
    const p = hentProfil(profil);
    const sit = hentSituasjon(sitId);
    return ProfilRegler.klassifiserNormsett(
      normsettUnderDok12(modus, p, dokId, sitId), ProfilRegler.HANDLINGER, sit.oppgaveLøsbar(p));
  }

  function vurderKartEndring(modus, profil, dokId, sitId) {
    const p = hentProfil(profil);
    const før = ProfilRegler.evaluerSituasjon(p, sitId);
    const etter = evaluerDok12Situasjon(modus, p, dokId, sitId);
    if (før === etter) return ".";
    if (etter === "konsistent") return "L";
    if (før === "konsistent") return "N";
    return "E";
  }

  function evaluerDok12Kart(modus, profil, dokId) {
    const p = hentProfil(profil);
    const antall = { motstrid: 0, hull: 0, tomRegel: 0, konsistent: 0 };
    let løst = 0;
    let nySpenning = 0;
    const rader = ProfilRegler.SITUASJONER.map(sit => {
      const før = ProfilRegler.evaluerSituasjon(p, sit.id);
      const etter = evaluerDok12Situasjon(modus, p, dokId, sit.id);
      const endring = vurderKartEndring(modus, p, dokId, sit.id);
      antall[etter]++;
      if (endring === "L") løst++;
      if (endring === "N") nySpenning++;
      return { situasjon: sit, før, etter, endring };
    });
    return {
      koder: rader.map(r => UTFALL_KODE[r.etter]).join(""),
      endringer: rader.map(r => r.endring).join(""),
      antall,
      løst,
      nySpenning,
      rader
    };
  }

  return {
    DOKUMENT12,
    DOKUMENT12_KART,
    STATUS_TEKST,
    ENDRING_TEKST,
    MODUS,
    UTFALL_KODE,
    VALGLOV_FEM_PROSENT,
    hentProfil,
    lesningFraProfil,
    prøvValglovUnderDok12,
    prøvInstansUnderDok12,
    vurderDok12LovEffekt,
    evaluerDok12Lov,
    normsettUnderDok12,
    evaluerDok12Situasjon,
    vurderKartEndring,
    evaluerDok12Kart
  };
}));
