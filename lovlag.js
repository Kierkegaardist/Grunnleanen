(() => {
  "use strict";
  const R = window.LovlagRegler;
  const P = window.ProfilRegler;

  const tilstand = {
    lag: "valg",
    verdier: structuredClone(R.INSTANS_KART.valgGjeldende.data),
    aktivInstans: "valgGjeldende",
    t90: "faste",
    sam: "lov",
    forslag: "ingenEndring",
    snitt: "s2026",
    histProfilId: "strengOrdlyd"
  };

  const $ = id => document.getElementById(id);

  function el(tag, props, ...barn) {
    const n = document.createElement(tag);
    if (props) {
      for (const [k, v] of Object.entries(props)) {
        if (k === "className") n.className = v;
        else if (k.startsWith("on")) n[k] = v;
        else if (v !== undefined && v !== null) n.setAttribute(k, String(v));
      }
    }
    for (const b of barn) {
      if (b === null || b === undefined) continue;
      n.append(typeof b === "string" ? document.createTextNode(b) : b);
    }
    return n;
  }

  // --- Feltdefinisjoner per lovlag ---

  const FELTER = {
    valg: [
      { nøkkel: "stemmerettsalder", etikett: "Stemmerettsalder (§ 50)", type: "number", min: 14, max: 25 },
      { nøkkel: "totaltAntallMandater", etikett: "Totalt antall mandater (§ 57)", type: "number", min: 100, max: 200 },
      { nøkkel: "antallValgdistrikter", etikett: "Antall valgdistrikter (§ 57)", type: "number", min: 1, max: 30 },
      { nøkkel: "utjevningsmandater", etikett: "Utjevningsmandater (§ 59)", type: "number", min: 0, max: 30 },
      { nøkkel: "sperregrenseProsent", etikett: "Sperregrense i % (§ 59)", type: "number", min: 0, max: 10 },
      { nøkkel: "kreverAlleDistrikter", etikett: "Krever liste i alle distrikter (§ 59)", type: "checkbox" },
      { nøkkel: "reserveregelUtjevningUtenSperre", etikett: "Reserveregel uten 4 %-krav (funn 145)", type: "checkbox" },
      { nøkkel: "manntallVedLov", etikett: "Manntall regulert ved lov (§ 51)", type: "checkbox" },
      { nøkkel: "fremgangsmåteVedLov", etikett: "Fremgangsmåte regulert ved lov (§ 55)", type: "checkbox" }
    ],
    domstol: [
      { nøkkel: "maksHøyesterettsdommere", etikett: "Maks antall høyesterettsdommere (§ 88)", type: "number", min: 1, max: 30 },
      { nøkkel: "aldersgrense", etikett: "Lovfestet aldersgrense (§ 90, 0 = ingen)", type: "optNumber", min: 0, max: 85 },
      { nøkkel: "høyesterettSisteInstans", etikett: "Høyesterett som siste instans (§ 88)", type: "checkbox" },
      { nøkkel: "prøvingsrettBevart", etikett: "Prøvingsrett overfor lover bevart (§ 89)", type: "checkbox" },
      { nøkkel: "innstillingFaste", etikett: "Uavhengig innstilling for faste dommere (§ 90)", type: "checkbox" },
      { nøkkel: "innstillingKonstituerte", etikett: "Uavhengig innstilling også for konstituerte (§ 90)", type: "checkbox" },
      { nøkkel: "forflytningMotVilje", etikett: "Tillater forflytning mot vilje (§ 90)", type: "checkbox" }
    ],
    orden: [
      { nøkkel: "minsteOppmøteVanlig", etikett: "Minste oppmøte i vanlige saker (§ 73)", type: "number", min: 1, max: 180 },
      { nøkkel: "minsteOppmøteGrunnlov", etikett: "Minste oppmøte ved grunnlovsendring (§ 73)", type: "number", min: 1, max: 180 },
      { nøkkel: "dagerMellomBehandlinger", etikett: "Dager mellom 1. og 2. lovbehandling (§ 76)", type: "number", min: 0, max: 14 },
      { nøkkel: "toGangersLovbehandling", etikett: "Krever to gangers lovbehandling (§ 76)", type: "checkbox" },
      { nøkkel: "statsrådMøterett", etikett: "Statsrådenes møterett (§ 74)", type: "checkbox" },
      { nøkkel: "åpneMøterHovedregel", etikett: "Åpne møter som hovedregel (§ 84)", type: "checkbox" }
    ],
    riksrett: [
      { nøkkel: "valgteMedlemmer", etikett: "Stortingsvalgte medlemmer (§ 86)", type: "number", min: 0, max: 15 },
      { nøkkel: "høyesterettsMedlemmer", etikett: "Høyesterettsdommere (§ 86)", type: "number", min: 0, max: 15 },
      { nøkkel: "foreldelsesfristÅr", etikett: "Foreldelsesfrist i år (§ 86)", type: "number", min: 0, max: 30 },
      { nøkkel: "kanAnkes", etikett: "Riksrettsdom kan ankes (§ 86)", type: "checkbox" },
      { nøkkel: "harStedfortrederHøyesterett", etikett: "Lovfestet HR-stedfortreder (§ 86)", type: "checkbox" }
    ],
    menneskerett: [
      { nøkkel: "respektererRettigheter", etikett: "Myndighetene respekterer rettighetene (§ 92)", type: "checkbox" },
      { nøkkel: "sikrerRettigheter", etikett: "Effektive rettsmidler sikrer rettighetene (§ 92)", type: "checkbox" },
      { nøkkel: "svekkerGrunnlovsvern", etikett: "Svekker Grunnlovens kapittel E", type: "checkbox" },
      { nøkkel: "inkorporertEMK", etikett: "EMK inkorporert i norsk lov", type: "checkbox" },
      { nøkkel: "forrangForanVanligLov", etikett: "Forrang foran annen vanlig lov (§ 3)", type: "checkbox" }
    ]
  };

  function velgLag(lagId) {
    tilstand.lag = lagId;
    const første = R.LOV_INSTANSER.find(x => x.lag === lagId);
    tilstand.aktivInstans = første.id;
    tilstand.verdier = structuredClone(første.data);
    tegnLovlag();
  }

  function velgInstans(id) {
    const inst = R.INSTANS_KART[id];
    tilstand.lag = inst.lag;
    tilstand.aktivInstans = id;
    tilstand.verdier = structuredClone(inst.data);
    tegnLovlag();
  }

  function prøvGjeldendeLag() {
    const v = tilstand.verdier;
    if (tilstand.lag === "valg") return R.prøvValglov(v);
    if (tilstand.lag === "domstol") return R.prøvDomstollov(tilstand.t90, v);
    if (tilstand.lag === "orden") return R.prøvForretningsorden(v);
    if (tilstand.lag === "riksrett") return R.prøvRiksrettslov(tilstand.sam, v);
    return R.prøvMenneskerettslov(v);
  }

  function tegnLovlag() {
    const faner = $("lag-faner");
    faner.replaceChildren(...R.LOVLAG.map(l =>
      el("button", {
        type: "button",
        "data-lag": l.id,
        "aria-pressed": String(l.id === tilstand.lag),
        onclick: () => velgLag(l.id)
      }, l.navn)
    ));

    const lagMeta = R.LOVLAG.find(l => l.id === tilstand.lag);
    $("lag-beskrivelse").textContent = `${lagMeta.beskrivelse} (${lagMeta.leanKlasse})`;
    $("lag-par").textContent = lagMeta.paragrafer;
    $("lag-navn").textContent = lagMeta.navn;

    const presets = R.LOV_INSTANSER.filter(x => x.lag === tilstand.lag);
    $("instans-forhandsvalg").replaceChildren(...presets.map(p =>
      el("button", {
        type: "button",
        "data-instans": p.id,
        "aria-pressed": String(p.id === tilstand.aktivInstans),
        onclick: () => velgInstans(p.id)
      }, p.navn)
    ));

    const feltBoks = $("lag-felter");
    feltBoks.replaceChildren(...FELTER[tilstand.lag].map(f => {
      const id = `felt-${f.nøkkel}`;
      if (f.type === "checkbox") {
        const inp = el("input", { id, type: "checkbox" });
        inp.checked = Boolean(tilstand.verdier[f.nøkkel]);
        inp.onchange = () => {
          tilstand.aktivInstans = null;
          tilstand.verdier[f.nøkkel] = inp.checked;
          tegnDomOgKrav();
        };
        return el("label", { className: "felt-rad", for: id }, el("span", null, f.etikett), inp);
      }
      const rå = tilstand.verdier[f.nøkkel];
      const val = f.type === "optNumber" ? (rå === null || rå === undefined ? 0 : rå) : rå;
      const inp = el("input", { id, type: "number", min: f.min, max: f.max, value: val });
      inp.oninput = () => {
        tilstand.aktivInstans = null;
        const tall = Number(inp.value);
        if (f.type === "optNumber") {
          tilstand.verdier[f.nøkkel] = tall <= 0 ? null : tall;
        } else {
          tilstand.verdier[f.nøkkel] = tall;
        }
        tegnDomOgKrav();
      };
      return el("label", { className: "felt-rad", for: id }, el("span", null, f.etikett), inp);
    }));

    tegnDomOgKrav();
  }

  function tegnDomOgKrav() {
    const ok = prøvGjeldendeLag();
    const dom = $("lag-dom");
    dom.className = "dom-kort " + (ok ? "ok" : "feil");
    dom.replaceChildren(
      el("b", null, ok ? "Oppfyller grunnlovskravene i modellen" : "Strider mot minst ett grunnlovskrav i modellen"),
      el("p", null, ok
        ? "Alle vilkårene i det valgte Lean-grensesnittet er oppfylt under gjeldende lesning."
        : "Se punktene markert i rødt nedenfor. En vanlig lov kan ikke sette Grunnlovens skranker til side uten grunnlovsendring.")
    );

    const krav = R.kravDetaljer(tilstand.lag, tilstand.verdier, tilstand.t90, tilstand.sam);
    $("lag-krav").replaceChildren(...krav.map(k =>
      el("li", { className: k.ok ? "ok" : "feil" },
        el("span", { className: "krav-par" }, k.par),
        el("span", null, `${k.ok ? "Oppfylt:" : "Brutt:"} ${k.krav}`)
      )
    ));

    if (window.Bevisspor) {
      window.Bevisspor.oppdater($("lag-krav").parentElement, "lovlag." + tilstand.lag);
    }
  }

  // --- Panel 2: Grunnlovsforslag mot alle 15 lovinstanser ---

  function tegnForslag() {
    $("forslag-knapper").replaceChildren(...R.GRUNNLOVSFORSLAG.map(f =>
      el("button", {
        type: "button",
        "data-forslag": f.id,
        "aria-pressed": String(f.id === tilstand.forslag),
        onclick: () => { tilstand.forslag = f.id; tegnForslag(); }
      }, `${f.par}: ${f.navn}`)
    ));

    const valgt = R.GRUNNLOVSFORSLAG.find(f => f.id === tilstand.forslag);
    $("forslag-beskrivelse").textContent = valgt.beskrivelse;

    const telle = { UG: 0, BU: 0, BG: 0, FU: 0 };
    const kort = R.LOV_INSTANSER.map(inst => {
      const eff = R.vurderForslagEffekt(tilstand.t90, tilstand.sam, tilstand.forslag, inst.id);
      telle[eff]++;
      const info = R.EFFEKT_TEKST[eff];
      const lagNavn = R.LOVLAG.find(l => l.id === inst.lag).navn;
      return el("li", { className: `instans-kort ${info.klasse}` },
        el("div", { className: "instans-hode" },
          el("span", { className: "instans-lag" }, lagNavn),
          el("span", { className: `merke ${info.klasse}` }, info.kort)
        ),
        el("h4", null, inst.navn)
      );
    });

    $("effekt-telling").replaceChildren(
      el("div", { className: "bu" }, el("dt", null, "Rokket (blir ugyldig)"), el("dd", null, String(telle.BU))),
      el("div", { className: "bg" }, el("dt", null, "Åpnet (blir gyldig)"), el("dd", null, String(telle.BG))),
      el("div", { className: "ug" }, el("dt", null, "Uendret gyldig"), el("dd", null, String(telle.UG))),
      el("div", { className: "fu" }, el("dt", null, "Forblir ugyldig"), el("dd", null, String(telle.FU)))
    );

    $("instans-liste").replaceChildren(...kort);
    if (window.Bevisspor) {
      window.Bevisspor.oppdater($("instans-liste").parentElement, "lovlag.forslag", {
        detalj: `Valgt forslag: ${valgt.par} (${valgt.navn}) – ${telle.BU} rokket, ${telle.BG} åpnet.`
      });
    }
  }

  // --- Panel 3: Historiske grunnlovssnitt (1814–2026) ---

  function tegnHistorikk() {
    $("snitt-knapper").replaceChildren(...R.SNITT.map(s =>
      el("button", {
        type: "button",
        "data-snitt": s.id,
        "aria-pressed": String(s.id === tilstand.snitt),
        onclick: () => { tilstand.snitt = s.id; tegnHistorikk(); }
      }, String(s.år))
    ));

    const s = R.SNITT_KART[tilstand.snitt];
    const detalj = $("snitt-detalj");
    detalj.replaceChildren(
      el("p", { className: "par-merke" }, `${s.dato} · Endringsparagraf § ${s.endringsParagraf}`),
      el("h3", null, `${s.år}: ${s.tittel}`),
      el("div", { className: "fakta-grid" },
        el("div", { className: "fakta-celle" }, el("span", null, "Representanter"), el("b", null, s.utjevningsmandater > 0 ? `${s.representanter} (${s.utjevningsmandater} utjevning)` : `${s.representanter} (ingen utjevning)`)),
        el("div", { className: "fakta-celle" }, el("span", null, "Lovbehandling"), el("b", null, s.kammerform)),
        el("div", { className: "fakta-celle" }, el("span", null, "Riksretten"), el("b", null, s.riksrettTekst)),
        el("div", { className: "fakta-celle" }, el("span", null, "Arvefølge (§ 6)"), el("b", null, s.arveTekst)),
        el("div", { className: "fakta-celle" }, el("span", null, "Stemmerett (§ 50)"), el("b", null, s.stemmerettTekst)),
        el("div", { className: "fakta-celle" }, el("span", null, "Domstolskontroll"), el("b", null, s.prøvingsrett89 ? "§ 89 og § 90-råd i kraft" : s.kapittelE ? "Kapittel E, før § 89/§ 90" : "Ikke kodifisert"))
      ),
      el("ul", { className: "endrings-liste" }, ...s.endringer.map(e => el("li", null, e)))
    );
    if (window.Bevisspor) {
      window.Bevisspor.oppdater(detalj, "lovlag.historikk", {
        detalj: `Valgt tidssnitt: ${s.år} (${s.tittel}).`
      });
    }

    const hovedProfiler = P.PROFILER;
    $("hist-profil-knapper").replaceChildren(...hovedProfiler.map(p =>
      el("button", {
        type: "button",
        "data-hprofil": p.id,
        "aria-pressed": String(p.id === tilstand.histProfilId),
        onclick: () => { tilstand.histProfilId = p.id; tegnHistorikk(); }
      }, p.navn)
    ));

    const valgtProfil = hovedProfiler.find(p => p.id === tilstand.histProfilId).profil;
    const tabell = $("historikk-tabell");
    const thead = el("thead", null,
      el("tr", null,
        el("th", null, "Tema og paragrafer"),
        ...R.SNITT.map(sn => el("th", null, String(sn.år)))
      )
    );
    const tbody = el("tbody", null,
      ...R.HISTORISKE_TEMAER.map(t =>
        el("tr", null,
          el("td", null,
            el("strong", null, t.navn),
            el("span", { className: "tema-sub" }, `${t.par} · ${t.notat}`)
          ),
          ...R.SNITT.map(sn => {
            const k = R.vurderHistorisk(sn.id, valgtProfil, t.id);
            const info = R.HISTORISK_KODE_TEKST[k];
            return el("td", { className: "celle" },
              el("span", { className: `merke ${info.klasse}` }, info.kort)
            );
          })
        )
      )
    );
    const tfoot = el("tfoot", null,
      el("tr", null,
        el("td", null, "Antall motstrider i snittet"),
        ...R.SNITT.map(sn => el("td", { className: "celle" }, String(R.evaluerSnitt(sn.id, valgtProfil).motstrid)))
      )
    );
    tabell.replaceChildren(thead, tbody, tfoot);
  }

  // --- Koble lesningsvalg for panel 1 og 2 ---

  document.querySelectorAll('input[name="lesning-t90"]').forEach(inp => {
    inp.onchange = () => { tilstand.t90 = inp.value; tegnDomOgKrav(); tegnForslag(); };
  });
  document.querySelectorAll('input[name="lesning-sam"]').forEach(inp => {
    inp.onchange = () => { tilstand.sam = inp.value; tegnDomOgKrav(); tegnForslag(); };
  });

  tegnLovlag();
  tegnForslag();
  tegnHistorikk();
})();
