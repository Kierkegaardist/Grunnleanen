/* Dokument 12-laboratoriet 2025–2029 (milepæl 7) på lovlag.html.
   All logikk ligger i dok12regler.js, som er kryssjekket mot tester/Dokument12.lean. */
(() => {
  "use strict";
  const D = window.Dok12Regler;
  const P = window.ProfilRegler;
  const R = window.LovlagRegler;
  const panel = document.getElementById("panel-dok12");
  if (!D || !P || !R || !panel) return;

  const tilstand = {
    filter: "alle",
    dokId: "dok12_35_stemmerett16",
    profilId: "strengOrdlyd",
    modus: "normal"
  };

  const FILTRE = [
    { id: "alle", navn: "Alle" },
    { id: "tilBehandling", navn: "Til behandling" },
    { id: "forkastet", navn: "Ikke bifalt" },
    { id: "vedtatt", navn: "Vedtatt" }
  ];

  const MÅNEDER = ["januar", "februar", "mars", "april", "mai", "juni", "juli", "august", "september", "oktober", "november", "desember"];

  const $ = id => document.getElementById(id);

  function el(tag, props, ...barn) {
    const n = document.createElement(tag);
    if (props) {
      for (const [k, v] of Object.entries(props)) {
        if (k === "className") n.className = v;
        else if (k.startsWith("on")) n[k] = v;
        else if (v !== undefined && v !== null && v !== false) n.setAttribute(k, String(v));
      }
    }
    for (const b of barn) {
      if (b === null || b === undefined || b === false) continue;
      n.append(typeof b === "string" ? document.createTextNode(b) : b);
    }
    return n;
  }

  function datoTekst(iso) {
    const [å, m, d] = iso.split("-").map(Number);
    return `${d}. ${MÅNEDER[m - 1]} ${å}`;
  }

  function kortNr(dok) {
    // «Dokument 12:35 (2023–2024)» → «12:35»
    const treff = /12:\d+/.exec(dok.dokumentNr);
    return treff ? treff[0] : dok.dokumentNr;
  }

  function valgtProfil() {
    return P.PROFILER.find(p => p.id === tilstand.profilId);
  }

  function lesning() {
    return D.lesningFraProfil(valgtProfil().profil);
  }

  function synlige() {
    return tilstand.filter === "alle" ? D.DOKUMENT12 : D.DOKUMENT12.filter(d => d.status === tilstand.filter);
  }

  function velgDok(id) {
    tilstand.dokId = id;
    const dok = D.DOKUMENT12_KART[id];
    if (tilstand.filter !== "alle" && dok.status !== tilstand.filter) tilstand.filter = "alle";
    tegn();
  }

  // --- Filter og forslagsvalg ---

  function tegnFilterOgKnapper() {
    $("dok12-filter").replaceChildren(...FILTRE.map(f => {
      const antall = f.id === "alle" ? D.DOKUMENT12.length : D.DOKUMENT12.filter(d => d.status === f.id).length;
      return el("button", {
        type: "button",
        "data-dok12-filter": f.id,
        "aria-pressed": String(f.id === tilstand.filter),
        onclick: () => {
          tilstand.filter = f.id;
          const liste = synlige();
          if (!liste.some(d => d.id === tilstand.dokId)) tilstand.dokId = liste[0].id;
          tegn();
        }
      }, `${f.navn} (${antall})`);
    }));

    $("dok12-knapper").replaceChildren(...synlige().map(d =>
      el("button", {
        type: "button",
        "data-dok12": d.id,
        "aria-pressed": String(d.id === tilstand.dokId),
        title: d.fullTittel,
        onclick: () => velgDok(d.id)
      }, `${kortNr(d)}: ${d.kortTittel}`)
    ));
  }

  // --- Detaljkort ---

  function tegnDetalj(dok) {
    const st = D.STATUS_TEKST[dok.status];
    const v = dok.votering;
    const voteringsboks = v
      ? el("div", { className: `dok12-votering ${v.vedtatt ? "vedtatt" : "forkastet"}` },
          el("span", { className: "dok12-etikett" }, `Votering ${datoTekst(v.dato)}`),
          el("b", null, `${v.for} for · ${v.mot} mot · ${v.ikkeTilstede} ikke til stede`),
          el("span", null, v.vedtatt
            ? "Vedtatt med minst to tredjedels flertall (§ 121)."
            : "Ikke bifalt: to tredjedels flertall (§ 121) ble ikke oppnådd."),
          dok.innstilling ? el("span", { className: "dok12-sub" }, dok.innstilling) : null)
      : el("div", { className: "dok12-votering ventende" },
          el("span", { className: "dok12-etikett" }, "Votering"),
          el("b", null, "Ikke votert ennå"),
          el("span", null, "Kan avgjøres av Stortinget i perioden 2025–2029."));

    $("dok12-detalj").replaceChildren(
      el("div", { className: "dok12-detalj-hode" },
        el("p", { className: "par-merke" }, `${dok.dokumentNr} · sak ${dok.sakId} · fremsatt ${datoTekst(dok.fremsattDato)}`),
        el("span", { className: `merke ${st.klasse}` }, st.kort)
      ),
      el("h3", null, dok.kortTittel),
      el("ul", { className: "dok12-paragrafer", "aria-label": "Paragrafer i modellen" },
        ...dok.paragrafer.map(p => el("li", null, p))),
      el("p", { className: "dok12-fulltittel" }, dok.fullTittel),
      el("p", { className: "dok12-stillere" },
        el("span", { className: "dok12-etikett" }, dok.forslagsstillere.length > 1 ? "Forslagsstillere" : "Forslagsstiller"),
        dok.forslagsstillere.join(", ")),
      el("p", { className: "dok12-sammendrag" }, dok.sammendrag),
      voteringsboks,
      el("p", { className: "dok12-statuslinje" }, dok.statusTekst),
      el("p", { className: "dok12-lenker" },
        el("a", { href: dok.sakUrl, target: "_blank", rel: "noopener" }, "Saken på stortinget.no"),
        " · ",
        el("a", { href: dok.dokumentUrl, target: "_blank", rel: "noopener" }, "Forslagsteksten på stortinget.no"))
    );
  }

  // --- Profil og nødmodus ---

  function tegnProfilvalg() {
    $("dok12-profil-knapper").replaceChildren(...P.PROFILER.map(p =>
      el("button", {
        type: "button",
        "data-dok12-profil": p.id,
        "aria-pressed": String(p.id === tilstand.profilId),
        title: p.beskrivelse,
        onclick: () => { tilstand.profilId = p.id; tegn(); }
      }, p.navn)
    ));
    const { t90, sam } = lesning();
    $("dok12-lesning").textContent =
      `${valgtProfil().beskrivelse} Lovlaget prøves da med § 90 «${t90 === "alle" ? "alle dommere" : "bare faste dommere"}» og § 86 «${sam === "streng" ? "streng sammensetning" : "lov kan erstatte"}».`;
    $("dok12-derogasjon").checked = tilstand.modus === "derogasjon";
  }

  // --- Lovlaget: 15 lovinstanser ---

  function tegnLovlag(dok) {
    const { t90, sam } = lesning();
    const res = D.evaluerDok12Lov(t90, sam, dok.id);
    $("dok12-lov-telling").replaceChildren(
      el("div", { className: "bu" }, el("dt", null, "Rokket"), el("dd", null, String(res.antall.BU))),
      el("div", { className: "bg" }, el("dt", null, "Åpnet"), el("dd", null, String(res.antall.BG))),
      el("div", { className: "ug" }, el("dt", null, "Uendret gyldig"), el("dd", null, String(res.antall.UG))),
      el("div", { className: "fu" }, el("dt", null, "Forblir ugyldig"), el("dd", null, String(res.antall.FU)))
    );

    $("dok12-lov-liste").replaceChildren(...res.rader.map(r => {
      const info = R.EFFEKT_TEKST[r.effekt];
      const lagNavn = R.LOVLAG.find(l => l.id === r.instans.lag).navn;
      const berørt = r.effekt === "BU" || r.effekt === "BG";
      return el("li", { className: `instans-kort ${info.klasse}${berørt ? " berort" : ""}`, "data-instans": r.instans.id },
        el("div", { className: "instans-hode" },
          el("span", { className: "instans-lag" }, lagNavn),
          el("span", { className: `merke ${info.klasse}` }, info.kort)
        ),
        el("h4", null, r.instans.navn)
      );
    }));

    const notat = $("dok12-lov-notat");
    const deler = [dok.merknadLovlag];
    if (dok.id === "dok12_27_sperregrense5") {
      const underForslag = D.prøvValglovUnderDok12(dok.id, D.VALGLOV_FEM_PROSENT);
      const iDag = R.prøvValglov(D.VALGLOV_FEM_PROSENT);
      deler.push(`Kontroll av valglovFemProsent: ${underForslag ? "gyldig" : "ugyldig"} under forslaget, ${iDag ? "gyldig" : "ugyldig"} under dagens § 59.`);
    }
    notat.textContent = deler.filter(Boolean).join(" ");
    notat.hidden = !notat.textContent;
    return res;
  }

  // --- Konsistenskartet: 14 situasjoner ---

  function tegnKart(dok) {
    const profil = valgtProfil().profil;
    const kart = D.evaluerDok12Kart(tilstand.modus, profil, dok.id);
    const før = P.konsistenskart(profil).antall;

    const erDerogasjon = dok.id === "dok12_19_derogasjon113b" && tilstand.modus === "derogasjon";
    $("dok12-kart-telling").replaceChildren(
      el("div", { className: "motstrid" }, el("dt", null, "Motstrid"), el("dd", null, String(kart.antall.motstrid))),
      el("div", { className: "lost" }, el("dt", null, erDerogasjon ? "Midlertidig fraveket" : "Løst av forslaget"), el("dd", null, String(kart.løst))),
      el("div", { className: "hull" }, el("dt", null, "Hull"), el("dd", null, String(kart.antall.hull))),
      el("div", { className: "tomRegel" }, el("dt", null, "Tom regel"), el("dd", null, String(kart.antall.tomRegel)))
    );

    const tomme = n => `${n} ${n === 1 ? "tom regel" : "tomme regler"}`;
    const deler = [
      `Gjeldende Grunnlov under «${valgtProfil().navn}»: ${før.motstrid} motstrid, ${før.hull} hull, ${tomme(før.tomRegel)}.`,
      `Med ${kortNr(dok)}: ${kart.antall.motstrid} motstrid, ${kart.antall.hull} hull, ${tomme(kart.antall.tomRegel)}, ${kart.antall.konsistent} konsistente.`,
      kart.nySpenning > 0 ? `${kart.nySpenning} ny spenning oppstår.` : "Ingen nye spenninger oppstår.",
      dok.merknadKart
    ];
    $("dok12-kart-notat").textContent = deler.filter(Boolean).join(" ");

    $("dok12-kart-liste").replaceChildren(...kart.rader.map(r => {
      const end = D.ENDRING_TEKST[r.endring];
      const fu = P.UTFALL[r.før];
      const eu = P.UTFALL[r.etter];
      return el("li", { className: `dok12-sit ${end.klasse}`, "data-situasjon": r.situasjon.id },
        el("div", { className: "instans-hode" },
          el("span", { className: "instans-lag" }, `Funn ${r.situasjon.funn} · ${r.situasjon.paragrafer}`),
          el("span", { className: `merke ${end.klasse}` }, erDerogasjon && r.endring === "L" ? "Fraveket (30 d.)" : end.kort)
        ),
        el("h4", null, r.situasjon.tittel),
        el("p", { className: "dok12-overgang" },
          el("span", { className: `merke ${r.før}` }, fu.navn),
          el("span", { className: "dok12-pil", "aria-hidden": "true" }, "→"),
          el("span", { className: `merke ${r.etter}` }, eu.navn))
      );
    }));
    return kart;
  }

  // --- Oversiktstabell over alle ti forslag ---

  function tegnMatrise() {
    const profil = valgtProfil().profil;
    const { t90, sam } = lesning();
    const thead = el("thead", null, el("tr", null,
      el("th", { scope: "col" }, "Dokument"),
      el("th", { scope: "col" }, "Status"),
      el("th", { scope: "col" }, "Paragrafer"),
      el("th", { scope: "col" }, "Rokkede lover"),
      el("th", { scope: "col" }, "Løste spenninger"),
      el("th", { scope: "col" }, "Funn 145")
    ));
    const tbody = el("tbody", null, ...D.DOKUMENT12.map(dok => {
      const lov = D.evaluerDok12Lov(t90, sam, dok.id);
      const kart = D.evaluerDok12Kart(tilstand.modus, profil, dok.id);
      const u145 = D.evaluerDok12Situasjon(tilstand.modus, profil, dok.id, "s145_utjevning");
      const st = D.STATUS_TEKST[dok.status];
      const valgt = dok.id === tilstand.dokId;
      const løsteFunn = kart.rader.filter(r => r.endring === "L").map(r => r.situasjon.funn);
      return el("tr", {
        className: valgt ? "valgt" : "",
        "data-dok12-rad": dok.id,
        "aria-current": valgt ? "true" : null,
        onclick: () => velgDok(dok.id)
      },
        el("th", { scope: "row" },
          el("button", { type: "button", className: "dok12-radknapp", onclick: e => { e.stopPropagation(); velgDok(dok.id); } }, kortNr(dok)),
          el("span", { className: "tema-sub" }, dok.kortTittel)),
        el("td", null, el("span", { className: `merke ${st.klasse}` }, st.kort)),
        el("td", null, dok.paragrafer.join(", ")),
        el("td", { className: "celle" },
          el("b", { className: lov.antall.BU > 0 ? "dok12-tall bu" : "dok12-tall" }, String(lov.antall.BU)),
          lov.antall.BG > 0 ? el("span", { className: "tema-sub" }, `+${lov.antall.BG} åpnet`) : null),
        el("td", { className: "celle" },
          el("b", { className: kart.løst > 0 ? "dok12-tall lost" : "dok12-tall" }, String(kart.løst)),
          løsteFunn.length ? el("span", { className: "tema-sub" }, "funn " + løsteFunn.join(", ")) : null),
        el("td", { className: "celle" }, el("span", { className: `merke ${u145}` }, P.UTFALL[u145].navn))
      );
    }));
    $("dok12-matrise-notat").textContent =
      `Alle ti forslag under «${valgtProfil().navn}»${tilstand.modus === "derogasjon" ? " med vedtatt nødderogasjon" : ""}. Velg en rad for å se detaljene.`;
    $("dok12-matrise").replaceChildren(thead, tbody);
  }

  // --- Samlet tegning ---

  function tegn() {
    const dok = D.DOKUMENT12_KART[tilstand.dokId];
    tegnFilterOgKnapper();
    tegnDetalj(dok);
    tegnProfilvalg();
    const lov = tegnLovlag(dok);
    const kart = tegnKart(dok);
    tegnMatrise();

    if (window.Bevisspor) {
      const modusTekst = tilstand.modus === "derogasjon" ? "vedtatt nødderogasjon" : "normal statsdrift";
      window.Bevisspor.oppdater(panel, "lovlag.dok12", {
        detalj: `Valgt: ${dok.dokumentNr} under «${valgtProfil().navn}» (${modusTekst}) – ${lov.antall.BU} rokket og ${lov.antall.BG} åpnet lovinstans, ${kart.løst} spenning${kart.løst === 1 ? "" : "er"} løst, funn 145 består.`
      });
    }
  }

  $("dok12-derogasjon").onchange = e => {
    tilstand.modus = e.target.checked ? "derogasjon" : "normal";
    tegn();
  };

  tegn();
})();
