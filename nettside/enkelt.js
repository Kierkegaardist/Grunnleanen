/* Grunnleanen – interaktiv klasseroms- og nybegynnerside (enkelt.html).
   Bruker nøyaktig de samme kontrollerte regelfilene som resten av nettstedet:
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

  /* =====================================================================
     STORSKJERM-MODUS (KLASSEROM)
     ===================================================================== */
  const storKnapp = $("storskjerm-knapp");
  if (storKnapp) {
    storKnapp.addEventListener("click", () => {
      const på = document.body.classList.toggle("storskjerm");
      storKnapp.setAttribute("aria-pressed", String(på));
      storKnapp.textContent = på ? "Storskjerm: På" : "Storskjerm: Av";
    });
  }

  /* =====================================================================
     STASJON 1: MAKTFORTELINGEN
     ===================================================================== */
  const maktData = {
    folket: {
      tittel: "Folket bestemmer retningen i Norge",
      tekst: "Hvert fjerde år er det stortingsvalg. Alle norske statsborgere som fyller 18 år i valgåret kan stemme. På den måten bestemmer velgerne hvilke 169 personer som skal sitte på Stortinget og lage lovene våre.",
      eksempel: "Prøv selv: Se hvordan stemmene i ekte stortingsvalg (2009–2025) blir til 169 plasser på Stortinget.",
      hopp: "#valg-stasjon",
      hoppTekst: "Gå til valg og 4 %-grensen ↓"
    },
    stortinget: {
      tittel: "Stortinget lager lovene og passer på pengene",
      tekst: "Stortinget er den lovgivende makten. De 169 representantene vedtar nye lover, bestemmer hva pengene i statsbudsjettet skal brukes på, og kontrollerer at regjeringen gjør jobben sin.",
      eksempel: "Visste du at en vanlig lov bare trenger vanlig flertall, mens Grunnloven krever at minst to tredjedeler møter opp og stemmer ja?",
      hopp: "#sal-stasjon",
      hoppTekst: "Prøv å stemme i Stortingssalen ↓"
    },
    regjeringen: {
      tittel: "Regjeringen og Kongen styrer landet til daglig",
      tekst: "Regjeringen er den utøvende makten. Statsministeren og statsrådene foreslår nye lover og statsbudsjett, og sørger for at skoler, sykehus, politi og veier faktisk følger det Stortinget har bestemt. Kongen er statsoverhode og møter regjeringen i statsråd hver fredag.",
      eksempel: "I dag er det regjeringen som tar de politiske avgjørelsene, men hvis Stortinget ikke stoler på regjeringen, må den gå av.",
      hopp: "#konge-regjering",
      hoppTekst: "Prøv mistillit og arverett ↓"
    },
    domstolene: {
      tittel: "Domstolene er uavhengige dommere",
      tekst: "Domstolene er den dømmende makten. Verken Stortinget eller regjeringen får lov til å blande seg inn i hva en dommer skal dømme i en rettssak. Høyesterett er den øverste domstolen i Norge.",
      eksempel: "Domstolene passer også på at dine menneskerettigheter i Grunnloven blir respektert.",
      hopp: "#rett-stasjon",
      hoppTekst: "Test 4 rettighets-dilemmaer ↓"
    },
    kaste: {
      tittel: "Ja! Stortinget kan kaste regjeringen med mistillit",
      tekst: "Hvis over halvparten av de som stemmer på Stortinget sier «vi har ikke tillit til regjeringen», plikter regjeringen å be om å få gå av (Grunnloven § 15). Frem til en ny regjering er på plass, får den gamle bare ta seg av det aller mest nødvendige.",
      eksempel: "Dette kalles parlamentarisme – regjeringen kan aldri styre mot flertallet på Stortinget.",
      hopp: "#konge-regjering",
      hoppTekst: "Test mistillit selv ↓"
    },
    veto: {
      tittel: "Kongen kan bare utsette en lov – ikke stoppe den for alltid",
      tekst: "Etter Grunnloven kan Kongen sende et lovforslag tilbake til Stortinget. Men hvis Stortinget vedtar nøyaktig samme lov på nytt etter to stortingsvalg, blir den lov uansett hva Kongen sier (§ 79).",
      eksempel: "I praksis har ikke Kongen sagt nei til en lov siden 1905, men sikkerhetsventilen står fortsatt i Grunnloven.",
      hopp: "#lov-stasjon",
      hoppTekst: "Prøv å lage en lov ↓"
    },
    grunnlov: {
      tittel: "Grunnloven står over alle andre lover",
      tekst: "Hvis Stortinget lager en vanlig lov som bryter med Grunnloven – for eksempel en lov som straffer noen for noe som var lovlig i går – har domstolene plikt til å sette den vanlige loven til side når saken kommer for retten (§ 89).",
      eksempel: "Tenk på Grunnloven som «spillereglene for selve spillet»: Ingen vanlig lov kan bryte dem.",
      hopp: "#rett-stasjon",
      hoppTekst: "Prøv dilemmaet om straff i ettertid ↓"
    },
    endre: {
      tittel: "Derfor er Grunnloven laget for å tåle tidens tann",
      tekst: "For å endre Grunnloven holder det ikke å ha flertall én tirsdag. Forslaget må legges fram før et valg, velgerne må få si sin mening i stortingsvalget, og først det NESTE Stortinget kan vedta endringen – med to tredjedels oppmøte og to tredjedels flertall (§ 121).",
      eksempel: "Likevel finnes det et overraskende talltriks: Hvis bare 113 møter opp, holder 76 ja-stemmer!",
      hopp: "#sal-stasjon",
      hoppTekst: "Se 76-stemmers-trikset i salen ↓"
    }
  };

  const maktKnapper = Array.from(document.querySelectorAll("[data-makt]"));
  const maktBoks = $("makt-forklaring");

  function visMakt(id) {
    const info = maktData[id] || maktData.folket;
    maktKnapper.forEach(k => k.setAttribute("aria-pressed", String(k.dataset.makt === id)));
    maktBoks.innerHTML = "";
    maktBoks.append(
      lag("h3", "", info.tittel),
      lag("p", "", info.tekst),
      lag("p", "", info.eksempel)
    );
    const a = lag("a", "e-hopp", info.hoppTekst);
    a.href = info.hopp;
    maktBoks.append(a);
  }
  maktKnapper.forEach(k => k.addEventListener("click", () => visMakt(k.dataset.makt)));
  visMakt("folket");

  /* =====================================================================
     STASJON 2: STORTINGSSALEN (beregn fra beregning.js + § 73 ordinært)
     ===================================================================== */
  const N = ANTALL_REPRESENTANTER; // 169
  const salState = { modus: "grunnlov", tilStede: 113, ja: 76 };

  const salSeter = (function lagSalSeter() {
    const beholder = $("e-sal-seter");
    const rader = 7, cx = 200, cy = 200, indre = 79, ytre = 188, r = 6.85;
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
    return punkter.map(p => {
      const c = document.createElementNS(SVG_NS, "circle");
      c.setAttribute("cx", p.x.toFixed(1));
      c.setAttribute("cy", p.y.toFixed(1));
      c.setAttribute("r", r);
      beholder.appendChild(c);
      return c;
    });
  })();

  function tegnSal() {
    const t = salState.tilStede;
    const ja = Math.min(salState.ja, t);
    salState.ja = ja;
    const nei = t - ja;
    const borte = N - t;
    const erGrunnlov = salState.modus === "grunnlov";

    $("modus-grunnlov").setAttribute("aria-pressed", String(erGrunnlov));
    $("modus-vanlig").setAttribute("aria-pressed", String(!erGrunnlov));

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

    for (let i = 0; i < salSeter.length; i++) {
      salSeter[i].setAttribute("fill", i < ja ? "var(--ja)" : i < t ? "var(--nei)" : "var(--borte)");
    }

    let nokMott, nokJa, minMott, minJa;
    if (erGrunnlov) {
      const res = beregn(t, ja);
      nokMott = res["vedtaksført"];
      nokJa = res.flertall;
      minMott = 113;
      minJa = Math.ceil((2 * t) / 3);
      settTekst($("e-tilstede-hjelp"), "For Grunnloven må minst 113 av 169 være i salen (to tredjedeler).");
      settTekst($("e-ja-hjelp"), t > 0
        ? `Med ${t} i salen trengs minst ${minJa} ja-stemmer (to tredjedeler av de som møter).`
        : "Ingen er i salen – ingen kan stemme.");
    } else {
      minMott = 85; // Grunnloven § 73: minst halvparten av 169 (2 * t >= 169)
      nokMott = 2 * t >= N;
      minJa = Math.floor(t / 2) + 1;
      nokJa = t > 0 && 2 * ja > t;
      settTekst($("e-tilstede-hjelp"), "For en vanlig lov må minst 85 av 169 være i salen (halvparten).");
      settTekst($("e-ja-hjelp"), t > 0
        ? `Med ${t} i salen trengs minst ${minJa} ja-stemmer (mer enn halvparten av de som møter).`
        : "Ingen er i salen – ingen kan stemme.");
    }

    const boks = $("e-sal-dom");
    const tittel = $("e-sal-dom-tittel");
    const tekst = $("e-sal-dom-tekst");
    const aha = $("e-sal-aha");

    boks.classList.remove("ok", "ikke", "venter");
    if (nokMott && nokJa) {
      boks.classList.add("ok");
      settTekst(tittel, erGrunnlov ? "✓ Ja – Grunnloven kan endres!" : "✓ Ja – den vanlige loven blir vedtatt!");
      settTekst(tekst, `Både oppmøtet (${t} av minst ${minMott}) og flertallet (${ja} ja av minst ${minJa}) er oppfylt.`);
    } else if (!nokMott) {
      boks.classList.add("ikke");
      const mangler = minMott - t;
      settTekst(tittel, `✗ Stopp – for få i salen!`);
      settTekst(tekst, `Stortinget har ikke lov til å stemme når bare ${t} møter opp. Det mangler ${mangler} ${mangler === 1 ? "representant" : "representanter"} for å nå ${minMott}.`);
    } else {
      boks.classList.add("ikke");
      const mangler = minJa - ja;
      settTekst(tittel, mangler === 1 ? "✗ Nei – én eneste stemme for lite!" : `✗ Nei – ${mangler} ja-stemmer for lite!`);
      settTekst(tekst, `Det er nok folk i salen (${t}), men med ${ja} ja og ${nei} nei mangler det ${mangler} ${mangler === 1 ? "stemme" : "stemmer"} for å nå ${minJa}.`);
    }

    if (erGrunnlov && nokMott && nokJa && ja < 85) {
      aha.hidden = false;
      settTekst(aha, `Visste du dette? ${ja} ja-stemmer er faktisk færre enn halvparten av alle 169 på Stortinget (85)! Likevel er det nok fordi bare ${t} møtte opp i salen.`);
    } else if (!erGrunnlov && nokMott && nokJa) {
      aha.hidden = false;
      const grunnlovJa = Math.ceil((2 * t) / 3);
      settTekst(aha, `Sammenlign med Grunnloven: Hvis dette hadde vært en grunnlovsendring, måtte minst 113 vært i salen og minst ${Math.max(76, grunnlovJa)} stemt ja.`);
    } else if (erGrunnlov && t === 169 && ja === 113) {
      aha.hidden = false;
      settTekst(aha, "Når alle 169 er på plass i salen, kreves 113 ja-stemmer – hele 37 flere enn når bare 113 møter opp!");
    } else {
      aha.hidden = true;
    }
  }

  $("modus-grunnlov").addEventListener("click", () => { salState.modus = "grunnlov"; tegnSal(); });
  $("modus-vanlig").addEventListener("click", () => { salState.modus = "vanlig"; tegnSal(); });
  $("e-tilstede").addEventListener("input", e => {
    salState.tilStede = Number(e.target.value);
    if (salState.ja > salState.tilStede) salState.ja = salState.tilStede;
    tegnSal();
  });
  $("e-ja").addEventListener("input", e => {
    salState.ja = Number(e.target.value);
    tegnSal();
  });

  function settSalEksempel(navn) {
    salState.modus = "grunnlov";
    if (navn === "minst") { salState.tilStede = 113; salState.ja = 76; }
    else if (navn === "nesten") { salState.tilStede = 113; salState.ja = 75; }
    else if (navn === "full") { salState.tilStede = 169; salState.ja = 113; }
    else if (navn === "for-faa") { salState.tilStede = 112; salState.ja = 112; }
    tegnSal();
  }
  document.querySelectorAll("[data-sal-eks]").forEach(b =>
    b.addEventListener("click", () => settSalEksempel(b.dataset.salEks))
  );
  tegnSal();

  /* =====================================================================
     STASJON 3: LAG EN LOV (vurderLov fra lovregler.js)
     ===================================================================== */
  const lovState = { rett: true, stemme1: true, treDager: true, toValg: false, svar: "ja" };

  function tegnLov() {
    $("lov-rett").checked = lovState.rett;
    $("lov-stemme1").checked = lovState.stemme1;
    $("lov-tre-dager").checked = lovState.treDager;
    $("lov-to-valg").checked = lovState.toValg;
    document.querySelectorAll("[data-lov-svar]").forEach(b =>
      b.setAttribute("aria-pressed", String(b.dataset.lovSvar === lovState.svar))
    );

    const s = {
      forslagsrett: lovState.rett,
      førsteVedtak: lovState.stemme1,
      andre: "bifalt",
      dager: lovState.treDager ? 3 : 1,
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
      { nr: "Steg 1", navn: "Forslag", kl: lovState.rett ? "ok" : "stopp", status: lovState.rett ? "✓ Lovlig foreslått" : "✗ Stanset her" },
      { nr: "Steg 2", navn: "1. avstemning", kl: !lovState.rett ? "" : lovState.stemme1 ? "ok" : "stopp", status: !lovState.rett ? "Venter" : lovState.stemme1 ? "✓ Flertall" : "✗ Nedstemt" },
      { nr: "Steg 3", navn: "Vent 3 dager", kl: (!lovState.rett || !lovState.stemme1) ? "" : lovState.treDager ? "ok" : "stopp", status: (!lovState.rett || !lovState.stemme1) ? "Venter" : lovState.treDager ? "✓ 3 dager gått" : "✗ For raskt!" },
      { nr: "Steg 4", navn: "2. avstemning", kl: (!lovState.rett || !lovState.stemme1 || !lovState.treDager) ? "" : "ok", status: (!lovState.rett || !lovState.stemme1 || !lovState.treDager) ? "Venter" : "✓ Vedtatt på nytt" },
      { nr: "Steg 5", navn: "Til Kongen", kl: "", status: "Venter" }
    ];
    if (utfall === "sanksjonert") { steg[4].kl = "ok"; steg[4].status = "✓ Kongen skrev under!"; }
    else if (utfall === "lov79") { steg[4].kl = "ok"; steg[4].status = "✓ Lov uten Kongens ja!"; }
    else if (utfall === "returnert") { steg[4].kl = "venter"; steg[4].status = "⏳ Sendt tilbake"; }
    else if (utfall === "venter" || utfall === "forkastet") { steg[4].kl = "stopp"; steg[4].status = "✗ Ikke godkjent"; }

    const loype = $("lov-loype");
    loype.innerHTML = "";
    steg.forEach(st => {
      const li = lag("li", "lov-steg" + (st.kl ? " " + st.kl : ""));
      li.append(lag("span", "steg-nr", st.nr), lag("strong", "", st.navn), lag("span", "steg-status", st.status));
      loype.append(li);
    });

    const boks = $("e-lov-dom");
    const tittel = $("e-lov-dom-tittel");
    const tekst = $("e-lov-dom-tekst");
    boks.classList.remove("ok", "ikke", "venter");

    if (utfall === "sanksjonert") {
      boks.classList.add("ok");
      settTekst(tittel, "✓ Gratulerer – det blir en ny norsk lov!");
      settTekst(tekst, "Stortinget fulgte alle stegene, ventet minst 3 dager mellom avstemningene, og Kongen skrev under.");
    } else if (utfall === "lov79") {
      boks.classList.add("ok");
      settTekst(tittel, "✓ Det blir lov SELV OM Kongen sier nei!");
      settTekst(tekst, "Fordi Stortinget har vedtatt nøyaktig samme lov etter to valg (§ 79), kan ikke Kongen stoppe den lenger. Kongen kan altså bare utsette lover, aldri blokkere dem for alltid.");
    } else if (utfall === "returnert") {
      boks.classList.add("venter");
      settTekst(tittel, "⏳ Kongen sier nei – loven utsettes!");
      settTekst(tekst, "Kongen sender forslaget tilbake til Stortinget. Men prøv å huke av «Vedtatt likt etter to stortingsvalg» for å se hvordan Stortinget likevel får siste ord!");
    } else if (utfall === "forTidlig") {
      boks.classList.add("ikke");
      settTekst(tittel, "✗ Stopp – Stortinget hadde det for travelt!");
      settTekst(tekst, "Grunnloven krever minst 3 dager mellom 1. og 2. avstemning (§ 76). Tenkepausen er der for å hindre forhastede lover.");
    } else if (utfall === "stanset") {
      boks.classList.add("ikke");
      settTekst(tittel, "✗ Forslaget kommer ikke fram til avstemning");
      settTekst(tekst, "Bare regjeringen eller medlemmer av Stortinget kan legge fram lovforslag direkte i salen.");
    } else if (utfall === "ikkeAntatt") {
      boks.classList.add("ikke");
      settTekst(tittel, "✗ Nedstemt i 1. avstemning");
      settTekst(tekst, "Flertallet sa nei allerede første gang, så lovforslaget legges bort.");
    } else {
      boks.classList.add("ikke");
      settTekst(tittel, "✗ Loven faller bort ved stortingets slutt");
      settTekst(tekst, "Når Kongen ikke skriver under før Stortinget er ferdig for året – og vilkårene etter to valg ikke er oppfylt – blir forslaget ikke lov denne gangen.");
    }
  }

  $("lov-rett").addEventListener("change", e => { lovState.rett = e.target.checked; tegnLov(); });
  $("lov-stemme1").addEventListener("change", e => { lovState.stemme1 = e.target.checked; tegnLov(); });
  $("lov-tre-dager").addEventListener("change", e => { lovState.treDager = e.target.checked; tegnLov(); });
  $("lov-to-valg").addEventListener("change", e => { lovState.toValg = e.target.checked; tegnLov(); });
  document.querySelectorAll("[data-lov-svar]").forEach(b =>
    b.addEventListener("click", () => { lovState.svar = b.dataset.lovSvar; tegnLov(); })
  );

  function settLovEksempel(navn) {
    if (navn === "vanlig") Object.assign(lovState, { rett: true, stemme1: true, treDager: true, toValg: false, svar: "ja" });
    else if (navn === "fort") Object.assign(lovState, { rett: true, stemme1: true, treDager: false, toValg: false, svar: "ja" });
    else if (navn === "nei") Object.assign(lovState, { rett: true, stemme1: true, treDager: true, toValg: false, svar: "nei" });
    else if (navn === "to-valg") Object.assign(lovState, { rett: true, stemme1: true, treDager: true, toValg: true, svar: "nei" });
    tegnLov();
  }
  document.querySelectorAll("[data-lov-eks]").forEach(b =>
    b.addEventListener("click", () => settLovEksempel(b.dataset.lovEks))
  );
  tegnLov();

  /* =====================================================================
     STASJON 4: VALG OG SPERREGRENSEN (landsvalgregler.js + landsvalg-data.js)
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
  const valgState = { id: "stortingsvalg-2025", sperre: 40 };

  function finnScenario(id) {
    return LANDSVALG_SCENARIOER.find(s => s.id === id) || LANDSVALG_SCENARIOER[0];
  }
  function fmtPst(andel) {
    return (andel * 100).toFixed(1).replace(".", ",") + " %";
  }

  function tegnValg() {
    const sc = finnScenario(valgState.id);
    const seter = sc.distriktSeter || VALGDISTRIKTER.map(d => d.seter);
    const res = beregnLandsvalg({ distriktSeter: seter, partier: sc.partier, sperrePromille: valgState.sperre });
    const basis = valgState.sperre === 40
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

    const boks = $("e-valg-dom");
    const tittel = $("e-valg-dom-tittel");
    const tekst = $("e-valg-dom-tekst");
    boks.classList.remove("ok", "ikke", "venter");

    const endringer = [];
    if (valgState.sperre !== 40 && res.status === "ok" && basis.status === "ok") {
      sc.partier.forEach((p, i) => {
        const diff = res.totaltPerParti[i] - basis.totaltPerParti[i];
        if (diff !== 0) endringer.push({ navn: kortNavn[p.navn] || p.navn, diff });
      });
    }

    if (res.status !== "ok") {
      boks.classList.add("ikke");
      settTekst(tittel, "✗ Reglene låser seg! 19 plasser blir stående tomme!");
      settTekst(tekst, `Ingen av de ${sc.partier.length} partiene kom over ${(valgState.sperre / 10).toFixed(1).replace(".", ",")} %. De 150 fylkesplassene er fordelt, men Grunnloven sier ikke hvem som kan få de siste 19 plassene! Prøv å dra sperregrensen ned til 3,8 % for å se hva som skjer.`);
    } else if (basis.status !== "ok") {
      boks.classList.add("ok");
      settTekst(tittel, "✓ Låsen løste seg! Alle 169 plassene er fordelt!");
      settTekst(tekst, `Med ${(valgState.sperre / 10).toFixed(1).replace(".", ",")} % sperregrense kom nok partier over grensen til å dele de 19 utjevningsplassene.`);
    } else if (valgState.sperre === 40) {
      boks.classList.add("ok");
      if (sc.offisiell) {
        const underMenInn = sc.partier
          .map((p, i) => ({ navn: kortNavn[p.navn] || p.navn, m: res.totaltPerParti[i], pst: res.landsStemmer[i] / res.totaltStemmer, kval: res.kvalifisert[i] }))
          .filter(x => x.m > 0 && !x.kval);
        settTekst(tittel, `✓ Stortingsvalget ${sc.aar}: Alle 169 plassene er fordelt`);
        if (underMenInn.length > 0) {
          const liste = underMenInn.map(x => `${x.navn} (${fmtPst(x.pst)} → ${x.m} ${x.m === 1 ? "plass" : "plasser"})`).join(", ");
          settTekst(tekst, `Selv under 4 %-grensen kom ${liste} inn på Stortinget fordi de var sterke nok i enkeltfylker! Dra i sperregrensen over for å teste 3 % eller 5 %.`);
        } else {
          settTekst(tekst, "Alle partiene på Stortinget kom over 4 %. Dra i sperregrensen over for å se hvordan resultatet ville blitt annerledes med 3 % eller 5 %!");
        }
      } else {
        settTekst(tittel, "✓ Alle 169 plassene er fordelt!");
        settTekst(tekst, `Med ${(valgState.sperre / 10).toFixed(1).replace(".", ",")} % sperregrense kom nok partier over grensen til å dele de 19 utjevningsplassene.`);
      }
    } else {
      boks.classList.add("venter");
      if (endringer.length === 0) {
        settTekst(tittel, `Ingen endring med ${(valgState.sperre / 10).toFixed(1).replace(".", ",")} %-grense`);
        settTekst(tekst, "Nøyaktig de samme partiene kom over grensen som ved 4 %. Prøv å dra litt lenger!");
      } else {
        const opp = endringer.filter(e => e.diff > 0).map(e => `${e.navn} (+${e.diff})`).join(", ");
        const ned = endringer.filter(e => e.diff < 0).map(e => `${e.navn} (${e.diff})`).join(", ");
        settTekst(tittel, `Med ${(valgState.sperre / 10).toFixed(1).replace(".", ",")} %-grense flytter plasser seg!`);
        settTekst(tekst, `Vinnere: ${opp || "ingen"}. Tapere: ${ned || "ingen"} (sammenlignet med dagens 4 %-regel).`);
      }
    }

    // 169-plassers fargestang
    const stang = $("e-valg-stang");
    stang.innerHTML = "";
    const viste = sc.partier
      .map((p, i) => ({
        i,
        navn: kortNavn[p.navn] || p.navn,
        farge: partiFarger[p.kode] || palett[i % palett.length],
        direkte: res.direktePerParti[i],
        utj: res.utjevningskvoter[i],
        totalt: res.totaltPerParti[i],
        diff: (res.status === "ok" && basis.status === "ok") ? res.totaltPerParti[i] - basis.totaltPerParti[i] : 0,
        andel: res.totaltStemmer > 0 ? res.landsStemmer[i] / res.totaltStemmer : 0,
        kval: res.kvalifisert[i]
      }))
      .sort((a, b) => b.totalt - a.totalt || b.andel - a.andel);

    viste.filter(p => p.totalt > 0).forEach(p => {
      const bit = lag("div", "valg-stang-bit");
      bit.style.width = ((p.totalt / 169) * 100) + "%";
      bit.style.background = p.farge;
      bit.title = `${p.navn}: ${p.totalt} plasser`;
      if (p.totalt >= 8) bit.textContent = p.navn;
      stang.append(bit);
    });
    if (res.totaltMandater < 169) {
      const tom = lag("div", "valg-stang-bit tom", `${169 - res.totaltMandater} tomme!`);
      tom.style.width = (((169 - res.totaltMandater) / 169) * 100) + "%";
      stang.append(tom);
    }
    settTekst($("e-valg-stang-tekst"), res.status === "ok"
      ? `Totalt ${res.totaltMandater} av 169 plasser fordelt (150 direkte i fylkene + 19 utjevningsplasser).`
      : `Bare ${res.totaltMandater} av 169 plasser fordelt – 19 utjevningsplasser sitter fast!`);

    // Partikort (vis alle med mandater eller over 1,5 %, maks 12 kort så klasseromsskjermen forblir ryddig)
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
        lag("div", "valg-kort-detalj", `${fmtPst(p.andel)} av stemmene · ${p.direkte} i fylkene${p.utj ? ` + ${p.utj} utjevning` : ""}`)
      );
      if (p.diff > 0) kort.append(lag("span", "valg-merkelapp pluss", `+${p.diff} mot 4 %-regelen`));
      else if (p.diff < 0) kort.append(lag("span", "valg-merkelapp minus", `${p.diff} mot 4 %-regelen`));
      else if (p.kval) kort.append(lag("span", "valg-merkelapp over", "Over grensen"));
      else if (p.totalt > 0) kort.append(lag("span", "valg-merkelapp under", "Under grensen – vant i fylke"));
      else kort.append(lag("span", "valg-merkelapp under", "Under grensen"));
      grid.append(kort);
    });
    if (sc.id === "motstrid-26") {
      const ekstra = lag("article", "valg-kort");
      ekstra.style.setProperty("--parti-farge", "#ac2035");
      ekstra.append(
        lag("div", "valg-kort-navn", "+ 18 andre småpartier"),
        lag("div", "valg-kort-mandat", "~3,8 % hver"),
        lag("div", "valg-kort-detalj", "Alle 26 partiene er omtrent like store – og under 4 %!")
      );
      grid.append(ekstra);
    }
  }

  document.querySelectorAll("#e-valg-aar button").forEach(b =>
    b.addEventListener("click", () => { valgState.id = b.dataset.valg; valgState.sperre = 40; tegnValg(); })
  );
  $("e-sperre").addEventListener("input", e => { valgState.sperre = Number(e.target.value); tegnValg(); });
  document.querySelectorAll("[data-sperre]").forEach(b =>
    b.addEventListener("click", () => { valgState.sperre = Number(b.dataset.sperre); tegnValg(); })
  );
  tegnValg();

  /* =====================================================================
     STASJON 5A: ARVEFØLGE OG VIKAR FOR KONGEN (søsken & regent fra arvregler.js)
     ===================================================================== */
  const arvEksempler = {
    "1969": { s: 1969, b: 1970, forklaring: "Før 1971 hadde bare gutter arverett til tronen. Storesøster (1969) var ikke med i arverekken i det hele tatt!" },
    "1988": { s: 1988, b: 1989, forklaring: "Mellom 1971 og 1989 fikk jenter arverett, men yngre brødre gikk fortsatt foran eldre søstre. Derfor er kronprins Haakon (1973) foran prinsesse Märtha Louise (1971)." },
    "1989": { s: 1989, b: 1990, forklaring: "Overgangsregelen fra 1990: Fordi lillebror er født i 1990 eller senere, gjelder ny regel – nå går eldste barn først!" },
    "2004": { s: 2004, b: 2005, forklaring: "Full likestilling fra 1990: Eldste barn arver tronen uansett kjønn – slik som prinsesse Ingrid Alexandra (født 2004)." }
  };

  function tegnArv(id) {
    const eks = arvEksempler[id] || arvEksempler["1989"];
    document.querySelectorAll("[data-arv-eks]").forEach(b =>
      b.setAttribute("aria-pressed", String(b.dataset.arvEks === id))
    );
    const rekkefolge = søsken(eks.s, false, eks.b, true);
    const rad = $("e-sosken-rad");
    rad.innerHTML = "";

    const barn = [
      { idx: 0, rolle: "Storesøster", navn: `Født ${eks.s}` },
      { idx: 1, rolle: "Lillebror", navn: `Født ${eks.b}` }
    ];
    barn.forEach(p => {
      const plass = rekkefolge.indexOf(p.idx);
      const kl = plass === 0 ? "sosken-kort forst" : plass === -1 ? "sosken-kort ute" : "sosken-kort";
      const kort = lag("div", kl);
      const tekst = plass === 0 ? "👑 Nr. 1 – blir tronarving!" : plass === 1 ? "Nr. 2 i køen" : "Ikke arverett under denne regelen";
      kort.append(lag("div", "sosken-rolle", p.rolle), lag("div", "sosken-navn", p.navn), lag("p", "sosken-plass", tekst));
      rad.append(kort);
    });
    settTekst($("e-sosken-forklaring"), eks.forklaring);
  }
  document.querySelectorAll("[data-arv-eks]").forEach(b =>
    b.addEventListener("click", () => tegnArv(b.dataset.arvEks))
  );
  tegnArv("1989");

  function tegnVikar() {
    const utover = regent({
      syk: $("vikar-syk").checked,
      utenlands: false,
      iFelt: false,
      nærmestKan: $("vikar-kronprins").checked,
      alder: 25,
      barnErNeste: true,
      barnKan: $("vikar-barn").checked,
      barnAlder: 20
    });
    const svar = $("e-vikar-svar");
    const kart = {
      kongen: ["Hvem leder landet nå?", "Kongen selv – ingen vikar trengs."],
      nærmeste: ["Hvem er vikar (regent)?", "Kronprinsen / kronprinsessen tar over som regent (§ 41)."],
      barnet: ["Hvem er vikar (regent)?", "Neste voksne barn i arverekken tar over som regent."],
      statsrådet: ["Hvem er vikar?", "Regjeringen (statsrådet) styrer sammen inntil noen kan overta."]
    };
    const [etikett, tekst] = kart[utover];
    svar.innerHTML = "";
    svar.append(lag("span", "", etikett), lag("strong", "", tekst));
  }
  ["vikar-syk", "vikar-kronprins", "vikar-barn"].forEach(id => $(id).addEventListener("change", tegnVikar));
  tegnVikar();

  /* =====================================================================
     STASJON 5B: MISTILLIT MOT REGJERINGEN (vurderRåd fra statsregler.js)
     ===================================================================== */
  function tegnMistillit() {
    const vedtatt = $("mis-vedtatt").checked;
    const sokt = $("mis-sokt").checked;
    const nodvendig = $("mis-nodvendig").checked;
    const r = vurderRåd({
      medlemmer: 20, møtt: 15, lovlig: true,
      mistillit: vedtatt ? "samlet" : "ingen",
      søkt: sokt, fratrådt: false, nødvendig: nodvendig,
      kommando: false, statsminister: true, signert: "statsminister"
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
        "Må regjeringen gå av?",
        !r.måSøke ? "Nei – den har fortsatt tillit på Stortinget."
          : sokt ? "✓ Oppsigelse er levert." : "Ja! Regjeringen MÅ be om å få gå av (§ 15).",
        !r.måSøke || sokt ? "ok" : "ikke"
      ),
      pille(
        "Hva må Kongen gjøre?",
        r.måInnvilge ? "Kongen MÅ si ja til at regjeringen får gå av."
          : r.måSøke ? "Venter på at regjeringen leverer søknaden." : "Ingenting – alt går som vanlig.",
        r.måInnvilge ? "ok" : ""
      ),
      pille(
        "Kan regjeringen lage store nye vedtak nå?",
        r.driftTillatt
          ? (r.måSøke ? "Ja – men BARE fordi saken er helt nødvendig!" : "Ja – regjeringen styrer som normalt.")
          : "✗ Nei! En felt regjering får ikke lage nye store planer – bare holde driften i gang.",
        r.driftTillatt ? "ok" : "ikke"
      )
    );
  }
  ["mis-vedtatt", "mis-sokt", "mis-nodvendig"].forEach(id => $(id).addEventListener("change", tegnMistillit));
  tegnMistillit();

  /* =====================================================================
     STASJON 6: RETTIGHETER (vurderRett fra rettsregler.js)
     ===================================================================== */
  const rettDilemmaer = {
    tilbakevirkning: {
      historie: "Tenk deg at Stortinget i dag vedtar en ny lov som gir bot for noe som var helt lovlig i går. Gjelder straffen for det du gjorde i går?",
      sporsmal: [
        { felt: "tilbakevirkning", tekst: "Brukes den nye loven for å straffe noe som skjedde FØR loven fantes?" }
      ],
      start: { tilbakevirkning: "ja" },
      ok: ["✓ Lovlig etter § 97", "Når loven bare gjelder framover i tid, bryter den ikke forbudet mot tilbakevirkende lover."],
      mangler: ["✗ Ikke lov! (Grunnloven § 97)", "Ingen lov må gis tilbakevirkende kraft. Du skal alltid kunne vite hva som er lovlig og ulovlig i det øyeblikket du gjør noe!"],
      uavklart: ["⏳ Vi må vite mer først", "Klikk Ja eller Nei for å se hva Grunnloven § 97 sier."]
    },
    frihet: {
      historie: "Kan politiet eller myndighetene låse noen inne? Grunnloven § 94 setter fem strenge krav – prøv å slå av bare ÉTT av dem!",
      sporsmal: [
        { felt: "hjemmel", tekst: "Står det i en tydelig lov at man kan sperres inne for dette?" },
        { felt: "fremgang", tekst: "Ble reglene for pågripelse fulgt riktig?" },
        { felt: "nødvendig", tekst: "Er det virkelig nødvendig å sperre personen inne?" },
        { felt: "forholdsmessig", tekst: "Står inngrepet i rimelig forhold til saken?" },
        { felt: "prøving", tekst: "Får personen møte for en dommer raskt?" }
      ],
      start: { hjemmel: "ja", fremgang: "ja", nødvendig: "ja", forholdsmessig: "ja", prøving: "ja" },
      ok: ["✓ Alle fem kravene i § 94 er oppfylt", "Bare når ALLE fem kravene er oppfylt, er det lov å ta fra noen friheten."],
      mangler: ["✗ Ikke lov! Minst ett krav mangler (§ 94)", "Det hjelper ikke å ha 4 av 5 riktig: Mangler bare ett eneste krav – for eksempel lovhjemmel eller dommer – er frihetsberøvelsen ulovlig."],
      uavklart: ["⏳ Uavklart – vi mangler svar", "Så lenge ett eller flere spørsmål står på «Vet ikke», kan vi ikke si at inngrepet er lovlig."]
    },
    lukking: {
      historie: "Rettssaker i Norge skal vanligvis være åpne så alle kan se at alt går rettferdig for seg. Når kan en dommer likevel stenge dørene? (Eksempel: en barnefordelingssak.)",
      sporsmal: [
        { felt: "uavhengig", tekst: "Er domstolen uavhengig?" },
        { felt: "upartisk", tekst: "Er dommeren upartisk (ikke i slekt eller venn med noen av partene)?" },
        { felt: "rimeligTid", tekst: "Behandles saken innen rimelig tid?" },
        { felt: "rettferdig", tekst: "Får begge sider en rettferdig rettssak?" },
        { felt: "privatliv", tekst: "Krever hensynet til privatlivet (f.eks. barna) at dørene lukkes?" },
        { felt: "allment", tekst: "Eller krever viktige samfunnshensyn (f.eks. rikets sikkerhet) at dørene lukkes?" }
      ],
      start: { uavhengig: "ja", upartisk: "ja", rimeligTid: "ja", rettferdig: "ja", privatliv: "ja", allment: "ukjent" },
      ok: ["✓ Lovlig å lukke dørene (§ 95)", "Alle de fire grunnkravene til rettssaken er på plass, OG minst én av de to grunnene til lukking (privatliv eller samfunnshensyn) er oppfylt!"],
      mangler: ["✗ Ikke lov å lukke dørene slik (§ 95)", "Enten mangler et grunnkrav til rettferdig rettssak, eller så finnes ingen av de to lovlige grunnene til å stenge dørene."],
      uavklart: ["⏳ Vi må vite mer først", "Prøv å svare Ja eller Nei på de åpne spørsmålene – legg merke til at det holder at ÉN av de to siste grunnene er Ja!"]
    },
    ytring: {
      historie: "En avis vil trykke en kritisk artikkel. Kan myndighetene stoppe avisen FØR den kommer ut? Prøv å svare Ja på alt under og se hva som skjer!",
      sporsmal: [
        { felt: "hjemmel", tekst: "Finnes det en lov som begrenser ytringen?" },
        { felt: "klar", tekst: "Er grensen klart og tydelig definert?" },
        { felt: "tungtveiende", tekst: "Finnes det tungtveiende grunner?" },
        { felt: "forsvarlig", tekst: "Er inngrepet forsvarlig sett mot ytringsfriheten?" }
      ],
      start: { hjemmel: "ja", klar: "ja", tungtveiende: "ja", forsvarlig: "ja" },
      ok: ["Obs! Selv med 4 av 4 «Ja» er forhåndssensur av aviser FORBUDT (§ 100)!", "Disse fire kravene gjelder etterpå – men Grunnloven § 100 fjerde ledd forbyr forhåndssensur av aviser. Det eneste unntaket er å beskytte barn og unge mot skadelig påvirkning!"],
      mangler: ["✗ Ikke lov – ytringsfriheten stopper inngrepet (§ 100)", "Når selv ikke grunnkravene for begrensning er oppfylt, kan myndighetene slett ikke gripe inn."],
      uavklart: ["⏳ Uavklart – fyll ut alle svarene", "Svar Ja eller Nei på spørsmålene over – og se hva som skjer når alle fire er Ja!"]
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
    settTekst($("e-rett-historie"), d.historie);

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
        b.addEventListener("click", () => { svar[sp.felt] = v; tegnRett(); });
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
    b.addEventListener("click", () => { valgtRett = b.dataset.rett; tegnRett(); })
  );
  tegnRett();

  /* =====================================================================
     STASJON 7: KLASSEQUIZ
     ===================================================================== */
  const quizSporsmal = [
    {
      tema: "Stortinget · §§ 73 og 121",
      sporsmal: "Kan færre enn halvparten av Stortingets 169 medlemmer endre Grunnloven?",
      alternativer: ["Ja, 76 stemmer kan være nok!", "Nei, det må alltid være over 85"],
      fasit: 0,
      forklaring: "Ja! Hvis akkurat 113 møter opp i salen (minstekravet), holder to tredjedeler av 113 – altså 76 ja-stemmer.",
      testTekst: "Prøv 76 av 113 i salen ↑",
      test: () => { settSalEksempel("minst"); $("sal-stasjon").scrollIntoView({ behavior: "smooth" }); }
    },
    {
      tema: "Lovgang · § 79",
      sporsmal: "Kan Kongen stoppe en ny lov for alltid hvis han sier nei?",
      alternativer: ["Ja, Kongen har alltid siste ord", "Nei, han kan bare utsette den"],
      fasit: 1,
      forklaring: "Nei! Hvis Stortinget vedtar nøyaktig samme lov på nytt etter to stortingsvalg, blir den lov uansett.",
      testTekst: "Prøv i lov-løypen ↑",
      test: () => { settLovEksempel("to-valg"); $("lov-stasjon").scrollIntoView({ behavior: "smooth" }); }
    },
    {
      tema: "Stortingsvalg · § 59",
      sporsmal: "Kan et parti få plass på Stortinget selv om de får under 4 % i landet?",
      alternativer: ["Ja, hvis de er sterke i ett fylke", "Nei, 4 % stenger dem helt ute"],
      fasit: 0,
      forklaring: "Ja! 4 %-grensen gjelder bare de 19 utjevningsplassene. I 2025 fikk Venstre 3,7 % og vant 3 plasser i fylkene!",
      testTekst: "Se Venstre i 2025-valget ↑",
      test: () => { valgState.id = "stortingsvalg-2025"; valgState.sperre = 40; tegnValg(); $("valg-stasjon").scrollIntoView({ behavior: "smooth" }); }
    },
    {
      tema: "Grunnlovs-krøll · Funn #145",
      sporsmal: "Hva skjer etter Grunnloven hvis absolutt alle partiene får under 4 %?",
      alternativer: ["De største får de siste 19 plassene", "Reglene låser seg – ingen kan få dem!"],
      fasit: 1,
      forklaring: "Reglene låser seg! Grunnloven krever 169 representanter, men sier at bare partier over 4 % kan få de 19 utjevningsplassene.",
      testTekst: "Se krasjen med 26 partier ↑",
      test: () => { valgState.id = "motstrid-26"; valgState.sperre = 40; tegnValg(); $("valg-stasjon").scrollIntoView({ behavior: "smooth" }); }
    },
    {
      tema: "Kongehuset · § 6",
      sporsmal: "Har døtre og sønner alltid hatt lik rett til å arve den norske tronen?",
      alternativer: ["Ja, helt siden 1814", "Nei, full likestilling kom først i 1990"],
      fasit: 1,
      forklaring: "Nei! Før 1971 arvet bare gutter. Mellom 1971 og 1989 gikk brødre foran søstre. Først fra 1990 arver eldste barn uansett kjønn.",
      testTekst: "Prøv søsken-testen ↑",
      test: () => { tegnArv("1969"); $("konge-regjering").scrollIntoView({ behavior: "smooth" }); }
    },
    {
      tema: "Rettigheter · § 97",
      sporsmal: "Kan Stortinget lage en ny lov i dag som gir deg straff for noe du gjorde i går?",
      alternativer: ["Nei, det er forbudt i Grunnloven", "Ja, hvis flertallet på Stortinget vil"],
      fasit: 0,
      forklaring: "Nei! Grunnloven § 97 forbyr lover med tilbakevirkende kraft. Du skal alltid vite hva reglene er før du handler.",
      testTekst: "Test dilemmaet i § 97 ↑",
      test: () => { valgtRett = "tilbakevirkning"; rettSvar.tilbakevirkning.tilbakevirkning = "ja"; tegnRett(); $("rett-stasjon").scrollIntoView({ behavior: "smooth" }); }
    }
  ];

  const quizValg = new Array(quizSporsmal.length).fill(null);

  function tegnQuiz() {
    const grid = $("e-quiz-grid");
    grid.innerHTML = "";
    let besvart = 0, riktige = 0;

    quizSporsmal.forEach((q, idx) => {
      const valgt = quizValg[idx];
      if (valgt !== null) {
        besvart++;
        if (valgt === q.fasit) riktige++;
      }
      const kl = valgt === null ? "quiz-kort" : valgt === q.fasit ? "quiz-kort rett" : "quiz-kort feil";
      const kort = lag("article", kl);
      kort.append(lag("span", "quiz-tema", q.tema), lag("h3", "", `${idx + 1}. ${q.sporsmal}`));

      const rad = lag("div", "quiz-valg");
      q.alternativer.forEach((alt, aIdx) => {
        const b = lag("button", "", alt);
        b.type = "button";
        b.setAttribute("aria-pressed", String(valgt === aIdx));
        b.addEventListener("click", () => { quizValg[idx] = aIdx; tegnQuiz(); });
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

    settTekst($("e-quiz-poeng"), besvart === 0
      ? `0 av ${quizSporsmal.length} besvart`
      : `${riktige} riktige av ${besvart} besvarte (${quizSporsmal.length} totalt)`);
  }

  $("e-quiz-nullstill").addEventListener("click", () => {
    quizValg.fill(null);
    tegnQuiz();
  });
  tegnQuiz();
})();
