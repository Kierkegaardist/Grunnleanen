/* Lovgang: bare grensesnitt. Selve vurderingen gjøres av vurderLov(s) i lovregler.js. */
(function () {
  "use strict";

  var UTFALL = {
    stanset:     { klasse: "ikke",   hjemmel: "§ 76", navn: "Stanset", dom: "Mangler forslagsrett",
      tekst: "Forslaget må fremsettes av en stortingsrepresentant eller av regjeringen ved en statsråd." },
    ikkeAntatt:  { klasse: "ikke",   hjemmel: "§ 76", navn: "Ikke antatt", dom: "Falt ved første behandling",
      tekst: "Forslagsstilleren har forslagsrett. Stortinget har ikke antatt forslaget, så det går ikke videre til andre behandling." },
    forTidlig:   { klasse: "ikke",   hjemmel: "§ 76", navn: "For tidlig", dom: "Under tre dager",
      tekst: "Det må gå minst tre dager mellom hver behandling. Behandlingen kan ikke skje så tett." },
    henlagt:     { klasse: "ikke",   hjemmel: "§ 76", navn: "Henlagt", dom: "Henlagt",
      tekst: "Andre behandling forkastet forslaget med merknader, og den tredje behandlingen godtok det ikke. Da henlegges forslaget." },
    sanksjonert: { klasse: "ok",     hjemmel: "§§ 78 og 81", navn: "Sanksjonert", dom: "Lov",
      tekst: "Kongen har signert lovbeslutningen, og den er blitt lov (§ 78). Den utferdiges i kongens navn under rikets segl: «Vi N.N. gjør vitterlig …» (§ 81)." },
    lov79:       { klasse: "ok",     hjemmel: "§ 79", navn: "Lov etter § 79", dom: "Lov uten sanksjon",
      tekst: "Ved sesjonsslutt regnes beslutningen som forkastet av kongen (§ 80). Den er likevel blitt lov fordi alle kravene i § 79 er oppfylt. Den utferdiges ikke med kongens formel i § 81, som unntar lover etter § 79." },
    forkastet:   { klasse: "ikke",   hjemmel: "§ 80", navn: "Forkastet", dom: "Forkastet",
      tekst: "Sesjonen er over uten at kongen uttrykkelig godtok beslutningen. Etter § 80 regnes den da som forkastet, og kravene i § 79 er ikke alle oppfylt." },
    returnert:   { klasse: "ikke",   hjemmel: "§ 78", navn: "Returnert", dom: "Sendt tilbake",
      tekst: "Kongen finner det «for tiden» ikke tjenlig å sanksjonere. Samme storting kan ikke legge beslutningen fram for kongen igjen. Er kravene i § 79 oppfylt, blir den likevel lov når Stortinget adskilles." },
    venter:      { klasse: "venter", hjemmel: "§§ 77 og 80", navn: "Venter", dom: "Venter på kongen",
      tekst: "Stortinget har vedtatt beslutningen to ganger, og den er sendt til kongen (§ 77). Kongen må svare før sesjonen er over. Uten uttrykkelig godkjenning regnes beslutningen som forkastet av kongen (§ 80)." }
  };

  var GRUNN = { forslagsrett: true, førsteVedtak: true, dager: 3, andre: "ja", dagerTilTredje: 3, tredje: true,
    nesteValg: false, mellom: 0, uendret: true, avvik: false, begjæring: false, svar: "venter", avsluttet: false };

  function m(endring) {
    var s = {}, k;
    for (k in GRUNN) s[k] = GRUNN[k];
    for (k in endring) s[k] = endring[k];
    return s;
  }

  var SCENARIOER = [
    { navn: "Vanlig lov", s: m({ svar: "ja" }) },
    { navn: "Bare to dager", s: m({ dager: 2 }) },
    { navn: "Mangler forslagsrett", s: m({ forslagsrett: false }) },
    { navn: "Falt ved første behandling", s: m({ førsteVedtak: false }) },
    { navn: "Merknader, så henlagt", s: m({ andre: "merknader", dagerTilTredje: 4, tredje: false }) },
    { navn: "Merknader, så antatt", s: m({ andre: "merknader", dagerTilTredje: 4, tredje: true, svar: "ja" }) },
    { navn: "Kongen sier nei", s: m({ svar: "nei" }) },
    { navn: "Ikke svart ved slutt (§ 80)", s: m({ svar: "venter", avsluttet: true }) },
    { navn: "Vedtatt etter to valg (§ 79)", s: m({ nesteValg: true, mellom: 2, begjæring: true, svar: "nei", avsluttet: true }) },
    { navn: "§ 79 uten begjæring", s: m({ nesteValg: true, mellom: 2, begjæring: false, svar: "nei", avsluttet: true }) },
    { navn: "§ 79 med for få storting", s: m({ nesteValg: true, mellom: 1, begjæring: true, svar: "nei", avsluttet: true }) }
  ];

  var $ = function (id) { return document.getElementById(id); };
  var BOOL = ["forslagsrett", "førsteVedtak", "tredje", "nesteValg", "uendret", "avvik", "begjæring", "avsluttet"];
  var TALL = ["dager", "dagerTilTredje", "mellom"];

  function radio(navn) {
    var v = document.querySelector('input[name="' + navn + '"]:checked');
    return v ? v.value : null;
  }

  function naturlig(id) {
    var n = Math.floor(Number($(id).value));
    return isFinite(n) && n >= 0 ? n : 0;
  }

  function les() {
    var s = {};
    BOOL.forEach(function (k) { s[k] = $(k).checked; });
    TALL.forEach(function (k) { s[k] = naturlig(k); });
    s.andre = radio("andre");
    s.svar = radio("svar");
    return s;
  }

  function skriv(s) {
    BOOL.forEach(function (k) { $(k).checked = !!s[k]; });
    TALL.forEach(function (k) { $(k).value = s[k]; });
    document.querySelector('input[name="andre"][value="' + s.andre + '"]').checked = true;
    document.querySelector('input[name="svar"][value="' + s.svar + '"]').checked = true;
  }

  function vis() {
    // Tredje behandling er bare aktuell etter merknader. Feltene sendes likevel med.
    $("tredje-blokk").disabled = radio("andre") !== "merknader";

    var kort = $("utfall-kort");
    if (typeof window.vurderLov !== "function") {
      kort.className = "kort ikke";
      $("utfall-hjemmel").textContent = "Feil";
      $("utfall-navn").textContent = "Mangler regelfil";
      $("utfall-dom").textContent = "lovregler.js er ikke lastet";
      $("utfall-forklaring").textContent = "Legg lovregler.js i samme mappe som denne siden.";
      return;
    }
    var sak = les();
    var kode = window.vurderLov(sak);
    var u = UTFALL[kode];
    if (!u) {
      kort.className = "kort ikke";
      $("utfall-hjemmel").textContent = "Ukjent";
      $("utfall-navn").textContent = String(kode);
      $("utfall-dom").textContent = "Ukjent utfall";
      $("utfall-forklaring").textContent = "Regelfilen ga et utfall siden ikke kjenner.";
      return;
    }
    kort.className = "kort " + u.klasse;
    $("utfall-hjemmel").textContent = u.hjemmel;
    $("utfall-navn").textContent = u.navn;
    $("utfall-dom").textContent = u.dom;
    $("utfall-forklaring").textContent = u.tekst;
    var krav = $("krav79");
    krav.textContent = "";
    if (["returnert", "venter", "forkastet"].includes(kode)) {
      var mangler = mangler79(sak);
      krav.textContent = mangler.length
        ? "Mangler etter § 79: " + mangler.join(", ") + "."
        : "Alle vilkårene i § 79 er oppfylt. Uten sanksjon blir dette lov ved sesjonsslutt.";
    }
    if (window.Bevisspor) {
      var sporId = kode === "sanksjonert" ? "lovgang.sanksjonert" :
        kode === "lov79" ? "lovgang.lov79" :
        ["stanset", "ikkeAntatt", "forTidlig", "henlagt"].includes(kode) ? "lovgang.stanset" :
        "lovgang.veto";
      window.Bevisspor.oppdater(kort, sporId, { detalj: "Gjeldende utfall: " + u.dom + "." });
    }
  }

  function merkScenario(knapp) {
    var alle = $("scenarioer").querySelectorAll("button");
    for (var i = 0; i < alle.length; i++) alle[i].setAttribute("aria-pressed", alle[i] === knapp ? "true" : "false");
  }

  SCENARIOER.forEach(function (sc) {
    var b = document.createElement("button");
    b.type = "button";
    b.textContent = sc.navn;
    b.setAttribute("aria-pressed", "false");
    b.addEventListener("click", function () { skriv(sc.s); merkScenario(b); vis(); });
    $("scenarioer").appendChild(b);
  });

  var skjema = $("skjema");
  skjema.addEventListener("input", function () { merkScenario(null); vis(); });
  skjema.addEventListener("change", function () { merkScenario(null); vis(); });
  skjema.addEventListener("submit", function (e) { e.preventDefault(); });
  TALL.forEach(function (k) {
    $(k).addEventListener("blur", function () { $(k).value = naturlig(k); });
  });

  vis();
})();
