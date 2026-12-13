/* Grunnleanen – interaktiv utforsker for tolkningsprofiler og konsistenskart (milepæl 4). */
(function () {
  "use strict";

  const R = window.ProfilRegler;
  const $ = id => document.getElementById(id);
  function lag(tag, klasse, tekst) {
    const e = document.createElement(tag);
    if (klasse) e.className = klasse;
    if (tekst != null) e.textContent = tekst;
    return e;
  }

  let aktivProfil = { ...R.NÆRLIGGENDE };
  let aktivtFilter = "alle";

  // 1. Fem normtyper
  const ntUl = $("normtyper");
  for (const [kode, info] of Object.entries(R.NORMTYPER)) {
    const li = lag("li");
    li.append(lag("span", "nt-merke " + kode, info.navn));
    li.append(lag("p", null, info.forklaring));
    ntUl.append(li);
  }

  // 2. Forhåndsvalgte profiler
  const forhBoks = $("forhandsvalg");
  const profilKnapper = [];
  for (const pr of R.PROFILER) {
    const btn = lag("button", null, pr.navn);
    btn.type = "button";
    btn.dataset.profilId = pr.id;
    btn.onclick = () => {
      aktivProfil = { ...pr.profil };
      synkRadioer();
      tegn();
    };
    forhBoks.append(btn);
    profilKnapper.push({ pr, btn });
  }

  // 3. De 12 tolkningsaksene
  const akserBoks = $("akser");
  for (const a of R.AKSER) {
    const kort = lag("fieldset", "akse");
    const hode = lag("div", "akse-hode");
    hode.append(lag("legend", "akse-tittel", a.tittel));
    hode.append(lag("span", "akse-par", a.paragrafer));
    kort.append(hode);
    const valg = lag("div", "akse-valg");
    for (const opt of [a.valg0, a.valg1]) {
      const lbl = lag("label");
      const inp = document.createElement("input");
      inp.type = "radio";
      inp.name = "akse-" + a.felt;
      inp.value = opt.verdi;
      inp.checked = aktivProfil[a.felt] === opt.verdi;
      inp.onchange = () => {
        aktivProfil[a.felt] = opt.verdi;
        tegn();
      };
      lbl.append(inp, document.createTextNode(opt.tekst));
      valg.append(lbl);
    }
    kort.append(valg);
    akserBoks.append(kort);
  }

  function synkRadioer() {
    for (const a of R.AKSER) {
      const inp = document.querySelector(`input[name="akse-${a.felt}"][value="${aktivProfil[a.felt]}"]`);
      if (inp) inp.checked = true;
    }
  }

  // 4. Utfallsfilter
  const filterBoks = $("kart-filter");
  const filterKnapper = [];
  for (const [verdi, tekst] of [
    ["alle", "Alle (14)"],
    ["motstrid", "Motstrid"],
    ["hull", "Hull"],
    ["tomRegel", "Tom regel"],
    ["konsistent", "Konsistent"],
  ]) {
    const btn = lag("button", null, tekst);
    btn.type = "button";
    btn.dataset.filter = verdi;
    btn.onclick = () => {
      aktivtFilter = verdi;
      tegn();
    };
    filterBoks.append(btn);
    filterKnapper.push({ verdi, btn });
  }

  // 5. Sammenligningstabell på tvers av de 5 hovedprofilene (statisk innhold, beregnet fra R)
  function byggSammenligning() {
    const tab = $("sammenlign-tabell");
    const thead = lag("thead");
    const hrad = lag("tr");
    hrad.append(lag("th", null, "Situasjon"));
    const kartene = R.PROFILER.map(pr => ({ pr, kart: R.konsistenskart(pr.profil) }));
    for (const { pr } of kartene) hrad.append(lag("th", null, pr.navn));
    thead.append(hrad);
    tab.append(thead);

    const tbody = lag("tbody");
    R.SITUASJONER.forEach((s, idx) => {
      const tr = lag("tr");
      const th = lag("td");
      const a = lag("a", null, s.paragrafer + " · " + s.tittel);
      a.href = "funn.html#" + s.funn;
      th.append(a);
      tr.append(th);
      for (const { kart } of kartene) {
        const u = kart.rader[idx].utfall;
        const td = lag("td", "celle-ut");
        td.append(lag("span", "ut-merke " + u, R.UTFALL[u].navn));
        tr.append(td);
      }
      tbody.append(tr);
    });
    tab.append(tbody);

    const tfoot = lag("tfoot");
    const frad = lag("tr");
    frad.append(lag("td", null, "Motstrid / Hull / Tom regel"));
    for (const { kart } of kartene) {
      const { motstrid, hull, tomRegel } = kart.antall;
      frad.append(lag("td", "celle-ut", `${motstrid} / ${hull} / ${tomRegel}`));
    }
    tfoot.append(frad);
    tab.append(tfoot);
  }

  function tegn() {
    const kart = R.konsistenskart(aktivProfil);

    // Oppdater forhåndsvalg-knapper og profilbeskrivelse
    let matchet = null;
    for (const { pr, btn } of profilKnapper) {
      const lik = R.tilBitstreng(pr.profil) === kart.bitstreng;
      btn.setAttribute("aria-pressed", lik ? "true" : "false");
      if (lik) matchet = pr;
    }
    $("profil-beskrivelse").textContent = matchet
      ? matchet.beskrivelse
      : `Egendefinert tolkningsprofil (nr. ${kart.maske} av 4 096).`;
    $("profil-kode").innerHTML = `<code>${kart.bitstreng}</code> · profil ${kart.maske + 1} av 4 096`;

    // Oppdater telling
    const dl = $("profil-telling");
    dl.innerHTML = "";
    for (const [kode, tittel] of [
      ["motstrid", "Motstrid"],
      ["hull", "Hull"],
      ["tomRegel", "Tom regel"],
      ["konsistent", "Konsistent"],
    ]) {
      const boks = lag("div", kode);
      boks.append(lag("dt", null, tittel), lag("dd", null, String(kart.antall[kode])));
      dl.append(boks);
    }

    $("profil-merknad").textContent =
      kart.antall.motstrid === 1 && kart.antall.hull === 0 && kart.antall.tomRegel === 0
        ? "Denne profilen når det beviste globalminimumet i modellen: bare funn 145 (§§ 57 og 59) gjenstår som motstrid."
        : `Under denne profilen oppstår ${kart.antall.motstrid} motstrid${kart.antall.motstrid === 1 ? "" : "er"}, ${kart.antall.hull} hull og ${kart.antall.tomRegel} ${kart.antall.tomRegel === 1 ? "tom regel" : "tomme regler"}.`;

    if (window.Bevisspor) {
      const erMin = kart.antall.motstrid === 1 && kart.antall.hull === 0 && kart.antall.tomRegel === 0;
      window.Bevisspor.oppdater($("profil-merknad").parentElement, erMin ? "profiler.minimal" : "profiler.generell", {
        detalj: `Valgt profil nr. ${kart.maske + 1} av 4 096 (${kart.antall.motstrid} motstrid, ${kart.antall.hull} hull, ${kart.antall.tomRegel} tom regel).`
      });
    }

    // Oppdater filterknapper
    for (const { verdi, btn } of filterKnapper) {
      btn.setAttribute("aria-pressed", aktivtFilter === verdi ? "true" : "false");
      if (verdi !== "alle") {
        btn.textContent = `${R.UTFALL[verdi].navn} (${kart.antall[verdi]})`;
      }
    }

    // Tegn situasjonskort
    const ul = $("kart-liste");
    ul.innerHTML = "";
    const viste = kart.rader.filter(r => aktivtFilter === "alle" || r.utfall === aktivtFilter);
    if (!viste.length) {
      ul.append(lag("li", "hjelp", "Ingen situasjoner i denne kategorien under valgt profil."));
      return;
    }
    for (const { situasjon: s, normer, utfall } of viste) {
      const li = lag("li", "sit-kort " + utfall);
      li.dataset.situasjon = s.id;
      const hode = lag("div", "sit-hode");
      hode.append(lag("span", "sit-par", `${s.paragrafer} · Funn ${s.funn}`));
      hode.append(lag("span", "ut-merke " + utfall, R.UTFALL[utfall].navn));
      li.append(hode);
      li.append(lag("h3", null, s.tittel));
      li.append(lag("p", null, s.sammendrag));

      const nul = lag("ul", "sit-normer");
      for (const n of normer) {
        const nli = lag("li");
        nli.append(lag("span", "nt-merke " + n.normtype, R.NORMTYPER[n.normtype].navn));
        nli.append(lag("b", null, `${n.paragraf} (${n.aktør}):`));
        nli.append(document.createTextNode(" " + n.etikett));
        nul.append(nli);
      }
      li.append(nul);

      const lenker = lag("p", "sit-lenker");
      const funnA = lag("a", null, `Les funn ${s.funn}`);
      funnA.href = "funn.html#" + s.funn;
      const leanA = lag("a", null, `Bevis · ${s.teorem}`);
      leanA.href = "grunnlag/Grunnloven/Konsistenskart.lean";
      lenker.append(funnA, leanA);
      li.append(lenker);
      ul.append(li);
    }
  }

  byggSammenligning();
  tegn();
})();
