/* Samspill mellom menneskerettigheter (milepæl 8).
   Speiler Grunnloven/Rettighetssamspill.lean bit for bit: de treverdige kombinatorene
   (begge, enten, motsatt, dersomKrev), kombinerUtfall og de fire samspillsmodellene.
   Kodingen på linjeformat er den samme som i Lean-oraklet tester/Rettighetssamspill.lean,
   slik at hvert svarmønster kan kontrolleres mot Lean.
   Fila gjør bare vurderingen; samspill.js viser resultatet på rettigheter.html. */
(function (rot) {
  "use strict";

  /* ---------- Verdimengder (samme konstruktører som i Lean) ---------- */

  var SVAR = ["ja", "nei", "ukjent"];
  var UTFALL = ["tillattInnenVilkår", "avveiningÅpen", "sperretGrunnlov", "sperretEMK", "sperretBegge"];
  var MEDIETILTAK = ["lukkingRettsmøte", "referatforbud", "forhåndssensur"];
  var PRØVINGSSTANDARDER = ["grovTilsidesettelse", "vanligForholdsmessighet"];

  /* ---------- Treverdige kombinatorer (Rettigheter.lean og Rettighetssamspill.lean) ---------- */

  /* Lean: | .nei, _ | _, .nei => .nei | .ja, .ja => .ja | _, _ => .ukjent */
  function begge(a, b) {
    if (a === "nei" || b === "nei") return "nei";
    if (a === "ja" && b === "ja") return "ja";
    return "ukjent";
  }

  /* Lean: | .ja, _ | _, .ja => .ja | .nei, .nei => .nei | _, _ => .ukjent */
  function enten(a, b) {
    if (a === "ja" || b === "ja") return "ja";
    if (a === "nei" && b === "nei") return "nei";
    return "ukjent";
  }

  /* Lean: | .ja => .nei | .nei => .ja | .ukjent => .ukjent */
  function motsatt(a) {
    if (a === "ja") return "nei";
    if (a === "nei") return "ja";
    return "ukjent";
  }

  /* Dersom vilkåret gjelder, krev s; ellers ja. */
  function dersomKrev(gjelder, s) {
    return gjelder ? s : "ja";
  }

  /* Samlet utfall når Grunnloven og EMK prøves parallelt. Rekkefølgen følger Lean-mønsteret. */
  function kombinerUtfall(grl, emk) {
    if (grl === "nei" && emk === "nei") return "sperretBegge";
    if (grl === "nei") return "sperretGrunnlov";
    if (emk === "nei") return "sperretEMK";
    if (grl === "ja" && emk === "ja") return "tillattInnenVilkår";
    return "avveiningÅpen";
  }

  function erSperret(utfall) {
    return utfall === "sperretGrunnlov" || utfall === "sperretEMK" || utfall === "sperretBegge";
  }

  /* Rettigheter.inngrepsvilkår (.forebyggende barnevern) hjemmel:
     særvilkåret er barnevernunntaket i § 100 fjerde ledd. */
  function forebyggendeInngrepsvilkår(barnevernUnntak, hjemmel) {
    return barnevernUnntak ? hjemmel : "nei";
  }

  /* Domstoler.pliktTilPrøving: prøvingsplikten etter § 89 utløses når sak er reist. */
  function pliktTilPrøving(sakForDomstolene) {
    return sakForDomstolene;
  }

  /* ---------- Feltlister i Lean-oraklets rekkefølge ---------- */

  var FELT = {
    Y: [
      ["tiltak", "valg", MEDIETILTAK],
      ["barnevernUnntak100", "bool"],
      ["hjemmel113", "svar"],
      ["klar100", "svar"],
      ["tungtveiende100", "svar"],
      ["forsvarlig100", "svar"],
      ["domstolKrav95", "svar"],
      ["privatlivNødvendig", "svar"],
      ["allmentNødvendig", "svar"],
      ["emkForholdsmessig", "svar"]
    ],
    M: [
      ["sakReist89", "bool"],
      ["stortingsbehandlet", "bool"],
      ["standard", "valg", PRØVINGSSTANDARDER],
      ["langsiktig112", "svar"],
      ["allsidig112", "svar"],
      ["etterslekt112", "svar"],
      ["kunnskapUtredet112", "svar"],
      ["ikkeGrovtTilsidesatt112", "svar"],
      ["tiltakTilstrekkelig112", "svar"],
      ["emkArt8Sikret", "svar"]
    ],
    T: [
      ["berørerBarn", "bool"],
      ["brudd93Absolutt", "svar"],
      ["hjemmel113", "svar"],
      ["fremgang94", "svar"],
      ["nødvendig94", "svar"],
      ["forholdsmessig94", "svar"],
      ["prøving94", "svar"],
      ["barnHørt104", "svar"],
      ["barnetsBeste104", "svar"],
      ["familieliv102", "svar"],
      ["emkSikret", "svar"]
    ],
    R: [
      ["sakReist89", "bool"],
      ["avståelse105", "bool"],
      ["forskjellsbehandling98", "bool"],
      ["hjemmel113", "svar"],
      ["forbudtTilbakevirkning97", "svar"],
      ["fullErstatning105", "svar"],
      ["sakligForholdsmessig98", "svar"],
      ["emkP1_1Forholdsmessig", "svar"]
    ]
  };

  var UTFALLSFELT = {
    Y: [["status100", "svar"], ["status95", "svar"], ["statusEMK", "svar"], ["samlet", "utfall"]],
    M: [["prøvingsplikt89", "bool"], ["statusDisponering112", "svar"], ["statusKunnskap112", "svar"],
        ["statusTiltak112", "svar"], ["statusEMK8", "svar"], ["samlet", "utfall"]],
    T: [["status93", "svar"], ["status94", "svar"], ["status104", "svar"], ["status102", "svar"],
        ["statusEMK", "svar"], ["samlet", "utfall"]],
    R: [["prøvingsplikt89", "bool"], ["status113", "svar"], ["status97", "svar"], ["status105", "svar"],
        ["status98", "svar"], ["statusEMK", "svar"], ["samlet", "utfall"]]
  };

  /* ---------- Kontroll av inndata (Lean-typene gjør dette for oss; JS må sjekke selv) ---------- */

  function sjekkVerdi(navn, type, lovlige, v) {
    if (type === "bool") {
      if (typeof v !== "boolean") throw new TypeError("«" + navn + "» må være true eller false, fikk " + String(v));
    } else if (type === "svar") {
      if (SVAR.indexOf(v) < 0) throw new TypeError("«" + navn + "» må være ja, nei eller ukjent, fikk " + String(v));
    } else if (type === "valg") {
      if (lovlige.indexOf(v) < 0) throw new TypeError("«" + navn + "» må være en av " + lovlige.join(", ") + ", fikk " + String(v));
    } else if (type === "utfall") {
      if (UTFALL.indexOf(v) < 0) throw new TypeError("«" + navn + "» er ikke et gyldig samlet utfall: " + String(v));
    }
    return v;
  }

  function sjekkSak(kode, s) {
    if (!s || typeof s !== "object") throw new TypeError("Saken må være et objekt");
    FELT[kode].forEach(function (f) { sjekkVerdi(f[0], f[1], f[2], s[f[0]]); });
    return s;
  }

  /* ---------- Konflikt 1: § 100 × § 102 × § 95 × § 113 × EMK art. 6/8/10 ---------- */

  function vurderYtringPrivatliv(s) {
    sjekkSak("Y", s);
    var ytringGrunn = begge(s.hjemmel113, begge(s.klar100, begge(s.tungtveiende100, s.forsvarlig100)));
    var status100 =
      s.tiltak === "lukkingRettsmøte" ? "ja" :
      s.tiltak === "referatforbud" ? ytringGrunn :
      begge(ytringGrunn, forebyggendeInngrepsvilkår(s.barnevernUnntak100, s.hjemmel113));
    var status95 = s.tiltak === "lukkingRettsmøte"
      ? begge(s.domstolKrav95, enten(s.privatlivNødvendig, s.allmentNødvendig))
      : "ja";
    var grl = begge(status100, status95);
    var emk = begge(s.emkForholdsmessig, s.tiltak === "lukkingRettsmøte" ? status95 : s.hjemmel113);
    return { status100: status100, status95: status95, statusEMK: emk, samlet: kombinerUtfall(grl, emk) };
  }

  /* ---------- Konflikt 2: § 112 × § 89 × § 92 / EMK art. 8 ---------- */

  function vurderMiljøPrøving(s) {
    sjekkSak("M", s);
    var plikt = pliktTilPrøving(s.sakReist89);
    var disp = begge(s.langsiktig112, begge(s.allsidig112, s.etterslekt112));
    var kunnskap = s.kunnskapUtredet112;
    var tiltak = (s.stortingsbehandlet && s.standard === "grovTilsidesettelse")
      ? s.ikkeGrovtTilsidesatt112
      : s.tiltakTilstrekkelig112;
    var grl = begge(disp, begge(kunnskap, tiltak));
    return {
      prøvingsplikt89: plikt,
      statusDisponering112: disp,
      statusKunnskap112: kunnskap,
      statusTiltak112: tiltak,
      statusEMK8: s.emkArt8Sikret,
      samlet: kombinerUtfall(grl, s.emkArt8Sikret)
    };
  }

  /* ---------- Konflikt 3: §§ 93, 94, 102, 104, 113 × EMK art. 3/5/8 ---------- */

  function vurderTvangBarnFamilie(s) {
    sjekkSak("T", s);
    var s93 = motsatt(s.brudd93Absolutt);
    var s94 = begge(s.hjemmel113, begge(s.fremgang94, begge(s.nødvendig94, begge(s.forholdsmessig94, s.prøving94))));
    var s104 = dersomKrev(s.berørerBarn, begge(s.barnHørt104, s.barnetsBeste104));
    var s102 = s.familieliv102;
    var grl = begge(s93, begge(s94, begge(s104, s102)));
    var emk = begge(s93, s.emkSikret);
    return {
      status93: s93, status94: s94, status104: s104, status102: s102,
      statusEMK: emk, samlet: kombinerUtfall(grl, emk)
    };
  }

  /* ---------- Konflikt 4: §§ 89, 97, 98, 105, 113 × EMK P1-1 ---------- */

  function vurderReguleringEiendom(s) {
    sjekkSak("R", s);
    var plikt = pliktTilPrøving(s.sakReist89);
    var s97 = motsatt(s.forbudtTilbakevirkning97);
    var s105 = dersomKrev(s.avståelse105, s.fullErstatning105);
    var s98 = dersomKrev(s.forskjellsbehandling98, s.sakligForholdsmessig98);
    var grl = begge(s.hjemmel113, begge(s97, begge(s105, s98)));
    var emk = begge(s.hjemmel113, s.emkP1_1Forholdsmessig);
    return {
      prøvingsplikt89: plikt,
      status113: s.hjemmel113,
      status97: s97,
      status105: s105,
      status98: s98,
      statusEMK: emk,
      samlet: kombinerUtfall(grl, emk)
    };
  }

  /* ---------- Linjeformat (samme som SamspillOrakel.kjørLinje i Lean) ---------- */

  function kodBool(b) { return b ? "1" : "0"; }

  function lesBool(t) {
    if (t === "0") return false;
    if (t === "1") return true;
    throw new Error("ugyldig bool: «" + t + "»");
  }

  function kodFelt(kode, liste, obj) {
    return kode + "|" + liste.map(function (f) {
      var v = sjekkVerdi(f[0], f[1], f[2], obj[f[0]]);
      return f[1] === "bool" ? kodBool(v) : v;
    }).join(",");
  }

  function kodeYtring(s) { return kodFelt("Y", FELT.Y, s); }
  function kodeYtringUtfall(r) { return kodFelt("Y", UTFALLSFELT.Y, r); }
  function kodeMiljø(s) { return kodFelt("M", FELT.M, s); }
  function kodeMiljøUtfall(r) { return kodFelt("M", UTFALLSFELT.M, r); }
  function kodeTvang(s) { return kodFelt("T", FELT.T, s); }
  function kodeTvangUtfall(r) { return kodFelt("T", UTFALLSFELT.T, r); }
  function kodeRegulering(s) { return kodFelt("R", FELT.R, s); }
  function kodeReguleringUtfall(r) { return kodFelt("R", UTFALLSFELT.R, r); }

  var VURDER = { Y: vurderYtringPrivatliv, M: vurderMiljøPrøving, T: vurderTvangBarnFamilie, R: vurderReguleringEiendom };

  /* Leser en saklinje og gir sak-objektet tilbake (omvendt av kodeYtring osv.). */
  function lesSak(linje) {
    var deler = String(linje).split("|");
    if (deler.length !== 2 || !FELT[deler[0]]) throw new Error("ugyldig linje: «" + linje + "»");
    var kode = deler[0], liste = FELT[kode];
    var a = deler[1].split(",");
    if (a.length !== liste.length) throw new Error(kode + " krever " + liste.length + " felt, fikk " + a.length);
    var s = {};
    liste.forEach(function (f, i) {
      s[f[0]] = f[1] === "bool" ? lesBool(a[i]) : a[i];
      if (f[1] === "svar" && SVAR.indexOf(a[i]) < 0) throw new Error("ugyldig svar: «" + a[i] + "»");
      if (f[1] === "valg" && f[2].indexOf(a[i]) < 0) throw new Error("ugyldig verdi: «" + a[i] + "»");
    });
    return { kode: kode, sak: s };
  }

  /* Speiler SamspillOrakel.kjørLinje: saklinje inn, utfallslinje ut. */
  function kjørLinje(linje) {
    var l = lesSak(linje);
    return kodFelt(l.kode, UTFALLSFELT[l.kode], VURDER[l.kode](l.sak));
  }

  /* ---------- Metadata for grensesnittet ----------
     felt: skjemafelt i visningsrekkefølge (linjeformatet bruker FELT over). gjelder(s) = false
     betyr at feltet ikke påvirker utfallet med de øvrige valgene.
     deler: delresultatene i Lean-utfallet. ikkeAktuelt(s) gir en tekst når bestemmelsen ikke
     prøves (Lean setter da ja, jf. dersomKrev); merknad(s) gir en forklaring uten å endre statusen.
     eksempler: forventet er samlet utfall slik Lean regner det. */

  var JA_NEI = "svar";

  var KONFLIKTER = [
    {
      id: "ytringPrivatliv",
      kode: "Y",
      vurder: "vurderYtringPrivatliv",
      kodeSak: "kodeYtring",
      kodeUtfall: "kodeYtringUtfall",
      bevisspor: "rettigheter.samspill.ytringPrivatliv",
      paragraf: "§§ 95, 100, 102 og 113 · EMK art. 6, 8 og 10",
      navn: "Ytringsfrihet mot privatliv og offentlig rettergang",
      kort: "Ytring og privatliv",
      hjelp: "En domstol eller annen myndighet vil skjerme noen mot omtale. Retten til privatliv (§ 102) kan begrunne både lukkede dører (§ 95) og grenser for ytringer (§ 100), men vilkårene er forskjellige for hvert tiltak, og forhåndssensur er forbudt etter § 100 fjerde ledd.",
      felt: [
        { navn: "tiltak", type: "valg", gruppe: "Tiltaket", tittel: "Hva gjør myndigheten?",
          hjelp: "Tiltaket avgjør hvilke vilkår som prøves.",
          valg: [
            { verdi: "lukkingRettsmøte", navn: "Lukker rettsmøtet", hjelp: "§ 95 og § 102, EMK art. 6 og 8" },
            { verdi: "referatforbud", navn: "Forbyr referat i etterkant", hjelp: "§ 100 tredje ledd og § 113, EMK art. 8 og 10" },
            { verdi: "forhåndssensur", navn: "Forhåndskontroll av publisering", hjelp: "§ 100 fjerde ledd og § 113" }
          ] },
        { navn: "hjemmel113", type: JA_NEI, gruppe: "§ 100 og § 113: grenser for ytringer", tittel: "Grunnlag i lov",
          hjelp: "Inngrepet har grunnlag i lov (§ 113). EMK krever også at et inngrep i ytringsfriheten er foreskrevet ved lov.",
          gjelder: function (s) { return s.tiltak !== "lukkingRettsmøte"; } },
        { navn: "klar100", type: JA_NEI, gruppe: "§ 100 og § 113: grenser for ytringer", tittel: "Klart definert grense",
          hjelp: "Grensen for hva som ikke kan publiseres, er klart definert (§ 100 tredje ledd).",
          gjelder: function (s) { return s.tiltak !== "lukkingRettsmøte"; } },
        { navn: "tungtveiende100", type: JA_NEI, gruppe: "§ 100 og § 113: grenser for ytringer", tittel: "Særlig tungtveiende hensyn",
          hjelp: "For eksempel et sterkt privatlivsvern etter § 102.",
          gjelder: function (s) { return s.tiltak !== "lukkingRettsmøte"; } },
        { navn: "forsvarlig100", type: JA_NEI, gruppe: "§ 100 og § 113: grenser for ytringer", tittel: "Forsvarlig etter avveining",
          hjelp: "Grensen er forsvarlig holdt opp mot ytringsfrihetens begrunnelser: sannhetssøking, demokrati og individets frie meningsdannelse.",
          gjelder: function (s) { return s.tiltak !== "lukkingRettsmøte"; } },
        { navn: "barnevernUnntak100", type: "bool", gruppe: "§ 100 og § 113: grenser for ytringer", tittel: "Unntaket i § 100 fjerde ledd",
          etikett: "Forhåndskontrollen er nødvendig for å verne barn og unge mot skadelige levende bilder",
          hjelp: "Ellers kan forhåndssensur ikke brukes, selv med lovhjemmel.",
          gjelder: function (s) { return s.tiltak === "forhåndssensur"; } },
        { navn: "domstolKrav95", type: JA_NEI, gruppe: "§ 95 og § 102: lukkede dører", tittel: "Domstolens grunnkrav",
          hjelp: "Uavhengig og upartisk domstol, rimelig tid og rettferdig rettergang (§ 95 første ledd).",
          gjelder: function (s) { return s.tiltak === "lukkingRettsmøte"; } },
        { navn: "privatlivNødvendig", type: JA_NEI, alternativ: true, gruppe: "§ 95 og § 102: lukkede dører", tittel: "Nødvendig av hensyn til privatlivet",
          hjelp: "Hensynet til partenes privatliv (§ 102) gjør lukking nødvendig.",
          gjelder: function (s) { return s.tiltak === "lukkingRettsmøte"; } },
        { navn: "allmentNødvendig", type: JA_NEI, alternativ: true, gruppe: "§ 95 og § 102: lukkede dører", tittel: "Nødvendig av allmenne interesser",
          hjelp: "Tungtveiende allmenne interesser gjør lukking nødvendig.",
          gjelder: function (s) { return s.tiltak === "lukkingRettsmøte"; } },
        { navn: "emkForholdsmessig", type: JA_NEI, gruppe: "EMK (§ 92 og menneskerettsloven §§ 2 og 3)", tittel: "Forholdsmessig etter EMK",
          hjelp: "Balansen mellom art. 8 og art. 10 (og art. 6 ved lukking) er rimelig etter EMDs praksis, for eksempel Axel Springer og Von Hannover." }
      ],
      deler: [
        { nøkkel: "status100", paragraf: "§§ 100 og 113", navn: "Grenser for ytringsfriheten",
          ikkeAktuelt: function (s) { return s.tiltak === "lukkingRettsmøte" ? "Ikke prøvd: lukking begrenser ikke publisering her." : null; } },
        { nøkkel: "status95", paragraf: "§§ 95 og 102", navn: "Lukkede dører",
          ikkeAktuelt: function (s) { return s.tiltak !== "lukkingRettsmøte" ? "Ikke prøvd: rettsmøtet lukkes ikke." : null; } },
        { nøkkel: "statusEMK", paragraf: "EMK art. 6, 8 og 10", navn: "Konvensjonsvernet" }
      ],
      eksempler: [
        { navn: "Lukket rettsmøte i foreldretvist",
          tekst: "En tingrett lukker dørene i en sak om foreldreansvar fordi barnas helse drøftes. Domstolens grunnkrav er oppfylt, og privatlivet gjør lukking nødvendig. Da holder det ene alternativet i § 95, selv om allmenne interesser er ukjent.",
          forventet: "tillattInnenVilkår",
          sak: { tiltak: "lukkingRettsmøte", barnevernUnntak100: false, hjemmel113: "ja", klar100: "nei", tungtveiende100: "ja",
                 forsvarlig100: "ja", domstolKrav95: "ja", privatlivNødvendig: "ja", allmentNødvendig: "ukjent", emkForholdsmessig: "ja" } },
        { navn: "Referatforbud med uklar grense",
          tekst: "Samme sak, men retten forbyr også pressen å gjengi det som ble sagt. Loven gir hjemmel, men grensen for hva som ikke kan gjengis, er ikke klart definert. Lukkingen står seg, men referatforbudet svikter etter § 100 tredje ledd. EMK er ikke påvist brutt.",
          forventet: "sperretGrunnlov",
          sak: { tiltak: "referatforbud", barnevernUnntak100: false, hjemmel113: "ja", klar100: "nei", tungtveiende100: "ja",
                 forsvarlig100: "ja", domstolKrav95: "ja", privatlivNødvendig: "ja", allmentNødvendig: "ukjent", emkForholdsmessig: "ja" } },
        { navn: "Referatforbud uten lovhjemmel",
          tekst: "En kommune forbyr lokalavisen å omtale en barnevernssak, uten at noen lov gir grunnlag for forbudet. Uten lovhjemmel svikter både § 113 og EMKs krav om at inngrepet er foreskrevet ved lov.",
          forventet: "sperretBegge",
          sak: { tiltak: "referatforbud", barnevernUnntak100: false, hjemmel113: "nei", klar100: "nei", tungtveiende100: "ja",
                 forsvarlig100: "ukjent", domstolKrav95: "ukjent", privatlivNødvendig: "ukjent", allmentNødvendig: "ukjent", emkForholdsmessig: "ja" } },
        { navn: "Forhåndskontroll før trykking",
          tekst: "En lov krever at en avis viser fram en reportasje om en kjent persons sykdom før den trykkes. Alle vilkårene i tredje ledd og EMK er oppfylt, men § 100 fjerde ledd forbyr forhåndssensur utenfor barnevernunntaket.",
          forventet: "sperretGrunnlov",
          sak: { tiltak: "forhåndssensur", barnevernUnntak100: false, hjemmel113: "ja", klar100: "ja", tungtveiende100: "ja",
                 forsvarlig100: "ja", domstolKrav95: "ja", privatlivNødvendig: "ja", allmentNødvendig: "ja", emkForholdsmessig: "ja" } },
        { navn: "Aldersgrense på voldsfilm",
          tekst: "Et filmtilsyn setter aldersgrense før en voldsfilm vises på kino. Forhåndskontrollen skal verne barn og unge mot skadelige levende bilder, og faller dermed innenfor unntaket i § 100 fjerde ledd.",
          forventet: "tillattInnenVilkår",
          sak: { tiltak: "forhåndssensur", barnevernUnntak100: true, hjemmel113: "ja", klar100: "ja", tungtveiende100: "ja",
                 forsvarlig100: "ja", domstolKrav95: "ja", privatlivNødvendig: "ja", allmentNødvendig: "ja", emkForholdsmessig: "ja" } }
      ]
    },
    {
      id: "miljøPrøving",
      kode: "M",
      vurder: "vurderMiljøPrøving",
      kodeSak: "kodeMiljø",
      kodeUtfall: "kodeMiljøUtfall",
      bevisspor: "rettigheter.samspill.miljøPrøving",
      paragraf: "§§ 89, 92 og 112 · EMK art. 8",
      navn: "Miljørett, domstolsprøving og EMK",
      kort: "Miljø og prøving",
      hjelp: "Staten gir tillatelse til et inngrep med miljøvirkninger. § 112 stiller krav til disponering, utredning og tiltak, men hvor hardt domstolene prøver tiltakene, avhenger av om Stortinget selv har behandlet saken. EMK art. 8 prøves ved siden av.",
      felt: [
        { navn: "sakReist89", type: "bool", gruppe: "Saken", tittel: "Sak for domstolene (§ 89)",
          etikett: "Noen har reist sak om vedtaket",
          hjelp: "Utløser domstolens prøvingsplikt, men endrer ikke den materielle vurderingen." },
        { navn: "stortingsbehandlet", type: "bool", gruppe: "Saken", tittel: "Stortingsbehandling",
          etikett: "Stortinget har selv behandlet eller tatt stilling til tiltaket",
          hjelp: "Da gjelder valget av prøvingsstandard nedenfor." },
        { navn: "standard", type: "valg", gruppe: "Saken", tittel: "Prøvingsstandard etter § 112 tredje ledd",
          hjelp: "Høyesterett i plenum fastslo i HR-2020-2472-P en høy terskel («grovt tilsidesatt») når Stortinget har tatt stilling. «Vanlig prøving» er et kontrafaktisk sammenligningsalternativ.",
          valg: [
            { verdi: "grovTilsidesettelse", navn: "Gjeldende høy terskel: «grovt tilsidesatt»", hjelp: "HR-2020-2472-P: domstolen griper bare inn ved grov tilsidesettelse" },
            { verdi: "vanligForholdsmessighet", navn: "Kontrafaktisk: vanlig prøving av tiltakene", hjelp: "Viser effekten dersom domstolen prøver tiltakene fullt ut" }
          ],
          gjelder: function (s) { return s.stortingsbehandlet; } },
        { navn: "langsiktig112", type: JA_NEI, gruppe: "§ 112 første ledd: disponering", tittel: "Langsiktig disponering",
          hjelp: "Naturressursene disponeres ut fra en langsiktig betraktning." },
        { navn: "allsidig112", type: JA_NEI, gruppe: "§ 112 første ledd: disponering", tittel: "Allsidig disponering",
          hjelp: "Alle relevante hensyn er tatt med i disponeringen." },
        { navn: "etterslekt112", type: JA_NEI, gruppe: "§ 112 første ledd: disponering", tittel: "Etterslektens rett",
          hjelp: "Disponeringen ivaretar retten også for kommende slekter." },
        { navn: "kunnskapUtredet112", type: JA_NEI, gruppe: "§ 112 annet ledd: kunnskap", tittel: "Miljøvirkningene er utredet",
          hjelp: "Det finnes tilstrekkelig kunnskap om virkningene av det planlagte inngrepet." },
        { navn: "ikkeGrovtTilsidesatt112", type: JA_NEI, gruppe: "§ 112 tredje ledd: tiltak", tittel: "Plikten er ikke grovt tilsidesatt",
          hjelp: "Prøves bare under høy terskel ved stortingsbehandling.",
          gjelder: function (s) { return s.stortingsbehandlet && s.standard === "grovTilsidesettelse"; } },
        { navn: "tiltakTilstrekkelig112", type: JA_NEI, gruppe: "§ 112 tredje ledd: tiltak", tittel: "Tiltakene er tilstrekkelige",
          hjelp: "Statens tiltak gjennomfører grunnsetningene i første og annet ledd på forsvarlig vis.",
          gjelder: function (s) { return !(s.stortingsbehandlet && s.standard === "grovTilsidesettelse"); } },
        { navn: "emkArt8Sikret", type: JA_NEI, gruppe: "EMK (§ 92 og menneskerettsloven §§ 2 og 3)", tittel: "Effektiv beskyttelse etter EMK art. 8",
          hjelp: "Staten oppfyller plikten til å verne mot alvorlig miljø- og helsefare (art. 8, jf. EMD KlimaSeniorinnen 2024 og Greenpeace Nordic mot Norge 2025)." }
      ],
      deler: [
        { nøkkel: "prøvingsplikt89", type: "bool", paragraf: "§ 89", navn: "Domstolens prøvingsplikt" },
        { nøkkel: "statusDisponering112", paragraf: "§ 112 første ledd", navn: "Disponering og etterslekt" },
        { nøkkel: "statusKunnskap112", paragraf: "§ 112 annet ledd", navn: "Kunnskap og utredning" },
        { nøkkel: "statusTiltak112", paragraf: "§ 112 tredje ledd", navn: "Statens tiltak",
          merknad: function (s) {
            return s.stortingsbehandlet && s.standard === "grovTilsidesettelse"
              ? "Prøvd under høy terskel (grov tilsidesettelse)." : "Prøvd som vanlig tiltakskontroll.";
          } },
        { nøkkel: "statusEMK8", paragraf: "§ 92 · EMK art. 8", navn: "Vern mot miljø- og helsefare" }
      ],
      eksempler: [
        { navn: "Klimasøksmål, høy terskel",
          tekst: "Tenkt sak inspirert av terskelen i HR-2020-2472-P: Stortinget har tatt stilling til nye tillatelser, og vi antar at plikten ikke er grovt tilsidesatt, mens et strengere tiltakskrav ikke er oppfylt. Under gjeldende høy terskel består vedtaket.",
          forventet: "tillattInnenVilkår",
          sak: { sakReist89: true, stortingsbehandlet: true, standard: "grovTilsidesettelse", langsiktig112: "ja", allsidig112: "ja",
                 etterslekt112: "ja", kunnskapUtredet112: "ja", ikkeGrovtTilsidesatt112: "ja", tiltakTilstrekkelig112: "nei", emkArt8Sikret: "ja" } },
        { navn: "Samme sak, vanlig prøving",
          tekst: "Kontrafaktisk sammenligning: bare prøvingsstandarden er endret fra HR-2020-2472-Ps høye terskel til full forholdsmessighetskontroll. Under de samme antatte premissene sperrer § 112.",
          forventet: "sperretGrunnlov",
          sak: { sakReist89: true, stortingsbehandlet: true, standard: "vanligForholdsmessighet", langsiktig112: "ja", allsidig112: "ja",
                 etterslekt112: "ja", kunnskapUtredet112: "ja", ikkeGrovtTilsidesatt112: "ja", tiltakTilstrekkelig112: "nei", emkArt8Sikret: "ja" } },
        { navn: "Helsefare uten vern (EMK art. 8)",
          tekst: "Et anlegg slipper ut stoffer som gir alvorlig helsefare for naboene. § 112 passerer under høy terskel, men staten gir ikke effektivt vern. EMK art. 8 sperrer selvstendig, via § 92 og menneskerettsloven §§ 2 og 3.",
          forventet: "sperretEMK",
          sak: { sakReist89: true, stortingsbehandlet: true, standard: "grovTilsidesettelse", langsiktig112: "ja", allsidig112: "ja",
                 etterslekt112: "ja", kunnskapUtredet112: "ja", ikkeGrovtTilsidesatt112: "ja", tiltakTilstrekkelig112: "ja", emkArt8Sikret: "nei" } },
        { navn: "Vindkraft uten utredning",
          tekst: "Et departement gir konsesjon til et vindkraftverk uten å utrede virkningene for reindrift og fugleliv. Stortinget har ikke behandlet saken. Manglende kunnskap sperrer selvstendig etter § 112 annet ledd, mens EMK står åpen.",
          forventet: "sperretGrunnlov",
          sak: { sakReist89: false, stortingsbehandlet: false, standard: "vanligForholdsmessighet", langsiktig112: "ja", allsidig112: "ja",
                 etterslekt112: "ja", kunnskapUtredet112: "nei", ikkeGrovtTilsidesatt112: "ukjent", tiltakTilstrekkelig112: "ukjent", emkArt8Sikret: "ukjent" } }
      ]
    },
    {
      id: "tvangBarn",
      kode: "T",
      vurder: "vurderTvangBarnFamilie",
      kodeSak: "kodeTvang",
      kodeUtfall: "kodeTvangUtfall",
      bevisspor: "rettigheter.samspill.tvangBarn",
      paragraf: "§§ 93, 94, 102, 104 og 113 · EMK art. 3, 5 og 8",
      navn: "Frihetsberøvelse, barn og familieliv",
      kort: "Tvang og barn",
      hjelp: "Myndighetene holder noen fast. § 94 stiller fem vilkår, men når et barn berøres, kommer § 104 i tillegg, og § 102 verner familielivet. Forbudet mot tortur og umenneskelig behandling i § 93 er absolutt og kan ikke veies mot noe.",
      felt: [
        { navn: "brudd93Absolutt", type: JA_NEI, omvendt: true, gruppe: "§ 93: absolutt vern", tittel: "Umenneskelig eller nedverdigende behandling",
          hjelp: "Svar ja hvis tiltaket er tortur eller umenneskelig eller nedverdigende behandling. Da er forbudet brutt, uansett resten (EMK art. 3)." },
        { navn: "hjemmel113", type: JA_NEI, gruppe: "§§ 94 og 113: frihetsberøvelse", tittel: "Lovbestemt tilfelle",
          hjelp: "Tilfellet er bestemt i lov, og inngrepet har grunnlag i lov." },
        { navn: "fremgang94", type: JA_NEI, gruppe: "§§ 94 og 113: frihetsberøvelse", tittel: "Lovlig fremgangsmåte",
          hjelp: "Frihetsberøvelsen skjer slik lovene foreskriver." },
        { navn: "nødvendig94", type: JA_NEI, gruppe: "§§ 94 og 113: frihetsberøvelse", tittel: "Nødvendig",
          hjelp: "Frihetsberøvelsen er nødvendig." },
        { navn: "forholdsmessig94", type: JA_NEI, gruppe: "§§ 94 og 113: frihetsberøvelse", tittel: "Forholdsmessig",
          hjelp: "Frihetsberøvelsen er ikke et uforholdsmessig inngrep." },
        { navn: "prøving94", type: JA_NEI, gruppe: "§§ 94 og 113: frihetsberøvelse", tittel: "Rettidig domstolskontroll",
          hjelp: "Personen fremstilles snarest for en domstol eller kan få saken prøvd uten ugrunnet opphold." },
        { navn: "berørerBarn", type: "bool", gruppe: "§ 104: barn", tittel: "Barn berørt",
          etikett: "Tiltaket berører et barn",
          hjelp: "Da gjelder kravene i § 104 og barnekonvensjonen art. 3." },
        { navn: "barnHørt104", type: JA_NEI, gruppe: "§ 104: barn", tittel: "Barnet er hørt",
          hjelp: "Barnet har fått si sin mening, og meningen er tillagt vekt etter alder og utvikling (§ 104 første ledd).",
          gjelder: function (s) { return s.berørerBarn; } },
        { navn: "barnetsBeste104", type: JA_NEI, gruppe: "§ 104: barn", tittel: "Barnets beste",
          hjelp: "Barnets beste er et grunnleggende hensyn i avgjørelsen (§ 104 annet ledd).",
          gjelder: function (s) { return s.berørerBarn; } },
        { navn: "familieliv102", type: JA_NEI, gruppe: "§ 102: familieliv", tittel: "Forholdsmessig inngrep i familielivet",
          hjelp: "Inngrepet i familie- og privatlivet er forholdsmessig." },
        { navn: "emkSikret", type: JA_NEI, gruppe: "EMK (§ 92 og menneskerettsloven §§ 2 og 3)", tittel: "Konvensjonskravene er oppfylt",
          hjelp: "Tiltaket oppfyller EMK art. 5 og 8 og barnekonvensjonen art. 3. Et brudd på § 93 er alltid også brudd på art. 3." }
      ],
      deler: [
        { nøkkel: "status93", paragraf: "§ 93", navn: "Forbud mot umenneskelig behandling" },
        { nøkkel: "status94", paragraf: "§§ 94 og 113", navn: "Frihetsberøvelse" },
        { nøkkel: "status104", paragraf: "§ 104", navn: "Barnets rett og barnets beste",
          ikkeAktuelt: function (s) { return s.berørerBarn ? null : "Ikke prøvd: ingen barn berørt."; } },
        { nøkkel: "status102", paragraf: "§ 102", navn: "Familieliv" },
        { nøkkel: "statusEMK", paragraf: "EMK art. 3, 5 og 8", navn: "Konvensjonsvernet" }
      ],
      eksempler: [
        { navn: "Lovlig varetektsfengsling",
          tekst: "En voksen siktet varetektsfengsles etter straffeprosessloven og fremstilles for retten dagen etter pågripelsen. Alle vilkår er oppfylt, og ingen barn berøres.",
          forventet: "tillattInnenVilkår",
          sak: { berørerBarn: false, brudd93Absolutt: "nei", hjemmel113: "ja", fremgang94: "ja", nødvendig94: "ja", forholdsmessig94: "ja",
                 prøving94: "ja", barnHørt104: "ukjent", barnetsBeste104: "ukjent", familieliv102: "ja", emkSikret: "ja" } },
        { navn: "16-åring i varetekt uten å bli hørt",
          tekst: "En 16-åring varetektsfengsles. Alle fem vilkårene i § 94 er oppfylt, men retten har ikke latt gutten uttale seg. § 104 skjerper kravene, og tiltaket sperres av Grunnloven.",
          forventet: "sperretGrunnlov",
          sak: { berørerBarn: true, brudd93Absolutt: "nei", hjemmel113: "ja", fremgang94: "ja", nødvendig94: "ja", forholdsmessig94: "ja",
                 prøving94: "ja", barnHørt104: "nei", barnetsBeste104: "ja", familieliv102: "ja", emkSikret: "ja" } },
        { navn: "Langvarig isolasjon i fengsel",
          tekst: "En innsatt holdes i lang tid i fullstendig isolasjon under forhold som utgjør umenneskelig behandling. § 93 er absolutt: tiltaket sperres av både Grunnloven og EMK art. 3, uansett lovhjemmel og formål.",
          forventet: "sperretBegge",
          sak: { berørerBarn: false, brudd93Absolutt: "ja", hjemmel113: "ja", fremgang94: "ja", nødvendig94: "ja", forholdsmessig94: "ja",
                 prøving94: "ja", barnHørt104: "ukjent", barnetsBeste104: "ukjent", familieliv102: "ja", emkSikret: "ja" } },
        { navn: "Tvangsplassering av ungdom",
          tekst: "En 15-åring plasseres på institusjon uten samtykke på grunn av alvorlige atferdsvansker. Hjemmel og saksbehandling er i orden, men det er uavklart om plasseringen er forholdsmessig og hva den betyr for familielivet.",
          forventet: "avveiningÅpen",
          sak: { berørerBarn: true, brudd93Absolutt: "nei", hjemmel113: "ja", fremgang94: "ja", nødvendig94: "ja", forholdsmessig94: "ukjent",
                 prøving94: "ja", barnHørt104: "ja", barnetsBeste104: "ja", familieliv102: "ukjent", emkSikret: "ukjent" } }
      ]
    },
    {
      id: "reguleringEiendom",
      kode: "R",
      vurder: "vurderReguleringEiendom",
      kodeSak: "kodeRegulering",
      kodeUtfall: "kodeReguleringUtfall",
      bevisspor: "rettigheter.samspill.reguleringEiendom",
      paragraf: "§§ 89, 97, 98, 105 og 113 · EMK P1-1",
      navn: "Regulering, eiendom og tilbakevirkning",
      kort: "Regulering og eiendom",
      hjelp: "En ny regel griper inn i noens eiendom eller økonomi. Tiltaket må ha lovhjemmel, kan ikke ha forbudt tilbakevirkning, krever full erstatning ved avståelse og må ikke forskjellsbehandle usaklig. EMKs eiendomsvern (første tilleggsprotokoll art. 1) prøves ved siden av.",
      felt: [
        { navn: "sakReist89", type: "bool", gruppe: "Saken", tittel: "Sak for domstolene (§ 89)",
          etikett: "Noen har reist sak om tiltaket",
          hjelp: "Utløser domstolens prøvingsplikt, men endrer ikke den materielle vurderingen." },
        { navn: "hjemmel113", type: JA_NEI, gruppe: "§ 113: lovkravet", tittel: "Grunnlag i lov",
          hjelp: "Inngrepet har grunnlag i lov. EMK P1-1 krever også at inngrepet er lovbestemt." },
        { navn: "forbudtTilbakevirkning97", type: JA_NEI, omvendt: true, gruppe: "§ 97: tilbakevirkning", tittel: "Har loven tilbakevirkning som § 97 forbyr?",
          hjelp: "Svar ja hvis regelen etter en rettslig vurdering har tilbakevirkende kraft som § 97 forbyr. Da er § 97 brutt." },
        { navn: "avståelse105", type: "bool", gruppe: "§ 105: eiendomsvern", tittel: "Avståelse",
          etikett: "Eieren må avstå eiendommen til offentlig bruk",
          hjelp: "Da krever § 105 full erstatning av statskassen." },
        { navn: "fullErstatning105", type: JA_NEI, gruppe: "§ 105: eiendomsvern", tittel: "Full erstatning",
          hjelp: "Eieren får full erstatning.",
          gjelder: function (s) { return s.avståelse105; } },
        { navn: "forskjellsbehandling98", type: "bool", gruppe: "§ 98: likhet", tittel: "Forskjellsbehandling",
          etikett: "Tiltaket behandler eiere ulikt",
          hjelp: "Da må forskjellsbehandlingen være saklig og forholdsmessig." },
        { navn: "sakligForholdsmessig98", type: JA_NEI, gruppe: "§ 98: likhet", tittel: "Saklig og forholdsmessig",
          hjelp: "Forskjellsbehandlingen er både saklig og forholdsmessig.",
          gjelder: function (s) { return s.forskjellsbehandling98; } },
        { navn: "emkP1_1Forholdsmessig", type: JA_NEI, gruppe: "EMK (§ 92 og menneskerettsloven §§ 2 og 3)", tittel: "Forholdsmessig etter EMK P1-1",
          hjelp: "Inngrepet tjener et legitimt formål og gir en rimelig balanse mellom samfunnets og eierens interesser." }
      ],
      deler: [
        { nøkkel: "prøvingsplikt89", type: "bool", paragraf: "§ 89", navn: "Domstolens prøvingsplikt" },
        { nøkkel: "status113", paragraf: "§ 113", navn: "Lovkravet" },
        { nøkkel: "status97", paragraf: "§ 97", navn: "Forbud mot tilbakevirkning" },
        { nøkkel: "status105", paragraf: "§ 105", navn: "Full erstatning ved avståelse",
          ikkeAktuelt: function (s) { return s.avståelse105 ? null : "Ikke prøvd: ingen avståelse."; } },
        { nøkkel: "status98", paragraf: "§ 98", navn: "Likhet for loven",
          ikkeAktuelt: function (s) { return s.forskjellsbehandling98 ? null : "Ikke prøvd: ingen forskjellsbehandling."; } },
        { nøkkel: "statusEMK", paragraf: "EMK P1-1", navn: "Konvensjonens eiendomsvern" }
      ],
      eksempler: [
        { navn: "Regulering til grøntområde",
          tekst: "En kommune regulerer et ubebygd område til park etter plan- og bygningsloven. Eierne kan bruke grunnen som før, regelen virker bare framover, og alle behandles likt.",
          forventet: "tillattInnenVilkår",
          sak: { sakReist89: false, avståelse105: false, forskjellsbehandling98: false, hjemmel113: "ja", forbudtTilbakevirkning97: "nei",
                 fullErstatning105: "ukjent", sakligForholdsmessig98: "ukjent", emkP1_1Forholdsmessig: "ja" } },
        { navn: "Skatt med forbudt tilbakevirkning",
          tekst: "En ny skatteregel legger ekstra skatt på salg som allerede er gjennomført. Domstolen kommer til at tilbakevirkningen er forbudt etter § 97. EMK ville godtatt regelen, men Grunnloven sperrer.",
          forventet: "sperretGrunnlov",
          sak: { sakReist89: true, avståelse105: false, forskjellsbehandling98: false, hjemmel113: "ja", forbudtTilbakevirkning97: "ja",
                 fullErstatning105: "ukjent", sakligForholdsmessig98: "ukjent", emkP1_1Forholdsmessig: "ja" } },
        { navn: "Ekspropriasjon uten full erstatning",
          tekst: "Staten eksproprierer en tomt til ny vei, men erstatningen dekker bare en del av verdien. EMK kan godta noe under full verdi, men § 105 krever full erstatning. Grunnloven går her lenger enn EMK.",
          forventet: "sperretGrunnlov",
          sak: { sakReist89: true, avståelse105: true, forskjellsbehandling98: false, hjemmel113: "ja", forbudtTilbakevirkning97: "nei",
                 fullErstatning105: "nei", sakligForholdsmessig98: "ukjent", emkP1_1Forholdsmessig: "ja" } },
        { navn: "Fritak bare for enkelte eiere",
          tekst: "En ny byggegrense gir fritak for eiere som har søkt før en bestemt dato. Det er uavklart om skillet er saklig og forholdsmessig, og om inngrepet står seg etter EMK.",
          forventet: "avveiningÅpen",
          sak: { sakReist89: false, avståelse105: false, forskjellsbehandling98: true, hjemmel113: "ja", forbudtTilbakevirkning97: "nei",
                 fullErstatning105: "ukjent", sakligForholdsmessig98: "ukjent", emkP1_1Forholdsmessig: "ukjent" } }
      ]
    }
  ];

  var api = {
    SVAR: SVAR,
    UTFALL: UTFALL,
    MEDIETILTAK: MEDIETILTAK,
    PRØVINGSSTANDARDER: PRØVINGSSTANDARDER,
    begge: begge,
    enten: enten,
    motsatt: motsatt,
    dersomKrev: dersomKrev,
    kombinerUtfall: kombinerUtfall,
    erSperret: erSperret,
    vurderYtringPrivatliv: vurderYtringPrivatliv,
    vurderMiljøPrøving: vurderMiljøPrøving,
    vurderTvangBarnFamilie: vurderTvangBarnFamilie,
    vurderReguleringEiendom: vurderReguleringEiendom,
    kodeYtring: kodeYtring,
    kodeYtringUtfall: kodeYtringUtfall,
    kodeMiljø: kodeMiljø,
    kodeMiljøUtfall: kodeMiljøUtfall,
    kodeTvang: kodeTvang,
    kodeTvangUtfall: kodeTvangUtfall,
    kodeRegulering: kodeRegulering,
    kodeReguleringUtfall: kodeReguleringUtfall,
    FELT: FELT,
    UTFALLSFELT: UTFALLSFELT,
    lesSak: lesSak,
    kjørLinje: kjørLinje,
    KONFLIKTER: KONFLIKTER
  };

  if (typeof module !== "undefined" && module.exports) module.exports = api;
  if (rot) rot.GrunnleanenSamspill = api;
})(typeof window !== "undefined" ? window : null);
