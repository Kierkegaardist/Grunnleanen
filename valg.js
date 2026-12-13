/* Stortingsvalg: bare grensesnitt. Alle avgjørelser tas av fordel, kvalifisert og stemmerett i valgregler.js. */
(function () {
  "use strict";

  var $ = function (id) { return document.getElementById(id); };
  var NAVN = ["Fjordlista", "Lyngpartiet", "Måkelista", "Tindelaget"];
  var tall = new Intl.NumberFormat("nb-NO");
  var desimal = new Intl.NumberFormat("nb-NO", { maximumFractionDigits: 3 });
  var prosent = new Intl.NumberFormat("nb-NO", { minimumFractionDigits: 1, maximumFractionDigits: 2 });

  function el(tag, klasse, tekst) {
    var e = document.createElement(tag);
    if (klasse) e.className = klasse;
    if (tekst != null) e.textContent = tekst;
    return e;
  }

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

  function tøm(boks) { while (boks.firstChild) boks.removeChild(boks.firstChild); }
  function finnes(navn) { return typeof window[navn] === "function"; }
  function mangler(boks, fn) {
    boks.appendChild(kort("ikke", "Feil", "Mangler regel", fn + " finnes ikke",
      "Legg valgregler.js i samme mappe som denne siden."));
  }

  /* Leser et heltall i [min, maks]. Ugyldig felt merkes og gir null; verdien rettes ikke i stillhet. */
  function heltall(id, min, maks) {
    var f = $(id), råverdi = f.value.trim(), n = Number(råverdi);
    var ok = råverdi !== "" && Number.isInteger(n) && n >= min && n <= maks;
    f.setAttribute("aria-invalid", ok ? "false" : "true");
    return ok ? n : null;
  }

  function farge(i) { return "var(--l" + i + ")"; }
  function merke(i) {
    var m = el("span", "merke");
    m.style.setProperty("--farge", farge(i));
    m.setAttribute("aria-hidden", "true");
    return m;
  }

  /* Felles oppsett for et panel: eksempler, lytting og visning. */
  function panel(cfg) {
    var skjema = $(cfg.skjema), eks = $(cfg.eksempler);
    function merk(knapp) {
      var alle = eks.querySelectorAll("button");
      for (var i = 0; i < alle.length; i++) alle[i].setAttribute("aria-pressed", alle[i] === knapp ? "true" : "false");
    }
    cfg.liste.forEach(function (e, i) {
      var b = el("button", null, e.navn);
      b.type = "button";
      b.setAttribute("aria-pressed", "false");
      b.addEventListener("click", function () { cfg.skriv(e.s); merk(b); cfg.vis(); });
      eks.appendChild(b);
      if (i === 0) { cfg.skriv(e.s); b.setAttribute("aria-pressed", "true"); }
    });
    function endret() { merk(null); cfg.vis(); }
    skjema.addEventListener("input", endret);
    skjema.addEventListener("change", endret);
    skjema.addEventListener("submit", function (e) { e.preventDefault(); });
    cfg.vis();
  }

  /* ---------- 1. § 59: direktemandater ---------- */

  var FORDEL = [
    { navn: "Vanlig distrikt", s: { st: [42000, 31000, 18000, 9000], antall: 7, lodd: "fram" } },
    { navn: "Lik kvotient: 15 mot 7", s: { st: [15, 7, 0, 0], antall: 3, lodd: "fram" } },
    { navn: "Likt stemmetall", s: { st: [1000, 1000, 500, 0], antall: 4, lodd: "fram" } },
    { navn: "Lite parti, 3,6 % i distriktet", s: { st: [45000, 32000, 19400, 3600], antall: 20, lodd: "fram" } },
    { navn: "Bare én liste har stemmer", s: { st: [5000, 0, 0, 0], antall: 3, lodd: "fram" } }
  ];

  var GRUNN = {
    kvotient: ["Største kvotient", "kvotient"],
    stemmetall: ["Lik kvotient, flest stemmer", "stemmetall"],
    lodd: ["Likt i alt, antatt lodd", "lodd"]
  };

  function skrivFordel(s) {
    for (var i = 0; i < 4; i++) $("st" + i).value = s.st[i];
    $("antall").value = s.antall;
    document.querySelector('input[name="lodd"][value="' + s.lodd + '"]').checked = true;
  }

  function visFordel() {
    var ut = $("ut-fordel"), tabell = $("runder-boks");
    tøm(ut); tøm(tabell);

    var stemmer = [], feil = [];
    for (var i = 0; i < 4; i++) {
      var v = heltall("st" + i, 0, 10000000);
      if (v === null) feil.push(NAVN[i] + " må ha et helt tall fra 0 til 10 000 000.");
      stemmer.push(v);
    }
    var antall = heltall("antall", 3, 30);
    if (antall === null) feil.push("Antall direktemandater må være et helt tall fra 3 til 30.");
    if (!feil.length && stemmer.every(function (v) { return v === 0; })) {
      feil.push("Minst én liste må ha stemmer.");
      for (var k = 0; k < 4; k++) $("st" + k).setAttribute("aria-invalid", "true");
    }
    if (feil.length) {
      ut.appendChild(kort("ikke", "§ 59", "Kan ikke fordele", "Rett opp feltene", feil));
      return;
    }
    if (!finnes("fordel")) { mangler(ut, "fordel"); return; }

    var fram = document.querySelector('input[name="lodd"]:checked').value === "fram";
    var lodd = fram ? [0, 1, 2, 3] : [3, 2, 1, 0];
    var r = window.fordel(stemmer.slice(), antall, lodd.slice());
    if (!r || !Array.isArray(r.mandater) || !Array.isArray(r.runder)) {
      ut.appendChild(kort("ikke", "Feil", "Uventet svar", "fordel ga ikke mandater og runder", null));
      return;
    }

    var sum = stemmer.reduce(function (a, b) { return a + b; }, 0);
    var maks = Math.max.apply(null, stemmer);

    // Oppsummering med søyler
    var a = kort("info", "§ 59", "Direktemandater", antall + " mandater fordelt",
      "Søylen viser stemmeandelen i distriktet, prikkene mandatene listen fikk.");
    var ul = el("ul", "soyler");
    for (var j = 0; j < 4; j++) {
      var li = el("li", "soyle");
      li.style.setProperty("--farge", farge(j));
      var navn = el("span", "navn"); navn.appendChild(merke(j)); navn.appendChild(document.createTextNode(NAVN[j]));
      var t = el("span", "tall");
      t.appendChild(el("b", null, String(r.mandater[j])));
      t.appendChild(document.createTextNode((r.mandater[j] === 1 ? " mandat · " : " mandater · ") +
        prosent.format(100 * stemmer[j] / sum) + " %"));
      var spor = el("div", "spor"), fyll = el("div", "fyll");
      fyll.style.width = (maks ? 100 * stemmer[j] / maks : 0) + "%";
      spor.appendChild(fyll);
      var seter = el("div", "seter");
      seter.setAttribute("aria-hidden", "true");
      for (var m = 0; m < r.mandater[j]; m++) seter.appendChild(el("span", "sete"));
      if (!r.mandater[j]) seter.appendChild(el("span", "ingen", "ingen mandater"));
      li.appendChild(navn); li.appendChild(t); li.appendChild(spor); li.appendChild(seter);
      ul.appendChild(li);
    }
    a.appendChild(ul);
    a.appendChild(el("p", "forklaring", "Rekkefølgen mandatene ble delt ut i:"));
    var stripe = el("ol", "stripe");
    stripe.setAttribute("aria-label", "Rekkefølge: " + r.runder.map(function (x, n) {
      return (n + 1) + " " + NAVN[x.vinner];
    }).join(", "));
    r.runder.forEach(function (x, n) {
      var s = el("li", null, String(n + 1));
      s.style.setProperty("--farge", farge(x.vinner));
      s.title = "Mandat " + (n + 1) + ": " + NAVN[x.vinner];
      s.setAttribute("aria-hidden", "true");
      stripe.appendChild(s);
    });
    a.appendChild(stripe);
    ut.appendChild(a);

    // Likhet
    var like = r.runder.map(function (x, n) { return { x: x, n: n + 1 }; })
      .filter(function (o) { return o.x.grunn !== "kvotient"; });
    if (like.length) {
      var tekst = like.map(function (o) {
        return "Mandat " + o.n + " gikk til " + NAVN[o.x.vinner] +
          (o.x.grunn === "stemmetall"
            ? ": lik kvotient, men flest stemmer."
            : ": lik kvotient og likt stemmetall, så den antatte loddtrekningen avgjorde.");
      });
      if (like.some(function (o) { return o.x.grunn === "lodd"; }))
        tekst.push("Bytt loddrekkefølge for å se det andre utfallet. I et virkelig valg trekkes det lodd.");
      ut.appendChild(kort("ikke", "Likhet", "Avgjort uten største kvotient", like.length === 1 ? "1 mandat" : like.length + " mandater", tekst));
    }

    // Rundetabell
    tabell.appendChild(el("h3", null, "Mandat for mandat"));
    var rull = el("div", "tabell-rull");
    rull.setAttribute("tabindex", "0");
    rull.setAttribute("role", "region");
    rull.setAttribute("aria-label", "Tabell over hvert mandat");
    var tb = el("table", "runder");
    tb.appendChild(el("caption", null, "Kvotient = listens stemmer delt på delingstallet. Den største kvotienten vinner mandatet."));
    var hode = el("thead"), hr = el("tr");
    [["Mandat", "tall"], ["Vinner", ""], ["Stemmer", "tall"], ["Delingstall", "tall"], ["Kvotient", "tall"], ["Avgjort ved", ""]]
      .forEach(function (h) { var th = el("th", h[1], h[0]); th.scope = "col"; hr.appendChild(th); });
    hode.appendChild(hr); tb.appendChild(hode);
    var kropp = el("tbody");
    r.runder.forEach(function (x, n) {
      var tr = el("tr", x.grunn !== "kvotient" ? "likhet" : null);
      var nr = el("th", "tall", String(n + 1)); nr.scope = "row"; tr.appendChild(nr);
      var v = el("td"); v.appendChild(merke(x.vinner)); v.appendChild(document.createTextNode(NAVN[x.vinner])); tr.appendChild(v);
      tr.appendChild(el("td", "tall", tall.format(stemmer[x.vinner])));
      tr.appendChild(el("td", "tall", desimal.format(x.delingstall)));
      tr.appendChild(el("td", "tall", desimal.format(stemmer[x.vinner] / x.delingstall)));
      var g = GRUNN[x.grunn] || [String(x.grunn), ""];
      var gt = el("td"); gt.appendChild(el("span", "grunn " + g[1], g[0])); tr.appendChild(gt);
      kropp.appendChild(tr);
    });
    tb.appendChild(kropp);
    rull.appendChild(tb);
    tabell.appendChild(rull);
    if (window.Bevisspor) window.Bevisspor.oppdater(ut, "valg.direkte");
  }

  /* ---------- 2. § 59 tredje ledd: sperregrensen ---------- */

  var SPERRE = [
    { navn: "Klart over grensen", s: { reg: true, alle: true, st: 180000, tot: 3000000 } },
    { navn: "Nøyaktig 4 %", s: { reg: true, alle: true, st: 120000, tot: 3000000 } },
    { navn: "Én stemme under", s: { reg: true, alle: true, st: 119999, tot: 3000000 } },
    { navn: "Mangler liste i ett distrikt", s: { reg: true, alle: false, st: 300000, tot: 3000000 } },
    { navn: "Ikke registrert parti", s: { reg: false, alle: true, st: 150000, tot: 3000000 } }
  ];

  function skrivSperre(s) {
    $("registrert").checked = s.reg;
    $("alleDistrikter").checked = s.alle;
    $("partiStemmer").value = s.st;
    $("totalt").value = s.tot;
  }

  function visSperre() {
    var ut = $("ut-sperre"), fyll = $("andel-fyll");
    tøm(ut);
    var st = heltall("partiStemmer", 0, 100000000);
    var tot = heltall("totalt", 1, 100000000);
    var feil = [];
    if (st === null) feil.push("Partiets stemmer må være et helt tall fra 0 til 100 000 000.");
    if (tot === null) feil.push("Stemmer i alt må være et helt tall fra 1 til 100 000 000.");
    if (st !== null && tot !== null && st > tot) {
      feil.push("Partiet kan ikke ha flere stemmer enn det er godkjente stemmer i alt.");
      $("partiStemmer").setAttribute("aria-invalid", "true");
    }
    if (feil.length) {
      fyll.style.width = "0";
      ut.appendChild(kort("ikke", "§ 59", "Kan ikke vurdere", "Rett opp feltene", feil));
      return;
    }
    if (!finnes("kvalifisert")) { mangler(ut, "kvalifisert"); return; }

    var reg = $("registrert").checked, alle = $("alleDistrikter").checked;
    var ja = window.kvalifisert(reg, alle, st, tot) === true;
    var nokStemmer = window.kvalifisert(true, true, st, tot) === true;
    var andel = 100 * st / tot;

    fyll.style.width = Math.min(andel, 10) * 10 + "%";
    fyll.className = "andel-fyll" + (nokStemmer ? " over" : "");

    var linjer = [
      (reg ? "✓" : "✗") + " Registrert politisk parti.",
      (alle ? "✓" : "✗") + " Liste i alle valgdistriktene.",
      (nokStemmer ? "✓" : "✗") + " " + tall.format(st) + " av " + tall.format(tot) + " stemmer, det vil si " +
        andel.toLocaleString("nb-NO", { maximumFractionDigits: 8 }) + " %. Kravet er minst fire prosent."
    ];
    linjer.push(ja
      ? "Partiet er med i beregningen, men det er ingen garanti for mandat. Utjevningsmandater går bare til partier som har fått færre direktemandater enn den landsomfattende beregningen tilsier."
      : "Partiet er holdt utenfor fordelingen av utjevningsmandater. Direktemandater det har vunnet i distriktene, beholder det.");
    ut.appendChild(kort(ja ? "ok" : "ikke", "§ 59 tredje ledd", "Utjevningsmandater",
      ja ? "Med i fordelingen" : "Holdes utenfor", linjer));
    if (window.Bevisspor) window.Bevisspor.oppdater(ut, "valg.sperre");
  }

  /* ---------- 3. § 50: stemmerett ---------- */

  var STEMMERETT = [
    { navn: "Fyller 18 i valgåret", s: { norsk: true, født: 2007, valg: 2025, ute: false, lov: false } },
    { navn: "Fyller 18 året etter", s: { norsk: true, født: 2008, valg: 2025, ute: false, lov: false } },
    { navn: "I utlandet, oppfyller loven", s: { norsk: true, født: 1990, valg: 2025, ute: true, lov: true } },
    { navn: "I utlandet, oppfyller ikke loven", s: { norsk: true, født: 1990, valg: 2025, ute: true, lov: false } },
    { navn: "Ikke norsk borger", s: { norsk: false, født: 1980, valg: 2025, ute: false, lov: false } }
  ];

  function skrivStemmerett(s) {
    $("norsk").checked = s.norsk;
    $("fodt").value = s.født;
    $("valgaar").value = s.valg;
    $("utenlands").checked = s.ute;
    $("lovvilkar").checked = s.lov;
  }

  function visStemmerett() {
    var ut = $("ut-stemmerett");
    tøm(ut);
    var ute = $("utenlands").checked;
    $("lovvilkar").disabled = !ute;
    $("lov-rad").classList.toggle("av", !ute);

    var født = heltall("fodt", 1800, 2200), valg = heltall("valgaar", 1800, 2200);
    var feil = [];
    if (født === null) feil.push("Fødselsår må være et helt tall fra 1800 til 2200.");
    if (valg === null) feil.push("Valgår må være et helt tall fra 1800 til 2200.");
    if (feil.length) { ut.appendChild(kort("ikke", "§ 50", "Kan ikke vurdere", "Rett opp feltene", feil)); return; }
    if (!finnes("stemmerett")) { mangler(ut, "stemmerett"); return; }

    var norsk = $("norsk").checked, lov = $("lovvilkar").checked;
    var ja = window.stemmerett(norsk, født, valg, ute, lov) === true;
    var gammelNok = window.stemmerett(true, født, valg, false, false) === true;
    var alder = valg - født;

    var linjer = [
      (norsk ? "✓" : "✗") + " Norsk borger.",
      (gammelNok ? "✓ " : "✗ ") + (alder >= 0
        ? "Fyller " + alder + " år i valgåret " + valg + ". Kravet er å ha fylt eller fylle 18 år det året."
        : "Er født etter valgåret.")
    ];
    if (ute) linjer.push((lov ? "✓" : "✗") + " Bor utenfor riket. Grunnloven overlater til loven å avgjøre om utenlandsboende stemmer; her er lovens vilkår " + (lov ? "oppfylt." : "ikke oppfylt."));
    ut.appendChild(kort(ja ? "ok" : "ikke", "§ 50", "Stemmerett ved stortingsvalg",
      ja ? "Har stemmerett" : "Har ikke stemmerett", linjer));
    if (window.Bevisspor) window.Bevisspor.oppdater(ut, "valg.stemmerett");
  }

  /* ---------- Oppstart ---------- */

  if (!finnes("fordel") || !finnes("kvalifisert") || !finnes("stemmerett")) $("mangler").hidden = false;

  panel({ skjema: "skjema-fordel", eksempler: "eks-fordel", liste: FORDEL, skriv: skrivFordel, vis: visFordel });
  panel({ skjema: "skjema-sperre", eksempler: "eks-sperre", liste: SPERRE, skriv: skrivSperre, vis: visSperre });
  panel({ skjema: "skjema-stemmerett", eksempler: "eks-stemmerett", liste: STEMMERETT, skriv: skrivStemmerett, vis: visStemmerett });
})();
