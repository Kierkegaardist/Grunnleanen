/* Beredskap, krisefullmakter og parlamentarisme: en nøyaktig speiling av
   Grunnloven/Krise.lean og Grunnloven/Parlamentarisme.lean (milepæl 8).
   Hver funksjon her svarer til definisjonen med samme navn i Lean, og
   if-kjedene står i samme rekkefølge som i Lean, slik at første sperre vinner
   på samme måte. Tilstander er rene dataobjekter. utførParlSteg endrer aldri
   tilstanden den får, men returnerer en ny kopi (eller null når handlingen er
   ulovlig). Trådformatet (kodeKriseSak, kodeParlTilstand, kodeParlHandling)
   følger lesKriseSak, lesParlTilstand og lesParlHandling i tester/Krise.lean. */
(function () {
  "use strict";

  /* ---------- Hjelpere for Nat, Bool og kopiering ---------- */

  function erNat(n) { return typeof n === "number" && Number.isInteger(n) && n >= 0; }
  function nat(n, navn) {
    if (!erNat(n)) throw new TypeError(navn + " må være et naturlig tall, fikk " + n);
    return n;
  }
  function bool(b, navn) {
    if (typeof b !== "boolean") throw new TypeError(navn + " må være true eller false, fikk " + b);
    return b;
  }
  /** Lean-subtraksjon på Nat: stopper på 0. */
  function minusNat(a, b) { return Math.max(0, a - b); }
  function b01(b) { return b ? "1" : "0"; }
  function kopi(x) { return JSON.parse(JSON.stringify(x)); }
  function med(grunnlag, endringer) {
    var ny = kopi(grunnlag), k;
    for (k in endringer) ny[k] = endringer[k];
    return ny;
  }

  /* =====================================================================
     Del 1: Krise.lean
     ===================================================================== */

  /** KriseNivå (Krise.lean § 1). */
  var KRISE_NIVÅER = ["normal", "ekstraordinærFredstid", "krigEllerKrigsfare", "stortingAvskåret"];

  /** Tiltakstype (Krise.lean § 2). */
  var TILTAKSTYPER = ["provisoriskAnordning", "beredskapsforskrift", "forsvarskommando", "traktat", "konstitusjonellNødrett"];

  /** KriseUtfall (Krise.lean § 2). */
  var KRISE_UTFALL = ["gyldig", "gyldigKunSomNødrett", "ugyldigForm", "ugyldigKompetanse", "ugyldigGrunnlov", "opphevetEllerUtløpt"];

  /** KriseNivå.erKrigEllerAvskåret: vilkåret i beredskapsloven §§ 1 og 3. */
  function erKrigEllerAvskåret(nivå) {
    sjekkNivå(nivå);
    return nivå === "krigEllerKrigsfare" || nivå === "stortingAvskåret";
  }

  function sjekkNivå(n) {
    if (KRISE_NIVÅER.indexOf(n) < 0) throw new TypeError("ukjent kriseNivå: " + n);
    return n;
  }
  function sjekkTiltak(t) {
    if (TILTAKSTYPER.indexOf(t) < 0) throw new TypeError("ukjent tiltakstype: " + t);
    return t;
  }

  /* ---------- Beredskapslov (lovgrensesnitt) ---------- */

  /** Feltene i en Beredskapslov-instans i samme rekkefølge som i Lean. */
  var BEREDSKAPSLOV_FELT = ["kravOmKrigEllerFare", "kanFravikeVanligLov", "kanFravikeGrunnlov",
    "straksMeddelelseTilStortinget", "stortingetsOpphevelsesrett", "tidsbegrenset"];

  /** prøvBeredskapslov: beregnbar grunnlovskontroll (§§ 49, 75, 113 og 121). */
  function prøvBeredskapslov(L) {
    BEREDSKAPSLOV_FELT.forEach(function (f) { bool(L[f], f); });
    return L.kravOmKrigEllerFare &&
      !L.kanFravikeGrunnlov &&
      L.straksMeddelelseTilStortinget &&
      L.stortingetsOpphevelsesrett &&
      L.tidsbegrenset;
  }

  /** De tre navngitte instansene i Krise.lean. */
  var BEREDSKAPSLOVER = [
    {
      id: "beredskapsloven1950",
      navn: "Beredskapsloven (gjeldende 1950)",
      kort: "Gjeldende lov",
      beskrivelse: "Lov 15. desember 1950 nr. 7. Gir Kongen i statsråd fullmakt til å utfylle eller fravike vanlig lov under krig, krigsfare eller når Stortinget er avskåret, men bare med straks melding til Stortinget, som når som helst kan oppheve bestemmelsene.",
      teorem: "beredskapsloven1950_gyldig",
      kravOmKrigEllerFare: true, kanFravikeVanligLov: true, kanFravikeGrunnlov: false,
      straksMeddelelseTilStortinget: true, stortingetsOpphevelsesrett: true, tidsbegrenset: true
    },
    {
      id: "beredskapslovMedGrunnlovsfravik",
      navn: "Hypotetisk beredskapslov med grunnlovsfravik",
      kort: "Med grunnlovsfravik",
      beskrivelse: "Tenkt lov som forsøker å delegere adgang til å fravike selve Grunnloven til Kongen i statsråd. En vanlig lov kan ikke gi mer myndighet enn Stortinget selv har; Grunnloven endres bare etter § 121.",
      teorem: "grunnlovsfravik_ugyldig",
      kravOmKrigEllerFare: true, kanFravikeVanligLov: true, kanFravikeGrunnlov: true,
      straksMeddelelseTilStortinget: true, stortingetsOpphevelsesrett: true, tidsbegrenset: true
    },
    {
      id: "beredskapslovUtenKontroll",
      navn: "Hypotetisk beredskapslov uten stortingskontroll",
      kort: "Uten stortingskontroll",
      beskrivelse: "Tenkt lov uten plikt til å melde fra til Stortinget og uten Stortingets rett til å oppheve bestemmelsene. Da faller den løpende kontrollen etter § 75 bort.",
      teorem: "utenKontroll_ugyldig",
      kravOmKrigEllerFare: true, kanFravikeVanligLov: true, kanFravikeGrunnlov: false,
      straksMeddelelseTilStortinget: false, stortingetsOpphevelsesrett: false, tidsbegrenset: true
    }
  ];

  /** Trådformat for oraklets B-linje: «krig,grl,medd,opph,tids». */
  function kodeBeredskapslov(L) {
    return [L.kravOmKrigEllerFare, L.kanFravikeGrunnlov, L.straksMeddelelseTilStortinget,
      L.stortingetsOpphevelsesrett, L.tidsbegrenset].map(function (b, i) { return b01(bool(b, "felt " + i)); }).join(",");
  }

  /* ---------- KriseSak ---------- */

  /** De 17 boolske feltene i KriseSak, i samme rekkefølge som lesKriseSak (felt 2–18). */
  var KRISE_BOOL_FELT = [
    "stortingSamlet", "statsrådBeslutningsdyktig", "foredrattIStatsråd", "protokollOgProtestOk",
    "opplystStortinget82", "innenfor17Område", "striderMotLov", "striderMotGrunnlov",
    "berørerUfravikelig93", "harLovhjemmel113", "stortingSamtykke", "meddeltStortinget",
    "opphevetEllerUtløpt", "militærMotInnbyggere", "ulovligKommandooverføring",
    "kreverStortingssamtykke", "nødrettVilkårOppfylt"
  ];
  /** Alle 19 feltene i KriseSak i trådrekkefølge. */
  var KRISE_FELT = ["nivå", "tiltak"].concat(KRISE_BOOL_FELT);

  function sjekkKriseSak(s) {
    if (!s || typeof s !== "object") throw new TypeError("KriseSak må være et objekt");
    sjekkNivå(s.nivå);
    sjekkTiltak(s.tiltak);
    KRISE_BOOL_FELT.forEach(function (f) { bool(s[f], f); });
    return s;
  }

  /** statsrådFormOk: §§ 27, 28, 30 og 82. */
  function statsrådFormOk(s) {
    sjekkKriseSak(s);
    return s.statsrådBeslutningsdyktig && s.foredrattIStatsråd &&
      s.protokollOgProtestOk && s.opplystStortinget82;
  }

  /** vurderProvisorisk17: § 17. */
  function vurderProvisorisk17(s) {
    sjekkKriseSak(s);
    if (s.berørerUfravikelig93 || s.striderMotGrunnlov) return "ugyldigGrunnlov";
    if (s.opphevetEllerUtløpt) return "opphevetEllerUtløpt";
    if (!statsrådFormOk(s)) return "ugyldigForm";
    if (!s.innenfor17Område || s.striderMotLov || !s.harLovhjemmel113) return "ugyldigKompetanse";
    return "gyldig";
  }

  /** vurderBeredskap3: beredskapsloven § 3. */
  function vurderBeredskap3(s) {
    sjekkKriseSak(s);
    if (s.berørerUfravikelig93 || s.striderMotGrunnlov) return "ugyldigGrunnlov";
    if (s.opphevetEllerUtløpt) return "opphevetEllerUtløpt";
    if (!statsrådFormOk(s)) return "ugyldigForm";
    if (!erKrigEllerAvskåret(s.nivå) || !s.meddeltStortinget) return "ugyldigKompetanse";
    return "gyldig";
  }

  /** vurderForsvar25: § 25 (og § 113). */
  function vurderForsvar25(s) {
    sjekkKriseSak(s);
    if (s.berørerUfravikelig93 || s.striderMotGrunnlov) return "ugyldigGrunnlov";
    if (!statsrådFormOk(s)) return "ugyldigForm";
    if (s.ulovligKommandooverføring) return "ugyldigKompetanse";
    if (s.militærMotInnbyggere && !s.harLovhjemmel113) return "ugyldigKompetanse";
    if (s.kreverStortingssamtykke && !s.stortingSamtykke) return "ugyldigKompetanse";
    return "gyldig";
  }

  /** vurderTraktat26: § 26 andre ledd (og § 75 g). */
  function vurderTraktat26(s) {
    sjekkKriseSak(s);
    if (s.berørerUfravikelig93 || s.striderMotGrunnlov) return "ugyldigGrunnlov";
    if (!statsrådFormOk(s)) return "ugyldigForm";
    if (s.kreverStortingssamtykke && !s.stortingSamtykke) return "ugyldigKompetanse";
    return "gyldig";
  }

  /** vurderNødrett: ulovfestet konstitusjonell nødrett (krever avskåret Storting). */
  function vurderNødrett(s) {
    sjekkKriseSak(s);
    if (s.berørerUfravikelig93) return "ugyldigGrunnlov";
    if (s.opphevetEllerUtløpt) return "opphevetEllerUtløpt";
    if (s.nivå !== "stortingAvskåret" || s.stortingSamlet) return "ugyldigKompetanse";
    if (!s.statsrådBeslutningsdyktig || !s.protokollOgProtestOk) return "ugyldigForm";
    if (!s.nødrettVilkårOppfylt || !s.meddeltStortinget) return "ugyldigKompetanse";
    return "gyldigKunSomNødrett";
  }

  /** vurderKriseSak: samlet vurdering etter tiltakstype. */
  function vurderKriseSak(s) {
    sjekkKriseSak(s);
    switch (s.tiltak) {
      case "provisoriskAnordning": return vurderProvisorisk17(s);
      case "beredskapsforskrift": return vurderBeredskap3(s);
      case "forsvarskommando": return vurderForsvar25(s);
      case "traktat": return vurderTraktat26(s);
      default: return vurderNødrett(s);
    }
  }

  /* ---------- Forklaring trinn for trinn ----------
     Samme if-kjede som vurderingsfunksjonene over, skrevet som en tabell slik at
     grensesnittet kan vise hvilket vilkår som avgjorde saken. forklarKriseSak(s).utfall
     er alltid lik vurderKriseSak(s); tester/kontroller kan prøve det uttømmende. */

  function formGrunner(s) {
    var g = [];
    if (!s.statsrådBeslutningsdyktig) g.push("Statsrådet er ikke beslutningsdyktig (§ 27).");
    if (!s.foredrattIStatsråd) g.push("Saken er ikke foredratt i statsråd (§ 28).");
    if (!s.protokollOgProtestOk) g.push("Protokoll eller protestplikt er ikke oppfylt (§ 30).");
    if (!s.opplystStortinget82) g.push("Stortinget har ikke fått nødvendige og riktige opplysninger (§ 82).");
    return g;
  }
  function grunnlovGrunner(s, medGrunnlov) {
    var g = [];
    if (s.berørerUfravikelig93) g.push("Tiltaket berører det ufravikelige vernet i § 93 (tortur, dødsstraff, slaveri, umenneskelig behandling).");
    if (medGrunnlov && s.striderMotGrunnlov) g.push("Tiltaket strider mot Grunnloven.");
    return g;
  }
  function opphevetGrunner(s) {
    return s.opphevetEllerUtløpt ? ["Stortinget har opphevet tiltaket, eller et nytt storting har trådt sammen uten å fornye det."] : [];
  }

  var TRINN = {
    grunnlov: { navn: "Grunnloven og § 93", paragraf: "§§ 93, 121", utfall: "ugyldigGrunnlov",
      grunner: function (s) { return grunnlovGrunner(s, true); } },
    bare93: { navn: "Ufravikelig vern i § 93", paragraf: "§ 93", utfall: "ugyldigGrunnlov",
      grunner: function (s) { return grunnlovGrunner(s, false); } },
    opphevet: { navn: "Fortsatt i kraft", paragraf: "§ 17, beredskapsloven § 3", utfall: "opphevetEllerUtløpt", grunner: opphevetGrunner },
    form: { navn: "Statsrådsbehandling og opplysning", paragraf: "§§ 27, 28, 30, 82", utfall: "ugyldigForm", grunner: formGrunner },
    kompetanse17: { navn: "Saklig ramme og lov", paragraf: "§§ 17, 113", utfall: "ugyldigKompetanse",
      grunner: function (s) {
        var g = [];
        if (!s.innenfor17Område) g.push("Anordningen ligger utenfor § 17s område (handel, toll, næringsveier og offentlig regulering).");
        if (s.striderMotLov) g.push("Anordningen strider mot gjeldende lov; § 17 gir ingen adgang til å fravike lov.");
        if (!s.harLovhjemmel113) g.push("Inngrepet overfor borgerne mangler grunnlag i lov (§ 113).");
        return g;
      } },
    kompetanse3: { navn: "Vilkårene i beredskapsloven § 3", paragraf: "beredskapsloven §§ 1, 3", utfall: "ugyldigKompetanse",
      grunner: function (s) {
        var g = [];
        if (!erKrigEllerAvskåret(s.nivå)) g.push("Det er verken krig, krigsfare eller avskåret Storting, så fullmakten i § 3 kan ikke brukes.");
        if (!s.meddeltStortinget) g.push("Forskriften er ikke meddelt Stortinget (beredskapsloven § 3 andre ledd).");
        return g;
      } },
    kommando: { navn: "Kommando over forsvarsmakten", paragraf: "§ 25 andre ledd", utfall: "ugyldigKompetanse",
      grunner: function (s) { return s.ulovligKommandooverføring ? ["Kommandomyndighet overlates til fremmed makt utenfor en alliert, begrenset fellesoperasjon."] : []; } },
    militær: { navn: "Militær makt mot innbyggere", paragraf: "§ 25 sjette ledd, § 113", utfall: "ugyldigKompetanse",
      grunner: function (s) { return s.militærMotInnbyggere && !s.harLovhjemmel113 ? ["Militær makt brukes mot rikets innbyggere uten hjemmel i lov."] : []; } },
    samtykke: { navn: "Stortingets samtykke", paragraf: "§§ 25, 26, 75", utfall: "ugyldigKompetanse",
      grunner: function (s) { return s.kreverStortingssamtykke && !s.stortingSamtykke ? ["Saken krever Stortingets samtykke, og samtykke er ikke gitt."] : []; } },
    nødTid: { navn: "Nødrett bare når Stortinget er avskåret", paragraf: "ulovfestet nødrett", utfall: "ugyldigKompetanse",
      grunner: function (s) {
        var g = [];
        if (s.nivå !== "stortingAvskåret") g.push("Nødrett krever at Stortinget er avskåret fra å tre sammen i tide.");
        if (s.stortingSamlet) g.push("Stortinget er samlet og kan treffe ordinære vedtak selv.");
        return g;
      } },
    nødForm: { navn: "Statsråd og protokoll", paragraf: "§§ 27, 30", utfall: "ugyldigForm",
      grunner: function (s) {
        var g = [];
        if (!s.statsrådBeslutningsdyktig) g.push("Statsrådet er ikke beslutningsdyktig (§ 27).");
        if (!s.protokollOgProtestOk) g.push("Protokoll eller protestplikt er ikke oppfylt (§ 30).");
        return g;
      } },
    nødVilkår: { navn: "Nødrettens strenge vilkår og kontroll", paragraf: "ulovfestet nødrett, § 75", utfall: "ugyldigKompetanse",
      grunner: function (s) {
        var g = [];
        if (!s.nødrettVilkårOppfylt) g.push("Nødrettsvilkårene er ikke oppfylt (eksistensiell fare, ordinære midler utilstrekkelige, strengt nødvendig, forholdsmessig og midlertidig).");
        if (!s.meddeltStortinget) g.push("Tiltaket er ikke meddelt Stortinget for etterfølgende kontroll.");
        return g;
      } }
  };

  /** Rekkefølgen av sperretrinn for hver tiltakstype, slik if-kjedene i Krise.lean står. */
  var KRISE_TRINN = {
    provisoriskAnordning: ["grunnlov", "opphevet", "form", "kompetanse17"],
    beredskapsforskrift: ["grunnlov", "opphevet", "form", "kompetanse3"],
    forsvarskommando: ["grunnlov", "form", "kommando", "militær", "samtykke"],
    traktat: ["grunnlov", "form", "samtykke"],
    konstitusjonellNødrett: ["bare93", "opphevet", "nødTid", "nødForm", "nødVilkår"]
  };

  /** Lean-funksjonen som vurderer hver tiltakstype. */
  var KRISE_FUNKSJON = {
    provisoriskAnordning: "vurderProvisorisk17",
    beredskapsforskrift: "vurderBeredskap3",
    forsvarskommando: "vurderForsvar25",
    traktat: "vurderTraktat26",
    konstitusjonellNødrett: "vurderNødrett"
  };

  /** Går gjennom trinnene til det første som sperrer. Hvert trinn får status
      "ok", "sperret" eller "ikkePrøvd" (etter at et tidligere trinn har sperret). */
  function forklarKriseSak(s) {
    sjekkKriseSak(s);
    var utfall = null, trinn = KRISE_TRINN[s.tiltak].map(function (id) {
      var t = TRINN[id];
      if (utfall) return { id: id, navn: t.navn, paragraf: t.paragraf, status: "ikkePrøvd", grunner: [], utfall: t.utfall };
      var g = t.grunner(s);
      if (g.length) utfall = t.utfall;
      return { id: id, navn: t.navn, paragraf: t.paragraf, status: g.length ? "sperret" : "ok", grunner: g, utfall: t.utfall };
    });
    if (!utfall) utfall = s.tiltak === "konstitusjonellNødrett" ? "gyldigKunSomNødrett" : "gyldig";
    return { utfall: utfall, funksjon: KRISE_FUNKSJON[s.tiltak], trinn: trinn };
  }

  /** Feltene som faktisk leses av vurderingsfunksjonen for et tiltak (avlest fra Krise.lean). */
  var RELEVANTE_FELT = {
    provisoriskAnordning: ["berørerUfravikelig93", "striderMotGrunnlov", "opphevetEllerUtløpt",
      "statsrådBeslutningsdyktig", "foredrattIStatsråd", "protokollOgProtestOk", "opplystStortinget82",
      "innenfor17Område", "striderMotLov", "harLovhjemmel113"],
    beredskapsforskrift: ["nivå", "berørerUfravikelig93", "striderMotGrunnlov", "opphevetEllerUtløpt",
      "statsrådBeslutningsdyktig", "foredrattIStatsråd", "protokollOgProtestOk", "opplystStortinget82",
      "meddeltStortinget"],
    forsvarskommando: ["berørerUfravikelig93", "striderMotGrunnlov",
      "statsrådBeslutningsdyktig", "foredrattIStatsråd", "protokollOgProtestOk", "opplystStortinget82",
      "ulovligKommandooverføring", "militærMotInnbyggere", "harLovhjemmel113",
      "kreverStortingssamtykke", "stortingSamtykke"],
    traktat: ["berørerUfravikelig93", "striderMotGrunnlov",
      "statsrådBeslutningsdyktig", "foredrattIStatsråd", "protokollOgProtestOk", "opplystStortinget82",
      "kreverStortingssamtykke", "stortingSamtykke"],
    konstitusjonellNødrett: ["nivå", "berørerUfravikelig93", "opphevetEllerUtløpt", "stortingSamlet",
      "statsrådBeslutningsdyktig", "protokollOgProtestOk", "nødrettVilkårOppfylt", "meddeltStortinget"]
  };
  function relevanteFelt(tiltak) { return RELEVANTE_FELT[sjekkTiltak(tiltak)].slice(); }

  /** Trådformat: 19 kommaseparerte felt i rekkefølgen til lesKriseSak. */
  function kodeKriseSak(s) {
    sjekkKriseSak(s);
    return [s.nivå, s.tiltak].concat(KRISE_BOOL_FELT.map(function (f) { return b01(s[f]); })).join(",");
  }

  /* ---------- Kuraterte krisesaker ---------- */

  var sakProvisoriskGyldig = {
    nivå: "ekstraordinærFredstid",
    tiltak: "provisoriskAnordning",
    stortingSamlet: false,
    statsrådBeslutningsdyktig: true,
    foredrattIStatsråd: true,
    protokollOgProtestOk: true,
    opplystStortinget82: true,
    innenfor17Område: true,
    striderMotLov: false,
    striderMotGrunnlov: false,
    berørerUfravikelig93: false,
    harLovhjemmel113: true,
    stortingSamtykke: false,
    meddeltStortinget: true,
    opphevetEllerUtløpt: false,
    militærMotInnbyggere: false,
    ulovligKommandooverføring: false,
    kreverStortingssamtykke: false,
    nødrettVilkårOppfylt: false
  };
  var sakBeredskapLovfravik = med(sakProvisoriskGyldig, {
    nivå: "krigEllerKrigsfare", tiltak: "beredskapsforskrift", striderMotLov: true });
  var sakMilitærUtenLov = med(sakProvisoriskGyldig, {
    nivå: "ekstraordinærFredstid", tiltak: "forsvarskommando", stortingSamlet: true,
    militærMotInnbyggere: true, harLovhjemmel113: false });
  var sakTraktatUtenSamtykke = med(sakProvisoriskGyldig, {
    nivå: "normal", tiltak: "traktat", stortingSamlet: true,
    kreverStortingssamtykke: true, stortingSamtykke: false });
  var sakNødrettAvskåret = med(sakProvisoriskGyldig, {
    nivå: "stortingAvskåret", tiltak: "konstitusjonellNødrett", stortingSamlet: false,
    striderMotLov: true, striderMotGrunnlov: true, nødrettVilkårOppfylt: true });

  /** De fem sakene fra Krise.lean § 5 (eksempler_verifisert) og to grensetilfeller
      som tester/Krise.lean og teoremene dekker. «forventet» er Lean-utfallet. */
  var KRISE_EKSEMPLER = [
    {
      id: "provisoriskGyldig", leanNavn: "sakProvisoriskGyldig",
      navn: "Provisorisk anordning mellom stortingene (§ 17)",
      beskrivelse: "Alvorlig fredstidskrise mens Stortinget ikke er samlet. Kongen i statsråd gir en provisorisk anordning om næringsveier, innenfor lov, med lovhjemmel og ordinær statsrådsbehandling.",
      teorem: "eksempler_verifisert", forventet: "gyldig", sak: sakProvisoriskGyldig
    },
    {
      id: "beredskapLovfravik", leanNavn: "sakBeredskapLovfravik",
      navn: "Beredskapsforskrift fraviker lov under krigsfare",
      beskrivelse: "Krigsfare. En forskrift etter beredskapsloven § 3 fraviker vanlig lov, men ikke Grunnloven, og er meddelt Stortinget straks. Det er nettopp dette § 3 tillater.",
      teorem: "beredskap_kan_fravike_lov_ikke_grunnlov", forventet: "gyldig", sak: sakBeredskapLovfravik
    },
    {
      id: "militærUtenLov", leanNavn: "sakMilitærUtenLov",
      navn: "Militær makt mot innbyggere uten lov (§ 25)",
      beskrivelse: "Forsvaret settes inn mot rikets egne innbyggere uten at noen lov gir hjemmel. § 25 sjette ledd og § 113 stiller et absolutt lovkrav.",
      teorem: "militær_mot_innbyggere_krever_lov", forventet: "ugyldigKompetanse", sak: sakMilitærUtenLov
    },
    {
      id: "traktatUtenSamtykke", leanNavn: "sakTraktatUtenSamtykke",
      navn: "Viktig traktat uten Stortingets samtykke (§ 26)",
      beskrivelse: "Regjeringen inngår en traktat av særlig stor viktighet uten å innhente Stortingets samtykke. Etter § 26 andre ledd binder den ikke.",
      teorem: "traktat26_krever_samtykke", forventet: "ugyldigKompetanse", sak: sakTraktatUtenSamtykke
    },
    {
      id: "nødrettAvskåret", leanNavn: "sakNødrettAvskåret",
      navn: "Nødrett når Stortinget er avskåret",
      beskrivelse: "Stortinget er avskåret under krig. Regjeringen fraviker både lov og Grunnloven fordi alle nødrettsvilkårene er oppfylt og tiltaket meddeles. Utfallet er aldri mer enn «gyldig bare som nødrett».",
      teorem: "nødrett_krever_alle_skranker", forventet: "gyldigKunSomNødrett", sak: sakNødrettAvskåret
    },
    {
      id: "provisoriskStriderMotLov", leanNavn: null,
      navn: "Grensetilfelle: § 17-anordning i strid med lov",
      beskrivelse: "Samme anordning som i det første eksempelet, men den strider mot en gjeldende lov. § 17 gir aldri adgang til å fravike lov; det krever beredskapsloven § 3 og krig eller krigsfare.",
      teorem: "provisorisk_kan_ikke_fravike_lov", forventet: "ugyldigKompetanse",
      sak: med(sakProvisoriskGyldig, { striderMotLov: true })
    },
    {
      id: "nødrettOver93", leanNavn: null,
      navn: "Grensetilfelle: nødrett som berører § 93",
      beskrivelse: "Samme nødrettssak, men tiltaket berører forbudet mot tortur og umenneskelig behandling. Ingen nødsituasjon gjør det lovlig.",
      teorem: "nødrett_aldri_over_93", forventet: "ugyldigGrunnlov",
      sak: med(sakNødrettAvskåret, { berørerUfravikelig93: true })
    }
  ];

  /* =====================================================================
     Del 2: Parlamentarisme.lean
     ===================================================================== */

  /** BudsjettStatus. fremlagt bærer opplyst82. */
  var Budsjett = {
    ikkeFremmet: function () { return { type: "ikkeFremmet" }; },
    fremlagt: function (o) { return { type: "fremlagt", opplyst82: bool(o, "opplyst82") }; },
    forkastet: function () { return { type: "forkastet" }; },
    midlertidigFullmakt: function () { return { type: "midlertidigFullmakt" }; },
    vedtatt: function () { return { type: "vedtatt" }; }
  };
  var BUDSJETT_TYPER = ["ikkeFremmet", "fremlagt", "forkastet", "midlertidigFullmakt", "vedtatt"];

  /** KriseTiltakStatus. */
  var KRISETILTAK_STATUS = ["ingen", "provisorisk17Aktiv", "beredskap3Aktiv", "opphevetAvStortinget"];

  /** ParlKlasse i prioritert rekkefølge. */
  var PARL_KLASSER = ["livlig", "mindretallsstyre", "budsjettlås", "regjeringskrise", "opplysningsbrudd82", "kriseBeredskap"];

  /** Lean-likhet (==) på BudsjettStatus. */
  function budsjettLik(a, b) {
    return a.type === b.type && (a.type !== "fremlagt" || a.opplyst82 === b.opplyst82);
  }
  function erBudsjett(s, type, opplyst82) {
    return s.budsjett.type === type && (type !== "fremlagt" || s.budsjett.opplyst82 === opplyst82);
  }

  var PARL_NAT_FELT = ["år", "skattevedtakÅr", "regjeringsMandater", "opposisjonAMandater", "opposisjonBMandater"];
  var PARL_BOOL_FELT_1 = ["stortingSamlet", "mistillit", "kabinettspørsmålStilt", "kabinettspørsmålTapt", "avskjedSøkt", "fratrådt"];
  /** Alle 16 feltene i ParlTilstand i trådrekkefølge (lesParlTilstand). */
  var PARL_FELT = PARL_NAT_FELT.concat(PARL_BOOL_FELT_1, ["budsjett", "utbetaltIÅr", "opplysningsbrudd82", "kriseNivå", "kriseTiltak"]);

  function sjekkParlTilstand(s) {
    if (!s || typeof s !== "object") throw new TypeError("ParlTilstand må være et objekt");
    PARL_NAT_FELT.forEach(function (f) { nat(s[f], f); });
    PARL_BOOL_FELT_1.forEach(function (f) { bool(s[f], f); });
    if (!s.budsjett || BUDSJETT_TYPER.indexOf(s.budsjett.type) < 0) throw new TypeError("ugyldig budsjett");
    if (s.budsjett.type === "fremlagt") bool(s.budsjett.opplyst82, "budsjett.opplyst82");
    bool(s.utbetaltIÅr, "utbetaltIÅr");
    bool(s.opplysningsbrudd82, "opplysningsbrudd82");
    sjekkNivå(s.kriseNivå);
    if (KRISETILTAK_STATUS.indexOf(s.kriseTiltak) < 0) throw new TypeError("ugyldig kriseTiltak: " + s.kriseTiltak);
    return s;
  }

  /** Storting.innenSkattefrist: vedtaksår ≤ år ≤ vedtaksår + 1 (§ 75 a). */
  function innenSkattefrist(vedtaksår, år) {
    nat(vedtaksår, "vedtaksår"); nat(år, "år");
    return vedtaksår <= år && år <= vedtaksår + 1;
  }

  /** harFlertall: 85 ≤ stemmer ≤ 169 (§§ 57 og 73). */
  function harFlertall(stemmer) {
    nat(stemmer, "stemmer");
    return 85 <= stemmer && stemmer <= 169;
  }
  function erMindretallsregjering(s) { return sjekkParlTilstand(s).regjeringsMandater < 85; }
  function måSøkeAvskjed(s) { sjekkParlTilstand(s); return s.mistillit || s.kabinettspørsmålTapt; }
  function kanStyre(s) { return !sjekkParlTilstand(s).fratrådt && !måSøkeAvskjed(s); }
  function harBevilgning(s) {
    sjekkParlTilstand(s);
    return s.budsjett.type === "vedtatt" || s.budsjett.type === "midlertidigFullmakt";
  }
  function gyldigSkatt(s) { sjekkParlTilstand(s); return innenSkattefrist(s.skattevedtakÅr, s.år); }

  /* ---------- Handlinger ---------- */

  /** Parametrene til hver ParlHandling i rekkefølgen til lesParlHandling. */
  var PARL_PARAMETRE = {
    fremBudsjett: [["opplyst82", "bool"]],
    rettOpplysninger82: [],
    vedtaBudsjett: [["støtteMandater", "nat"]],
    forkastBudsjett: [],
    vedtaMidlertidigBevilgning: [["støtteMandater", "nat"]],
    vedtaSkatter: [["støtteMandater", "nat"]],
    stillKabinettspørsmål: [],
    vedtaMistillit: [["stemmerFor", "nat"]],
    søkAvskjed: [],
    innvilgAvskjed: [],
    utnevnNyRegjering: [["mandater", "nat"]],
    utbetalOrdinæreUtgifter: [],
    innkrevSkatter: [],
    utstedProvisorisk17: [["striderMotLov", "bool"]],
    utstedBeredskapsforskrift: [["striderMotGrunnlov", "bool"]],
    opphevKriseTiltak: [],
    samleStortinget: [],
    gåTilNesteÅr: []
  };
  var PARL_HANDLINGER = Object.keys(PARL_PARAMETRE);

  /** Hvem som handler, for visning. */
  var PARL_AKTØR = {
    fremBudsjett: "regjeringen", rettOpplysninger82: "regjeringen", vedtaBudsjett: "stortinget",
    forkastBudsjett: "stortinget", vedtaMidlertidigBevilgning: "stortinget", vedtaSkatter: "stortinget",
    stillKabinettspørsmål: "regjeringen", vedtaMistillit: "stortinget", søkAvskjed: "regjeringen",
    innvilgAvskjed: "kongen", utnevnNyRegjering: "kongen", utbetalOrdinæreUtgifter: "regjeringen",
    innkrevSkatter: "regjeringen", utstedProvisorisk17: "kongenIStatsråd",
    utstedBeredskapsforskrift: "kongenIStatsråd", opphevKriseTiltak: "stortinget",
    samleStortinget: "stortinget", gåTilNesteÅr: "klokken"
  };

  /** Lager en handling: parlHandling("vedtaBudsjett", 115). */
  function parlHandling(type) {
    var p = PARL_PARAMETRE[type];
    if (!p) throw new TypeError("ukjent ParlHandling: " + type);
    var h = { type: type }, args = Array.prototype.slice.call(arguments, 1);
    if (args.length !== p.length) throw new TypeError(type + " tar " + p.length + " parametre");
    p.forEach(function (par, i) { h[par[0]] = par[1] === "bool" ? bool(args[i], par[0]) : nat(args[i], par[0]); });
    return h;
  }
  function sjekkParlHandling(h) {
    var p = h && PARL_PARAMETRE[h.type];
    if (!p) throw new TypeError("ukjent ParlHandling: " + (h && h.type));
    p.forEach(function (par) { if (par[1] === "bool") bool(h[par[0]], par[0]); else nat(h[par[0]], par[0]); });
    return h;
  }

  /** utførParlSteg: overgangsfunksjonen. Returnerer ny tilstand eller null. */
  function utførParlSteg(s, h) {
    sjekkParlTilstand(s);
    sjekkParlHandling(h);
    switch (h.type) {
      case "fremBudsjett":
        if (s.stortingSamlet && kanStyre(s) &&
            (erBudsjett(s, "ikkeFremmet") || erBudsjett(s, "forkastet"))) {
          return med(s, { budsjett: Budsjett.fremlagt(h.opplyst82), opplysningsbrudd82: !h.opplyst82, kabinettspørsmålStilt: false });
        }
        return null;

      case "rettOpplysninger82":
        if (s.stortingSamlet && !s.fratrådt && s.opplysningsbrudd82) {
          var nytt = erBudsjett(s, "fremlagt", false) ? Budsjett.fremlagt(true) : kopi(s.budsjett);
          return med(s, { budsjett: nytt, opplysningsbrudd82: false });
        }
        return null;

      case "vedtaBudsjett":
        if (s.stortingSamlet && harFlertall(h.støtteMandater) && !s.opplysningsbrudd82 &&
            (erBudsjett(s, "fremlagt", true) || erBudsjett(s, "forkastet") || erBudsjett(s, "midlertidigFullmakt"))) {
          return med(s, { budsjett: Budsjett.vedtatt(), kabinettspørsmålStilt: false });
        }
        return null;

      case "forkastBudsjett":
        if (s.budsjett.type === "fremlagt") {
          if (s.stortingSamlet) {
            return med(s, {
              budsjett: Budsjett.forkastet(),
              kabinettspørsmålTapt: s.kabinettspørsmålTapt || s.kabinettspørsmålStilt,
              kabinettspørsmålStilt: false });
          }
          return null;
        }
        return null;

      case "vedtaMidlertidigBevilgning":
        if (s.stortingSamlet && harFlertall(h.støtteMandater) &&
            (erBudsjett(s, "ikkeFremmet") || erBudsjett(s, "forkastet") || erBudsjett(s, "fremlagt", true))) {
          return med(s, { budsjett: Budsjett.midlertidigFullmakt() });
        }
        return null;

      case "vedtaSkatter":
        if (s.stortingSamlet && harFlertall(h.støtteMandater)) return med(s, { skattevedtakÅr: s.år });
        return null;

      case "stillKabinettspørsmål":
        if (s.stortingSamlet && kanStyre(s) && !s.kabinettspørsmålStilt &&
            (erBudsjett(s, "fremlagt", true) || erBudsjett(s, "fremlagt", false))) {
          return med(s, { kabinettspørsmålStilt: true });
        }
        return null;

      case "vedtaMistillit":
        if (s.stortingSamlet && !s.fratrådt && !s.mistillit && harFlertall(h.stemmerFor)) {
          return med(s, { mistillit: true, avskjedSøkt: false });
        }
        return null;

      case "søkAvskjed":
        if (måSøkeAvskjed(s) && !s.avskjedSøkt && !s.fratrådt) return med(s, { avskjedSøkt: true });
        return null;

      case "innvilgAvskjed":
        if (måSøkeAvskjed(s) && s.avskjedSøkt && !s.fratrådt) return med(s, { fratrådt: true });
        return null;

      case "utnevnNyRegjering":
        if (s.fratrådt && h.mandater <= 169) {
          var rest = minusNat(169, h.mandater);
          var oppA = Math.floor(rest / 2);
          var oppB = minusNat(rest, oppA);
          return med(s, {
            regjeringsMandater: h.mandater,
            opposisjonAMandater: oppA,
            opposisjonBMandater: oppB,
            mistillit: false,
            kabinettspørsmålStilt: false,
            kabinettspørsmålTapt: false,
            avskjedSøkt: false,
            fratrådt: false,
            opplysningsbrudd82: false });
        }
        return null;

      case "utbetalOrdinæreUtgifter":
        if (!s.fratrådt && harBevilgning(s)) return med(s, { utbetaltIÅr: true });
        return null;

      case "innkrevSkatter":
        if (!s.fratrådt && gyldigSkatt(s)) return kopi(s);
        return null;

      case "utstedProvisorisk17":
        if (!s.stortingSamlet && !s.fratrådt && !h.striderMotLov) return med(s, { kriseTiltak: "provisorisk17Aktiv" });
        return null;

      case "utstedBeredskapsforskrift":
        if (!s.fratrådt && erKrigEllerAvskåret(s.kriseNivå) && !h.striderMotGrunnlov) return med(s, { kriseTiltak: "beredskap3Aktiv" });
        return null;

      case "opphevKriseTiltak":
        if (s.stortingSamlet && (s.kriseTiltak === "provisorisk17Aktiv" || s.kriseTiltak === "beredskap3Aktiv")) {
          return med(s, { kriseTiltak: "opphevetAvStortinget" });
        }
        return null;

      case "samleStortinget":
        if (!s.stortingSamlet) {
          var nyttTiltak = s.kriseTiltak === "provisorisk17Aktiv" ? "opphevetAvStortinget" : s.kriseTiltak;
          return med(s, { stortingSamlet: true, kriseTiltak: nyttTiltak });
        }
        return null;

      default: /* gåTilNesteÅr */
        return med(s, {
          år: s.år + 1,
          budsjett: Budsjett.ikkeFremmet(),
          utbetaltIÅr: false,
          kabinettspørsmålStilt: false,
          opplysningsbrudd82: false });
    }
  }

  function kanUtføreParl(s, h) { return utførParlSteg(s, h) !== null; }

  /** utførParlSti: utfører handlingene i rekkefølge; null ved første ulovlige steg. */
  function utførParlSti(s, hs) {
    var nå = s;
    for (var i = 0; i < hs.length; i++) {
      nå = utførParlSteg(nå, hs[i]);
      if (nå === null) return null;
    }
    return nå === s ? kopi(s) : nå;
  }

  /** klassifiserParl: prioritert klassifisering. */
  function klassifiserParl(s) {
    sjekkParlTilstand(s);
    if (s.kriseTiltak === "provisorisk17Aktiv" || s.kriseTiltak === "beredskap3Aktiv" ||
        erKrigEllerAvskåret(s.kriseNivå)) return "kriseBeredskap";
    if (s.fratrådt || måSøkeAvskjed(s)) return "regjeringskrise";
    if (s.opplysningsbrudd82) return "opplysningsbrudd82";
    if (erBudsjett(s, "forkastet") || !gyldigSkatt(s)) return "budsjettlås";
    if (erMindretallsregjering(s)) return "mindretallsstyre";
    return "livlig";
  }

  /* ---------- Sperregrunner ----------
     Lister hvert vilkår i utførParlSteg som ikke er oppfylt, med hjemmel.
     Tom liste nøyaktig når handlingen er lovlig. */

  var BUDSJETT_TEKST = {
    ikkeFremmet: "ikke fremmet", forkastet: "forkastet",
    midlertidigFullmakt: "dekket av midlertidig bevilgningsfullmakt", vedtatt: "vedtatt"
  };
  function budsjettTekst(b) {
    if (b.type === "fremlagt") return b.opplyst82 ? "fremlagt med fullstendige opplysninger" : "fremlagt med tilbakeholdte opplysninger";
    return BUDSJETT_TEKST[b.type];
  }

  function sperregrunnerParl(s, h) {
    if (utførParlSteg(s, h) !== null) return [];
    var g = [];
    var ikkeSamlet = "Stortinget er ikke samlet.";
    var fratrådt = "Regjeringen har fratrådt (§ 15).";
    function styre() {
      if (s.fratrådt) g.push(fratrådt);
      else if (måSøkeAvskjed(s)) g.push("Regjeringen har plikt til å søke avskjed etter " + (s.mistillit ? "mistillit" : "tapt kabinettspørsmål") + " og kan ikke drive ny politikk (§ 15).");
    }
    function flertall(n, hva) {
      if (!harFlertall(n)) g.push(n + " stemmer er ikke flertall. " + hva + " krever minst 85 av 169 (§§ 57, 73).");
    }
    var status = " Budsjettet er nå " + budsjettTekst(s.budsjett) + ".";
    switch (h.type) {
      case "fremBudsjett":
        if (!s.stortingSamlet) g.push(ikkeSamlet);
        styre();
        if (!(erBudsjett(s, "ikkeFremmet") || erBudsjett(s, "forkastet"))) g.push("Nytt budsjett kan bare fremmes når intet er fremmet eller det forrige er forkastet (§ 75 d)." + status);
        break;
      case "rettOpplysninger82":
        if (!s.stortingSamlet) g.push(ikkeSamlet);
        if (s.fratrådt) g.push(fratrådt);
        if (!s.opplysningsbrudd82) g.push("Det foreligger ikke noe urettet brudd på opplysningsplikten (§ 82).");
        break;
      case "vedtaBudsjett":
        if (!s.stortingSamlet) g.push(ikkeSamlet);
        flertall(h.støtteMandater, "Budsjettvedtak");
        if (s.opplysningsbrudd82) g.push("Nødvendige opplysninger er holdt tilbake. Stortinget kan ikke vedta før de er rettet (§ 82).");
        if (!(erBudsjett(s, "fremlagt", true) || erBudsjett(s, "forkastet") || erBudsjett(s, "midlertidigFullmakt"))) g.push("Det finnes ikke noe fullstendig fremlagt, forkastet eller midlertidig budsjett å vedta (§ 75 d)." + status);
        break;
      case "forkastBudsjett":
        if (s.budsjett.type !== "fremlagt") g.push("Bare et fremlagt budsjett kan forkastes." + status);
        if (!s.stortingSamlet) g.push(ikkeSamlet);
        break;
      case "vedtaMidlertidigBevilgning":
        if (!s.stortingSamlet) g.push(ikkeSamlet);
        flertall(h.støtteMandater, "Bevilgningsvedtak");
        if (!(erBudsjett(s, "ikkeFremmet") || erBudsjett(s, "forkastet") || erBudsjett(s, "fremlagt", true))) g.push("Midlertidig fullmakt brukes bare når budsjettet mangler, er forkastet eller er fullstendig fremlagt (§ 75 d)." + status);
        break;
      case "vedtaSkatter":
        if (!s.stortingSamlet) g.push(ikkeSamlet);
        flertall(h.støtteMandater, "Skattevedtak");
        break;
      case "stillKabinettspørsmål":
        if (!s.stortingSamlet) g.push(ikkeSamlet);
        styre();
        if (s.kabinettspørsmålStilt) g.push("Kabinettspørsmål er allerede stilt.");
        if (s.budsjett.type !== "fremlagt") g.push("Kabinettspørsmål stilles på et fremlagt budsjett." + status);
        break;
      case "vedtaMistillit":
        if (!s.stortingSamlet) g.push(ikkeSamlet);
        if (s.fratrådt) g.push(fratrådt);
        if (s.mistillit) g.push("Mistillit er allerede vedtatt.");
        flertall(h.stemmerFor, "Mistillit");
        break;
      case "søkAvskjed":
        if (!måSøkeAvskjed(s)) g.push("Verken mistillit eller tapt kabinettspørsmål foreligger, så regjeringen har ingen avgangsplikt (§ 15).");
        if (s.avskjedSøkt) g.push("Avskjed er allerede søkt.");
        if (s.fratrådt) g.push(fratrådt);
        break;
      case "innvilgAvskjed":
        if (!måSøkeAvskjed(s)) g.push("Regjeringen har ingen avgangsplikt (§ 15).");
        if (!s.avskjedSøkt) g.push("Regjeringen har ikke søkt avskjed ennå.");
        if (s.fratrådt) g.push(fratrådt);
        break;
      case "utnevnNyRegjering":
        if (!s.fratrådt) g.push("Den sittende regjeringen har ikke fratrådt. Ny regjering utnevnes først etter innvilget avskjed (§§ 12, 15).");
        if (h.mandater > 169) g.push("Stortinget har bare 169 representanter (§ 57).");
        break;
      case "utbetalOrdinæreUtgifter":
        if (s.fratrådt) g.push(fratrådt);
        if (!harBevilgning(s)) g.push("Det finnes verken vedtatt budsjett eller midlertidig bevilgningsfullmakt (§ 75 d)." + status);
        break;
      case "innkrevSkatter":
        if (s.fratrådt) g.push(fratrådt);
        if (!gyldigSkatt(s)) g.push(s.skattevedtakÅr > s.år
          ? "Skattevedtaket gjelder et senere år enn " + s.år + " (§ 75 a)."
          : "Skattevedtaket fra " + s.skattevedtakÅr + " gjelder bare ut " + (s.skattevedtakÅr + 1) + ". I " + s.år + " er det utløpt (§ 75 a).");
        break;
      case "utstedProvisorisk17":
        if (s.stortingSamlet) g.push("Stortinget er samlet. Provisoriske anordninger kan bare gis mens det ikke er samlet (§ 17).");
        if (s.fratrådt) g.push(fratrådt);
        if (h.striderMotLov) g.push("En provisorisk anordning kan aldri stride mot gjeldende lov (§ 17).");
        break;
      case "utstedBeredskapsforskrift":
        if (s.fratrådt) g.push(fratrådt);
        if (!erKrigEllerAvskåret(s.kriseNivå)) g.push("Det er verken krig, krigsfare eller avskåret Storting (beredskapsloven § 3).");
        if (h.striderMotGrunnlov) g.push("En beredskapsforskrift kan aldri fravike Grunnloven.");
        break;
      case "opphevKriseTiltak":
        if (!s.stortingSamlet) g.push(ikkeSamlet);
        if (!(s.kriseTiltak === "provisorisk17Aktiv" || s.kriseTiltak === "beredskap3Aktiv")) g.push("Det finnes ikke noe aktivt krisetiltak å oppheve.");
        break;
      case "samleStortinget":
        if (s.stortingSamlet) g.push("Stortinget er allerede samlet (§ 68).");
        break;
    }
    if (!g.length) g.push("Handlingen er ikke lovlig i denne tilstanden.");
    return g;
  }

  /* ---------- Trådformat (tester/Krise.lean) ---------- */

  function kodeBudsjett(b) { return b.type === "fremlagt" ? "fremlagt:" + b01(b.opplyst82) : b.type; }

  /** 16 kommaseparerte felt i rekkefølgen til lesParlTilstand. */
  function kodeParlTilstand(s) {
    sjekkParlTilstand(s);
    return PARL_NAT_FELT.map(function (f) { return String(s[f]); })
      .concat(PARL_BOOL_FELT_1.map(function (f) { return b01(s[f]); }))
      .concat([kodeBudsjett(s.budsjett), b01(s.utbetaltIÅr), b01(s.opplysningsbrudd82), s.kriseNivå, s.kriseTiltak])
      .join(",");
  }

  /** Formatet til lesParlHandling, f.eks. «vedtaBudsjett:115» eller «søkAvskjed». */
  function kodeParlHandling(h) {
    sjekkParlHandling(h);
    return [h.type].concat(PARL_PARAMETRE[h.type].map(function (p) {
      return p[1] === "bool" ? b01(h[p[0]]) : String(h[p[0]]);
    })).join(":");
  }

  /* ---------- Kuraterte scenarioer ---------- */

  var tilstandBudsjettlås = {
    år: 2026,
    skattevedtakÅr: 2025,
    regjeringsMandater: 60,
    opposisjonAMandater: 55,
    opposisjonBMandater: 54,
    stortingSamlet: true,
    mistillit: false,
    kabinettspørsmålStilt: false,
    kabinettspørsmålTapt: false,
    avskjedSøkt: false,
    fratrådt: false,
    budsjett: Budsjett.forkastet(),
    utbetaltIÅr: false,
    opplysningsbrudd82: false,
    kriseNivå: "normal",
    kriseTiltak: "ingen"
  };
  var tilstandKabinettspørsmål = med(tilstandBudsjettlås, { budsjett: Budsjett.fremlagt(true) });
  var tilstandOpplysningsbrudd82 = med(tilstandBudsjettlås, {
    regjeringsMandater: 88, opposisjonAMandater: 41, opposisjonBMandater: 40,
    budsjett: Budsjett.fremlagt(false), opplysningsbrudd82: true });
  var tilstandSkatteutløp = med(tilstandBudsjettlås, { skattevedtakÅr: 2024, budsjett: Budsjett.vedtatt() });
  var tilstandKriseBeredskap = med(tilstandBudsjettlås, {
    stortingSamlet: false, budsjett: Budsjett.vedtatt(), kriseNivå: "krigEllerKrigsfare" });

  var H = parlHandling;

  /** De fem utgangspunktene i Parlamentarisme.lean § 3. «løsninger» er stiene
      fra teoremene i § 4 (teorem: null betyr at stien bare er regnet ut av modellen). */
  var PARL_SCENARIOER = [
    {
      id: "budsjettlås", leanNavn: "tilstandBudsjettlås",
      navn: "Budsjettlås i mindretall (§§ 15, 75 d)",
      paragrafer: "§§ 15, 73, 75 d",
      beskrivelse: "En mindretallsregjering med 60 av 169 mandater har fått budsjettet forkastet av en splittet opposisjon (55 + 54) som ikke vil felle den. Ordinære utbetalinger er sperret, men sperren er løsbar på tre beviste måter.",
      forventet: "budsjettlås",
      tilstand: tilstandBudsjettlås,
      løsninger: [
        { navn: "Budsjettforlik", teorem: "budsjettlås_er_løsbar_ved_forlik",
          sti: [H("vedtaBudsjett", 115), H("utbetalOrdinæreUtgifter")] },
        { navn: "Midlertidig bevilgning", teorem: "budsjettlås_er_løsbar_ved_midlertidig",
          sti: [H("vedtaMidlertidigBevilgning", 115), H("utbetalOrdinæreUtgifter")] },
        { navn: "Regjeringsskifte", teorem: "budsjettlås_er_løsbar_ved_regjeringsskifte",
          sti: [H("vedtaMistillit", 109), H("søkAvskjed"), H("innvilgAvskjed"), H("utnevnNyRegjering", 92),
            H("fremBudsjett", true), H("vedtaBudsjett", 92), H("utbetalOrdinæreUtgifter")] }
      ]
    },
    {
      id: "kabinettspørsmål", leanNavn: "tilstandKabinettspørsmål",
      navn: "Kabinettspørsmål på budsjettet (§ 15)",
      paragrafer: "§§ 15, 75 d",
      beskrivelse: "Samme mindretallsregjering har lagt frem et fullstendig budsjett. Den styrer lovlig uten eget flertall. Stiller den kabinettspørsmål og budsjettet faller, må den gå.",
      forventet: "mindretallsstyre",
      tilstand: tilstandKabinettspørsmål,
      løsninger: [
        { navn: "Tapt kabinettspørsmål", teorem: "tapt_kabinettspørsmål_utløser_avgang",
          sti: [H("stillKabinettspørsmål"), H("forkastBudsjett")] }
      ]
    },
    {
      id: "opplysningsbrudd82", leanNavn: "tilstandOpplysningsbrudd82",
      navn: "Tilbakeholdte opplysninger (§ 82)",
      paragrafer: "§§ 75 d, 82",
      beskrivelse: "En flertallsregjering (88 mandater) har lagt frem budsjettet uten nødvendige opplysninger. Stortinget kan ikke vedta det før regjeringen har rettet opplysningene.",
      forventet: "opplysningsbrudd82",
      tilstand: tilstandOpplysningsbrudd82,
      løsninger: [
        { navn: "Rett opplysningene og vedta", teorem: "opplysningsbrudd82_sperrer_og_kan_rettes",
          sti: [H("rettOpplysninger82"), H("vedtaBudsjett", 88)] }
      ]
    },
    {
      id: "skatteutløp", leanNavn: "tilstandSkatteutløp",
      navn: "Utløpt skattevedtak (§ 75 a)",
      paragrafer: "§ 75 a",
      beskrivelse: "Budsjettet for 2026 er vedtatt, men siste skattevedtak er fra 2024 og gjaldt bare ut 2025. Skatt kan ikke kreves inn før Stortinget fornyer vedtaket.",
      forventet: "budsjettlås",
      tilstand: tilstandSkatteutløp,
      løsninger: [
        { navn: "Forny skattevedtaket", teorem: null,
          sti: [H("vedtaSkatter", 115), H("innkrevSkatter")] }
      ]
    },
    {
      id: "kriseBeredskap", leanNavn: "tilstandKriseBeredskap",
      navn: "Krigsfare mellom stortingene (§ 17, beredskapsloven § 3)",
      paragrafer: "§ 17, beredskapsloven § 3",
      beskrivelse: "Krigsfare mens Stortinget ikke er samlet. Kongen i statsråd kan gi provisoriske anordninger og beredskapsforskrifter, men aldri i strid med lov (§ 17) eller Grunnloven (§ 3).",
      forventet: "kriseBeredskap",
      tilstand: tilstandKriseBeredskap,
      løsninger: [
        { navn: "Beredskapsforskrift", teorem: null, sti: [H("utstedBeredskapsforskrift", false)] }
      ]
    }
  ];

  var api = {
    /* Krise.lean */
    KRISE_NIVÅER: KRISE_NIVÅER, TILTAKSTYPER: TILTAKSTYPER, KRISE_UTFALL: KRISE_UTFALL,
    erKrigEllerAvskåret: erKrigEllerAvskåret,
    BEREDSKAPSLOV_FELT: BEREDSKAPSLOV_FELT, BEREDSKAPSLOVER: BEREDSKAPSLOVER,
    prøvBeredskapslov: prøvBeredskapslov, kodeBeredskapslov: kodeBeredskapslov,
    KRISE_FELT: KRISE_FELT, KRISE_BOOL_FELT: KRISE_BOOL_FELT,
    statsrådFormOk: statsrådFormOk,
    vurderProvisorisk17: vurderProvisorisk17, vurderBeredskap3: vurderBeredskap3,
    vurderForsvar25: vurderForsvar25, vurderTraktat26: vurderTraktat26,
    vurderNødrett: vurderNødrett, vurderKriseSak: vurderKriseSak,
    KRISE_TRINN: KRISE_TRINN, KRISE_FUNKSJON: KRISE_FUNKSJON,
    forklarKriseSak: forklarKriseSak, relevanteFelt: relevanteFelt,
    kodeKriseSak: kodeKriseSak, KRISE_EKSEMPLER: KRISE_EKSEMPLER,
    /* Parlamentarisme.lean */
    Budsjett: Budsjett, budsjettLik: budsjettLik, budsjettTekst: budsjettTekst,
    KRISETILTAK_STATUS: KRISETILTAK_STATUS, PARL_KLASSER: PARL_KLASSER, PARL_FELT: PARL_FELT,
    innenSkattefrist: innenSkattefrist, harFlertall: harFlertall,
    erMindretallsregjering: erMindretallsregjering, måSøkeAvskjed: måSøkeAvskjed,
    kanStyre: kanStyre, harBevilgning: harBevilgning, gyldigSkatt: gyldigSkatt,
    PARL_PARAMETRE: PARL_PARAMETRE, PARL_HANDLINGER: PARL_HANDLINGER, PARL_AKTØR: PARL_AKTØR,
    parlHandling: parlHandling,
    utførParlSteg: utførParlSteg, kanUtføreParl: kanUtføreParl, utførParlSti: utførParlSti,
    klassifiserParl: klassifiserParl, sperregrunnerParl: sperregrunnerParl,
    kodeParlTilstand: kodeParlTilstand, kodeParlHandling: kodeParlHandling,
    PARL_SCENARIOER: PARL_SCENARIOER
  };

  if (typeof module !== "undefined" && module.exports) module.exports = api;
  if (typeof window !== "undefined") window.GrunnleanenKrise = api;
})();
