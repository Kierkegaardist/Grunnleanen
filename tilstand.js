/* Tilstandsmaskin: bare grensesnitt. Alle overganger regnes ut av kjerneregler.js,
   som speiler Grunnloven/Kjerne.lean. */
(function () {
  "use strict";

  var K = window.GrunnleanenKjerne;
  var H = K.handling;
  var $ = function (id) { return document.getElementById(id); };

  /* ---------- Tekst ---------- */

  var ORGAN = { kongen: "Kongen", statsrådet: "Statsrådet", stortinget: "Stortinget", høyesterett: "Høyesterett", riksretten: "Riksretten" };
  var UTØVER = { kongen: "Kongen", nærmesteArving: "Nærmeste arving (§ 41)", arvingensBarn: "Arvingens barn (§ 41)", statsrådet: "Statsrådet (§ 41)" };
  var MÅNEDER = ["januar", "februar", "mars", "april", "mai", "juni", "juli", "august", "september", "oktober", "november", "desember"];

  function jaNei(b) { return b ? "Ja" : "Nei"; }
  function tekstValg(v) {
    switch (v.type) {
      case "førValg": return "Før valget";
      case "stemmerAvgitt": return "Stemmer avgitt, " + v.kvalifisertePartier + " parti" + (v.kvalifisertePartier === 1 ? "" : "er") + " kvalifiserer";
      case "oppgjort": return "Oppgjort, " + v.mandater + " mandater";
      default: return "Konstituert";
    }
  }
  function tekstLov(l) {
    switch (l.type) {
      case "ingenSak": return "Ingen lovsak";
      case "foreslått": return "Lovforslag fremsatt";
      case "førsteVedtak": return "Vedtatt, " + l.dagerMellom + " dager mellom behandlingene";
      case "forelagt": return "Forelagt Kongen" + (l.unntak79 ? " (§ 79-sak)" : "");
      case "returnert": return "Sendt tilbake uten sanksjon" + (l.unntak79 ? " (§ 79-sak)" : "");
      case "lovMedSanksjon": return "Lov med sanksjon";
      case "lovUtenSanksjon79": return "Lov uten sanksjon (§ 79)";
      default: return "Falt bort";
    }
  }
  function tekstSak(x) {
    switch (x.type) {
      case "ingenSak": return "Ingen sak";
      case "pågående": return "Verserer, frist dag " + x.frist;
      default: return "Avgjort i tide";
    }
  }
  function tekstMistillit(m) { return m === "ingen" ? "Ingen" : m === "egen" ? "Mot én statsråd" : "Mot hele statsrådet"; }

  /* ---------- Handlingskatalog ----------
     Hver handling har faste parametre. «relevant» sier om en sperret handling er verdt å vise frem. */

  function pågår(s) { return s.domstol.aktivSak.type === "pågående"; }
  function kriseAktiv(s) { return s.krise.provisorisk17Aktiv || s.krise.beredskap3Aktiv; }
  function forelagt(s) { return s.lov.type === "forelagt"; }

  var KATALOG = [
    { n: "valg9", lag: function () { return H("avholdValg", 9); }, t: "Hold stortingsvalg der ni partier kvalifiserer", p: "§§ 54, 59",
      relevant: function (s) { return s.storting.valg.type === "førValg"; } },
    { n: "valg0", lag: function () { return H("avholdValg", 0); }, t: "Hold valg der intet parti kvalifiserer til utjevning", p: "§ 59",
      relevant: function (s) { return s.storting.valg.type === "førValg"; } },
    { n: "oppgjør", lag: function () { return H("gjennomførValgoppgjør"); }, t: "Fordel 169 mandater i valgoppgjøret", p: "§§ 57, 59",
      relevant: function (s) { return s.storting.valg.type !== "konstituert"; } },
    { n: "konstStorting", lag: function () { return H("konstituerStortinget"); }, t: "Konstituer Stortinget", p: "§§ 67, 68",
      relevant: function (s) { return s.storting.valg.type !== "konstituert"; } },
    { n: "konstRåd", lag: function (s) { return H("konstituerStatsråder", Math.max(1, K.manglerTilBeslutning(s.regjering))); },
      t: function (s) { var n = Math.max(1, K.manglerTilBeslutning(s.regjering)); return "Konstituer " + n + " statsråd" + (n === 1 ? "" : "er"); }, p: "§ 29",
      relevant: function (s) { return !K.beslutningsdyktig(s.regjering); } },
    { n: "mistEn", lag: function () { return H("vedtaMistillit", false); }, t: "Vedta mistillit mot én statsråd", p: "§ 15",
      relevant: function () { return false; } },
    { n: "mistAlle", lag: function () { return H("vedtaMistillit", true); }, t: "Vedta mistillit mot hele statsrådet", p: "§ 15",
      relevant: function () { return false; } },
    { n: "søk", lag: function () { return H("søkAvskjed"); }, t: "Statsrådet søker avskjed", p: "§ 15",
      relevant: function (s) { return K.rammetAvMistillit(s.regjering); } },
    { n: "innvilg", lag: function () { return H("innvilgAvskjed"); }, t: "Kongen innvilger avskjeden", p: "§ 15",
      relevant: function (s) { return K.rammetAvMistillit(s.regjering); } },
    { n: "nyttRåd", lag: function () { return H("utnevnNyttStatsråd", 10); }, t: "Utnevn nytt statsråd med ti medlemmer", p: "§ 12",
      relevant: function (s) { return K.rammetAvMistillit(s.regjering) || s.regjering.fratrådt; } },
    { n: "forslag", lag: function () { return H("fremLovforslag", true); }, t: "Fremsett lovforslag", p: "§ 76",
      relevant: function (s) { return s.lov.type === "ingenSak"; } },
    { n: "vedtak", lag: function () { return H("vedtaLovFørsteGang", 3); }, t: "Vedta loven, tre dager mellom behandlingene", p: "§ 76",
      relevant: function (s) { return s.lov.type === "foreslått"; } },
    { n: "forelegg", lag: function () { return H("foreleggLov", false); }, t: "Forelegg lovbeslutningen for Kongen", p: "§ 77",
      relevant: function (s) { return s.lov.type === "førsteVedtak"; } },
    { n: "forelegg79", lag: function () { return H("foreleggLov", true); }, t: "Forelegg en sak som fyller § 79", p: "§§ 77, 79",
      relevant: function () { return false; } },
    { n: "sanksjon", lag: function () { return H("sanksjonerLov", true, false); }, t: "Kongen sanksjonerer loven i statsråd", p: "§§ 31, 78",
      relevant: forelagt },
    { n: "sanksjonNødvendig", lag: function () { return H("sanksjonerLov", true, true); }, t: "Sanksjoner som nødvendig forretning under mistillit", p: "§§ 15, 78",
      relevant: function (s) { return forelagt(s) && K.rammetAvMistillit(s.regjering); } },
    { n: "sanksjonUsignert", lag: function () { return H("sanksjonerLov", false, false); }, t: "Sanksjoner uten riktig kontrasignatur", p: "§ 31",
      relevant: function () { return false; } },
    { n: "returner", lag: function () { return H("returnerLov"); }, t: "Kongen nekter sanksjon og sender saken tilbake", p: "§ 78",
      relevant: forelagt },
    { n: "sesjon", lag: function () { return H("avsluttSesjon"); }, t: "Avslutt sesjonen", p: "§§ 79, 80",
      relevant: function (s) { return s.lov.type === "forelagt" || s.lov.type === "returnert"; } },
    { n: "sak", lag: function (s) { return H("reisRettssak", s.tid.dag + 30); }, t: function (s) { return "Reis sak med frist dag " + (s.tid.dag + 30); }, p: "§ 95",
      relevant: function () { return false; } },
    { n: "dommer", lag: function () { return H("utnevnDommer"); }, t: "Utnevn dommer etter innstilling", p: "§ 90",
      relevant: pågår },
    { n: "avgjør", lag: function () { return H("avgjørSak"); }, t: "Avgjør saken", p: "§§ 90, 95",
      relevant: pågår },
    { n: "riksrett", lag: function () { return H("anleggRiksrett", true, true); }, t: "Anlegg riksrettssak mot en statsråd", p: "§ 86",
      relevant: function () { return false; } },
    { n: "riksrettSlutt", lag: function () { return H("avsluttRiksrett"); }, t: "Avslutt riksrettssaken", p: "§ 86",
      relevant: function (s) { return s.domstol.riksrettAnlagt; } },
    { n: "ed", lag: function () { return H("avleggEd"); }, t: "Avlegg kongeeden", p: "§§ 9, 44",
      relevant: function (s) { return K.kreverEd(s.konge) || !s.konge.myndig; } },
    { n: "innkallRåd", lag: function () { return H("innkallStortingetVedDød", false); }, t: "Statsrådet innkaller Stortinget straks", p: "§§ 39, 40",
      relevant: function (s) { return !s.konge.myndig; } },
    { n: "innkallHR", lag: function () { return H("innkallStortingetVedDød", true); }, t: "Høyesterett innkaller Stortinget", p: "§ 46",
      relevant: function (s) { return !s.konge.myndig; } },
    { n: "grunnlovsforslag", lag: function () { return H("fremGrunnlovsforslag"); }, t: "Fremsett grunnlovsforslag", p: "§ 121",
      relevant: function () { return false; } },
    { n: "grunnlovsvedtak", lag: function () { return H("vedtaGrunnlovsendring", 169, 113, true); }, t: "Vedta grunnlovsendringen, 113 av 169 for", p: "§§ 73, 121",
      relevant: function (s) { return s.storting.grunnlovsforslagPeriode !== null; } },
    { n: "provisorisk17", lag: function () { return H("utstedProvisorisk17", true, false, false); },
      t: "Kongen gir en provisorisk anordning om handel, toll, næring eller offentlig regulering", p: "§ 17",
      relevant: function (s) { return !s.storting.samlet; } },
    { n: "provisorisk17Lovstrid", lag: function () { return H("utstedProvisorisk17", true, true, false); },
      t: "Gi en provisorisk anordning som fraviker gjeldende lov", p: "§ 17",
      relevant: function () { return false; } },
    { n: "beredskap3", lag: function () { return H("utstedBeredskapsforskrift3", false); },
      t: "Kongen i statsråd gir en beredskapsforskrift som kan fravike vanlig lov", p: "beredskapsloven § 3",
      relevant: function (s) { return s.krise.krigEllerKrigsfare; } },
    { n: "beredskap3Grunnlov", lag: function () { return H("utstedBeredskapsforskrift3", true); },
      t: "Gi en beredskapsforskrift som fraviker Grunnloven", p: "beredskapsloven § 3",
      relevant: function () { return false; } },
    { n: "opphevKrise", lag: function () { return H("opphevKrisetiltak"); },
      t: "Stortinget opphever anordningen og beredskapsforskriften", p: "§ 17, beredskapsloven § 3",
      relevant: kriseAktiv },
    { n: "dag", lag: function () { return H("gåTilNesteDag"); }, t: "Gå til neste dag", p: "§ 95",
      relevant: function () { return true; } },
    { n: "uke", gjenta: 7, lag: function () { return H("gåTilNesteDag"); }, t: "Gå én uke frem (7 dager)", p: "§ 95",
      relevant: function () { return false; } },
    { n: "storting", lag: function () { return H("gåTilNesteStorting"); }, t: "Gå til neste storting", p: "§ 80",
      relevant: function (s) { return s.storting.sesjonAvsluttet; } }
  ];

  function etikett(k, s) { return typeof k.t === "function" ? k.t(s) : k.t; }
  function handlingerFor(k, s) {
    var h = k.lag(s), n = k.gjenta || 1, liste = [];
    for (var i = 0; i < n; i++) liste.push(h);
    return liste;
  }

  /* ---------- Tilstand på siden ---------- */

  var app = { scenario: null, start: null, steg: [], forrige: null };

  function nå() {
    return app.steg.length ? app.steg[app.steg.length - 1].etter : app.start;
  }

  function lastScenario(sc) {
    app.scenario = sc;
    app.start = JSON.parse(JSON.stringify(sc.tilstand));
    app.steg = [];
    app.forrige = null;
    tegn();
  }

  function utfør(k) {
    var før = nå(), hs = handlingerFor(k, før), etter = K.utførSti(før, hs);
    if (!etter) return;
    app.steg.push({ etikett: etikett(k, før), paragraf: k.p, organ: K.organ(hs[0]), koder: hs.map(K.kodeHandling), etter: etter });
    app.forrige = før;
    tegn(k.n);
  }

  function angre() {
    if (!app.steg.length) return;
    app.steg.pop();
    app.forrige = app.steg.length > 1 ? app.steg[app.steg.length - 2].etter : app.steg.length ? app.start : null;
    tegn();
  }

  function nullstill() {
    app.steg = [];
    app.forrige = null;
    tegn();
  }

  /* ---------- Tegning ---------- */

  function el(tag, attr, barn) {
    var e = document.createElement(tag), k;
    for (k in attr || {}) {
      if (k === "tekst") e.textContent = attr[k];
      else if (k === "html") e.innerHTML = attr[k];
      else if (k === "klasse") e.className = attr[k];
      else e.setAttribute(k, attr[k]);
    }
    (barn || []).forEach(function (b) { if (b) e.append(b); });
    return e;
  }

  function tegnScenarioer() {
    var boks = $("scenarioer");
    if (!boks.childElementCount) {
      K.SCENARIOER.forEach(function (sc) {
        var b = el("button", { type: "button", tekst: sc.navn, "data-id": sc.id });
        b.addEventListener("click", function () { lastScenario(sc); });
        boks.append(b);
      });
    }
    Array.prototype.forEach.call(boks.children, function (b) {
      b.setAttribute("aria-pressed", String(b.dataset.id === app.scenario.id));
    });
    $("scen-beskrivelse").textContent = app.scenario.beskrivelse;
  }

  function sperreGrunner(s) {
    var g = [], r = s.regjering;
    if (!K.gyldigStørrelse(r)) g.push("Statsrådet har ikke gyldig størrelse (§ 12).");
    if (!K.beslutningsdyktig(r)) g.push("Statsrådet er ikke beslutningsdyktig: " + r.møtt + " av " + r.ordinære + " er til stede (§ 27). Konstituer " + K.manglerTilBeslutning(r) + " (§ 29).");
    if (r.fratrådt) g.push("Statsrådet har fratrådt og må erstattes av et nytt (§ 12).");
    if (K.rammetAvMistillit(r)) g.push("Stortinget har vedtatt mistillit " + (r.mistillit === "samlet" ? "mot hele statsrådet" : "mot en statsråd") + ". Avskjed må søkes og innvilges (§ 15).");
    if (K.kreverEd(s.konge)) g.push(UTØVER[K.aktivUtøver(s.konge)] + " må avlegge ed før kongemakten kan utøves (§§ 9, 44).");
    if (!s.konge.myndig && !s.konge.innkaltStorting) g.push("Kongen er umyndig, og Stortinget er ikke innkalt. Statsrådet skal innkalle straks (§ 39); Høyesterett kan gjøre det etter fire uker (§ 46).");
    if (!K.erKonstituert(s.storting)) g.push("Stortinget er ikke konstituert og samlet (§§ 67, 68).");
    return g;
  }

  var STATUS = {
    livlig: { tittel: "Livlig", klasse: "ok",
      tekst: "Alle fem statsorganene fungerer. Det finnes lovlige steg videre, og ingen paragraf sperrer de vanlige oppgavene.",
      lean: ["KanNå", "HarLovligHandling"] },
    løsbarSperre: { tittel: "Løsbar sperre", klasse: "sperre",
      tekst: "En eller flere viktige handlinger er sperret akkurat nå, men en lovlig omvei finnes. Listen over lovlige handlinger viser veien videre.",
      lean: ["LøsbarSperre", "KanNå"] },
    vranglåsValg145: { tittel: "Vranglås (funn 145)", klasse: "ikke", funn: "145",
      tekst: "Stemmene er avgitt, men intet parti kvalifiserer til utjevningsmandat. Valgoppgjøret kan ikke fordele 169 mandater (§§ 57, 59), og Stortinget kan aldri konstitueres. Ingen lovlig sti fører ut, heller ikke via provisoriske anordninger (§ 17) eller beredskapsforskrifter (beredskapsloven § 3).",
      lean: ["VranglåsFor", "vranglås_av_invariant", "ingenKvalifiserer"] },
    vranglåsDommer137: { tittel: "Vranglås (funn 137)", klasse: "ikke", funn: "137",
      tekst: "Saken verserer, men ingen dommer er ledig, og innstillingen kommer ikke før fristen. Under den vide lesningen av § 90 og med fast dommertall i modellen bryter utnevnelse uten innstilling § 90 og venting § 95 — heller ikke de innebygde krisefullmaktene (§ 17, beredskapsloven § 3) løser vranglåsen i kjernen.",
      lean: ["VranglåsFor", "vranglås_av_invariant", "rimeligTidMulig"] },
    vranglåsFristBrutt: { tittel: "Vranglås (frist brutt)", klasse: "ikke",
      tekst: "Fristen for rimelig tid er allerede passert (§ 95). Saken kan ikke lenger avgjøres i tide.",
      lean: ["VranglåsFor", "kanGåTilNesteDag"] }
  };

  function tegnStatus(s) {
    var klasse = K.klassifiserTilstand(s), info = STATUS[klasse];
    var kort = el("article", { klasse: "kort status " + info.klasse });
    kort.append(el("p", { klasse: "paragraf", tekst: "Tilstandens vurdering" }));
    kort.append(el("p", { klasse: "dom", tekst: info.tittel }));
    kort.append(el("p", { klasse: "forklaring", tekst: info.tekst }));
    if (klasse === "løsbarSperre") {
      var ul = el("ul", { klasse: "grunner" });
      sperreGrunner(s).forEach(function (g) { ul.append(el("li", { tekst: g })); });
      kort.append(ul);
    }
    var lean = el("p", { klasse: "lean" });
    lean.append("Lean: ");
    info.lean.forEach(function (navn, i) {
      if (i) lean.append(", ");
      lean.append(el("code", { tekst: navn }));
    });
    kort.append(lean);
    if (info.funn) {
      kort.append(el("p", { klasse: "funnlenke", html: '<a href="funn.html#' + info.funn + '">Les funn ' + info.funn + " og beviset</a>" }));
    }
    var boks = $("tilstand-status");
    var varÅpen = Boolean(boks.querySelector("details.bevisspor") && boks.querySelector("details.bevisspor").open);
    if (window.Bevisspor) {
      var spor = window.Bevisspor.bygg("tilstand." + klasse, { åpen: varÅpen });
      if (spor) kort.append(spor);
    }
    boks.replaceChildren(kort);
  }

  /* Organkort: hver rad har en nøkkel, så vi kan utheve endrede felt. */
  function organKort(tittel, tilstand, rader, forrigeRader, ekstra) {
    var kort = el("article", { klasse: "kort organ " + tilstand.klasse });
    kort.append(el("h3", { tekst: tittel }));
    kort.append(el("p", { klasse: "dom", tekst: tilstand.dom }));
    var dl = el("dl");
    rader.forEach(function (r, i) {
      var endret = forrigeRader && forrigeRader[i][1] !== r[1];
      dl.append(el("div", { klasse: endret ? "endret" : "" }, [el("dt", { tekst: r[0] }), el("dd", { tekst: r[1] })]));
    });
    kort.append(dl);
    if (ekstra) kort.append(ekstra);
    return kort;
  }

  function organRader(s) {
    var t = s.tid, k = s.konge, r = s.regjering, st = s.storting, d = s.domstol, kr = s.krise;
    return {
      tid: [["Dag", String(t.dag)], ["Valgperiode", String(t.valgperiode.periode)], ["Storting i perioden", t.valgperiode.storting + ". storting"],
        ["Startdato", t.dato.dag + ". " + MÅNEDER[t.dato.måned - 1] + " " + t.dato.år]],
      konge: [["Utøver kongemakten", UTØVER[K.aktivUtøver(k)]], ["Myndig", jaNei(k.myndig)], ["Ed avlagt", jaNei(k.edAvlagt)],
        ["Syk / utenlands", jaNei(k.syk) + " / " + jaNei(k.utenlands)], ["Stortinget innkalt", jaNei(k.innkaltStorting)],
        ["Dager siden tronskiftet", String(k.dagerSidenDød)]],
      regjering: [["Medlemmer", String(r.ordinære)], ["Til stede", String(r.møtt)], ["Statsministre", String(r.statsministre)],
        ["Lovlig forfall", jaNei(r.lovligForfall)], ["Mistillit", tekstMistillit(r.mistillit)], ["Avskjed søkt", jaNei(r.avskjedSøkt)],
        ["Fratrådt", jaNei(r.fratrådt)], ["Krig eller krigsfare", jaNei(kr.krigEllerKrigsfare)],
        ["Provisorisk anordning (§ 17)", kr.provisorisk17Aktiv ? "I kraft" : "Ingen"],
        ["Beredskapsforskrift (§ 3)", kr.beredskap3Aktiv ? "I kraft" : "Ingen"]],
      storting: [["Valg", tekstValg(st.valg)], ["Samlet", jaNei(st.samlet)], ["Sesjon avsluttet", jaNei(st.sesjonAvsluttet)],
        ["Til stede", String(st.tilStede)],
        ["Grunnlovsforslag", st.grunnlovsforslagPeriode === null ? "Ingen" : "Fremsatt i periode " + st.grunnlovsforslagPeriode]],
      lov: [["Status", tekstLov(s.lov)]],
      domstol: [["Høyesterett", d.høyesterettAntall + " dommere"], ["Ledige dommere", String(d.ledigeDommere)],
        ["Innstilling", d.innstillingKlar === null ? "Foreligger ikke" : "Klar dag " + d.innstillingKlar],
        ["Sak", tekstSak(d.aktivSak)], ["Riksrettssak", d.riksrettAnlagt ? "Anlagt" : "Ingen"]]
    };
  }

  var LOVTRINN = [["foreslått", "Forslag"], ["førsteVedtak", "Vedtak"], ["forelagt", "Forelagt"], ["lov", "Lov"]];
  function lovStige(l) {
    var nivå = { ingenSak: -1, foreslått: 0, førsteVedtak: 1, forelagt: 2, returnert: 2, lovMedSanksjon: 3, lovUtenSanksjon79: 3, forkastet: 2 }[l.type];
    var ol = el("ol", { klasse: "lovstige", "aria-label": "Lovgangens trinn" });
    LOVTRINN.forEach(function (t, i) {
      var li = el("li", { tekst: t[1] });
      if (i < nivå || (i === nivå && l.type !== "forkastet" && l.type !== "returnert")) li.className = "nådd";
      if (i === nivå) li.setAttribute("aria-current", "step");
      ol.append(li);
    });
    return ol;
  }

  function tegnOrganer(s, forrige) {
    var r = organRader(s), f = forrige ? organRader(forrige) : null, kl = K.klassifiserTilstand(s);
    var reg = s.regjering, st = s.storting, d = s.domstol;
    var kongeOk = !K.kreverEd(s.konge) && (s.konge.myndig || s.konge.innkaltStorting);
    var domstolLås = kl === "vranglåsDommer137" || kl === "vranglåsFristBrutt";
    var lovKlasse = K.erLov(s.lov) ? "ok" : s.lov.type === "forkastet" ? "ikke" : "info";
    var stortingDom = K.erKonstituert(st) ? (st.sesjonAvsluttet ? "Sesjonen er avsluttet" : "Konstituert og samlet")
      : kl === "vranglåsValg145" ? "Kan aldri konstitueres" : "Ikke konstituert";
    var kort = [
      organKort("Klokken", { klasse: "info", dom: "Dag " + s.tid.dag }, r.tid, f && f.tid),
      organKort("Kongen", { klasse: kongeOk ? "ok" : "ikke",
        dom: K.kreverEd(s.konge) ? "Må avlegge ed" : !s.konge.myndig && !s.konge.innkaltStorting ? "Umyndig, Stortinget ikke innkalt"
          : !s.konge.myndig ? "Umyndig, Stortinget innkalt" : "Utøver kongemakten" }, r.konge, f && f.konge),
      organKort("Statsrådet", { klasse: K.fungerende(reg) ? "ok" : "ikke",
        dom: K.fungerende(reg) ? (kriseAktiv(s) ? "Fungerer, krisetiltak i kraft" : "Fungerer") : reg.fratrådt ? "Har fratrådt" : K.rammetAvMistillit(reg) ? "Rammet av mistillit"
          : !K.gyldigStørrelse(reg) ? "For få medlemmer" : "Ikke beslutningsdyktig" }, r.regjering, f && f.regjering),
      organKort("Stortinget", { klasse: K.erKonstituert(st) ? "ok" : "ikke", dom: stortingDom }, r.storting, f && f.storting),
      organKort("Lovgangen", { klasse: lovKlasse, dom: tekstLov(s.lov) }, r.lov, f && f.lov, lovStige(s.lov)),
      organKort("Domstolene og Riksretten", { klasse: domstolLås || !K.gyldigHøyesterett(d) ? "ikke" : "ok",
        dom: domstolLås ? "Saken kan ikke avgjøres i tide" : d.aktivSak.type === "pågående" ? "Sak verserer" : "Ingen frist løper" },
        r.domstol, f && f.domstol)
    ];
    $("organer").replaceChildren.apply($("organer"), kort);
  }

  function tegnHandlinger(s, fokus) {
    var lovlige = [], sentrale = [], øvrige = [];
    KATALOG.forEach(function (k) {
      var hs = handlingerFor(k, s);
      if (K.utførSti(s, hs)) lovlige.push(k);
      else if (!k.gjenta) (k.relevant(s) ? sentrale : øvrige).push({ k: k, grunner: K.sperregrunner(s, hs[0]) });
    });

    var boks = $("handlinger");
    var lovligDel = el("div", { klasse: "gruppe lovlige" }, [el("h3", { tekst: "Lovlige handlinger nå (" + lovlige.length + ")" })]);
    if (lovlige.length) {
      var ul = el("ul", { klasse: "handlingsliste" });
      lovlige.forEach(function (k) {
        var hs = handlingerFor(k, s);
        var b = el("button", { type: "button", "data-n": k.n }, [
          el("span", { klasse: "h-navn", tekst: etikett(k, s) }),
          el("span", { klasse: "h-meta", tekst: ORGAN[K.organ(hs[0])] + " · " + k.p })
        ]);
        b.addEventListener("click", function () { utfør(k); });
        ul.append(el("li", {}, [b]));
      });
      lovligDel.append(ul);
    } else {
      lovligDel.append(el("p", { klasse: "tom", tekst: "Ingen handling i katalogen er lovlig. Maskinen står fast." }));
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

    var sperretDel = el("div", { klasse: "gruppe sperrede" }, [el("h3", { tekst: "Sperrede handlinger" })]);
    if (sentrale.length) sperretDel.append(sperretListe(sentrale));
    else sperretDel.append(el("p", { klasse: "tom", tekst: "Ingen sentrale handlinger er sperret i denne tilstanden." }));
    if (øvrige.length) {
      var det = el("details", {}, [el("summary", { tekst: "Vis alle andre sperrede handlinger (" + øvrige.length + ")" }), sperretListe(øvrige)]);
      sperretDel.append(det);
    }
    boks.replaceChildren(lovligDel, sperretDel);

    if (fokus) {
      var mål = boks.querySelector('button[data-n="' + fokus + '"]') || boks.querySelector(".lovlige button");
      (mål || $("handlinger-tittel")).focus();
    }
  }

  function tegnSti() {
    var boks = $("sti");
    if (!app.steg.length) {
      boks.replaceChildren(el("p", { klasse: "tom", tekst: "Ingen steg ennå. Velg en lovlig handling for å starte stien." }));
    } else {
      var ol = el("ol", { klasse: "stiliste" });
      app.steg.forEach(function (st) {
        var kl = K.klassifiserTilstand(st.etter);
        ol.append(el("li", {}, [
          el("span", { klasse: "s-tekst" }, [el("b", { tekst: st.etikett }), el("span", { klasse: "h-meta", tekst: " · " + ORGAN[st.organ] + " · " + st.paragraf })]),
          el("code", { klasse: "s-kode", tekst: st.koder.length > 1 ? st.koder[0] + " ×" + st.koder.length : st.koder[0] }),
          el("span", { klasse: "merke " + STATUS[kl].klasse, tekst: STATUS[kl].tittel })
        ]));
      });
      boks.replaceChildren(ol);
    }
    $("angre").disabled = !app.steg.length;
    $("nullstill").disabled = !app.steg.length;
  }

  function tegn(fokus) {
    var s = nå();
    tegnScenarioer();
    tegnStatus(s);
    tegnOrganer(s, app.forrige);
    tegnHandlinger(s, fokus);
    tegnSti();
  }

  function medFokus(f) {
    return function () { f(); if (document.activeElement === document.body || document.activeElement.disabled) $("handlinger-tittel").focus(); };
  }
  $("angre").addEventListener("click", medFokus(angre));
  $("nullstill").addEventListener("click", medFokus(nullstill));
  lastScenario(K.SCENARIOER[0]);
})();
