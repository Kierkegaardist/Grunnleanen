/* Statsrådet: bare grensesnitt. Selve vurderingen gjøres av vurderRåd(s) i statsregler.js. */
(function () {
  "use strict";

  var GRUNN = { medlemmer: 9, møtt: 9, lovlig: true, mistillit: "ingen", søkt: false, fratrådt: false, nødvendig: true,
    kommando: false, statsminister: true, signert: "statsminister" };

  function m(endring) {
    var s = {}, k;
    for (k in GRUNN) s[k] = GRUNN[k];
    for (k in endring) s[k] = endring[k];
    return s;
  }

  var SCENARIOER = [
    { navn: "Fullt statsråd", s: m({}) },
    { navn: "For få medlemmer (§ 12)", s: m({ medlemmer: 7, møtt: 7 }) },
    { navn: "Halvparten borte (§ 29)", s: m({ medlemmer: 10, møtt: 5 }) },
    { navn: "Fravær uten lovlig forfall", s: m({ medlemmer: 10, møtt: 6, lovlig: false }) },
    { navn: "Mistillit, ikke søkt", s: m({ mistillit: "egen" }) },
    { navn: "Hele rådet felt, ny sak", s: m({ mistillit: "samlet", søkt: true, nødvendig: false }) },
    { navn: "Mistillit mot en annen", s: m({ mistillit: "annen", nødvendig: false }) },
    { navn: "Statsministeren borte", s: m({ møtt: 8, statsminister: false, signert: "første" }) },
    { navn: "Kommandosak feil signert", s: m({ kommando: true, signert: "statsminister" }) },
    { navn: "Uten kontrasignatur", s: m({ signert: "ingen" }) }
  ];

  var ROLLE = {
    statsminister: "statsministeren",
    "første": "det første tilstedeværende medlemmet",
    foredragende: "den som foredro saken"
  };

  var $ = function (id) { return document.getElementById(id); };
  var BOOL = ["lovlig", "søkt", "fratrådt", "nødvendig", "kommando", "statsminister"];
  var RADIO = ["mistillit", "signert"];

  function radio(navn) {
    var v = document.querySelector('input[name="' + navn + '"]:checked');
    return v ? v.value : null;
  }

  function heltall(id, min, maks) {
    var n = Math.floor(Number($(id).value));
    if (!isFinite(n)) n = min;
    return Math.min(Math.max(n, min), maks);
  }

  function les() {
    var s = {};
    s.medlemmer = heltall("medlemmer", 1, 999);
    s.møtt = heltall("møtt", 0, s.medlemmer);
    BOOL.forEach(function (k) { s[k] = $(k).checked; });
    RADIO.forEach(function (k) { s[k] = radio(k); });
    return s;
  }

  function skriv(s) {
    $("medlemmer").value = s.medlemmer;
    $("møtt").value = s.møtt;
    BOOL.forEach(function (k) { $(k).checked = !!s[k]; });
    RADIO.forEach(function (k) {
      document.querySelector('input[name="' + k + '"][value="' + s[k] + '"]').checked = true;
    });
  }

  function kort(klasse, hjemmel, navn, dom, tekst) {
    var a = document.createElement("article");
    a.className = "kort " + klasse;
    var p = document.createElement("p"); p.className = "paragraf"; p.textContent = hjemmel;
    var h = document.createElement("h3"); h.textContent = navn;
    var d = document.createElement("p"); d.className = "dom"; d.textContent = dom;
    a.appendChild(p); a.appendChild(h); a.appendChild(d);
    (Array.isArray(tekst) ? tekst : [tekst]).forEach(function (t) {
      if (!t) return;
      var f = document.createElement("p"); f.className = "forklaring"; f.textContent = t;
      a.appendChild(f);
    });
    return a;
  }

  function vis() {
    var boks = $("kort");
    boks.textContent = "";
    if (typeof window.vurderRåd !== "function") {
      boks.appendChild(kort("ikke", "Feil", "Mangler regelfil", "statsregler.js er ikke lastet",
        "Legg statsregler.js i samme mappe som denne siden."));
      return;
    }
    var s = les();
    var r = window.vurderRåd(s);
    var over = Math.floor(s.medlemmer / 2) + 1;
    var borte = s.medlemmer - s.møtt;
    var rammet = r.måSøke;

    boks.appendChild(kort(r.størrelse ? "ok" : "ikke", "§ 12", "Rådets størrelse",
      r.størrelse ? "Stort nok" : "For lite",
      s.medlemmer + " medlemmer. Grunnloven krever en statsminister og minst sju andre, altså minst åtte."));

    boks.appendChild(kort(r.møtepliktOppfylt ? "ok" : "ikke", "§ 27", "Personlig møteplikt",
      r.møtepliktOppfylt ? "Alle har oppfylt møteplikten" : "Brudd på møteplikten",
      borte === 0 ? "Alle er til stede." : s.lovlig ? "Alle som er borte, har lovlig forfall."
      : "Minst én er borte uten lovlig forfall."));

    boks.appendChild(kort(r.beslutningsdyktig ? "ok" : "ikke", "§ 27", "Beslutningsdyktighet",
      r.beslutningsdyktig ? "Over halvparten er til stede" : "Kan ikke fatte beslutninger",
      s.møtt + " av " + s.medlemmer + " til stede. Over halvparten betyr minst " + over + "."));

    var n = r.måKonstituere;
    boks.appendChild(kort(n === 0 ? "ok" : "info", "§ 29 andre ledd", "Konstituering for å nå oppmøtekravet",
      n === null ? "Uavklart" : n > 0 ? "Må konstituere " + n : "Ingen ekstra plasser trengs",
      n === null ? "Modellen tallfester bare plikten når alle fraværende har lovlig forfall. Det mangler " + (over - s.møtt) + " for å nå oppmøtekravet."
      : n > 0 ? "Lovlig forfall gjør at rådet trenger " + n + " til for å komme over halvparten."
      : borte === 0 ? "Alle er til stede."
      : "En annen statsråd kan likevel måtte foredra saken ved lovlig forfall (§ 29 første ledd)."));

    var søkKlasse = !r.måSøke ? "ok" : s.søkt ? "ok" : "ikke";
    boks.appendChild(kort(søkKlasse, "§ 15", "Avskjedssøknad",
      !r.måSøke ? "Ingen plikt" : s.søkt ? "Plikt oppfylt" : "Må søke avskjed",
      !r.måSøke ? (s.mistillit === "annen" ? "Mistilliten gjelder en annen statsråd alene og rammer ikke statsråden." : "Stortinget har ikke vedtatt mistillit som rammer statsråden.")
                : "Mistillit mot " + (s.mistillit === "samlet" ? "hele statsrådet" : "statsråden alene") + " gir plikt til å søke avskjed." + (s.søkt ? " Søknaden er levert." : " Søknaden er ikke levert ennå.")));

    boks.appendChild(kort(r.måInnvilge ? "info" : "ok", "§ 15", "Kongens svar",
      r.måInnvilge ? "Kongen må innvilge" : "Ingen plikt",
      r.måInnvilge ? "Statsråden har søkt avskjed etter mistillit, og kongen er forpliktet til å innvilge søknaden."
                   : rammet ? "Kongen har ingen søknad å innvilge før statsråden søker." : "Det foreligger ikke noe mistillitsvedtak mot denne statsråden."));

    boks.appendChild(kort(r.driftTillatt === null ? "info" : r.driftTillatt ? "ok" : "ikke", "§ 15", "Statsrådens forretninger",
      r.driftTillatt === null ? "Utenfor modellen" : r.driftTillatt ? "Ikke hindret av § 15 i modellen" : "Kan ikke utføres",
      r.driftTillatt === null ? "Etter fratreden vurderer vi ikke lenger handlinger i dette embetet."
      : rammet ? "Fra mistillitsvedtaket kan bare nødvendige forretninger for en forsvarlig embetsførsel utføres. Saken er " + (s.nødvendig ? "" : "ikke ") + "nødvendig."
             : "Modellen anvender begrensningen på den som er rammet av mistillit."));

    var rett = ROLLE[r.rettSignatur] || String(r.rettSignatur);
    boks.appendChild(kort(r.kontrasignert ? "ok" : "ikke", "§ 31", "Kontrasignatur",
      r.kontrasignert ? "Riktig kontrasignert" : "Ikke gyldig kontrasignert",
      "Riktig: " + rett + (s.kommando ? " (militær kommandosak)." : s.statsminister ? "." : ", fordi statsministeren ikke var til stede.") +
      (r.kontrasignert ? "" : s.signert === "ingen" ? " Beslutningen er ikke kontrasignert." : " Den valgte rollen oppfyller ikke kravet.")));

    if (window.Bevisspor) {
      window.Bevisspor.oppdater(boks.parentElement, "statsrad.samlet", {
        detalj: s.møtt + " av " + s.medlemmer + " møtt · rett kontrasignatur: " + rett + "."
      });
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
  ["medlemmer", "møtt"].forEach(function (k) {
    $(k).addEventListener("blur", function () { var s = les(); $("medlemmer").value = s.medlemmer; $("møtt").value = s.møtt; });
  });

  vis();
})();
