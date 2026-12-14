/* Grunnleanen – English interactive constitutional guide (explore.html).
   Powered by the exact same Lean-verified rule modules as the Norwegian site:
   beregning.js, lovregler.js, landsvalgregler.js, landsvalg-data.js,
   statsregler.js, arvregler.js and rettsregler.js. */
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
     PROGRESS & PRESENTATION MODE
     ===================================================================== */
  const seksjoner = Array.from(document.querySelectorAll("section[data-stasjon-nr]"));
  const stasjonsLenker = Array.from(document.querySelectorAll("#e-stasjonsliste a"));
  const utforsket = new Set([0]);
  let aktivStasjon = 0;

  function merkUtforsket(nr) {
    if (nr < 0 || nr >= seksjoner.length) return;
    utforsket.add(nr);
    stasjonsLenker.forEach(a => a.classList.toggle("besokt", utforsket.has(Number(a.dataset.stasjon))));
    settTekst($("e-fremdrift"), `${utforsket.size} / ${seksjoner.length} explored`);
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

  function hoppTilStasjon(nr) { velgStasjon(nr, true); }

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

  function settStorskjerm(on) {
    document.body.classList.toggle("storskjerm", on);
    $("storskjerm-knapp").setAttribute("aria-pressed", String(on));
    settTekst($("storskjerm-etikett"), on ? "Presenting" : "Present");
    if (on) {
      velgStasjon(aktivStasjon, false);
    } else if (document.fullscreenElement && document.exitFullscreen) {
      document.exitFullscreen().catch(() => {});
    }
  }

  $("storskjerm-knapp").addEventListener("click", () => settStorskjerm(!document.body.classList.contains("storskjerm")));
  $("pres-avslutt").addEventListener("click", () => settStorskjerm(false));
  $("pres-forrige").addEventListener("click", () => velgStasjon(aktivStasjon - 1, false));
  $("pres-neste").addEventListener("click", () => velgStasjon(aktivStasjon + 1, false));
  $("pres-fullskjerm").addEventListener("click", () => {
    if (!document.fullscreenElement) {
      if (document.documentElement.requestFullscreen) document.documentElement.requestFullscreen().catch(() => {});
    } else if (document.exitFullscreen) {
      document.exitFullscreen().catch(() => {});
    }
  });
  document.addEventListener("fullscreenchange", () => {
    settTekst($("pres-fullskjerm"), document.fullscreenElement ? "Exit fullscreen" : "Fullscreen");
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
     STATION 1: SEPARATION OF POWERS
     ===================================================================== */
  const maktData = {
    folket: {
      tag: "Articles 49 & 50 · Democratic mandate",
      tittel: "The people are the source of constitutional power",
      tekst: "Every four years, Norwegian citizens turning 18 in the election year choose all 169 members of the Storting. Without the voters' support, no party or coalition can hold power.",
      eksempel: "Example: In the 2025 general election, over 3.2 million valid party votes were cast across Norway's 19 electoral districts.",
      hoppNr: 3, hoppTekst: "Explore real 2009–2025 election data →"
    },
    stortinget: {
      tag: "Legislative power · Articles 49 & 75",
      tittel: "The Storting passes laws and controls the state budget",
      tekst: "Norway's unicameral parliament adopts statutes, levies taxes, approves the national budget, and supervises the Government.",
      eksempel: "Example: Ordinary statutes need a simple majority, whereas constitutional amendments require at least 113 MPs present, a two-thirds majority, and an intervening general election.",
      hoppNr: 1, hoppTekst: "Vote directly in the Storting chamber →"
    },
    regjeringen: {
      tag: "Executive power · Articles 3, 12 & 27",
      tittel: "The Cabinet and King govern the country day to day",
      tekst: "The Prime Minister and Cabinet ministers propose bills and budgets and run the ministries. The King is head of state and presides over the Council of State every Friday.",
      eksempel: "Example: The Council of State can only take valid decisions when more than half of its members are present (Article 27).",
      hoppNr: 4, hoppTekst: "Try the Cabinet table & no confidence →"
    },
    domstolene: {
      tag: "Judicial power · Articles 88, 89 & 95",
      tittel: "Independent courts uphold the law and the Constitution",
      tekst: "Judges decide civil and criminal cases completely independently of politicians. Neither Parliament nor the Cabinet may instruct a judge on how to rule.",
      eksempel: "Example: If a statute conflicts with the Constitution in a case before them, courts have a duty to set the statute aside (Article 89).",
      hoppNr: 5, hoppTekst: "Try four courtroom dilemmas →"
    },
    valg: {
      tag: "Check · General elections (Arts. 54–59)",
      tittel: "Voters can replace Parliament every four years",
      tekst: "Fixed four-year election cycles keep every representative accountable to voters and allow new political movements to win seats.",
      eksempel: "Example: In 2021, a single-county hospital list in Finnmark (Pasientfokus) won a seat in Parliament despite falling far below 4% nationally.",
      hoppNr: 3, hoppTekst: "Inspect all 19 electoral districts →"
    },
    kaste: {
      tag: "Check · Parliamentarism (Art. 15)",
      tittel: "Parliament can dismiss the Government with no confidence",
      tekst: "If a majority in the Storting passes a motion of no confidence against the Government or a minister, they are constitutionally obligated to resign—and the King must grant it.",
      eksempel: "Example: Until a new Cabinet takes over, the outgoing Government may only handle strictly necessary caretaker business.",
      hoppNr: 4, hoppTekst: "Test no confidence at the Cabinet table →"
    },
    veto: {
      tag: "Check · Suspensive royal veto (Arts. 77–79)",
      tittel: "The King can delay a bill—never block it permanently",
      tekst: "Bills passed by Parliament go to the King for assent. If assent is refused, Parliament can still enact the bill into law by passing the exact same text after two subsequent general elections (Article 79).",
      eksempel: "Example: This constitutional safety valve ensures an unelected monarch cannot permanently override a sustained democratic majority.",
      hoppNr: 2, hoppTekst: "Follow a bill through lawmaking →"
    },
    grunnlov: {
      tag: "Check · Judicial review (Art. 89)",
      tittel: "Courts strike down laws that violate the Constitution",
      tekst: "Even a parliamentary majority is bound by the Constitution. Whenever a statute conflicts with constitutional rules in a lawsuit, the Constitution prevails.",
      eksempel: "Example: If Parliament passed a retroactive criminal penalty (Art. 97), courts have a duty to refuse to enforce it.",
      hoppNr: 5, hoppTekst: "Test constitutional rights limits →"
    },
    utnevning: {
      tag: "Check · Review of executive acts (Art. 89)",
      tittel: "Courts police executive and police decisions",
      tekst: "Ministries, agencies and the police are strictly bound by law and human rights. Anyone deprived of liberty has a constitutional right to prompt judicial review.",
      eksempel: "Example: No person may be detained without clear statutory authority and rapid review by a judge (Article 94).",
      hoppNr: 5, hoppTekst: "Try Case 2 on detention →"
    }
  };

  const stressData = {
    domstolene: {
      tag: "Stress test · Without independent courts",
      tittel: "What breaks without independent courts?",
      tekst: "Without independent courts, constitutional limits (Art. 89) and human rights (Arts. 92–113) lose their enforcement. A parliamentary majority or Cabinet could breach the Constitution unchecked.",
      eksempel: "Two checks fail at once: judicial review of Parliament's statutes and legal oversight of government and police actions.",
      hoppNr: 5, hoppTekst: "See how courts test rights →"
    },
    folket: {
      tag: "Stress test · Without free elections",
      tittel: "What breaks without free elections?",
      tekst: "Without regular free elections, voters lose the power to replace lawmakers. The requirement that constitutional amendments wait until after the next election (Art. 121) would also collapse.",
      eksempel: "Democracy's foundation breaks: politicians no longer need to earn public trust every four years.",
      hoppNr: 3, hoppTekst: "Explore how Norwegian elections work →"
    },
    stortinget: {
      tag: "Stress test · Without an elected Parliament",
      tittel: "What breaks without Parliament?",
      tekst: "Without the Storting, the executive could rule without elected legislation, budget control or the threat of no confidence (Art. 15)—concentrating power in a single branch.",
      eksempel: "Three checks disappear together: voter representation, budget & no-confidence oversight, and democratic lawmaking.",
      hoppNr: 1, hoppTekst: "See how Parliament votes →"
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
    knapp.addEventListener("click", e => { e.preventDefault(); hoppTilStasjon(info.hoppNr); });
    boks.append(knapp);
  }

  document.querySelectorAll("[data-makt]").forEach(el => {
    const aktiver = () => { fjernetMakt = "ingen"; valgtMakt = el.dataset.makt; merkUtforsket(0); tegnMakt(); };
    el.addEventListener("click", aktiver);
    el.addEventListener("keydown", e => { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); aktiver(); } });
  });
  document.querySelectorAll("[data-fjern]").forEach(b =>
    b.addEventListener("click", () => { fjernetMakt = b.dataset.fjern; merkUtforsket(0); tegnMakt(); })
  );
  tegnMakt();

  /* =====================================================================
     HELPER: 169-SEAT HEMICYCLE GEOMETRY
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
     STATION 2: PARLIAMENT CHAMBER
     ===================================================================== */
  const N = ANTALL_REPRESENTANTER;
  const salState = { modus: "grunnlov", tilStede: 169, ja: 113, pensel: "ja", utfordringKlart: false };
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
    const mal = () => { seteVerdier[idx] = salState.pensel; synkTallFraSeter(); merkUtforsket(1); tegnSal(); };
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
    settTekst($("e-tilstede-tall"), `${t} of ${N}`);
    settTekst($("e-ja-tall"), `${ja} of ${t}`);

    settTekst($("e-tf-ja"), String(ja));
    settTekst($("e-tf-nei"), String(nei));
    settTekst($("e-tf-borte"), String(borte));
    settTekst($("e-sal-tall"), `${ja} – ${nei}`);
    settTekst($("e-sal-prosent"), t > 0 ? `${((ja / t) * 100).toFixed(1)}% yes` : "No votes cast");

    for (let i = 0; i < salSeter.length; i++) {
      const v = seteVerdier[i];
      salSeter[i].setAttribute("fill", v === "ja" ? "var(--ja)" : v === "nei" ? "var(--nei)" : "var(--borte)");
    }

    const grl = beregn(t, ja);
    const grlOk = grl["vedtaksført"] && grl.flertall;
    const vanMott = 2 * t >= N;
    const vanJa = t > 0 && 2 * ja > t;
    const vanOk = vanMott && vanJa;

    const nokMott = erGrunnlov ? grl["vedtaksført"] : vanMott;
    const nokJa = erGrunnlov ? grl.flertall : vanJa;
    const minMott = erGrunnlov ? 113 : 85;
    const minJa = erGrunnlov ? Math.ceil((2 * t) / 3) : Math.floor(t / 2) + 1;

    settTekst($("e-tilstede-hjelp"), erGrunnlov
      ? "Constitutional amendments require at least 113 of 169 MPs present (two-thirds)."
      : "Ordinary statutes require at least 85 of 169 MPs present (one-half).");
    settTekst($("e-ja-hjelp"), t > 0
      ? `With ${t} MPs present, at least ${minJa} yes votes are required (${erGrunnlov ? "two-thirds" : "more than half"}).`
      : "Nobody is present—Parliament cannot vote.");

    $("e-maler-mott-fyll").style.width = ((t / N) * 100).toFixed(1) + "%";
    $("e-maler-mott-fyll").className = "e-maler-fyll " + (nokMott ? "ok" : "ikke");
    $("e-maler-mott-strek").style.left = ((minMott / N) * 100).toFixed(1) + "%";
    $("e-maler-mott-strek").setAttribute("data-label", String(minMott));
    $("e-maler-mott-tekst").className = "e-maler-status " + (nokMott ? "ok" : "ikke");
    settTekst($("e-maler-mott-tekst"), `${t} / ${minMott} required`);

    $("e-maler-ja-fyll").style.width = (t > 0 ? (ja / t) * 100 : 0).toFixed(1) + "%";
    $("e-maler-ja-fyll").className = "e-maler-fyll " + (nokJa ? "ok" : "ikke");
    $("e-maler-ja-strek").style.left = (erGrunnlov ? "66.7%" : "50.0%");
    $("e-maler-ja-strek").setAttribute("data-label", erGrunnlov ? "2/3" : "50%");
    $("e-maler-ja-tekst").className = "e-maler-status " + (nokJa ? "ok" : "ikke");
    settTekst($("e-maler-ja-tekst"), t > 0 ? `${ja} / ${minJa} required` : "0 / –");

    const samm = $("e-sal-sammenlign");
    samm.innerHTML = "";
    samm.append(
      lag("span", "", `Same vote count as ${erGrunnlov ? "an ordinary law" : "a constitutional amendment"}:`),
      lag("strong", "", erGrunnlov
        ? (vanOk ? "✓ Passes as an ordinary law" : "✗ Also fails as an ordinary law")
        : (grlOk ? "✓ Also meets the constitutional bar" : "✗ Too weak for the Constitution"))
    );

    const boks = $("e-sal-dom");
    const tittel = $("e-sal-dom-tittel");
    const tekst = $("e-sal-dom-tekst");
    const aha = $("e-sal-aha");
    boks.classList.remove("ok", "ikke", "venter");

    if (nokMott && nokJa) {
      boks.classList.add("ok");
      settTekst(tittel, erGrunnlov ? "✓ Passed — constitutional vote thresholds met" : "✓ Passed — the ordinary bill is adopted");
      settTekst(tekst, `Both quorum (${t} of at least ${minMott}) and majority (${ja} yes of at least ${minJa}) are satisfied.`);
    } else if (!nokMott) {
      boks.classList.add("ikke");
      const m = minMott - t;
      settTekst(tittel, "✗ Blocked — not enough MPs present to vote");
      settTekst(tekst, `With only ${t} present, Parliament is ${m} ${m === 1 ? "MP" : "MPs"} short of the required quorum (${minMott}).`);
    } else {
      boks.classList.add("ikke");
      const m = minJa - ja;
      settTekst(tittel, m === 1 ? "✗ Rejected — a single vote short" : `✗ Rejected — ${m} yes votes short`);
      settTekst(tekst, `Quorum is met (${t} present), but ${ja} yes against ${nei} no falls short of the ${minJa}-vote threshold.`);
    }

    if (erGrunnlov && nokMott && nokJa && ja < 85) {
      aha.hidden = false;
      settTekst(aha, `Surprising consequence: ${ja} yes votes is fewer than half of all 169 MPs (85), yet still passes because only ${t} attended the vote.`);
    } else if (vanOk && !grlOk) {
      aha.hidden = false;
      settTekst(aha, "Notice the gap: this vote easily passes an ordinary statute, yet falls short of amending the Constitution.");
    } else if (erGrunnlov && t === 169 && ja === 113) {
      aha.hidden = false;
      settTekst(aha, "With a full chamber, 113 yes votes are required—37 more than when only 113 MPs attend.");
    } else {
      aha.hidden = true;
    }

    if (erGrunnlov && grlOk && ja < 85) salState.utfordringKlart = true;
    const utf = $("e-sal-utfordring");
    utf.classList.toggle("klart", salState.utfordringKlart);
    utf.innerHTML = "";
    if (salState.utfordringKlart) {
      utf.append(lag("span", "", "✓ Challenge solved: You passed a constitutional amendment with fewer than 85 yes votes (the proven minimum is 76 of 113)."));
    } else {
      utf.append(lag("span", "", "Challenge: Can you pass a constitutional amendment with fewer than 85 yes votes?"));
    }
  }

  $("modus-grunnlov").addEventListener("click", () => { salState.modus = "grunnlov"; merkUtforsket(1); tegnSal(); });
  $("modus-vanlig").addEventListener("click", () => { salState.modus = "vanlig"; merkUtforsket(1); tegnSal(); });
  document.querySelectorAll("[data-pensel]").forEach(b => b.addEventListener("click", () => { salState.pensel = b.dataset.pensel; tegnSal(); }));
  $("e-tilstede").addEventListener("input", e => {
    salState.tilStede = Number(e.target.value);
    if (salState.ja > salState.tilStede) salState.ja = salState.tilStede;
    synkSeterFraTall(); merkUtforsket(1); tegnSal();
  });
  $("e-ja").addEventListener("input", e => { salState.ja = Number(e.target.value); synkSeterFraTall(); merkUtforsket(1); tegnSal(); });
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
  document.querySelectorAll("[data-sal-eks]").forEach(b => b.addEventListener("click", () => settSalEksempel(b.dataset.salEks)));
  tegnSal();

  /* =====================================================================
     STATION 3: LAWMAKING (vurderLov from lovregler.js)
     ===================================================================== */
  const lovSaker = {
    mobil: "Phone-Free Schools Act",
    sparkesykkel: "Age-16 E-Scooter Limit Act",
    klima: "Clean Industry Climate Act"
  };
  const lovState = { sak: "mobil", rett: true, stemme1: true, dager: 3, merknader: false, toValg: false, svar: "ja" };

  function tegnLov() {
    document.querySelectorAll("[data-lov-sak]").forEach(b => b.setAttribute("aria-pressed", String(b.dataset.lovSak === lovState.sak)));
    settTekst($("lov-sak-navn"), lovSaker[lovState.sak]);
    $("lov-rett").checked = lovState.rett;
    $("lov-stemme1").checked = lovState.stemme1;
    $("lov-dager").value = lovState.dager;
    $("lov-merknader").checked = lovState.merknader;
    $("lov-to-valg").checked = lovState.toValg;
    document.querySelectorAll("[data-lov-svar]").forEach(b => b.setAttribute("aria-pressed", String(b.dataset.lovSvar === lovState.svar)));

    const dagerOk = lovState.dager >= 3;
    const dagerEl = $("lov-dager-tall");
    settTekst(dagerEl, `${lovState.dager} ${lovState.dager === 1 ? "day" : "days"}`);
    dagerEl.className = "lov-dager-merke " + (dagerOk ? "ok" : "ikke");
    settTekst($("lov-dager-hjelp"), dagerOk
      ? "Meets the mandatory 3-day cooling-off rule in Article 76."
      : `Too short! Article 76 requires at least 3 days (${3 - lovState.dager} more needed).`);

    const utfall = vurderLov({
      forslagsrett: lovState.rett, førsteVedtak: lovState.stemme1,
      andre: lovState.merknader ? "merknader" : "bifalt",
      dager: lovState.dager, dagerTilTredje: 3, tredje: true,
      svar: lovState.svar, avsluttet: lovState.svar === "ingen" || lovState.toValg,
      nesteValg: lovState.toValg, mellom: lovState.toValg ? 2 : 0,
      uendret: lovState.toValg, avvik: false, begjæring: lovState.toValg
    });

    const steg = [
      { nr: "Step 1", navn: "Proposal", detalj: "Cabinet or MP", kl: lovState.rett ? "ok" : "stopp", status: lovState.rett ? "✓ Valid sponsor" : "✗ Blocked here" },
      { nr: "Step 2", navn: "1st reading", detalj: "Majority vote", kl: !lovState.rett ? "" : lovState.stemme1 ? "ok" : "stopp", status: !lovState.rett ? "Waiting" : lovState.stemme1 ? "✓ Passed 1st vote" : "✗ Voted down" },
      { nr: "Step 3", navn: "Cooling-off", detalj: `${lovState.dager} ${lovState.dager === 1 ? "day" : "days"} (min 3)`, kl: (!lovState.rett || !lovState.stemme1) ? "" : dagerOk ? "ok" : "stopp", status: (!lovState.rett || !lovState.stemme1) ? "Waiting" : dagerOk ? "✓ 3-day rule met" : "✗ Too fast!" },
      { nr: "Step 4", navn: lovState.merknader ? "2nd & 3rd vote" : "2nd reading", detalj: lovState.merknader ? "Amended + 3rd vote" : "Confirmed by Parliament", kl: (!lovState.rett || !lovState.stemme1 || !dagerOk) ? "" : "ok", status: (!lovState.rett || !lovState.stemme1 || !dagerOk) ? "Waiting" : (lovState.merknader ? "✓ Passed 3rd vote" : "✓ Adopted") },
      { nr: "Step 5", navn: "The King (Arts. 77–79)", detalj: "Assent or veto", kl: "", status: "Waiting" }
    ];
    if (utfall === "sanksjonert") { steg[4].kl = "ok"; steg[4].status = "✓ Signed into law"; }
    else if (utfall === "lov79") { steg[4].kl = "ok"; steg[4].status = "✓ Law without assent (Art. 79)"; }
    else if (utfall === "returnert") { steg[4].kl = "venter"; steg[4].status = "⏳ Returned to Parliament"; }
    else if (utfall === "venter" || utfall === "forkastet") { steg[4].kl = "stopp"; steg[4].status = "✗ Not enacted"; }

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
      settTekst(tittel, `✓ "${sak}" becomes Norwegian law`);
      settTekst(tekst, `Parliament completed every stage${lovState.merknader ? " (including the 3rd reading after amendments)" : ""}, respected the ${lovState.dager}-day pause, and the King granted assent.`);
    } else if (utfall === "lov79") {
      boks.classList.add("ok");
      settTekst(tittel, `✓ "${sak}" becomes law EVEN WITHOUT the King's signature (Art. 79)`);
      settTekst(tekst, "Because two newly elected parliaments passed the exact same text after two general elections, the King can no longer block it. Royal veto power is strictly temporary.");
    } else if (utfall === "returnert") {
      boks.classList.add("venter");
      settTekst(tittel, "⏳ The King returns the bill (suspensive veto)");
      settTekst(tekst, "The bill is delayed for now. Check 'Re-passed identically after two elections (Art. 79)' to see how Parliament overrides the veto.");
    } else if (utfall === "forTidlig") {
      boks.classList.add("ikke");
      settTekst(tittel, "✗ Blocked — cooling-off pause was too short");
      settTekst(tekst, `Only ${lovState.dager} ${lovState.dager === 1 ? "day" : "days"} passed. Article 76 requires at least 3 days between readings to prevent rushed legislation.`);
    } else if (utfall === "stanset") {
      boks.classList.add("ikke");
      settTekst(tittel, "✗ Blocked — invalid bill sponsor");
      settTekst(tekst, "Only the Government or sitting MPs can formally introduce bills in the Storting (Art. 76).");
    } else if (utfall === "ikkeAntatt") {
      boks.classList.add("ikke");
      settTekst(tittel, "✗ Defeated at 1st reading");
      settTekst(tekst, "A majority voted against the bill at first reading, ending the proposal.");
    } else {
      boks.classList.add("ikke");
      settTekst(tittel, "✗ Bill lapses at the end of the session");
      settTekst(tekst, "Without royal assent before the session closes—and without meeting Article 79—the bill does not become law.");
    }
  }

  document.querySelectorAll("[data-lov-sak]").forEach(b => b.addEventListener("click", () => { lovState.sak = b.dataset.lovSak; merkUtforsket(2); tegnLov(); }));
  $("lov-rett").addEventListener("change", e => { lovState.rett = e.target.checked; merkUtforsket(2); tegnLov(); });
  $("lov-stemme1").addEventListener("change", e => { lovState.stemme1 = e.target.checked; merkUtforsket(2); tegnLov(); });
  $("lov-dager").addEventListener("input", e => { lovState.dager = Number(e.target.value); merkUtforsket(2); tegnLov(); });
  $("lov-merknader").addEventListener("change", e => { lovState.merknader = e.target.checked; merkUtforsket(2); tegnLov(); });
  $("lov-to-valg").addEventListener("change", e => { lovState.toValg = e.target.checked; merkUtforsket(2); tegnLov(); });
  document.querySelectorAll("[data-lov-svar]").forEach(b => b.addEventListener("click", () => { lovState.svar = b.dataset.lovSvar; merkUtforsket(2); tegnLov(); }));

  function settLovEksempel(navn) {
    if (navn === "vanlig") Object.assign(lovState, { rett: true, stemme1: true, dager: 3, merknader: false, toValg: false, svar: "ja" });
    else if (navn === "fort") Object.assign(lovState, { rett: true, stemme1: true, dager: 1, merknader: false, toValg: false, svar: "ja" });
    else if (navn === "nei") Object.assign(lovState, { rett: true, stemme1: true, dager: 3, merknader: false, toValg: false, svar: "nei" });
    else if (navn === "to-valg") Object.assign(lovState, { rett: true, stemme1: true, dager: 3, merknader: false, toValg: true, svar: "nei" });
    merkUtforsket(2); tegnLov();
  }
  document.querySelectorAll("[data-lov-eks]").forEach(b => b.addEventListener("click", () => settLovEksempel(b.dataset.lovEks)));
  tegnLov();

  /* =====================================================================
     STATION 4: ELECTIONS, 169-SEAT HEMICYCLE & 19 COUNTIES
     ===================================================================== */
  const partiFarger = {
    A: "#d70926", FRP: "#024c93", H: "#0065f1", SV: "#bc2149", SP: "#00843d",
    "RØDT": "#9e1c20", MDG: "#439539", KRF: "#d49b00", V: "#007c6e", PASF: "#8e44ad"
  };
  const palett = ["#2c5282", "#2b6cb0", "#2f855a", "#b7791f", "#9b2c2c", "#553c9a", "#285e61", "#975a16"];
  const kortNavn = {
    "Arbeiderpartiet": "Labour (Ap)", "Fremskrittspartiet": "Progress (FrP)", "Høyre": "Conservative (H)",
    "SV - Sosialistisk Venstreparti": "Socialist Left (SV)", "Sosialistisk Venstreparti": "Socialist Left (SV)",
    "Senterpartiet": "Centre (Sp)", "Rødt": "Red (Rødt)", "Miljøpartiet De Grønne": "Green (MDG)",
    "Kristelig Folkeparti": "Christian Dem. (KrF)", "Venstre": "Liberal (V)", "Pasientfokus": "Pasientfokus"
  };
  const stangNavn = {
    A: "Ap", FRP: "FrP", H: "Høyre", SV: "SV", SP: "Sp", "RØDT": "Rødt", MDG: "MDG", KRF: "KrF", V: "V"
  };
  const FYLKE_REKKEFOLGE = [18, 17, 16, 15, 14, 13, 12, 3, 11, 4, 5, 1, 10, 7, 2, 0, 9, 8, 6];
  const valgState = { id: "stortingsvalg-2025", sperre: 40, boostParti: 8, boostFaktor: 100, fylke: 2 };

  const valgSalSeter = (function () {
    const svg = $("e-valg-sal");
    const g = lagSvg("g");
    const arr = SAL_PUNKTER.map(p => {
      const c = lagSvg("circle", { cx: p.x.toFixed(1), cy: p.y.toFixed(1), r: "6.5", fill: "#c5cdd6" });
      g.appendChild(c);
      return c;
    });
    const t1 = lagSvg("text", { id: "e-valg-sal-tall", x: "200", y: "178", "text-anchor": "middle" });
    t1.style.font = "600 26px var(--serif)"; t1.style.fill = "var(--blekk)";
    const t2 = lagSvg("text", { id: "e-valg-sal-etikett", x: "200", y: "196", "text-anchor": "middle" });
    t2.style.font = "700 10px var(--sans)"; t2.style.fill = "var(--dempet)"; t2.style.letterSpacing = ".12em";
    svg.append(g, t1, t2);
    return arr;
  })();

  function finnScenario(id) { return LANDSVALG_SCENARIOER.find(s => s.id === id) || LANDSVALG_SCENARIOER[0]; }
  function fmtPst(andel) { return (andel * 100).toFixed(1) + "%"; }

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
    let vIdx = sc.partier.slice(0, maks).findIndex(p => p.kode === "V");
    if (vIdx < 0) vIdx = sc.partier.slice(0, maks).findIndex(p => p.kode === "MDG");
    valgState.boostParti = vIdx >= 0 ? vIdx : 0;
    valgState.boostFaktor = 100;
    sel.value = String(valgState.boostParti);
  }

  function skalerPartier(partier, pIdx, faktor) {
    if (faktor === 100) return partier;
    return partier.map((p, i) => i !== pIdx ? p : { ...p, stemmer: p.stemmer.map(s => Math.round((s * faktor) / 100)) });
  }

  function tegnValg() {
    const sc = finnScenario(valgState.id);
    const seter = sc.distriktSeter || VALGDISTRIKTER.map(d => d.seter);
    const partier = skalerPartier(sc.partier, valgState.boostParti, valgState.boostFaktor);
    const res = beregnLandsvalg({ distriktSeter: seter, partier, sperrePromille: valgState.sperre });
    const basis = (valgState.sperre === 40 && valgState.boostFaktor === 100)
      ? res
      : beregnLandsvalg({ distriktSeter: seter, partier: sc.partier, sperrePromille: 40 });

    document.querySelectorAll("#e-valg-aar button").forEach(b => b.setAttribute("aria-pressed", String(b.dataset.valg === valgState.id)));
    document.querySelectorAll("[data-sperre]").forEach(b => b.setAttribute("aria-pressed", String(Number(b.dataset.sperre) === valgState.sperre)));
    $("e-sperre").value = valgState.sperre;
    settTekst($("e-sperre-tall"), (valgState.sperre / 10).toFixed(1) + "%");
    $("e-boost").value = valgState.boostFaktor;
    settTekst($("e-boost-tall"), valgState.boostFaktor + "%");

    const valgtParti = sc.partier[valgState.boostParti] || sc.partier[0];
    const valgtNavn = kortNavn[valgtParti.navn] || valgtParti.navn;
    const nyAndel = res.totaltStemmer > 0 ? res.landsStemmer[valgState.boostParti] / res.totaltStemmer : 0;
    settTekst($("e-boost-hjelp"), valgState.boostFaktor === 100
      ? `${valgtNavn} stands at ${fmtPst(nyAndel)} with actual votes. Drag the slider to see it cross the 4% bar.`
      : `${valgtNavn} scaled to ${valgState.boostFaktor}% → now ${fmtPst(nyAndel)} (${res.totaltPerParti[valgState.boostParti]} seats).`);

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
      settTekst(tittel, "✗ Constitutional deadlock — 19 seats cannot be assigned (Finding #145)");
      settTekst(tekst, `None of the ${sc.partier.length} parties reached ${(valgState.sperre / 10).toFixed(1)}%. The 150 district seats are filled, but Article 59 forbids assigning the 19 leveling seats to anyone under the threshold—even though Article 57 requires 169 MPs. Drag the threshold down to 3.8% to unlock it.`);
    } else if (basis.status !== "ok") {
      boks.classList.add("ok");
      settTekst(tittel, "✓ Deadlock resolved — all 169 seats assigned");
      settTekst(tekst, `With a ${(valgState.sperre / 10).toFixed(1)}% threshold, parties qualify and all 19 leveling seats are lawfully distributed.`);
    } else if (valgState.sperre === 40 && valgState.boostFaktor === 100) {
      boks.classList.add("ok");
      const underMenInn = sc.partier
        .map((p, i) => ({ navn: kortNavn[p.navn] || p.navn, m: res.totaltPerParti[i], pst: res.landsStemmer[i] / res.totaltStemmer, kval: res.kvalifisert[i] }))
        .filter(x => x.m > 0 && !x.kval);
      settTekst(tittel, `✓ ${sc.aar} General Election: All 169 seats assigned`);
      if (underMenInn.length > 0) {
        const liste = underMenInn.map(x => `${x.navn} (${fmtPst(x.pst)} → ${x.m} ${x.m === 1 ? "seat" : "seats"})`).join(", ");
        settTekst(tekst, `Even below 4%, ${liste} still won seats directly in individual counties. Drag the threshold or boost a party to see seats shift live.`);
      } else {
        settTekst(tekst, "Every party in Parliament passed 4%. Drag the threshold or boost a party to watch seats move.");
      }
    } else {
      boks.classList.add("venter");
      if (endringer.length === 0) {
        settTekst(tittel, "No seats changed yet");
        settTekst(tekst, "Exact same seat distribution as the official 4% tally. Drag a little further to cross a threshold.");
      } else {
        const opp = endringer.filter(e => e.diff > 0).map(e => `${e.navn} (+${e.diff})`).join(", ");
        const ned = endringer.filter(e => e.diff < 0).map(e => `${e.navn} (${e.diff})`).join(", ");
        settTekst(tittel, "Seats shift across Parliament");
        settTekst(tekst, `Gainers: ${opp || "none"}. Losers: ${ned || "none"} (compared to the official 4% result).`);
      }
    }

    const viste = sc.partier
      .map((p, i) => ({
        i, navn: kortNavn[p.navn] || p.navn, kort: stangNavn[p.kode] || p.navn,
        farge: partiFarger[p.kode] || palett[i % palett.length],
        direkte: res.direktePerParti[i], utj: res.utjevningskvoter[i], totalt: res.totaltPerParti[i],
        diff: (res.status === "ok" && basis.status === "ok") ? res.totaltPerParti[i] - basis.totaltPerParti[i] : 0,
        andel: res.totaltStemmer > 0 ? res.landsStemmer[i] / res.totaltStemmer : 0,
        kval: res.kvalifisert[i]
      }))
      .sort((a, b) => b.totalt - a.totalt || b.andel - a.andel);

    const seteFarger = [];
    viste.forEach(p => { for (let k = 0; k < p.totalt; k++) seteFarger.push(p.farge); });
    for (let idx = 0; idx < 169; idx++) {
      valgSalSeter[idx].setAttribute("fill", seteFarger[idx] || "#dc4b5d");
      valgSalSeter[idx].setAttribute("fill-opacity", seteFarger[idx] ? "1" : "0.28");
    }
    settTekst($("e-valg-sal-tall"), `${res.totaltMandater} / 169`);
    settTekst($("e-valg-sal-etikett"), res.status === "ok" ? "SEATS ASSIGNED" : "19 SEATS LOCKED");

    const stang = $("e-valg-stang");
    stang.innerHTML = "";
    viste.filter(p => p.totalt > 0).forEach(p => {
      const bit = lag("div", "valg-stang-bit");
      bit.style.width = ((p.totalt / 169) * 100) + "%";
      bit.style.background = p.farge;
      bit.title = `${p.navn}: ${p.totalt} seats`;
      if (p.totalt >= 11) bit.textContent = p.kort;
      stang.append(bit);
    });
    if (res.totaltMandater < 169) {
      const tom = lag("div", "valg-stang-bit tom", `${169 - res.totaltMandater} empty`);
      tom.style.width = (((169 - res.totaltMandater) / 169) * 100) + "%";
      stang.append(tom);
    }
    settTekst($("e-valg-stang-tekst"), res.status === "ok"
      ? "150 direct county seats + 19 national leveling seats = 169 MPs."
      : "150 direct seats assigned — 19 leveling seats have no eligible party.");

    const kart = $("e-fylke-kart");
    kart.innerHTML = "";
    FYLKE_REKKEFOLGE.forEach(k => {
      const d = VALGDISTRIKTER[k];
      let storst = 0;
      for (let p = 1; p < partier.length; p++) if (partier[p].stemmer[k] > partier[storst].stemmer[k]) storst = p;
      const farge = partiFarger[sc.partier[storst].kode] || palett[storst % palett.length];
      const knapp = lag("button", "fylke-knapp");
      knapp.type = "button";
      knapp.style.setProperty("--vinner-farge", farge);
      knapp.setAttribute("aria-pressed", String(k === valgState.fylke));
      knapp.dataset.fylke = String(k);
      knapp.append(lag("span", "", d.navn), lag("span", "f-seter", `${seter[k]} seats`));
      knapp.addEventListener("click", () => { valgState.fylke = k; merkUtforsket(3); tegnValg(); });
      kart.append(knapp);
    });

    const fk = valgState.fylke;
    const fd = VALGDISTRIKTER[fk];
    const utjInfo = res.utjevningPerDistrikt[fk];
    const fDet = $("e-fylke-detalj");
    fDet.innerHTML = "";
    fDet.append(lag("strong", "", `${fd.navn} (${seter[fk]} seats: ${seter[fk] - 1} direct + 1 leveling)`));
    const chips = lag("div", "fylke-chips");
    sc.partier.forEach((p, i) => {
      const m = res.direkteMatrise[fk][i];
      if (m > 0) {
        const chip = lag("span", "fylke-chip");
        const prikk = lag("span", "fylke-prikk");
        prikk.style.background = partiFarger[p.kode] || palett[i % palett.length];
        chip.append(prikk, document.createTextNode(`${stangNavn[p.kode] || p.navn}: ${m}`));
        chips.append(chip);
      }
    });
    if (utjInfo) {
      const up = sc.partier[utjInfo.parti];
      const chip = lag("span", "fylke-chip");
      const prikk = lag("span", "fylke-prikk");
      prikk.style.background = partiFarger[up.kode] || palett[utjInfo.parti % palett.length];
      chip.append(prikk, document.createTextNode(`Leveling: ${stangNavn[up.kode] || up.navn}`));
      chips.append(chip);
    } else {
      chips.append(lag("span", "fylke-chip", "Leveling: Unassigned (deadlocked)"));
    }
    fDet.append(chips);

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
        lag("div", "valg-kort-mandat", `${p.totalt} ${p.totalt === 1 ? "seat" : "seats"}`),
        lag("div", "valg-kort-detalj", `${fmtPst(p.andel)} · ${p.direkte} direct${p.utj ? ` + ${p.utj} leveling` : ""}`)
      );
      if (p.diff > 0) kort.append(lag("span", "valg-merkelapp pluss", `+${p.diff} vs. 4% tally`));
      else if (p.diff < 0) kort.append(lag("span", "valg-merkelapp minus", `${p.diff} vs. 4% tally`));
      else if (p.kval) kort.append(lag("span", "valg-merkelapp over", "Above threshold"));
      else if (p.totalt > 0) kort.append(lag("span", "valg-merkelapp under", "Below 4% — won in county"));
      else kort.append(lag("span", "valg-merkelapp under", "Below threshold"));
      grid.append(kort);
    });
    if (sc.id === "motstrid-26") {
      const ekstra = lag("article", "valg-kort");
      ekstra.style.setProperty("--parti-farge", "#a81e32");
      ekstra.append(
        lag("div", "valg-kort-navn", "+ 18 other small parties"),
        lag("div", "valg-kort-mandat", "~3.8% each"),
        lag("div", "valg-kort-detalj", "All 26 parties fall below 4%.")
      );
      grid.append(ekstra);
    }
  }

  document.querySelectorAll("#e-valg-aar button").forEach(b =>
    b.addEventListener("click", () => { valgState.id = b.dataset.valg; valgState.sperre = 40; fyllBoostListe(); merkUtforsket(3); tegnValg(); })
  );
  $("e-sperre").addEventListener("input", e => { valgState.sperre = Number(e.target.value); merkUtforsket(3); tegnValg(); });
  document.querySelectorAll("[data-sperre]").forEach(b => b.addEventListener("click", () => { valgState.sperre = Number(b.dataset.sperre); merkUtforsket(3); tegnValg(); }));
  $("e-boost-parti").addEventListener("change", e => { valgState.boostParti = Number(e.target.value); valgState.boostFaktor = 100; merkUtforsket(3); tegnValg(); });
  $("e-boost").addEventListener("input", e => { valgState.boostFaktor = Number(e.target.value); merkUtforsket(3); tegnValg(); });
  $("e-boost-reset").addEventListener("click", () => { valgState.boostFaktor = 100; tegnValg(); });
  fyllBoostListe();
  tegnValg();

  /* =====================================================================
     STATION 5A: SUCCESSION & REGENCY (arvregler.js)
     ===================================================================== */
  const arvState = { sAar: 1989, bAar: 1990, giftUten: false, epoke: "1989" };
  const arvEpoke = { "1969": [1969, 1970], "1988": [1988, 1989], "1989": [1989, 1990], "2004": [2004, 2005] };

  function tegnArv() {
    document.querySelectorAll("[data-arv-eks]").forEach(b => b.setAttribute("aria-pressed", String(b.dataset.arvEks === arvState.epoke)));
    const rekkefolge = søsken(arvState.sAar, false, arvState.bAar, true);
    const tapt = taper(arvState.giftUten, false, true, 76, 114);
    const rad = $("e-sosken-rad");
    rad.innerHTML = "";

    const barn = [
      { idx: 0, rolle: "Older sister", aar: arvState.sAar, endre: d => { arvState.sAar = Math.max(1960, Math.min(2015, arvState.sAar + d)); arvState.epoke = ""; merkUtforsket(4); tegnArv(); } },
      { idx: 1, rolle: "Younger brother", aar: arvState.bAar, endre: d => { arvState.bAar = Math.max(1960, Math.min(2015, arvState.bAar + d)); arvState.epoke = ""; merkUtforsket(4); tegnArv(); } }
    ];
    barn.forEach(p => {
      const plass = rekkefolge.indexOf(p.idx);
      const mistet = plass === 0 && tapt;
      const kl = (plass === 0 && !mistet) ? "sosken-kort forst" : (plass === -1 || mistet) ? "sosken-kort ute" : "sosken-kort";
      const kort = lag("div", kl);
      const linje = lag("div", "sosken-aar-linje");
      const minus = lag("button", "", "−"); minus.type = "button"; minus.style.minHeight = "28px"; minus.style.padding = "2px 8px";
      minus.setAttribute("aria-label", `One year earlier for ${p.rolle}`);
      minus.addEventListener("click", () => p.endre(-1));
      const pluss = lag("button", "", "+"); pluss.type = "button"; pluss.style.minHeight = "28px"; pluss.style.padding = "2px 8px";
      pluss.setAttribute("aria-label", `One year later for ${p.rolle}`);
      pluss.addEventListener("click", () => p.endre(1));
      linje.append(minus, lag("span", "sosken-navn", String(p.aar)), pluss);

      const tekst = mistet
        ? "✗ Forfeits succession right (Art. 36)"
        : plass === 0 ? "1st in line — heir apparent"
          : plass === 1 ? (tapt ? "Moves up to 1st in line" : "2nd in line")
            : "Excluded under this rule";
      kort.append(lag("div", "sosken-rolle", p.rolle), linje, lag("p", "sosken-plass", tekst));
      rad.append(kort);
    });

    let forklaring;
    if (tapt) forklaring = "Under Article 36, an heir who marries without the King's consent forfeits the right to the throne for themselves and their descendants—while siblings keep their place.";
    else if (arvState.sAar < 1971) forklaring = "Before 1971, only male descendants could inherit the throne. An older sister born before 1971 is excluded altogether.";
    else if (arvState.bAar < 1990) forklaring = "Between 1971 and 1989, daughters gained succession rights, but younger brothers still took precedence (as with Crown Prince Haakon and Princess Märtha Louise).";
    else forklaring = "From 1990 onward, absolute primogeniture applies: the eldest child inherits regardless of gender (as with Princess Ingrid Alexandra).";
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
      syk: $("vikar-syk").checked, utenlands: false, iFelt: false,
      nærmestKan: $("vikar-kronprins").checked, alder: 25,
      barnErNeste: true, barnKan: $("vikar-barn").checked, barnAlder: 20
    });
    const rekkefolge = [
      { id: "kongen", navn: "1. The King" },
      { id: "nærmeste", navn: "2. Crown Prince" },
      { id: "barnet", navn: "3. Next adult heir" },
      { id: "statsrådet", navn: "4. The Cabinet" }
    ];
    const aktivIdx = rekkefolge.findIndex(x => x.id === utover);
    const kjede = $("e-vikar-kjede");
    kjede.innerHTML = "";
    rekkefolge.forEach((ledd, i) => {
      const kl = i === aktivIdx ? "vikar-ledd aktiv" : i < aktivIdx ? "vikar-ledd forbi" : "vikar-ledd";
      kjede.append(lag("div", kl, ledd.navn));
    });

    const kart = {
      kongen: ["Acting head of state", "The King governs directly—no regent is needed."],
      nærmeste: ["Acting regent (Art. 41)", "The nearest adult heir steps in as Regent."],
      barnet: ["Acting regent (Art. 41)", "The next eligible adult heir in line steps in as Regent."],
      statsrådet: ["Acting executive (Art. 41)", "The Council of State (Cabinet) governs collectively until an heir can assume office."]
    };
    const [etikett, tekst] = kart[utover];
    const svar = $("e-vikar-svar");
    svar.innerHTML = "";
    svar.append(lag("span", "", etikett), lag("strong", "", tekst));
  }
  ["vikar-syk", "vikar-kronprins", "vikar-barn"].forEach(id => $(id).addEventListener("change", () => { merkUtforsket(4); tegnVikar(); }));
  tegnVikar();

  /* =====================================================================
     STATION 5B: CABINET TABLE & NO CONFIDENCE (statsregler.js)
     ===================================================================== */
  const bordState = { mott: 6 };
  const BORD_TOTAL = 10;

  const bordSeter = (function () {
    const svg = $("e-bord-svg");
    const bord = lagSvg("rect", { x: "78", y: "48", width: "184", height: "68", rx: "34", fill: "var(--e-sand)", stroke: "var(--e-gull)", "stroke-width": "2" });
    const tekst = lagSvg("text", { x: "170", y: "86", "text-anchor": "middle" });
    tekst.style.font = "700 12px var(--sans)"; tekst.style.fill = "var(--dempet)"; tekst.style.letterSpacing = ".08em";
    tekst.textContent = "CABINET";
    svg.append(bord, tekst);

    const pos = [
      [105, 24], [148, 20], [192, 20], [235, 24], [288, 82],
      [235, 140], [192, 144], [148, 144], [105, 140], [52, 82]
    ];
    return pos.map(([x, y], i) => {
      const c = lagSvg("circle", { cx: x, cy: y, r: "13", class: "bord-sete", stroke: "var(--blekk)", "stroke-width": "1.2" });
      c.addEventListener("click", () => { bordState.mott = (i + 1 === bordState.mott) ? i : i + 1; merkUtforsket(4); tegnMistillit(); });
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

    settTekst($("e-bord-tall"), `${bordState.mott} of ${BORD_TOTAL}`);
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
        "Cabinet quorum (Art. 27)",
        r.beslutningsdyktig
          ? `✓ Quorum met — ${bordState.mott} of 10 is over half (at least 6 required).`
          : `✗ No quorum — only ${bordState.mott} of 10 present. ${r.måKonstituere} more needed to adopt decisions.`,
        r.beslutningsdyktig ? "ok" : "ikke"
      ),
      pille(
        "Duty to resign (Art. 15)",
        !r.måSøke ? "No duty — the Cabinet retains Parliament's confidence."
          : sokt ? "✓ Resignation submitted. The King MUST grant it."
            : "✗ The Government MUST tender its resignation after no confidence.",
        !r.måSøke || sokt ? "ok" : "ikke"
      ),
      pille(
        "May the Cabinet launch new major policies?",
        r.driftTillatt
          ? (r.måSøke ? "✓ Allowed — only because this is necessary caretaker business." : "✓ Yes — governing normally.")
          : "✗ No — after no confidence, the Cabinet is restricted to necessary caretaker duties.",
        r.driftTillatt ? "ok" : "ikke"
      )
    );
  }
  $("e-bord-minus").addEventListener("click", () => { bordState.mott = Math.max(0, bordState.mott - 1); merkUtforsket(4); tegnMistillit(); });
  $("e-bord-pluss").addEventListener("click", () => { bordState.mott = Math.min(BORD_TOTAL, bordState.mott + 1); merkUtforsket(4); tegnMistillit(); });
  ["mis-vedtatt", "mis-sokt", "mis-nodvendig"].forEach(id => $(id).addEventListener("change", () => { merkUtforsket(4); tegnMistillit(); }));
  tegnMistillit();

  /* =====================================================================
     STATION 6: RIGHTS DILEMMAS (rettsregler.js)
     ===================================================================== */
  const rettDilemmaer = {
    tilbakevirkning: {
      meta: "Case 1 of 4 · Article 97 · Ban on retroactive laws",
      historie: "Today Parliament passes a new criminal penalty for an act that was completely legal yesterday. Prosecutors seek to apply the new law to something that happened last week.",
      sporsmal: [{ felt: "tilbakevirkning", kort: "Retroactive", tekst: "Is the law used to punish conduct that happened BEFORE the law existed?" }],
      start: { tilbakevirkning: "ja" },
      ok: ["✓ Constitutional under Article 97", "The statute applies only going forward and respects the ban on retroactive laws."],
      mangler: ["✗ Unconstitutional (Article 97)", "No law may be given retroactive effect. Citizens must always be able to know what the law forbids before acting."],
      uavklart: ["⏳ Undecided — answer required", "Choose Yes or No above to deliver a ruling."]
    },
    frihet: {
      meta: "Case 2 of 4 · Article 94 · Protection against arbitrary detention",
      historie: "Police seek to detain a suspect. All five constitutional conditions in Article 94 must hold at once—try flipping just a single answer to 'No'.",
      sporsmal: [
        { felt: "hjemmel", kort: "Legal basis", tekst: "Does a clear statute authorize detention here?" },
        { felt: "fremgang", kort: "Due process", tekst: "Were the statutory arrest procedures followed?" },
        { felt: "nødvendig", kort: "Necessary", tekst: "Is detention genuinely necessary?" },
        { felt: "forholdsmessig", kort: "Proportionate", tekst: "Is detention proportionate to the matter?" },
        { felt: "prøving", kort: "Judicial review", tekst: "Is the detainee brought promptly before a judge?" }
      ],
      start: { hjemmel: "ja", fremgang: "ja", nødvendig: "ja", forholdsmessig: "ja", prøving: "ja" },
      ok: ["✓ All five conditions of Article 94 are met", "Only when every single safeguard holds is deprivation of liberty permitted."],
      mangler: ["✗ Unlawful detention (Article 94)", "Four out of five is not enough: missing even one requirement violates Article 94."],
      uavklart: ["⏳ Undecided — facts missing", "While any safeguard remains Unknown, the court cannot approve detention."]
    },
    lukking: {
      meta: "Case 3 of 4 · Article 95 · Public vs. closed court hearings",
      historie: "Court hearings are open by default so the public can verify fairness. In a child custody dispute, parties ask to close the courtroom. Notice the final two grounds are alternatives: either one suffices.",
      sporsmal: [
        { felt: "uavhengig", kort: "Independent", tekst: "Is the court independent?" },
        { felt: "upartisk", kort: "Impartial", tekst: "Is the judge impartial?" },
        { felt: "rimeligTid", kort: "Reasonable time", tekst: "Is the case heard within reasonable time?" },
        { felt: "rettferdig", kort: "Fair hearing", tekst: "Do both sides receive a fair hearing?" },
        { felt: "privatliv", kort: "Privacy", tekst: "Does privacy (e.g. protecting children) justify closing the doors?" },
        { felt: "allment", kort: "Public interest", tekst: "Or do compelling public interests justify closing the doors?" }
      ],
      start: { uavhengig: "ja", upartisk: "ja", rimeligTid: "ja", rettferdig: "ja", privatliv: "ja", allment: "ukjent" },
      ok: ["✓ Closing the hearing is permitted (Article 95)", "All fair-trial foundations hold AND at least one valid ground for closure (privacy or public interest) applies."],
      mangler: ["✗ Closing the hearing is not permitted (Article 95)", "Either a fair-trial safeguard fails, or neither lawful ground for closing the doors applies."],
      uavklart: ["⏳ Undecided — more facts needed", "Try setting Privacy to No: the ruling stays open until Public interest is answered."]
    },
    ytring: {
      meta: "Case 4 of 4 · Article 100 · Freedom of speech & prior censorship",
      historie: "A newspaper plans to publish an investigative story tomorrow. Authorities want to stop the presses beforehand. Set all four general conditions to 'Yes' and see what Article 100(4) still says.",
      sporsmal: [
        { felt: "hjemmel", kort: "Legal basis", tekst: "Is there a statute restricting this speech?" },
        { felt: "klar", kort: "Clear boundary", tekst: "Is the boundary clearly defined?" },
        { felt: "tungtveiende", kort: "Compelling reason", tekst: "Are there compelling reasons?" },
        { felt: "forsvarlig", kort: "Justifiable", tekst: "Is the restriction justifiable against free expression?" }
      ],
      start: { hjemmel: "ja", klar: "ja", tungtveiende: "ja", forsvarlig: "ja" },
      ok: ["Note: Even with 4 of 4 'Yes', prior censorship of a newspaper is FORBIDDEN (Art. 100)!", "Those four tests govern after-the-fact liability. Article 100(4) explicitly bans prior censorship of publications, with the sole exception of protecting children and youth."],
      mangler: ["✗ Unconstitutional restriction on free speech (Article 100)", "When even the general safeguards fail, the state cannot intervene."],
      uavklart: ["⏳ Undecided — answer all conditions", "Set the conditions above to explore Article 100's boundary."]
    }
  };

  let valgtRett = "tilbakevirkning";
  const rettSvar = {};
  Object.keys(rettDilemmaer).forEach(k => { rettSvar[k] = { ...rettDilemmaer[k].start }; });

  function tegnRett() {
    const d = rettDilemmaer[valgtRett];
    const svar = rettSvar[valgtRett];
    document.querySelectorAll("#e-rett-faner button").forEach(b => b.setAttribute("aria-pressed", String(b.dataset.rett === valgtRett)));
    settTekst($("e-rett-meta"), d.meta);
    settTekst($("e-rett-historie"), d.historie);

    const onsket = valgtRett === "tilbakevirkning" ? "nei" : "ja";
    const kravRad = $("e-rett-krav");
    kravRad.innerHTML = "";
    d.sporsmal.forEach(sp => {
      const v = svar[sp.felt];
      const kl = v === onsket ? "ok" : (v === "ja" || v === "nei") ? "ikke" : "uavklart";
      kravRad.append(lag("span", "rett-krav-prikk " + kl, (kl === "ok" ? "✓ " : kl === "ikke" ? "✗ " : "? ") + sp.kort));
    });

    const liste = $("e-rett-liste");
    liste.innerHTML = "";
    d.sporsmal.forEach(sp => {
      const rad = lag("div", "rett-rad");
      rad.append(lag("span", "rett-rad-tekst", sp.tekst));
      const knapper = lag("div", "rett-knapper");
      [["ja", "Yes"], ["nei", "No"], ["ukjent", "Unknown"]].forEach(([v, etikett]) => {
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

  document.querySelectorAll("#e-rett-faner button").forEach(b => b.addEventListener("click", () => { valgtRett = b.dataset.rett; merkUtforsket(5); tegnRett(); }));
  $("e-rett-alle-ja").addEventListener("click", () => { rettDilemmaer[valgtRett].sporsmal.forEach(sp => { rettSvar[valgtRett][sp.felt] = "ja"; }); merkUtforsket(5); tegnRett(); });
  $("e-rett-nullstill").addEventListener("click", () => { rettSvar[valgtRett] = { ...rettDilemmaer[valgtRett].start }; tegnRett(); });
  tegnRett();

  /* =====================================================================
     STATION 7: SIX CHALLENGES
     ===================================================================== */
  const quizSporsmal = [
    {
      tema: "Parliament · Arts. 73 & 121",
      sporsmal: "Can fewer than half of Norway's 169 MPs amend the Constitution?",
      alternativer: ["Yes — 76 votes can be enough", "No — at least 85 votes are always needed"],
      fasit: 0,
      forklaring: "Yes! When exactly 113 MPs attend (the minimum quorum under Art. 73), two-thirds of 113 is just 76 yes votes.",
      testTekst: "Verify in the Parliament chamber ↑",
      test: () => { settSalEksempel("minst"); hoppTilStasjon(1); }
    },
    {
      tema: "Lawmaking · Art. 79",
      sporsmal: "Can the King permanently block a bill passed by Parliament?",
      alternativer: ["Yes — the King holds an absolute veto", "No — only a temporary delay"],
      fasit: 1,
      forklaring: "No! If two newly elected parliaments pass the identical bill after two general elections, it becomes law without royal assent (Art. 79).",
      testTekst: "Verify in the lawmaking trail ↑",
      test: () => { settLovEksempel("to-valg"); hoppTilStasjon(2); }
    },
    {
      tema: "Elections · Art. 59",
      sporsmal: "Can a party win seats in Parliament with under 4% of the national vote?",
      alternativer: ["Yes — via direct county seats", "No — 4% locks them out completely"],
      fasit: 0,
      forklaring: "Yes! The 4% threshold only governs the 19 leveling seats. In 2025, Venstre won 3 seats with 3.7%, and in 2021 Pasientfokus won a seat in Finnmark.",
      testTekst: "See Venstre in the 2025 election ↑",
      test: () => { valgState.id = "stortingsvalg-2025"; valgState.sperre = 40; fyllBoostListe(); tegnValg(); hoppTilStasjon(3); }
    },
    {
      tema: "Constitutional conflict · Finding #145",
      sporsmal: "Under the Constitution, what happens if every single party lands below 4%?",
      alternativer: ["The largest parties split the 19 leveling seats", "The rules deadlock — nobody can receive them"],
      fasit: 1,
      forklaring: "The rules deadlock! Article 57 mandates 169 MPs, but Article 59 restricts the 19 leveling seats to parties above 4%—a conflict proven across all 4,096 interpretive profiles in Lean.",
      testTekst: "See the 26-party deadlock ↑",
      test: () => { valgState.id = "motstrid-26"; valgState.sperre = 40; fyllBoostListe(); tegnValg(); hoppTilStasjon(3); }
    },
    {
      tema: "Succession · Art. 6",
      sporsmal: "Have daughters and sons always had equal rights to inherit Norway's throne?",
      alternativer: ["Yes — ever since 1814", "No — full equality only arrived in 1990"],
      fasit: 1,
      forklaring: "No! Before 1971, only sons inherited. Between 1971 and 1989, younger brothers preceded older sisters. Full gender equality applies from 1990.",
      testTekst: "Test succession rules yourself ↑",
      test: () => { arvState.sAar = 1969; arvState.bAar = 1970; arvState.epoke = "1969"; tegnArv(); hoppTilStasjon(4); }
    },
    {
      tema: "Rights · Art. 97",
      sporsmal: "Can Parliament pass a law today punishing something that was legal yesterday?",
      alternativer: ["No — prohibited by Article 97", "Yes — if a parliamentary majority agrees"],
      fasit: 0,
      forklaring: "No! Article 97 strictly prohibits retroactive legislation. People must be able to know the rules before they act.",
      testTekst: "Test Case 1 in the rights model ↑",
      test: () => { valgtRett = "tilbakevirkning"; rettSvar.tilbakevirkning.tilbakevirkning = "ja"; tegnRett(); hoppTilStasjon(5); }
    }
  ];

  const quizValg = new Array(quizSporsmal.length).fill(null);
  let quizModus = "ett";
  let quizIndeks = 0;

  function tegnQuiz() {
    $("quiz-modus-ett").setAttribute("aria-pressed", String(quizModus === "ett"));
    $("quiz-modus-alle").setAttribute("aria-pressed", String(quizModus === "alle"));

    let besvart = 0, riktige = 0;
    quizValg.forEach((v, i) => { if (v !== null) { besvart++; if (v === quizSporsmal[i].fasit) riktige++; } });
    settTekst($("e-quiz-poeng"), besvart === 0
      ? `0 of ${quizSporsmal.length} answered`
      : `${riktige} correct of ${besvart} answered (${quizSporsmal.length} total)`);

    const fram = $("e-quiz-framgang");
    fram.innerHTML = "";
    quizSporsmal.forEach((q, i) => {
      const p = lag("button", "quiz-prikk");
      p.type = "button";
      p.setAttribute("aria-label", `Question ${i + 1}`);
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
      kort.append(lag("span", "quiz-tema", `Question ${idx + 1} of ${quizSporsmal.length} · ${q.tema}`), lag("h3", "", q.sporsmal));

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
        const dom = valgt === q.fasit ? "✓ Correct! " : "✗ Not quite — ";
        svar.append(lag("p", "", dom + q.forklaring));
        const testKnapp = lag("button", "quiz-test", q.testTekst);
        testKnapp.type = "button";
        testKnapp.addEventListener("click", q.test);
        svar.append(testKnapp);
        kort.append(svar);
      }
      grid.append(kort);
    });

    settTekst($("quiz-teller"), `Question ${quizIndeks + 1} of ${quizSporsmal.length}`);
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
