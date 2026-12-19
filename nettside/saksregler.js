/* Saksregler for § 97 (milepæl 11). Ren logikk uten DOM.
   prøving() speiler Grunnloven.Saksnotat.vurderSak, og forskjeller() speiler
   Grunnloven.Saksnotat.forskjeller. tester/kontroller.cjs sammenligner begge
   med Lean, også etter lagring og gjenåpning. */
(function (rot) {
  "use strict";

  var SKJEMA = "grunnleanen-sak";
  var VERSJON = 1;
  var SVAR = ["ja", "nei", "ukjent"];
  var STATUSER = ["dokumentert", "omstridt", "ukjent"];
  var MODELL = {
    lean: "4.36.0",
    fil: "Grunnloven/Saksnotat.lean",
    definisjon: "Grunnloven.Saksnotat.vurderSak",
    bygger: "Grunnloven.Rettigheter.prøvingVedTilbakevirkning",
    teoremer: [
      { navn: "Grunnloven.Saksnotat.seksUtfall", utsagn: "De seks kombinasjonene av vurdering og saksanlegg gir utfallene i tabellen." },
      { navn: "Grunnloven.Saksnotat.faktaBrukesIkke", utsagn: "To saker med samme vurdering får samme utfall, uansett tidslinje, belegg og momenter." },
      { navn: "Grunnloven.Saksnotat.søksmålEndrerIkkeVurderingen", utsagn: "Et søksmål utløser prøvingsplikt etter § 89, men endrer ikke vurderingen etter § 97." },
      { navn: "Grunnloven.Saksnotat.presiseringBevares", utsagn: "Når en ukjent vurdering gjøres, går utfallet bare fra ukjent til et svar." },
      { navn: "Grunnloven.Saksnotat.ettEndretPremiss", utsagn: "Er ett moment endret og resten kjent og likt, peker sammenligningen ut nøyaktig det momentet." }
    ],
    premisser: [
      "Brukerens vurdering av om anvendelsen er forbudt tilbakevirkning, er inndata. Modellen avgjør den ikke.",
      "Bare § 89 og § 97 prøves. Andre grunnlag for motstrid, EMK P1-1 og overgangsregler holdes utenfor.",
      "Er sak reist, forutsettes det at anvendelsen er relevant for saken."
    ]
  };

  function erSvar(v) { return SVAR.indexOf(v) >= 0; }
  function tekst(v, maks) { return typeof v === "string" ? v.slice(0, maks || 4000) : ""; }

  /* Speiler vurderSak: (prøvingsplikt, tillater § 97 anvendelsen?). */
  function prøving(sakReist, vurdering) {
    var v = erSvar(vurdering) ? vurdering : "ukjent";
    return { plikt: !!sakReist, utfall: v === "ja" ? "nei" : v === "nei" ? "ja" : "ukjent" };
  }

  function utfallForSak(sak) {
    return [true, false].map(function (r) {
      var p = prøving(r, sak.vurdering);
      return { sakReist: r, plikt: p.plikt, utfall: p.utfall };
    });
  }

  function alleKombinasjoner() {
    var ut = [];
    SVAR.forEach(function (v) {
      [true, false].forEach(function (r) {
        var p = prøving(r, v);
        ut.push({ vurdering: v, sakReist: r, plikt: p.plikt, utfall: p.utfall });
      });
    });
    return ut;
  }

  function finn(liste, id) {
    for (var i = 0; i < liste.length; i++) if (liste[i].id === id) return liste[i];
    return null;
  }

  function momentverdi(sak, id) {
    var m = sak.momenter && sak.momenter[id];
    return m && m.verdi && m.verdi !== "ukjent" ? m.verdi : null;
  }

  /* Speiler Saksnotat.forskjeller: forskjell når verdien avviker eller er ukjent. */
  function forskjeller(sak, data) {
    return data.MOMENTER.filter(function (m) {
      return !(momentverdi(sak, m.id) === m.referanse && m.referanse != null);
    }).map(function (m) { return m.id; });
  }

  /* Sammenligning med referansesaken og med en annen sak (for eksempel eksempelsaken). */
  function sammenlign(sak, data, annen) {
    return data.MOMENTER.map(function (m) {
      var verdi = momentverdi(sak, m.id);
      var alt = verdi ? finn(m.alternativer, verdi) : null;
      var ref = finn(m.alternativer, m.referanse);
      var status = (sak.momenter && sak.momenter[m.id] && sak.momenter[m.id].status) || "ukjent";
      var annenVerdi = annen ? momentverdi(annen, m.id) : null;
      return {
        id: m.id,
        tittel: m.tittel,
        verdi: verdi,
        verdiTekst: alt ? alt.tekst : "Ukjent",
        retning: alt ? alt.retning : "ukjent",
        status: status,
        referanse: m.referanse,
        referanseTekst: ref ? ref.tekst : "",
        referanseAvsnitt: m.referanseAvsnitt,
        likDom: verdi === m.referanse,
        endretFraAnnen: annen ? verdi !== annenVerdi : false,
        annenTekst: annen ? (annenVerdi ? finn(m.alternativer, annenVerdi).tekst : "Ukjent") : null
      };
    });
  }

  /* Argumenter for og imot brudd. «støtte» sier hva sakens fakta gjør med argumentet. */
  function argumenter(sak, data) {
    var ut = { for: [], mot: [] };
    sammenlign(sak, data).forEach(function (r) {
      var m = finn(data.MOMENTER, r.id);
      ["for", "mot"].forEach(function (side) {
        var støtte = r.retning === "ukjent" ? "uavklart" : r.retning === side ? "støttet" : r.retning === "nøytral" ? "nøytral" : "svekket";
        ut[side].push({ moment: r.id, tittel: m.tittel, tekst: m[side].tekst, avsnitt: m[side].avsnitt, støtte: støtte, status: r.status });
      });
    });
    return ut;
  }

  /* Opplysninger modellen ikke bruker. Alt annet enn vurderingen og saksanlegget. */
  function ubrukte(sak, data) {
    var ut = [];
    ut.push((sak.hendelser || []).length + " hendelser i tidslinjen");
    ut.push((sak.belegg || []).length + " belegg");
    ut.push(data.MOMENTER.length + " momenter i avveiningen");
    ut.push("normvalget");
    ut.push("begrunnelsen og de åpne spørsmålene");
    return ut;
  }

  function nySak() {
    var momenter = {};
    (rot.Sakdata ? rot.Sakdata.MOMENTER : []).forEach(function (m) {
      momenter[m.id] = { verdi: "ukjent", status: "ukjent", merknad: "", belegg: [] };
    });
    return {
      skjema: SKJEMA, versjon: VERSJON, id: "sak-" + Date.now().toString(36), fiktiv: false,
      tittel: "Ny sak", problemstilling: "Er det i strid med Grunnloven § 97 å la den nye regelen gjelde i saken?",
      hendelser: [], belegg: [], momenter: momenter, norm: "ukjent", vurdering: "ukjent",
      begrunnelse: "", sakReist: false, åpneSpørsmål: []
    };
  }

  /* Leser og renser en sak. Ukjente verdier blir «ukjent», ukjente felt fjernes. */
  function rens(rå, data) {
    var feil = [];
    if (!rå || typeof rå !== "object") return { sak: null, feil: ["Filen inneholder ikke en sak."] };
    if (rå.skjema !== SKJEMA) feil.push("Ukjent filtype: forventet «" + SKJEMA + "».");
    if (rå.versjon !== VERSJON) feil.push("Ukjent versjon " + rå.versjon + ". Siden leser versjon " + VERSJON + ".");
    if (feil.length) return { sak: null, feil: feil };
    var ids = {};
    var belegg = (Array.isArray(rå.belegg) ? rå.belegg : []).slice(0, 200).map(function (b, i) {
      var id = tekst(b && b.id, 40) || "b" + (i + 1);
      ids[id] = true;
      return { id: id, tittel: tekst(b && b.tittel, 300), lenke: tekst(b && b.lenke, 1000), merknad: tekst(b && b.merknad, 1000) };
    });
    var bare = function (liste) { return (Array.isArray(liste) ? liste : []).filter(function (x) { return ids[x]; }); };
    var status = function (s) { return STATUSER.indexOf(s) >= 0 ? s : "ukjent"; };
    var hendelser = (Array.isArray(rå.hendelser) ? rå.hendelser : []).slice(0, 500).map(function (h, i) {
      return { id: tekst(h && h.id, 40) || "h" + (i + 1), dato: /^\d{4}-\d{2}-\d{2}$/.test(h && h.dato) ? h.dato : "",
        tekst: tekst(h && h.tekst, 2000), status: status(h && h.status), belegg: bare(h && h.belegg) };
    });
    var momenter = {};
    data.MOMENTER.forEach(function (m) {
      var r = (rå.momenter && rå.momenter[m.id]) || {};
      var lovlig = finn(m.alternativer, r.verdi) ? r.verdi : "ukjent";
      momenter[m.id] = { verdi: lovlig, status: lovlig === "ukjent" ? "ukjent" : status(r.status), merknad: tekst(r.merknad, 2000), belegg: bare(r.belegg) };
    });
    var normer = data.NORMER.map(function (n) { return n.id; });
    return {
      sak: {
        skjema: SKJEMA, versjon: VERSJON, id: tekst(rå.id, 80) || "sak", fiktiv: rå.fiktiv === true,
        tittel: tekst(rå.tittel, 300) || "Uten tittel", problemstilling: tekst(rå.problemstilling, 2000),
        hendelser: hendelser, belegg: belegg, momenter: momenter,
        norm: normer.indexOf(rå.norm) >= 0 ? rå.norm : "ukjent",
        vurdering: erSvar(rå.vurdering) ? rå.vurdering : "ukjent",
        begrunnelse: tekst(rå.begrunnelse, 4000), sakReist: rå.sakReist === true,
        åpneSpørsmål: (Array.isArray(rå.åpneSpørsmål) ? rå.åpneSpørsmål : []).slice(0, 100).map(function (s) { return tekst(s, 1000); }).filter(Boolean)
      },
      feil: []
    };
  }

  function tilJson(sak) { return JSON.stringify(sak, null, 2); }

  function fraJson(streng, data) {
    var rå;
    try { rå = JSON.parse(streng); } catch (e) { return { sak: null, feil: ["Filen er ikke gyldig JSON."] }; }
    return rens(rå, data);
  }

  /* ---------- Saksnotat ---------- */

  function esc(s) {
    return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c];
    });
  }
  function avsnittNr(k, data) { var a = data.AVSNITT[k]; return a && a.avsnitt ? a.avsnitt : Math.floor(Number(k)); }
  function avsnittListe(liste, data) {
    var nr = [];
    liste.forEach(function (k) { var n = avsnittNr(k, data); if (nr.indexOf(n) < 0) nr.push(n); });
    return nr.map(function (n) { return "<a href='#avsnitt-" + n + "'>" + n + "</a>"; }).join(", ");
  }
  function merke(navn) { return '<span class="merke m-' + navn.toLowerCase().replace(/[^a-zæøå]/g, "") + '">' + esc(navn) + "</span>"; }
  function beleggLenker(liste) {
    return (liste || []).map(function (id) { return "<a href='#belegg-" + esc(id) + "'>" + esc(id) + "</a>"; }).join(", ");
  }
  var SVARORD = { ja: "Ja", nei: "Nei", ukjent: "Ukjent" };

  function lagNotat(sak, data, valg) {
    valg = valg || {};
    var dato = valg.dato || new Date().toISOString().slice(0, 10);
    var k = data.KILDE;
    var rader = sammenlign(sak, data, valg.sammenlign || null);
    var arg = argumenter(sak, data);
    var avvik = forskjeller(sak, data);
    var brukteAvsnitt = {};
    data.MOMENTER.forEach(function (m) {
      m.referanseAvsnitt.concat(m.for.avsnitt, m.mot.avsnitt).forEach(function (a) { brukteAvsnitt[a] = true; });
    });
    [63, 64, 65, 66, 67, 116].forEach(function (a) { brukteAvsnitt[a] = true; });
    data.NORMER.forEach(function (n) { n.avsnitt.forEach(function (a) { brukteAvsnitt[a] = true; }); });
    var norm = finn(data.NORMER, sak.norm) || finn(data.NORMER, "ukjent");
    var u = utfallForSak(sak);
    var h = [];
    h.push("<!doctype html>", '<html lang="nb"><head><meta charset="utf-8">',
      '<meta name="viewport" content="width=device-width, initial-scale=1">',
      "<title>Saksnotat – " + esc(sak.tittel) + "</title>",
      "<style>body{font:16px/1.55 Georgia,serif;max-width:52rem;margin:2rem auto;padding:0 1rem;color:#1d1d1b;background:#fdfcf8}" +
      "h1{font-size:1.7rem;line-height:1.2}h2{margin-top:2rem;border-bottom:1px solid #ccc}table{border-collapse:collapse;width:100%;margin:.5rem 0}" +
      "th,td{border:1px solid #bbb;padding:.35rem .5rem;text-align:left;vertical-align:top}th{background:#eee}" +
      ".merke{display:inline-block;font:600 .72rem/1.4 system-ui,sans-serif;padding:0 .4rem;border-radius:.6rem;margin:0 .15rem;white-space:nowrap}" +
      ".m-formeltbevist{background:#dbeafe}.m-rettskildestøttet{background:#dcfce7}.m-tolkningsavhengig{background:#fef3c7}.m-uavklart{background:#fee2e2}" +
      "blockquote{margin:.3rem 0 .8rem 1rem;padding-left:.8rem;border-left:3px solid #999}.liten{font-size:.88rem;color:#444}code{font-size:.9em}" +
      "@media print{a{color:inherit}}</style></head><body>");
    h.push("<p class=\"liten\">Saksnotat fra Grunnleanen · laget " + esc(dato) + " · modell " + esc(MODELL.fil) + " (Lean " + esc(MODELL.lean) + ")" +
      (sak.fiktiv ? " · <b>Fiktiv sak</b>" : "") + "</p>");
    h.push("<h1>" + esc(sak.tittel) + "</h1>");
    h.push("<h2>Problemstilling</h2><p>" + esc(sak.problemstilling) + "</p>");

    h.push("<h2>Merking</h2><table><tr><th>Merking</th><th>Hva du kan kontrollere</th></tr>" +
      "<tr><td>" + merke("Formelt bevist") + "</td><td>Hvilken slutning Lean har kontrollert gitt premissene</td></tr>" +
      "<tr><td>" + merke("Rettskildestøttet") + "</td><td>Hvilket sted i kilden som støtter påstanden</td></tr>" +
      "<tr><td>" + merke("Tolkningsavhengig") + "</td><td>Hvilket valg som kan endre utfallet</td></tr>" +
      "<tr><td>" + merke("Uavklart") + "</td><td>Hvilke opplysninger eller vurderinger som mangler</td></tr></table>");

    h.push("<h2>Tidslinje</h2><table><tr><th>Dato</th><th>Hendelse</th><th>Status</th><th>Belegg</th></tr>");
    (sak.hendelser || []).slice().sort(function (a, b) { return (a.dato || "9999").localeCompare(b.dato || "9999"); }).forEach(function (e) {
      h.push("<tr><td>" + esc(e.dato || "–") + "</td><td>" + esc(e.tekst) + (e.status !== "dokumentert" ? " " + merke("Uavklart") : "") +
        "</td><td>" + esc(e.status) + "</td><td>" + (beleggLenker(e.belegg) || "–") + "</td></tr>");
    });
    if (!(sak.hendelser || []).length) h.push('<tr><td colspan="4">Ingen hendelser er ført inn.</td></tr>');
    h.push("</table>");

    h.push("<h2>Rettskilde</h2><p>" + merke("Rettskildestøttet") + " " + esc(k.tittel) + ". " + esc(k.parter) + ". " + esc(k.resultat) + "</p>" +
      '<p class="liten">Nettkilde: <a href=\'' + esc(k.url) + '\'>' + esc(k.url) + "</a><br>Lokal kopi: <code>kilder/rettspraksis/sak2015-1740.pdf</code>, SHA-256 <code>" +
      esc(k.sha256) + "</code>, kontrollert " + esc(k.kontrollert) + ".</p>");
    h.push("<h3>Normvalg</h3><p>" + merke("Tolkningsavhengig") + (sak.norm === "ukjent" ? merke("Uavklart") : "") + " Valgt norm: " + esc(norm.tekst) +
      (norm.avsnitt.length ? " (avsnitt " + avsnittListe(norm.avsnitt, data) + ")" : "") + ". Alternativer: " +
      data.NORMER.filter(function (n) { return n.id !== "ukjent" && n.id !== sak.norm; }).map(function (n) {
        return esc(n.tekst) + " (avsnitt " + avsnittListe(n.avsnitt, data) + ")";
      }).join("; ") + ".</p>");

    h.push("<h2>Momenter og forskjeller fra dommen</h2><p>" + merke("Rettskildestøttet") +
      " Høyesteretts vurdering for Hagen står i kolonnen «Dommen». " + (avvik.length ? avvik.length + " av " + data.MOMENTER.length +
      " momenter skiller seg fra dommen eller er ukjent. Hver forskjell svekker analogien." : "Alle momentene er like som i dommen.") + "</p>");
    h.push("<table><tr><th>Moment</th><th>Saken</th><th>Status</th><th>Dommen</th>" + (valg.sammenlign ? "<th>Sammenlignet sak</th>" : "") + "<th>Belegg</th></tr>");
    rader.forEach(function (r) {
      var m = sak.momenter[r.id] || {};
      h.push("<tr><td>" + esc(r.tittel) + "</td><td>" + esc(r.verdiTekst) + (r.likDom ? "" : " " + merke(r.verdi ? "Tolkningsavhengig" : "Uavklart")) +
        (m.merknad ? '<br><span class="liten">' + esc(m.merknad) + "</span>" : "") + "</td><td>" + esc(r.status) +
        (r.status === "omstridt" ? " " + merke("Uavklart") : "") + "</td><td>" + esc(r.referanseTekst) + " (avsnitt " + avsnittListe(r.referanseAvsnitt, data) + ")" +
        (r.likDom ? "" : "<br><b>Forskjell</b>") + "</td>" +
        (valg.sammenlign ? "<td>" + esc(r.annenTekst) + (r.endretFraAnnen ? "<br><b>Endret</b>" : "") + "</td>" : "") +
        "<td>" + (beleggLenker(m.belegg) || "–") + "</td></tr>");
    });
    h.push("</table>");

    h.push("<h2>Argumenter</h2><p>" + merke("Rettskildestøttet") + merke("Tolkningsavhengig") +
      " Hvert argument viser til domsavsnitt. «Støttet» betyr at sakens fakta peker samme vei som argumentet.</p>");
    h.push("<table><tr><th>For brudd på § 97</th><th>Mot brudd på § 97</th></tr>");
    for (var i = 0; i < arg.for.length; i++) {
      var a = arg.for[i], b = arg.mot[i];
      h.push("<tr><td><b>" + esc(a.tittel) + "</b> (" + esc(a.støtte) + ")<br>" + esc(a.tekst) + " Avsnitt " + avsnittListe(a.avsnitt, data) +
        ".</td><td><b>" + esc(b.tittel) + "</b> (" + esc(b.støtte) + ")<br>" + esc(b.tekst) + " Avsnitt " + avsnittListe(b.avsnitt, data) + ".</td></tr>");
    }
    h.push("</table>");

    h.push("<h2>Vurdering og betinget konklusjon</h2>");
    h.push("<p>" + merke("Tolkningsavhengig") + (sak.vurdering === "ukjent" ? merke("Uavklart") : "") + " Er anvendelsen forbudt tilbakevirkning? Brukerens vurdering: <b>" +
      esc(SVARORD[sak.vurdering]) + "</b>.</p>");
    if (sak.begrunnelse) h.push("<p>" + esc(sak.begrunnelse) + "</p>");
    h.push("<p>" + merke("Formelt bevist") + " Gitt vurderingen og premissene under gir modellen:</p>");
    h.push("<table><tr><th>Sak for domstolen</th><th>Prøvingsplikt etter § 89</th><th>Tillater § 97 anvendelsen?</th></tr>");
    u.forEach(function (r) {
      h.push("<tr><td>" + (r.sakReist ? "Ja" : "Nei") + (r.sakReist === sak.sakReist ? " (saken nå)" : "") + "</td><td>" + (r.plikt ? "Ja" : "Nei") +
        "</td><td>" + esc(SVARORD[r.utfall]) + "</td></tr>");
    });
    h.push("</table>");
    h.push("<p class=\"liten\">Konklusjonen er betinget: den gjelder bare hvis vurderingen over er riktig. Et søksmål endrer prøvingsplikten, ikke vurderingen etter § 97.</p>");

    h.push("<h3>Modell, teoremer og premisser</h3><p>Modellversjon: <code>" + esc(MODELL.fil) + "</code>, Lean " + esc(MODELL.lean) +
      ". Definisjon: <code>" + esc(MODELL.definisjon) + "</code>, bygd på <code>" + esc(MODELL.bygger) + "</code>.</p><ul>");
    MODELL.teoremer.forEach(function (t) { h.push("<li>" + merke("Formelt bevist") + " <code>" + esc(t.navn) + "</code>: " + esc(t.utsagn) + "</li>"); });
    h.push("</ul><p>Premisser:</p><ul>");
    MODELL.premisser.forEach(function (p) { h.push("<li>" + esc(p) + "</li>"); });
    h.push("</ul><p>Opplysninger modellen ikke bruker: " + esc(ubrukte(sak, data).join(", ")) + ". De påvirker argumentene, ikke utfallet.</p>");

    h.push("<h2>Åpne spørsmål</h2><ul>");
    var åpne = (sak.åpneSpørsmål || []).slice();
    rader.forEach(function (r) { if (!r.verdi) åpne.push("Momentet «" + r.tittel + "» er ukjent."); else if (r.status === "omstridt") åpne.push("Momentet «" + r.tittel + "» er omstridt."); });
    (sak.hendelser || []).forEach(function (e) { if (e.status !== "dokumentert") åpne.push("Hendelse (" + (e.dato || "uten dato") + ") er " + e.status + ": " + e.tekst); });
    if (sak.vurdering === "ukjent") åpne.push("Vurderingen etter § 97 er ikke gjort.");
    if (sak.norm === "ukjent") åpne.push("Normen er ikke valgt.");
    if (!åpne.length) h.push("<li>Ingen registrert.</li>");
    åpne.forEach(function (s) { h.push("<li>" + merke("Uavklart") + " " + esc(s) + "</li>"); });
    h.push("</ul>");

    h.push("<h2>Belegg</h2><ul>");
    (sak.belegg || []).forEach(function (b) {
      var lenke = b.lenke ? (/^https?:\/\//.test(b.lenke) ? "<a href='" + esc(b.lenke) + "'>" + esc(b.lenke) + "</a>" : "<code>" + esc(b.lenke) + "</code>") : "ingen lenke";
      h.push('<li id="belegg-' + esc(b.id) + '"><b>' + esc(b.id) + "</b> " + esc(b.tittel) + ". " + lenke + (b.merknad ? ". " + esc(b.merknad) : "") + "</li>");
    });
    if (!(sak.belegg || []).length) h.push("<li>Ingen belegg er ført inn.</li>");
    h.push("</ul>");

    h.push("<h2>Domsavsnitt som er brukt</h2><p class=\"liten\">Ordrette utdrag fra " + esc(k.kort) + ". Les hele avsnittet i kilden.</p>");
    var vist = {};
    Object.keys(data.AVSNITT).sort(function (a, b) { return Number(a) - Number(b); }).forEach(function (key) {
      if (!brukteAvsnitt[key] && !brukteAvsnitt[Number(key)]) return;
      var a = data.AVSNITT[key], n = avsnittNr(key, data);
      var id = vist[n] ? "" : ' id="avsnitt-' + n + '"';
      vist[n] = true;
      h.push("<p" + id + "><b>Avsnitt " + n + "</b> · " + esc(a.rolle) + "</p><blockquote>«" + esc(a.sitat) + "»</blockquote>");
    });
    h.push("<p class=\"liten\">Notatet er laget av en forenklet modell og er ingen juridisk avgjørelse eller rådgivning.</p></body></html>");
    return h.join("\n");
  }

  var api = {
    SKJEMA: SKJEMA, VERSJON: VERSJON, SVAR: SVAR, STATUSER: STATUSER, MODELL: MODELL,
    prøving: prøving, utfallForSak: utfallForSak, alleKombinasjoner: alleKombinasjoner,
    forskjeller: forskjeller, sammenlign: sammenlign, argumenter: argumenter, ubrukte: ubrukte,
    nySak: nySak, rens: rens, tilJson: tilJson, fraJson: fraJson, lagNotat: lagNotat
  };
  rot.Saksregler = api;
  if (typeof module !== "undefined" && module.exports) module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);
