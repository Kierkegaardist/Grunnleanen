/* Grunnleanen – interaktiv grunnlovsutforsker & klasseromsvisning (enkelt.html).
   Bruker nøyaktig de samme Lean-kontrollerte regelfilene som resten av nettstedet:
   beregning.js, lovregler.js, landsvalgregler.js, landsvalg-data.js,
   statsregler.js, arvregler.js og rettsregler.js. */
(function () {
  "use strict";

  const $ = id => document.getElementById(id);
  const SVG_NS = "http://www.w3.org/2000/svg";

  function settTekst(el, tekst) { if (el) el.textContent = tekst; }
  function lag(tag, kl, tekst) {
    const el = document.createElement(tag);
    if (kl) el.className = kl;
    if (tekst !== undefined) el.textContent = tekst;
    return el;
  }
  function lagSvg(tag, attr) {
    const el = document.createElementNS(SVG_NS, tag);
    for (const [k, v] of Object.entries(attr || {})) el.setAttribute(k, String(v));
    return el;
  }

  /* =====================================================================
     FREMDRIFT & STORSKJERM / PRESENTASJONSMODUS
     ===================================================================== */
  const seksjoner = Array.from(document.querySelectorAll("section[data-stasjon-nr]"));
  const stasjonsLenker = Array.from(document.querySelectorAll("#e-stasjonsliste a"));
  const utforsket = new Set([0]);
  let aktivStasjon = 0;

  function merkUtforsket(nr) {
    if (nr < 0 || nr >= seksjoner.length) return;
    utforsket.add(nr);
    stasjonsLenker.forEach(a => {
      const i = Number(a.dataset.stasjon);
      a.classList.toggle("besokt", utforsket.has(i));
    });
    settTekst($("e-fremdrift"), `${utforsket.size} / ${seksjoner.length} utforsket`);
  }

  function velgStasjon(nr, rull) {
    aktivStasjon = Math.max(0, Math.min(seksjoner.length - 1, nr));
    merkUtforsket(aktivStasjon);
    seksjoner.forEach((s, i) => s.classList.toggle("pres-aktiv", i === aktivStasjon));
    stasjonsLenker.forEach(a => {
      if (Number(a.dataset.stasjon) === aktivStasjon) a.setAttribute("aria-current", "location");
      else a.removeAttribute("aria-current");
    });
    settTekst($("pres-tittel"), seksjoner[aktivStasjon].dataset.stasjonTittel || "");
    $("pres-forrige").disabled = aktivStasjon === 0;
    $("pres-neste").disabled = aktivStasjon === seksjoner.length - 1;
    if (document.body.classList.contains("storskjerm")) {
      window.scrollTo({ top: 0, behavior: "instant" });
    } else if (rull) {
      seksjoner[aktivStasjon].scrollIntoView({ behavior: "smooth" });
    }
  }

  function hoppTilStasjon(nr) {
    velgStasjon(nr, true);
  }

  stasjonsLenker.forEach(a => {
    a.addEventListener("click", e => {
      const nr = Number(a.dataset.stasjon);
      if (document.body.classList.contains("storskjerm")) {
        e.preventDefault();
        velgStasjon(nr, false);
      } else {
        merkUtforsket(nr);
        aktivStasjon = nr;
      }
    });
  });

  function settStorskjerm(på) {
    document.body.classList.toggle("storskjerm", på);
    $("storskjerm-knapp").setAttribute("aria-pressed", String(på));
    settTekst($("storskjerm-etikett"), på ? "Storskjerm: På" : "Storskjerm");
    if (på) {
      velgStasjon(aktivStasjon, false);
    } else if (document.fullscreenElement && document.exitFullscreen) {
      document.exitFullscreen().catch(() => {});
    }
  }

  $("storskjerm-knapp").addEventListener("click", () => {
    settStorskjerm(!document.body.classList.contains("storskjerm"));
  });
  $("pres-avslutt").addEventListener("click", () => settStorskjerm(false));
  $("pres-forrige").addEventListener("click", () => velgStasjon(aktivStasjon - 1, false));
  $("pres-neste").addEventListener("click", () => velgStasjon(aktivStasjon + 1, false));
  $("pres-fullskjerm").addEventListener("click", () => {
    if (!document.fullscreenElement) {
      if (document.documentElement.requestFullscreen) {
        document.documentElement.requestFullscreen().catch(() => {});
      }
    } else if (document.exitFullscreen) {
      document.exitFullscreen().catch(() => {});
    }
  });
  document.addEventListener("fullscreenchange", () => {
    settTekst($("pres-fullskjerm"), document.fullscreenElement ? "Avslutt fullskjerm" : "Fullskjerm");
  });
  document.addEventListener("keydown", e => {
    if (!document.body.classList.contains("storskjerm")) return;
    if (e.target && ["INPUT", "SELECT", "TEXTAREA"].includes(e.target.tagName)) return;
    if (e.key === "ArrowRight") { e.preventDefault(); velgStasjon(aktivStasjon + 1, false); }
    else if (e.key === "ArrowLeft") { e.preventDefault(); velgStasjon(aktivStasjon - 1, false); }
    else if (e.key === "Escape") { settStorskjerm(false); }
  });
  velgStasjon(0, false);

  /* =====================================================================
     STASJON 1: MAKTFORTELINGEN (Interaktivt SVG-diagram + stresstest)
     ===================================================================== */
  const maktData = {
    folket: {
      tag: "Grunnloven § 49 og § 50",
      tittel: "Folket er kilden til makten",
      tekst: "Hvert fjerde år velger norske borgere som fyller 18 år i valgåret hvilke 169 representanter som skal sitte på Stortinget. Uten støtte fra velgerne kan ingen politiker bli sittende.",
      eksempel: "Eksempel: Ved stortingsvalget i 2025 avga over 3,2 millioner velgere godkjente partistemmer på tvers av 19 valgdistrikter.",
      hoppNr: 3, hoppTekst: "Utforsk ekte valgresultater (2009–2025) →"
    },
    stortinget: {
      tag: "Lovgivende og bevilgende makt · §§ 49 og 75",
      tittel: "Stortinget lager lovene og styrer statsbudsjettet",
      tekst: "Stortinget vedtar alle lover, fastsetter skatter og avgifter, bestemmer hvordan statens penger skal brukes, og fører kontroll med at regjeringen følger vedtakene.",
      eksempel: "Eksempel: En vanlig lov krever vanlig flertall, mens Grunnloven krever både minst 113 fremmøtte og to tredjedels flertall i neste valgperiode.",
      hoppNr: 1, hoppTekst: "Stem direkte i Stortingssalen →"
    },
    regjeringen: {
      tag: "Utøvende makt · §§ 3, 12 og 27",
      tittel: "Regjeringen og Kongen styrer landet til daglig",
      tekst: "Regjeringen (statsministeren og statsrådene) legger fram lovforslag og statsbudsjett og leder departementene. Kongen er statsoverhode og holder statsråd med regjeringen hver fredag.",
      eksempel: "Eksempel: Regjeringen kan bare fatte gyldige vedtak i statsråd når over halvparten av medlemmene er til stede (§ 27).",
      hoppNr: 4, hoppTekst: "Prøv statsrådsbordet og mistillit →"
    },
    domstolene: {
      tag: "Dømmende makt · §§ 88, 89 og 95",
      tittel: "Uavhengige domstoler beskytter loven og borgerne",
      tekst: "Domstolene avgjør tvister og straffesaker helt uavhengig av politikerne. Verken Stortinget eller regjeringen kan gi en dommer beskjed om hva dommen skal bli.",
      eksempel: "Eksempel: Hvis staten bruker en lov i strid med Grunnloven, har domstolene plikt til å sette den til side i saken (§ 89).",
      hoppNr: 5, hoppTekst: "Prøv fire dommer-dilemmaer →"
    },
    valg: {
      tag: "Kontrollmekanisme · Stortingsvalg (§§ 54–59)",
      tittel: "Hvert fjerde år skifter velgerne ut Stortinget",
      tekst: "Ingen stortingsperiode varer evig. Regelmessige, frie valg tvinger politikerne til å stå til ansvar overfor velgerne og gir nye partier sjansen til å vinne flertall.",
      eksempel: "Eksempel: I 2021 kom en lokal liste fra Finnmark (Pasientfokus) rett inn på Stortinget på ett sterkt fylkesresultat – selv uten 4 % på landsbasis.",
      hoppNr: 3, hoppTekst: "Se alle 19 valgdistrikter →"
    },
    kaste: {
      tag: "Kontrollmekanisme · Parlamentarisme (§ 15)",
      tittel: "Stortinget kan felle regjeringen med mistillit",
      tekst: "Hvis flertallet på Stortinget vedtar at det ikke lenger har tillit til regjeringen eller en statsråd, plikter vedkommende å søke avskjed – og Kongen plikter å innvilge søknaden.",
      eksempel: "Eksempel: Frem til en ny regjering tar over, får den felte regjeringen bare utføre helt nødvendig løpende drift.",
      hoppNr: 4, hoppTekst: "Test mistillit ved statsrådsbordet →"
    },
    veto: {
      tag: "Kontrollmekanisme · Utsettende veto (§§ 77–79)",
      tittel: "Kongen kan bare utsette en lov – aldri stoppe den for alltid",
      tekst: "Regjeringen foreslår de fleste lover, og Kongen skriver under før de trer i kraft. Hvis Kongen nekter, kan Stortinget likevel gjøre forslaget til lov ved å vedta det uendret på nytt etter to stortingsvalg (§ 79).",
      eksempel: "Eksempel: Regelen hindrer at en uvalgt monark permanent kan blokkere et varig flertall i folkevalgte organer.",
      hoppNr: 2, hoppTekst: "Følg et lovforslag gjennom lovgangen →"
    },
    grunnlov: {
      tag: "Kontrollmekanisme · Prøvingsrett (§ 89)",
      tittel: "Domstolene stopper lover som bryter Grunnloven",
      tekst: "Selv et flertall på Stortinget må følge spillereglene i Grunnloven. Kommer det en rettssak der en vanlig lov kolliderer med Grunnloven, vinner Grunnloven.",
      eksempel: "Eksempel: Hvis Stortinget vedtok straff med tilbakevirkende kraft (§ 97), plikter domstolen å nekte å bruke straffen.",
      hoppNr: 5, hoppTekst: "Test rettighetsgrensene selv →"
    },
    utnevning: {
      tag: "Kontrollmekanisme · Domstolskontroll av forvaltningen (§ 89)",
      tittel: "Domstolene kontrollerer regjeringens og politiets vedtak",
      tekst: "Også regjeringen, departementene og politiet må holde seg innenfor lov og grunnlov. Borgere som rammes av ulovlige vedtak eller frihetsberøvelse har rett til å få saken prøvd av en uavhengig domstol.",
      eksempel: "Eksempel: Ingen kan holdes fengslet uten lovhjemmel og rask fremstilling for en dommer (§ 94).",
      hoppNr: 5, hoppTekst: "Prøv sak 2 om frihetsberøvelse →"
    }
  };

  const stressData = {
    domstolene: {
      tag: "Stresstest · Uten uavhengige domstoler",
      tittel: "Hva bryter sammen uten domstolene?",
      tekst: "Uten uavhengige domstoler mister både Grunnloven (§ 89) og menneskerettighetene (§§ 92–113) sin håndheving. Et flertall på Stortinget eller en regjering kunne da bryte Grunnloven uten at noen hadde makt til å stanse det.",
      eksempel: "To kontrollpiler brister samtidig: Grunnlovskontrollen mot Stortinget og rettssikkerhetskontrollen mot regjering og politi.",
      hoppNr: 5, hoppTekst: "Se hvordan domstolene prøver rettigheter →"
    },
    folket: {
      tag: "Stresstest · Uten frie stortingsvalg",
      tittel: "Hva bryter sammen uten frie valg?",
      tekst: "Uten regelmessige, frie valg mister velgerne muligheten til å skifte ut politikerne. Stortinget ville ikke lenger representere folket, og regelen om at grunnlovsendringer må vente til etter neste valg (§ 121) ville miste sin mening.",
      eksempel: "Demokratiets grunnlinje brytes: Politikerne trenger ikke lenger vinne tillit hos borgerne hvert fjerde år.",
      hoppNr: 3, hoppTekst: "Utforsk hvordan stortingsvalget fungerer →"
    },
    stortinget: {
      tag: "Stresstest · Uten et fritt Storting",
      tittel: "Hva bryter sammen uten Stortinget?",
      tekst: "Uten Stortinget kan regjeringen styre uten folkevalgt lovgivning, uten budsjettkontroll og uten trussel om mistillit (§ 15). Makten samles på én hånd – stikk i strid med Grunnlovens maktfordeling fra 1814.",
      eksempel: "Tre kontrollpiler faller bort samtidig: valgkanalen fra folket, budsjett- og mistillitskontrollen, og den demokratiske lovgangen.",
      hoppNr: 1, hoppTekst: "Se hvordan Stortinget stemmer →"
    }
  };

  let valgtMakt = "folket";
  let fjernetMakt = "ingen";

  function tegnMakt() {
    document.querySelectorAll(".makt-node").forEach(n => {
      const id = n.dataset.node;
      n.classList.toggle("fjernet", fjernetMakt === id);
      n.classList.toggle("aktiv", fjernetMakt === "ingen" && valgtMakt === id);
    });
    document.querySelectorAll(".makt-pil-gruppe").forEach(p => {
      const krever = (p.dataset.krever || "").split(" ");
      const brutt = fjernetMakt !== "ingen" && krever.includes(fjernetMakt);
      p.classList.toggle("brutt", brutt);
      p.classList.toggle("aktiv", !brutt && fjernetMakt === "ingen" && p.dataset.makt === valgtMakt);
    });
    document.querySelectorAll("[data-fjern]").forEach(b =>
      b.setAttribute("aria-pressed", String(b.dataset.fjern === fjernetMakt))
    );

    const boks = $("makt-forklaring");
    const info = fjernetMakt !== "ingen" ? stressData[fjernetMakt] : (maktData[valgtMakt] || maktData.folket);
    boks.classList.toggle("advarsel", fjernetMakt !== "ingen");
    boks.innerHTML = "";
    boks.append(
      lag("span", "fokus-tag", info.tag),
      lag("h3", "", info.tittel),
      lag("p", "", info.tekst),
      lag("div", "fokus-eksempel", info.eksempel)
    );
    const knapp = lag("a", "e-hopp", info.hoppTekst);
    knapp.href = "#" + seksjoner[info.hoppNr].id;
    knapp.addEventListener("click", e => {
      e.preventDefault();
      hoppTilStasjon(info.hoppNr);
    });
    boks.append(knapp);
  }

  document.querySelectorAll("[data-makt]").forEach(el => {
    const aktiver = () => {
      fjernetMakt = "ingen";
      valgtMakt = el.dataset.makt;
      merkUtforsket(0);
      tegnMakt();
    };
    el.addEventListener("click", aktiver);
    el.addEventListener("keydown", e => {
      if (e.key === "Enter" || e.key === " ") { e.preventDefault(); aktiver(); }
    });
  });
  document.querySelectorAll("[data-fjern]").forEach(b =>
    b.addEventListener("click", () => {
      fjernetMakt = b.dataset.fjern;
      merkUtforsket(0);
      tegnMakt();
    })
  );
  tegnMakt();

  /* =====================================================================
     HJELPER: 169-SETERS HALVSIRKEL (brukes i både Stasjon 2 og Stasjon 4)
     ===================================================================== */
  function byggSalPunkter() {
    const N = ANTALL_REPRESENTANTER;
    const rader = 7, cx = 200, cy = 198, indre = 78, ytre = 186;
    const radier = [];
    let sum = 0;
    for (let i = 0; i < rader; i++) {
      radier.push(indre + (i * (ytre - indre)) / (rader - 1));
      sum += radier[i];
    }
    const antall = radier.map(rad => (N * rad) / sum);
    const heltall = antall.map(Math.floor);
    const igjen = N - heltall.reduce((a, b) => a + b, 0);
    antall.map((a, j) => ({ j, rest: a - Math.floor(a) }))
      .sort((a, b) => b.rest - a.rest)
      .slice(0, igjen)
      .forEach(o => { heltall[o.j]++; });

    const punkter = [];
    radier.forEach((rad, j) => {
      const n = heltall[j];
      for (let k = 0; k < n; k++) {
        const vinkel = Math.PI - (Math.PI * k) / (n - 1);
        punkter.push({ x: cx + rad * Math.cos(vinkel), y: cy - rad * Math.sin(vinkel), vinkel, rad });
      }
    });
    punkter.sort((a, b) => b.vinkel - a.vinkel || a.rad - b.rad);
    return punkter;
  }
  const SAL_PUNKTER = byggSalPunkter();

  /* =====================================================================
     STASJON 2: STORTINGSSALEN LIVE (Klikkbare 169 seter + målere + utfordring)
     ===================================================================== */
  const N = ANTALL_REPRESENTANTER; // 169
  const salState = { modus: "grunnlov", tilStede: 113, ja: 76, pensel: "ja", utfordringKlart: false };
  // Individuelle setetilstander ("ja" | "nei" | "borte") synkronisert med tilStede/ja
  let seteVerdier = new Array(N).fill("borte");

  function synkSeterFraTall() {
    for (let i = 0; i < N; i++) {
      seteVerdier[i] = i < salState.ja ? "ja" : i < salState.tilStede ? "nei" : "borte";
    }
  }
  function synkTallFraSeter() {
    let ja = 0, nei = 0;
    for (const v of seteVerdier) {
      if (v === "ja") ja++;
      else if (v === "nei") nei++;
    }
    salState.ja = ja;
    salState.tilStede = ja + nei;
  }
  synkSeterFraTall();

  let drarSete = false;
  const salSeter = SAL_PUNKTER.map((p, idx) => {
    const c = lagSvg("circle", { cx: p.x.toFixed(1), cy: p.y.toFixed(1), r: "6.85", "data-sete": idx });
    const mal = () => {
      seteVerdier[idx] = salState.pensel;
      synkTallFraSeter();
      merkUtforsket(1);
      tegnSal();
    };
    c.addEventListener("pointerdown", e => { e.preventDefault(); drarSete = true; mal(); });
    c.addEventListener("pointerenter", () => { if (drarSete) mal(); });
    $("e-sal-seter").appendChild(c);
    return c;
  });
  window.addEventListener("pointerup", () => { drarSete = false; });

  function tegnSal() {
    const t = salState.tilStede;
    const ja = Math.min(salState.ja, t);
    salState.ja = ja;
    const nei = t - ja;
    const borte = N - t;
    const erGrunnlov = salState.modus === "grunnlov";

    $("modus-grunnlov").setAttribute("aria-pressed", String(erGrunnlov));
    $("modus-vanlig").setAttribute("aria-pressed", String(!erGrunnlov));
    document.querySelectorAll("[data-pensel]").forEach(b =>
      b.setAttribute("aria-pressed", String(b.dataset.pensel === salState.pensel))
    );

    $("e-tilstede").value = t;
    $("e-ja").max = t;
    $("e-ja").value = ja;
    $("e-ja").disabled = t === 0;
    settTekst($("e-tilstede-tall"), `${t} av ${N}`);
    settTekst($("e-ja-tall"), `${ja} av ${t}`);

    settTekst($("e-tf-ja"), String(ja));
    settTekst($("e-tf-nei"), String(nei));
    settTekst($("e-tf-borte"), String(borte));
    settTekst($("e-sal-tall"), `${ja} – ${nei}`);
    settTekst($("e-sal-prosent"), t > 0 ? `${((ja / t) * 100).toFixed(1).replace(".", ",")} % ja` : "Ingen stemmer");

    for (let i = 0; i < salSeter.length; i++) {
      const v = seteVerdier[i];
      salSeter[i].setAttribute("fill", v === "ja" ? "var(--ja)" : v === "nei" ? "var(--nei)" : "var(--borte)");
    }

    // Beregn både grunnlov (§§ 73 + 121 via beregning.js) og vanlig lov (§ 73)
    const grl = beregn(t, ja);
    const grlOk = grl["vedtaksført"] && grl.flertall;
    const vanMott = 2 * t >= N; // minst 85
    const vanJa = t > 0 && 2 * ja > t;
    const vanOk = vanMott && vanJa;

    const nokMott = erGrunnlov ? grl["vedtaksført"] : vanMott;
    const nokJa = erGrunnlov ? grl.flertall : vanJa;
    const minMott = erGrunnlov ? 113 : 85;
    const minJa = erGrunnlov ? Math.ceil((2 * t) / 3) : Math.floor(t / 2) + 1;

    settTekst($("e-tilstede-hjelp"), erGrunnlov
      ? "Grunnlovsendring krever minst 113 av 169 til stede (to tredjedeler)."
      : "Vanlig lov krever minst 85 av 169 til stede (halvparten).");
    settTekst($("e-ja-hjelp"), t > 0
      ? `Med ${t} i salen trengs minst ${minJa} ja-stemmer (${erGrunnlov ? "to tredjedeler" : "mer enn halvparten"}).`
      : "Ingen er i salen – Stortinget kan ikke stemme.");

    // Visuelle målere
    const mottPst = (t / N) * 100;
    const mottGrensePst = (minMott / N) * 100;
    $("e-maler-mott-fyll").style.width = mottPst.toFixed(1) + "%";
    $("e-maler-mott-fyll").className = "e-maler-fyll " + (nokMott ? "ok" : "ikke");
    $("e-maler-mott-strek").style.left = mottGrensePst.toFixed(1) + "%";
    $("e-maler-mott-strek").setAttribute("data-label", String(minMott));
    $("e-maler-mott-tekst").className = "e-maler-status " + (nokMott ? "ok" : "ikke");
    settTekst($("e-maler-mott-tekst"), `${t} / ${minMott} kreves`);

    const jaPst = t > 0 ? (ja / t) * 100 : 0;
    const jaGrensePst = erGrunnlov ? 66.7 : 50.0;
    $("e-maler-ja-fyll").style.width = jaPst.toFixed(1) + "%";
    $("e-maler-ja-fyll").className = "e-maler-fyll " + (nokJa ? "ok" : "ikke");
    $("e-maler-ja-strek").style.left = jaGrensePst.toFixed(1) + "%";
    $("e-maler-ja-strek").setAttribute("data-label", erGrunnlov ? "2/3" : "50 %");
    $("e-maler-ja-tekst").className = "e-maler-status " + (nokJa ? "ok" : "ikke");
    settTekst($("e-maler-ja-tekst"), t > 0 ? `${ja} / ${minJa} kreves` : "0 / –");

    // Side-om-side sammenligning
    const samm = $("e-sal-sammenlign");
    samm.innerHTML = "";
    samm.append(
      lag("span", "", `Samme stemmetall som ${erGrunnlov ? "vanlig lov" : "grunnlovsendring"}:`),
      lag("strong", "", erGrunnlov
        ? (vanOk ? "✓ Vedtatt som vanlig lov" : "✗ Faller også som vanlig lov")
        : (grlOk ? "✓ Holder også til Grunnloven" : "✗ Ikke nok til Grunnloven"))
    );

    // Dom
    const boks = $("e-sal-dom");
    const tittel = $("e-sal-dom-tittel");
    const tekst = $("e-sal-dom-tekst");
    const aha = $("e-sal-aha");
    boks.classList.remove("ok", "ikke", "venter");

    if (nokMott && nokJa) {
      boks.classList.add("ok");
      settTekst(tittel, erGrunnlov ? "✓ Vedtatt – tallkravene til Grunnloven er oppfylt" : "✓ Vedtatt – den vanlige loven går gjennom");
      settTekst(tekst, `Oppmøtet (${t} av minst ${minMott}) og flertallet (${ja} ja av minst ${minJa}) er begge i boks.`);
    } else if (!nokMott) {
      boks.classList.add("ikke");
      const m = minMott - t;
      settTekst(tittel, "✗ Stopp – for få i salen til å stemme");
      settTekst(tekst, `Når bare ${t} møter opp, mangler det ${m} ${m === 1 ? "representant" : "representanter"} på oppmøtekravet (${minMott}).`);
    } else {
      boks.classList.add("ikke");
      const m = minJa - ja;
      settTekst(tittel, m === 1 ? "✗ Avvist – én eneste stemme for lite" : `✗ Avvist – ${m} ja-stemmer for lite`);
      settTekst(tekst, `Det er nok representanter i salen (${t}), men ${ja} ja mot ${nei} nei når ikke grensen på ${minJa}.`);
    }

    if (erGrunnlov && nokMott && nokJa && ja < 85) {
      aha.hidden = false;
      settTekst(aha, `Overraskende følge: ${ja} ja-stemmer er færre enn halvparten av alle 169 på Stortinget (85), men holder likevel fordi bare ${t} møtte opp.`);
    } else if (vanOk && !grlOk) {
      aha.hidden = false;
      settTekst(aha, "Her ser du forskjellen: Dette stemmetallet er nok for en vanlig lov, men altfor svakt til å endre Grunnloven.");
    } else if (erGrunnlov && t === 169 && ja === 113) {
      aha.hidden = false;
      settTekst(aha, "Ved full sal kreves 113 ja-stemmer – hele 37 flere enn når bare 113 møter opp.");
    } else {
      aha.hidden = true;
    }

    // Mini-utfordring
    if (erGrunnlov && grlOk && ja < 85) salState.utfordringKlart = true;
    const utf = $("e-sal-utfordring");
    utf.classList.toggle("klart", salState.utfordringKlart);
    utf.innerHTML = "";
    if (salState.utfordringKlart) {
      utf.append(lag("span", "", "✓ Utfordring løst: Du fikk gjennom en grunnlovsendring med færre enn 85 ja-stemmer (laveste mulige er 76 av 113)."));
    } else {
      utf.append(lag("span", "", "Utfordring: Klarer du å få gjennom en grunnlovsendring med færre enn 85 ja-stemmer?"));
    }
  }

  $("modus-grunnlov").addEventListener("click", () => { salState.modus = "grunnlov"; merkUtforsket(1); tegnSal(); });
  $("modus-vanlig").addEventListener("click", () => { salState.modus = "vanlig"; merkUtforsket(1); tegnSal(); });
  document.querySelectorAll("[data-pensel]").forEach(b =>
    b.addEventListener("click", () => { salState.pensel = b.dataset.pensel; tegnSal(); })
  );
  $("e-tilstede").addEventListener("input", e => {
    salState.tilStede = Number(e.target.value);
    if (salState.ja > salState.tilStede) salState.ja = salState.tilStede;
    synkSeterFraTall(); merkUtforsket(1); tegnSal();
  });
  $("e-ja").addEventListener("input", e => {
    salState.ja = Number(e.target.value);
    synkSeterFraTall(); merkUtforsket(1); tegnSal();
  });
  document.querySelectorAll("[data-steg]").forEach(b => {
    b.addEventListener("click", () => {
      const [felt, deltaStr] = b.dataset.steg.split(":");
      const d = Number(deltaStr);
      if (felt === "tilstede") {
        salState.tilStede = Math.max(0, Math.min(N, salState.tilStede + d));
        if (salState.ja > salState.tilStede) salState.ja = salState.tilStede;
      } else {
        salState.ja = Math.max(0, Math.min(salState.tilStede, salState.ja + d));
      }
      synkSeterFraTall(); merkUtforsket(1); tegnSal();
    });
  });

  function settSalEksempel(navn) {
    salState.modus = "grunnlov";
    if (navn === "minst") { salState.tilStede = 113; salState.ja = 76; }
    else if (navn === "nesten") { salState.tilStede = 113; salState.ja = 75; }
    else if (navn === "full") { salState.tilStede = 169; salState.ja = 113; }
    else if (navn === "gap") { salState.tilStede = 100; salState.ja = 60; }
    else if (navn === "for-faa") { salState.tilStede = 112; salState.ja = 112; }
    synkSeterFraTall(); merkUtforsket(1); tegnSal();
  }
  document.querySelectorAll("[data-sal-eks]").forEach(b =>
    b.addEventListener("click", () => settSalEksempel(b.dataset.salEks))
  );
  // Start med 169 møtte og 113 ja så utfordringen (<85 ja) kan løses aktivt av brukeren!
  salState.tilStede = 169; salState.ja = 113;
  synkSeterFraTall();
  tegnSal();

  /* =====================================================================
     STASJON 3: LOVGANGEN (vurderLov fra lovregler.js)
     ===================================================================== */
  const lovSaker = {
    mobil: "Lov om mobilfri skoledag",
    sparkesykkel: "16-årsgrense for elsparkesykkel",
    klima: "Strengere klimalov for industrien"
  };
  const lovState = { sak: "mobil", rett: true, stemme1: true, dager: 3, merknader: false, toValg: false, svar: "ja" };

  function tegnLov() {
    document.querySelectorAll("[data-lov-sak]").forEach(b =>
      b.setAttribute("aria-pressed", String(b.dataset.lovSak === lovState.sak))
    );
    settTekst($("lov-sak-navn"), lovSaker[lovState.sak]);
    $("lov-rett").checked = lovState.rett;
    $("lov-stemme1").checked = lovState.stemme1;
    $("lov-dager").value = lovState.dager;
    $("lov-merknader").checked = lovState.merknader;
    $("lov-to-valg").checked = lovState.toValg;
    document.querySelectorAll("[data-lov-svar]").forEach(b =>
      b.setAttribute("aria-pressed", String(b.dataset.lovSvar === lovState.svar))
    );

    const dagerOk = lovState.dager >= 3;
    const dagerEl = $("lov-dager-tall");
    settTekst(dagerEl, `${lovState.dager} ${lovState.dager === 1 ? "dag" : "dager"}`);
    dagerEl.className = "lov-dager-merke " + (dagerOk ? "ok" : "ikke");
    settTekst($("lov-dager-hjelp"), dagerOk
      ? "Tenkepausen oppfyller minstekravet på 3 dager i Grunnloven § 76."
      : `For kort pause! Grunnloven § 76 krever minst 3 dager (mangler ${3 - lovState.dager}).`);

    const s = {
      forslagsrett: lovState.rett,
      førsteVedtak: lovState.stemme1,
      andre: lovState.merknader ? "merknader" : "bifalt",
      dager: lovState.dager,
      dagerTilTredje: 3,
      tredje: true,
      svar: lovState.svar,
      avsluttet: lovState.svar === "ingen" || lovState.toValg,
      nesteValg: lovState.toValg,
      mellom: lovState.toValg ? 2 : 0,
      uendret: lovState.toValg,
      avvik: false,
      begjæring: lovState.toValg
    };
    const utfall = vurderLov(s);

    const steg = [
      { nr: "Steg 1", navn: "Forslag", detalj: "Regjering eller representant", kl: lovState.rett ? "ok" : "stopp", status: lovState.rett ? "✓ Lovlig foreslått" : "✗ Stanset her" },
      { nr: "Steg 2", navn: "1. avstemning", detalj: "Flertall i Stortinget", kl: !lovState.rett ? "" : lovState.stemme1 ? "ok" : "stopp", status: !lovState.rett ? "Venter" : lovState.stemme1 ? "✓ Vedtatt 1. gang" : "✗ Nedstemt" },
      { nr: "Steg 3", navn: "Tenkepause", detalj: `${lovState.dager} ${lovState.dager === 1 ? "dag" : "dager"} (minst 3)`, kl: (!lovState.rett || !lovState.stemme1) ? "" : dagerOk ? "ok" : "stopp", status: (!lovState.rett || !lovState.stemme1) ? "Venter" : dagerOk ? "✓ 3 dager overholdt" : "✗ For raskt!" },
      { nr: "Steg 4", navn: lovState.merknader ? "2. & 3. avstemning" : "2. avstemning", detalj: lovState.merknader ? "Endret + ny runde etter 3 dager" : "Bekreftes av Stortinget", kl: (!lovState.rett || !lovState.stemme1 || !dagerOk) ? "" : "ok", status: (!lovState.rett || !lovState.stemme1 || !dagerOk) ? "Venter" : (lovState.merknader ? "✓ Vedtatt i 3. runde" : "✓ Endelig vedtatt") },
      { nr: "Steg 5", navn: "Kongen (§§ 77–79)", detalj: "Underskrift eller veto", kl: "", status: "Venter" }
    ];
    if (utfall === "sanksjonert") { steg[4].kl = "ok"; steg[4].status = "✓ Kongen skrev under"; }
    else if (utfall === "lov79") { steg[4].kl = "ok"; steg[4].status = "✓ Lov uten Kongens ja (§ 79)"; }
    else if (utfall === "returnert") { steg[4].kl = "venter"; steg[4].status = "⏳ Sendt tilbake til Stortinget"; }
    else if (utfall === "venter" || utfall === "forkastet") { steg[4].kl = "stopp"; steg[4].status = "✗ Ikke godkjent"; }

    const loype = $("lov-loype");
    loype.innerHTML = "";
    steg.forEach(st => {
      const li = lag("li", "lov-steg" + (st.kl ? " " + st.kl : ""));
      li.append(lag("span", "steg-nr", st.nr), lag("strong", "", st.navn), lag("span", "steg-detalj", st.detalj), lag("span", "steg-status", st.status));
      loype.append(li);
    });

    ["lov-79-1", "lov-79-2", "lov-79-3"].forEach(id => $(id).classList.toggle("aktiv", lovState.toValg));

    const sak = lovSaker[lovState.sak];
    const boks = $("e-lov-dom");
    const tittel = $("e-lov-dom-tittel");
    const tekst = $("e-lov-dom-tekst");
    boks.classList.remove("ok", "ikke", "venter");

    if (utfall === "sanksjonert") {
      boks.classList.add("ok");
      settTekst(tittel, `✓ «${sak}» blir gjeldende norsk lov`);
      settTekst(tekst, `Stortinget fulgte alle stegene${lovState.merknader ? " (inkludert tredje behandling etter merknader)" : ""}, holdt tenkepausen på ${lovState.dager} dager, og Kongen skrev under.`);
    } else if (utfall === "lov79") {
      boks.classList.add("ok");
      settTekst(tittel, `✓ «${sak}» blir lov SELV OM Kongen sier nei (§ 79)`);
      settTekst(tekst, "Når to nye storting etter to påfølgende valg vedtar nøyaktig samme lovtekst, blir den lov uten Kongens underskrift. Kongen kan altså bare utsette lover, aldri blokkere dem permanent.");
    } else if (utfall === "returnert") {
      boks.classList.add("venter");
      settTekst(tittel, "⏳ Kongen sender forslaget tilbake (utsettende veto)");
      settTekst(tekst, "Loven stanses foreløpig. Huk av «Vedtatt likt etter to stortingsvalg (§ 79)» for å se hvordan Stortinget likevel får siste ord.");
    } else if (utfall === "forTidlig") {
      boks.classList.add("ikke");
      settTekst(tittel, "✗ Stopp – for kort tenkepause mellom avstemningene");
      settTekst(tekst, `Det gikk bare ${lovState.dager} ${lovState.dager === 1 ? "dag" : "dager"}. Grunnloven § 76 krever minst 3 dager mellom 1. og 2. avstemning for å hindre forhastede lover.`);
    } else if (utfall === "stanset") {
      boks.classList.add("ikke");
      settTekst(tittel, "✗ Stanset – mangler forslagsrett");
      settTekst(tekst, "Bare regjeringen eller medlemmer av Stortinget kan legge fram lovforslag direkte i salen (§ 76).");
    } else if (utfall === "ikkeAntatt") {
      boks.classList.add("ikke");
      settTekst(tittel, "✗ Nedstemt i 1. avstemning");
      settTekst(tekst, "Flertallet stemte nei første gang, så lovforslaget legges bort.");
    } else {
      boks.classList.add("ikke");
      settTekst(tittel, "✗ Forslaget faller bort ved sesjonsslutt");
      settTekst(tekst, "Når Kongen ikke skriver under før Stortinget avslutter – og vilkårene i § 79 ikke er oppfylt – blir forslaget ikke lov.");
    }
  }

  document.querySelectorAll("[data-lov-sak]").forEach(b =>
    b.addEventListener("click", () => { lovState.sak = b.dataset.lovSak; merkUtforsket(2); tegnLov(); })
  );
  $("lov-rett").addEventListener("change", e => { lovState.rett = e.target.checked; merkUtforsket(2); tegnLov(); });
  $("lov-stemme1").addEventListener("change", e => { lovState.stemme1 = e.target.checked; merkUtforsket(2); tegnLov(); });
  $("lov-dager").addEventListener("input", e => { lovState.dager = Number(e.target.value); merkUtforsket(2); tegnLov(); });
  $("lov-merknader").addEventListener("change", e => { lovState.merknader = e.target.checked; merkUtforsket(2); tegnLov(); });
  $("lov-to-valg").addEventListener("change", e => { lovState.toValg = e.target.checked; merkUtforsket(2); tegnLov(); });
  document.querySelectorAll("[data-lov-svar]").forEach(b =>
    b.addEventListener("click", () => { lovState.svar = b.dataset.lovSvar; merkUtforsket(2); tegnLov(); })
  );

  function settLovEksempel(navn) {
    if (navn === "vanlig") Object.assign(lovState, { rett: true, stemme1: true, dager: 3, merknader: false, toValg: false, svar: "ja" });
    else if (navn === "fort") Object.assign(lovState, { rett: true, stemme1: true, dager: 1, merknader: false, toValg: false, svar: "ja" });
    else if (navn === "nei") Object.assign(lovState, { rett: true, stemme1: true, dager: 3, merknader: false, toValg: false, svar: "nei" });
    else if (navn === "to-valg") Object.assign(lovState, { rett: true, stemme1: true, dager: 3, merknader: false, toValg: true, svar: "nei" });
    merkUtforsket(2);
    tegnLov();
  }
  document.querySelectorAll("[data-lov-eks]").forEach(b =>
    b.addEventListener("click", () => settLovEksempel(b.dataset.lovEks))
  );
  tegnLov();

  /* =====================================================================
     STASJON 4: VALG, 169-SAL, 19 FYLKER & STEMMEJUSTERING (2009–2025)
     ===================================================================== */
  const partiFarger = {
    A: "#d70926", FRP: "#024c93", H: "#0065f1", SV: "#bc2149", SP: "#00843d",
    "RØDT": "#9e1c20", MDG: "#439539", KRF: "#d49b00", V: "#007c6e", PASF: "#8e44ad"
  };
  const palett = ["#2c5282", "#2b6cb0", "#2f855a", "#b7791f", "#9b2c2c", "#553c9a", "#285e61", "#975a16"];
  const kortNavn = {
    "Arbeiderpartiet": "Ap", "Fremskrittspartiet": "FrP", "Høyre": "Høyre",
    "SV - Sosialistisk Venstreparti": "SV", "Sosialistisk Venstreparti": "SV",
    "Senterpartiet": "Sp", "Rødt": "Rødt", "Miljøpartiet De Grønne": "MDG",
    "Kristelig Folkeparti": "KrF", "Venstre": "Venstre", "Pasientfokus": "Pasientfokus"
  };
  // Geografisk rekkefølge nord → sør for 19 valgdistrikter (indekser i VALGDISTRIKTER)
  const FYLKE_REKKEFOLGE = [
    18, 17, 16, 15, // Finnmark, Troms, Nordland, Nord-Trøndelag
    14, 13, 12, 3,  // Sør-Trøndelag, Møre og Romsdal, Sogn og Fjordane, Hedmark
    11, 4, 5, 1,    // Hordaland, Oppland, Buskerud, Akershus
    10, 7, 2, 0,    // Rogaland, Telemark, Oslo, Østfold
    9, 8, 6         // Vest-Agder, Aust-Agder, Vestfold
  ];
  const valgState = { id: "stortingsvalg-2025", sperre: 40, boostParti: 8, boostFaktor: 100, fylke: 2 }; // Oslo = 2, Venstre = 8 i 2025

  // Bygg 169-seters SVG for valgsalen én gang
  const valgSalSeter = (function () {
    const svg = $("e-valg-sal");
    const g = lagSvg("g");
    const arr = SAL_PUNKTER.map(p => {
      const c = lagSvg("circle", { cx: p.x.toFixed(1), cy: p.y.toFixed(1), r: "6.5", fill: "#c5cdd6" });
      g.appendChild(c);
      return c;
    });
    const t1 = lagSvg("text", { id: "e-valg-sal-tall", x: "200", y: "178", "text-anchor": "middle" });
    t1.style.font = "600 26px var(--serif)";
    t1.style.fill = "var(--blekk)";
    const t2 = lagSvg("text", { id: "e-valg-sal-etikett", x: "200", y: "196", "text-anchor": "middle" });
    t2.style.font = "700 10px var(--sans)";
    t2.style.fill = "var(--dempet)";
    t2.style.letterSpacing = ".12em";
    svg.append(g, t1, t2);
    return arr;
  })();

  function finnScenario(id) {
    return LANDSVALG_SCENARIOER.find(s => s.id === id) || LANDSVALG_SCENARIOER[0];
  }
  function fmtPst(andel) { return (andel * 100).toFixed(1).replace(".", ",") + " %"; }

  function fyllBoostListe() {
    const sc = finnScenario(valgState.id);
    const sel = $("e-boost-parti");
    sel.innerHTML = "";
    const maks = Math.min(sc.partier.length, 10);
    for (let i = 0; i < maks; i++) {
      const opt = document.createElement("option");
      opt.value = String(i);
      opt.textContent = kortNavn[sc.partier[i].navn] || sc.partier[i].navn;
      sel.append(opt);
    }
    // Velg Venstre som standard hvis tilgjengelig (spennende rundt 4 %!), ellers MDG eller første parti
    let vIdx = sc.partier.slice(0, maks).findIndex(p => p.kode === "V");
    if (vIdx < 0) vIdx = sc.partier.slice(0, maks).findIndex(p => p.kode === "MDG");
    valgState.boostParti = vIdx >= 0 ? vIdx : 0;
    valgState.boostFaktor = 100;
    sel.value = String(valgState.boostParti);
  }

  function skalerPartier(partier, pIdx, faktor) {
    if (faktor === 100) return partier;
    return partier.map((p, i) => i !== pIdx ? p : {
      ...p,
      stemmer: p.stemmer.map(s => Math.round((s * faktor) / 100))
    });
  }

  function tegnValg() {
    const sc = finnScenario(valgState.id);
    const seter = sc.distriktSeter || VALGDISTRIKTER.map(d => d.seter);
    const partier = skalerPartier(sc.partier, valgState.boostParti, valgState.boostFaktor);
    const res = beregnLandsvalg({ distriktSeter: seter, partier, sperrePromille: valgState.sperre });
    const basis = (valgState.sperre === 40 && valgState.boostFaktor === 100)
      ? res
      : beregnLandsvalg({ distriktSeter: seter, partier: sc.partier, sperrePromille: 40 });

    document.querySelectorAll("#e-valg-aar button").forEach(b =>
      b.setAttribute("aria-pressed", String(b.dataset.valg === valgState.id))
    );
    document.querySelectorAll("[data-sperre]").forEach(b =>
      b.setAttribute("aria-pressed", String(Number(b.dataset.sperre) === valgState.sperre))
    );
    $("e-sperre").value = valgState.sperre;
    settTekst($("e-sperre-tall"), (valgState.sperre / 10).toFixed(1).replace(".", ",") + " %");
    $("e-boost").value = valgState.boostFaktor;
    settTekst($("e-boost-tall"), valgState.boostFaktor + " %");

    const valgtParti = sc.partier[valgState.boostParti] || sc.partier[0];
    const valgtNavn = kortNavn[valgtParti.navn] || valgtParti.navn;
    const nyAndel = res.totaltStemmer > 0 ? res.landsStemmer[valgState.boostParti] / res.totaltStemmer : 0;
    settTekst($("e-boost-hjelp"), valgState.boostFaktor === 100
      ? `${valgtNavn} har ${fmtPst(nyAndel)} med uendrede stemmer. Dra spaken for å teste hva som skjer rundt grensen.`
      : `${valgtNavn} justert til ${valgState.boostFaktor} % → nå ${fmtPst(nyAndel)} (${res.totaltPerParti[valgState.boostParti]} plasser).`);

    // Endringer mot originalt 4 %-oppgjør
    const endringer = [];
    if ((valgState.sperre !== 40 || valgState.boostFaktor !== 100) && res.status === "ok" && basis.status === "ok") {
      sc.partier.forEach((p, i) => {
        const diff = res.totaltPerParti[i] - basis.totaltPerParti[i];
        if (diff !== 0) endringer.push({ navn: kortNavn[p.navn] || p.navn, diff });
      });
    }

    const boks = $("e-valg-dom");
    const tittel = $("e-valg-dom-tittel");
    const tekst = $("e-valg-dom-tekst");
    boks.classList.remove("ok", "ikke", "venter", "krasj-puls");

    if (res.status !== "ok") {
      boks.classList.add("ikke", "krasj-puls");
      settTekst(tittel, "✗ Reglene låser seg – 19 plasser blir stående tomme (Funn #145)");
      settTekst(tekst, `Ingen av de ${sc.partier.length} partiene nådde ${(valgState.sperre / 10).toFixed(1).replace(".", ",")} %. De 150 distriktsplassene fordeles, men Grunnloven § 59 har ingen regel for hvem som skal få de 19 utjevningsplassene. Dra sperregrensen ned til 3,8 % for å løse låsen.`);
    } else if (basis.status !== "ok") {
      boks.classList.add("ok");
      settTekst(tittel, "✓ Låsen løste seg – alle 169 plassene er fordelt");
      settTekst(tekst, `Med ${(valgState.sperre / 10).toFixed(1).replace(".", ",")} % sperregrense kom nok partier over grensen til å fordele alle 19 utjevningsplassene.`);
    } else if (valgState.sperre === 40 && valgState.boostFaktor === 100) {
      boks.classList.add("ok");
      const underMenInn = sc.partier
        .map((p, i) => ({ navn: kortNavn[p.navn] || p.navn, m: res.totaltPerParti[i], pst: res.landsStemmer[i] / res.totaltStemmer, kval: res.kvalifisert[i] }))
        .filter(x => x.m > 0 && !x.kval);
      settTekst(tittel, `✓ Stortingsvalget ${sc.aar}: Alle 169 plassene er fordelt`);
      if (underMenInn.length > 0) {
        const liste = underMenInn.map(x => `${x.navn} (${fmtPst(x.pst)} → ${x.m} ${x.m === 1 ? "plass" : "plasser"})`).join(", ");
        settTekst(tekst, `Selv under 4 %-grensen vant ${liste} plass direkte i fylkene. Prøv å dra i sperregrensen eller skru opp et parti til høyre.`);
      } else {
        settTekst(tekst, "Alle partiene på Stortinget kom over 4 %. Dra i sperregrensen eller juster et parti for å se mandatene flytte seg.");
      }
    } else {
      boks.classList.add("venter");
      if (endringer.length === 0) {
        settTekst(tittel, "Ingen plasser flyttet seg ennå");
        settTekst(tekst, "Nøyaktig samme mandatfordeling som i det offisielle 4 %-oppgjøret. Dra litt lenger for å krysse en grense.");
      } else {
        const opp = endringer.filter(e => e.diff > 0).map(e => `${e.navn} (+${e.diff})`).join(", ");
        const ned = endringer.filter(e => e.diff < 0).map(e => `${e.navn} (${e.diff})`).join(", ");
        settTekst(tittel, "Plasser flytter seg på Stortinget");
        settTekst(tekst, `Vinnere: ${opp || "ingen"}. Tapere: ${ned || "ingen"} (sammenlignet med det offisielle 4 %-oppgjøret).`);
      }
    }

    // Sorter partier etter plasser
    const viste = sc.partier
      .map((p, i) => ({
        i,
        navn: kortNavn[p.navn] || p.navn,
        fulltNavn: p.navn,
        farge: partiFarger[p.kode] || palett[i % palett.length],
        direkte: res.direktePerParti[i],
        utj: res.utjevningskvoter[i],
        totalt: res.totaltPerParti[i],
        diff: (res.status === "ok" && basis.status === "ok") ? res.totaltPerParti[i] - basis.totaltPerParti[i] : 0,
        andel: res.totaltStemmer > 0 ? res.landsStemmer[i] / res.totaltStemmer : 0,
        kval: res.kvalifisert[i]
      }))
      .sort((a, b) => b.totalt - a.totalt || b.andel - a.andel);

    // Farg de 169 setene i valgsalen
    const seteFarger = [];
    viste.forEach(p => { for (let k = 0; k < p.totalt; k++) seteFarger.push(p.farge); });
    for (let idx = 0; idx < 169; idx++) {
      valgSalSeter[idx].setAttribute("fill", seteFarger[idx] || "#dc4b5d");
      valgSalSeter[idx].setAttribute("fill-opacity", seteFarger[idx] ? "1" : "0.28");
    }
    settTekst($("e-valg-sal-tall"), `${res.totaltMandater} / 169`);
    settTekst($("e-valg-sal-etikett"), res.status === "ok" ? "PLASSER FORDELT" : "19 PLASSER LÅST");

    // 169-stang
    const stang = $("e-valg-stang");
    stang.innerHTML = "";
    viste.filter(p => p.totalt > 0).forEach(p => {
      const bit = lag("div", "valg-stang-bit");
      bit.style.width = ((p.totalt / 169) * 100) + "%";
      bit.style.background = p.farge;
      bit.title = `${p.navn}: ${p.totalt} plasser`;
      if (p.totalt >= 11) bit.textContent = p.navn;
      stang.append(bit);
    });
    if (res.totaltMandater < 169) {
      const tom = lag("div", "valg-stang-bit tom", `${169 - res.totaltMandater} tomme`);
      tom.style.width = (((169 - res.totaltMandater) / 169) * 100) + "%";
      stang.append(tom);
    }
    settTekst($("e-valg-stang-tekst"), res.status === "ok"
      ? `150 direktemandater + 19 utjevningsmandater = 169 representanter.`
      : `150 direktemandater fordelt – 19 utjevningsmandater mangler lovlig mottaker.`);

    // 19 valgdistrikter (interaktivt fylkeskart)
    const kart = $("e-fylke-kart");
    kart.innerHTML = "";
    FYLKE_REKKEFOLGE.forEach(k => {
      const d = VALGDISTRIKTER[k];
      const dSeter = seter[k];
      // Finn største parti i distriktet
      let storst = 0;
      for (let p = 1; p < partier.length; p++) {
        if (partier[p].stemmer[k] > partier[storst].stemmer[k]) storst = p;
      }
      const farge = partiFarger[sc.partier[storst].kode] || palett[storst % palett.length];
      const knapp = lag("button", "fylke-knapp");
      knapp.type = "button";
      knapp.style.setProperty("--vinner-farge", farge);
      knapp.setAttribute("aria-pressed", String(k === valgState.fylke));
      knapp.dataset.fylke = String(k);
      knapp.append(lag("span", "", d.navn), lag("span", "f-seter", `${dSeter} plasser`));
      knapp.addEventListener("click", () => { valgState.fylke = k; merkUtforsket(3); tegnValg(); });
      kart.append(knapp);
    });

    // Detaljboks for valgt fylke
    const fk = valgState.fylke;
    const fd = VALGDISTRIKTER[fk];
    const utjInfo = res.utjevningPerDistrikt[fk];
    const fDet = $("e-fylke-detalj");
    fDet.innerHTML = "";
    fDet.append(lag("strong", "", `${fd.navn} (${seter[fk]} mandater: ${seter[fk] - 1} direkte + 1 utjevning)`));
    const chips = lag("div", "fylke-chips");
    sc.partier.forEach((p, i) => {
      const m = res.direkteMatrise[fk][i];
      if (m > 0) {
        const chip = lag("span", "fylke-chip");
        const prikk = lag("span", "fylke-prikk");
        prikk.style.background = partiFarger[p.kode] || palett[i % palett.length];
        chip.append(prikk, document.createTextNode(`${kortNavn[p.navn] || p.navn}: ${m}`));
        chips.append(chip);
      }
    });
    if (utjInfo) {
      const up = sc.partier[utjInfo.parti];
      const chip = lag("span", "fylke-chip");
      const prikk = lag("span", "fylke-prikk");
      prikk.style.background = partiFarger[up.kode] || palett[utjInfo.parti % palett.length];
      chip.append(prikk, document.createTextNode(`Utjevning: ${kortNavn[up.navn] || up.navn}`));
      chips.append(chip);
    } else {
      chips.append(lag("span", "fylke-chip", "Utjevning: Ufordelt (låst!)"));
    }
    fDet.append(chips);

    // Partikort
    const grid = $("e-valg-kort");
    grid.innerHTML = "";
    const kortListe = sc.id === "motstrid-26"
      ? viste.slice(0, 8)
      : viste.filter(p => p.totalt > 0 || p.andel >= 0.015).slice(0, 12);

    kortListe.forEach(p => {
      const kort = lag("article", "valg-kort" + (p.diff !== 0 ? " endret" : ""));
      kort.style.setProperty("--parti-farge", p.farge);
      kort.append(
        lag("div", "valg-kort-navn", p.navn),
        lag("div", "valg-kort-mandat", `${p.totalt} ${p.totalt === 1 ? "plass" : "plasser"}`),
        lag("div", "valg-kort-detalj", `${fmtPst(p.andel)} · ${p.direkte} direkte${p.utj ? ` + ${p.utj} utj.` : ""}`)
      );
      if (p.diff > 0) kort.append(lag("span", "valg-merkelapp pluss", `+${p.diff} mot 4 %-oppgjøret`));
      else if (p.diff < 0) kort.append(lag("span", "valg-merkelapp minus", `${p.diff} mot 4 %-oppgjøret`));
      else if (p.kval) kort.append(lag("span", "valg-merkelapp over", "Over sperregrensen"));
      else if (p.totalt > 0) kort.append(lag("span", "valg-merkelapp under", "Under grensen – vant i fylke"));
      else kort.append(lag("span", "valg-merkelapp under", "Under grensen"));
      grid.append(kort);
    });
    if (sc.id === "motstrid-26") {
      const ekstra = lag("article", "valg-kort");
      ekstra.style.setProperty("--parti-farge", "#a81e32");
      ekstra.append(
        lag("div", "valg-kort-navn", "+ 18 andre småpartier"),
        lag("div", "valg-kort-mandat", "~3,8 % hver"),
        lag("div", "valg-kort-detalj", "Samtlige 26 partier ligger under 4 %.")
      );
      grid.append(ekstra);
    }
  }

  document.querySelectorAll("#e-valg-aar button").forEach(b =>
    b.addEventListener("click", () => {
      valgState.id = b.dataset.valg;
      valgState.sperre = 40;
      fyllBoostListe();
      merkUtforsket(3);
      tegnValg();
    })
  );
  $("e-sperre").addEventListener("input", e => { valgState.sperre = Number(e.target.value); merkUtforsket(3); tegnValg(); });
  document.querySelectorAll("[data-sperre]").forEach(b =>
    b.addEventListener("click", () => { valgState.sperre = Number(b.dataset.sperre); merkUtforsket(3); tegnValg(); })
  );
  $("e-boost-parti").addEventListener("change", e => { valgState.boostParti = Number(e.target.value); valgState.boostFaktor = 100; merkUtforsket(3); tegnValg(); });
  $("e-boost").addEventListener("input", e => { valgState.boostFaktor = Number(e.target.value); merkUtforsket(3); tegnValg(); });
  $("e-boost-reset").addEventListener("click", () => { valgState.boostFaktor = 100; tegnValg(); });
  fyllBoostListe();
  tegnValg();

  /* =====================================================================
     STASJON 5A: ARVEFØLGE, § 36 OG VIKARSTAFETT (arvregler.js)
     ===================================================================== */
  const arvState = { sAar: 1989, bAar: 1990, giftUten: false, epoke: "1989" };
  const arvEpoke = { "1969": [1969, 1970], "1988": [1988, 1989], "1989": [1989, 1990], "2004": [2004, 2005] };

  function tegnArv() {
    document.querySelectorAll("[data-arv-eks]").forEach(b =>
      b.setAttribute("aria-pressed", String(b.dataset.arvEks === arvState.epoke))
    );
    const rekkefolge = søsken(arvState.sAar, false, arvState.bAar, true);
    const tapt = taper(arvState.giftUten, false, true, 76, 114);
    const rad = $("e-sosken-rad");
    rad.innerHTML = "";

    const barn = [
      { idx: 0, rolle: "Storesøster", aar: arvState.sAar, endre: d => { arvState.sAar = Math.max(1960, Math.min(2015, arvState.sAar + d)); arvState.epoke = ""; merkUtforsket(4); tegnArv(); } },
      { idx: 1, rolle: "Lillebror", aar: arvState.bAar, endre: d => { arvState.bAar = Math.max(1960, Math.min(2015, arvState.bAar + d)); arvState.epoke = ""; merkUtforsket(4); tegnArv(); } }
    ];
    barn.forEach(p => {
      const plass = rekkefolge.indexOf(p.idx);
      const mistet = plass === 0 && tapt;
      const kl = (plass === 0 && !mistet) ? "sosken-kort forst" : (plass === -1 || mistet) ? "sosken-kort ute" : "sosken-kort";
      const kort = lag("div", kl);
      const linje = lag("div", "sosken-aar-linje");
      const minus = lag("button", "", "−"); minus.type = "button"; minus.style.minHeight = "28px"; minus.style.padding = "2px 8px";
      minus.setAttribute("aria-label", `Ett år tidligere for ${p.rolle}`);
      minus.addEventListener("click", () => p.endre(-1));
      const pluss = lag("button", "", "+"); pluss.type = "button"; pluss.style.minHeight = "28px"; pluss.style.padding = "2px 8px";
      pluss.setAttribute("aria-label", `Ett år senere for ${p.rolle}`);
      pluss.addEventListener("click", () => p.endre(1));
      linje.append(minus, lag("span", "sosken-navn", String(p.aar)), pluss);

      const tekst = mistet
        ? "✗ Mister arveretten (§ 36)"
        : plass === 0 ? "Nr. 1 – nærmeste tronarving"
          : plass === 1 ? (tapt ? "Overtar som nr. 1" : "Nr. 2 i arverekken")
            : "Ikke arverett under denne regelen";
      kort.append(lag("div", "sosken-rolle", p.rolle), linje, lag("p", "sosken-plass", tekst));
      rad.append(kort);
    });

    let forklaring;
    if (tapt) {
      forklaring = "Etter § 36 taper en arving som gifter seg uten Kongens tillatelse arveretten til tronen for seg selv og sine etterkommere – men søsken beholder sin rett.";
    } else if (arvState.sAar < 1971) {
      forklaring = "Før 1971 hadde bare sønner i mannslinjen arverett. Storesøster faller helt utenfor arverekken.";
    } else if (arvState.bAar < 1990) {
      forklaring = "Mellom 1971 og 1989 fikk kvinner arverett, men yngre brødre gikk fortsatt foran eldre søstre (som for kronprins Haakon og prinsesse Märtha Louise).";
    } else {
      forklaring = "Fra 1990 gjelder full likestilling: Eldste barn arver først uansett kjønn (som for prinsesse Ingrid Alexandra).";
    }
    settTekst($("e-sosken-forklaring"), forklaring);
  }

  document.querySelectorAll("[data-arv-eks]").forEach(b =>
    b.addEventListener("click", () => {
      const [s, br] = arvEpoke[b.dataset.arvEks];
      arvState.sAar = s; arvState.bAar = br; arvState.epoke = b.dataset.arvEks;
      merkUtforsket(4); tegnArv();
    })
  );
  $("arv-gift-uten").addEventListener("change", e => { arvState.giftUten = e.target.checked; merkUtforsket(4); tegnArv(); });
  tegnArv();

  function tegnVikar() {
    const utover = regent({
      syk: $("vikar-syk").checked,
      utenlands: false, iFelt: false,
      nærmestKan: $("vikar-kronprins").checked, alder: 25,
      barnErNeste: true, barnKan: $("vikar-barn").checked, barnAlder: 20
    });
    const rekkefolge = [
      { id: "kongen", navn: "1. Kongen" },
      { id: "nærmeste", navn: "2. Kronprins" },
      { id: "barnet", navn: "3. Neste barn" },
      { id: "statsrådet", navn: "4. Regjeringen" }
    ];
    const aktivIdx = rekkefolge.findIndex(x => x.id === utover);
    const kjede = $("e-vikar-kjede");
    kjede.innerHTML = "";
    rekkefolge.forEach((ledd, i) => {
      const kl = i === aktivIdx ? "vikar-ledd aktiv" : i < aktivIdx ? "vikar-ledd forbi" : "vikar-ledd";
      kjede.append(lag("div", kl, ledd.navn));
    });

    const kart = {
      kongen: ["Utøvende myndighet nå", "Kongen selv leder riket – ingen regent trengs."],
      nærmeste: ["Utøvende myndighet nå (§ 41)", "Nærmeste myndige tronarving overtar som regent."],
      barnet: ["Utøvende myndighet nå (§ 41)", "Neste myndige barn i arverekken overtar som regent."],
      statsrådet: ["Utøvende myndighet nå (§ 41)", "Regjeringen (statsrådet) fører styret sammen inntil noen kan overta."]
    };
    const [etikett, tekst] = kart[utover];
    const svar = $("e-vikar-svar");
    svar.innerHTML = "";
    svar.append(lag("span", "", etikett), lag("strong", "", tekst));
  }
  ["vikar-syk", "vikar-kronprins", "vikar-barn"].forEach(id => $(id).addEventListener("change", () => { merkUtforsket(4); tegnVikar(); }));
  tegnVikar();

  /* =====================================================================
     STASJON 5B: STATSRÅDSBORDET (10 klikkbare stoler) & MISTILLIT (statsregler.js)
     ===================================================================== */
  const bordState = { mott: 6 };
  const BORD_TOTAL = 10;

  // Bygg ovalt statsrådsbord med 10 klikkbare seter
  const bordSeter = (function () {
    const svg = $("e-bord-svg");
    const bord = lagSvg("rect", { x: "78", y: "48", width: "184", height: "68", rx: "34", fill: "var(--e-sand)", stroke: "var(--e-gull)", "stroke-width": "2" });
    const tekst = lagSvg("text", { x: "170", y: "86", "text-anchor": "middle" });
    tekst.style.font = "700 12px var(--sans)";
    tekst.style.fill = "var(--dempet)";
    tekst.style.letterSpacing = ".08em";
    tekst.textContent = "STATSRÅDET";
    svg.append(bord, tekst);

    const pos = [
      [105, 24], [148, 20], [192, 20], [235, 24],
      [288, 82],
      [235, 140], [192, 144], [148, 144], [105, 140],
      [52, 82]
    ];
    return pos.map(([x, y], i) => {
      const c = lagSvg("circle", { cx: x, cy: y, r: "13", class: "bord-sete", stroke: "var(--blekk)", "stroke-width": "1.2" });
      c.addEventListener("click", () => {
        bordState.mott = (i + 1 === bordState.mott) ? i : i + 1;
        merkUtforsket(4);
        tegnMistillit();
      });
      svg.appendChild(c);
      return c;
    });
  })();

  function tegnMistillit() {
    const vedtatt = $("mis-vedtatt").checked;
    const sokt = $("mis-sokt").checked;
    const nodvendig = $("mis-nodvendig").checked;

    const r = vurderRåd({
      medlemmer: BORD_TOTAL, møtt: bordState.mott, lovlig: true,
      mistillit: vedtatt ? "samlet" : "ingen",
      søkt: sokt, fratrådt: false, nødvendig: nodvendig,
      kommando: false, statsminister: true, signert: "statsminister"
    });

    settTekst($("e-bord-tall"), `${bordState.mott} av ${BORD_TOTAL}`);
    bordSeter.forEach((c, i) => {
      c.setAttribute("fill", i < bordState.mott ? (r.beslutningsdyktig ? "var(--ja)" : "var(--nei)") : "var(--borte)");
    });

    const boks = $("e-mistillit-svar");
    boks.innerHTML = "";
    const pille = (etikett, tekst, kl) => {
      const d = lag("div", "e-status-pille " + kl);
      d.append(lag("span", "", etikett), lag("strong", "", tekst));
      return d;
    };

    boks.append(
      pille(
        "Beslutningsdyktig rundt bordet (§ 27)",
        r.beslutningsdyktig
          ? `✓ Ja – ${bordState.mott} av 10 er over halvparten (minst 6 kreves).`
          : `✗ Nei – bare ${bordState.mott} av 10 møter. Det mangler ${r.måKonstituere} for å kunne fatte vedtak.`,
        r.beslutningsdyktig ? "ok" : "ikke"
      ),
      pille(
        "Plikt til å søke avskjed (§ 15)",
        !r.måSøke ? "Ingen plikt – regjeringen har fortsatt tillit på Stortinget."
          : sokt ? "✓ Avskjedssøknad er levert. Kongen MÅ innvilge den."
            : "✗ Regjeringen MÅ be om å få gå av etter mistillitsvedtaket.",
        !r.måSøke || sokt ? "ok" : "ikke"
      ),
      pille(
        "Kan regjeringen fremme nye store saker nå?",
        r.driftTillatt
          ? (r.måSøke ? "✓ Tillatt – fordi saken er helt nødvendig for løpende drift." : "✓ Ja – regjeringen styrer som normalt.")
          : "✗ Nei – etter mistillit får regjeringen bare håndtere helt nødvendig drift.",
        r.driftTillatt ? "ok" : "ikke"
      )
    );
  }
  $("e-bord-minus").addEventListener("click", () => { bordState.mott = Math.max(0, bordState.mott - 1); merkUtforsket(4); tegnMistillit(); });
  $("e-bord-pluss").addEventListener("click", () => { bordState.mott = Math.min(BORD_TOTAL, bordState.mott + 1); merkUtforsket(4); tegnMistillit(); });
  ["mis-vedtatt", "mis-sokt", "mis-nodvendig"].forEach(id => $(id).addEventListener("change", () => { merkUtforsket(4); tegnMistillit(); }));
  tegnMistillit();

  /* =====================================================================
     STASJON 6: DINE RETTIGHETER ("Du er dommeren" – rettsregler.js)
     ===================================================================== */
  const rettDilemmaer = {
    tilbakevirkning: {
      meta: "Sak 1 av 4 · Grunnloven § 97 · Forbud mot tilbakevirkende lover",
      historie: "Stortinget vedtar i dag en ny lov som innfører straff for en handling som var helt lovlig i går. Påtalemyndigheten vil bruke den nye loven på noe som skjedde forrige uke.",
      sporsmal: [
        { felt: "tilbakevirkning", kort: "Tilbakevirkning", tekst: "Brukes loven til å straffe noe som skjedde FØR loven fantes?" }
      ],
      start: { tilbakevirkning: "ja" },
      ok: ["✓ Lovlig etter § 97", "Loven brukes bare framover i tid og bryter ikke forbudet mot tilbakevirkende kraft."],
      mangler: ["✗ Grunnlovsstridig (§ 97)", "Ingen lov må gis tilbakevirkende kraft. Borgerne skal alltid kunne vite hva som er lovlig i det øyeblikket de handler."],
      uavklart: ["⏳ Uavklart – trenger svar", "Svar Ja eller Nei over for å avsi kjennelsen."]
    },
    frihet: {
      meta: "Sak 2 av 4 · Grunnloven § 94 · Vern mot vilkårlig frihetsberøvelse",
      historie: "Politiet vil sperre en person inne. Alle fem vilkårene i § 94 må være oppfylt samtidig – prøv å endre bare ett enkelt svar til «Nei».",
      sporsmal: [
        { felt: "hjemmel", kort: "Lovhjemmel", tekst: "Finnes det en tydelig lov som gir rett til frihetsberøvelse?" },
        { felt: "fremgang", kort: "Riktig prosess", tekst: "Er fremgangsmåten for pågripelse fulgt riktig?" },
        { felt: "nødvendig", kort: "Nødvendig", tekst: "Er frihetsberøvelsen virkelig nødvendig?" },
        { felt: "forholdsmessig", kort: "Forholdsmessig", tekst: "Står inngrepet i rimelig forhold til saken?" },
        { felt: "prøving", kort: "Domstolskontroll", tekst: "Får personen møte raskt for en dommer?" }
      ],
      start: { hjemmel: "ja", fremgang: "ja", nødvendig: "ja", forholdsmessig: "ja", prøving: "ja" },
      ok: ["✓ Alle fem vilkår i § 94 er oppfylt", "Bare når samtlige fem krav står på Ja, godtar Grunnloven frihetsberøvelsen."],
      mangler: ["✗ Ulovlig frihetsberøvelse (§ 94)", "Det holder ikke med 4 av 5: Mangler ett eneste krav, bryter inngrepet Grunnloven § 94."],
      uavklart: ["⏳ Uavklart – mangler fakta", "Så lenge ett eller flere vilkår står på «Vet ikke», kan ikke retten godkjenne inngrepet."]
    },
    lukking: {
      meta: "Sak 3 av 4 · Grunnloven § 95 · Åpne og lukkede rettsmøter",
      historie: "Rettssaker skal som hovedregel være åpne for publikum og presse. I en barnefordelingssak ber partene om lukkede dører. Legg merke til at de to siste grunnene er alternativer: én av dem holder!",
      sporsmal: [
        { felt: "uavhengig", kort: "Uavhengig", tekst: "Er domstolen uavhengig?" },
        { felt: "upartisk", kort: "Upartisk", tekst: "Er dommeren upartisk?" },
        { felt: "rimeligTid", kort: "Rimelig tid", tekst: "Behandles saken innen rimelig tid?" },
        { felt: "rettferdig", kort: "Rettferdig", tekst: "Får begge sider en rettferdig rettergang?" },
        { felt: "privatliv", kort: "Privatliv", tekst: "Krever hensynet til privatlivet (f.eks. barna) lukkede dører?" },
        { felt: "allment", kort: "Samfunnshensyn", tekst: "Eller krever tungtveiende allmenne hensyn lukkede dører?" }
      ],
      start: { uavhengig: "ja", upartisk: "ja", rimeligTid: "ja", rettferdig: "ja", privatliv: "ja", allment: "ukjent" },
      ok: ["✓ Lovlig å lukke dørene (§ 95)", "Grunnkravene til rettferdig rettergang er oppfylt, OG minst én av de to lovlige grunnene til lukking gjelder."],
      mangler: ["✗ Ikke lov å lukke dørene (§ 95)", "Enten svikter et grunnkrav til rettssaken, eller så mangler begge de lovlige grunnene for lukking."],
      uavklart: ["⏳ Uavklart – fyll ut flere svar", "Prøv å sette privatliv til Nei: Da blir utfallet åpent inntil spørsmålet om samfunnshensyn besvares."]
    },
    ytring: {
      meta: "Sak 4 av 4 · Grunnloven § 100 · Ytringsfrihet og forhåndssensur",
      historie: "En avis skal publisere en avslørende artikkel i morgen. Myndighetene vil stanse trykkingen på forhånd. Sett alle fire vilkårene under på «Ja» og se hva § 100 fjerde ledd likevel sier!",
      sporsmal: [
        { felt: "hjemmel", kort: "Lovhjemmel", tekst: "Finnes det en lov som begrenser ytringen?" },
        { felt: "klar", kort: "Klar grense", tekst: "Er grensen klart og tydelig definert?" },
        { felt: "tungtveiende", kort: "Tungtveiende", tekst: "Finnes det tungtveiende grunner?" },
        { felt: "forsvarlig", kort: "Forsvarlig", tekst: "Er inngrepet forsvarlig sett mot ytringsfriheten?" }
      ],
      start: { hjemmel: "ja", klar: "ja", tungtveiende: "ja", forsvarlig: "ja" },
      ok: ["Obs: Selv med 4 av 4 «Ja» er forhåndssensur av aviser FORBUDT (§ 100)!", "Vilkårene over gjelder ansvar i ettertid. Forhåndssensur av en avis er uttrykkelig forbudt i § 100 fjerde ledd – eneste unntak er vern av barn og unge mot skadelig påvirkning."],
      mangler: ["✗ Ulovlig inngrep i ytringsfriheten (§ 100)", "Når grunnkravene ikke engang er oppfylt, kan myndighetene slett ikke gripe inn."],
      uavklart: ["⏳ Uavklart – fyll ut alle svarene", "Svar Ja eller Nei på vilkårene over for å se grensen i § 100."]
    }
  };

  let valgtRett = "tilbakevirkning";
  const rettSvar = {};
  Object.keys(rettDilemmaer).forEach(k => { rettSvar[k] = { ...rettDilemmaer[k].start }; });

  function tegnRett() {
    const d = rettDilemmaer[valgtRett];
    const svar = rettSvar[valgtRett];
    document.querySelectorAll("#e-rett-faner button").forEach(b =>
      b.setAttribute("aria-pressed", String(b.dataset.rett === valgtRett))
    );
    settTekst($("e-rett-meta"), d.meta);
    settTekst($("e-rett-historie"), d.historie);

    const onsket = valgtRett === "tilbakevirkning" ? "nei" : "ja";
    const kravRad = $("e-rett-krav");
    kravRad.innerHTML = "";
    d.sporsmal.forEach(sp => {
      const v = svar[sp.felt];
      const kl = v === onsket ? "ok" : (v === "ja" || v === "nei") ? "ikke" : "uavklart";
      const ikon = kl === "ok" ? "✓ " : kl === "ikke" ? "✗ " : "? ";
      kravRad.append(lag("span", "rett-krav-prikk " + kl, ikon + sp.kort));
    });

    const liste = $("e-rett-liste");
    liste.innerHTML = "";
    d.sporsmal.forEach(sp => {
      const rad = lag("div", "rett-rad");
      rad.append(lag("span", "rett-rad-tekst", sp.tekst));
      const knapper = lag("div", "rett-knapper");
      [["ja", "Ja"], ["nei", "Nei"], ["ukjent", "Vet ikke"]].forEach(([v, etikett]) => {
        const b = lag("button", "", etikett);
        b.type = "button";
        b.setAttribute("aria-pressed", String(svar[sp.felt] === v));
        b.addEventListener("click", () => { svar[sp.felt] = v; merkUtforsket(5); tegnRett(); });
        knapper.append(b);
      });
      rad.append(knapper);
      liste.append(rad);
    });

    const ut = vurderRett(valgtRett, svar);
    const boks = $("e-rett-dom");
    boks.classList.remove("ok", "ikke", "venter");
    if (ut.status === "oppfylt") {
      boks.classList.add(valgtRett === "ytring" ? "venter" : "ok");
      settTekst($("e-rett-dom-tittel"), d.ok[0]);
      settTekst($("e-rett-dom-tekst"), d.ok[1]);
    } else if (ut.status === "mangler") {
      boks.classList.add("ikke");
      settTekst($("e-rett-dom-tittel"), d.mangler[0]);
      settTekst($("e-rett-dom-tekst"), d.mangler[1]);
    } else {
      boks.classList.add("venter");
      settTekst($("e-rett-dom-tittel"), d.uavklart[0]);
      settTekst($("e-rett-dom-tekst"), d.uavklart[1]);
    }
  }

  document.querySelectorAll("#e-rett-faner button").forEach(b =>
    b.addEventListener("click", () => { valgtRett = b.dataset.rett; merkUtforsket(5); tegnRett(); })
  );
  $("e-rett-alle-ja").addEventListener("click", () => {
    rettDilemmaer[valgtRett].sporsmal.forEach(sp => { rettSvar[valgtRett][sp.felt] = "ja"; });
    merkUtforsket(5); tegnRett();
  });
  $("e-rett-nullstill").addEventListener("click", () => {
    rettSvar[valgtRett] = { ...rettDilemmaer[valgtRett].start };
    tegnRett();
  });
  tegnRett();

  /* =====================================================================
     STASJON 7: SEKS GRUNNLOVSUTFORDRINGER (Én og én / Vis alle)
     ===================================================================== */
  const quizSporsmal = [
    {
      tema: "Stortinget · §§ 73 og 121",
      sporsmal: "Kan færre enn halvparten av Stortingets 169 medlemmer endre Grunnloven?",
      alternativer: ["Ja – 76 stemmer kan være nok", "Nei – det kreves alltid minst 85"],
      fasit: 0,
      forklaring: "Ja! Hvis akkurat 113 møter opp i salen (minstekravet i § 73), er to tredjedeler av 113 bare 76 ja-stemmer.",
      testTekst: "Bevis det i Stortingssalen ↑",
      test: () => { settSalEksempel("minst"); hoppTilStasjon(1); }
    },
    {
      tema: "Lovgangen · § 79",
      sporsmal: "Kan Kongen stoppe en ny lov for alltid hvis han nekter å skrive under?",
      alternativer: ["Ja – Kongen har absolutt veto", "Nei – han kan bare utsette den"],
      fasit: 1,
      forklaring: "Nei! Hvis Stortinget vedtar nøyaktig samme lovtekst etter to påfølgende valg, blir den lov uten Kongens underskrift (§ 79).",
      testTekst: "Bevis det i lovgangen ↑",
      test: () => { settLovEksempel("to-valg"); hoppTilStasjon(2); }
    },
    {
      tema: "Stortingsvalg · § 59",
      sporsmal: "Kan et parti få plass på Stortinget selv med under 4 % på landsbasis?",
      alternativer: ["Ja – gjennom direktemandater i fylkene", "Nei – 4 % stenger dem helt ute"],
      fasit: 0,
      forklaring: "Ja! 4 %-grensen gjelder bare de 19 utjevningsmandatene. I 2025 vant Venstre 3 plasser med 3,7 %, og i 2021 vant Pasientfokus 1 plass i Finnmark.",
      testTekst: "Se Venstre i 2025-valget ↑",
      test: () => { valgState.id = "stortingsvalg-2025"; valgState.sperre = 40; fyllBoostListe(); tegnValg(); hoppTilStasjon(3); }
    },
    {
      tema: "Grunnlovs-motstrid · Funn #145",
      sporsmal: "Hva skjer etter Grunnloven hvis absolutt alle partiene ender under 4 %?",
      alternativer: ["De største partiene får de siste 19 plassene", "Reglene låser seg – ingen kan få dem"],
      fasit: 1,
      forklaring: "Reglene låser seg! Grunnloven krever 169 representanter (§ 57), men lar bare partier over 4 % få de 19 utjevningsmandatene (§ 59).",
      testTekst: "Se låsen med 26 partier ↑",
      test: () => { valgState.id = "motstrid-26"; valgState.sperre = 40; fyllBoostListe(); tegnValg(); hoppTilStasjon(3); }
    },
    {
      tema: "Arvefølgen · § 6",
      sporsmal: "Har døtre og sønner alltid hatt lik rett til å arve den norske tronen?",
      alternativer: ["Ja – helt siden 1814", "Nei – full likestilling kom først i 1990"],
      fasit: 1,
      forklaring: "Nei! Før 1971 arvet bare sønner. Mellom 1971 og 1989 gikk yngre brødre foran eldre søstre. Full likestilling gjelder fra 1990.",
      testTekst: "Test arvefølgen selv ↑",
      test: () => { arvState.sAar = 1969; arvState.bAar = 1970; arvState.epoke = "1969"; tegnArv(); hoppTilStasjon(4); }
    },
    {
      tema: "Rettigheter · § 97",
      sporsmal: "Kan Stortinget vedta en lov i dag som gir deg straff for noe som var lovlig i går?",
      alternativer: ["Nei – det er forbudt i Grunnloven § 97", "Ja – hvis flertallet på Stortinget vil"],
      fasit: 0,
      forklaring: "Nei! Grunnloven § 97 forbyr lover med tilbakevirkende kraft. Du skal alltid vite hva reglene er før du handler.",
      testTekst: "Test sak 1 i rettighetsmodellen ↑",
      test: () => { valgtRett = "tilbakevirkning"; rettSvar.tilbakevirkning.tilbakevirkning = "ja"; tegnRett(); hoppTilStasjon(5); }
    }
  ];

  const quizValg = new Array(quizSporsmal.length).fill(null);
  let quizModus = "ett"; // "ett" | "alle"
  let quizIndeks = 0;

  function tegnQuiz() {
    $("quiz-modus-ett").setAttribute("aria-pressed", String(quizModus === "ett"));
    $("quiz-modus-alle").setAttribute("aria-pressed", String(quizModus === "alle"));

    let besvart = 0, riktige = 0;
    quizValg.forEach((v, i) => {
      if (v !== null) { besvart++; if (v === quizSporsmal[i].fasit) riktige++; }
    });
    settTekst($("e-quiz-poeng"), besvart === 0
      ? `0 av ${quizSporsmal.length} besvart`
      : `${riktige} riktige av ${besvart} besvarte (${quizSporsmal.length} totalt)`);

    // Fremdriftslinje
    const fram = $("e-quiz-framgang");
    fram.innerHTML = "";
    quizSporsmal.forEach((q, i) => {
      const p = lag("button", "quiz-prikk");
      p.type = "button";
      p.setAttribute("aria-label", `Spørsmål ${i + 1}`);
      if (quizValg[i] !== null) p.classList.add(quizValg[i] === q.fasit ? "rett" : "feil");
      else if (quizModus === "ett" && i === quizIndeks) p.classList.add("aktiv");
      p.addEventListener("click", () => { quizIndeks = i; quizModus = "ett"; tegnQuiz(); });
      fram.append(p);
    });

    const grid = $("e-quiz-grid");
    grid.innerHTML = "";
    grid.classList.toggle("enkelt", quizModus === "ett");
    $("e-quiz-nav").hidden = quizModus !== "ett";

    const indekser = quizModus === "ett" ? [quizIndeks] : quizSporsmal.map((_, i) => i);
    indekser.forEach(idx => {
      const q = quizSporsmal[idx];
      const valgt = quizValg[idx];
      const kl = valgt === null ? "quiz-kort" : valgt === q.fasit ? "quiz-kort rett" : "quiz-kort feil";
      const kort = lag("article", kl);
      kort.append(lag("span", "quiz-tema", `Spørsmål ${idx + 1} av ${quizSporsmal.length} · ${q.tema}`), lag("h3", "", q.sporsmal));

      const rad = lag("div", "quiz-valg");
      q.alternativer.forEach((alt, aIdx) => {
        const b = lag("button", "", alt);
        b.type = "button";
        b.setAttribute("aria-pressed", String(valgt === aIdx));
        b.addEventListener("click", () => { quizValg[idx] = aIdx; merkUtforsket(6); tegnQuiz(); });
        rad.append(b);
      });
      kort.append(rad);

      if (valgt !== null) {
        const svar = lag("div", "quiz-svar");
        const dom = valgt === q.fasit ? "✓ Riktig! " : "✗ Ikke helt – ";
        svar.append(lag("p", "", dom + q.forklaring));
        const testKnapp = lag("button", "quiz-test", q.testTekst);
        testKnapp.type = "button";
        testKnapp.addEventListener("click", q.test);
        svar.append(testKnapp);
        kort.append(svar);
      }
      grid.append(kort);
    });

    settTekst($("quiz-teller"), `Spørsmål ${quizIndeks + 1} av ${quizSporsmal.length}`);
    $("quiz-forrige").disabled = quizIndeks === 0;
    $("quiz-neste").disabled = quizIndeks === quizSporsmal.length - 1;
  }

  $("quiz-modus-ett").addEventListener("click", () => { quizModus = "ett"; tegnQuiz(); });
  $("quiz-modus-alle").addEventListener("click", () => { quizModus = "alle"; tegnQuiz(); });
  $("quiz-forrige").addEventListener("click", () => { quizIndeks = Math.max(0, quizIndeks - 1); tegnQuiz(); });
  $("quiz-neste").addEventListener("click", () => { quizIndeks = Math.min(quizSporsmal.length - 1, quizIndeks + 1); tegnQuiz(); });
  $("e-quiz-nullstill").addEventListener("click", () => { quizValg.fill(null); quizIndeks = 0; tegnQuiz(); });
  tegnQuiz();
})();
