/* Arv og regentskap: bare grensesnitt. Selve vurderingene gjøres av søsken, taper, regent og regented i arvregler.js. */
(function () {
  "use strict";

  var $ = function (id) { return document.getElementById(id); };

  function heltall(id, min, maks) {
    var n = Math.floor(Number($(id).value));
    if (!isFinite(n)) n = min;
    return Math.min(Math.max(n, min), maks);
  }

  function radio(navn) {
    var v = document.querySelector('input[name="' + navn + '"]:checked');
    return v ? v.value : null;
  }

  function settRadio(navn, verdi) {
    document.querySelector('input[name="' + navn + '"][value="' + verdi + '"]').checked = true;
  }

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

  function finnes(navn) { return typeof window[navn] === "function"; }

  function mangler(boks, fil, fn) {
    boks.appendChild(kort("ikke", "Feil", "Mangler regel", fn + " finnes ikke",
      "Legg " + fil + " i samme mappe som denne siden."));
  }

  /* Felles oppsett for et panel: eksempler, lytting og visning. */
  function panel(cfg) {
    var skjema = $(cfg.skjema), eks = $(cfg.eksempler);
    function merk(knapp) {
      var alle = eks.querySelectorAll("button");
      for (var i = 0; i < alle.length; i++) alle[i].setAttribute("aria-pressed", alle[i] === knapp ? "true" : "false");
    }
    cfg.liste.forEach(function (e) {
      var b = el("button", null, e.navn);
      b.type = "button";
      b.setAttribute("aria-pressed", "false");
      b.addEventListener("click", function () { cfg.skriv(e.s); merk(b); cfg.vis(); });
      eks.appendChild(b);
    });
    function endret() { merk(null); cfg.vis(); }
    skjema.addEventListener("input", endret);
    skjema.addEventListener("change", endret);
    skjema.addEventListener("submit", function (e) { e.preventDefault(); });
    if (cfg.rydd) skjema.addEventListener("focusout", cfg.rydd);
    cfg.vis();
  }

  /* ---------- 1. § 6: to søsken ---------- */

  var SØSKEN = [
    { navn: "Født etter 1990, eldste først", s: { eldstÅr: 2004, eldstMann: false, yngstÅr: 2005, yngstMann: true } },
    { navn: "Født 1971–1989, bror foran", s: { eldstÅr: 1971, eldstMann: false, yngstÅr: 1973, yngstMann: true } },
    { navn: "Før 1971, bare sønner", s: { eldstÅr: 1937, eldstMann: false, yngstÅr: 1937, yngstMann: true } },
    { navn: "Søster 1989, bror 1990", s: { eldstÅr: 1989, eldstMann: false, yngstÅr: 1990, yngstMann: true } },
    { navn: "Søster 1970, bror 1972", s: { eldstÅr: 1970, eldstMann: false, yngstÅr: 1972, yngstMann: true } },
    { navn: "To brødre", s: { eldstÅr: 1960, eldstMann: true, yngstÅr: 1963, yngstMann: true } }
  ];

  function lesSøsken() {
    var eÅr = heltall("eldstÅr", 1814, 2200);
    return {
      eldstÅr: eÅr, eldstMann: radio("eldstKjønn") === "m",
      yngstÅr: heltall("yngstÅr", eÅr, 2200), yngstMann: radio("yngstKjønn") === "m"
    };
  }

  function skrivSøsken(s) {
    $("eldstÅr").value = s.eldstÅr; $("yngstÅr").value = s.yngstÅr;
    settRadio("eldstKjønn", s.eldstMann ? "m" : "k");
    settRadio("yngstKjønn", s.yngstMann ? "m" : "k");
  }

  function visSøsken() {
    var boks = $("ut-sosken");
    boks.textContent = "";
    if (!finnes("søsken")) return mangler(boks, "arvregler.js", "søsken");
    var s = lesSøsken();
    var orden = window.søsken(s.eldstÅr, s.eldstMann, s.yngstÅr, s.yngstMann);
    var pers = [
      { navn: "Eldste", år: s.eldstÅr, mann: s.eldstMann },
      { navn: "Yngste", år: s.yngstÅr, mann: s.yngstMann }
    ];
    function omtale(p) { return p.navn + " · " + (p.mann ? "mann" : "kvinne") + ", født " + p.år; }

    var a = kort(orden.length ? "ok" : "ikke", "§ 6", "Rekkefølge mellom søsknene",
      orden.length === 0 ? "Ingen av dem arver"
        : orden.length === 1 ? pers[orden[0]].navn + " alene arver"
        : orden[0] === 0 ? "Eldste først" : "Yngste først",
      "Søsknene står bare i forhold til hverandre. Andre i arvelinjen er utelatt.");
    var ol = el("ol", "linje");
    orden.forEach(function (i, n) {
      var li = el("li");
      li.appendChild(el("span", "nr", String(n + 1)));
      li.appendChild(el("span", null, omtale(pers[i])));
      ol.appendChild(li);
    });
    [0, 1].forEach(function (i) {
      if (orden.indexOf(i) >= 0) return;
      var li = el("li", "ute");
      li.appendChild(el("span", "nr", "–"));
      li.appendChild(el("span", null, omtale(pers[i]) + " · ikke arveberettiget"));
      ol.appendChild(li);
    });
    a.appendChild(ol);
    boks.appendChild(a);

    var grunn = orden.length < 2
      ? "Før 1971 tar vi bare med sønner i mannslinjen."
      : s.yngstÅr < 1990 && s.eldstMann !== s.yngstMann
        ? "Begge er født før 1990. Broren går foran søsteren."
        : "Fødselsrekkefølgen avgjør.";
    boks.appendChild(kort("info", "§ 6 siste ledd", "Hvorfor denne rekkefølgen?",
      grunn, "I modellen har menn fortrinn bare når begge er født før 1990. Vi forutsetter at øvrige vilkår for arverett er oppfylt."));
    if (window.Bevisspor) window.Bevisspor.oppdater(boks, "arv.sosken");
  }

  panel({ skjema: "skjema-sosken", eksempler: "eks-sosken", liste: SØSKEN,
    skriv: skrivSøsken, vis: visSøsken,
    rydd: function () { skrivSøsken(lesSøsken()); } });

  /* ---------- 2. § 36: tap av arverett ---------- */

  var TAP = [
    { navn: "Gift med tillatelse", s: { giftUtenLov: false, annenKrone: false, kongensSamtykke: true, ja: 169, stemmer: 169 } },
    { navn: "Gift uten tillatelse", s: { giftUtenLov: true, annenKrone: false, kongensSamtykke: true, ja: 169, stemmer: 169 } },
    { navn: "Annen krone, fullt samtykke", s: { giftUtenLov: false, annenKrone: true, kongensSamtykke: true, ja: 120, stemmer: 169 } },
    { navn: "Akkurat to tredjedeler", s: { giftUtenLov: false, annenKrone: true, kongensSamtykke: true, ja: 76, stemmer: 114 } },
    { navn: "Én stemme for lite", s: { giftUtenLov: false, annenKrone: true, kongensSamtykke: true, ja: 112, stemmer: 169 } },
    { navn: "Kongen sier nei", s: { giftUtenLov: false, annenKrone: true, kongensSamtykke: false, ja: 169, stemmer: 169 } }
  ];

  function lesTap() {
    var stemmer = $("stemmer").valueAsNumber;
    return {
      giftUtenLov: $("giftUtenLov").checked, annenKrone: $("annenKrone").checked,
      kongensSamtykke: $("kongensSamtykke").checked,
      ja: $("ja").valueAsNumber, stemmer: stemmer
    };
  }

  function skrivTap(s) {
    ["giftUtenLov", "annenKrone", "kongensSamtykke"].forEach(function (k) { $(k).checked = !!s[k]; });
    $("stemmer").value = s.stemmer; $("ja").value = s.ja;
  }

  function visTap() {
    var boks = $("ut-taper");
    boks.textContent = "";
    var s = lesTap();
    var aktiv = s.annenKrone;
    ["kongensSamtykke", "ja", "stemmer"].forEach(function (k) { $(k).disabled = !aktiv; });
    $("kongensSamtykke").parentNode.classList.toggle("av", !aktiv);
    var krav = $("krav-taper");
    krav.textContent = "";
    if (aktiv) {
      if (!Number.isInteger(s.stemmer) || s.stemmer < 1 || s.stemmer > 169 ||
          !Number.isInteger(s.ja) || s.ja < 0 || s.ja > s.stemmer) {
        krav.textContent = "Oppgi 1–169 avgitte stemmer og et helt antall ja-stemmer fra null til antallet avgitte.";
        if (!s.giftUtenLov && s.kongensSamtykke) return;
      } else {
        krav.textContent = "Minst " + Math.ceil(2 * s.stemmer / 3) + " av " + s.stemmer +
          " må stemme ja. Vi forutsetter en ellers gyldig votering.";
      }
    }
    if (!finnes("taper")) return mangler(boks, "arvregler.js", "taper");

    var tapt = window.taper(s.giftUtenLov, s.annenKrone, s.kongensSamtykke, s.ja, s.stemmer);
    var fakta = [];
    fakta.push(s.giftUtenLov ? "Har giftet seg uten kongens tillatelse." : "Ingen ekteskap uten kongens tillatelse.");
    fakta.push(!s.annenKrone ? "Har ikke tatt imot noen annen krone eller regjering."
      : s.giftUtenLov ? "Samtykke til en annen krone eller regjering kan ikke oppveie manglende tillatelse til ekteskap."
      : !s.kongensSamtykke ? "Kongen har ikke samtykket til mottaket. Stortingets stemmetall kan ikke oppveie det."
      : "Kongen har samtykket til mottaket, og " + s.ja + " av " + s.stemmer + " stemmer i Stortinget var for.");
    boks.appendChild(kort(tapt ? "ikke" : "ok", "§ 36", "Retten til tronen",
      tapt ? "Arveretten er tapt" : "Mister ikke retten ved disse handlingene", fakta));
    boks.appendChild(kort(tapt ? "ikke" : "info", "§ 36 annet ledd", "Etterkommerne",
      tapt ? "Taper også retten" : "Rammes ikke av disse handlingene",
      tapt ? "Tapet rammer både prinsen eller prinsessen og alle etterkommerne."
           : "En etterkommer kan likevel tape retten ved eget brudd eller ved brudd i et mellomledd."));
    if (window.Bevisspor) window.Bevisspor.oppdater(boks, "arv.tap");
  }

  panel({ skjema: "skjema-taper", eksempler: "eks-taper", liste: TAP,
    skriv: skrivTap, vis: visTap });

  /* ---------- 3. § 41: midlertidig utøver ---------- */

  var GRUNN = { utenlands: false, iFelt: false, syk: false, nærmestKan: true, alder: 30,
    barnErNeste: true, barnKan: true, barnAlder: 5, samlet: true, førsteEd: false, barnEd: false };
  function m(endring) {
    var s = {}, k;
    for (k in GRUNN) s[k] = GRUNN[k];
    for (k in endring) s[k] = endring[k];
    return s;
  }

  var REGENT = [
    { navn: "Kongen hjemme og frisk", s: m({}) },
    { navn: "Statsbesøk i utlandet", s: m({ utenlands: true }) },
    { navn: "Kongen i felt", s: m({ utenlands: true, iFelt: true }) },
    { navn: "Kongen syk", s: m({ syk: true }) },
    { navn: "Arvingen er 17", s: m({ syk: true, alder: 17 }) },
    { navn: "Arvingen syk, barnet voksent", s: m({ syk: true, alder: 55, nærmestKan: false, barnAlder: 22 }) },
    { navn: "Arvingen syk, barnet 16", s: m({ syk: true, alder: 45, nærmestKan: false, barnAlder: 16 }) },
    { navn: "Barnet er ikke neste", s: m({ utenlands: true, nærmestKan: false, barnErNeste: false, barnAlder: 25 }) }
  ];

  var BOOL = ["utenlands", "iFelt", "syk", "nærmestKan", "barnErNeste", "barnKan", "samlet", "førsteEd", "barnEd"];

  function lesRegent() {
    var s = {};
    BOOL.forEach(function (k) { s[k] = $(k).checked; });
    s.alder = heltall("alder", 0, 150);
    s.barnAlder = heltall("barnAlder", 0, 150);
    return s;
  }

  function skrivRegent(s) {
    BOOL.forEach(function (k) { $(k).checked = !!s[k]; });
    $("alder").value = s.alder; $("barnAlder").value = s.barnAlder;
  }

  var UTFALL = {
    kongen: { klasse: "ok", dom: "Kongen selv", tekst: "Kongen er i riket eller i felt og er ikke for syk. § 41 kommer ikke til anvendelse." },
    "nærmeste": { klasse: "info", dom: "Den nærmest arveberettigede", tekst: "Den nærmest arveberettigede forestår regjeringen som kongemaktens midlertidige utøver." },
    barnet: { klasse: "info", dom: "Barnet til den nærmest arveberettigede", tekst: "Den nærmest arveberettigede kan ikke, og barnet er neste arveberettigede og myndig. Barnet forestår regjeringen som kongemaktens midlertidige utøver." },
    "statsrådet": { klasse: "ikke", dom: "Statsrådet", tekst: "Verken den nærmest arveberettigede eller dennes barn kan forestå regjeringen. Statsrådet forestår bestyrelsen av riket." }
  };

  function visRegent() {
    var boks = $("ut-regent");
    boks.textContent = "";
    var s = lesRegent();
    $("iFelt").disabled = !s.utenlands;
    $("iFelt").parentNode.classList.toggle("av", !s.utenlands);
    if (!finnes("regent")) return mangler(boks, "arvregler.js", "regent");

    var r = window.regent(s);
    var u = UTFALL[r] || { klasse: "ikke", dom: "Ukjent svar: " + r, tekst: "" };
    var fakta = [u.tekst];
    if (r !== "kongen") {
      fakta.push("Den nærmeste er " + s.alder + " år" + (s.nærmestKan ? "." : " og er forhindret.") +
        " Barnet er " + s.barnAlder + " år og " + (s.barnErNeste ? "står" : "står ikke") +
        " som nummer to i arverekken." + (s.barnKan ? "" : " Barnet er forhindret.") +
        " Myndighetsalderen er 18 år.");
    }
    boks.appendChild(kort(u.klasse, "§ 41", "Hvem forestår regjeringen?", u.dom, fakta));

    if (!finnes("regented")) return mangler(boks, "arvregler.js", "regented");
    var plikt = window.regented(r, r === "barnet" ? s.barnEd : s.førsteEd, s.samlet);
    if (plikt === "ingen") {
      var gjentakelse = r === "nærmeste" || r === "barnet";
      boks.appendChild(kort("info", "§ 44", "Eden", gjentakelse ? "Eden skal ikke gjentas" : "Ingen ed etter § 44",
        gjentakelse ? "Denne personen har allerede avlagt eden." :
          "Eden gjelder bare prinsen eller prinsessen som forestår regjeringen etter § 41."));
    } else {
      var samlet = plikt === "skriftligForStortinget";
      var ed = kort("info", "§ 44", "Eden", samlet ? "Skriftlig ed for Stortinget" : "Skriftlig ed i statsrådet",
        samlet ? "Regenten avlegger eden for Stortinget." : "Eden skal deretter sendes til neste storting.");
      ed.appendChild(el("blockquote", "ed", "«Jeg lover og sverger å ville forestå regjeringen i overensstemmelse med konstitusjonen og lovene, så sant hjelpe meg Gud den allmektige og allvitende!»"));
      boks.appendChild(ed);
    }
    if (window.Bevisspor) window.Bevisspor.oppdater(boks, "arv.regent");
  }

  panel({ skjema: "skjema-regent", eksempler: "eks-regent", liste: REGENT,
    skriv: skrivRegent, vis: visRegent,
    rydd: function () { skrivRegent(lesRegent()); } });

  if (!finnes("søsken") || !finnes("taper") || !finnes("regent")) $("mangler").hidden = false;
})();
