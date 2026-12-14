/* Grunnleanen – oversikt over Grunnloven. Data fra data.js (GRUNNLOV_DATA), generert av kilder/lag_oversikt.py. */
(function () {
  "use strict";

  var D = GRUNNLOV_DATA;
  var STATUS = { g: "Gjeldende", o: "Opphevet", t: "Tom" };
  // Dekningsstatus per punktum (milepæl 3).
  var PKT = { m: "Formelt modellert", l: "Delegert til lov", s: "Åpen rettslig standard" };
  var PKT_KORT = { m: "modellert", l: "lov", s: "standard" };
  var PUNKTUM = D.punktum || {};
  var SIDENAVN = { "selvendring.html": "forsøket med selvendring", "valg.html": "valgsiden", "votering.html": "grunnlovsvoteringen", "lovgang.html": "lovgangen", "statsrad.html": "statsrådet", "arv.html": "arvefølgesiden" };
  function sidenavn(side) {
    if (side.startsWith("rettigheter.html#")) return "rettighetssiden";
    if (SIDENAVN[side]) return SIDENAVN[side];
    return side;
  }
  function $(id) { return document.getElementById(id); }
  function lag(tag, klasse, tekst) {
    var e = document.createElement(tag);
    if (klasse) e.className = klasse;
    if (tekst != null) e.textContent = tekst;
    return e;
  }
  function lenke(href, tekst, ekstern) {
    var a = lag("a", null, tekst);
    a.href = href;
    if (ekstern) a.rel = "noopener";
    return a;
  }
  function flertall(n, en, flere) { return n + " " + (n === 1 ? en : flere); }
  function ankerId(suffiks) { return "p-" + suffiks; }
  function lovdata(suffiks) { return D.kilde.url + "/%C2%A7" + suffiks; }
  function normaliser(s) { return s.toLowerCase().replace(/§/g, "").replace(/\s+/g, " ").trim(); }
  // Kort Lean-navn: «Grunnloven.Riket.statsformkrav» blir «statsformkrav».
  function kortNavn(navn) { var d = navn.split("."); return d.length > 2 ? d.slice(2).join(".") : navn; }
  function filnavn(sti) { return sti.split("/").pop().split("#")[0]; }
  function bevisSymbolLenke(fullt, standardFil) {
    var idx = window.BEVIS_INDEKS && window.BEVIS_INDEKS.symboler;
    var r = idx && fullt ? idx[fullt] : null;
    var oppslag = fullt;
    if (!r && idx && fullt && fullt.indexOf(".") >= 0) {
      var forelder = fullt.replace(/\.[^.]+$/, "");
      if (idx[forelder]) { r = idx[forelder]; oppslag = forelder; }
    }
    var fil = r ? r[0] : (standardFil ? String(standardFil).replace(/^\.\.\//, "").replace(/^grunnlag\//, "") : "");
    var params = [];
    if (fil) params.push("fil=" + encodeURIComponent(fil));
    if (oppslag) params.push("symbol=" + encodeURIComponent(oppslag));
    return "bevis.html" + (params.length ? "?" + params.join("&") : "") + (r && r[1] ? "#L" + r[1] : "");
  }
  function modulRomFraFil(fil) {
    var base = filnavn(fil).replace(/\.lean$/, "");
    if (base === "Grunnlovsendring") return "Grunnloven";
    if (base === "Statsraad") return "Grunnloven.Statsråd";
    return "Grunnloven." + base;
  }

  // Ett punktum fra data.js: [nr, bokstav, kode, beskrivelse, ...felt etter kode].
  function lesPunktum(r) {
    var p = { nr: r[0], bokstav: r[1], kode: r[2], tekst: r[3] };
    if (p.kode === "m") { p.fil = r[4]; p.def = r[5]; p.thm = r[6]; }
    else if (p.kode === "l") { p.lov = r[4]; p.henv = r[5]; p.fil = r[6] || ""; p.def = r[7] || ""; p.thm = r[8] || ""; }
    else { p.premiss = r[4]; p.fil = r[5]; p.henv = r[6]; }
    return p;
  }

  var kapittelNavn = {};
  D.kapitler.forEach(function (k) { kapittelNavn[k[0]] = k[1]; });

  // Paragrafobjekter med ferdig søketekst.
  var paragrafer = D.paragrafer.map(function (r) {
    var p = { id: r[0], kap: r[1], status: r[2], ledd: r[3], liste: r[4], suffiks: r[5],
              merknad: r[6] || "", flyttet: r[7] || "", modell: D.modeller[r[0]] || null };
    p.punktum = (PUNKTUM[p.id] || []).map(function (ledd) { return ledd.map(lesPunktum); });
    p.antall = { m: 0, l: 0, s: 0 };
    var pktSok = [];
    p.punktum.forEach(function (ledd) {
      ledd.forEach(function (q) {
        p.antall[q.kode]++;
        pktSok.push(PKT[q.kode], q.tekst, q.lov || "", q.premiss || "", q.def || "", q.thm || "",
          q.def ? kortNavn(q.def) : "", q.thm ? kortNavn(q.thm) : "", q.premiss ? kortNavn(q.premiss) : "");
      });
    });
    p.pktTotalt = p.antall.m + p.antall.l + p.antall.s;
    p.sok = normaliser([p.id, p.id.replace(" ", ""), STATUS[p.status], kapittelNavn[p.kap], "kapittel " + p.kap,
      p.merknad, p.flyttet, p.modell ? "modellert lean " + p.modell.join(" ") : "", pktSok.join(" ")].join(" | "));
    return p;
  });

  /* ---------- Tall ---------- */
  var s = D.sammendrag;
  [["Paragrafer", s.paragrafer], ["Gjeldende", s.gjeldende_paragrafer], ["Ledd", s.ledd_totalt],
   ["Punktum", s.punktum_totalt], ["Modellert", s.punktum_modellert, "m"], ["Til lov", s.punktum_lov, "l"],
   ["Åpen standard", s.punktum_standard, "s"],
   ["Med simulator", paragrafer.filter(p => p.modell && p.modell[1]).length]].forEach(function (t) {
    var d = lag("div", t[2] ? "pkt-tall " + t[2] : null);
    d.appendChild(lag("dt", null, t[0]));
    d.appendChild(lag("dd", null, String(t[1])));
    $("telling").appendChild(d);
  });

  /* ---------- Kapitler og kort ---------- */
  var kortFor = {}, kapSeksjon = {}, navLenker = {};
  D.kapitler.forEach(function (k) {
    var medlemmer = paragrafer.filter(function (p) { return p.kap === k[0]; });
    var sek = lag("section", "kapittel");
    sek.id = "kap-" + k[0];
    sek.setAttribute("aria-labelledby", sek.id + "-t");
    var h = lag("h2");
    h.id = sek.id + "-t";
    h.appendChild(lag("span", "bokstav", k[0] + "."));
    h.appendChild(document.createTextNode(k[1]));
    sek.appendChild(h);
    var omfang = lag("p", "omfang", "§§ " + medlemmer[0].id + "–" + medlemmer[medlemmer.length - 1].id + " · ");
    omfang.appendChild(lenke(D.kilde.url + "/" + k[2], "Kapittelet på Lovdata", true));
    sek.appendChild(omfang);
    var ul = lag("ul", "paragrafer");
    medlemmer.forEach(function (p) { ul.appendChild(lagKort(p)); });
    sek.appendChild(ul);
    $("liste").appendChild(sek);
    kapSeksjon[k[0]] = { sek: sek, medlemmer: medlemmer };

    var li = lag("li"), a = lenke("#" + sek.id, "");
    a.appendChild(document.createTextNode(k[0] + " "));
    var antall = lag("small", null, "(" + medlemmer.length + ")");
    a.appendChild(antall);
    a.title = k[1];
    a.setAttribute("aria-label", "Kapittel " + k[0] + ": " + k[1]);
    li.appendChild(a);
    $("kapittelnav").appendChild(li);
    navLenker[k[0]] = antall;
  });

  function lagKort(p) {
    var li = lag("li", "par " + p.status + (p.modell ? " m" : ""));
    li.id = ankerId(p.suffiks);
    var hode = lag("div", "par-hode");
    var nr = lag("h3", "par-nr");
    nr.appendChild(lenke("#" + li.id, "§ " + p.id));
    hode.appendChild(nr);
    hode.appendChild(lag("span", "merke " + p.status, STATUS[p.status]));
    li.appendChild(hode);
    if (p.status === "g") {
      li.appendChild(lag("p", "par-tall", flertall(p.ledd, "ledd", "ledd") +
        (p.pktTotalt ? " · " + flertall(p.pktTotalt, "punktum", "punktum") : "") +
        (p.liste ? " · " + flertall(p.liste, "listepunkt", "listepunkter") : "")));
      if (p.pktTotalt) li.appendChild(lagDekning(p));
    }
    if (p.merknad) li.appendChild(lag("p", "par-merknad", p.merknad));
    if (p.flyttet) {
      var f = lag("p", "par-tall", "Innholdet står nå i ");
      var mal = paragrafer.filter(function (q) { return "§ " + q.id === p.flyttet; })[0];
      f.appendChild(mal ? lenke("#" + ankerId(mal.suffiks), p.flyttet) : document.createTextNode(p.flyttet));
      li.appendChild(f);
    }
    if (p.modell) {
      var m = lag("p", "par-modell");
      m.appendChild(lag("b", null, "Delvis modell. "));
      var [tekst, side, fil, regel, bevis] = p.modell;
      m.appendChild(document.createTextNode(tekst));
      if (side) {
        m.appendChild(document.createTextNode(" Se "));
        m.appendChild(lenke(side, sidenavn(side)));
        m.appendChild(document.createTextNode("."));
      }
      li.appendChild(m);
      var kilde = lag("p", "par-kode");
      var rom = modulRomFraFil(fil);
      var fullRegel = rom + "." + regel;
      var fullBevis = bevis ? rom + "." + bevis : "";
      kilde.appendChild(lenke(bevisSymbolLenke(fullBevis || fullRegel, fil), fil.split("/").pop()));
      var defSpan = lag("span", null, "Definisjon · ");
      defSpan.appendChild(lenke(bevisSymbolLenke(fullRegel, fil), regel));
      kilde.appendChild(defSpan);
      if (bevis) {
        var bevSpan = lag("span", null, "Bevis · ");
        bevSpan.appendChild(lenke(bevisSymbolLenke(fullBevis, fil), bevis));
        kilde.appendChild(bevSpan);
      }
      li.appendChild(kilde);
    }
    if (p.pktTotalt) li.appendChild(lagPunktumliste(p));
    var l = lag("p", "par-lenker");
    var lov = lenke(lovdata(p.suffiks), "Les på Lovdata", true);
    lov.setAttribute("aria-label", "Les § " + p.id + " på Lovdata");
    l.appendChild(lov);
    li.appendChild(l);
    kortFor[p.id] = li;
    return li;
  }

  /* ---------- Ledd og punktum ---------- */
  // Fargestolpe med én bit per punktum og en kort telling ved siden av.
  function lagDekning(p) {
    var boks = lag("div", "pkt-dekning");
    var deler = ["m", "l", "s"].filter(function (k) { return p.antall[k]; });
    var beskrivelse = deler.map(function (k) { return p.antall[k] + " " + PKT[k].toLowerCase(); }).join(", ");
    var stolpe = lag("div", "pkt-stolpe");
    stolpe.setAttribute("role", "img");
    stolpe.setAttribute("aria-label", "Punktumdekning: " + beskrivelse);
    p.punktum.forEach(function (ledd) {
      ledd.forEach(function (q) { stolpe.appendChild(lag("span", q.kode)); });
    });
    boks.appendChild(stolpe);
    var sum = lag("p", "pkt-sum");
    sum.setAttribute("aria-hidden", "true");
    deler.forEach(function (k, i) {
      if (i) sum.appendChild(document.createTextNode(" · "));
      sum.appendChild(lag("span", k, p.antall[k] + " " + PKT_KORT[k]));
    });
    boks.appendChild(sum);
    return boks;
  }

  function punktumEtikett(q) { return q.bokstav ? "bokstav " + q.bokstav : q.nr + ". pkt."; }

  function lagPunktumliste(p) {
    var det = lag("details", "par-punktum");
    det.appendChild(lag("summary", null, "Ledd og punktum (" + p.pktTotalt + ")"));
    p.punktum.forEach(function (ledd, i) {
      var blokk = lag("div", "pkt-ledd");
      blokk.appendChild(lag("h4", null, (i + 1) + ". ledd"));
      var ol = lag("ol", "pkt-liste");
      ledd.forEach(function (q) { ol.appendChild(lagPunktum(p, i + 1, q)); });
      blokk.appendChild(ol);
      det.appendChild(blokk);
    });
    return det;
  }

  function navn(klasse, etikett, fullt, fil) {
    var e = lag("span", "pkt-navn " + klasse);
    e.appendChild(lag("span", "pkt-etikett", etikett + " · "));
    var c = lag("code", null, kortNavn(fullt));
    c.title = fullt;
    if (fil) {
      var a = lenke(bevisSymbolLenke(fullt, fil), "");
      a.appendChild(c);
      e.appendChild(a);
    } else {
      e.appendChild(c);
    }
    return e;
  }

  function lagPunktum(p, leddNr, q) {
    var li = lag("li", "pkt " + q.kode);
    li.id = ankerId(p.suffiks) + "-" + leddNr + "-" + q.nr;
    var hode = lag("div", "pkt-hode");
    hode.appendChild(lag("span", "pkt-nr", punktumEtikett(q)));
    hode.appendChild(lag("span", "pkt-merke " + q.kode, PKT[q.kode]));
    li.appendChild(hode);
    li.appendChild(lag("p", "pkt-tekst", q.tekst));
    var ref = lag("p", "pkt-ref");
    if (q.kode === "l") ref.appendChild(navn("lov", "Lovgrunnlag", q.lov, "")).lastChild.textContent = q.lov;
    if (q.kode === "s") ref.appendChild(navn("premiss", "Premiss", q.premiss, q.fil));
    if (q.def) ref.appendChild(navn("def", "Definisjon", q.def, q.fil));
    if (q.thm) ref.appendChild(navn("thm", "Teorem", q.thm, q.fil));
    var lenker = lag("span", "pkt-lenker");
    if (q.fil) lenker.appendChild(lenke(bevisSymbolLenke(q.thm || q.def || q.premiss || "", q.fil), filnavn(q.fil)));
    if (q.henv) {
      var a = lenke(q.henv, "Les forutsetninger");
      a.setAttribute("aria-label", "Les forutsetninger for § " + p.id + " " + leddNr + ". ledd " + punktumEtikett(q));
      lenker.appendChild(a);
    }
    if (lenker.childNodes.length) ref.appendChild(lenker);
    li.appendChild(ref);
    return li;
  }

  /* ---------- Søk og filter ---------- */
  var sok = $("sok");
  function valgtStatus() { return document.querySelector('input[name="status"]:checked').value; }

  function oppdater() {
    var q = normaliser(sok.value), st = valgtStatus(), synlige = 0;
    var eksakt = /^\d+( ?[a-z])?$/.test(q);
    paragrafer.forEach(function (p) {
      var valgt = st === "alle" || p.status === st ||
        (st === "interaktiv" && p.modell && p.modell[1]) ||
        (st === "bevis" && p.modell && p.modell[4]) ||
        (st === "pkt-m" && p.pktTotalt > 0 && p.antall.m === p.pktTotalt) ||
        (st === "pkt-l" && p.antall.l > 0) ||
        (st === "pkt-s" && p.antall.s > 0);
      var passer = valgt &&
        (!q || (eksakt ? normaliser(p.id).replace(" ", "") === q.replace(" ", "") : p.sok.indexOf(q) >= 0));
      kortFor[p.id].hidden = !passer;
      if (passer) synlige++;
    });
    Object.keys(kapSeksjon).forEach(function (b) {
      var n = kapSeksjon[b].medlemmer.filter(function (p) { return !kortFor[p.id].hidden; }).length;
      kapSeksjon[b].sek.hidden = n === 0;
      navLenker[b].textContent = "(" + n + ")";
    });
    var tom = $("ingen-treff");
    if (!synlige && !tom) {
      tom = lag("p", "tom-liste", "Ingen paragrafer passer søket.");
      tom.id = "ingen-treff";
      $("liste").appendChild(tom);
    } else if (synlige && tom) tom.remove();
    $("treff").textContent = synlige === paragrafer.length ? "Viser alle " + synlige + " paragrafer."
      : "Viser " + synlige + " av " + paragrafer.length + " paragrafer.";
  }

  sok.addEventListener("input", oppdater);
  sok.addEventListener("keydown", function (e) {
    if (e.key === "Escape") { sok.value = ""; oppdater(); }
    if (e.key === "Enter") { // Hopp til første treff.
      var forste = paragrafer.filter(function (p) { return !kortFor[p.id].hidden; })[0];
      if (forste) { location.hash = ankerId(forste.suffiks); kortFor[forste.id].querySelector("a").focus(); }
    }
  });
  Array.prototype.forEach.call(document.querySelectorAll('input[name="status"]'), function (r) {
    r.addEventListener("change", oppdater);
  });

  // En lenke til en skjult paragraf nullstiller filteret, så målet blir synlig.
  function visMaal() {
    var mal = location.hash && document.getElementById(location.hash.slice(1));
    if (mal && (mal.hidden || (mal.closest && mal.closest("[hidden]")))) {
      sok.value = "";
      document.querySelector('input[name="status"][value="alle"]').checked = true;
      oppdater();
      mal.scrollIntoView();
    }
  }
  window.addEventListener("hashchange", visMaal);

  /* ---------- Kilde ---------- */
  var k = $("kilde");
  k.appendChild(document.createTextNode("Kilde: "));
  k.appendChild(lenke(D.kilde.url, D.kilde.tittel + " på Lovdata", true));
  k.appendChild(document.createTextNode(" · Sist endret: " + D.kilde.sistEndret + " · Hentet " + D.kilde.hentet + "."));

  oppdater();
  if (location.hash) { visMaal(); var m = document.getElementById(location.hash.slice(1)); if (m) m.scrollIntoView(); }
})();
