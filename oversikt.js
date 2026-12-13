/* Grunnleanen – oversikt over Grunnloven. Data fra data.js (GRUNNLOV_DATA), generert av kilder/lag_oversikt.py. */
(function () {
  "use strict";

  var D = GRUNNLOV_DATA;
  var STATUS = { g: "Gjeldende", o: "Opphevet", t: "Tom" };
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

  var kapittelNavn = {};
  D.kapitler.forEach(function (k) { kapittelNavn[k[0]] = k[1]; });

  // Paragrafobjekter med ferdig søketekst.
  var paragrafer = D.paragrafer.map(function (r) {
    var p = { id: r[0], kap: r[1], status: r[2], ledd: r[3], liste: r[4], suffiks: r[5],
              merknad: r[6] || "", flyttet: r[7] || "", modell: D.modeller[r[0]] || null };
    p.sok = normaliser([p.id, p.id.replace(" ", ""), STATUS[p.status], kapittelNavn[p.kap], "kapittel " + p.kap,
      p.merknad, p.flyttet, p.modell ? "modellert lean " + p.modell.join(" ") : ""].join(" | "));
    return p;
  });

  /* ---------- Tall ---------- */
  var s = D.sammendrag;
  [["Kapitler", s.kapitler], ["Paragrafer", s.paragrafer], ["Gjeldende", s.gjeldende_paragrafer],
   ["Opphevet", s.opphevede_paragrafer], ["Tomme", s.tomme_paragrafer], ["Ledd", s.ledd_totalt],
   ["Delmodeller", Object.keys(D.modeller).length],
   ["Med simulator", paragrafer.filter(p => p.modell && p.modell[1]).length]].forEach(function (t) {
    var d = lag("div");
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
        (p.liste ? " · " + flertall(p.liste, "listepunkt", "listepunkter") : "")));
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
      kilde.appendChild(lenke(fil, fil.split("/").pop()));
      kilde.appendChild(lag("span", null, "Definisjon · " + regel));
      if (bevis) kilde.appendChild(lag("span", null, "Bevis · " + bevis));
      li.appendChild(kilde);
    }
    var l = lag("p", "par-lenker");
    var lov = lenke(lovdata(p.suffiks), "Les på Lovdata", true);
    lov.setAttribute("aria-label", "Les § " + p.id + " på Lovdata");
    l.appendChild(lov);
    li.appendChild(l);
    kortFor[p.id] = li;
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
        (st === "bevis" && p.modell && p.modell[4]);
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
