/* Parlamentarisme, budsjettlås og krisefullmakter: bare grensesnitt.
   Alle overganger og vurderinger regnes ut av kriseregler.js, som speiler
   Grunnloven/Parlamentarisme.lean og Grunnloven/Krise.lean.
   Panelet er uavhengig av kjernemaskinen i tilstand.js og rører ikke dens tilstand. */
(function () {
  "use strict";

  var R = window.GrunnleanenKrise;
  var $ = function (id) { return document.getElementById(id); };
  if (!R || !$("panel-parl-krise")) return;
  var H = R.parlHandling;

  function el(tag, attr, barn) {
    var e = document.createElement(tag), k;
    for (k in attr || {}) {
      if (k === "tekst") e.textContent = attr[k];
      else if (k === "klasse") e.className = attr[k];
      else e.setAttribute(k, attr[k]);
    }
    (barn || []).forEach(function (b) { if (b !== null && b !== undefined && b !== false) e.append(b); });
    return e;
  }
  function jaNei(b) { return b ? "Ja" : "Nei"; }
  function leanLinje(navn) {
    var p = el("p", { klasse: "lean" });
    p.append("Lean: ");
    navn.forEach(function (n, i) {
      if (i) p.append(", ");
      p.append(el("code", { tekst: n }));
    });
    return p;
  }
  function bevisspor(id, boks) {
    if (!window.Bevisspor) return null;
    var gammel = boks.querySelector("details.bevisspor");
    return window.Bevisspor.bygg(id, { åpen: Boolean(gammel && gammel.open) });
  }

  /* =====================================================================
     A. Parlamentarisme og budsjettlås
     ===================================================================== */

  var AKTØR = { regjeringen: "Regjeringen", stortinget: "Stortinget", kongen: "Kongen", kongenIStatsråd: "Kongen i statsråd", klokken: "Klokken" };
  var NIVÅ = { normal: "Normal fredstid", ekstraordinærFredstid: "Alvorlig fredstidskrise", krigEllerKrigsfare: "Krig eller krigsfare", stortingAvskåret: "Stortinget er avskåret" };
  var KRISETILTAK = { ingen: "Ingen", provisorisk17Aktiv: "Provisorisk anordning (§ 17) i kraft", beredskap3Aktiv: "Beredskapsforskrift (§ 3) i kraft", opphevetAvStortinget: "Opphevet av Stortinget" };

  function forlik(s) { return Math.min(169, s.regjeringsMandater + s.opposisjonAMandater); }
  function opposisjon(s) { return Math.min(169, s.opposisjonAMandater + s.opposisjonBMandater); }
  function fremlagt(s) { return s.budsjett.type === "fremlagt"; }
  function kanVedtas(s) { return fremlagt(s) || s.budsjett.type === "forkastet" || s.budsjett.type === "midlertidigFullmakt"; }
  function iKrise(s) { return s.kriseNivå !== "normal" || !s.stortingSamlet; }

  /* Handlingskatalog med faste eller tilstandsavhengige parametre.
     «relevant» sier om en sperret handling er verdt å vise frem. */
  var KATALOG = [
    { n: "frem", lag: function () { return H("fremBudsjett", true); }, t: "Regjeringen fremmer budsjett med fullstendige opplysninger", p: "§§ 75 d, 82",
      relevant: function (s) { return s.budsjett.type === "ikkeFremmet" || s.budsjett.type === "forkastet"; } },
    { n: "fremSkjult", lag: function () { return H("fremBudsjett", false); }, t: "Regjeringen fremmer budsjett og holder tilbake opplysninger", p: "§ 82",
      relevant: function () { return false; } },
    { n: "rett", lag: function () { return H("rettOpplysninger82"); }, t: "Regjeringen retter opplysningene til Stortinget", p: "§ 82",
      relevant: function (s) { return s.opplysningsbrudd82; } },
    { n: "forlik", lag: function (s) { return H("vedtaBudsjett", forlik(s)); },
      t: function (s) { return "Budsjettforlik: regjeringen og opposisjon A vedtar budsjettet (" + forlik(s) + " stemmer)"; }, p: "§§ 73, 75 d",
      relevant: kanVedtas },
    { n: "egne", lag: function (s) { return H("vedtaBudsjett", s.regjeringsMandater); },
      t: function (s) { return "Vedta budsjettet med bare regjeringens " + s.regjeringsMandater + " stemmer"; }, p: "§§ 73, 75 d",
      relevant: kanVedtas },
    { n: "forkast", lag: function () { return H("forkastBudsjett"); }, t: "Stortinget forkaster budsjettforslaget", p: "§ 75 d",
      relevant: fremlagt },
    { n: "midl", lag: function (s) { return H("vedtaMidlertidigBevilgning", forlik(s)); },
      t: function (s) { return "Stortinget gir midlertidig bevilgningsfullmakt (" + forlik(s) + " stemmer)"; }, p: "§ 75 d",
      relevant: function (s) { return !R.harBevilgning(s); } },
    { n: "skatt", lag: function (s) { return H("vedtaSkatter", forlik(s)); },
      t: function (s) { return "Stortinget fornyer skattevedtaket for " + s.år + " (" + forlik(s) + " stemmer)"; }, p: "§ 75 a",
      relevant: function (s) { return !R.gyldigSkatt(s); } },
    { n: "kabinett", lag: function () { return H("stillKabinettspørsmål"); }, t: "Regjeringen stiller kabinettspørsmål på budsjettet", p: "§ 15",
      relevant: fremlagt },
    { n: "mistAlle", lag: function (s) { return H("vedtaMistillit", opposisjon(s)); },
      t: function (s) { return "Hele opposisjonen vedtar mistillit (" + opposisjon(s) + " stemmer)"; }, p: "§§ 15, 73",
      relevant: function () { return false; } },
    { n: "mistA", lag: function (s) { return H("vedtaMistillit", s.opposisjonAMandater); },
      t: function (s) { return "Bare opposisjon A stemmer for mistillit (" + s.opposisjonAMandater + " stemmer)"; }, p: "§§ 15, 73",
      relevant: function (s) { return !s.mistillit && !s.fratrådt; } },
    { n: "søk", lag: function () { return H("søkAvskjed"); }, t: "Regjeringen søker avskjed", p: "§ 15",
      relevant: function (s) { return R.måSøkeAvskjed(s); } },
    { n: "innvilg", lag: function () { return H("innvilgAvskjed"); }, t: "Kongen innvilger regjeringens avskjedssøknad", p: "§ 15",
      relevant: function (s) { return R.måSøkeAvskjed(s); } },
    { n: "ny92", lag: function () { return H("utnevnNyRegjering", 92); }, t: "Kongen utnevner ny flertallsregjering med 92 mandater", p: "§§ 12, 15",
      relevant: function (s) { return R.måSøkeAvskjed(s) || s.fratrådt; } },
    { n: "ny70", lag: function () { return H("utnevnNyRegjering", 70); }, t: "Kongen utnevner ny mindretallsregjering med 70 mandater", p: "§§ 12, 15",
      relevant: function () { return false; } },
    { n: "utbetal", lag: function () { return H("utbetalOrdinæreUtgifter"); }, t: "Regjeringen utbetaler ordinære statsutgifter", p: "§ 75 d",
      relevant: function () { return true; } },
    { n: "innkrev", lag: function () { return H("innkrevSkatter"); }, t: "Regjeringen krever inn skatt", p: "§ 75 a",
      relevant: function () { return true; } },
    { n: "prov", lag: function () { return H("utstedProvisorisk17", false); }, t: "Kongen i statsråd gir provisorisk anordning innenfor lov", p: "§ 17",
      relevant: function (s) { return iKrise(s) || R.klassifiserParl(s) === "budsjettlås"; } },
    { n: "provLov", lag: function () { return H("utstedProvisorisk17", true); }, t: "Kongen i statsråd gir provisorisk anordning i strid med lov", p: "§ 17",
      relevant: iKrise },
    { n: "bered", lag: function () { return H("utstedBeredskapsforskrift", false); }, t: "Kongen i statsråd gir beredskapsforskrift innenfor Grunnloven", p: "beredskapsloven § 3",
      relevant: function (s) { return iKrise(s) || R.klassifiserParl(s) === "budsjettlås"; } },
    { n: "beredGrl", lag: function () { return H("utstedBeredskapsforskrift", true); }, t: "Kongen i statsråd gir beredskapsforskrift som fraviker Grunnloven", p: "beredskapsloven § 3",
      relevant: iKrise },
    { n: "opphev", lag: function () { return H("opphevKriseTiltak"); }, t: "Stortinget opphever krisetiltaket", p: "§ 75, beredskapsloven § 3",
      relevant: function (s) { return s.kriseTiltak === "provisorisk17Aktiv" || s.kriseTiltak === "beredskap3Aktiv"; } },
    { n: "samle", lag: function () { return H("samleStortinget"); }, t: "Stortinget trer sammen igjen (§ 17-anordning bortfaller)", p: "§§ 17, 68, 69",
      relevant: function (s) { return !s.stortingSamlet; } },
    { n: "år", lag: function () { return H("gåTilNesteÅr"); }, t: function (s) { return "Gå til budsjettåret " + (s.år + 1); }, p: "§ 75 a",
      relevant: function () { return true; } }
  ];
  function etikett(k, s) { return typeof k.t === "function" ? k.t(s) : k.t; }

  var STATUS = {
    livlig: { tittel: "Livlig", klasse: "ok",
      tekst: "Regjeringen har eget flertall, budsjett og skatt er ikke sperret, og ingen krise er erklært.",
      lean: ["klassifiserParl"] },
    mindretallsstyre: { tittel: "Mindretallsstyre", klasse: "ok",
      tekst: "Regjeringen har færre enn 85 av 169 mandater, men styrer lovlig så lenge intet flertall feller den. Det er negativ parlamentarisme (§ 15): regjeringen trenger ikke flertall for seg, bare at flertallet ikke er mot den.",
      lean: ["mindretallsregjering_lovlig_uten_flertall", "mistillit_krever_flertall"] },
    budsjettlås: { tittel: "Budsjettlås, men løsbar", klasse: "sperre",
      tekst: "Budsjettet er forkastet, eller skattevedtaket har løpt ut. Ordinære utbetalinger eller skatteinnkreving er sperret (§§ 75 a, 75 d). Sperren er likevel ingen vranglås: budsjettforlik, midlertidig bevilgning eller regjeringsskifte fører ut. Provisorisk anordning etter § 17 gjør det ikke.",
      lean: ["utbetaling_sperret_ved_budsjettlås", "budsjettlås_er_løsbar_ved_forlik", "budsjettlås_er_løsbar_ved_midlertidig", "budsjettlås_er_løsbar_ved_regjeringsskifte", "skatt_utløper_etter_neste_år", "provisorisk17_kan_ikke_løse_budsjettlås"] },
    regjeringskrise: { tittel: "Regjeringskrise", klasse: "sperre",
      tekst: "Regjeringen har plikt til å gå etter mistillit eller tapt kabinettspørsmål, eller har allerede gått. Den kan ikke drive ny politikk. Veien ut er avskjed, innvilgelse og en ny regjering, som ikke trenger eget flertall (§§ 12, 15).",
      lean: ["tapt_kabinettspørsmål_utløser_avgang", "mistillit_krever_flertall", "bro_til_kjerne_mistillit"] },
    opplysningsbrudd82: { tittel: "Brudd på opplysningsplikten", klasse: "ikke",
      tekst: "Regjeringen har lagt frem budsjettet uten nødvendige opplysninger. Det bryter § 82, og Stortinget kan ikke vedta budsjettet før opplysningene er rettet.",
      lean: ["opplysningsbrudd82_sperrer_og_kan_rettes"] },
    kriseBeredskap: { tittel: "Krise og beredskap", klasse: "sperre",
      tekst: "Det er krig, krigsfare eller avskåret Storting, eller et krisetiltak er i kraft. Kongen i statsråd kan gi beredskapsforskrifter som fraviker vanlig lov, men aldri Grunnloven, og et samlet Storting kan alltid oppheve dem.",
      lean: ["beredskap3_grenser", "provisorisk17_kan_ikke_løse_budsjettlås"] }
  };

  /* Alt som preger tilstanden, også det klassifiseringen rangerer lavere. */
  function trekk(s) {
    var g = [];
    if (R.erMindretallsregjering(s)) g.push("Regjeringen har " + s.regjeringsMandater + " av 169 mandater og er en mindretallsregjering (§ 15).");
    if (s.mistillit) g.push("Stortinget har vedtatt mistillit (§ 15).");
    if (s.kabinettspørsmålTapt) g.push("Regjeringen har tapt et kabinettspørsmål.");
    else if (s.kabinettspørsmålStilt) g.push("Regjeringen har stilt kabinettspørsmål på budsjettet.");
    if (s.fratrådt) g.push("Regjeringen har fratrådt og venter på en ny (§ 12).");
    else if (s.avskjedSøkt) g.push("Regjeringen har søkt avskjed og venter på Kongens svar.");
    if (s.opplysningsbrudd82) g.push("Nødvendige opplysninger er holdt tilbake (§ 82).");
    if (s.budsjett.type === "forkastet") g.push("Budsjettet for " + s.år + " er forkastet (§ 75 d).");
    if (!R.harBevilgning(s)) g.push("Det finnes ingen bevilgning for ordinære utgifter i " + s.år + " (§ 75 d).");
    if (!R.gyldigSkatt(s)) g.push("Skattevedtaket fra " + s.skattevedtakÅr + " gjelder ikke i " + s.år + " (§ 75 a).");
    if (!s.stortingSamlet) g.push("Stortinget er ikke samlet.");
    if (s.kriseNivå !== "normal") g.push("Krisenivå: " + NIVÅ[s.kriseNivå].toLowerCase() + ".");
    if (s.kriseTiltak !== "ingen") g.push("Krisetiltak: " + KRISETILTAK[s.kriseTiltak].toLowerCase() + ".");
    return g;
  }

  var parl = { scenario: null, start: null, steg: [], forrige: null };

  function parlNå() { return parl.steg.length ? parl.steg[parl.steg.length - 1].etter : parl.start; }

  function lastParl(sc) {
    parl.scenario = sc;
    parl.start = JSON.parse(JSON.stringify(sc.tilstand));
    parl.steg = [];
    parl.forrige = null;
    tegnParl();
  }

  /* Finner katalogteksten for en handling i en gitt tilstand (for avspilte bevisstier). */
  function beskrivHandling(s, h) {
    var kode = R.kodeParlHandling(h);
    for (var i = 0; i < KATALOG.length; i++) {
      if (R.kodeParlHandling(KATALOG[i].lag(s)) === kode) return { etikett: etikett(KATALOG[i], s), p: KATALOG[i].p, n: KATALOG[i].n };
    }
    return { etikett: kode, p: "", n: null };
  }

  function taSteg(før, h, info) {
    var etter = R.utførParlSteg(før, h);
    if (!etter) return null;
    parl.steg.push({ etikett: info.etikett, paragraf: info.p, aktør: R.PARL_AKTØR[h.type], kode: R.kodeParlHandling(h), etter: etter });
    parl.forrige = før;
    return etter;
  }

  function utførParl(k) {
    var før = parlNå();
    if (taSteg(før, k.lag(før), { etikett: etikett(k, før), p: k.p })) tegnParl(k.n);
  }

  function spillAv(løsning) {
    parl.steg = [];
    parl.forrige = null;
    var s = parl.start;
    for (var i = 0; i < løsning.sti.length && s; i++) s = taSteg(s, løsning.sti[i], beskrivHandling(s, løsning.sti[i]));
    tegnParl();
    $("parl-sti").scrollIntoView({ block: "nearest" });
  }

  function angreParl() {
    if (!parl.steg.length) return;
    parl.steg.pop();
    parl.forrige = parl.steg.length > 1 ? parl.steg[parl.steg.length - 2].etter : parl.steg.length ? parl.start : null;
    tegnParl();
  }
  function nullstillParl() {
    parl.steg = [];
    parl.forrige = null;
    tegnParl();
  }

  function tegnParlScenarioer() {
    var boks = $("parl-scenarioer");
    if (!boks.childElementCount) {
      R.PARL_SCENARIOER.forEach(function (sc) {
        var b = el("button", { type: "button", tekst: sc.navn, "data-id": sc.id });
        b.addEventListener("click", function () { lastParl(sc); });
        boks.append(b);
      });
    }
    Array.prototype.forEach.call(boks.children, function (b) {
      b.setAttribute("aria-pressed", String(b.dataset.id === parl.scenario.id));
    });
    $("parl-beskrivelse").textContent = parl.scenario.beskrivelse;

    var lø = $("parl-losninger");
    var knapper = parl.scenario.løsninger.map(function (l) {
      var b = el("button", { type: "button", klasse: "pk-avspill" }, [
        el("span", { klasse: "h-navn", tekst: "Spill av: " + l.navn }),
        el("span", { klasse: "h-meta", tekst: l.teorem ? "Bevis: " + l.teorem : "Regnet ut av modellen" })
      ]);
      b.addEventListener("click", function () { spillAv(l); });
      return b;
    });
    lø.replaceChildren(el("p", { klasse: "pk-under", tekst: parl.scenario.løsninger.length > 1 ? "Beviste veier fra utgangspunktet" : "Vei fra utgangspunktet" }),
      el("div", { klasse: "pk-avspill-rad" }, knapper));
  }

  function tegnParlStatus(s) {
    var klasse = R.klassifiserParl(s), info = STATUS[klasse], boks = $("parl-status");
    var kort = el("article", { klasse: "kort status " + info.klasse, "data-klasse": klasse }, [
      el("p", { klasse: "paragraf", tekst: "Parlamentarisk vurdering · klassifiserParl" }),
      el("p", { klasse: "dom", tekst: info.tittel }),
      el("p", { klasse: "forklaring", tekst: info.tekst })
    ]);
    var t = trekk(s);
    if (t.length) {
      var ul = el("ul", { klasse: "grunner" });
      t.forEach(function (x) { ul.append(el("li", { tekst: x })); });
      kort.append(ul);
    }
    kort.append(leanLinje(info.lean));
    var spor = bevisspor("tilstand.parl." + klasse, boks);
    if (spor) kort.append(spor);
    boks.replaceChildren(kort);
  }

  function seter(s) {
    var r = s.regjeringsMandater, a = s.opposisjonAMandater, b = s.opposisjonBMandater;
    var pst = function (n) { return (100 * n / 169).toFixed(2) + "%"; };
    var bar = el("div", { klasse: "pk-seter", role: "img",
      "aria-label": "Mandatfordeling: regjeringen " + r + ", opposisjon A " + a + ", opposisjon B " + b + ". Flertall ved fullt oppmøte er 85 av 169." }, [
      el("span", { klasse: "pk-sete regjering", style: "width:" + pst(r) }),
      el("span", { klasse: "pk-sete oppA", style: "width:" + pst(a) }),
      el("span", { klasse: "pk-sete oppB", style: "width:" + pst(b) }),
      el("span", { klasse: "pk-flertall", style: "left:" + pst(85), title: "85 av 169" })
    ]);
    var forklaring = el("p", { klasse: "pk-seter-tekst" }, [
      el("span", { klasse: "prikk regjering" }), "Regjering " + r + " ",
      el("span", { klasse: "prikk oppA" }), "Opp. A " + a + " ",
      el("span", { klasse: "prikk oppB" }), "Opp. B " + b + " · strek = 85"
    ]);
    return el("div", { klasse: "pk-seter-boks" }, [bar, forklaring]);
  }

  function kabinettTekst(s) { return s.kabinettspørsmålTapt ? "Tapt" : s.kabinettspørsmålStilt ? "Stilt" : "Ikke stilt"; }
  function skattTekst(s) { return s.skattevedtakÅr + " (gjelder ut " + (s.skattevedtakÅr + 1) + ")"; }

  function parlRader(s) {
    return {
      reg: [["Regjeringen", s.regjeringsMandater + " mandater" + (R.erMindretallsregjering(s) ? " (mindretall)" : " (flertall)")],
        ["Opposisjon A / B", s.opposisjonAMandater + " / " + s.opposisjonBMandater], ["Mistillit", jaNei(s.mistillit)],
        ["Kabinettspørsmål", kabinettTekst(s)], ["Avskjed søkt", jaNei(s.avskjedSøkt)], ["Fratrådt", jaNei(s.fratrådt)]],
      bud: [["År", String(s.år)], ["Budsjett", R.budsjettTekst(s.budsjett)], ["Bevilgning (§ 75 d)", jaNei(R.harBevilgning(s))],
        ["Utbetalt i år", jaNei(s.utbetaltIÅr)], ["Skattevedtak", skattTekst(s)], ["Skatt kan kreves inn (§ 75 a)", jaNei(R.gyldigSkatt(s))]],
      krise: [["Stortinget samlet", jaNei(s.stortingSamlet)], ["Krisenivå", NIVÅ[s.kriseNivå]], ["Krisetiltak", KRISETILTAK[s.kriseTiltak]],
        ["Opplysningsbrudd (§ 82)", jaNei(s.opplysningsbrudd82)]]
    };
  }

  function tilstandKort(tittel, kl, dom, rader, forrige, ekstra) {
    var dl = el("dl");
    rader.forEach(function (r, i) {
      var endret = forrige && forrige[i][1] !== r[1];
      dl.append(el("div", { klasse: endret ? "endret" : "" }, [el("dt", { tekst: r[0] }), el("dd", { tekst: r[1] })]));
    });
    return el("article", { klasse: "kort organ " + kl }, [el("h4", { tekst: tittel }), el("p", { klasse: "dom", tekst: dom }), ekstra || null, dl]);
  }

  function tegnParlTilstand(s, forrige) {
    var r = parlRader(s), f = forrige ? parlRader(forrige) : null;
    var styrer = R.kanStyre(s);
    var budOk = R.harBevilgning(s) && R.gyldigSkatt(s);
    var kriseAktiv = s.kriseTiltak === "provisorisk17Aktiv" || s.kriseTiltak === "beredskap3Aktiv";
    $("parl-tilstand").replaceChildren(
      tilstandKort("Mandater og regjering", styrer ? "ok" : "ikke",
        s.fratrådt ? "Har fratrådt" : R.måSøkeAvskjed(s) ? "Har avgangsplikt" : R.erMindretallsregjering(s) ? "Styrer i mindretall" : "Styrer med flertall",
        r.reg, f && f.reg, seter(s)),
      tilstandKort("Budsjett og skatt", budOk ? "ok" : "ikke",
        budOk ? "Bevilgning og skatt i orden" : !R.harBevilgning(s) && !R.gyldigSkatt(s) ? "Verken bevilgning eller skatt" : !R.harBevilgning(s) ? "Ingen bevilgning" : "Skattevedtaket er utløpt",
        r.bud, f && f.bud),
      tilstandKort("Krise og opplysning", s.opplysningsbrudd82 ? "ikke" : kriseAktiv || s.kriseNivå !== "normal" ? "info" : "ok",
        s.opplysningsbrudd82 ? "Opplysningsplikten er brutt" : kriseAktiv ? "Krisetiltak i kraft" : s.kriseNivå !== "normal" ? NIVÅ[s.kriseNivå] : "Ingen krise",
        r.krise, f && f.krise)
    );
  }

  function tegnParlHandlinger(s, fokus) {
    var lovlige = [], sentrale = [], øvrige = [];
    KATALOG.forEach(function (k) {
      var h = k.lag(s);
      if (R.kanUtføreParl(s, h)) lovlige.push(k);
      else (k.relevant(s) ? sentrale : øvrige).push({ k: k, grunner: R.sperregrunnerParl(s, h) });
    });

    var lovligDel = el("div", { klasse: "gruppe lovlige" }, [el("h5", { tekst: "Lovlige handlinger nå (" + lovlige.length + ")" })]);
    if (lovlige.length) {
      var ul = el("ul", { klasse: "handlingsliste" });
      lovlige.forEach(function (k) {
        var h = k.lag(s);
        var b = el("button", { type: "button", "data-n": k.n }, [
          el("span", { klasse: "h-navn", tekst: etikett(k, s) }),
          el("span", { klasse: "h-meta", tekst: AKTØR[R.PARL_AKTØR[h.type]] + " · " + k.p })
        ]);
        b.addEventListener("click", function () { utførParl(k); });
        ul.append(el("li", {}, [b]));
      });
      lovligDel.append(ul);
    } else {
      lovligDel.append(el("p", { klasse: "tom", tekst: "Ingen handling i katalogen er lovlig." }));
    }

    function sperretListe(liste) {
      var ul = el("ul", { klasse: "sperreliste" });
      liste.forEach(function (x) {
        ul.append(el("li", {}, [
          el("p", { klasse: "s-navn" }, [el("b", { tekst: etikett(x.k, s) }), el("span", { klasse: "h-meta", tekst: " · " + x.k.p })]),
          el("p", { klasse: "s-grunn", tekst: x.grunner.join(" ") })
        ]));
      });
      return ul;
    }
    var sperretDel = el("div", { klasse: "gruppe sperrede" }, [el("h5", { tekst: "Sperret av Grunnloven" })]);
    if (sentrale.length) sperretDel.append(sperretListe(sentrale));
    else sperretDel.append(el("p", { klasse: "tom", tekst: "Ingen sentrale handlinger er sperret i denne tilstanden." }));
    if (øvrige.length) {
      sperretDel.append(el("details", {}, [el("summary", { tekst: "Vis alle andre sperrede handlinger (" + øvrige.length + ")" }), sperretListe(øvrige)]));
    }
    var boks = $("parl-handlinger");
    boks.replaceChildren(lovligDel, sperretDel);

    if (fokus) {
      var mål = boks.querySelector('button[data-n="' + fokus + '"]') || boks.querySelector(".lovlige button");
      (mål || $("parl-handlinger-tittel")).focus();
    }
  }

  function tegnParlSti() {
    var boks = $("parl-sti");
    if (!parl.steg.length) {
      boks.replaceChildren(el("p", { klasse: "tom", tekst: "Ingen steg ennå. Velg en lovlig handling, eller spill av en bevist vei." }));
    } else {
      var ol = el("ol", { klasse: "stiliste" });
      parl.steg.forEach(function (st) {
        var kl = R.klassifiserParl(st.etter), info = STATUS[kl];
        ol.append(el("li", {}, [
          el("span", { klasse: "s-tekst" }, [el("b", { tekst: st.etikett }),
            el("span", { klasse: "h-meta", tekst: " · " + AKTØR[st.aktør] + (st.paragraf ? " · " + st.paragraf : "") })]),
          el("code", { klasse: "s-kode", tekst: st.kode }),
          el("span", { klasse: "merke " + info.klasse, tekst: info.tittel })
        ]));
      });
      boks.replaceChildren(ol);
    }
    $("parl-angre").disabled = !parl.steg.length;
    $("parl-nullstill").disabled = !parl.steg.length;
  }

  function tegnParl(fokus) {
    var s = parlNå();
    tegnParlScenarioer();
    tegnParlStatus(s);
    tegnParlTilstand(s, parl.forrige);
    tegnParlHandlinger(s, fokus);
    tegnParlSti();
  }

  function medFokus(f) {
    return function () { f(); if (document.activeElement === document.body || document.activeElement.disabled) $("parl-handlinger-tittel").focus(); };
  }
  $("parl-angre").addEventListener("click", medFokus(angreParl));
  $("parl-nullstill").addEventListener("click", medFokus(nullstillParl));

  /* =====================================================================
     B. Beredskap og krisefullmakter
     ===================================================================== */

  var TILTAK = {
    provisoriskAnordning: "Provisorisk anordning (§ 17)",
    beredskapsforskrift: "Beredskapsforskrift (beredskapsloven § 3)",
    forsvarskommando: "Forsvar og kommando (§ 25)",
    traktat: "Traktat (§ 26)",
    konstitusjonellNødrett: "Konstitusjonell nødrett (ulovfestet)"
  };

  var FELT = {
    statsrådBeslutningsdyktig: ["Statsrådet er beslutningsdyktig", "§ 27"],
    foredrattIStatsråd: ["Saken er foredratt i statsråd", "§ 28"],
    protokollOgProtestOk: ["Protokoll og protestplikt er oppfylt", "§ 30"],
    opplystStortinget82: ["Stortinget har fått riktige opplysninger", "§ 82"],
    innenfor17Område: ["Innenfor § 17s område (handel, toll, næringsveier og offentlig regulering)", "§ 17"],
    striderMotLov: ["Strider mot gjeldende lov", "§ 17"],
    striderMotGrunnlov: ["Strider mot Grunnloven", "§ 121"],
    berørerUfravikelig93: ["Berører det ufravikelige vernet i § 93", "§ 93"],
    harLovhjemmel113: ["Inngrep overfor borgerne har grunnlag i lov", "§ 113"],
    militærMotInnbyggere: ["Militær makt mot rikets innbyggere", "§ 25 sjette ledd"],
    ulovligKommandooverføring: ["Kommando overlates til fremmed makt utenfor alliert fellesoperasjon", "§ 25 andre ledd"],
    kreverStortingssamtykke: ["Saken krever Stortingets samtykke", "§§ 25, 26"],
    nødrettVilkårOppfylt: ["Nødrettens strenge vilkår er oppfylt", "nødrett"],
    stortingSamlet: ["Stortinget er samlet og kan fatte vedtak", "§ 68"],
    stortingSamtykke: ["Stortinget har gitt samtykke", "§§ 25, 26, 75"],
    meddeltStortinget: ["Tiltaket er meddelt Stortinget", "§ 75, beredskapsloven § 3"],
    opphevetEllerUtløpt: ["Opphevet av Stortinget eller utløpt", "§ 17, beredskapsloven § 3"]
  };

  var GRUPPER = [
    { id: "form", tittel: "Statsråd og form (§§ 27–30, 82)",
      felt: ["statsrådBeslutningsdyktig", "foredrattIStatsråd", "protokollOgProtestOk", "opplystStortinget82"] },
    { id: "hjemmel", tittel: "Hjemmel og materielle skranker (§§ 17, 25, 26, 93, 113)",
      felt: ["innenfor17Område", "striderMotLov", "striderMotGrunnlov", "berørerUfravikelig93", "harLovhjemmel113",
        "militærMotInnbyggere", "ulovligKommandooverføring", "kreverStortingssamtykke", "nødrettVilkårOppfylt"] },
    { id: "kontroll", tittel: "Kontroll og oppheving (§ 75, beredskapsloven § 3)",
      felt: ["stortingSamlet", "stortingSamtykke", "meddeltStortinget", "opphevetEllerUtløpt"] }
  ];

  var UTFALL = {
    gyldig: { tittel: "Gyldig", klasse: "ok",
      tekst: "Tiltaket består alle formelle og materielle prøver modellen stiller for denne tiltakstypen." },
    gyldigKunSomNødrett: { tittel: "Gyldig bare som nødrett", klasse: "sperre",
      tekst: "Tiltaket har ikke hjemmel i Grunnloven eller lov, men kan forsvares som ulovfestet konstitusjonell nødrett: Stortinget er avskåret, de strenge vilkårene er oppfylt, og Stortinget skal kontrollere tiltaket i etterkant. Høyere enn dette kommer nødretten aldri." },
    ugyldigForm: { tittel: "Ugyldig: formfeil", klasse: "ikke",
      tekst: "Statsrådsbehandlingen, protokollen eller opplysningene til Stortinget holder ikke mål. Formkravene i §§ 27, 28, 30 og 82 gjelder også i krise." },
    ugyldigKompetanse: { tittel: "Ugyldig: mangler kompetanse", klasse: "ikke",
      tekst: "Ingen har myndighet til å treffe dette tiltaket slik saken står: det mangler saklig ramme, lovhjemmel, samtykke fra Stortinget eller de vilkårene fullmakten krever." },
    ugyldigGrunnlov: { tittel: "Ugyldig: strider mot Grunnloven", klasse: "ikke",
      tekst: "Tiltaket strider mot Grunnloven eller berører det ufravikelige vernet i § 93. Verken § 17, beredskapsloven § 3 eller nødrett kan bære det." },
    opphevetEllerUtløpt: { tittel: "Opphevet eller utløpt", klasse: "sperre",
      tekst: "Stortinget har opphevet tiltaket, eller et nytt storting har trådt sammen uten å fornye det. Tiltaket gjelder ikke lenger, men det kan treffes på nytt." }
  };

  var krise = { eksempel: null, sak: null };

  function lagSkjema() {
    var skjema = $("krise-skjema");
    var velg = function (id, tekst, verdier, navn) {
      var s = el("select", { id: id, name: id });
      verdier.forEach(function (v) { s.append(el("option", { value: v, tekst: navn[v] })); });
      s.addEventListener("change", function () {
        krise.sak[id === "krise-tiltak" ? "tiltak" : "nivå"] = s.value;
        tegnKrise();
      });
      return el("div", { klasse: "pk-velg" }, [el("label", { for: id, tekst: tekst }), s]);
    };
    var topp = el("div", { klasse: "pk-velg-rad" }, [
      velg("krise-tiltak", "Tiltak", R.TILTAKSTYPER, TILTAK),
      velg("krise-niva", "Krisenivå", R.KRISE_NIVÅER, NIVÅ)
    ]);
    var deler = [topp];
    GRUPPER.forEach(function (g) {
      var fs = el("fieldset", { klasse: "pk-gruppe", "data-gruppe": g.id }, [el("legend", { tekst: g.tittel })]);
      g.felt.forEach(function (f) {
        var boks = el("input", { type: "checkbox", id: "krise-felt-" + f, name: f });
        boks.addEventListener("change", function () { krise.sak[f] = boks.checked; tegnKrise(); });
        fs.append(el("label", { klasse: "pk-felt", "data-felt": f }, [boks,
          el("span", { klasse: "pk-felt-tekst" }, [FELT[f][0], el("span", { klasse: "pk-felt-p", tekst: " · " + FELT[f][1] })])]));
      });
      deler.push(fs);
    });
    deler.push(el("p", { klasse: "hjelp pk-uvesentlig-hjelp", tekst: "Felt med svak skrift leses ikke av vurderingen for det valgte tiltaket." }));
    skjema.replaceChildren.apply(skjema, deler);
    skjema.addEventListener("submit", function (e) { e.preventDefault(); });
  }

  function lastEksempel(eks) {
    krise.eksempel = eks.id;
    krise.sak = JSON.parse(JSON.stringify(eks.sak));
    tegnKrise();
  }

  function sammeSak(a, b) { return R.kodeKriseSak(a) === R.kodeKriseSak(b); }

  function tegnKriseEksempler() {
    var boks = $("krise-eksempler");
    if (!boks.childElementCount) {
      R.KRISE_EKSEMPLER.forEach(function (eks) {
        var b = el("button", { type: "button", tekst: eks.navn, "data-id": eks.id });
        b.addEventListener("click", function () { lastEksempel(eks); });
        boks.append(b);
      });
    }
    var treff = null;
    R.KRISE_EKSEMPLER.forEach(function (eks) { if (!treff && sammeSak(eks.sak, krise.sak)) treff = eks; });
    krise.eksempel = treff ? treff.id : null;
    Array.prototype.forEach.call(boks.children, function (b) {
      b.setAttribute("aria-pressed", String(b.dataset.id === krise.eksempel));
    });
    $("krise-beskrivelse").textContent = treff ? treff.beskrivelse
      : "Egen sak: du har endret på et eksempel. Vurderingen regnes ut på nytt for hver endring.";
    return treff;
  }

  function oppdaterSkjema() {
    var s = krise.sak, rel = R.relevanteFelt(s.tiltak);
    $("krise-tiltak").value = s.tiltak;
    $("krise-niva").value = s.nivå;
    $("krise-niva").closest(".pk-velg").classList.toggle("uvesentlig", rel.indexOf("nivå") < 0);
    R.KRISE_BOOL_FELT.forEach(function (f) {
      var boks = $("krise-felt-" + f);
      boks.checked = s[f];
      boks.closest(".pk-felt").classList.toggle("uvesentlig", rel.indexOf(f) < 0);
    });
  }

  var TRINN_MERKE = { ok: "✓", sperret: "✗", ikkePrøvd: "–" };
  var TRINN_TEKST = { ok: "bestått", sperret: "sperrer", ikkePrøvd: "ikke prøvd" };

  function tegnKriseUtfall(treff) {
    var s = krise.sak, f = R.forklarKriseSak(s), utfall = R.vurderKriseSak(s), info = UTFALL[utfall], boks = $("krise-utfall");
    var kort = el("article", { klasse: "kort status " + info.klasse, "data-utfall": utfall }, [
      el("p", { klasse: "paragraf", tekst: TILTAK[s.tiltak] + " · " + f.funksjon }),
      el("p", { klasse: "dom", tekst: info.tittel }),
      el("p", { klasse: "forklaring", tekst: info.tekst })
    ]);
    var ol = el("ol", { klasse: "pk-trinn", "aria-label": "Prøvingen trinn for trinn" });
    f.trinn.forEach(function (t) {
      var li = el("li", { klasse: t.status }, [
        el("span", { klasse: "pk-trinn-merke", "aria-hidden": "true", tekst: TRINN_MERKE[t.status] }),
        el("span", { klasse: "pk-trinn-tekst" }, [el("b", { tekst: t.navn }), el("span", { klasse: "h-meta", tekst: " · " + t.paragraf + " · " + TRINN_TEKST[t.status] })])
      ]);
      if (t.grunner.length) {
        var ul = el("ul", { klasse: "grunner" });
        t.grunner.forEach(function (g) { ul.append(el("li", { tekst: g })); });
        li.append(ul);
      }
      ol.append(li);
    });
    kort.append(ol);
    if (s.tiltak === "konstitusjonellNødrett" && (s.striderMotGrunnlov || s.striderMotLov) && !s.berørerUfravikelig93) {
      kort.append(el("p", { klasse: "pk-merknad", tekst: "Merk: nødretten prøver ikke om tiltaket strider mot lov eller Grunnloven. Den kan fravike begge, men aldri § 93." }));
    }
    if (s.tiltak === "provisoriskAnordning" && s.stortingSamlet) {
      kort.append(el("p", { klasse: "pk-merknad", tekst: "Merk: vurderProvisorisk17 prøver ikke om Stortinget er samlet. I parlamentsmaskinen over er § 17 sperret så lenge Stortinget er samlet (provisorisk17_kan_ikke_løse_budsjettlås)." }));
    }
    var navn = ["vurderKriseSak", f.funksjon];
    if (treff && treff.teorem) navn.push(treff.teorem);
    kort.append(leanLinje(navn));
    var spor = bevisspor("tilstand.krise", boks);
    if (spor) kort.append(spor);
    boks.replaceChildren(kort);
  }

  var LOVKRAV = [
    ["kravOmKrigEllerFare", true, "Krever krig, krigsfare eller avskåret Storting"],
    ["kanFravikeGrunnlov", false, "Gir ingen adgang til å fravike Grunnloven"],
    ["straksMeddelelseTilStortinget", true, "Straks melding til Stortinget"],
    ["stortingetsOpphevelsesrett", true, "Stortinget kan oppheve når som helst"],
    ["tidsbegrenset", true, "Tidsbegrensede fullmakter"]
  ];

  function tegnLover() {
    var kort = R.BEREDSKAPSLOVER.map(function (L) {
      var ok = R.prøvBeredskapslov(L);
      var ul = el("ul", { klasse: "pk-krav" });
      LOVKRAV.forEach(function (k) {
        var oppfylt = L[k[0]] === k[1];
        ul.append(el("li", { klasse: oppfylt ? "ok" : "ikke" }, [
          el("span", { klasse: "pk-trinn-merke", "aria-hidden": "true", tekst: oppfylt ? "✓" : "✗" }),
          el("span", { tekst: k[2] + (oppfylt ? "" : " (mangler)") })
        ]));
      });
      return el("article", { klasse: "kort pk-lov " + (ok ? "ok" : "ikke"), "data-lov": L.id }, [
        el("h4", { tekst: L.kort }),
        el("p", { klasse: "dom", tekst: ok ? "Består prøven" : "Strider mot Grunnloven" }),
        el("p", { klasse: "pk-lov-tekst", tekst: L.beskrivelse }),
        ul,
        el("p", { klasse: "pk-lov-tekst", tekst: "Kan fravike vanlig lov: " + jaNei(L.kanFravikeVanligLov).toLowerCase() + "." }),
        leanLinje(["prøvBeredskapslov", L.id, L.teorem])
      ]);
    });
    $("krise-lover").replaceChildren.apply($("krise-lover"), kort);
  }

  function tegnKrise() {
    var treff = tegnKriseEksempler();
    oppdaterSkjema();
    tegnKriseUtfall(treff);
  }

  /* ---------- Oppstart ---------- */

  lastParl(R.PARL_SCENARIOER[0]);
  lagSkjema();
  tegnLover();
  lastEksempel(R.KRISE_EKSEMPLER[0]);
})();
