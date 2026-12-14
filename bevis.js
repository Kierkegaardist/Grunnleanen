/* Lean-bevisviser for Grunnleanen (milepæl 9).
   Viser Lean-kildekoden fra lean-kilder.js med fargekoding, søk, omriss og lenker til hvert navn.
   Virker uten nett og uten eksterne biblioteker. Kildeteksten settes alltid inn som tekst (textContent),
   aldri som HTML. Stien til de rå .lean-filene hentes fra lenken #bevis-rot-lenke i bevis.html,
   slik at nettpakken kan skrive den om uten å røre denne filen. */
(() => {
  "use strict";

  const $ = id => document.getElementById(id);
  const data = window.LEAN_KILDER;

  const STANDARD_FIL = "Grunnloven/Grunnlovsendring.lean";
  const STANDARD_SYMBOL = "Grunnloven.minsteAntallJa";
  const MAKS_TREFF = 60;

  const SLAG = {
    t: { kort: "Teorem", lang: "Teorem", bokstav: "T" },
    d: { kort: "Definisjon", lang: "Definisjon", bokstav: "D" },
    s: { kort: "Struktur", lang: "Struktur", bokstav: "S" },
    i: { kort: "Induktiv", lang: "Induktiv type", bokstav: "I" },
    c: { kort: "Klasse", lang: "Typeklasse", bokstav: "K" },
  };
  const slagAv = s => SLAG[s] || SLAG.d;

  const AKSIOMER = {
    propext: {
      navn: "Proposisjonell ekstensjonalitet",
      tekst: "To utsagn som medfører hverandre (↔), regnes som like. Standardaksiom i Lean.",
    },
    "Classical.choice": {
      navn: "Valgaksiomet",
      tekst: "Gir klassiske eksistensbevis (ikke-konstruktivt utvalg uten å bygge et konkret eksempel) og klassisk logikk der ethvert utsagn er sant eller usant. Standardaksiom i Lean.",
    },
    "Quot.sound": {
      navn: "Kvotientaksiomet",
      tekst: "Verdier som er likeverdige etter en relasjon, blir like i kvotienten. Gir blant annet at funksjoner med like verdier er like. Standardaksiom i Lean.",
    },
  };

  /* Stien til de rå filene: alt foran «Grunnloven.lean» i lenken nederst på siden. */
  const rotLenke = $("bevis-rot-lenke");
  const rotPrefiks = rotLenke ? (rotLenke.getAttribute("href") || "").replace(/Grunnloven\.lean$/, "") : "";
  const råSti = sti => rotPrefiks + String(sti).split("/").map(encodeURIComponent).join("/");

  const redusertBevegelse = () => {
    try { return matchMedia("(prefers-reduced-motion: reduce)").matches; } catch (e) { return false; }
  };
  const tall = n => Number(n || 0).toLocaleString("nb-NO");

  function el(tag, attr, ...barn) {
    const e = document.createElement(tag);
    if (attr) {
      for (const [k, v] of Object.entries(attr)) {
        if (v == null || v === false) continue;
        if (k === "klasse") e.className = v;
        else e.setAttribute(k, v === true ? "" : String(v));
      }
    }
    for (const b of barn.flat()) if (b != null && b !== false) e.append(b);
    return e;
  }

  /* ---------- Manglende data ---------- */
  if (!data || !Array.isArray(data.filer) || !data.filer.length) {
    const boks = $("bevis-mangler");
    const main = document.querySelector("main.bevis");
    if (main) main.classList.add("uten-data");
    if (boks) {
      boks.hidden = false;
      boks.replaceChildren(
        el("h2", null, "Kildedataene mangler"),
        el("p", null, "Filen ", el("code", null, "lean-kilder.js"),
          " ble ikke lastet, eller den er tom. Den lages av ", el("code", null, "kilder/lag_kildeviser.py"),
          " og skal ligge i samme mappe som denne siden."),
        el("p", null, "Du kan fortsatt lese Lean-filene direkte. Start i ",
          el("a", { href: råSti("Grunnloven.lean") }, "Grunnloven.lean"), ".")
      );
    }
    return;
  }

  /* ---------- Normalisering og indeks ---------- */
  const norm = s => String(s || "").toLowerCase()
    .replace(/æ/g, "ae").replace(/ø/g, "o").replace(/å/g, "a")
    .normalize("NFKD").replace(/[\u0300-\u036f]/g, "")
    .replace(/§+\s*/g, "§").replace(/\s+/g, " ").trim();

  const filer = data.filer.map((f, indeks) => {
    const linjer = String(f.kilde || "").replace(/\r\n?/g, "\n").split("\n");
    if (linjer.length > 1 && linjer[linjer.length - 1] === "") linjer.pop();
    const fil = {
      indeks,
      sti: String(f.sti || ""),
      modul: String(f.modul || ""),
      tittel: String(f.tittel || ""),
      linjer,
      dekl: [],
    };
    fil.navn = fil.sti.split("/").pop().replace(/\.lean$/, "");
    fil.dekl = (Array.isArray(f.dekl) ? f.dekl : [])
      .map(d => ({
        navn: String(d.navn || ""),
        kort: String(d.kort || String(d.navn || "").split(".").pop()),
        slag: SLAG[d.slag] ? d.slag : "d",
        start: Math.max(1, +d.start || +d.linje || 1),
        linje: Math.max(1, +d.linje || +d.start || 1),
        slutt: Math.max(1, +d.slutt || +d.linje || 1),
        aksiomer: Array.isArray(d.aksiomer) ? d.aksiomer.map(String) : null,
        dok: String(d.dok || ""),
        fil,
      }))
      .sort((a, b) => a.start - b.start || a.linje - b.linje);
    const talt = v => typeof v === "number" && Number.isFinite(v) ? v : null;
    fil.antallTeoremer = talt(f.antallTeoremer) ?? fil.dekl.filter(d => d.slag === "t").length;
    fil.antallDefinisjoner = talt(f.antallDefinisjoner) ?? fil.dekl.filter(d => d.slag !== "t").length;
    fil.antallLinjer = talt(f.linjer) ?? linjer.length;
    fil.nFil = norm(fil.modul + " " + fil.tittel + " " + fil.sti);
    return fil;
  });

  const alleDekl = [];
  const symbolTabell = new Map();
  const kortTabell = new Map();
  for (const f of filer) {
    for (const d of f.dekl) {
      d.nKort = norm(d.kort);
      d.nNavn = norm(d.navn);
      d.nDok = norm(d.dok);
      alleDekl.push(d);
      if (!symbolTabell.has(d.navn)) symbolTabell.set(d.navn, d);
      if (!kortTabell.has(d.kort)) kortTabell.set(d.kort, []);
      kortTabell.get(d.kort).push(d);
    }
  }

  function finnFil(verdi) {
    if (!verdi) return null;
    let v = String(verdi).trim().replace(/\\/g, "/").replace(/^(?:\.{1,2}\/)+/, "");
    const lik = (a, b) => a.toLowerCase() === b.toLowerCase();
    return filer.find(f => f.sti === v)
      || filer.find(f => f.sti.endsWith("/" + v))
      || filer.find(f => f.modul === v || f.modul.endsWith("." + v))
      || filer.find(f => f.navn === v.replace(/\.lean$/, ""))
      || filer.find(f => lik(f.sti, v) || f.sti.toLowerCase().endsWith("/" + v.toLowerCase()) || lik(f.modul, v))
      || null;
  }

  function finnSymbol(verdi, iFil) {
    if (!verdi) return null;
    const v = String(verdi).trim();
    if (symbolTabell.has(v)) return symbolTabell.get(v);
    const kandidater = kortTabell.get(v) || alleDekl.filter(d => d.navn.endsWith("." + v));
    if (!kandidater.length) return null;
    return (iFil && kandidater.find(d => d.fil === iFil)) || kandidater[0];
  }

  /* Den minste deklarasjonen som dekker linjen. */
  function innerste(fil, n) {
    let best = null;
    for (const d of fil.dekl) {
      if (d.start <= n && n <= d.slutt && (!best || d.slutt - d.start < best.slutt - best.start)) best = d;
    }
    return best;
  }

  function lesLinjer(hash) {
    const m = /^#L(\d+)(?:-L?(\d+))?$/i.exec(hash || "");
    if (!m) return null;
    let fra = +m[1], til = m[2] ? +m[2] : fra;
    if (til < fra) [fra, til] = [til, fra];
    return { fra, til };
  }

  /* ---------- Leksikalsk analyse av Lean 4 ---------- */
  const ord = s => new Set(s.trim().split(/\s+/));
  const NØKKELORD = ord(`import namespace end open section private protected noncomputable theorem lemma def abbrev
    structure inductive class instance example where deriving by if then else match with fun let have show in do
    return for unless mut termination_by decreasing_by mutual variable set_option attribute run_cmd #guard #print
    #eval #check #reduce #guard_msgs #exit at from using extends universe axiom opaque partial unsafe macro syntax
    macro_rules notation infix infixl infixr prefix postfix scoped local export nomatch nofun λ`);
  const TAKTIKKER = ord(`simp omega decide rfl intro intros exact apply rw refine rcases obtain induction cases split
    by_cases unfold dsimp change subst constructor contradiction grind simpa generalize revert rename_i suffices
    specialize calc congr ext try all_goals first simp_all simp_arith native_decide trivial assumption exists repeat
    next case only any_goals exfalso injection funext left right rwa erw exact? apply? simp? decide! nofun`);
  const TYPER = ord(`Nat Bool Int Rat String Char Prop Type Sort List Option Array Unit IO True False Decidable
    DecidableEq BEq LawfulBEq Repr Fin Prod Sum Empty ℕ ℤ ℚ Float Subtype Except Inhabited Nonempty ToString
    Hashable Ord PUnit UInt8 UInt32 UInt64 Std`);
  const KONSTANTER = ord("true false");
  const DEKLARERER = ord("theorem lemma def abbrev structure inductive class instance axiom opaque");
  const OPERATORER = new Set([..."→←↔∀∃∧∨¬≤≥≠⟨⟩·|∈∉⊆⊂⊇∪∩∘▸×↦∣⊢∑∏⁻¹"]);

  const ID_DEL = "(?:(?![λΠΣ])[\\p{L}_][\\p{L}\\p{N}_'\\u2080-\\u209C\\u1D62-\\u1D6A]*(?:[!?](?![=]))?|«[^»]*»)";
  const RE_ID = new RegExp(ID_DEL + "(?:\\." + ID_DEL + ")*", "uy");
  const RE_ID_TEGN = /[\p{L}\p{N}_'!?]/u;
  const RE_TALL = /(?:0x[0-9a-fA-F]+|0b[01]+|\d+(?:\.\d+)?(?:[eE][+-]?\d+)?)/y;
  const RE_TEGN = /'(?:\\.|[^'\\])'/uy;
  const RE_KOMMANDO = /#[A-Za-z_]+/y;
  const RE_OPERATOR = /(?::=|=>|<->|->|<-|<;>|<\|>|<\||\|>\.|\|>|::|\.\.|&&|\|\||==|!=|<=|>=|\$)/y;

  const treff = (re, s, i) => { re.lastIndex = i; const m = re.exec(s); return m ? m[0] : null; };
  const erIdTegn = c => !!c && RE_ID_TEGN.test(c);

  /* Tilstanden føres fra linje til linje: dybde i nestede /- -/-blokker, blokktype og åpen streng. */
  function nyTilstand() { return { dybde: 0, blokk: "kom", streng: false }; }

  function lesLinje(linje, st) {
    const ut = [];
    const legg = (kl, t) => {
      if (!t) return;
      const sist = ut[ut.length - 1];
      if (sist && sist[0] === kl) sist[1] += t;
      else ut.push([kl, t]);
    };
    const n = linje.length;
    let i = 0, m;
    while (i < n) {
      if (st.dybde > 0) {
        let j = i;
        while (j < n) {
          if (linje.startsWith("-/", j)) { j += 2; if (--st.dybde === 0) break; }
          else if (linje.startsWith("/-", j)) { j += 2; st.dybde++; }
          else j++;
        }
        legg(st.blokk, linje.slice(i, j));
        i = j;
        continue;
      }
      if (st.streng) {
        let j = i;
        while (j < n) {
          const c = linje[j];
          if (c === "\\") j += 2;
          else if (c === '"') { j++; st.streng = false; break; }
          else j++;
        }
        j = Math.min(j, n);
        legg("str", linje.slice(i, j));
        i = j;
        continue;
      }
      const c = linje[i];
      if (c === " " || c === "\t") { legg(null, c); i++; continue; }
      if (c === "/" && linje[i + 1] === "-") {
        const dok = linje[i + 2] === "-" || linje[i + 2] === "!";
        st.blokk = dok ? "dok" : "kom";
        st.dybde = 1;
        const lengde = dok ? 3 : 2;
        legg(st.blokk, linje.slice(i, i + lengde));
        i += lengde;
        continue;
      }
      if (c === "-" && linje[i + 1] === "-") { legg("kom", linje.slice(i)); break; }
      if (c === '"' || ((c === "s" || c === "m" || c === "f") && linje[i + 1] === "!" && linje[i + 2] === '"' && !erIdTegn(linje[i - 1]))) {
        const lengde = c === '"' ? 1 : 3;
        legg("str", linje.slice(i, i + lengde));
        i += lengde;
        st.streng = true;
        continue;
      }
      if (c === "'" && !erIdTegn(linje[i - 1]) && (m = treff(RE_TEGN, linje, i))) { legg("str", m); i += m.length; continue; }
      if (c === "#" && (m = treff(RE_KOMMANDO, linje, i))) { legg(NØKKELORD.has(m) ? "kw" : null, m); i += m.length; continue; }
      if (c === "λ") { legg("kw", c); i++; continue; }
      if ((m = treff(RE_ID, linje, i))) {
        i += m.length;
        if (NØKKELORD.has(m)) {
          legg("kw", m);
          // Navnet etter theorem/def osv. får egen farge. Mellomrom hoppes over nedenfor.
          let j = i;
          while (linje[j] === " " || linje[j] === "\t") j++;
          if (DEKLARERER.has(m) && j > i) {
            const navn = treff(RE_ID, linje, j);
            if (navn) { legg(null, linje.slice(i, j)); legg("navn", navn); i = j + navn.length; }
          }
          continue;
        }
        if (TAKTIKKER.has(m)) { legg("tak", m); continue; }
        if (TYPER.has(m)) { legg("type", m); continue; }
        if (KONSTANTER.has(m)) { legg("num", m); continue; }
        const punkt = m.indexOf(".");
        if (punkt > 0 && TYPER.has(m.slice(0, punkt))) { legg("type", m.slice(0, punkt)); legg(null, m.slice(punkt)); continue; }
        legg(null, m);
        continue;
      }
      if ((m = treff(RE_TALL, linje, i))) { legg("num", m); i += m.length; continue; }
      if (c === "@" && linje[i + 1] === "[") { legg("op", "@["); i += 2; continue; }
      if ((m = treff(RE_OPERATOR, linje, i))) { legg("op", m); i += m.length; continue; }
      if (OPERATORER.has(c)) { legg("op", c); i++; continue; }
      legg(null, c);
      i++;
    }
    return ut;
  }

  /* ---------- DOM-referanser og tilstand ---------- */
  const kodeEl = $("bevis-kode");
  const rullEl = $("bevis-kode-rull");
  const kortEl = $("bevis-kort");
  const omrissEl = $("bevis-omriss");
  const modulListe = $("bevis-moduler");
  const velger = $("bevis-modul-velger");
  const sokEl = $("bevis-sok");
  const treffListe = $("bevis-treff");
  const treffAntall = $("bevis-treff-antall");
  const meldingEl = $("bevis-melding");
  const sideEl = $("bevis-side");

  const tilstand = { fil: null, dekl: null, fra: 0, til: 0, kilde: "fil", filter: "alle" };
  let merkede = [];

  /* ---------- Tall og moduler ---------- */
  function byggTelling() {
    const sum = k => filer.reduce((s, f) => s + (f[k] || 0), 0);
    const rader = [
      [filer.length, "Lean-moduler"],
      [sum("antallTeoremer"), "Kontrollerte teoremer"],
      [sum("antallDefinisjoner"), "Definisjoner og typer"],
      [sum("antallLinjer"), "Linjer Lean-kode"],
    ];
    $("bevis-telling").replaceChildren(...rader.map(([n, tekst]) => el("div", null, el("dt", null, tekst), el("dd", null, tall(n)))));
    if (data.versjon) {
      const over = $("bevis-overlinje");
      if (over) over.textContent = "Formell modell · Lean " + data.versjon;
    }
    $("bevis-kilde").textContent = "Kildedata generert fra " + (data.generertFra || "tester/Dekning.lean")
      + (data.versjon ? " med Lean " + data.versjon : "") + ": " + tall(filer.length) + " filer og "
      + tall(sum("antallLinjer")) + " linjer.";
    $("bevis-modul-antall").textContent = "· " + filer.length;
  }

  function byggModuler() {
    velger.replaceChildren(...filer.map(f => el("option", { value: f.sti },
      `${f.sti} (${tall(f.antallTeoremer)} teoremer, ${tall(f.antallDefinisjoner)} def.)`)));
    modulListe.replaceChildren(...filer.map(f => el("li", null,
      el("button", { type: "button", klasse: "bevis-modul-knapp", "data-sti": f.sti, title: f.modul },
        el("b", null, f.navn),
        el("span", { klasse: "bevis-modul-tall" }, `${tall(f.antallTeoremer)} T · ${tall(f.antallDefinisjoner)} D`),
        f.tittel ? el("small", null, f.tittel) : null))));
  }

  /* ---------- Kodevisning ---------- */
  function visFil(fil) {
    if (tilstand.fil === fil) return;
    tilstand.fil = fil;
    merkede = [];
    const st = nyTilstand();
    const ramme = document.createDocumentFragment();
    fil.linjer.forEach((tekst, i) => {
      const nr = i + 1;
      const rad = document.createElement("div");
      rad.className = "bevis-linje";
      rad.id = "L" + nr;
      rad.dataset.linje = nr;
      const a = document.createElement("a");
      a.className = "bevis-lnr";
      a.setAttribute("href", "#L" + nr);
      a.tabIndex = -1;
      a.textContent = nr;
      const span = document.createElement("span");
      span.className = "bevis-tekst";
      for (const [kl, del] of lesLinje(tekst, st)) {
        if (kl) {
          const s = document.createElement("span");
          s.className = "tok-" + kl;
          s.textContent = del;
          span.append(s);
        } else span.append(del);
      }
      rad.append(a, span);
      ramme.append(rad);
    });
    kodeEl.replaceChildren(ramme);
    kodeEl.style.setProperty("--siffer", String(fil.linjer.length).length);
    kodeEl.dataset.fil = fil.sti;

    $("bevis-fil-tittel").textContent = fil.sti;
    $("bevis-fil-meta").textContent = [fil.tittel, tall(fil.linjer.length) + " linjer",
      tall(fil.antallTeoremer) + " teoremer", tall(fil.antallDefinisjoner) + " definisjoner"].filter(Boolean).join(" · ");
    velger.value = fil.sti;
    for (const k of modulListe.querySelectorAll(".bevis-modul-knapp")) {
      if (k.dataset.sti === fil.sti) k.setAttribute("aria-current", "true");
      else k.removeAttribute("aria-current");
    }
    tegnOmriss();
  }

  function merk() {
    for (const r of merkede) r.classList.remove("er-blokk", "er-maal");
    merkede = [];
    const rader = kodeEl.children;
    const d = tilstand.dekl;
    const leggTil = (fra, til, kl) => {
      for (let n = Math.max(1, fra); n <= Math.min(til, rader.length); n++) {
        rader[n - 1].classList.add(kl);
        merkede.push(rader[n - 1]);
      }
    };
    if (d) leggTil(d.start, d.slutt, "er-blokk");
    const fra = tilstand.fra || (d ? d.linje : 0);
    if (fra) leggTil(fra, tilstand.til || fra, "er-maal");
    kodeEl.classList.toggle("har-blokk", !!d);
  }

  function rull(n, modus, glatt) {
    const atferd = glatt && !redusertBevegelse() ? "smooth" : "auto";
    if (modus === "topp") { rullEl.scrollTop = 0; return; }
    const rad = kodeEl.children[n - 1];
    if (rad) {
      const mål = rad.offsetTop - Math.max(24, rullEl.clientHeight * 0.25);
      try { rullEl.scrollTo({ top: Math.max(0, mål), behavior: atferd }); } catch (e) { rullEl.scrollTop = Math.max(0, mål); }
    }
    if (modus === "side") {
      kortEl.scrollIntoView({ block: "start", behavior: atferd });
    } else if (modus === "kode") {
      const r = rullEl.getBoundingClientRect();
      if (r.top < 0 || r.top > innerHeight * 0.55) rullEl.scrollIntoView({ block: "start", behavior: atferd });
    }
  }

  /* ---------- Omriss ---------- */
  function iFilter(d) {
    return tilstand.filter === "alle" || (tilstand.filter === "t" ? d.slag === "t" : d.slag !== "t");
  }

  function tegnOmriss() {
    const fil = tilstand.fil;
    if (!fil) return;
    const t = fil.dekl.filter(d => d.slag === "t").length;
    const knappeTekst = { alle: `Alle (${fil.dekl.length})`, t: `Teoremer (${t})`, d: `Definisjoner (${fil.dekl.length - t})` };
    for (const k of $("bevis-omriss-filter").querySelectorAll("button")) {
      k.textContent = knappeTekst[k.dataset.filter];
      k.setAttribute("aria-pressed", String(k.dataset.filter === tilstand.filter));
    }
    $("bevis-omriss-antall").textContent = "· " + fil.dekl.length;
    const synlige = fil.dekl.map((d, i) => [d, i]).filter(([d]) => iFilter(d));
    if (!synlige.length) {
      omrissEl.replaceChildren(el("li", { klasse: "bevis-omriss-tom" },
        tilstand.filter === "t" ? "Ingen teoremer i denne filen." : "Ingen deklarasjoner å vise."));
      return;
    }
    omrissEl.replaceChildren(...synlige.map(([d, i]) => el("li", null,
      el("button", {
        type: "button", klasse: "bevis-omriss-knapp", "data-i": i, title: d.navn,
        "aria-current": d === tilstand.dekl ? "true" : null,
      },
      el("span", { klasse: "bevis-bokstav", "data-slag": d.slag, title: slagAv(d.slag).lang, "aria-label": slagAv(d.slag).lang }, slagAv(d.slag).bokstav),
      el("span", { klasse: "bevis-omriss-navn" }, d.kort),
      el("span", { klasse: "bevis-omriss-lnr" }, ":" + d.linje)))));
  }

  function oppdaterOmrissValg() {
    let aktiv = null;
    for (const k of omrissEl.querySelectorAll(".bevis-omriss-knapp")) {
      const d = tilstand.fil.dekl[+k.dataset.i];
      if (d === tilstand.dekl) { k.setAttribute("aria-current", "true"); aktiv = k; }
      else k.removeAttribute("aria-current");
    }
    if (aktiv && sideEl.scrollHeight > sideEl.clientHeight + 1) {
      const b = sideEl.getBoundingClientRect(), e = aktiv.getBoundingClientRect();
      if (e.top < b.top || e.bottom > b.bottom) sideEl.scrollTop += e.top - b.top - b.height / 3;
    }
  }

  /* ---------- Kortet ---------- */
  function dokAvsnitt(tekst) {
    return tekst.trim().split(/\n\s*\n/).map(a => {
      const p = el("p");
      const linje = a.replace(/\s*\n\s*/g, " ");
      for (const del of linje.split(/(`[^`]+`|\*\*[^*]+\*\*)/)) {
        if (!del) continue;
        if (/^`[^`]+`$/.test(del)) p.append(el("code", null, del.slice(1, -1)));
        else if (/^\*\*[^*]+\*\*$/.test(del)) p.append(el("b", null, del.slice(2, -2)));
        else medFunnLenker(p, del);
      }
      return p;
    });
  }

  function medFunnLenker(p, tekst) {
    const re = /\b(Funn|funn) (\d+)\b/g;
    let sist = 0, m;
    while ((m = re.exec(tekst))) {
      p.append(tekst.slice(sist, m.index));
      p.append(el("a", { href: "funn.html#" + m[2] }, m[0]));
      sist = m.index + m[0].length;
    }
    p.append(tekst.slice(sist));
  }

  function aksiomMerker(d) {
    const liste = el("ul", { klasse: "bevis-aksiomer", "aria-label": "Kontrollerte egenskaper" },
      el("li", { klasse: "bevis-aks ok", title: "Modellen innfører ingen egne aksiomer. Kontrollert av tester/Dekning.lean." }, "✓ 0 egne aksiomer"),
      el("li", { klasse: "bevis-aks ok", title: "Ingen bevis er hoppet over med sorry. Kontrollert av tester/Dekning.lean." }, "✓ 0 sorry"));
    if (!d) return [liste];
    if (!d.aksiomer) {
      liste.append(el("li", { klasse: "bevis-aks ukjent" }, "Aksiomliste mangler"));
      return [liste];
    }
    if (!d.aksiomer.length) {
      liste.append(el("li", { klasse: "bevis-aks ren", title: "Bruker ingen av Leans tre standardaksiomer (propext, Classical.choice, Quot.sound)." },
        "Ingen standardaksiomer (0 aksiomer)"));
      return [liste];
    }
    for (const a of d.aksiomer) {
      const info = AKSIOMER[a];
      liste.append(el("li", { klasse: "bevis-aks std", title: info ? info.navn + ": " + info.tekst : "Standardaksiom i Lean." },
        el("code", null, a)));
    }
    const forklaring = el("details", { klasse: "bevis-aks-forklaring" },
      el("summary", null, d.aksiomer.length === 1 ? "Hva betyr standardaksiomet?" : "Hva betyr standardaksiomene?"),
      el("dl", null, d.aksiomer.map(a => {
        const info = AKSIOMER[a];
        return el("div", null, el("dt", null, el("code", null, a), info ? " · " + info.navn : ""),
          el("dd", null, info ? info.tekst : "Standardaksiom i Lean."));
      })));
    return [liste, forklaring];
  }

  function handlinger(d) {
    const fil = tilstand.fil;
    const status = el("span", { id: "bevis-kopiert", klasse: "bevis-kopiert", role: "status" });
    const kopier = el("button", { type: "button", id: "bevis-kopier" }, "Kopier lenke");
    kopier.addEventListener("click", async () => {
      const url = absoluttUrl();
      status.textContent = (await kopierTekst(url)) ? "Lenken er kopiert." : "Kunne ikke kopiere. Lenke: " + url;
    });
    const knapper = [];
    if (d) {
      const vis = el("button", { type: "button", id: "bevis-til-linje" }, "Vis linje " + d.linje);
      vis.addEventListener("click", () => rull(d.linje, "kode", true));
      knapper.push(vis);
    }
    knapper.push(el("a", { klasse: "bevis-knapp", id: "bevis-raa-lenke", href: råSti(fil.sti) }, "Åpne rå .lean-fil"), kopier);
    if (d) {
      const i = fil.dekl.indexOf(d);
      const forrige = el("button", { type: "button", id: "bevis-forrige", disabled: i <= 0, title: i > 0 ? fil.dekl[i - 1].navn : null }, "← Forrige");
      const neste = el("button", { type: "button", id: "bevis-neste", disabled: i >= fil.dekl.length - 1, title: i < fil.dekl.length - 1 ? fil.dekl[i + 1].navn : null }, "Neste →");
      forrige.addEventListener("click", () => i > 0 && velgDekl(fil.dekl[i - 1], "kode"));
      neste.addEventListener("click", () => i < fil.dekl.length - 1 && velgDekl(fil.dekl[i + 1], "kode"));
      knapper.push(forrige, neste);
    }
    return el("div", { klasse: "bevis-handlinger" }, knapper, status);
  }

  function linjeTekst(fra, til) {
    return fra === til ? "linje " + fra : "linje " + fra + "–" + til;
  }

  function tegnKort() {
    const fil = tilstand.fil, d = tilstand.dekl;
    if (d) {
      const s = slagAv(d.slag);
      kortEl.dataset.modus = "dekl";
      kortEl.dataset.slag = d.slag;
      kortEl.replaceChildren(
        el("div", { klasse: "bevis-kort-topp" },
          el("span", { klasse: "bevis-merke", "data-slag": d.slag }, s.lang),
          el("span", { klasse: "bevis-kort-modul" }, fil.modul)),
        el("h2", { id: "bevis-kort-navn", klasse: "bevis-kort-navn" }, el("code", null, d.navn)),
        el("p", { klasse: "bevis-kort-sted" }, fil.sti + " · " + linjeTekst(d.start, d.slutt)),
        d.dok ? el("div", { klasse: "bevis-dok" }, dokAvsnitt(d.dok)) : null,
        ...aksiomMerker(d),
        handlinger(d));
      return;
    }
    kortEl.dataset.modus = "fil";
    kortEl.removeAttribute("data-slag");
    const fra = tilstand.fra;
    kortEl.replaceChildren(
      el("div", { klasse: "bevis-kort-topp" }, el("span", { klasse: "bevis-merke", "data-slag": "m" }, "Modul"),
        el("span", { klasse: "bevis-kort-modul" }, tall(fil.linjer.length) + " linjer")),
      el("h2", { id: "bevis-kort-navn", klasse: "bevis-kort-navn" }, el("code", null, fil.modul || fil.sti)),
      el("p", { klasse: "bevis-kort-sted" }, fil.sti + (fra ? " · " + linjeTekst(fra, tilstand.til || fra) : "")),
      el("div", { klasse: "bevis-dok" },
        fil.tittel ? el("p", null, el("b", null, fil.tittel)) : null,
        el("p", null, `${tall(fil.antallTeoremer)} teoremer og ${tall(fil.antallDefinisjoner)} definisjoner og typer. `,
          fra ? "Den merkede linjen ligger utenfor alle navngitte deklarasjoner." : "Velg et navn i omrisset for å se detaljene.")),
      ...aksiomMerker(null),
      handlinger(null));
  }

  /* ---------- Adresse ---------- */
  const kod = s => encodeURIComponent(s).replace(/%2F/gi, "/");

  function lagUrl() {
    const fil = tilstand.fil, d = tilstand.dekl;
    const fra = tilstand.fra || (d ? d.linje : 0);
    const til = tilstand.til || fra;
    const hash = fra ? "#L" + fra + (til > fra ? "-L" + til : "") : "";
    if (tilstand.kilde === "symbol" && d) return "?symbol=" + kod(d.navn) + hash;
    return "?fil=" + kod(fil.sti) + hash;
  }

  function absoluttUrl() {
    try { return new URL(lagUrl(), location.href).href; } catch (e) { return location.href; }
  }

  function skrivUrl() {
    try { history.replaceState(null, "", lagUrl()); } catch (e) { /* file:// kan nekte dette */ }
  }

  async function kopierTekst(tekst) {
    try {
      if (navigator.clipboard && navigator.clipboard.writeText) { await navigator.clipboard.writeText(tekst); return true; }
    } catch (e) { /* prøv reserveløsningen */ }
    try {
      const ta = el("textarea", { readonly: true, "aria-hidden": "true", klasse: "bevis-kopifelt" });
      ta.value = tekst;
      document.body.append(ta);
      ta.select();
      const ok = document.execCommand("copy");
      ta.remove();
      return ok;
    } catch (e) { return false; }
  }

  function melding(tekst) {
    meldingEl.textContent = tekst || "";
    meldingEl.hidden = !tekst;
  }

  /* ---------- Valg ---------- */
  function velg({ fil, dekl = null, fra = 0, til = 0, kilde = "fil", rullModus = "kode", glatt = true, url = true, beholdMelding = false }) {
    if (!fil) return;
    if (!beholdMelding) melding("");
    visFil(fil);
    const maks = fil.linjer.length;
    fra = fra ? Math.max(1, Math.min(fra, maks)) : 0;
    til = fra ? Math.max(fra, Math.min(til || fra, maks)) : 0;
    Object.assign(tilstand, { dekl, fra, til, kilde });
    merk();
    tegnKort();
    oppdaterOmrissValg();
    document.title = (dekl ? dekl.kort + " – " : "") + fil.navn + ".lean · Lean-bevisviser – Grunnleanen";
    if (url) skrivUrl();
    const mål = fra || (dekl ? dekl.linje : 0);
    if (rullModus === "topp" || !mål) rull(0, "topp", false);
    else if (rullModus !== "ingen") rull(mål, rullModus, glatt);
  }

  function velgDekl(d, rullModus = "kode", glatt = true) {
    velg({ fil: d.fil, dekl: d, fra: d.linje, til: d.linje, kilde: "symbol", rullModus, glatt });
  }

  function velgLinjer(fil, fra, til, rullModus = "kode") {
    velg({ fil, dekl: innerste(fil, fra), fra, til, kilde: "fil", rullModus });
  }

  function velgFil(fil) {
    velg({ fil, dekl: null, fra: 0, til: 0, kilde: "fil", rullModus: "topp" });
  }

  function anvendUrl(første) {
    let p;
    try { p = new URLSearchParams(location.search); } catch (e) { p = new URLSearchParams(""); }
    const symbol = (p.get("symbol") || "").trim();
    let filVerdi = (p.get("fil") || "").trim();
    let hash = location.hash;
    if (filVerdi.includes("#")) {
      if (!lesLinjer(hash)) hash = filVerdi.slice(filVerdi.indexOf("#"));
      filVerdi = filVerdi.slice(0, filVerdi.indexOf("#"));
    }
    const område = lesLinjer(hash);
    const fil = filVerdi ? finnFil(filVerdi) : null;
    const rullModus = første ? "side" : "kode";
    let feil = "";
    if (filVerdi && !fil) feil = `Fant ingen Lean-fil som heter «${filVerdi}». `;

    if (symbol) {
      const d = finnSymbol(symbol, fil);
      if (d) {
        const inni = område && område.fra >= d.start && område.til <= d.slutt;
        velg({ fil: d.fil, dekl: d, fra: inni ? område.fra : d.linje, til: inni ? område.til : d.linje,
          kilde: "symbol", rullModus, glatt: !første, beholdMelding: !!feil });
        melding(feil);
        return;
      }
      feil += `Fant ikke Lean-navnet «${symbol}». Prøv søket over.`;
    }
    if (fil) {
      if (område) velg({ fil, dekl: innerste(fil, område.fra), fra: område.fra, til: område.til, kilde: "fil", rullModus, glatt: !første });
      else velg({ fil, kilde: "fil", rullModus: "topp" });
      melding(feil);
      return;
    }
    const standardFil = finnFil(STANDARD_FIL) || filer[0];
    if (område) {
      velg({ fil: standardFil, dekl: innerste(standardFil, område.fra), fra: område.fra, til: område.til,
        kilde: "fil", rullModus, glatt: !første });
    } else {
      const sd = symbolTabell.get(STANDARD_SYMBOL);
      const d = sd && sd.fil === standardFil ? sd
        : standardFil.dekl.find(x => x.slag === "t") || standardFil.dekl[0] || null;
      if (d) velg({ fil: standardFil, dekl: d, fra: d.linje, til: d.linje, kilde: "symbol", rullModus: "ingen", glatt: false, url: false });
      else velg({ fil: standardFil, rullModus: "topp", url: false });
      if (d) rull(d.linje, "ingen", false);
    }
    melding(feil);
  }

  /* ---------- Søk ---------- */
  function søk(spørring) {
    const nq = norm(spørring);
    if (!nq) return null;
    const ordene = nq.split(" ");
    const moduler = filer.filter(f => f.nFil.includes(nq)).slice(0, 5);
    const funnet = [];
    for (const d of alleDekl) {
      const alt = d.nKort + " " + d.nNavn + " " + d.nDok + " " + d.fil.nFil;
      if (!ordene.every(o => alt.includes(o))) continue;
      const poeng = d.nKort === nq ? 0 : d.nKort.startsWith(nq) ? 1 : d.nKort.includes(nq) ? 2
        : d.nNavn.includes(nq) ? 3 : d.nDok.includes(nq) ? 4 : 5;
      funnet.push([poeng, d]);
    }
    funnet.sort((a, b) => a[0] - b[0]
      || (a[1].slag === "t" ? 0 : 1) - (b[1].slag === "t" ? 0 : 1)
      || a[1].kort.length - b[1].kort.length
      || a[1].fil.indeks - b[1].fil.indeks
      || a[1].linje - b[1].linje);
    return { moduler, dekl: funnet.map(x => x[1]) };
  }

  function tegnTreff() {
    const res = søk(sokEl.value);
    if (!res) {
      treffListe.hidden = true;
      treffListe.replaceChildren();
      treffAntall.textContent = "";
      return;
    }
    const antall = res.dekl.length;
    treffAntall.textContent = antall === 0 && !res.moduler.length ? "Ingen treff."
      : antall > MAKS_TREFF ? `Viser de ${MAKS_TREFF} beste av ${tall(antall)} treff.`
      : `${tall(antall)} treff` + (res.moduler.length ? ` og ${res.moduler.length} ${res.moduler.length === 1 ? "modul" : "moduler"}.` : ".");
    const rader = [];
    for (const f of res.moduler) {
      rader.push(el("li", null, el("button", { type: "button", klasse: "bevis-treff-knapp", "data-sti": f.sti },
        el("span", { klasse: "bevis-merke", "data-slag": "m" }, "Modul"),
        el("span", { klasse: "bevis-treff-navn" }, f.sti),
        el("span", { klasse: "bevis-treff-sted" }, f.modul),
        f.tittel ? el("span", { klasse: "bevis-treff-dok" }, f.tittel) : null)));
    }
    for (const d of res.dekl.slice(0, MAKS_TREFF)) {
      const utdrag = d.dok.replace(/\s+/g, " ").trim();
      rader.push(el("li", null, el("button", { type: "button", klasse: "bevis-treff-knapp", "data-navn": d.navn, title: d.navn },
        el("span", { klasse: "bevis-merke", "data-slag": d.slag }, slagAv(d.slag).kort),
        el("span", { klasse: "bevis-treff-navn" }, d.kort),
        el("span", { klasse: "bevis-treff-sted" }, d.fil.modul, el("span", { klasse: "bevis-treff-lnr" }, ":" + d.linje)),
        utdrag ? el("span", { klasse: "bevis-treff-dok" }, utdrag.length > 140 ? utdrag.slice(0, 139) + "…" : utdrag) : null)));
    }
    treffListe.replaceChildren(...rader);
    treffListe.hidden = !rader.length;
  }

  function lukkTreff() {
    treffListe.hidden = true;
    treffAntall.textContent = "";
  }

  function velgTreff(knapp) {
    if (!knapp) return;
    if (knapp.dataset.navn) {
      const d = symbolTabell.get(knapp.dataset.navn);
      if (d) velgDekl(d, "side");
    } else if (knapp.dataset.sti) {
      const f = finnFil(knapp.dataset.sti);
      if (f) { velgFil(f); kortEl.scrollIntoView({ block: "start", behavior: redusertBevegelse() ? "auto" : "smooth" }); }
    }
    lukkTreff();
  }

  /* ---------- Linjebryting ---------- */
  const BRYT_NØKKEL = "grunnleanen.bevis.bryt";
  function settBryt(på, lagre) {
    kodeEl.classList.toggle("bryt", på);
    $("bevis-bryt").setAttribute("aria-pressed", String(på));
    if (lagre) { try { localStorage.setItem(BRYT_NØKKEL, på ? "1" : "0"); } catch (e) { /* ingen lagring */ } }
  }

  /* ---------- Hendelser ---------- */
  function kobleHendelser() {
    velger.addEventListener("change", () => { const f = finnFil(velger.value); if (f) velgFil(f); });
    modulListe.addEventListener("click", e => {
      const k = e.target.closest(".bevis-modul-knapp");
      if (!k) return;
      const f = finnFil(k.dataset.sti);
      if (f) velgFil(f);
    });
    omrissEl.addEventListener("click", e => {
      const k = e.target.closest(".bevis-omriss-knapp");
      if (!k || !tilstand.fil) return;
      const d = tilstand.fil.dekl[+k.dataset.i];
      if (d) velgDekl(d, "kode");
    });
    $("bevis-omriss-filter").addEventListener("click", e => {
      const k = e.target.closest("button[data-filter]");
      if (!k) return;
      tilstand.filter = k.dataset.filter;
      tegnOmriss();
      oppdaterOmrissValg();
    });
    kodeEl.addEventListener("click", e => {
      const a = e.target.closest(".bevis-lnr");
      if (!a || e.ctrlKey || e.metaKey || e.altKey || e.button !== 0) return;
      e.preventDefault();
      const n = +a.parentElement.dataset.linje;
      let fra = n, til = n;
      if (e.shiftKey && tilstand.fra) {
        fra = Math.min(tilstand.fra, n);
        til = Math.max(tilstand.fra, n);
      }
      velgLinjer(tilstand.fil, fra, til, "ingen");
    });
    $("bevis-bryt").addEventListener("click", () => settBryt(!kodeEl.classList.contains("bryt"), true));

    sokEl.addEventListener("input", tegnTreff);
    sokEl.addEventListener("focus", () => { if (sokEl.value.trim()) tegnTreff(); });
    sokEl.addEventListener("keydown", e => {
      if (e.key === "ArrowDown") {
        const første = treffListe.querySelector("button");
        if (første && !treffListe.hidden) { e.preventDefault(); første.focus(); }
      } else if (e.key === "Enter") {
        e.preventDefault();
        if (treffListe.hidden) tegnTreff();
        velgTreff(treffListe.querySelector("button"));
      } else if (e.key === "Escape") {
        if (sokEl.value) { sokEl.value = ""; tegnTreff(); e.preventDefault(); }
      }
    });
    treffListe.addEventListener("click", e => velgTreff(e.target.closest(".bevis-treff-knapp")));
    treffListe.addEventListener("keydown", e => {
      const knapper = [...treffListe.querySelectorAll("button")];
      const i = knapper.indexOf(document.activeElement);
      if (e.key === "ArrowDown" && i < knapper.length - 1) { e.preventDefault(); knapper[i + 1].focus(); }
      else if (e.key === "ArrowUp") { e.preventDefault(); (i > 0 ? knapper[i - 1] : sokEl).focus(); }
      else if (e.key === "Escape") { e.preventDefault(); lukkTreff(); sokEl.focus(); }
    });

    document.addEventListener("keydown", e => {
      if (e.key !== "/" || e.ctrlKey || e.metaKey || e.altKey) return;
      const mål = e.target;
      if (mål && (mål.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(mål.tagName))) return;
      e.preventDefault();
      sokEl.focus();
      sokEl.select();
    });

    addEventListener("hashchange", () => {
      const område = lesLinjer(location.hash);
      if (!område || !tilstand.fil) return;
      velgLinjer(tilstand.fil, område.fra, område.til, "kode");
    });
  }

  /* ---------- Oppstart ---------- */
  byggTelling();
  byggModuler();
  kobleHendelser();

  let lagretBryt = null;
  try { lagretBryt = localStorage.getItem(BRYT_NØKKEL); } catch (e) { /* ingen lagring */ }
  const smal = (() => { try { return matchMedia("(max-width: 700px)").matches; } catch (e) { return false; } })();
  settBryt(lagretBryt === null ? smal : lagretBryt === "1", false);

  // Smale skjermer: omriss og modulliste starter lukket, så koden kommer raskt.
  try {
    if (!matchMedia("(min-width: 960px)").matches) {
      $("bevis-omriss-skuff").open = false;
      $("bevis-modul-skuff").open = false;
    }
  } catch (e) { /* behold standard */ }

  try { if ("scrollRestoration" in history) history.scrollRestoration = "manual"; } catch (e) { /* uviktig */ }
  anvendUrl(true);
  // Nettleseren kan selv hoppe til #L… når siden er lastet. Legg rullingen på plass igjen etterpå.
  const startRull = () => {
    const n = tilstand.fra || (tilstand.dekl ? tilstand.dekl.linje : 0);
    if (!n) return;
    const harAdresse = /[?&](symbol|fil)=/.test(location.search) || !!lesLinjer(location.hash);
    rull(n, harAdresse ? "side" : "ingen", false);
  };
  if (document.readyState === "complete") requestAnimationFrame(startRull);
  else addEventListener("load", () => requestAnimationFrame(startRull), { once: true });
})();
