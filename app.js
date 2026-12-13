/* Grunnleanen – grensesnitt. Selve regnereglene ligger i beregning.js (beregn). */
(function () {
  "use strict";

  var N = ANTALL_REPRESENTANTER; // 169
  var SVG_NS = "http://www.w3.org/2000/svg";
  var tilstand = { tilStede: 113, ja: 76 };

  function $(id) { return document.getElementById(id); }
  var el = {
    seter: $("seter"), salTall: $("sal-tall"), salBeskr: $("sal-beskrivelse"),
    tfJa: $("tf-ja"), tfNei: $("tf-nei"), tfBorte: $("tf-borte"),
    tilstede: $("tilstede"), tilstedeTall: $("tilstede-tall"),
    ja: $("ja"), jaTall: $("ja-tall"), jaMaks: $("ja-maks"),
    kravTilstede: $("krav-tilstede"), kravJa: $("krav-ja"),
    kortV: $("kort-vedtaksfort"), domV: $("dom-vedtaksfort"), regnV: $("regn-vedtaksfort"),
    kortF: $("kort-flertall"), domF: $("dom-flertall"), regnF: $("regn-flertall"),
    samlet: $("samlet")
  };

  // Minste heltall n med 3n ≥ 2m, dvs. ⌈2m/3⌉.
  function toTredjedeler(m) { return Math.ceil((2 * m) / 3); }
  function brok(m) { // 2m/3 som blandet tall, f.eks. 112⅔
    var hel = Math.floor((2 * m) / 3), rest = (2 * m) % 3;
    return hel + (rest === 1 ? "⅓" : rest === 2 ? "⅔" : "");
  }

  /* ---------- Salen: 169 seter i en halvsirkel ---------- */
  var seteElementer = (function lagSal() {
    var rader = 7, cx = 200, cy = 200, indre = 79, ytre = 188, r = 6.85;
    var radier = [], sum = 0, i;
    for (i = 0; i < rader; i++) { radier.push(indre + (i * (ytre - indre)) / (rader - 1)); sum += radier[i]; }
    // Fordel setene etter radius (største brøkdel får resten).
    var antall = radier.map(function (rad) { return (N * rad) / sum; });
    var heltall = antall.map(Math.floor);
    var igjen = N - heltall.reduce(function (a, b) { return a + b; }, 0);
    antall.map(function (a, j) { return { j: j, rest: a - Math.floor(a) }; })
      .sort(function (a, b) { return b.rest - a.rest; })
      .slice(0, igjen).forEach(function (o) { heltall[o.j]++; });

    var punkter = [];
    radier.forEach(function (rad, j) {
      var n = heltall[j];
      for (var k = 0; k < n; k++) {
        var vinkel = Math.PI - (Math.PI * k) / (n - 1);
        punkter.push({ x: cx + rad * Math.cos(vinkel), y: cy - rad * Math.sin(vinkel), vinkel: vinkel, rad: rad });
      }
    });
    // Venstre mot høyre, slik at ja, nei og fravær blir sammenhengende sektorer.
    punkter.sort(function (a, b) { return b.vinkel - a.vinkel || a.rad - b.rad; });
    return punkter.map(function (p) {
      var c = document.createElementNS(SVG_NS, "circle");
      c.setAttribute("cx", p.x.toFixed(1));
      c.setAttribute("cy", p.y.toFixed(1));
      c.setAttribute("r", r);
      el.seter.appendChild(c);
      return c;
    });
  })();

  /* ---------- Oppdatering ---------- */
  function heltallIGrense(v, min, maks) {
    v = Math.round(Number(v));
    if (!isFinite(v)) v = min;
    return Math.min(maks, Math.max(min, v));
  }

  function sett(tilStede, ja) {
    tilStede = heltallIGrense(tilStede, 0, N);
    ja = heltallIGrense(ja, 0, tilStede);
    tilstand.tilStede = tilStede;
    tilstand.ja = ja;
    tegn();
  }

  function tegn() {
    var t = tilstand.tilStede, ja = tilstand.ja, nei = t - ja, borte = N - t;
    var res = beregn(t, ja);
    var minT = toTredjedeler(N), minJa = toTredjedeler(t);

    // Kontroller
    el.tilstede.value = t;
    el.ja.max = t; el.jaTall.max = t; el.jaMaks.textContent = t;
    el.ja.value = ja;
    el.tilstede.style.setProperty("--andel", 100 * t / N + "%");
    el.ja.style.setProperty("--andel", t ? 100 * ja / t + "%" : "0%");
    el.ja.disabled = t === 0;
    el.samlet.classList.toggle("oppfylt", res["vedtaksført"] && res.flertall);
    if (document.activeElement !== el.tilstedeTall) el.tilstedeTall.value = t;
    if (document.activeElement !== el.jaTall) el.jaTall.value = ja;
    el.tilstede.setAttribute("aria-valuetext", t + " av " + N + " til stede");
    el.ja.setAttribute("aria-valuetext", ja + " ja, " + nei + " nei");
    el.kravTilstede.innerHTML = "Krav: minst <b>" + minT + "</b> (⅔ av " + N + " er " + brok(N) + ")";
    el.kravJa.innerHTML = "Krav: minst <b>" + minJa + "</b> (⅔ av " + t + (t % 3 ? " er " + brok(t) : "") + ")";

    // Salen
    for (var i = 0; i < seteElementer.length; i++) {
      seteElementer[i].setAttribute("fill", i < ja ? "var(--ja)" : i < t ? "var(--nei)" : "var(--borte)");
    }
    el.salTall.textContent = ja + " – " + nei;
    el.tfJa.textContent = ja; el.tfNei.textContent = nei; el.tfBorte.textContent = borte;
    el.salBeskr.textContent = "Stortingssalen med " + N + " seter: " + ja + " stemmer ja, " + nei +
      " stemmer nei og " + borte + " er fraværende.";

    // Kort
    visKort(el.kortV, el.domV, res["vedtaksført"], "Vedtaksført", "Ikke vedtaksført");
    el.regnV.textContent = t + " til stede, krav " + minT + " · 3 × " + t + " = " + 3 * t +
      (res["vedtaksført"] ? " ≥ " : " < ") + 2 * N;
    visKort(el.kortF, el.domF, res.flertall, "Oppnådd", "Ikke oppnådd");
    el.regnF.textContent = ja + " ja, krav " + minJa + " · 3 × " + ja + " = " + 3 * ja +
      (res.flertall ? " ≥ " : " < ") + "2 × " + t + " = " + 2 * t;

    if (t === 0) {
      el.kravJa.textContent = "Ingen stemmer er avgitt.";
      el.regnF.textContent = "Flertall kan ikke beregnes uten stemmer.";
      el.domF.textContent = "Ingen avstemning";
    }
    el.samlet.textContent =
      res["vedtaksført"] && res.flertall ? "Begge tallkravene er oppfylt." :
      !res["vedtaksført"] && !res.flertall ? "Ingen av tallkravene er oppfylt." :
      !res["vedtaksført"] ? "Flertallet holder, men for få er til stede." :
      "Nok er til stede, men flertallet er for lite.";

    if (window.Bevisspor) {
      var sporId = res["vedtaksført"] && res.flertall ? "votering.begge" :
        !res["vedtaksført"] ? "votering.manglerOppmote" : "votering.manglerFlertall";
      window.Bevisspor.oppdater(el.samlet.parentElement, sporId, {
        detalj: "Valgte tall: " + t + " til stede og " + ja + " ja-stemmer."
      });
    }
  }

  function visKort(kort, dom, ok, jaTekst, neiTekst) {
    kort.classList.toggle("ok", ok);
    kort.classList.toggle("ikke", !ok);
    dom.textContent = ok ? jaTekst : neiTekst;
  }

  /* ---------- Hendelser ---------- */
  el.tilstede.addEventListener("input", function () { sett(el.tilstede.value, tilstand.ja); });
  el.ja.addEventListener("input", function () { sett(tilstand.tilStede, el.ja.value); });
  el.tilstedeTall.addEventListener("input", function () {
    if (el.tilstedeTall.value !== "") sett(el.tilstedeTall.value, tilstand.ja);
  });
  el.jaTall.addEventListener("input", function () {
    if (el.jaTall.value !== "") sett(tilstand.tilStede, el.jaTall.value);
  });
  [el.tilstedeTall, el.jaTall].forEach(function (inp) {
    inp.addEventListener("change", function () {
      el.tilstedeTall.value = tilstand.tilStede;
      el.jaTall.value = tilstand.ja;
    });
  });

  document.querySelectorAll("[data-snarvei]").forEach(function (knapp) {
    knapp.addEventListener("click", function () {
      var t = tilstand.tilStede;
      switch (knapp.getAttribute("data-snarvei")) {
        case "terskel": t = toTredjedeler(N); sett(t, toTredjedeler(t)); break;
        case "alle": sett(N, toTredjedeler(N)); break;
        case "en-for-lite":
          if (t === 0) t = toTredjedeler(N);
          sett(t, toTredjedeler(t) - 1); break;
      }
    });
  });

  sett(tilstand.tilStede, tilstand.ja);
})();
