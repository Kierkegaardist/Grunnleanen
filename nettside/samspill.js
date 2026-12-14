/* Samspill mellom rettigheter (milepæl 8): bare grensesnitt.
   Selve vurderingen gjøres av samspillregler.js, som speiler Grunnloven/Rettighetssamspill.lean.
   Panelet er skilt fra de fire enkelttemaene i rettigheter.js: egne ID-er, radionavn som
   begynner på «sp-», og klassen «samspill-dom» i stedet for «dom». */
(function () {
  "use strict";

  var $ = function (id) { return document.getElementById(id); };
  var SVAR = ["ja", "nei", "ukjent"];
  var SVARNAVN = { ja: "Ja", nei: "Nei", ukjent: "Ukjent" };

  var rot = $("panel-samspill");
  if (!rot) return;

  function el(tag, klasse, tekst) {
    var e = document.createElement(tag);
    if (klasse) e.className = klasse;
    if (tekst != null) e.textContent = tekst;
    return e;
  }

  /* ---------- Samlet utfall ---------- */

  var UTFALLSTEKST = {
    tillattInnenVilkår: {
      klasse: "ok",
      dom: "Tillatt innenfor vilkårene",
      forklaring: "Ut fra svarene dine er alle prøvde vilkår oppfylt, både etter Grunnloven og etter EMK. Andre regler kan likevel gjelde."
    },
    avveiningÅpen: {
      klasse: "uavklart",
      dom: "Avveiningen står åpen",
      forklaring: "Ingen brudd er påvist, men minst én vurdering er ukjent. Utfallet avhenger av det som mangler."
    },
    sperretGrunnlov: {
      klasse: "ikke",
      dom: "Sperret av Grunnloven",
      forklaring: "Minst ett vilkår i Grunnloven er ikke oppfylt. EMK er ikke påvist brutt, men det redder ikke tiltaket: Grunnloven går foran."
    },
    sperretEMK: {
      klasse: "ikke",
      dom: "Sperret av EMK",
      forklaring: "Grunnloven er ikke påvist brutt, men EMK er det. Konvensjonen gjelder som norsk lov og går foran annen lov (menneskerettsloven §§ 2 og 3), og § 92 pålegger statens myndigheter å sikre rettighetene."
    },
    sperretBegge: {
      klasse: "ikke",
      dom: "Sperret av Grunnloven og EMK",
      forklaring: "Både Grunnloven og EMK er brutt ut fra svarene dine."
    }
  };

  var STATUSNAVN = { ja: "Oppfylt", nei: "Ikke oppfylt", ukjent: "Uavklart" };

  /* ---------- Tilstand ---------- */

  var R = window.GrunnleanenSamspill;
  var KONFLIKTER = R && Array.isArray(R.KONFLIKTER) ? R.KONFLIKTER : [];
  var aktiv = null;
  var sak = {};

  function finnKonflikt(id) {
    for (var i = 0; i < KONFLIKTER.length; i++) if (KONFLIKTER[i].id === id) return KONFLIKTER[i];
    return null;
  }

  function fane(k) { return $("samspill-fane-" + k.id); }

  function tomSak(k) {
    var s = {};
    k.felt.forEach(function (f) {
      if (f.type === "bool") s[f.navn] = false;
      else if (f.type === "valg") s[f.navn] = f.valg[0].verdi;
      else s[f.navn] = "ukjent";
    });
    return s;
  }

  /* ---------- Konfliktvelger ---------- */

  function byggFaner() {
    var boks = $("samspill-faner");
    boks.textContent = "";
    KONFLIKTER.forEach(function (k, i) {
      var b = el("button", "tema");
      b.type = "button";
      b.id = "samspill-fane-" + k.id;
      b.setAttribute("role", "tab");
      b.setAttribute("aria-controls", "samspill-innhold");
      b.setAttribute("data-konflikt", k.id);
      b.appendChild(el("span", "tema-par", "Konflikt " + (i + 1)));
      b.appendChild(el("span", "tema-navn", k.kort));
      b.addEventListener("click", function () { velgKonflikt(k); });
      b.addEventListener("keydown", function (e) {
        var d = e.key === "ArrowRight" ? 1 : e.key === "ArrowLeft" ? -1 : 0;
        if (!d) return;
        e.preventDefault();
        var neste = KONFLIKTER[(i + d + KONFLIKTER.length) % KONFLIKTER.length];
        velgKonflikt(neste);
        fane(neste).focus();
      });
      boks.appendChild(b);
    });
  }

  function velgKonflikt(k) {
    aktiv = k;
    KONFLIKTER.forEach(function (x) {
      var b = fane(x);
      var på = x === k;
      b.setAttribute("aria-selected", på ? "true" : "false");
      b.tabIndex = på ? 0 : -1;
    });
    $("samspill-innhold").setAttribute("aria-labelledby", "samspill-fane-" + k.id);
    $("samspill-paragraf").textContent = k.paragraf;
    $("samspill-konflikt-tittel").textContent = k.navn;
    $("samspill-hjelp").textContent = k.hjelp;
    $("samspill-eks-tekst").textContent = "";
    sak = tomSak(k);
    byggEksempler(k);
    byggSkjema(k);
    vis();
  }

  /* ---------- Eksempler ---------- */

  function byggEksempler(k) {
    var boks = $("samspill-eksempler");
    boks.textContent = "";
    k.eksempler.forEach(function (e) {
      var b = el("button", null, e.navn);
      b.type = "button";
      b.setAttribute("aria-pressed", "false");
      b.addEventListener("click", function () {
        sak = tomSak(k);
        k.felt.forEach(function (f) { if (Object.prototype.hasOwnProperty.call(e.sak, f.navn)) sak[f.navn] = e.sak[f.navn]; });
        skrivSkjema();
        merkEksempel(b);
        $("samspill-eks-tekst").textContent = e.tekst;
        vis();
      });
      boks.appendChild(b);
    });
  }

  function merkEksempel(knapp) {
    var alle = $("samspill-eksempler").querySelectorAll("button");
    for (var i = 0; i < alle.length; i++) alle[i].setAttribute("aria-pressed", alle[i] === knapp ? "true" : "false");
    if (!knapp) $("samspill-eks-tekst").textContent = "";
  }

  /* ---------- Skjema ---------- */

  function radio(navn, verdi, tekst, klasse) {
    var lab = el("label", klasse);
    var inp = document.createElement("input");
    inp.type = "radio";
    inp.name = "sp-" + navn;
    inp.value = verdi;
    lab.appendChild(inp);
    lab.appendChild(document.createTextNode(tekst));
    return lab;
  }

  function byggSkjema(k) {
    var skjema = $("samspill-skjema");
    skjema.textContent = "";
    var gruppe = null;
    var altVist = false;
    k.felt.forEach(function (f) {
      if (f.gruppe && f.gruppe !== gruppe) {
        gruppe = f.gruppe;
        skjema.appendChild(el("p", "sp-gruppe", f.gruppe));
      }
      if (f.alternativ && !altVist) {
        altVist = true;
        skjema.appendChild(el("p", "alt-note", "De to neste vilkårene er alternativer. Det holder at ett av dem gjør lukkingen nødvendig."));
      }
      var fs = el("fieldset", "vilkar sp-felt" + (f.alternativ ? " alternativ" : ""));
      fs.setAttribute("data-felt", f.navn);
      var lg = el("legend", null, f.tittel);
      if (f.alternativ) lg.appendChild(el("span", "merke", "alternativ"));
      if (f.omvendt) lg.appendChild(el("span", "merke merke-brudd", "ja = brudd"));
      fs.appendChild(lg);
      var hjelpId = "sp-hjelp-" + f.navn;
      var h = el("p", "hjelp", f.hjelp);
      h.id = hjelpId;
      fs.appendChild(h);

      if (f.type === "bool") {
        var lab = el("label", "sp-avkrysning");
        var boks = document.createElement("input");
        boks.type = "checkbox";
        boks.name = "sp-" + f.navn;
        boks.setAttribute("aria-describedby", hjelpId);
        lab.appendChild(boks);
        lab.appendChild(el("span", null, f.etikett || f.tittel));
        fs.appendChild(lab);
      } else if (f.type === "valg") {
        var liste = el("div", "sp-valg");
        liste.setAttribute("role", "radiogroup");
        liste.setAttribute("aria-label", f.tittel);
        liste.setAttribute("aria-describedby", hjelpId);
        f.valg.forEach(function (v) {
          var l = radio(f.navn, v.verdi, v.navn, null);
          if (v.hjelp) l.appendChild(el("span", "sp-valg-hjelp", v.hjelp));
          liste.appendChild(l);
        });
        fs.appendChild(liste);
      } else {
        var tre = el("div", "tre" + (f.omvendt ? " omvendt" : ""));
        tre.setAttribute("role", "radiogroup");
        tre.setAttribute("aria-label", f.tittel);
        tre.setAttribute("aria-describedby", hjelpId);
        SVAR.forEach(function (v) { tre.appendChild(radio(f.navn, v, SVARNAVN[v], "s-" + v)); });
        fs.appendChild(tre);
      }

      if (f.gjelder) {
        var note = el("p", "sp-ikke-aktuell", "Påvirker ikke utfallet med valgene over.");
        note.hidden = true;
        fs.appendChild(note);
      }
      skjema.appendChild(fs);
    });

    var knapper = el("div", "skjema-knapper");
    var alleUkjent = el("button", null, "Sett alle svar til ukjent");
    alleUkjent.type = "button";
    alleUkjent.addEventListener("click", function () {
      k.felt.forEach(function (f) { if (f.type === "svar") sak[f.navn] = "ukjent"; });
      skrivSkjema(); merkEksempel(null); vis();
    });
    knapper.appendChild(alleUkjent);
    skjema.appendChild(knapper);
    skrivSkjema();
  }

  function inndata(navn) {
    return $("samspill-skjema").querySelectorAll('input[name="sp-' + navn + '"]');
  }

  function skrivSkjema() {
    aktiv.felt.forEach(function (f) {
      var inp = inndata(f.navn);
      for (var i = 0; i < inp.length; i++) {
        if (f.type === "bool") inp[i].checked = sak[f.navn] === true;
        else inp[i].checked = inp[i].value === sak[f.navn];
        inp[i].parentNode.classList.toggle("valgt", inp[i].checked);
      }
    });
    merkAktuelle();
  }

  function lesSkjema() {
    aktiv.felt.forEach(function (f) {
      var inp = inndata(f.navn);
      if (f.type === "bool") {
        sak[f.navn] = inp.length ? inp[0].checked : false;
        return;
      }
      var valgt = null;
      for (var i = 0; i < inp.length; i++) if (inp[i].checked) valgt = inp[i].value;
      var lovlige = f.type === "valg" ? f.valg.map(function (v) { return v.verdi; }) : SVAR;
      sak[f.navn] = lovlige.indexOf(valgt) >= 0 ? valgt : (f.type === "valg" ? lovlige[0] : "ukjent");
    });
  }

  /* Felt som ikke påvirker utfallet med de øvrige valgene, dempes, men kan fortsatt fylles ut. */
  function merkAktuelle() {
    var skjema = $("samspill-skjema");
    aktiv.felt.forEach(function (f) {
      if (!f.gjelder) return;
      var fs = skjema.querySelector('fieldset[data-felt="' + f.navn + '"]');
      if (!fs) return;
      var aktuell = Boolean(f.gjelder(sak));
      fs.classList.toggle("ikke-aktuell", !aktuell);
      var note = fs.querySelector(".sp-ikke-aktuell");
      if (note) note.hidden = aktuell;
    });
  }

  /* ---------- Resultat ---------- */

  function feilkort(boks, tittel, dom, forklaring) {
    var a = el("article", "kort ikke");
    a.appendChild(el("p", "paragraf", "Feil"));
    a.appendChild(el("h3", null, tittel));
    a.appendChild(el("p", "samspill-dom", dom));
    a.appendChild(el("p", "forklaring", forklaring));
    boks.appendChild(a);
  }

  function delLinje(d, r) {
    var li = el("li", "samspill-del");
    li.setAttribute("data-del", d.nøkkel);
    var tekst = el("div", "del-tekst");
    tekst.appendChild(el("span", "del-par", d.paragraf));
    tekst.appendChild(el("span", "del-navn", d.navn));
    li.appendChild(tekst);
    var v = r[d.nøkkel];
    li.setAttribute("data-svar", String(v));
    var ikkeAktuelt = d.ikkeAktuelt ? d.ikkeAktuelt(sak) : null;
    var note = ikkeAktuelt || (d.merknad ? d.merknad(sak) : null);
    var merke;
    if (d.type === "bool") {
      merke = el("span", "del-status status-plikt", v ? "Utløst" : "Ikke utløst");
      note = v
        ? "Sak er reist: domstolen må prøve om tiltaket strider mot Grunnloven. Det endrer ikke den materielle vurderingen."
        : "Ingen sak er reist. Den materielle vurderingen er den samme.";
    } else if (ikkeAktuelt) {
      /* Lean regner bestemmelsen som oppfylt (ja) når den ikke prøves; vis det som «ikke aktuelt». */
      merke = el("span", "del-status status-na", "Ikke aktuelt");
    } else {
      merke = el("span", "del-status status-" + v, STATUSNAVN[v] || String(v));
    }
    li.appendChild(merke);
    if (note) li.appendChild(el("p", "del-note", note));
    return li;
  }

  function vis() {
    var boks = $("samspill-utfall");
    var gammelt = boks.querySelector(":scope > details.bevisspor");
    var åpen = gammelt ? gammelt.open : false;
    boks.textContent = "";

    if (!R || typeof R[aktiv.vurder] !== "function") {
      $("samspill-mangler-fil").hidden = false;
      feilkort(boks, "Mangler regel", "Samspillsreglene finnes ikke", "Legg samspillregler.js i samme mappe som denne siden.");
      return;
    }

    var kopi = {};
    aktiv.felt.forEach(function (f) { kopi[f.navn] = sak[f.navn]; });
    var r;
    try { r = R[aktiv.vurder](kopi); } catch (e) { r = null; }
    var tekst = r && UTFALLSTEKST[r.samlet];
    if (!tekst) {
      feilkort(boks, aktiv.navn, "Kunne ikke vurderes", "samspillregler.js ga ikke et svar siden forstår.");
      return;
    }

    var art = el("article", "kort samspill-kort " + tekst.klasse);
    art.setAttribute("data-utfall", r.samlet);
    art.appendChild(el("p", "paragraf", aktiv.paragraf));
    art.appendChild(el("h3", null, aktiv.navn));
    art.appendChild(el("p", "samspill-dom", tekst.dom));
    art.appendChild(el("p", "forklaring", tekst.forklaring));

    art.appendChild(el("p", "liste-tittel", "Delvurderinger"));
    var ul = el("ul", "samspill-deler");
    ul.id = "samspill-deler";
    aktiv.deler.forEach(function (d) { ul.appendChild(delLinje(d, r)); });
    art.appendChild(ul);
    boks.appendChild(art);

    boks.appendChild(el("p", "omfang",
      "Grunnloven og EMK prøves hver for seg og settes sammen etter samme regel som i Lean. Et påvist brudd forsvinner aldri når ukjente svar fylles ut senere. Gjelder bare vilkårene i skjemaet, og er ingen juridisk avgjørelse."));

    if (window.Bevisspor) {
      window.Bevisspor.oppdater(boks, aktiv.bevisspor || "rettigheter.samspill." + aktiv.id, { åpen: åpen });
    }
  }

  /* ---------- Oppstart ---------- */

  if (!R || !KONFLIKTER.length) {
    $("samspill-mangler-fil").hidden = false;
    var boks = $("samspill-utfall");
    boks.textContent = "";
    feilkort(boks, "Mangler regel", "Samspillsreglene finnes ikke", "Legg samspillregler.js i samme mappe som denne siden.");
    return;
  }

  var skjema = $("samspill-skjema");
  skjema.addEventListener("change", function () {
    lesSkjema();
    skrivSkjema();
    merkEksempel(null);
    vis();
  });
  skjema.addEventListener("submit", function (e) { e.preventDefault(); });

  /* Lenker som #samspill-tvangBarn åpner en bestemt konflikt. rettigheter.js overser slike adresser. */
  function fraAdresse() {
    var h = (location.hash || "").replace(/^#/, "");
    try { h = decodeURIComponent(h); } catch (e) { /* behold rå adresse */ }
    return h.indexOf("samspill-") === 0 ? finnKonflikt(h.slice("samspill-".length)) : null;
  }

  byggFaner();
  var start = fraAdresse();
  velgKonflikt(start || KONFLIKTER[0]);
  if (start && rot.scrollIntoView) rot.scrollIntoView();
  window.addEventListener("hashchange", function () {
    var k = fraAdresse();
    if (k && k !== aktiv) { velgKonflikt(k); rot.scrollIntoView(); }
  });
})();
