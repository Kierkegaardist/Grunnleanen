/* Rettigheter: bare grensesnitt. Selve vurderingen gjøres av vurderRett i rettsregler.js. */
(function () {
  "use strict";

  var $ = function (id) { return document.getElementById(id); };
  var SVAR = ["ja", "nei", "ukjent"];
  var SVARNAVN = { ja: "Ja", nei: "Nei", ukjent: "Ukjent" };

  function el(tag, klasse, tekst) {
    var e = document.createElement(tag);
    if (klasse) e.className = klasse;
    if (tekst != null) e.textContent = tekst;
    return e;
  }

  /* ---------- Temaene ---------- */

  var TEMAER = [
    {
      id: "frihet",
      paragraf: "§§ 94 og 113",
      navn: "Frihetsberøvelse",
      kort: "Frihetsberøvelse",
      sitat: "«Ingen må fengsles eller berøves friheten på annen måte uten i lovbestemte tilfeller og på den måte som lovene foreskriver. Frihetsberøvelsen må være nødvendig og ikke utgjøre et uforholdsmessig inngrep.» (§ 94 første ledd)",
      hjelp: "Noen holdes fast av myndighetene. Svar for hvert vilkår om det er oppfylt, ikke oppfylt eller ukjent.",
      felt: [
        { navn: "hjemmel", tittel: "Lovbestemt tilfelle", hjelp: "Tilfellet er et av dem loven bestemmer (§ 94), og inngrepet har grunnlag i lov (§ 113)." },
        { navn: "fremgang", tittel: "Lovlig fremgangsmåte", hjelp: "Frihetsberøvelsen skjer på den måten lovene foreskriver." },
        { navn: "nødvendig", tittel: "Nødvendig", hjelp: "Frihetsberøvelsen er nødvendig." },
        { navn: "forholdsmessig", tittel: "Forholdsmessig", hjelp: "Frihetsberøvelsen er ikke et uforholdsmessig inngrep." },
        { navn: "prøving", tittel: "Rettidig domstolskontroll", hjelp: "Ved pågripelse må personen fremstilles for en domstol snarest mulig. Ved annen frihetsberøvelse må personen kunne få saken prøvd av en domstol uten ugrunnet opphold." }
      ],
      eksempler: [
        { navn: "Pågrepet, alt på plass", tekst: "En person pågripes etter en lovhjemmel, etter reglene for pågripelse, og fremstilles for retten dagen etter.",
          s: { hjemmel: "ja", fremgang: "ja", nødvendig: "ja", forholdsmessig: "ja", prøving: "ja" } },
        { navn: "Holdt uten hjemmel", tekst: "En person holdes tilbake på et kontor uten at noen lov gir adgang til det.",
          s: { hjemmel: "nei", fremgang: "nei", nødvendig: "ukjent", forholdsmessig: "ukjent", prøving: "ukjent" } },
        { navn: "Lang ventetid på retten", tekst: "Pågripelsen har hjemmel, men det er uklart om ventetiden før fremstilling var «snarest mulig».",
          s: { hjemmel: "ja", fremgang: "ja", nødvendig: "ja", forholdsmessig: "ja", prøving: "ukjent" } },
        { navn: "Varetekt for et småtyveri", tekst: "Lovhjemmel finnes, men en lang varetekt for et lite lovbrudd virker ikke forholdsmessig. Nødvendigheten er ikke vurdert.",
          s: { hjemmel: "ja", fremgang: "ja", nødvendig: "ukjent", forholdsmessig: "nei", prøving: "ja" } }
      ]
    },
    {
      id: "lukking",
      paragraf: "§ 95",
      navn: "Lukket rettsmøte",
      kort: "Lukking",
      sitat: "«Rettergangen skal være rettferdig og offentlig. Retten kan likevel lukke rettsmøtet dersom hensynet til partenes privatliv eller tungtveiende allmenne interesser gjør det nødvendig.» (§ 95 første ledd)",
      hjelp: "En domstol vil holde et rettsmøte for lukkede dører. De to siste vilkårene er alternativer: ett av dem kan være nok.",
      felt: [
        { navn: "uavhengig", tittel: "Uavhengig domstol", hjelp: "Saken behandles av en uavhengig domstol." },
        { navn: "upartisk", tittel: "Upartisk domstol", hjelp: "Domstolen er upartisk." },
        { navn: "rimeligTid", tittel: "Innen rimelig tid", hjelp: "Saken avgjøres innen rimelig tid." },
        { navn: "rettferdig", tittel: "Rettferdig rettergang", hjelp: "Rettergangen er ellers rettferdig." },
        { navn: "privatliv", tittel: "Nødvendig av hensyn til partenes privatliv", hjelp: "Lukkingen er nødvendig for å verne partenes privatliv.", alternativ: true },
        { navn: "allment", tittel: "Nødvendig av tungtveiende allmenne interesser", hjelp: "Lukkingen er nødvendig av hensyn til tungtveiende allmenne interesser.", alternativ: true }
      ],
      eksempler: [
        { navn: "Barnefordeling", tekst: "En sak om omsorg for et barn, der detaljer om familien kommer fram. Allmenne interesser er ikke vurdert.",
          s: { uavhengig: "ja", upartisk: "ja", rimeligTid: "ja", rettferdig: "ja", privatliv: "ja", allment: "ukjent" } },
        { navn: "Rikets sikkerhet", tekst: "Et vitne skal forklare seg om gradert forsvarsinformasjon.",
          s: { uavhengig: "ja", upartisk: "ja", rimeligTid: "ja", rettferdig: "ja", privatliv: "nei", allment: "ja" } },
        { navn: "Bare for å unngå pressen", tekst: "En kjent person vil slippe oppmerksomhet, men verken privatliv eller allmenne interesser gjør lukking nødvendig.",
          s: { uavhengig: "ja", upartisk: "ja", rimeligTid: "ja", rettferdig: "ja", privatliv: "nei", allment: "nei" } },
        { navn: "Inhabil dommer?", tekst: "Lukking kan være begrunnet, men det er reist tvil om dommerens upartiskhet og om saken har tatt for lang tid.",
          s: { uavhengig: "ja", upartisk: "ukjent", rimeligTid: "ukjent", rettferdig: "ja", privatliv: "ja", allment: "nei" } }
      ]
    },
    {
      id: "ytring",
      paragraf: "§ 100 tredje ledd og § 113",
      navn: "Grense for frimodige ytringer",
      kort: "Ytringer",
      sitat: "«Frimodige ytringer om statsstyret og hvilken som helst annen gjenstand er tillatt for enhver. Det kan bare settes klart definerte grenser for denne rett der særlig tungtveiende hensyn gjør det forsvarlig holdt opp imot ytringsfrihetens begrunnelser.» (§ 100 tredje ledd)",
      hjelp: "Myndighetene vil begrense frimodige ytringer. Her prøver du bare nødvendige vilkår i § 100 tredje ledd og § 113. Fire ja avgjør ikke om inngrepet er lovlig.",
      felt: [
        { navn: "hjemmel", tittel: "Grunnlag i lov", hjelp: "Begrensningen har grunnlag i lov (§ 113)." },
        { navn: "klar", tittel: "Klart definert", hjelp: "Grensen er klart definert." },
        { navn: "tungtveiende", tittel: "Særlig tungtveiende hensyn", hjelp: "Særlig tungtveiende hensyn taler for grensen." },
        { navn: "forsvarlig", tittel: "Forsvarlig etter avveining", hjelp: "Disse hensynene gjør grensen forsvarlig når de veies mot sannhetssøken, demokrati og individets frie meningsdannelse." }
      ],
      eksempler: [
        { navn: "Forhåndssensur av en avis", tekst: "Anta at en lov krever forhåndsgodkjenning av lederartikler av sikkerhetshensyn. Vi legger inn fire ja for å prøve grensene for skjemaet. Tiltaket gjelder ikke vern av barn og unge mot skadelige levende bilder og faller dermed utenfor unntaket i § 100 fjerde ledd.",
          s: { hjemmel: "ja", klar: "ja", tungtveiende: "ja", forsvarlig: "ja" } },
        { navn: "Forbud mot «upassende» kritikk", tekst: "En forskrift forbyr «upassende» kritikk av regjeringen, uten lovhjemmel og uten klar avgrensning.",
          s: { hjemmel: "nei", klar: "nei", tungtveiende: "nei", forsvarlig: "nei" } },
        { navn: "Ny regel om lekkasjer", tekst: "En lovregel om å dele fortrolige opplysninger er klar, men det er ikke vurdert hvor tungt hensynene veier.",
          s: { hjemmel: "ja", klar: "ja", tungtveiende: "ukjent", forsvarlig: "ukjent" } },
        { navn: "Vag ordensregel", tekst: "En lov gir politiet adgang til å stanse «forstyrrende ytringer». Ordlyden er uklar, og avveiningen er ikke gjort.",
          s: { hjemmel: "ja", klar: "nei", tungtveiende: "ukjent", forsvarlig: "ukjent" } }
      ]
    },
    {
      id: "tilbakevirkning",
      paragraf: "§ 97",
      navn: "Tilbakevirkning",
      kort: "Tilbakevirkning",
      sitat: "«Ingen lov må gis tilbakevirkende kraft.» (§ 97)",
      hjelp: "Siden spør ikke om datoer. Om en lov virker tilbake på en forbudt måte, er en rettslig vurdering. Her angir du bare utfallet av den vurderingen. Merk: «Ja» betyr at forbudet er brutt.",
      felt: [
        { navn: "tilbakevirkning", tittel: "Har loven tilbakevirkning av den typen § 97 forbyr?", kort: "Ingen forbudt tilbakevirkning", hjelp: "Ja = loven har forbudt tilbakevirkning, og vilkåret svikter. Nei = den rettslige vurderingen er at den ikke har det. Ukjent = vurderingen er ikke gjort.", omvendt: true }
      ],
      eksempler: [
        { navn: "Straff for handling som var lovlig", tekst: "En ny straffebestemmelse brukes på en handling som var lovlig da den ble gjort. Vurderingen er at dette er forbudt tilbakevirkning.",
          s: { tilbakevirkning: "ja" } },
        { navn: "Ny avgift fra neste år", tekst: "En ny avgift gjelder bare for fremtidig bruk. Vurderingen er at loven ikke har forbudt tilbakevirkning.",
          s: { tilbakevirkning: "nei" } },
        { navn: "Endret pensjonsregel", tekst: "Nye regler endrer fremtidige utbetalinger av opptjente rettigheter. Det er ikke avgjort om dette er forbudt tilbakevirkning.",
          s: { tilbakevirkning: "ukjent" } }
      ]
    }
  ];

  var aktiv = TEMAER[0];
  var svar = {};

  function finnTema(id) {
    for (var i = 0; i < TEMAER.length; i++) if (TEMAER[i].id === id) return TEMAER[i];
    return null;
  }

  function etikett(tema, navn) {
    for (var i = 0; i < tema.felt.length; i++) {
      var f = tema.felt[i];
      if (f.navn === navn) return (f.kort || f.tittel) + (f.alternativ ? " (alternativ)" : "");
    }
    return navn;
  }

  function unike(liste) {
    var ut = [];
    (Array.isArray(liste) ? liste : []).forEach(function (x) { if (ut.indexOf(x) < 0) ut.push(x); });
    return ut;
  }

  /* ---------- Temavelger ---------- */

  function byggTemaer() {
    var boks = $("temaer");
    TEMAER.forEach(function (t, i) {
      var b = el("button", "tema");
      b.type = "button";
      b.id = "tema-" + t.id;
      b.setAttribute("role", "tab");
      b.setAttribute("aria-controls", "panel");
      b.appendChild(el("span", "tema-par", t.paragraf));
      b.appendChild(el("span", "tema-navn", t.navn));
      b.addEventListener("click", function () { velgTema(t, true); });
      b.addEventListener("keydown", function (e) {
        var d = e.key === "ArrowRight" ? 1 : e.key === "ArrowLeft" ? -1 : 0;
        if (!d) return;
        e.preventDefault();
        var neste = TEMAER[(i + d + TEMAER.length) % TEMAER.length];
        velgTema(neste, true);
        $("tema-" + neste.id).focus();
      });
      boks.appendChild(b);
    });
  }

  function velgTema(t, oppdaterAdresse) {
    aktiv = t;
    TEMAER.forEach(function (x) {
      var b = $("tema-" + x.id);
      var på = x === t;
      b.setAttribute("aria-selected", på ? "true" : "false");
      b.tabIndex = på ? 0 : -1;
    });
    $("panel").setAttribute("aria-labelledby", "tema-" + t.id);
    $("panel-paragraf").textContent = t.paragraf;
    $("panel-tittel").textContent = t.navn;
    $("panel-sitat").textContent = t.sitat;
    $("panel-hjelp").textContent = t.hjelp;
    $("eks-tekst").textContent = "";
    svar = {};
    t.felt.forEach(function (f) { svar[f.navn] = "ukjent"; });
    byggEksempler(t);
    byggSkjema(t);
    vis();
    if (oppdaterAdresse && history.replaceState) {
      try { history.replaceState(null, "", "#" + t.id); } catch (e) { /* file:// kan nekte */ }
    }
  }

  /* ---------- Eksempler ---------- */

  function byggEksempler(t) {
    var boks = $("eksempler");
    boks.textContent = "";
    t.eksempler.forEach(function (e) {
      var b = el("button", null, e.navn);
      b.type = "button";
      b.setAttribute("aria-pressed", "false");
      b.addEventListener("click", function () {
        t.felt.forEach(function (f) { svar[f.navn] = e.s[f.navn] || "ukjent"; });
        skrivSkjema();
        merkEksempel(b);
        $("eks-tekst").textContent = e.tekst;
        vis();
      });
      boks.appendChild(b);
    });
  }

  function merkEksempel(knapp) {
    var alle = $("eksempler").querySelectorAll("button");
    for (var i = 0; i < alle.length; i++) alle[i].setAttribute("aria-pressed", alle[i] === knapp ? "true" : "false");
    if (!knapp) $("eks-tekst").textContent = "";
  }

  /* ---------- Skjema ---------- */

  function byggSkjema(t) {
    var skjema = $("skjema");
    skjema.textContent = "";
    var altVist = false;
    t.felt.forEach(function (f) {
      if (f.alternativ && !altVist) {
        altVist = true;
        skjema.appendChild(el("p", "alt-note", "De to neste vilkårene er alternativer. Grunnloven krever at minst ett av dem gjør lukkingen nødvendig."));
      }
      var fs = el("fieldset", "vilkar" + (f.alternativ ? " alternativ" : ""));
      var lg = el("legend", null, f.tittel);
      if (f.alternativ) lg.appendChild(el("span", "merke", "alternativ"));
      fs.appendChild(lg);
      var hjelpId = "hjelp-" + f.navn;
      var h = el("p", "hjelp", f.hjelp);
      h.id = hjelpId;
      fs.appendChild(h);
      var tre = el("div", "tre");
      tre.setAttribute("role", "radiogroup");
      tre.setAttribute("aria-label", f.tittel);
      tre.setAttribute("aria-describedby", hjelpId);
      SVAR.forEach(function (v) {
        var lab = el("label", "s-" + v);
        var inp = document.createElement("input");
        inp.type = "radio";
        inp.name = "f-" + f.navn;
        inp.value = v;
        lab.appendChild(inp);
        lab.appendChild(document.createTextNode(SVARNAVN[v]));
        tre.appendChild(lab);
      });
      fs.appendChild(tre);
      skjema.appendChild(fs);
    });
    var knapper = el("div", "skjema-knapper");
    var alleUkjent = el("button", null, "Sett alle til ukjent");
    alleUkjent.type = "button";
    alleUkjent.addEventListener("click", function () {
      t.felt.forEach(function (f) { svar[f.navn] = "ukjent"; });
      skrivSkjema(); merkEksempel(null); vis();
    });
    knapper.appendChild(alleUkjent);
    skjema.appendChild(knapper);
    skrivSkjema();
  }

  function skrivSkjema() {
    aktiv.felt.forEach(function (f) {
      var inp = document.querySelectorAll('input[name="f-' + f.navn + '"]');
      for (var i = 0; i < inp.length; i++) {
        inp[i].checked = inp[i].value === svar[f.navn];
        inp[i].parentNode.classList.toggle("valgt", inp[i].checked);
      }
    });
  }

  function lesSkjema() {
    aktiv.felt.forEach(function (f) {
      var v = document.querySelector('input[name="f-' + f.navn + '"]:checked');
      svar[f.navn] = v && SVAR.indexOf(v.value) >= 0 ? v.value : "ukjent";
    });
  }

  /* ---------- Resultat ---------- */

  function liste(tittel, klasse, navn) {
    var frag = document.createDocumentFragment();
    if (!navn.length) return frag;
    frag.appendChild(el("p", "liste-tittel", tittel));
    var ul = el("ul", "vilkarliste " + klasse);
    navn.forEach(function (n) { ul.appendChild(el("li", null, etikett(aktiv, n))); });
    frag.appendChild(ul);
    return frag;
  }

  function vis() {
    var boks = $("utfall");
    boks.textContent = "";

    if (typeof window.vurderRett !== "function") {
      $("mangler-fil").hidden = false;
      var a = el("article", "kort ikke");
      a.appendChild(el("p", "paragraf", "Feil"));
      a.appendChild(el("h3", null, "Mangler regel"));
      a.appendChild(el("p", "dom", "vurderRett finnes ikke"));
      a.appendChild(el("p", "forklaring", "Legg rettsregler.js i samme mappe som denne siden."));
      boks.appendChild(a);
      return;
    }

    var kopi = {};
    aktiv.felt.forEach(function (f) { kopi[f.navn] = svar[f.navn]; });
    var r;
    try { r = window.vurderRett(aktiv.id, kopi); } catch (e) { r = null; }

    var art = el("article", "kort");
    art.appendChild(el("p", "paragraf", aktiv.paragraf));
    art.appendChild(el("h3", null, aktiv.navn));

    if (!r || ["mangler", "uavklart", "oppfylt"].indexOf(r.status) < 0) {
      art.classList.add("ikke");
      art.appendChild(el("p", "dom", "Kunne ikke vurderes"));
      art.appendChild(el("p", "forklaring", "rettsregler.js ga ikke et svar siden forstår."));
      boks.appendChild(art);
      return;
    }

    var mangler = unike(r.mangler);
    var uavklart = unike(r.uavklart).filter(function (n) { return mangler.indexOf(n) < 0; });

    if (r.status === "oppfylt") {
      art.classList.add("ok");
      art.appendChild(el("p", "dom", "De valgte vilkårene er oppfylt"));
      art.appendChild(el("p", "forklaring", "Ut fra svarene dine er vilkårene på denne siden oppfylt. Det betyr ikke at inngrepet eller avgjørelsen er lovlig i alle henseender."));
    } else if (r.status === "mangler") {
      art.classList.add("ikke");
      art.appendChild(el("p", "dom", mangler.length === 1 ? "Ett vilkår er ikke oppfylt" : "Vilkår er ikke oppfylt"));
      art.appendChild(el("p", "forklaring", "Ut fra svarene dine svikter minst ett av de valgte vilkårene."));
    } else {
      art.classList.add("uavklart");
      art.appendChild(el("p", "dom", "Uavklart"));
      art.appendChild(el("p", "forklaring", "Ingen av de valgte vilkårene er avkreftet av svarene dine, men noe er ukjent. Resultatet avhenger av det som mangler."));
    }

    art.appendChild(liste("Ikke oppfylt", "liste-mangler", mangler));
    art.appendChild(liste(r.status === "mangler" ? "Også ukjent" : "Ukjent", "liste-uavklart", uavklart));
    boks.appendChild(art);

    boks.appendChild(el("p", "omfang",
      "Gjelder bare vilkårene i skjemaet, slik de er forenklet her. Andre regler og unntak er ikke vurdert, og dette er ingen juridisk avgjørelse."));
    if (window.Bevisspor) {
      window.Bevisspor.oppdater(boks, "rettigheter." + aktiv.id);
    }
  }

  /* ---------- Oppstart ---------- */

  function endret() {
    lesSkjema();
    skrivSkjema();
    merkEksempel(null);
    vis();
  }

  var skjema = $("skjema");
  skjema.addEventListener("change", endret);
  skjema.addEventListener("submit", function (e) { e.preventDefault(); });

  byggTemaer();
  var start = finnTema((location.hash || "").replace(/^#/, ""));
  velgTema(start || TEMAER[0], false);
  window.addEventListener("hashchange", function () {
    var t = finnTema((location.hash || "").replace(/^#/, ""));
    if (t && t !== aktiv) velgTema(t, false);
  });
})();
