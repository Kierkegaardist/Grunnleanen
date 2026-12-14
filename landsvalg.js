/* Landsvalget: hele stortingsvalget med 169 mandater i 19 valgdistrikter.
   Bare grensesnitt. Alle avgjørelser tas av beregnLandsvalg i landsvalgregler.js, og
   distriktene og scenarioene kommer fra landsvalg-data.js. Denne filen lar deg endre
   partiene og viser svaret. Alle klasser denne filen lager, har forstavelsen lands-,
   bortsett fra de felles klassene fra stil.css og valg.css (kort, dom, hjelp, tabell-rull …). */
(function () {
  "use strict";

  var $ = function (id) { return document.getElementById(id); };
  var rot = $("panel-landsvalg");
  var eks = $("eks-landsvalg"), statusBoks = $("lands-status"), kontroller = $("lands-kontroller"),
    mandatBoks = $("lands-mandater"), omregningBoks = $("lands-omregning"), distriktBoks = $("lands-distrikter");
  if (!rot || !eks || !statusBoks || !kontroller || !mandatBoks || !omregningBoks || !distriktBoks) return;

  /* Dataene er deklarert med const og ligger derfor ikke på window. Vi leser navnene direkte. */
  function hentDistrikter() {
    return typeof VALGDISTRIKTER !== "undefined" ? VALGDISTRIKTER : window.VALGDISTRIKTER;
  }
  function hentScenarioer() {
    return typeof LANDSVALG_SCENARIOER !== "undefined" ? LANDSVALG_SCENARIOER : window.LANDSVALG_SCENARIOER;
  }
  function hentBeregning() {
    return typeof beregnLandsvalg !== "undefined" ? beregnLandsvalg : window.beregnLandsvalg;
  }

  var tall = new Intl.NumberFormat("nb-NO");
  var prosent = new Intl.NumberFormat("nb-NO", { minimumFractionDigits: 1, maximumFractionDigits: 2 });
  var kvotient = new Intl.NumberFormat("nb-NO", { minimumFractionDigits: 4, maximumFractionDigits: 4 });
  var prosent2 = new Intl.NumberFormat("nb-NO", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  var promilleTekst = new Intl.NumberFormat("nb-NO", { minimumFractionDigits: 1, maximumFractionDigits: 1 });

  var MAKS_FAKTOR = 1000;  // tallfeltet: 0–1000 % av scenarioets stemmer
  var MAKS_GLIDER = 300;   // glideren: 0–300 %
  var KOMPAKT_FRA = 11;    // fra så mange partier skjules de siste radene bak en knapp
  var VIS_FØRST = 9;
  // Sperregrensen i promille: 40 = 4 % er gjeldende § 59 tredje ledd; glideren går fra 2 til 6 %.
  var STANDARD_SPERRE = 40, MIN_SPERRE = 20, MAKS_SPERRE = 60;
  var SPERRE_VALG = [
    [20, "2 %"],
    [30, "3 %"],
    [40, "4 % (§ 59)"],
    [50, "5 % (Dok. 12:27)"],
    [60, "6 %"]
  ];
  // Fargetoner for de første partiene; resten spres med den gylne vinkelen.
  var NYANSER = [212, 4, 148, 278, 36, 188, 328, 88, 250, 18];

  /* ---------- Små hjelpere ---------- */

  function el(tag, klasse, tekst) {
    var e = document.createElement(tag);
    if (klasse) e.className = klasse;
    if (tekst != null) e.textContent = tekst;
    return e;
  }
  function tøm(boks) { while (boks.firstChild) boks.removeChild(boks.firstChild); }
  function sum(liste) { return (liste || []).reduce(function (a, b) { return a + (Number(b) || 0); }, 0); }
  function flertall(n, en, flere) { return n === 1 ? en : flere; }
  function navnListe(navn) {
    if (navn.length <= 1) return navn.join("");
    return navn.slice(0, -1).join(", ") + " og " + navn[navn.length - 1];
  }

  /* Sperregrensen som tekst: «4 %» for gjeldende regel, ellers med én desimal («5,0 %»). */
  function sperreProsent(promille) { return promilleTekst.format(promille / 10) + " %"; }
  function erKontrafaktisk() { return tilstand.sperrePromille !== STANDARD_SPERRE; }
  function sperreTekst() { return erKontrafaktisk() ? sperreProsent(tilstand.sperrePromille) : "4 %"; }

  function kort(klasse, hjemmel, navn, dom, tekst) {
    var a = el("article", "kort " + klasse);
    a.appendChild(el("p", "paragraf", hjemmel));
    a.appendChild(el("h3", null, navn));
    a.appendChild(el("p", "dom", dom));
    (Array.isArray(tekst) ? tekst : [tekst]).forEach(function (t) {
      if (t) a.appendChild(el("p", "forklaring", t));
    });
    return a;
  }

  function farge(i) {
    var grunn = i < NYANSER.length;
    var h = grunn ? NYANSER[i] : Math.round((i * 137.508 + 23) % 360);
    var lys = grunn ? "var(--lands-lys)" : "calc(var(--lands-lys) " + (i % 2 ? "+ 7%" : "- 7%") + ")";
    return "hsl(" + h + " var(--lands-mettet) " + lys + ")";
  }
  function merke(i) {
    var m = el("span", "lands-merke");
    m.style.setProperty("--lands-farge", farge(i));
    m.setAttribute("aria-hidden", "true");
    return m;
  }
  function partiNavn(i, navn) {
    var s = el("span", "lands-partinavn");
    s.appendChild(merke(i));
    s.appendChild(document.createTextNode(navn));
    return s;
  }
  function lapp(klasse, tekst) { return el("span", "lands-lapp " + klasse, tekst); }

  function th(tekst, klasse, scope) {
    var c = el("th", klasse || null, tekst);
    c.scope = scope || "col";
    return c;
  }
  function td(innhold, klasse) {
    var c = el("td", klasse || null);
    if (innhold == null) return c;
    if (typeof innhold === "string" || typeof innhold === "number") c.textContent = String(innhold);
    else c.appendChild(innhold);
    return c;
  }
  function tabellRull(etikett, tabell) {
    var rull = el("div", "tabell-rull lands-rull");
    rull.setAttribute("tabindex", "0");
    rull.setAttribute("role", "region");
    rull.setAttribute("aria-label", etikett);
    rull.appendChild(tabell);
    return rull;
  }
  function tabell(bildetekst, kolonner) {
    var t = el("table", "lands-tabell");
    if (bildetekst) t.appendChild(el("caption", null, bildetekst));
    var hode = el("thead"), rad = el("tr");
    kolonner.forEach(function (k) { rad.appendChild(th(k[0], k[1])); });
    hode.appendChild(rad);
    t.appendChild(hode);
    return t;
  }

  /* ---------- Data og reserveløsning ---------- */

  var distrikter = hentDistrikter(), scenarioer = hentScenarioer();
  var mangler = [];
  if (!Array.isArray(distrikter) || !distrikter.length) mangler.push("VALGDISTRIKTER");
  if (!Array.isArray(scenarioer) || !scenarioer.length) mangler.push("LANDSVALG_SCENARIOER");
  if (typeof hentBeregning() !== "function") mangler.push("beregnLandsvalg");
  if (mangler.length) {
    statusBoks.appendChild(kort("ikke", "Feil", "Mangler regel", "Landsvalget kan ikke vises", [
      "Finner ikke " + navnListe(mangler) + ".",
      "Legg landsvalg-data.js og landsvalgregler.js i samme mappe som denne siden, og last dem før landsvalg.js."
    ]));
    return;
  }
  scenarioer = scenarioer.filter(function (s) { return s && Array.isArray(s.partier) && s.partier.length; });

  var D = distrikter.length;
  var DISTRIKTSETER = distrikter.map(function (d) { return Number(d.seter); });
  var MANDATER = sum(DISTRIKTSETER);              // 169 etter § 57
  var FLERTALL = Math.floor(MANDATER / 2) + 1;    // 85

  function aktivDistriktSeter() {
    var s = tilstand.scenario;
    return s && Array.isArray(s.distriktSeter) && s.distriktSeter.length === D
      ? s.distriktSeter.map(Number)
      : DISTRIKTSETER;
  }

  function stemmerMedOffisielt(s, r) {
    if (!s || !s.offisiell || !s.offisielt || !r || r.status !== "ok") return false;
    var off = s.offisielt;
    if (!Array.isArray(off.direktePerParti) || !Array.isArray(off.utjevningskvoter) || !Array.isArray(off.utjevningPerDistrikt)) return false;
    for (var i = 0; i < off.direktePerParti.length; i++) {
      if (r.direktePerParti[i] !== off.direktePerParti[i]) return false;
      if (r.utjevningskvoter[i] !== off.utjevningskvoter[i]) return false;
    }
    for (var d = 0; d < D; d++) {
      var u = r.utjevningPerDistrikt[d];
      if (!u || u.parti !== off.utjevningPerDistrikt[d]) return false;
    }
    return true;
  }

  var tilstand = {
    scenario: null,
    partier: [],
    rader: [],
    visAlle: false,
    endret: false,            // partienes stemmer eller vilkår er endret
    sperrePromille: STANDARD_SPERRE,
    sorterEtterTildeling: false
  };

  /* ---------- Partiene i arbeid ---------- */

  function lagParti(p) {
    var grunn = (Array.isArray(p.stemmer) ? p.stemmer : []).slice(0, D).map(function (v) {
      v = Number(v);
      return Number.isFinite(v) && v > 0 ? Math.round(v) : 0;
    });
    while (grunn.length < D) grunn.push(0);
    return {
      navn: String(p.navn),
      registrert: !!p.registrert,
      alleDistrikter: !!p.alleDistrikter,
      opprinneligAlle: !!p.alleDistrikter,
      grunn: grunn,          // scenarioets stemmer per distrikt
      faktor: 100,           // prosent av scenarioets stemmer
      utenDistrikt: null     // distriktet partiet trekker listen fra når «Alle distrikter» krysses av
    };
  }

  /* Stemmene som sendes til beregnLandsvalg. */
  function stemmerFor(p) {
    return p.grunn.map(function (v, d) {
      return d === p.utenDistrikt ? 0 : Math.round(v * p.faktor / 100);
    });
  }

  /* Uten liste i alle distrikter: partiet trekker listen der det står svakest (minst stemmer). */
  function settAlleDistrikter(p, på) {
    p.alleDistrikter = på;
    p.utenDistrikt = null;
    if (!på && p.opprinneligAlle) {
      var svakest = D - 1;
      for (var d = D - 1; d >= 0; d--) if (p.grunn[d] < p.grunn[svakest]) svakest = d;
      p.utenDistrikt = svakest;
    }
  }

  function distriktTekst(p) {
    var null0 = [];
    var st = stemmerFor(p);
    for (var d = 0; d < D; d++) if (st[d] === 0) null0.push(distrikter[d].navn);
    if (p.alleDistrikter) {
      return "Liste i alle " + D + " distrikter" +
        (null0.length ? " (0 stemmer i " + navnListe(null0.slice(0, 3)) + (null0.length > 3 ? " m.fl." : "") + ")" : "");
    }
    if (p.utenDistrikt !== null) return "Uten liste i " + distrikter[p.utenDistrikt].navn + " (svakeste distrikt)";
    if (null0.length) return "Uten liste i " + navnListe(null0.slice(0, 3)) + (null0.length > 3 ? " m.fl." : "");
    return "Mangler liste i minst ett distrikt";
  }

  /* ---------- Kontrollene ---------- */

  var endretMerke, visAlleKnapp, partiliste;

  function avkryssing(tekst, verdi, i, felt) {
    var l = el("label", "valg lands-valg");
    var inp = el("input");
    inp.type = "checkbox";
    inp.checked = verdi;
    inp.setAttribute("data-parti", String(i));
    inp.setAttribute("data-felt", felt);
    l.appendChild(inp);
    l.appendChild(document.createTextNode(" " + tekst));
    return { label: l, input: inp };
  }

  function byggRad(p, i) {
    var id = "lands-p" + i;
    var rad = el("div", "lands-parti");
    rad.setAttribute("role", "group");
    rad.setAttribute("aria-labelledby", id + "-navn");
    rad.style.setProperty("--lands-farge", farge(i));

    var hode = el("div", "lands-parti-hode");
    var navn = el("span", "lands-parti-navn");
    navn.id = id + "-navn";
    navn.appendChild(merke(i));
    navn.appendChild(document.createTextNode(p.navn));
    var info = el("span", "lands-parti-info");
    hode.appendChild(navn);
    hode.appendChild(info);

    var valg = el("div", "lands-parti-valg");
    var reg = avkryssing("Registrert", p.registrert, i, "registrert");
    var alle = avkryssing("Alle " + D + " distrikter", p.alleDistrikter, i, "alle");
    valg.appendChild(reg.label);
    valg.appendChild(alle.label);

    var skala = el("div", "lands-skala");
    var lab = el("label", null, "Stemmer");
    lab.htmlFor = id + "-faktor";
    var glider = el("input");
    glider.type = "range";
    glider.min = "0"; glider.max = String(MAKS_GLIDER); glider.step = "1";
    glider.value = String(Math.min(p.faktor, MAKS_GLIDER));
    glider.setAttribute("aria-label", p.navn + ": stemmer i prosent av scenarioet");
    glider.setAttribute("data-parti", String(i));
    glider.setAttribute("data-felt", "glider");
    var felt = el("input");
    felt.type = "number";
    felt.id = id + "-faktor";
    felt.min = "0"; felt.max = String(MAKS_FAKTOR); felt.step = "1";
    felt.inputMode = "numeric";
    felt.value = String(p.faktor);
    felt.setAttribute("data-parti", String(i));
    felt.setAttribute("data-felt", "faktor");
    felt.setAttribute("aria-describedby", "lands-skala-hjelp");
    var enhet = el("span", "lands-enhet", "%");
    enhet.setAttribute("aria-hidden", "true");
    skala.appendChild(lab);
    skala.appendChild(glider);
    skala.appendChild(felt);
    skala.appendChild(enhet);
    valg.appendChild(skala);

    var dist = el("p", "lands-parti-dist");

    rad.appendChild(hode);
    rad.appendChild(valg);
    rad.appendChild(dist);
    return { rad: rad, info: info, dist: dist, glider: glider, felt: felt, alle: alle.input };
  }

  function visRader() {
    var kompakt = tilstand.partier.length >= KOMPAKT_FRA;
    tilstand.rader.forEach(function (r, i) { r.rad.hidden = kompakt && !tilstand.visAlle && i >= VIS_FØRST; });
    if (visAlleKnapp) {
      visAlleKnapp.hidden = !kompakt;
      visAlleKnapp.setAttribute("aria-expanded", tilstand.visAlle ? "true" : "false");
      visAlleKnapp.textContent = tilstand.visAlle
        ? "Vis bare de " + VIS_FØRST + " første"
        : "Vis alle " + tilstand.partier.length + " partier";
    }
  }

  function byggKontroller() {
    tøm(kontroller);
    var s = tilstand.scenario;

    kontroller.appendChild(el("h3", "lands-overskrift", "Partiene"));
    if (s.beskrivelse) kontroller.appendChild(el("p", "hjelp lands-beskrivelse", s.beskrivelse));
    if (s.offisiell && s.kilde) {
      var kildeP = el("p", "hjelp lands-kilde");
      kildeP.appendChild(el("b", null, "Kilde: "));
      var a = el("a", null, s.kilde.tekst);
      a.href = s.kilde.url;
      a.rel = "noopener";
      kildeP.appendChild(a);
      var blanke = s.kilde.blankeStemmer == null
        ? "blanke stemmer oppgis ikke separat i " + s.aar + "-API-et"
        : tall.format(s.kilde.blankeStemmer) + " blanke holdes utenfor";
      kildeP.appendChild(document.createTextNode(" · " + tall.format(s.kilde.godkjentePartistemmer) +
        " godkjente partistemmer (" + blanke + ") · "));
      var jsonA = el("a", null, "valgdata_2009_2025.json");
      jsonA.href = "grunnlag/kilder/valgdata_2009_2025.json";
      kildeP.appendChild(jsonA);
      kontroller.appendChild(kildeP);
    }

    var verktøy = el("div", "lands-verktoy");
    var nullstill = el("button", "lands-nullstill", "Tilbakestill scenarioet");
    nullstill.type = "button";
    nullstill.addEventListener("click", function () {
      lastScenario(tilstand.scenario);
      var ny = kontroller.querySelector(".lands-nullstill");
      if (ny) ny.focus();
    });
    endretMerke = el("span", "lands-endret", "Endret");
    endretMerke.hidden = true;
    verktøy.appendChild(nullstill);
    verktøy.appendChild(endretMerke);
    kontroller.appendChild(verktøy);

    kontroller.appendChild(byggSperreBoks());

    var hjelp = el("p", "hjelp", "Kryss av og skru på stemmene, og alt nedenfor regnes ut på nytt med en gang. " +
      "Stemmene skaleres likt i alle " + D + " distrikter: 100 % er scenarioet, 0 % fjerner partiet. " +
      "Fjerner du krysset for «Alle " + D + " distrikter», trekker partiet listen i distriktet der det står svakest.");
    hjelp.id = "lands-skala-hjelp";
    kontroller.appendChild(hjelp);

    partiliste = el("div", "lands-partiliste");
    partiliste.id = "lands-partiliste";
    tilstand.rader = tilstand.partier.map(function (p, i) {
      var r = byggRad(p, i);
      partiliste.appendChild(r.rad);
      return r;
    });
    kontroller.appendChild(partiliste);

    visAlleKnapp = el("button", "lands-visalle");
    visAlleKnapp.type = "button";
    visAlleKnapp.setAttribute("aria-controls", "lands-partiliste");
    visAlleKnapp.addEventListener("click", function () {
      tilstand.visAlle = !tilstand.visAlle;
      visRader();
      if (tilstand.visAlle && tilstand.rader[VIS_FØRST]) tilstand.rader[VIS_FØRST].felt.focus();
    });
    kontroller.appendChild(visAlleKnapp);
    visRader();
  }

  /* ---------- Sperregrensen (kontrafaktisk § 59 tredje ledd) ---------- */

  var sperre = null;  // { glider, verdi, merke, knapper, diff }

  function byggSperreBoks() {
    var boks = el("div", "lands-sperre-boks");
    boks.id = "lands-sperre-boks";
    boks.setAttribute("role", "group");
    boks.setAttribute("aria-labelledby", "lands-sperre-tittel");

    var hode = el("div", "lands-sperre-hode");
    var tittel = el("label", "lands-sperre-tittel", "Sperregrense for utjevningsmandater");
    tittel.id = "lands-sperre-tittel";
    tittel.htmlFor = "lands-sperre-glider";
    var verdi = el("output", "lands-sperre-verdi", sperreProsent(STANDARD_SPERRE));
    verdi.id = "lands-sperre-verdi";
    verdi.setAttribute("for", "lands-sperre-glider");
    var merkeEl = el("span", "lands-sperre-merke");
    merkeEl.id = "lands-sperre-merke";
    hode.appendChild(tittel);
    hode.appendChild(verdi);
    hode.appendChild(merkeEl);
    boks.appendChild(hode);

    var glider = el("input", "lands-sperre-glider");
    glider.type = "range";
    glider.id = "lands-sperre-glider";
    glider.min = String(MIN_SPERRE); glider.max = String(MAKS_SPERRE); glider.step = "1";
    glider.value = String(STANDARD_SPERRE);
    glider.setAttribute("list", "lands-sperre-merker");
    glider.setAttribute("aria-describedby", "lands-sperre-note");
    var merker = el("datalist");
    merker.id = "lands-sperre-merker";
    var skala = el("div", "lands-sperre-skala");
    skala.setAttribute("aria-hidden", "true");
    for (var v = MIN_SPERRE; v <= MAKS_SPERRE; v += 10) {
      var opt = el("option");
      opt.value = String(v);
      merker.appendChild(opt);
      var strek = el("span", v === STANDARD_SPERRE ? "lands-sperre-gjeldende" : null, (v / 10) + "\u00a0%");
      strek.style.setProperty("--pos", String((v - MIN_SPERRE) / (MAKS_SPERRE - MIN_SPERRE)));
      skala.appendChild(strek);
    }
    boks.appendChild(glider);
    boks.appendChild(merker);
    boks.appendChild(skala);

    var knapper = el("div", "lands-sperre-knapper");
    knapper.id = "lands-sperre-knapper";
    knapper.setAttribute("role", "group");
    knapper.setAttribute("aria-label", "Hurtigvalg for sperregrensen");
    SPERRE_VALG.forEach(function (sv) {
      var b = el("button", null, sv[1]);
      b.type = "button";
      b.setAttribute("data-sperre", String(sv[0]));
      b.setAttribute("aria-pressed", sv[0] === STANDARD_SPERRE ? "true" : "false");
      b.addEventListener("click", function () { settSperre(sv[0]); });
      knapper.appendChild(b);
    });
    boks.appendChild(knapper);

    var note = el("p", "hjelp lands-sperre-note");
    note.id = "lands-sperre-note";
    note.appendChild(document.createTextNode("Gjeldende Grunnloven §\u00a059 tredje ledd fastsetter 4,0\u00a0%. " +
      "Valglovutvalget vurderte 3\u00a0%, 4\u00a0% og 5\u00a0% i "));
    note.appendChild(el("i", null, "NOU 2020: 6 Frie og hemmelige valg — Ny valglov"));
    note.appendChild(document.createTextNode(", og Dokument 12:27 (2023–2024) foreslo å heve grensen til 5\u00a0%. " +
      "Andre verdier enn 4,0\u00a0% gir et kontrafaktisk oppgjør; direktemandatene påvirkes ikke."));
    boks.appendChild(note);

    var diff = el("div", "lands-sperre-diff");
    diff.id = "lands-sperre-diff";
    diff.hidden = true;
    boks.appendChild(diff);

    glider.addEventListener("input", function () {
      var n = Number(glider.value);
      if (Number.isInteger(n) && n >= MIN_SPERRE && n <= MAKS_SPERRE) settSperre(n);
    });

    sperre = { glider: glider, verdi: verdi, merke: merkeEl, knapper: knapper, diff: diff };
    visSperre();
    return boks;
  }

  function visSperre() {
    if (!sperre) return;
    var pm = tilstand.sperrePromille, tekst = sperreProsent(pm), kontra = erKontrafaktisk();
    if (sperre.glider.value !== String(pm)) sperre.glider.value = String(pm);
    sperre.glider.setAttribute("aria-valuetext", tekst + (kontra ? ", kontrafaktisk" : ", gjeldende § 59"));
    sperre.verdi.textContent = tekst;
    sperre.merke.textContent = kontra ? "Kontrafaktisk (avviker fra § 59)" : "Gjeldende § 59";
    sperre.merke.classList.toggle("lands-sperre-kontra", kontra);
    sperre.glider.closest(".lands-sperre-boks").classList.toggle("lands-sperre-aktiv", kontra);
    var bs = sperre.knapper.querySelectorAll("button");
    for (var i = 0; i < bs.length; i++) {
      bs[i].setAttribute("aria-pressed", Number(bs[i].getAttribute("data-sperre")) === pm ? "true" : "false");
    }
  }

  function settSperre(promille) {
    if (promille === tilstand.sperrePromille) return;
    tilstand.sperrePromille = promille;
    visSperre();
    oppdater();
  }

  /* Sammenligner mandatene ved valgt sperregrense med gjeldende 4,0 % for de samme stemmene. */
  function visSperreDiff(svar) {
    if (!sperre) return;
    var boks = sperre.diff;
    tøm(boks);
    if (!erKontrafaktisk() || svar.feil) { boks.hidden = true; return; }
    var grunn = beregn(STANDARD_SPERRE);
    if (grunn.feil) { boks.hidden = true; return; }
    boks.hidden = false;
    var r = svar.r, b = grunn.r, partier = tilstand.partier;
    var nå = sperreProsent(tilstand.sperrePromille), før = sperreProsent(STANDARD_SPERRE);

    boks.appendChild(el("p", "lands-sperre-diff-tittel", "Ved " + nå + " sammenlignet med " + før + " (gjeldende § 59)"));

    var inn = [], ut = [];
    partier.forEach(function (p, i) {
      var andel = r.totaltStemmer ? r.landsStemmer[i] / r.totaltStemmer : 0;
      var t = p.navn + " (" + prosent2.format(100 * andel) + " %)";
      if (r.kvalifisert[i] && !b.kvalifisert[i]) inn.push(t);
      else if (!r.kvalifisert[i] && b.kvalifisert[i]) ut.push(t);
    });
    var grenser = el("ul", "lands-sperre-grenser");
    if (inn.length) {
      var li = el("li", "lands-diff-pluss");
      li.appendChild(el("b", null, "Inn over grensen: "));
      li.appendChild(document.createTextNode(navnListe(inn)));
      grenser.appendChild(li);
    }
    if (ut.length) {
      var li2 = el("li", "lands-diff-minus");
      li2.appendChild(el("b", null, "Under grensen: "));
      li2.appendChild(document.createTextNode(navnListe(ut)));
      grenser.appendChild(li2);
    }
    if (!inn.length && !ut.length) {
      grenser.appendChild(el("li", null, "Samme partier kvalifiserer som ved " + før + "."));
    }
    boks.appendChild(grenser);

    if (r.status === "motstrid_145" && b.status !== "motstrid_145") {
      boks.appendChild(el("p", "lands-diff-minus lands-sperre-motstrid", "Ved " + nå + " kvalifiserer ingen parti, så de " + D +
        " utjevningsmandatene kan ikke fordeles lovlig (funn 145)."));
    } else if (r.status !== "motstrid_145" && b.status === "motstrid_145") {
      boks.appendChild(el("p", "lands-diff-pluss lands-sperre-motstrid", "Ved " + før + " står de " + D +
        " utjevningsmandatene ubesatt (funn 145); ved " + nå + " kan de fordeles."));
    }

    var endringer = [];
    partier.forEach(function (p, i) {
      var fra = Number(b.totaltPerParti[i]) || 0, til = Number(r.totaltPerParti[i]) || 0;
      if (fra !== til) endringer.push({ i: i, fra: fra, til: til });
    });
    if (!endringer.length) {
      boks.appendChild(el("p", "lands-sperre-ingen", "Ingen mandatendring sammenlignet med " + før + "."));
      return;
    }
    endringer.sort(function (x, y) { return (y.til - y.fra) - (x.til - x.fra) || x.i - y.i; });
    var liste = el("ul", "lands-sperre-endringer");
    liste.setAttribute("aria-label", "Mandatendringer sammenlignet med " + før);
    endringer.forEach(function (e) {
      var d = e.til - e.fra;
      var li = el("li", d > 0 ? "lands-diff-pluss" : "lands-diff-minus");
      li.appendChild(partiNavn(e.i, partier[e.i].navn));
      li.appendChild(document.createTextNode(" "));
      li.appendChild(el("b", "lands-diff-tall", (d > 0 ? "+" : "−") + Math.abs(d)));
      li.appendChild(document.createTextNode(" "));
      li.appendChild(el("span", "lands-liten", "(" + e.fra + " → " + e.til + ")"));
      liste.appendChild(li);
    });
    boks.appendChild(liste);
  }

  function heltallFelt(inp, maks) {
    var råverdi = String(inp.value).trim(), n = Number(råverdi);
    return råverdi !== "" && Number.isInteger(n) && n >= 0 && n <= maks ? n : null;
  }

  function håndter(e) {
    var t = e.target;
    var felt = t.getAttribute && t.getAttribute("data-felt");
    if (!felt) return;
    // Avkryssingsbokser leses på change, tall og glidere på input, så hver endring regnes én gang.
    if (t.type === "checkbox" ? e.type !== "change" : e.type !== "input") return;
    var i = Number(t.getAttribute("data-parti")), p = tilstand.partier[i], r = tilstand.rader[i];
    if (!p || !r) return;

    if (felt === "registrert") p.registrert = t.checked;
    else if (felt === "alle") settAlleDistrikter(p, t.checked);
    else if (felt === "glider" || felt === "faktor") {
      var n = heltallFelt(t, felt === "glider" ? MAKS_GLIDER : MAKS_FAKTOR);
      if (felt === "faktor") t.setAttribute("aria-invalid", n === null ? "true" : "false");
      if (n === null) return;  // ugyldig tall rettes ikke i stillhet; forrige verdi gjelder
      p.faktor = n;
      if (felt === "glider") { r.felt.value = String(n); r.felt.setAttribute("aria-invalid", "false"); }
      else r.glider.value = String(Math.min(n, MAKS_GLIDER));
    } else return;

    tilstand.endret = true;
    oppdater();
  }
  kontroller.addEventListener("input", håndter);
  kontroller.addEventListener("change", håndter);

  /* ---------- Beregning ---------- */

  function beregn(sperrePromille) {
    if (sperrePromille === undefined) sperrePromille = tilstand.sperrePromille;
    var partier = tilstand.partier.map(function (p) {
      return { navn: p.navn, registrert: p.registrert, alleDistrikter: p.alleDistrikter, stemmer: stemmerFor(p) };
    });
    var totalt = sum(partier.map(function (p) { return sum(p.stemmer); }));
    if (totalt === 0) return { feil: ["Ingen partier har stemmer.", "Skru opp stemmene til minst ett parti, eller tilbakestill scenarioet."] };

    var lodd = tilstand.scenario.lodd;
    if (!Array.isArray(lodd) || lodd.length !== partier.length) lodd = undefined;
    var r;
    try {
      r = hentBeregning()({
        distriktSeter: aktivDistriktSeter(), partier: partier, lodd: lodd ? lodd.slice() : undefined,
        sperrePromille: sperrePromille
      });
    } catch (feil) {
      return { feil: ["beregnLandsvalg avviste inndataene: " + (feil && feil.message ? feil.message : String(feil))] };
    }
    if (!r || !Array.isArray(r.direktePerParti) || !Array.isArray(r.kvalifisert)) {
      return { feil: ["beregnLandsvalg ga et uventet svar."] };
    }
    return { r: r, partier: partier };
  }

  function utjevningPerParti(r, n) {
    var ut = [];
    for (var i = 0; i < n; i++) ut.push(0);
    (r.utjevningPerDistrikt || []).forEach(function (u) { if (u && ut[u.parti] != null) ut[u.parti]++; });
    return ut;
  }
  function totaltFor(r, utj, i) {
    var t = Array.isArray(r.totaltPerParti) ? Number(r.totaltPerParti[i]) : NaN;
    return Number.isFinite(t) ? t : (Number(r.direktePerParti[i]) || 0) + utj[i];
  }

  /* Hvorfor et parti er utenfor. Bare forklaring: avgjørelsen kommer fra beregnLandsvalg. */
  function grunnKode(p, andel) {
    if (!p.registrert) return "registrert";
    if (!p.alleDistrikter) return "distrikt";
    if (andel * 1000 < tilstand.sperrePromille) return "sperre";
    return "annet";
  }
  function grunnUtenfor(p, andel) {
    return {
      registrert: "ikke registrert",
      distrikt: "mangler distrikt",
      sperre: "under " + sperreTekst()
    }[grunnKode(p, andel)] || "holdes utenfor";
  }

  /* ---------- Oppdatering ---------- */

  function oppdater() {
    var svar = beregn();
    if (endretMerke) endretMerke.hidden = !(tilstand.endret || erKontrafaktisk());
    visSperreDiff(svar);
    var R = svar.r, utj = R ? utjevningPerParti(R, tilstand.partier.length) : null;

    tilstand.partier.forEach(function (p, i) {
      var r = tilstand.rader[i];
      if (!r) return;
      r.dist.textContent = distriktTekst(p);
      r.dist.classList.toggle("lands-advarsel", !p.alleDistrikter);
      if (svar.feil) { r.info.textContent = "–"; return; }
      var andel = R.totaltStemmer ? R.landsStemmer[i] / R.totaltStemmer : 0;
      var m = totaltFor(R, utj, i);
      r.info.textContent = prosent.format(100 * andel) + " % · " + m + " " + flertall(m, "mandat", "mandater") +
        (R.kvalifisert[i] ? " · kvalifisert" : "");
    });

    if (svar.feil) {
      visStatus([kort("ikke", "§§ 57 og 59", "Kan ikke regne ut valget", "Rett opp partiene", svar.feil)]);
      tøm(mandatBoks); tøm(omregningBoks); tøm(distriktBoks);
      return;
    }
    visStatus(lagStatus(svar));
    visMandater(svar);
    visOmregning(svar);
    visDistrikter(svar);
  }

  /* Statusfeltet er aria-live. Det skrives bare om når teksten faktisk endres,
     så en glider som dras, ikke gir en strøm av like opplesninger. */
  function visStatus(noder) {
    var ny = el("div");
    noder.forEach(function (n) { if (n) ny.appendChild(n); });
    if (ny.textContent === statusBoks.textContent) return;
    var gammel = statusBoks.querySelector("details.bevisspor");
    var varÅpen = Boolean(gammel && gammel.open);
    tøm(statusBoks);
    while (ny.firstChild) statusBoks.appendChild(ny.firstChild);
    var nySpor = statusBoks.querySelector("details.bevisspor");
    if (nySpor && varÅpen) nySpor.open = true;
  }

  /* ---------- Status ---------- */

  function kontrafaktiskLinje() {
    return "Kontrafaktisk sperregrense: " + sperreProsent(tilstand.sperrePromille) +
      " (gjeldende Grunnloven § 59 krever 4,0 %).";
  }

  /* Hvilket Lean-spor som hører til utfallet. */
  function bevissporId(r) {
    if (erKontrafaktisk()) return "valg.lands.sperreKontrafaktisk";
    if (r.status === "motstrid_145") return "valg.lands.motstrid145";
    if (!tilstand.endret && tilstand.scenario.offisiell) return "valg.lands." + tilstand.scenario.aar;
    return "valg.lands.ok";
  }

  function lagStatus(svar) {
    var r = svar.r, partier = tilstand.partier, n = partier.length;
    var utj = utjevningPerParti(r, n);
    var direkte = sum(r.direktePerParti), utjevning = sum(utj), fordelt = direkte + utjevning;
    var kval = [];
    r.kvalifisert.forEach(function (k, i) { if (k) kval.push(partier[i].navn); });
    var ut = [];

    var størst = 0;
    for (var i = 1; i < n; i++) if (totaltFor(r, utj, i) > totaltFor(r, utj, størst)) størst = i;
    var størstM = totaltFor(r, utj, størst);
    var flertallTekst = størstM >= FLERTALL
      ? partier[størst].navn + " har rent flertall med " + størstM + " av " + MANDATER + " mandater."
      : "Ingen har rent flertall. Største parti er " + partier[størst].navn + " med " + størstM +
        " mandater; flertall krever " + FLERTALL + ".";

    if (r.status === "motstrid_145") {
      var a = el("article", "kort ikke lands-motstrid");
      a.appendChild(el("p", "paragraf", "§§ 57 og 59 · funn 145"));
      a.appendChild(el("h3", null, "Motstrid i Grunnloven"));
      a.appendChild(el("p", "dom", "De " + D + " utjevningsmandatene kan ikke besettes lovlig"));

      var grunn;
      if (!r.harKvalifisert) {
        grunn = "Intet parti oppfyller § 59 tredje ledd: registrert, liste i alle " + D +
          " valgdistrikter og minst " + sperreTekst() + " av de godkjente stemmene i hele riket" +
          (erKontrafaktisk() ? " (kontrafaktisk sperregrense)." : ".");
        // Pek på partiet som var nærmest, så det er lett å se hvorfor.
        var best = 0;
        for (var j = 1; j < n; j++) if (r.landsStemmer[j] > r.landsStemmer[best]) best = j;
        var andel = r.totaltStemmer ? r.landsStemmer[best] / r.totaltStemmer : 0;
        var setning = {
          registrert: "er ikke registrert",
          distrikt: "mangler liste i minst ett distrikt",
          sperre: "er under " + sperreTekst()
        }[grunnKode(partier[best], andel)] || "holdes utenfor";
        grunn += " Størst er " + partier[best].navn + " med " + prosent.format(100 * andel) + " %, men " + setning + ".";
      } else {
        grunn = "Ingen kvalifisert parti har færre direktemandater enn landstallet tilsier.";
      }
      a.appendChild(el("p", "forklaring", grunn));
      if (erKontrafaktisk()) a.appendChild(el("p", "forklaring lands-kontra-linje", kontrafaktiskLinje()));
      a.appendChild(el("p", "forklaring", "Plassen i hvert distrikt må likevel fylles på en av disse måtene, og hver av dem bryter en regel:"));

      var liste = el("ul", "lands-brudd");
      var brudd = [
        ["La plassen stå tom", "bryter § 57 første ledd: Stortinget skal ha " + MANDATER + " representanter."],
        ["Gjør den til et direktemandat", "bryter § 59 første ledd: én representant i hvert valgdistrikt skal ha utjevningsmandat."],
        ["Gi den til et parti som ikke er kvalifisert", "bryter § 59 tredje ledd: bare partier over sperregrensen er med i fordelingen."]
      ];
      if (r.harKvalifisert) brudd.push(["Gi den til et kvalifisert parti uten underskudd", "bryter § 59 fjerde ledd."]);
      brudd.forEach(function (b) {
        var li = el("li");
        li.appendChild(el("b", null, b[0]));
        li.appendChild(document.createTextNode(" " + b[1]));
        liste.appendChild(li);
      });
      a.appendChild(liste);
      a.appendChild(el("p", "forklaring", "Verken Grunnloven eller valgloven §§ 11-7 og 11-8 har en reserveregel. " +
        "Simulatoren velger derfor ikke, men lar plassene stå ubesatt og viser motstriden."));
      var lenke = el("p", "forklaring lands-lenke");
      var aa = el("a", null, "Se beviset i funn 145 →");
      aa.href = "funn.html#145";
      lenke.appendChild(aa);
      a.appendChild(lenke);
      ut.push(a);

      ut.push(kort("info", "§ 59 annet ledd", "Det som kan fordeles", direkte + " direktemandater fordelt", [
        tall.format(direkte) + " direktemandater er fordelt i distriktene; " + (MANDATER - fordelt) +
          " av " + MANDATER + " plasser står ubesatt i modellen.",
        flertallTekst
      ]));
      if (window.Bevisspor) ut.push(window.Bevisspor.bygg(bevissporId(r)));
      return ut;
    }

    if (r.status !== "ok") {
      ut.push(kort("ikke", "Feil", "Ukjent status", String(r.status), "beregnLandsvalg ga en status siden ikke kjenner."));
      return ut;
    }

    var helt = fordelt === MANDATER;
    var linjer = [
      direkte + " direktemandater + " + utjevning + " utjevningsmandater = " + fordelt + " mandater.",
      (helt ? "✓ " : "✗ ") + fordelt + " av " + MANDATER + " representanter er valgt (§ 57).",
      "✓ " + kval.length + " av " + n + " partier er med i fordelingen av utjevningsmandater (§ 59 tredje ledd): " +
        navnListe(kval) + ".",
      flertallTekst
    ];
    var runder = Array.isArray(r.omregninger) ? r.omregninger : [];
    if (runder.length > 1) {
      var tatt = [];
      runder.forEach(function (o) { (o.overrepresentert || []).forEach(function (p) { tatt.push(partier[p].navn); }); });
      linjer.push("Landsfordelingen ble regnet om " + (runder.length - 1) + " " + flertall(runder.length - 1, "gang", "ganger") +
        " fordi " + navnListe(tatt) + " var overrepresentert (valgloven § 11-7 femte ledd). Se trinnene nedenfor.");
    }
    if (erKontrafaktisk()) linjer.push(kontrafaktiskLinje());
    if (tilstand.scenario.offisiell) {
      if (!tilstand.endret && !erKontrafaktisk() && stemmerMedOffisielt(tilstand.scenario, r)) {
        linjer.push("✓ Kontrollert mot Valgdirektoratets offisielle " + tilstand.scenario.aar +
          "-oppgjør: alle " + direkte + " direktemandater og alle " + D + " utjevningsmandater stemmer distrikt for distrikt.");
      } else if (tilstand.endret || erKontrafaktisk()) {
        var hva = [];
        if (tilstand.endret) hva.push("tall eller vilkår er endret");
        if (erKontrafaktisk()) hva.push("sperregrensen er " + sperreProsent(tilstand.sperrePromille));
        linjer.push("Kontrafaktisk utgave av det offisielle " + tilstand.scenario.aar +
          "-valget (" + hva.join(", og ") + "). Klikk «Tilbakestill scenarioet» for å gå tilbake.");
      }
    }
    ut.push(kort(helt ? "ok" : "ikke", "§§ 57 og 59", tilstand.scenario.navn,
      helt ? MANDATER + " mandater fordelt" : "Bare " + fordelt + " av " + MANDATER + " mandater fordelt", linjer));
    if (window.Bevisspor) ut.push(window.Bevisspor.bygg(bevissporId(r)));
    return ut;
  }

  /* ---------- Mandater: bjelke, tegnforklaring og tabell ---------- */

  function visMandater(svar) {
    var r = svar.r, partier = tilstand.partier, n = partier.length;
    var utj = utjevningPerParti(r, n);
    var totalt = partier.map(function (_, i) { return totaltFor(r, utj, i); });
    var fordelt = sum(totalt), ubesatt = Math.max(0, MANDATER - fordelt);
    tøm(mandatBoks);

    mandatBoks.appendChild(el("h3", "lands-overskrift", "Mandatfordelingen"));

    // Bjelken med alle 169 plasser
    var ramme = el("div", "lands-bjelke-ramme");
    var bjelke = el("div", "lands-bjelke");
    bjelke.setAttribute("role", "img");
    var beskrivelse = [];
    totalt.forEach(function (m, i) {
      if (!m) return;
      var del = el("div", "lands-del");
      del.style.setProperty("--lands-farge", farge(i));
      del.style.width = (100 * m / MANDATER) + "%";
      del.title = partier[i].navn + ": " + m + " " + flertall(m, "mandat", "mandater");
      if (m / MANDATER >= 0.045) del.textContent = String(m);
      bjelke.appendChild(del);
      beskrivelse.push(partier[i].navn + " " + m);
    });
    if (ubesatt) {
      var tom = el("div", "lands-del lands-ubesatt", ubesatt / MANDATER >= 0.045 ? String(ubesatt) : null);
      tom.style.width = (100 * ubesatt / MANDATER) + "%";
      tom.title = "Ubesatt: " + ubesatt;
      bjelke.appendChild(tom);
      beskrivelse.push("ubesatt " + ubesatt);
    }
    bjelke.setAttribute("aria-label", "Fordeling av " + MANDATER + " mandater: " + beskrivelse.join(", ") +
      ". Flertall er " + FLERTALL + ".");
    var linje = el("div", "lands-flertall");
    linje.style.left = (100 * FLERTALL / MANDATER) + "%";
    linje.setAttribute("aria-hidden", "true");
    var linjeTekst = el("span", "lands-flertall-tekst", "Flertall " + FLERTALL);
    linjeTekst.style.left = (100 * FLERTALL / MANDATER) + "%";
    linjeTekst.setAttribute("aria-hidden", "true");
    ramme.appendChild(linjeTekst);
    ramme.appendChild(bjelke);
    ramme.appendChild(linje);
    mandatBoks.appendChild(ramme);

    // Tegnforklaring (bare partier med mandater; tabellen viser alle)
    var forklaring = el("ul", "lands-forklaring");
    forklaring.setAttribute("aria-hidden", "true");
    totalt.forEach(function (m, i) {
      if (!m) return;
      var li = el("li");
      li.appendChild(partiNavn(i, partier[i].navn));
      li.appendChild(el("b", null, String(m)));
      forklaring.appendChild(li);
    });
    if (ubesatt) {
      var li = el("li");
      li.appendChild(el("span", "lands-merke lands-ubesatt"));
      li.appendChild(document.createTextNode("Ubesatt"));
      li.appendChild(el("b", null, String(ubesatt)));
      forklaring.appendChild(li);
    }
    mandatBoks.appendChild(forklaring);

    // Tabell
    var t = tabell("Landsstemmer er summen av alle distrikter. «Kvalifisert» betyr med i fordelingen av utjevningsmandater etter § 59 tredje ledd" +
      (erKontrafaktisk() ? ", her med kontrafaktisk sperregrense " + sperreProsent(tilstand.sperrePromille) + "." : "."), [
      ["Parti", ""], ["Landsstemmer", "lands-tall"], ["Andel", "lands-tall"], ["Kvalifisert (§ 59 tredje ledd)", ""],
      ["Direkte", "lands-tall"], ["Utjevning", "lands-tall"], ["Totalt", "lands-tall"]
    ]);
    var kropp = el("tbody");
    partier.forEach(function (p, i) {
      var andel = r.totaltStemmer ? r.landsStemmer[i] / r.totaltStemmer : 0;
      var tr = el("tr");
      var navn = th(null, null, "row");
      navn.appendChild(partiNavn(i, p.navn));
      tr.appendChild(navn);
      tr.appendChild(td(tall.format(r.landsStemmer[i]), "lands-tall"));
      tr.appendChild(td(prosent.format(100 * andel) + " %", "lands-tall"));
      tr.appendChild(td(r.kvalifisert[i] ? lapp("lands-ja", "✓ Ja") : lapp("lands-nei", "✗ Nei · " + grunnUtenfor(p, andel))));
      tr.appendChild(td(String(r.direktePerParti[i]), "lands-tall"));
      tr.appendChild(td(r.status === "motstrid_145" ? "–" : String(utj[i]), "lands-tall"));
      var tot = el("td", "lands-tall");
      tot.appendChild(el("b", null, String(totalt[i])));
      tr.appendChild(tot);
      kropp.appendChild(tr);
    });
    t.appendChild(kropp);
    var fot = el("tfoot"), fr = el("tr");
    fr.appendChild(th("Sum", null, "row"));
    fr.appendChild(td(tall.format(r.totaltStemmer), "lands-tall"));
    fr.appendChild(td("100 %", "lands-tall"));
    fr.appendChild(td(r.kvalifisert.filter(Boolean).length + " av " + n));
    fr.appendChild(td(String(sum(r.direktePerParti)), "lands-tall"));
    fr.appendChild(td(r.status === "motstrid_145" ? "0 av " + D : String(sum(utj)), "lands-tall"));
    fr.appendChild(td(fordelt + " av " + MANDATER, "lands-tall"));
    fot.appendChild(fr);
    t.appendChild(fot);
    mandatBoks.appendChild(tabellRull("Tabell over mandater per parti", t));
  }

  /* ---------- Landsfordelingen etter valgloven § 11-7 ---------- */

  function visOmregning(svar) {
    var r = svar.r, partier = tilstand.partier, n = partier.length;
    var runder = Array.isArray(r.omregninger) ? r.omregninger : [];
    tøm(omregningBoks);

    omregningBoks.appendChild(el("h3", "lands-overskrift", "Landsfordelingen (valgloven § 11-7)"));
    omregningBoks.appendChild(el("p", "hjelp",
      "Utjevningsmandatene skal rette opp skjevheter fra distriktene. Først fordeles alle mandatene til de kvalifiserte partiene " +
      "som om hele landet var ett distrikt, med samme metode som i distriktene. Det gir hvert partis landstall. " +
      "Et parti får utjevningsmandater lik landstallet minus direktemandatene (§ 59 fjerde ledd). " +
      "Har et parti flere direktemandater enn landstallet, er det overrepresentert: Det beholder mandatene, men tas ut, " +
      "og fordelingen regnes på nytt for de andre (§ 11-7 femte ledd)."));

    if (!runder.length) {
      omregningBoks.appendChild(kort("info", "§ 11-7", "Ingen landsfordeling",
        "Ingen parti å regne for",
        "Intet parti er kvalifisert etter § 59 tredje ledd, så det finnes ingen å fordele utjevningsmandatene mellom."));
      return;
    }

    // Partier utenfor beregningen som likevel har direktemandater
    var utenfor = [], utenforMandater = 0;
    partier.forEach(function (p, i) {
      if (!r.kvalifisert[i] && r.direktePerParti[i] > 0) {
        utenfor.push(p.navn + " (" + r.direktePerParti[i] + ")");
        utenforMandater += r.direktePerParti[i];
      }
    });
    if (utenfor.length) {
      omregningBoks.appendChild(el("p", "forklaring",
        "Partier som ikke er kvalifisert, beholder direktemandatene sine, men holdes utenfor: " + navnListe(utenfor) +
        ". Deres " + utenforMandater + " mandater trekkes fra de " + MANDATER + " før landsfordelingen."));
    }

    if (runder.length > 1) {
      var tatt = [];
      runder.forEach(function (o) { (o.overrepresentert || []).forEach(function (p) { tatt.push(partier[p].navn); }); });
      omregningBoks.appendChild(kort("info", "§ 11-7 femte ledd", "Fordelingen ble regnet om",
        runder.length + " runder",
        navnListe(tatt) + " fikk flere direktemandater enn landstallet ga " + flertall(tatt.length, "det", "dem") +
        ". Partiet tas ut sammen med mandatene sine, og resten fordeles på nytt til ingen er overrepresentert."));
    } else {
      omregningBoks.appendChild(el("p", "forklaring", "Ingen kvalifisert parti var overrepresentert, så én runde var nok."));
    }

    var liste = el("ol", "lands-rundeliste");
    runder.forEach(function (o, k) {
      var aktive = Array.isArray(o.aktive) ? o.aktive : [];
      var over = Array.isArray(o.overrepresentert) ? o.overrepresentert : [];
      var landstall = Array.isArray(o.landstall) ? o.landstall : [];
      var sist = k === runder.length - 1;
      var nr = o.runde != null ? o.runde : k + 1;

      var li = el("li", "lands-runde" + (over.length ? " lands-har-over" : ""));
      li.appendChild(el("h4", null, "Runde " + nr + ": " + o.seterTilFordeling + " mandater mellom " +
        aktive.length + " " + flertall(aktive.length, "parti", "partier")));
      li.appendChild(el("p", "forklaring", o.seterTilFordeling + " = direktemandatene til partiene i runden (" +
        (o.seterTilFordeling - D) + ") + de " + D + " utjevningsmandatene."));

      var t = tabell(null, [
        ["Parti", ""], ["Landsstemmer", "lands-tall"], ["Direkte", "lands-tall"], ["Landstall", "lands-tall"],
        ["Differanse", "lands-tall"], ["Utfall", ""]
      ]);
      var kropp = el("tbody");
      aktive.forEach(function (p) {
        var lt = Number(landstall[p]) || 0, dir = Number(r.direktePerParti[p]) || 0, diff = lt - dir;
        var erOver = over.indexOf(p) >= 0;
        var tr = el("tr", erOver ? "lands-over" : null);
        var navn = th(null, null, "row");
        navn.appendChild(partiNavn(p, partier[p].navn));
        tr.appendChild(navn);
        tr.appendChild(td(tall.format(r.landsStemmer[p]), "lands-tall"));
        tr.appendChild(td(String(dir), "lands-tall"));
        tr.appendChild(td(String(lt), "lands-tall"));
        tr.appendChild(td((diff > 0 ? "+" : diff < 0 ? "−" : "") + Math.abs(diff), "lands-tall"));
        var utfall;
        if (erOver) utfall = lapp("lands-nei", "Overrepresentert: tas ut");
        else if (sist) utfall = lapp(diff > 0 ? "lands-ja" : "", diff > 0
          ? "+" + diff + " " + flertall(diff, "utjevningsmandat", "utjevningsmandater")
          : "Ingen utjevningsmandater");
        else utfall = lapp("", "Med videre");
        tr.appendChild(td(utfall));
        kropp.appendChild(tr);
      });
      t.appendChild(kropp);
      li.appendChild(tabellRull("Runde " + nr + " i landsfordelingen", t));

      if (over.length) {
        var fjernet = sum(over.map(function (p) { return r.direktePerParti[p]; }));
        li.appendChild(el("p", "forklaring", navnListe(over.map(function (p) {
          return partier[p].navn + " fikk " + r.direktePerParti[p] + " direktemandater, men landstallet er " + (Number(landstall[p]) || 0);
        })) + ". " + flertall(over.length, "Partiet", "Partiene") + " tas ut med " + fjernet + " " +
          flertall(fjernet, "mandat", "mandater") + ", og runde " + (nr + 1) + " fordeler " +
          (o.seterTilFordeling - fjernet) + " mandater mellom de andre."));
      } else if (sist) {
        li.appendChild(el("p", "forklaring", "Ingen er overrepresentert. Differansen er utjevningsmandatene, til sammen " +
          D + "."));
      }
      liste.appendChild(li);
    });
    omregningBoks.appendChild(liste);
  }

  /* ---------- Valgdistriktene etter valgloven § 11-8 ---------- */

  var sorterKnapp = null;

  function visDistrikter(svar) {
    var r = svar.r, partier = tilstand.partier;
    var utjevning = Array.isArray(r.utjevningPerDistrikt) ? r.utjevningPerDistrikt : [];
    var motstrid = r.status === "motstrid_145";
    var fokus = document.activeElement === sorterKnapp;
    tøm(distriktBoks);

    distriktBoks.appendChild(el("h3", "lands-overskrift", "Valgdistriktene (valgloven § 11-8)"));
    distriktBoks.appendChild(el("p", "hjelp",
      "Hvert distrikt har ett utjevningsmandat (§ 59 første ledd). Hvor partiene får sine, avgjøres slik: " +
      "Partiets stemmer i distriktet deles på neste delingstall (2 × direktemandater + 1) og vektes med distriktets " +
      "stemmer per direktemandat. Den største vektede restkvotienten i hele landet får første plass. Så er distriktet " +
      "brukt opp, og partiet har ett mandat mindre igjen, til alle " + D + " er plassert."));

    var verktøy = el("div", "lands-verktoy");
    sorterKnapp = el("button", null, "Sorter etter tildelingsrekkefølge");
    sorterKnapp.type = "button";
    sorterKnapp.setAttribute("aria-pressed", tilstand.sorterEtterTildeling ? "true" : "false");
    sorterKnapp.disabled = motstrid;
    sorterKnapp.addEventListener("click", function () {
      tilstand.sorterEtterTildeling = !tilstand.sorterEtterTildeling;
      visDistrikter(svar);
    });
    verktøy.appendChild(sorterKnapp);
    distriktBoks.appendChild(verktøy);

    var rekkefølge = [];
    for (var d = 0; d < D; d++) rekkefølge.push(d);
    if (tilstand.sorterEtterTildeling && !motstrid) {
      rekkefølge.sort(function (a, b) {
        var ua = utjevning[a], ub = utjevning[b];
        return (ua ? ua.rekkefølge : 1e9) - (ub ? ub.rekkefølge : 1e9) || a - b;
      });
    }

    var t = tabell(motstrid
      ? "Ingen utjevningsmandater kan plasseres lovlig, se funn 145."
      : "Vektet restkvotient = partiets stemmer × direktemandater i distriktet ÷ (delingstall × distriktets stemmer).", [
      ["Valgdistrikt", ""], ["Mandater i alt (§ 57)", "lands-tall"], ["Direktemandater", "lands-tall"],
      ["Utjevningsmandat til", ""], ["Partiets stemmer i distriktet", "lands-tall"],
      ["Vektet restkvotient (§ 11-8)", "lands-tall"], ["Rekkefølge", "lands-tall"]
    ]);
    var seter = aktivDistriktSeter();
    var kropp = el("tbody");
    rekkefølge.forEach(function (d) {
      var u = utjevning[d];
      var tr = el("tr", u ? null : "lands-ubesatt-rad");
      tr.appendChild(th(distrikter[d].navn, null, "row"));
      tr.appendChild(td(String(seter[d]), "lands-tall"));
      var dir = Array.isArray(r.distriktDirekte) ? r.distriktDirekte[d] : seter[d] - 1;
      tr.appendChild(td(String(dir), "lands-tall"));
      if (u) {
        var celle = el("span", "lands-tildelt");
        celle.appendChild(partiNavn(u.parti, partier[u.parti].navn));
        if (u.direkteIDistrikt != null) {
          celle.appendChild(el("span", "lands-liten", "har " + u.direkteIDistrikt + " direkte her"));
        }
        tr.appendChild(td(celle));
        tr.appendChild(td(tall.format(svar.partier[u.parti].stemmer[d]), "lands-tall"));
        var k = el("td", "lands-tall");
        var desimal = Number(u.vektetDesimal);
        k.appendChild(document.createTextNode(Number.isFinite(desimal) ? kvotient.format(desimal) : "–"));
        k.appendChild(el("span", "lands-liten", "delingstall " + u.restDeler));
        k.title = String(u.vektetTeller) + " / " + String(u.vektetNevner);
        tr.appendChild(k);
        tr.appendChild(td(String(u.rekkefølge), "lands-tall"));
      } else {
        tr.appendChild(td(lapp("lands-nei", motstrid ? "Ubesatt / ulovlig" : "Ubesatt")));
        tr.appendChild(td("–", "lands-tall"));
        tr.appendChild(td("–", "lands-tall"));
        tr.appendChild(td("–", "lands-tall"));
      }
      kropp.appendChild(tr);
    });
    t.appendChild(kropp);
    var plassert = utjevning.filter(Boolean).length;
    var fot = el("tfoot"), fr = el("tr");
    fr.appendChild(th("Sum", null, "row"));
    fr.appendChild(td(String(MANDATER), "lands-tall"));
    fr.appendChild(td(String(sum(r.distriktDirekte || seter.map(function (s) { return s - 1; }))), "lands-tall"));
    fr.appendChild(td(plassert + " av " + D + " plassert"));
    fr.appendChild(td(null));
    fr.appendChild(td(null));
    fr.appendChild(td(null));
    fot.appendChild(fr);
    t.appendChild(fot);
    distriktBoks.appendChild(tabellRull("Tabell over valgdistriktene", t));
    if (fokus) sorterKnapp.focus();
  }

  /* ---------- Scenarioer ---------- */

  function lastScenario(s) {
    tilstand.scenario = s;
    tilstand.partier = s.partier.map(lagParti);
    tilstand.visAlle = false;
    tilstand.endret = false;
    tilstand.sperrePromille = STANDARD_SPERRE;
    byggKontroller();
    oppdater();
  }

  function merk(knapp) {
    var alle = eks.querySelectorAll("button");
    for (var i = 0; i < alle.length; i++) alle[i].setAttribute("aria-pressed", alle[i] === knapp ? "true" : "false");
  }

  scenarioer.forEach(function (s, k) {
    var b = el("button", null, s.navn);
    b.type = "button";
    b.setAttribute("aria-pressed", k === 0 ? "true" : "false");
    if (s.id) b.setAttribute("data-scenario", String(s.id));
    b.addEventListener("click", function () { merk(b); lastScenario(s); });
    eks.appendChild(b);
  });

  if (scenarioer.length) lastScenario(scenarioer[0]);
})();
