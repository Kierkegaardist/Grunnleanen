/* Saksnotat om § 97: bare grensesnitt. Logikken ligger i saksregler.js, dataene i sakdata.js. */
(function () {
  "use strict";

  var $ = function (id) { return document.getElementById(id); };
  var D = window.Sakdata, R = window.Saksregler;
  if (!D || !R) { $("mangler-fil").hidden = false; return; }

  var NØKKEL = "grunnleanen.sak.v1";
  var SVARNAVN = { ja: "Ja", nei: "Nei", ukjent: "Ukjent" };
  var STØTTE = { støttet: "Støttet av sakens fakta", svekket: "Svekket av sakens fakta", nøytral: "Nøytralt", uavklart: "Uavklart" };
  var sak = null;
  var lagring = "ingen";

  function el(tag, klasse, tekst) {
    var e = document.createElement(tag);
    if (klasse) e.className = klasse;
    if (tekst != null) e.textContent = tekst;
    return e;
  }
  function kopi(x) { return JSON.parse(JSON.stringify(x)); }
  function melding(t) { $("melding").textContent = t; }
  function avsnittNr(k) { var a = D.AVSNITT[k]; return a && a.avsnitt ? a.avsnitt : Math.floor(Number(k)); }
  function avsnittLenker(liste) {
    var frag = document.createDocumentFragment(), sett = [];
    liste.forEach(function (k) {
      var n = avsnittNr(k);
      if (sett.indexOf(n) >= 0) return;
      if (sett.length) frag.appendChild(document.createTextNode(", "));
      sett.push(n);
      var a = el("a", null, String(n));
      a.href = "#avsnitt-" + n;
      frag.appendChild(a);
    });
    return frag;
  }
  function idListe(s) { return String(s || "").split(/[\s,;]+/).filter(Boolean); }

  /* ---------- Lagring ---------- */

  function lesLagret() {
    try {
      var rå = localStorage.getItem(NØKKEL);
      if (!rå) return null;
      var r = R.rens(JSON.parse(rå), D);
      return r.sak;
    } catch (e) { return null; }
  }
  function lagre() {
    if (lagring !== "nettleser") return;
    try {
      localStorage.setItem(NØKKEL, R.tilJson(sak));
      melding("Lagret i denne nettleseren " + new Date().toLocaleTimeString("nb-NO", { hour: "2-digit", minute: "2-digit" }) + ".");
    } catch (e) { melding("Nettleseren nektet lagring. Last ned saksfilen i stedet."); }
  }
  function settLagring(v) {
    lagring = v === "nettleser" ? "nettleser" : "ingen";
    var r = document.querySelectorAll('input[name="lagring"]');
    for (var i = 0; i < r.length; i++) r[i].checked = r[i].value === lagring;
    if (lagring === "nettleser") lagre();
    else {
      try { localStorage.removeItem(NØKKEL); } catch (e) { /* ingen lagring tilgjengelig */ }
      melding("Saken lagres ikke i nettleseren. Bruk «Last ned saksfil» for å ta vare på den.");
    }
  }

  function lastNed(navn, innhold, type) {
    var blob = new Blob([innhold], { type: type });
    var a = el("a");
    a.href = URL.createObjectURL(blob);
    a.download = navn;
    document.body.appendChild(a);
    a.click();
    setTimeout(function () { URL.revokeObjectURL(a.href); a.remove(); }, 1000);
  }
  function filnavn(s) { return String(s).toLowerCase().replace(/[^a-z0-9æøå-]+/g, "-").replace(/^-+|-+$/g, "") || "sak"; }

  /* ---------- Bygging ---------- */

  function åpne(ny, tekst) {
    sak = R.rens(kopi(ny), D).sak;
    byggAlt();
    lagre();
    if (tekst) melding(tekst);
  }

  function byggAlt() {
    $("tittel").value = sak.tittel;
    $("problemstilling").value = sak.problemstilling;
    $("fiktiv").hidden = !sak.fiktiv;
    $("begrunnelse").value = sak.begrunnelse;
    $("aapne").value = sak.åpneSpørsmål.join("\n");
    $("norm").value = sak.norm;
    $("sak-reist").checked = sak.sakReist;
    var v = document.querySelectorAll('input[name="vurdering"]');
    for (var i = 0; i < v.length; i++) {
      v[i].checked = v[i].value === sak.vurdering;
      v[i].parentNode.classList.toggle("valgt", v[i].checked);
    }
    byggHendelser();
    byggBelegg();
    byggMomenter();
    vis();
  }

  function celleInput(verdi, onInput, opts) {
    opts = opts || {};
    var inp = el(opts.flerlinje ? "textarea" : "input");
    if (!opts.flerlinje) inp.type = opts.type || "text";
    if (opts.flerlinje) inp.rows = 2;
    inp.value = verdi;
    if (opts.etikett) inp.setAttribute("aria-label", opts.etikett);
    if (opts.plassholder) inp.placeholder = opts.plassholder;
    inp.addEventListener("input", function () { onInput(inp.value); endret(); });
    return inp;
  }
  function statusValg(verdi, onChange, etikett) {
    var s = el("select");
    s.setAttribute("aria-label", etikett);
    R.STATUSER.forEach(function (st) { var o = el("option", null, st); o.value = st; s.appendChild(o); });
    s.value = verdi;
    s.addEventListener("change", function () { onChange(s.value); endret(); });
    return s;
  }
  function slettKnapp(etikett, fn) {
    var b = el("button", "slett", "Fjern");
    b.type = "button";
    b.setAttribute("aria-label", etikett);
    b.addEventListener("click", function () { fn(); byggAlt(); lagre(); });
    return b;
  }

  function byggHendelser() {
    var t = $("hendelser");
    t.textContent = "";
    var hode = el("tr");
    ["Dato", "Hendelse", "Status", "Belegg", ""].forEach(function (x) { hode.appendChild(el("th", null, x)); });
    t.appendChild(hode);
    if (!sak.hendelser.length) {
      var tom = el("tr"), td = el("td", "tom", "Ingen hendelser ennå.");
      td.colSpan = 5; tom.appendChild(td); t.appendChild(tom);
    }
    sak.hendelser.forEach(function (h, i) {
      var tr = el("tr");
      tr.className = "status-" + h.status;
      var n = "hendelse " + (i + 1);
      [celleInput(h.dato, function (v) { h.dato = /^\d{4}-\d{2}-\d{2}$/.test(v) ? v : ""; }, { type: "date", etikett: "Dato for " + n }),
        celleInput(h.tekst, function (v) { h.tekst = v; }, { flerlinje: true, etikett: "Beskrivelse av " + n }),
        statusValg(h.status, function (v) { h.status = v; tr.className = "status-" + v; }, "Status for " + n),
        celleInput(h.belegg.join(", "), function (v) { h.belegg = idListe(v); }, { etikett: "Belegg for " + n, plassholder: "b1, b2" }),
        slettKnapp("Fjern " + n, function () { sak.hendelser.splice(i, 1); })
      ].forEach(function (x) { var td = el("td"); td.appendChild(x); tr.appendChild(td); });
      t.appendChild(tr);
    });
  }

  function byggBelegg() {
    var t = $("belegg");
    t.textContent = "";
    var hode = el("tr");
    ["Id", "Tittel", "Lenke", "Merknad", ""].forEach(function (x) { hode.appendChild(el("th", null, x)); });
    t.appendChild(hode);
    if (!sak.belegg.length) {
      var tom = el("tr"), td = el("td", "tom", "Ingen belegg ennå.");
      td.colSpan = 5; tom.appendChild(td); t.appendChild(tom);
    }
    sak.belegg.forEach(function (b, i) {
      var tr = el("tr");
      var lenkeCelle = el("td");
      lenkeCelle.appendChild(celleInput(b.lenke, function (v) { b.lenke = v; }, { etikett: "Lenke for " + b.id }));
      if (b.lenke) {
        var a = el("a", "beleggslenke", "Åpne");
        a.href = b.lenke;
        a.rel = "noopener";
        lenkeCelle.appendChild(a);
      }
      tr.appendChild(el("td", "id", b.id));
      var c2 = el("td"); c2.appendChild(celleInput(b.tittel, function (v) { b.tittel = v; }, { etikett: "Tittel for " + b.id })); tr.appendChild(c2);
      tr.appendChild(lenkeCelle);
      var c4 = el("td"); c4.appendChild(celleInput(b.merknad, function (v) { b.merknad = v; }, { etikett: "Merknad for " + b.id })); tr.appendChild(c4);
      var c5 = el("td"); c5.appendChild(slettKnapp("Fjern " + b.id, function () { sak.belegg.splice(i, 1); })); tr.appendChild(c5);
      t.appendChild(tr);
    });
  }

  function byggMomenter() {
    var boks = $("momenter");
    boks.textContent = "";
    D.MOMENTER.forEach(function (m) {
      var mv = sak.momenter[m.id];
      var kort = el("article", "moment");
      kort.id = "moment-" + m.id;
      var hode = el("div", "moment-hode");
      hode.appendChild(el("h3", null, m.tittel));
      var merker = el("p", "moment-merker");
      merker.id = "merker-" + m.id;
      hode.appendChild(merker);
      kort.appendChild(hode);

      var rad = el("div", "moment-rad");
      var valg = el("div", "moment-valg");
      var lab = el("label", null, m.spørsmål);
      var sel = el("select");
      sel.id = "verdi-" + m.id;
      lab.htmlFor = sel.id;
      var uk = el("option", null, "Ukjent"); uk.value = "ukjent"; sel.appendChild(uk);
      m.alternativer.forEach(function (a) { var o = el("option", null, a.tekst); o.value = a.id; sel.appendChild(o); });
      sel.value = mv.verdi;
      var st = statusValg(mv.status, function (v) { mv.status = v; }, "Status for " + m.tittel);
      sel.addEventListener("change", function () {
        mv.verdi = sel.value;
        if (mv.verdi === "ukjent") { mv.status = "ukjent"; st.value = "ukjent"; }
        else if (mv.status === "ukjent") { mv.status = "dokumentert"; st.value = "dokumentert"; }
        endret();
      });
      valg.appendChild(lab);
      valg.appendChild(sel);
      var lab2 = el("label", "liten", "Status");
      valg.appendChild(lab2);
      valg.appendChild(st);
      var lab3 = el("label", "liten", "Merknad og belegg");
      valg.appendChild(lab3);
      valg.appendChild(celleInput(mv.merknad, function (v) { mv.merknad = v; }, { flerlinje: true, etikett: "Merknad for " + m.tittel }));
      valg.appendChild(celleInput(mv.belegg.join(", "), function (v) { mv.belegg = idListe(v); }, { etikett: "Belegg for " + m.tittel, plassholder: "b1, b2" }));
      rad.appendChild(valg);

      var ref = el("div", "moment-ref");
      ref.appendChild(el("p", "liste-tittel", "Høyesterett om Hagen"));
      var refAlt = m.alternativer.filter(function (a) { return a.id === m.referanse; })[0];
      var rp = el("p", null, refAlt.tekst + " (avsnitt ");
      rp.appendChild(avsnittLenker(m.referanseAvsnitt));
      rp.appendChild(document.createTextNode(")."));
      ref.appendChild(rp);
      var eksAlt = m.alternativer.filter(function (a) { return a.id === D.EKSEMPEL.momenter[m.id].verdi; })[0];
      ref.appendChild(el("p", "liste-tittel", "Eksempelsaken"));
      ref.appendChild(el("p", null, eksAlt ? eksAlt.tekst : "Ukjent"));
      rad.appendChild(ref);
      kort.appendChild(rad);

      var arg = el("div", "argumenter");
      ["for", "mot"].forEach(function (side) {
        var a = el("div", "argument arg-" + side);
        a.id = "arg-" + side + "-" + m.id;
        a.appendChild(el("p", "liste-tittel", side === "for" ? "For brudd på § 97" : "Mot brudd på § 97"));
        var p = el("p", null, m[side].tekst + " Avsnitt ");
        p.appendChild(avsnittLenker(m[side].avsnitt));
        p.appendChild(document.createTextNode("."));
        a.appendChild(p);
        a.appendChild(el("p", "stotte"));
        arg.appendChild(a);
      });
      kort.appendChild(arg);
      boks.appendChild(kort);
    });
  }

  function byggStatisk() {
    var norm = $("norm");
    D.NORMER.forEach(function (n) { var o = el("option", null, n.tekst); o.value = n.id; norm.appendChild(o); });
    var k = D.KILDE;
    var info = $("kildeinfo");
    info.appendChild(document.createTextNode(k.tittel + ". " + k.parter + ". " + k.resultat + " "));
    var a1 = el("a", null, "Dommen på domstol.no"); a1.href = k.url; a1.rel = "noopener";
    var a2 = el("a", null, "lokal kopi (PDF)"); a2.href = k.lokal;
    var a3 = el("a", null, "uttrukket tekst"); a3.href = k.tekst;
    [a1, document.createTextNode(" · "), a2, document.createTextNode(" · "), a3,
      document.createTextNode(". Kontrollert " + k.kontrollert + ".")].forEach(function (x) { info.appendChild(x); });
    var liste = $("avsnittliste"), vist = {};
    Object.keys(D.AVSNITT).sort(function (a, b) { return Number(a) - Number(b); }).forEach(function (key) {
      var a = D.AVSNITT[key], n = avsnittNr(key);
      var p = el("p", "avsnitt-hode");
      if (!vist[n]) { p.id = "avsnitt-" + n; vist[n] = true; }
      p.appendChild(el("b", null, "Avsnitt " + n));
      p.appendChild(document.createTextNode(" · " + a.rolle));
      liste.appendChild(p);
      liste.appendChild(el("blockquote", "sitat", "«" + a.sitat + "»"));
    });
  }

  /* ---------- Visning av utledet resultat ---------- */

  function vis() {
    var rader = R.sammenlign(sak, D, sak.id === D.EKSEMPEL.id ? null : D.EKSEMPEL);
    var avvik = R.forskjeller(sak, D);
    var arg = R.argumenter(sak, D);
    rader.forEach(function (r) {
      var merker = $("merker-" + r.id);
      merker.textContent = "";
      var leggTil = function (t, k) { merker.appendChild(el("span", "merke " + k, t)); };
      if (!r.verdi) leggTil("Ukjent", "m-uavklart");
      else if (r.likDom) leggTil("Som i dommen", "m-lik");
      else leggTil("Skiller seg fra dommen", "m-ulik");
      if (r.status === "omstridt") leggTil("Omstridt", "m-uavklart");
      if (r.endretFraAnnen) leggTil("Endret fra eksempelsaken", "m-endret");
      $("moment-" + r.id).classList.toggle("avvik", !r.likDom);
    });
    ["for", "mot"].forEach(function (side) {
      arg[side].forEach(function (a) {
        var boks = $("arg-" + side + "-" + a.moment);
        boks.dataset.stotte = a.støtte;
        boks.querySelector(".stotte").textContent = STØTTE[a.støtte];
      });
    });
    $("avvik").textContent = avvik.length
      ? avvik.length + " av " + D.MOMENTER.length + " momenter skiller seg fra dommen eller er ukjente: " +
        rader.filter(function (r) { return avvik.indexOf(r.id) >= 0; }).map(function (r) { return r.tittel.toLowerCase(); }).join(", ") +
        ". Hver forskjell svekker analogien til HR-2016-389-A."
      : "Alle momentene er like som i HR-2016-389-A. Analogien er så sterk som modellen kan vise.";

    var boks = $("utfall");
    boks.textContent = "";
    var art = el("article", "kort");
    var nå = R.prøving(sak.sakReist, sak.vurdering);
    art.classList.add(nå.utfall === "ja" ? "ok" : nå.utfall === "nei" ? "ikke" : "uavklart");
    art.appendChild(el("p", "paragraf", "§§ 89 og 97"));
    art.appendChild(el("h3", null, "Tillater § 97 anvendelsen?"));
    art.appendChild(el("p", "dom", nå.utfall === "ja" ? "Ja, gitt vurderingen" : nå.utfall === "nei" ? "Nei, § 97 sperrer" : "Uavklart"));
    art.appendChild(el("p", "forklaring", nå.utfall === "ukjent"
      ? "Du har ikke vurdert om anvendelsen er forbudt tilbakevirkning. Modellen gir ikke noe svar uten den vurderingen."
      : "Konklusjonen er betinget av vurderingen din. " + (nå.plikt ? "Saken er for domstolen, så retten har plikt til å prøve lovens forhold til Grunnloven (§ 89)." : "Ingen sak er reist, så § 89 gir ingen prøvingsplikt. Vurderingen etter § 97 er den samme.")));
    boks.appendChild(art);

    var t = el("table", "seks");
    t.id = "seks-utfall";
    var cap = el("caption", null, "Alle seks kombinasjoner. Radene for din vurdering er markert.");
    t.appendChild(cap);
    var hr = el("tr");
    ["Vurdering", "Sak for domstolen", "Prøvingsplikt (§ 89)", "§ 97 tillater"].forEach(function (x) { hr.appendChild(el("th", null, x)); });
    t.appendChild(hr);
    R.alleKombinasjoner().forEach(function (k) {
      var tr = el("tr");
      if (k.vurdering === sak.vurdering) tr.className = k.sakReist === sak.sakReist ? "aktiv naa" : "aktiv";
      tr.dataset.vurdering = k.vurdering;
      tr.dataset.sakReist = String(k.sakReist);
      [SVARNAVN[k.vurdering], k.sakReist ? "Ja" : "Nei", k.plikt ? "Ja" : "Nei", SVARNAVN[k.utfall]].forEach(function (x) { tr.appendChild(el("td", null, x)); });
      t.appendChild(tr);
    });
    boks.appendChild(t);

    boks.appendChild(el("p", "liste-tittel", "Opplysninger modellen ikke bruker"));
    var ul = el("ul", "vilkarliste ubrukte");
    ul.id = "ubrukte";
    R.ubrukte(sak, D).forEach(function (x) { ul.appendChild(el("li", null, x)); });
    boks.appendChild(ul);
    boks.appendChild(el("p", "omfang", "Disse opplysningene styrer argumentene og forskjellene over, men ikke utfallet. Det er bevist i Lean (faktaBrukesIkke)."));
    if (window.Bevisspor) window.Bevisspor.oppdater(boks, "sak.tilbakevirkning");
  }

  function endret() { vis(); lagre(); }

  /* ---------- Hendelser ---------- */

  document.querySelectorAll("[data-felt]").forEach(function (inp) {
    var felt = inp.dataset.felt;
    inp.addEventListener(inp.tagName === "SELECT" ? "change" : "input", function () { sak[felt] = inp.value; endret(); });
  });
  $("aapne").addEventListener("input", function () {
    sak.åpneSpørsmål = $("aapne").value.split(/\r?\n/).map(function (s) { return s.trim(); }).filter(Boolean);
    endret();
  });
  $("vurdering-skjema").addEventListener("change", function (e) {
    if (e.target.name === "vurdering") {
      sak.vurdering = e.target.value;
      var v = document.querySelectorAll('input[name="vurdering"]');
      for (var i = 0; i < v.length; i++) v[i].parentNode.classList.toggle("valgt", v[i].checked);
      endret();
    }
  });
  $("vurdering-skjema").addEventListener("submit", function (e) { e.preventDefault(); });
  $("sak-reist").addEventListener("change", function () { sak.sakReist = $("sak-reist").checked; endret(); });

  $("ny-sak").addEventListener("click", function () { åpne(R.nySak(), "Ny sak. Alle momenter og vurderingen står som ukjent."); });
  $("last-eksempel").addEventListener("click", function () { åpne(D.EKSEMPEL, "Eksempelsaken er åpnet."); });
  $("last-variant").addEventListener("click", function () { åpne(D.VARIANT, "Den ukjente varianten er åpnet. Ett faktum er endret."); });
  $("ny-hendelse").addEventListener("click", function () {
    sak.hendelser.push({ id: "h" + Date.now().toString(36), dato: "", tekst: "", status: "ukjent", belegg: [] });
    byggHendelser(); endret();
  });
  $("nytt-belegg").addEventListener("click", function () {
    var n = 1;
    while (sak.belegg.some(function (b) { return b.id === "b" + n; })) n++;
    sak.belegg.push({ id: "b" + n, tittel: "", lenke: "", merknad: "" });
    byggBelegg(); endret();
  });
  document.querySelectorAll('input[name="lagring"]').forEach(function (r) {
    r.addEventListener("change", function () { if (r.checked) settLagring(r.value); });
  });
  $("last-ned").addEventListener("click", function () {
    lastNed(filnavn(sak.tittel) + ".json", R.tilJson(sak), "application/json");
    melding("Saksfilen er lastet ned.");
  });
  $("aapne-fil").addEventListener("change", function () {
    var fil = this.files && this.files[0];
    if (!fil) return;
    var leser = new FileReader();
    var input = this;
    leser.onload = function () {
      var r = R.fraJson(String(leser.result), D);
      if (!r.sak) melding("Kunne ikke åpne filen: " + r.feil.join(" "));
      else åpne(r.sak, "Saksfilen «" + fil.name + "» er åpnet.");
      input.value = "";
    };
    leser.readAsText(fil);
  });
  $("eksporter").addEventListener("click", function () {
    var html = R.lagNotat(sak, D, { sammenlign: sak.id === D.EKSEMPEL.id ? null : D.EKSEMPEL });
    lastNed("saksnotat-" + filnavn(sak.tittel) + ".html", html, "text/html");
    melding("Saksnotatet er lastet ned. Det kan åpnes uten nett.");
  });

  /* ---------- Oppstart ---------- */

  byggStatisk();
  var lagret = lesLagret();
  if (lagret) {
    lagring = "nettleser";
    document.querySelector('input[name="lagring"][value="nettleser"]').checked = true;
    sak = lagret;
    byggAlt();
    melding("Saken er hentet fra denne nettleseren.");
  } else {
    sak = R.rens(kopi(D.EKSEMPEL), D).sak;
    byggAlt();
  }
  window.Saksside = { hent: function () { return kopi(sak); }, notat: function () { return R.lagNotat(sak, D, { sammenlign: sak.id === D.EKSEMPEL.id ? null : D.EKSEMPEL }); } };
})();
