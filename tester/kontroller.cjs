const { execFileSync, spawnSync } = require("node:child_process");
const { deepStrictEqual, strictEqual } = require("node:assert");
const { beregn, ANTALL_REPRESENTANTER } = require("../nettside/beregning.js");
const { readdirSync, existsSync, readFileSync, writeFileSync, unlinkSync } = require("node:fs");
const { join, delimiter } = require("node:path");
const { tmpdir } = require("node:os");
const elan = join(process.env.ELAN_HOME || join(require("node:os").homedir(), ".elan"), "bin");
if (existsSync(elan)) process.env.PATH += delimiter + elan;

for (const fil of readdirSync("nettside").filter(f => f.endsWith(".js"))) {
  execFileSync(process.execPath, ["--check", "nettside/" + fil], { stdio: "inherit" });
}
const python = process.platform === "win32" ? "python" : "python3";
execFileSync(process.execPath, ["kilder/lag_funn.cjs", "--sjekk"], { stdio: "inherit" });
execFileSync(python, ["-I", "kilder/lag_oversikt.py", "--sjekk"], { stdio: "inherit" });
execFileSync(python, ["-I", "kilder/lag_kildeviser.py", "--sjekk"], { stdio: "inherit" });
const kilde = "kilder/grunnloven_lovdata.html";
if (existsSync(kilde)) {
  execFileSync(python, ["-I", "kilder/lag_grunnlovsinventar.py", kilde, "--sjekk"], { stdio: "inherit" });
  const lokalSjekk = spawnSync(python, ["-I", "kilder/sjekk_lovdata.py", "--fil", kilde, "--inventar", "kilder/grunnloven_inventar.json", "--json"], { encoding: "utf8" });
  strictEqual(lokalSjekk.status, 0, `sjekk_lovdata.py feilet mot lokal kilde: ${lokalSjekk.stderr}`);
  const lokalRapport = JSON.parse(lokalSjekk.stdout);
  strictEqual(lokalRapport.endret, false);
  strictEqual(lokalRapport.innhold_endret, false);
  strictEqual(lokalRapport.html_sha256_lik, true);
} else console.log("Lokal Lovdata-kopi mangler. Hopper over kildekontrollen.");

// Milepæl 10: frakoblet test av kilder/sjekk_lovdata.py (virker også på ren klone uten lokal Lovdata-kopi).
{
  const crypto = require("node:crypto");
  const sha256 = s => crypto.createHash("sha256").update(s, "utf8").digest("hex");
  const lagSyntetiskHtml = ({ endretDato = "FOR-2026-11-20-2435 fra 03.11.2026", merknad = "senest stortingsvedtak av 3. november 2026", p1Tekst = "Syntetisk testsetning en. Andre testsetning.", medP2 = true, medP3 = false, medFotnote = false, ekstraKommentar = "" } = {}) =>
    `<!doctype html><html lang="nb"><head><title>Test</title></head><body>${ekstraKommentar}` +
    `<table><tr><td class="metaTitleText"><h1>Kongeriket Norges Grunnlov</h1></td></tr>` +
    `<tr><td id="metaField_dato">LOV-1814-05-17</td></tr>` +
    `<tr><td id="metaField_korttittel">Grunnloven (bokmål) – Grl.</td></tr>` +
    `<tr><td id="metaField_departement">Justis- og beredskapsdepartementet</td></tr>` +
    `<tr><td id="metaField_endret">${endretDato}</td></tr>` +
    `<tr><td id="metaField_rettet">01.07.2021</td></tr>` +
    `<tr><td id="metaField_europeanLegalIdentifier">https://lovdata.no/eli/lov/1814/05/17/0</td></tr></table>` +
    `<a data-target="KAPITTEL_1">A. Om test (§§ 1 - ${medP3 ? "3" : medP2 ? "2" : "1"})</a>` +
    `<div id="documentBody">` +
    `<p data-uid="1" class="morTag_z center avsnitt">${merknad}</p>` +
    `<div data-level="1" data-id="KAPITTEL_1" class="morTag_b kapittel"><h2>A. Om test</h2></div>` +
    `<div data-id="PARAGRAF_1" class="morTag_pz paragraf"><span class=" paragrafValue ">§ 1.</span>` +
    `<p data-uid="10" class="morTag_a avsnitt">${p1Tekst}</p>` +
    (medFotnote ? `<table class="textList fotnote avsnitt liste"><tr><td>Endret ved testvedtak.</td></tr></table>` : "") +
    `</div>` +
    (medP2 ? `<div data-id="PARAGRAF_2" class="morTag_pz paragraf"><span class=" paragrafValue ">§ 2.</span><p data-uid="20" class="morTag_a avsnitt">Andre paragraf uendret.</p></div>` : "") +
    (medP3 ? `<div data-id="PARAGRAF_3" class="morTag_pz paragraf"><span class=" paragrafValue ">§ 3.</span><p data-uid="30" class="morTag_a avsnitt">Ny tredje paragraf.</p></div>` : "") +
    `</div></body></html>`;

  const grunnHtml = lagSyntetiskHtml();
  const grunnInv = {
    skjemaversjon: 2,
    kilde: {
      utgiver: "Lovdata",
      url: "https://lovdata.no/dokument/NL/lov/1814-05-17",
      eli: "https://lovdata.no/eli/lov/1814/05/17/0",
      tittel: "Kongeriket Norges Grunnlov",
      korttittel: "Grunnloven (bokmål) – Grl.",
      maalform: "bokmål",
      dato: "LOV-1814-05-17",
      departement: "Justis- og beredskapsdepartementet",
      sist_endret: "FOR-2026-11-20-2435 fra 03.11.2026",
      rettet: "01.07.2021",
      versjonsmerknad: ["senest stortingsvedtak av 3. november 2026"],
      filnavn: "syntetisk.html",
      bytes: Buffer.byteLength(grunnHtml, "utf8"),
      sha256: sha256(grunnHtml),
      hentet_utc: "2026-12-14T00:00:00Z",
    },
    sammendrag: { kapitler: 1, paragrafer: 2, gjeldende_paragrafer: 2, opphevede_paragrafer: 0, tomme_paragrafer: 0, ledd_totalt: 2, listepunkter_totalt: 0 },
    kapitler: [{ id: "KAPITTEL_1", bokstav: "A", tittel: "Om test", paragrafer: ["1", "2"], antall: 2, fra: "1", til: "2" }],
    paragrafer: [
      {
        id: "1", anker: "PARAGRAF_1", kapittel: "A", status: "gjeldende", ledd: 1, listepunkter: 0, fotnoter: 0,
        tekst_sha256: sha256("Syntetisk testsetning en. Andre testsetning."),
        ledd_liste: [{ nr: 1, listepunkter: 0, punktum: [
          { nr: 1, tekst_sha256: sha256("Syntetisk testsetning en.") },
          { nr: 2, tekst_sha256: sha256("Andre testsetning.") },
        ] }],
      },
      {
        id: "2", anker: "PARAGRAF_2", kapittel: "A", status: "gjeldende", ledd: 1, listepunkter: 0, fotnoter: 0,
        tekst_sha256: sha256("Andre paragraf uendret."),
        ledd_liste: [{ nr: 1, listepunkter: 0, punktum: [
          { nr: 1, tekst_sha256: sha256("Andre paragraf uendret.") },
        ] }],
      },
    ],
  };

  const midlInv = join(tmpdir(), `grunnleanen-lovdata-inv-${process.pid}.json`);
  const midlHtml = join(tmpdir(), `grunnleanen-lovdata-html-${process.pid}.html`);
  const midlMd = join(tmpdir(), `grunnleanen-lovdata-md-${process.pid}.md`);
  writeFileSync(midlInv, JSON.stringify(grunnInv), "utf8");
  try {
    // 1. Uendret HTML -> exit 0
    writeFileSync(midlHtml, grunnHtml, "utf8");
    let res = spawnSync(python, ["-I", "kilder/sjekk_lovdata.py", "--fil", midlHtml, "--inventar", midlInv, "--json"], { encoding: "utf8" });
    strictEqual(res.status, 0, `Uendret syntetisk HTML skulle gitt 0: ${res.stderr}`);
    let rep = JSON.parse(res.stdout);
    strictEqual(rep.endret, false);
    strictEqual(rep.html_sha256_lik, true);

    // 2. Kun HTML-omslag endret -> exit 0 til vanlig, exit 1 med --streng-html
    writeFileSync(midlHtml, lagSyntetiskHtml({ ekstraKommentar: "<!-- ny ressurs-hash -->" }), "utf8");
    res = spawnSync(python, ["-I", "kilder/sjekk_lovdata.py", "--fil", midlHtml, "--inventar", midlInv, "--json"], { encoding: "utf8" });
    strictEqual(res.status, 0);
    rep = JSON.parse(res.stdout);
    strictEqual(rep.endret, false);
    strictEqual(rep.innhold_endret, false);
    strictEqual(rep.html_sha256_lik, false);

    res = spawnSync(python, ["-I", "kilder/sjekk_lovdata.py", "--fil", midlHtml, "--inventar", midlInv, "--streng-html", "--json"], { encoding: "utf8" });
    strictEqual(res.status, 1);
    strictEqual(JSON.parse(res.stdout).endret, true);

    // 3. Simulert tekstendring i § 1 første punktum -> exit 1, ingen lovtekst i utdata (verken JSON, tekst eller stderr)
    const hemmeligTekst = "HEMMELIG_ENDRET_TESTSETNING";
    writeFileSync(midlHtml, lagSyntetiskHtml({ p1Tekst: `${hemmeligTekst}. Andre testsetning.` }), "utf8");
    res = spawnSync(python, ["-I", "kilder/sjekk_lovdata.py", "--fil", midlHtml, "--inventar", midlInv, "--json"], { encoding: "utf8" });
    strictEqual(res.status, 1);
    strictEqual(res.stdout.includes(hemmeligTekst) || res.stderr.includes(hemmeligTekst), false, "sjekk_lovdata.py må aldri skrive ut lovtekst");
    rep = JSON.parse(res.stdout);
    strictEqual(rep.endret, true);
    strictEqual(rep.innhold_endret, true);
    strictEqual(rep.endrede_paragrafer.length, 1);
    strictEqual(rep.endrede_paragrafer[0].id, "1");
    deepStrictEqual(rep.endrede_paragrafer[0].endrede_punktum, ["1:1:1"]);
    const tekstRes = spawnSync(python, ["-I", "kilder/sjekk_lovdata.py", "--fil", midlHtml, "--inventar", midlInv], { encoding: "utf8" });
    strictEqual(tekstRes.status, 1);
    strictEqual(tekstRes.stdout.includes(hemmeligTekst) || tekstRes.stderr.includes(hemmeligTekst), false, "Tekstmodus må aldri skrive ut lovtekst");

    // 4. Simulert fotnoteendring alene i § 1 -> exit 1 med årsak "antall fotnoter"
    writeFileSync(midlHtml, lagSyntetiskHtml({ medFotnote: true }), "utf8");
    res = spawnSync(python, ["-I", "kilder/sjekk_lovdata.py", "--fil", midlHtml, "--inventar", midlInv, "--json"], { encoding: "utf8" });
    strictEqual(res.status, 1);
    rep = JSON.parse(res.stdout);
    strictEqual(rep.endrede_paragrafer.length, 1);
    strictEqual(rep.endrede_paragrafer[0].grunner.includes("antall fotnoter"), true);

    // 5. Simulert ny paragraf (§ 3), fjernet paragraf (§ 2) og ny Lovdata-versjon + Markdown-oppsummering
    writeFileSync(midlHtml, lagSyntetiskHtml({
      endretDato: "FOR-2027-01-15-99 fra 15.01.2027",
      merknad: "senest stortingsvedtak av 15. januar 2027",
      medP2: false,
      medP3: true,
    }), "utf8");
    if (existsSync(midlMd)) unlinkSync(midlMd);
    res = spawnSync(python, ["-I", "kilder/sjekk_lovdata.py", "--fil", midlHtml, "--inventar", midlInv, "--json", "--oppsummering", midlMd], { encoding: "utf8" });
    strictEqual(res.status, 1);
    rep = JSON.parse(res.stdout);
    deepStrictEqual(rep.lagt_til_paragrafer, ["3"]);
    deepStrictEqual(rep.fjernet_paragrafer, ["2"]);
    deepStrictEqual(rep.metadata_endringer.map(m => m.felt), ["sist_endret", "versjonsmerknad"]);
    const md = readFileSync(midlMd, "utf8");
    strictEqual(md.includes("§ 3") && md.includes("§ 2") && md.includes("FOR-2027-01-15-99"), true);
    strictEqual(md.includes("Ny tredje paragraf") || md.includes("Andre paragraf uendret"), false, "Oppsummeringen må aldri inneholde lovtekst");

    // 6. Ødelagt HTML uten documentBody -> exit 2 og feilnotat i --oppsummering
    writeFileSync(midlHtml, "<html><body>Feilside</body></html>", "utf8");
    if (existsSync(midlMd)) unlinkSync(midlMd);
    res = spawnSync(python, ["-I", "kilder/sjekk_lovdata.py", "--fil", midlHtml, "--inventar", midlInv, "--oppsummering", midlMd], { encoding: "utf8" });
    strictEqual(res.status, 2);
    strictEqual(readFileSync(midlMd, "utf8").includes("teknisk feil"), true);

    // 7. Tom documentBody uten paragrafer -> exit 2
    writeFileSync(midlHtml, '<html><body><div id="documentBody"></div></body></html>', "utf8");
    res = spawnSync(python, ["-I", "kilder/sjekk_lovdata.py", "--fil", midlHtml, "--inventar", midlInv], { encoding: "utf8" });
    strictEqual(res.status, 2);

    // 8. Ikke-HTTPS-adresse i --url avvises -> exit 2 (uten nettverkskall)
    res = spawnSync(python, ["-I", "kilder/sjekk_lovdata.py", "--url", "http://127.0.0.1:9/", "--inventar", midlInv], { encoding: "utf8" });
    strictEqual(res.status, 2);
  } finally {
    for (const f of [midlInv, midlHtml, midlMd]) {
      if (existsSync(f)) unlinkSync(f);
    }
  }
  console.log("Lovdata-overvåkning (sjekk_lovdata.py) kontrollert frakoblet i 8 tilfeller (uendret, HTML-omslag, punktumendring, fotnote, struktur/versjon og 3 feilveier).");
}

const kjør = (...args) => execFileSync("lake", args, { stdio: ["ignore", "pipe", "inherit"], encoding: "utf8", maxBuffer: 16 * 1024 * 1024 });
execFileSync("lake", ["build"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/StortingOgRiksrett.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Oppmote.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Valgkrav.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Regelvern.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Samspill.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/TreRegler.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Valgoppgjor.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Livlighet.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Vranglaas.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Kjerne.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Konsistenskart.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Lovlag.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Dokument12.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Krise.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Rettighetssamspill.lean"], { stdio: "inherit" });
execFileSync("lake", ["env", "lean", "tester/Saksnotat.lean"], { stdio: "inherit" });
const data = {};
require("node:vm").runInNewContext(readFileSync("nettside/data.js", "utf8"), data);
const deklarasjoner = new Map();
const liveDeklRanges = new Map();
let punktumLinje = null;
for (const rad of kjør("env", "lean", "tester/Dekning.lean").trim().split(/\r?\n/)) {
  if (rad.startsWith("punktumdekning\t")) {
    punktumLinje = rad.split("\t").slice(1).map(Number);
    continue;
  }
  if (rad.startsWith("dekl\t")) {
    const [, modul, navn, slag, start, linje, slutt, ax = ""] = rad.split("\t");
    liveDeklRanges.set(navn, {
      modul, slag, start: Number(start), linje: Number(linje), slutt: Number(slutt),
      aksiomer: ax ? ax.split(",").filter(Boolean).sort() : [],
    });
    continue;
  }
  const [modul, navn, type, brukt = ""] = rad.split("\t");
  deklarasjoner.set(modul + "/" + navn, { type, brukt: brukt.split(",") });
}
strictEqual(Array.isArray(punktumLinje) && punktumLinje.length === 4, true, "Dekning.lean skrev ikke punktumdekning");
const inventar = JSON.parse(readFileSync("kilder/grunnloven_inventar.json", "utf8"));
strictEqual(inventar.skjemaversjon, 2, "Inventaret må ha skjemaversjon 2");
const [pktTot, pktM, pktL, pktS] = punktumLinje;
strictEqual(pktTot, inventar.sammendrag.punktum_totalt);
strictEqual(pktM, inventar.sammendrag.punktum_modellert);
strictEqual(pktL, inventar.sammendrag.punktum_lov);
strictEqual(pktS, inventar.sammendrag.punktum_standard);
strictEqual(pktM + pktL + pktS, pktTot);
strictEqual(data.GRUNNLOV_DATA.sammendrag.punktum_totalt, pktTot);
strictEqual(data.GRUNNLOV_DATA.sammendrag.punktum_modellert, pktM);
strictEqual(data.GRUNNLOV_DATA.sammendrag.punktum_lov, pktL);
strictEqual(data.GRUNNLOV_DATA.sammendrag.punktum_standard, pktS);

// Negative tester for Dekning.lean: må feile ved manglende status og ved ukjent Lean-navn.
for (const [navn, endre] of [
  ["mangler-status", inv => { delete inv.paragrafer.find(p => p.id === "1").ledd_liste[0].punktum[0].status; }],
  ["ukjent-lean", inv => { inv.paragrafer.find(p => p.id === "1").ledd_liste[0].punktum[0].teorem = "Grunnloven.Riket.finnesIkke"; }],
]) {
  const kopi = structuredClone(inventar);
  endre(kopi);
  const midl = join(tmpdir(), `grunnleanen-dekning-${navn}-${process.pid}.json`);
  writeFileSync(midl, JSON.stringify(kopi), "utf8");
  try {
    const res = spawnSync("lake", ["env", "lean", "tester/Dekning.lean"], {
      env: { ...process.env, GRUNNLEANEN_INVENTAR: midl },
      encoding: "utf8",
    });
    strictEqual(res.status !== 0, true, `Dekning.lean skulle feilet for ${navn}`);
  } finally {
    unlinkSync(midl);
  }
}

let bevisAntall = 0;
for (const [id, [, , fil, regel, bevis]] of Object.entries(data.GRUNNLOV_DATA.modeller)) {
  const modul = "Grunnloven." + fil.split("/").pop().replace(/\.lean$/, "");
  const rom = modul === "Grunnloven.Grunnlovsendring" ? "Grunnloven" : modul.replace(".Statsraad", ".Statsråd");
  const nøkkel = modul + "/" + rom + ".";
  strictEqual(deklarasjoner.get(nøkkel + regel)?.type, "def", "§ " + id + " mangler " + regel);
  if (bevis) {
    strictEqual(deklarasjoner.get(nøkkel + bevis)?.type, "bevis", "§ " + id + " mangler " + bevis);
    // Følg definisjoner i samme modul fra teoremets utsagn, ikke fra beviskoden.
    const brukt = new Set(deklarasjoner.get(nøkkel + bevis).brukt);
    for (const navn of brukt) {
      const d = deklarasjoner.get(modul + "/" + navn);
      if (d?.type === "def") for (const n of d.brukt) brukt.add(n);
    }
    strictEqual(brukt.has(rom + "." + regel), true, `§ ${id}: ${bevis} viser ikke til ${regel}`);
    bevisAntall++;
  }
}
console.log(`Lean-referanser kontrollert for ${Object.keys(data.GRUNNLOV_DATA.modeller).length} paragrafer, ${bevisAntall} med valgt bevis.`);
console.log(`Ledd- og punktumdekning kontrollert: ${pktTot} punktum (${pktM} modellert, ${pktL} delegert til lov, ${pktS} åpen standard), inkl. 2 negative porttester.`);

// Milepæl 6: kontroller alle sporbare bevisvisninger i nettside/bevisspor.js mot Lean-miljøet.
const navnTilDekl = new Map();
for (const [k, v] of deklarasjoner.entries()) {
  const slash = k.indexOf("/");
  navnTilDekl.set(k.slice(slash + 1), v);
}
const { BEVISSPOR } = require("../nettside/bevisspor.js");
const BEVIS_INDEKS = require("../nettside/bevis-indeks.js");
const LEAN_KILDER = require("../nettside/lean-kilder.js");
const leanIndeksJson = JSON.parse(readFileSync("kilder/lean_indeks.json", "utf8"));
strictEqual(leanIndeksJson.skjemaversjon, 1, "lean_indeks.json må ha skjemaversjon 1");
strictEqual(LEAN_KILDER.filer.length, leanIndeksJson.filer.length);

// Milepæl 9: verifiser at kilder/lean_indeks.json og nettside/bevis-indeks.js samsvarer
// med direkte DeclarationRanges og collectAxioms fra tester/Dekning.lean.
let kildeDeklAntall = 0;
for (const f of leanIndeksJson.filer) {
  for (const d of f.dekl) {
    const live = liveDeklRanges.get(d.navn);
    strictEqual(Boolean(live), true, `lean_indeks.json har ukjent symbol: ${d.navn}`);
    strictEqual(d.slag, live.slag, `Slag avviker for ${d.navn}`);
    strictEqual(d.start, live.start, `Startlinje avviker for ${d.navn}`);
    strictEqual(d.linje, live.linje, `Linjenummer avviker for ${d.navn}`);
    strictEqual(d.slutt, live.slutt, `Sluttlinje avviker for ${d.navn}`);
    deepStrictEqual([...d.aksiomer].sort(), live.aksiomer, `Aksiomer avviker for ${d.navn}`);
    const b = BEVIS_INDEKS.symboler[d.navn];
    strictEqual(Array.isArray(b), true, `bevis-indeks.js mangler ${d.navn}`);
    strictEqual(b[0], f.sti);
    strictEqual(b[1], d.linje);
    strictEqual(b[2], d.slutt);
    kildeDeklAntall++;
  }
}
console.log(`Lean-kildeviser kontrollert: ${leanIndeksJson.filer.length} filer og ${kildeDeklAntall} deklarasjoner stemmer med Lean DeclarationRanges og collectAxioms.`);

let sporAntall = 0;
let sporTeoremAntall = 0;
for (const [id, s] of Object.entries(BEVISSPOR)) {
  const filSti = s.fil.replace(/^\.\.\//, "");
  strictEqual(existsSync(filSti), true, `Bevisspor ${id}: fil mangler (${filSti})`);
  strictEqual(navnTilDekl.get(s.definisjon)?.type, "def", `Bevisspor ${id}: ukjent definisjon ${s.definisjon}`);
  strictEqual(Boolean(BEVIS_INDEKS.symboler[s.definisjon]), true, `Bevisspor ${id}: definisjon mangler i bevis-indeks.js (${s.definisjon})`);
  strictEqual(navnTilDekl.get(s.teorem)?.type, "bevis", `Bevisspor ${id}: ukjent teorem ${s.teorem}`);
  strictEqual(Boolean(BEVIS_INDEKS.symboler[s.teorem]), true, `Bevisspor ${id}: teorem mangler i bevis-indeks.js (${s.teorem})`);
  sporTeoremAntall++;
  for (const ekstra of s.ekstraTeoremer || []) {
    strictEqual(navnTilDekl.get(ekstra)?.type, "bevis", `Bevisspor ${id}: ukjent ekstra teorem ${ekstra}`);
    strictEqual(Boolean(BEVIS_INDEKS.symboler[ekstra]), true, `Bevisspor ${id}: ekstra teorem mangler i bevis-indeks.js (${ekstra})`);
    sporTeoremAntall++;
  }
  strictEqual(Array.isArray(s.forutsetninger) && s.forutsetninger.length > 0, true, `Bevisspor ${id}: mangler forutsetninger`);
  if (s.tolkning) strictEqual(existsSync(s.tolkning.split("#")[0].replace(/^\.\.\//, "")), true, `Bevisspor ${id}: mangler tolkning`);
  if (s.rettskilder) strictEqual(existsSync(s.rettskilder.split("#")[0].replace(/^\.\.\//, "")), true, `Bevisspor ${id}: mangler rettskilder`);
  sporAntall++;
}
console.log(`Bevisspor kontrollert: ${sporAntall} sporbare visninger (${sporTeoremAntall} teoremreferanser) stemmer med Lean uten egne aksiomer.`);

const rader = kjør("env", "lean", "--run", "tester/Stemmer.lean").trim().split(/\r?\n/);
strictEqual(ANTALL_REPRESENTANTER, 169);
let antall = 0;
for (let t = 0; t <= ANTALL_REPRESENTANTER; t++) {
  for (let j = 0; j <= t; j++) {
    const svar = beregn(t, j);
    deepStrictEqual(rader[antall++], [t, j, svar.vedtaksført, svar.flertall].join(","));
  }
}
strictEqual(antall, rader.length);
console.log(`Simulatoren og Lean er enige i alle ${antall} tilfeller.`);

const { vurderLov } = require("../nettside/lovregler.js");
const utfall = kjør("env", "lean", "--run", "tester/Lovgang.lean").trim().split(/\r?\n/);
const valg = [false, true];
const felt = {
  forslagsrett: valg, førsteVedtak: valg, dager: [2, 3], andre: ["ja", "merknader"],
  dagerTilTredje: [2, 3], tredje: valg, nesteValg: valg, mellom: [1, 2],
  uendret: valg, avvik: valg, begjæring: valg, svar: ["ja", "nei", "venter"], avsluttet: valg
};
const saker = Object.entries(felt).reduce((saker, [navn, verdier]) =>
  saker.flatMap(sak => verdier.map(verdi => ({ ...sak, [navn]: verdi }))), [{}]);
strictEqual(utfall.length, saker.length);
strictEqual(new Set(utfall).size, 9);
saker.forEach((sak, i) => strictEqual(vurderLov(sak), utfall[i], JSON.stringify(sak)));
console.log(`Alle ${saker.length} lovsaker stemmer med Lean. Alle ni utfall er prøvd.`);

const { vurderRåd } = require("../nettside/statsregler.js");
const fasit = kjør("env", "lean", "--run", "tester/Statsraad.lean").trim().split(/\r?\n/);
let rad = 0;
function sjekkRåd(sak, ...felt) {
  const svar = vurderRåd(sak);
  strictEqual(felt.map(f => String(svar[f])).join(","), fasit[rad++], JSON.stringify(sak));
}
for (let medlemmer = 1; medlemmer <= 40; medlemmer++) {
  for (let møtt = 0; møtt <= medlemmer; møtt++) {
    for (const lovlig of valg)
      sjekkRåd({ medlemmer, møtt, lovlig }, "størrelse", "møtepliktOppfylt", "beslutningsdyktig", "måKonstituere");
  }
}
for (const mistillit of ["ingen", "egen", "annen", "samlet"])
  for (const søkt of valg)
    for (const fratrådt of valg)
      for (const nødvendig of valg)
        sjekkRåd({ mistillit, søkt, fratrådt, nødvendig }, "måSøke", "måInnvilge", "driftTillatt");
for (const kommando of valg)
  for (const statsminister of valg)
    for (const signert of ["ingen", "statsminister", "første", "foredragende", "annen"])
      sjekkRåd({ kommando, statsminister, signert }, "rettSignatur", "kontrasignert");
strictEqual(rad, fasit.length);
console.log(`Alle ${rad} deltilfeller for statsrådet stemmer med Lean.`);

const { søsken, taper, regent, regented } = require("../nettside/arvregler.js");
const arv = kjør("env", "lean", "--run", "tester/Arv.lean").trim().split(/\r?\n/);
let i = 0;
const år = [1969, 1970, 1971, 1972, 1989, 1990, 1991, 2026];
for (const a of år) for (const b of år) {
  if (a > b) continue;
  for (const m of valg) for (const n of valg)
    deepStrictEqual(søsken(a, m, b, n), JSON.parse(arv[i++]), JSON.stringify({a, m, b, n}));
}
for (const g of valg) for (const k of valg) for (const s of valg)
  for (let stemmer = 1; stemmer <= 169; stemmer++)
    for (let ja = 0; ja <= stemmer; ja++)
      strictEqual(taper(g, k, s, ja, stemmer), JSON.parse(arv[i++]), JSON.stringify({g, k, s, ja, stemmer}));
const aldre = [17, 18, 19];
for (const utenlands of valg) for (const iFelt of valg) for (const syk of valg)
  for (const nærmestKan of valg) for (const barnErNeste of valg) for (const barnKan of valg)
    for (const alder of aldre) for (const barnAlder of aldre) {
      const sak = {utenlands, iFelt, syk, nærmestKan, barnErNeste, barnKan, alder, barnAlder};
      strictEqual(regent(sak), arv[i++], JSON.stringify(sak));
    }
for (const utøver of ["kongen", "nærmeste", "barnet", "statsrådet"])
  for (const avlagt of valg) for (const samlet of valg)
    strictEqual(regented(utøver, avlagt, samlet), arv[i++], JSON.stringify({utøver, avlagt, samlet}));
strictEqual(i, arv.length);
console.log(`Alle ${i} tilfeller for arv og regentskap stemmer med Lean.`);

const { stemmerett, kvalifisert, fordel } = require("../nettside/valgregler.js");
const valgfasit = kjør("env", "lean", "--run", "tester/Valg.lean").trim().split(/\r?\n/);
let linje = 0;
for (const norsk of valg) for (const år of [2006, 2007, 2008])
  for (const ute of valg) for (const lov of valg)
    strictEqual(stemmerett(norsk, år, 2025, ute, lov), JSON.parse(valgfasit[linje++]));
for (const registrert of valg) for (const alle of valg)
  for (let t = 1; t <= 100; t++) for (let s = 0; s <= t; s++)
    strictEqual(kvalifisert(registrert, alle, s, t), JSON.parse(valgfasit[linje++]));
const rettigheter = linje;
const tall = [0, 1, 7, 15, 10000000];
for (const a of tall) for (const b of tall) for (const c of tall) for (const d of tall) {
  if (a + b + c + d === 0) continue;
  for (const lodd of [[0,1,2,3], [3,2,1,0]]) {
    const { runder, mandater } = fordel([a,b,c,d], 30, lodd);
    const forventet = valgfasit[linje++];
    strictEqual(runder.map(r => r.vinner).join(""), forventet, JSON.stringify({a,b,c,d,lodd}));
    deepStrictEqual(mandater, [0,1,2,3].map(p => forventet.split(String(p)).length - 1));
  }
}
strictEqual(linje, valgfasit.length);
strictEqual(fordel([15,7,0,0], 3, [3,2,1,0]).runder[1].grunn, "stemmetall");
strictEqual(fordel([1,1,1,1], 3, [3,2,1,0]).runder[0].grunn, "lodd");
strictEqual(kvalifisert(true, true, 119999, 3000000), false);
strictEqual(kvalifisert(true, true, 120000, 3000000), true);
strictEqual(fordel([45000,32000,19400,3600], 20, [0,1,2,3]).mandater[3], 1);
console.log(`Valg: ${rettigheter} vilkårstester og ${linje - rettigheter} fordelinger à 30 mandater stemmer med Lean.`);

const { vurderRett } = require("../nettside/rettsregler.js");
const utprøving = kjør("env", "lean", "--run", "tester/Rettigheter.lean").trim().split(/\r?\n/);
const temaer = {
  frihet: ["hjemmel", "fremgang", "nødvendig", "forholdsmessig", "prøving"],
  lukking: ["uavhengig", "upartisk", "rimeligTid", "rettferdig", "privatliv", "allment"],
  ytring: ["hjemmel", "klar", "tungtveiende", "forsvarlig"],
  tilbakevirkning: ["tilbakevirkning"]
};
let prøve = 0;
for (const [tema, navn] of Object.entries(temaer)) {
  const skjemaer = navn.reduce((xs, f) => xs.flatMap(s =>
    ["ja", "nei", "ukjent"].map(v => ({...s, [f]: v}))), [{}]);
  for (const skjema of skjemaer) {
    const r = vurderRett(tema, skjema);
    strictEqual(r.status, utprøving[prøve++], JSON.stringify(skjema));
    for (const f of r.uavklart) strictEqual(skjema[f], "ukjent");
    for (const f of r.mangler) strictEqual(skjema[f], tema === "tilbakevirkning" ? "ja" : "nei");
  }
}
strictEqual(prøve, utprøving.length);
strictEqual(prøve, 1056);
deepStrictEqual(vurderRett("lukking", {privatliv: "ja"}).uavklart, temaer.lukking.slice(0,4));
deepStrictEqual(vurderRett("lukking", {privatliv: "nei", allment: "nei"}).mangler, ["privatliv", "allment"]);
console.log(`Alle ${prøve} svarmønstre for menneskerettigheter stemmer med Lean.`);

// Milepæl 11: saksnotat om § 97. Kildesitater, lagring og gjenåpning, Lean-orakel og frakoblet notat.
{
  const crypto = require("node:crypto");
  const Sakdata = require("../nettside/sakdata.js");
  const Saksregler = require("../nettside/saksregler.js");
  const { KILDE, AVSNITT, MOMENTER, NORMER, EKSEMPEL, VARIANT } = Sakdata;
  const pdf = readFileSync("kilder/rettspraksis/sak2015-1740.pdf");
  strictEqual(crypto.createHash("sha256").update(pdf).digest("hex"), KILDE.sha256, "Lokal kopi av HR-2016-389-A er endret");
  const norm = s => s.replace(/\s+/g, " ");
  const kildetekst = norm(readFileSync("kilder/rettspraksis/sak2015-1740.txt", "utf8"));
  strictEqual(kildetekst.includes("HR-2016-00389-A, (sak nr. 2015/1740)"), true);
  const avsnittStart = n => kildetekst.indexOf(` (${n}) `) >= 0 ? kildetekst.indexOf(` (${n}) `) : kildetekst.indexOf(`(${n}) `);
  for (const [nøkkel, a] of Object.entries(AVSNITT)) {
    const nr = a.avsnitt || Number(nøkkel);
    strictEqual(Number.isInteger(nr), true, `Avsnitt ${nøkkel} mangler heltallsnummer`);
    const start = avsnittStart(nr), slutt = avsnittStart(nr + 1);
    strictEqual(start >= 0 && slutt > start, true, `Fant ikke avsnitt ${nr} i kilden`);
    const pos = kildetekst.indexOf(norm(a.sitat), start);
    strictEqual(pos >= start && pos < slutt, true, `Sitatet tilskrevet avsnitt ${nr} står ikke der: ${a.sitat}`);
  }
  for (const m of MOMENTER) {
    strictEqual(m.alternativer.some(a => a.id === m.referanse), true, `Moment ${m.id}: ukjent referanse`);
    for (const a of m.alternativer) strictEqual(["for", "mot", "nøytral"].includes(a.retning), true);
    for (const k of [...m.referanseAvsnitt, ...m.for.avsnitt, ...m.mot.avsnitt])
      strictEqual(Boolean(AVSNITT[k]), true, `Moment ${m.id} viser til avsnitt ${k} uten utdrag`);
  }
  for (const n of NORMER) for (const k of n.avsnitt) strictEqual(Boolean(AVSNITT[k]), true);
  for (const nr of [64, 65, 66, 67]) strictEqual(Boolean(AVSNITT[nr]), true, `Avsnitt ${nr} mangler`);
  for (const b of EKSEMPEL.belegg) if (!/^https?:/.test(b.lenke))
    strictEqual(existsSync(b.lenke.replace(/^\.\.\//, "")), true, `Belegg ${b.id} mangler fil`);

  // Speiler Lean: seks kombinasjoner.
  deepStrictEqual(Saksregler.alleKombinasjoner().map(k => [k.vurdering, k.sakReist, k.plikt, k.utfall].join(",")), [
    "ja,true,true,nei", "ja,false,false,nei", "nei,true,true,ja", "nei,false,false,ja", "ukjent,true,true,ukjent", "ukjent,false,false,ukjent"]);

  // Saker til prøving: eksempel, variant, ny sak, alle vurderinger og hvert endret premiss.
  const kopi = x => JSON.parse(JSON.stringify(x));
  const saker = [["eksempel", EKSEMPEL], ["variant", VARIANT], ["ny", Saksregler.nySak()]];
  for (const v of ["ja", "nei", "ukjent"]) saker.push([`vurdering-${v}`, { ...kopi(EKSEMPEL), vurdering: v, sakReist: v === "ja" }]);
  for (const m of MOMENTER) for (const verdi of [...m.alternativer.map(a => a.id), "ukjent"]) {
    if (verdi === m.referanse) continue;
    const s = kopi(EKSEMPEL);
    s.momenter[m.id] = { verdi, status: verdi === "ukjent" ? "ukjent" : "dokumentert", merknad: "", belegg: [] };
    saker.push([`premiss-${m.id}-${verdi}`, s, [m.id]]);
  }
  const mappe = join(tmpdir(), `grunnleanen-sak-${process.pid}`);
  require("node:fs").mkdirSync(mappe, { recursive: true });
  try {
    const refFil = join(mappe, "referanse.json");
    writeFileSync(refFil, JSON.stringify({ momenter: MOMENTER.map(m => ({ id: m.id, referanse: m.referanse })) }));
    const gjenåpnet = [], filer = [];
    saker.forEach(([navn, s], i) => {
      const første = join(mappe, `${i}-lagret.json`);
      writeFileSync(første, Saksregler.tilJson(s), "utf8");
      const r = Saksregler.fraJson(readFileSync(første, "utf8"), Sakdata);
      deepStrictEqual(r.feil, [], navn);
      deepStrictEqual(r.sak, Saksregler.rens(kopi(s), Sakdata).sak, `${navn} endret seg ved lagring`);
      const andre = join(mappe, `${i}-gjenåpnet.json`);
      writeFileSync(andre, Saksregler.tilJson(r.sak), "utf8");
      strictEqual(readFileSync(andre, "utf8"), readFileSync(første, "utf8"), `${navn}: ny lagring gir annen fil`);
      gjenåpnet.push(r.sak);
      filer.push(andre);
    });
    const fasit = execFileSync("lake", ["env", "lean", "--run", "tester/Saksnotat.lean", refFil, ...filer], {
      encoding: "utf8", stdio: ["ignore", "pipe", "inherit"] }).trim().split(/\r?\n/);
    strictEqual(fasit.length, saker.length);
    saker.forEach(([navn, , ventet], i) => {
      const s = gjenåpnet[i];
      const [medSak, utenSak] = Saksregler.utfallForSak(s);
      const linje = [s.vurdering, `${medSak.plikt ? "ja" : "nei"},${medSak.utfall}`, `${utenSak.plikt ? "ja" : "nei"},${utenSak.utfall}`,
        Saksregler.forskjeller(s, Sakdata).join(",")].join("|");
      strictEqual(linje, fasit[i], `${navn}: JavaScript og Lean er uenige`);
      if (ventet) deepStrictEqual(Saksregler.forskjeller(s, Sakdata), ventet, `${navn}: endret premiss ikke funnet`);
    });
    strictEqual(fasit[0], "nei|ja,ja|nei,ja|");
    strictEqual(fasit[1], "ukjent|ja,ukjent|nei,ukjent|varsel");
    console.log(`Saksnotat: ${saker.length} saker lagret, gjenåpnet og prøvd mot Lean. Eksempelsaken og den ukjente varianten gir forventet utfall.`);
  } finally {
    require("node:fs").rmSync(mappe, { recursive: true, force: true });
  }

  // Feil i saksfiler avvises eller renses.
  strictEqual(Saksregler.fraJson("{", Sakdata).sak, null);
  strictEqual(Saksregler.fraJson(JSON.stringify({ skjema: "annet", versjon: 1 }), Sakdata).sak, null);
  strictEqual(Saksregler.fraJson(JSON.stringify({ ...EKSEMPEL, versjon: 2 }), Sakdata).sak, null);
  const skitten = Saksregler.fraJson(JSON.stringify({ ...kopi(EKSEMPEL), vurdering: "kanskje", norm: "x",
    momenter: { element: { verdi: "tull", status: "dokumentert" } }, hendelser: [{ dato: "i går", tekst: 3, status: "?", belegg: ["b1", "b99"] }] }), Sakdata).sak;
  strictEqual(skitten.vurdering, "ukjent");
  strictEqual(skitten.norm, "ukjent");
  deepStrictEqual(skitten.momenter.element, { verdi: "ukjent", status: "ukjent", merknad: "", belegg: [] });
  deepStrictEqual(skitten.hendelser[0], { id: "h1", dato: "", tekst: "", status: "ukjent", belegg: ["b1"] });

  // Frakoblet saksnotat: ingen skript eller eksterne stiler, alle deler og interne lenker på plass.
  for (const [s, annen] of [[EKSEMPEL, null], [VARIANT, EKSEMPEL], [Saksregler.nySak(), EKSEMPEL]]) {
    const html = Saksregler.lagNotat(s, Sakdata, { dato: "2026-12-19", sammenlign: annen });
    strictEqual(/<script|<link|<iframe|<img|@import|src=/i.test(html), false, "Notatet laster eksterne ressurser");
    for (const del of ["Problemstilling", "Tidslinje", "Rettskilde", "Normvalg", "Momenter og forskjeller", "Argumenter",
      "Vurdering og betinget konklusjon", "Modell, teoremer og premisser", "Åpne spørsmål", "Belegg", "Domsavsnitt som er brukt",
      "Formelt bevist", "Rettskildestøttet", "Tolkningsavhengig", "Uavklart", KILDE.sha256, "Grunnloven/Saksnotat.lean", "Lean 4.36.0"])
      strictEqual(html.includes(del), true, `Notatet mangler «${del}»`);
    for (const t of Saksregler.MODELL.teoremer) strictEqual(html.includes(t.navn), true);
    const ider = new Set([...html.matchAll(/ id="([^"]+)"/g)].map(x => x[1]));
    for (const [, mål] of html.matchAll(/href=['"]#([^'"]+)['"]/g)) strictEqual(ider.has(mål), true, `Notatet lenker til #${mål}, som mangler`);
    for (const b of s.belegg) strictEqual(ider.has(`belegg-${b.id}`), true);
  }
  const variantNotat = Saksregler.lagNotat(VARIANT, Sakdata, { dato: "2026-12-19", sammenlign: EKSEMPEL });
  strictEqual(variantNotat.includes("<b>Endret</b>"), true);
  strictEqual(/href="/.test(Saksregler.lagNotat.toString()), false, "lag_nettpakke.py tolker href=\" i JavaScript som filsti");
  strictEqual((variantNotat.match(/<b>Endret<\/b>/g) || []).length, 1, "Varianten skal ha nøyaktig ett endret moment");
  console.log("Saksnotatet eksporteres frakoblet med kilder, forutsetninger, åpne spørsmål og lenker til bevis.");
}

const { vurderEndring } = require("../nettside/selvregler.js");
const endringer = kjør("env", "lean", "--run", "tester/Selvendring.lean").trim().split(/\r?\n/);
let nr = 0;
for (const streng of valg)
  for (const senk of valg)
    for (const [t,j] of [[0,0],[112,112],[113,56],[113,57],[113,75],[113,76],
      [113,114],[114,57],[114,58],[169,112],[169,113],[170,170]])
      for (const tid of [[1,3,2,1],[2,1,3,1],[2,2,3,1],[2,3,3,3],[2,4,3,1],
        [2,2,2,1],[2,2,4,1],[2,2,3,4],[3,1,4,1],[2,0,3,1],[2,2,3,0]])
        for (const a of valg)
          for (const b of valg)
            for (const c of valg) {
              const args = [streng, senk, t, j, tid, a, b, c];
              strictEqual(String(vurderEndring(...args).tillatt), endringer[nr++], JSON.stringify(args));
            }
strictEqual(nr, endringer.length);
console.log(`Selvendring: alle ${nr} tilfeller stemmer med Lean.`);

const { fordelDistrikter, beregnLandsvalg } = require("../nettside/landsvalgregler.js");
const { VALGDISTRIKTER, LANDSVALG_SCENARIOER } = require("../nettside/landsvalg-data.js");
const seter2025 = VALGDISTRIKTER.map(d => d.seter);
deepStrictEqual(fordelDistrikter(VALGDISTRIKTER).seter, seter2025);

const distriktTilfeller = [
  VALGDISTRIKTER,
  Array.from({ length: 19 }, (_, k) => k < 18 ? { innbyggere: 1000000, km2: 1000 } : { innbyggere: 100, km2: 1 }),
  Array.from({ length: 19 }, (_, k) => k < 15 ? { innbyggere: 1000000, km2: 1000 } : k < 17 ? { innbyggere: 50000, km2: 10 } : { innbyggere: 10, km2: 1 }),
];

const lagLik = (n, reg = true, alle = true) => ({ registrert: reg, alleDistrikter: alle, stemmer: Array(19).fill(n) });
const byttK = (liste, k, v) => liste.map((x, i) => i === k ? v : x);

const valgdataJson = JSON.parse(readFileSync("kilder/valgdata_2009_2025.json", "utf8"));
strictEqual(valgdataJson.skjemaversjon, 2, "valgdata_2009_2025.json må ha skjemaversjon 2");
for (const aar of ["2009", "2013", "2017", "2021", "2025"]) {
  const v = valgdataJson.valg[aar];
  const sc = LANDSVALG_SCENARIOER.find(s => s.id === "stortingsvalg-" + aar);
  strictEqual(Boolean(sc && sc.offisiell), true, `Mangler offisielt scenario for ${aar}`);
  deepStrictEqual(sc.distriktSeter, v.distriktSeter);
  strictEqual(sc.partier.length, v.partier.length);
  const res = beregnLandsvalg({ distriktSeter: v.distriktSeter, partier: sc.partier });
  strictEqual(res.status, "ok");
  deepStrictEqual(res.direktePerParti, v.offisielt.direktePerParti);
  deepStrictEqual(res.utjevningskvoter, v.offisielt.utjevningskvoter);
  deepStrictEqual(res.totaltPerParti, v.offisielt.totaltPerParti);
  deepStrictEqual(res.utjevningPerDistrikt.map(u => u.parti), v.offisielt.utjevningPerDistrikt);
  strictEqual(res.omregninger.length, v.offisielt.omregningsrunder);
}

const sperreTilfeller = [];
for (const aar of ["2009", "2013", "2017", "2021", "2025"]) {
  const sc = LANDSVALG_SCENARIOER.find(s => s.id === "stortingsvalg-" + aar);
  for (let sp = 20; sp <= 60; sp++) {
    sperreTilfeller.push({ sperrePromille: sp, distriktSeter: sc.distriktSeter, partier: sc.partier });
  }
}
for (const [id, grenser] of [["ett-parti", [39, 40, 41, 50]], ["motstrid-26", [30, 38, 39, 40]]]) {
  const sc = LANDSVALG_SCENARIOER.find(s => s.id === id);
  for (const sp of grenser) {
    sperreTilfeller.push({ sperrePromille: sp, distriktSeter: sc.distriktSeter || seter2025, partier: sc.partier });
  }
}

const landsvalgTilfeller = [
  ...LANDSVALG_SCENARIOER.map(s => ({ distriktSeter: s.distriktSeter || seter2025, partier: s.partier })),
  { distriktSeter: seter2025, partier: LANDSVALG_SCENARIOER.find(s => s.id === "normalt").partier, lodd: [...Array(LANDSVALG_SCENARIOER.find(s => s.id === "normalt").partier.length).keys()].reverse() },
  { distriktSeter: seter2025, partier: LANDSVALG_SCENARIOER.find(s => s.id === "omregning").partier, lodd: [...Array(LANDSVALG_SCENARIOER.find(s => s.id === "omregning").partier.length).keys()].reverse() },
  // Flere runder med omregning etter § 11-7 femte ledd
  {
    distriktSeter: seter2025,
    partier: [
      lagLik(1000),
      lagLik(900),
      { registrert: true, alleDistrikter: true, stemmer: Array.from({ length: 19 }, (_, k) => k === 1 || k === 2 ? 12000 : 10) },
      { registrert: true, alleDistrikter: true, stemmer: Array.from({ length: 19 }, (_, k) => k === 16 ? 8000 : 200) },
    ],
  },
  // Lik vektet restkvotient og loddrekkefølge i begge retninger, samt tomt distrikt
  ...[false, true].map(omvendt => ({
    distriktSeter: seter2025,
    partier: [
      { registrert: true, alleDistrikter: true, stemmer: byttK(Array(19).fill(200), 18, 0) },
      { registrert: true, alleDistrikter: true, stemmer: byttK(Array(19).fill(200), 18, 0) },
      { registrert: true, alleDistrikter: true, stemmer: byttK(Array(19).fill(400), 18, 0) },
    ],
    lodd: omvendt ? [2, 1, 0] : [0, 1, 2],
  })),
  // Lik vektet restkvotient brutt på landsstemmer (nivå 2) og distriktsstemmer (nivå 3)
  {
    distriktSeter: seter2025,
    partier: [
      { registrert: true, alleDistrikter: true, stemmer: byttK(byttK(Array(19).fill(1000), 0, 3000), 1, 1000) },
      { registrert: true, alleDistrikter: true, stemmer: byttK(byttK(Array(19).fill(1000), 0, 1000), 1, 3000) },
      { registrert: true, alleDistrikter: true, stemmer: byttK(Array(19).fill(2500), 0, 15000) },
    ],
    lodd: [1, 0, 2],
  },
];

const landsInput = [
  ...distriktTilfeller.map(ds => "D|" + ds.map(d => `${d.innbyggere},${d.km2}`).join(";")),
  ...landsvalgTilfeller.map(t => {
    const l = t.lodd || t.partier.map((_, idx) => idx);
    const ps = t.partier.map(p => `${p.registrert ? 1 : 0},${p.alleDistrikter ? 1 : 0},${p.stemmer.join(",")}`).join(";");
    return `V|${t.distriktSeter.join(",")}|${l.join(",")}|${ps}`;
  }),
  ...sperreTilfeller.map(t => {
    const l = t.lodd || t.partier.map((_, idx) => idx);
    const ps = t.partier.map(p => `${p.registrert ? 1 : 0},${p.alleDistrikter ? 1 : 0},${p.stemmer.join(",")}`).join(";");
    return `S|${t.sperrePromille}|${t.distriktSeter.join(",")}|${l.join(",")}|${ps}`;
  }),
].join("\n") + "\n";

const landsFasit = execFileSync("lake", ["env", "lean", "--run", "tester/Valgoppgjor.lean"], {
  input: landsInput, stdio: ["pipe", "pipe", "inherit"], encoding: "utf8"
}).trim().split(/\r?\n/);

let lf = 0;
for (const ds of distriktTilfeller) {
  const f = fordelDistrikter(ds);
  strictEqual("D|" + f.seter.join(","), landsFasit[lf++]);
}
for (const t of landsvalgTilfeller) {
  const r = beregnLandsvalg(t);
  const runderStr = r.omregninger.map(o => o.aktive.join(",")).join(";");
  const utjStr = r.utjevningPerDistrikt.map(u => u ? String(u.parti) : "-").join(",");
  const jsLinje = ["V", r.status, r.direktePerParti.join(","), runderStr, r.utjevningskvoter.join(","), utjStr].join("|");
  strictEqual(jsLinje, landsFasit[lf++], JSON.stringify(t.lodd || []));
}
for (const t of sperreTilfeller) {
  const r = beregnLandsvalg(t);
  const runderStr = r.omregninger.map(o => o.aktive.join(",")).join(";");
  const utjStr = r.utjevningPerDistrikt.map(u => u ? String(u.parti) : "-").join(",");
  const jsLinje = ["S", String(t.sperrePromille), r.status, r.direktePerParti.join(","), runderStr, r.utjevningskvoter.join(","), utjStr].join("|");
  strictEqual(jsLinje, landsFasit[lf++], `Sperregrense ${t.sperrePromille}`);
}
strictEqual(lf, landsFasit.length);
console.log(`Landsvalg: alle ${lf} distrikts-, valgoppgjørs- og sperregrenseprøver (169 mandater, inkl. 2009–2025 ved 2–6 %) stemmer med Lean.`);

const Kjerne = require("../nettside/kjerneregler.js");
const kjerneHandlinger = [
  Kjerne.handling("avholdValg", 0),
  Kjerne.handling("avholdValg", 9),
  Kjerne.handling("gjennomførValgoppgjør"),
  Kjerne.handling("konstituerStortinget"),
  Kjerne.handling("konstituerStatsråder", 0),
  Kjerne.handling("konstituerStatsråder", 1),
  Kjerne.handling("konstituerStatsråder", 6),
  Kjerne.handling("vedtaMistillit", false),
  Kjerne.handling("vedtaMistillit", true),
  Kjerne.handling("søkAvskjed"),
  Kjerne.handling("innvilgAvskjed"),
  Kjerne.handling("utnevnNyttStatsråd", 7),
  Kjerne.handling("utnevnNyttStatsråd", 8),
  Kjerne.handling("fremLovforslag", false),
  Kjerne.handling("fremLovforslag", true),
  Kjerne.handling("vedtaLovFørsteGang", 2),
  Kjerne.handling("vedtaLovFørsteGang", 3),
  Kjerne.handling("foreleggLov", false),
  Kjerne.handling("foreleggLov", true),
  Kjerne.handling("sanksjonerLov", false, false),
  Kjerne.handling("sanksjonerLov", true, false),
  Kjerne.handling("sanksjonerLov", true, true),
  Kjerne.handling("returnerLov"),
  Kjerne.handling("avsluttSesjon"),
  Kjerne.handling("reisRettssak", 5),
  Kjerne.handling("reisRettssak", 35),
  Kjerne.handling("utnevnDommer"),
  Kjerne.handling("avgjørSak"),
  Kjerne.handling("anleggRiksrett", false, true),
  Kjerne.handling("anleggRiksrett", true, false),
  Kjerne.handling("anleggRiksrett", true, true),
  Kjerne.handling("avsluttRiksrett"),
  Kjerne.handling("avleggEd"),
  Kjerne.handling("innkallStortingetVedDød", false),
  Kjerne.handling("innkallStortingetVedDød", true),
  Kjerne.handling("fremGrunnlovsforslag"),
  Kjerne.handling("vedtaGrunnlovsendring", 112, 76, true),
  Kjerne.handling("vedtaGrunnlovsendring", 113, 75, true),
  Kjerne.handling("vedtaGrunnlovsendring", 113, 76, false),
  Kjerne.handling("vedtaGrunnlovsendring", 113, 76, true),
  Kjerne.handling("utstedProvisorisk17", true, false, false),
  Kjerne.handling("utstedProvisorisk17", false, false, false),
  Kjerne.handling("utstedProvisorisk17", true, true, false),
  Kjerne.handling("utstedProvisorisk17", true, false, true),
  Kjerne.handling("utstedBeredskapsforskrift3", false),
  Kjerne.handling("utstedBeredskapsforskrift3", true),
  Kjerne.handling("opphevKrisetiltak"),
  Kjerne.handling("gåTilNesteDag"),
  Kjerne.handling("gåTilNesteStorting"),
];

const kjerneTilstander = [
  ...Kjerne.SCENARIOER.map(s => s.tilstand),
  // Ekstra grensetilstander (frist brutt, riksrett anlagt, streng riksrett, grunnlovsforslag i neste periode, 27 vs 28 dager)
  (() => { const s = Kjerne.standardTilstand(); s.tid.dag = 11; s.domstol.aktivSak = Kjerne.Sak.pågående(10); return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.domstol.riksrettTiltaltBlantFem = true; return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.domstol.riksrettAnlagt = true; return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.tid.valgperiode = { periode: 2, storting: 1 }; s.storting.grunnlovsforslagPeriode = 1; return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.konge.myndig = false; s.konge.innkaltStorting = false; s.konge.dagerSidenDød = 27; s.storting.samlet = false; return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.konge.myndig = false; s.konge.innkaltStorting = false; s.konge.dagerSidenDød = 28; s.storting.samlet = false; return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.konge.edAvlagt = false; return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.lov = Kjerne.Lov.returnert(true); return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.storting.sesjonAvsluttet = true; s.lov = Kjerne.Lov.lovMedSanksjon(); return s; })(),
  // Krisetilstander (§ 17, beredskapsloven § 3): krigstid mellom sesjoner, aktive tiltak,
  // utløp ved neste storting/konstituering og statsråd som ikke fungerer.
  (() => { const s = Kjerne.standardTilstand(); s.storting.samlet = false; s.storting.sesjonAvsluttet = true; s.krise.krigEllerKrigsfare = true; return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.krise = { krigEllerKrigsfare: true, provisorisk17Aktiv: true, beredskap3Aktiv: true }; return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.storting.sesjonAvsluttet = true; s.krise = { krigEllerKrigsfare: true, provisorisk17Aktiv: true, beredskap3Aktiv: true }; return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.storting.valg = Kjerne.Valg.oppgjort(169); s.storting.samlet = false; s.krise.provisorisk17Aktiv = true; return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.storting.samlet = false; s.regjering.mistillit = "samlet"; s.krise.krigEllerKrigsfare = true; return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.storting.samlet = false; s.krise = { krigEllerKrigsfare: false, provisorisk17Aktiv: false, beredskap3Aktiv: true }; return s; })(),
  (() => { const s = Kjerne.standardTilstand(); s.tid.dag = 30; s.storting.samlet = false; s.storting.sesjonAvsluttet = true; s.domstol.aktivSak = Kjerne.Sak.pågående(30); s.domstol.ledigeDommere = 0; s.krise.krigEllerKrigsfare = true; return s; })(),
];

// Legg også til mellomtilstander langs fler-stegs stier
const mistillitStart = Kjerne.SCENARIOER.find(s => s.id === "mistillit").tilstand;
for (const sti of [
  [Kjerne.handling("søkAvskjed")],
  [Kjerne.handling("søkAvskjed"), Kjerne.handling("innvilgAvskjed")],
  [Kjerne.handling("søkAvskjed"), Kjerne.handling("innvilgAvskjed"), Kjerne.handling("utnevnNyttStatsråd", 8)],
  [Kjerne.handling("søkAvskjed"), Kjerne.handling("innvilgAvskjed"), Kjerne.handling("utnevnNyttStatsråd", 8), Kjerne.handling("sanksjonerLov", true, false)],
]) {
  const neste = Kjerne.utførSti(mistillitStart, sti);
  if (neste) kjerneTilstander.push(neste);
}
// Krisefullmakter midt i funn 145 (krigsfare): etter § 17 og etter både § 17 og § 3.
const funn145Start = Kjerne.SCENARIOER.find(s => s.id === "funn145").tilstand;
for (const sti of [
  [Kjerne.handling("utstedProvisorisk17", true, false, false)],
  [Kjerne.handling("utstedProvisorisk17", true, false, false), Kjerne.handling("utstedBeredskapsforskrift3", false)],
]) {
  const neste = Kjerne.utførSti(funn145Start, sti);
  if (!neste) throw new Error("Krisefullmaktene skal være lovlige i funn 145-scenarioet");
  kjerneTilstander.push(neste);
}

const kjerneSpørringer = [];
const kjerneForventet = [];
for (const s of kjerneTilstander) {
  const sKode = Kjerne.kodeTilstand(s);
  kjerneSpørringer.push(`${sKode}|CLASSIFY`);
  kjerneForventet.push(`C|${Kjerne.klassifiserTilstand(s)}`);
  for (const h of kjerneHandlinger) {
    kjerneSpørringer.push(`${sKode}|${Kjerne.kodeHandling(h)}`);
    const neste = Kjerne.utførSteg(s, h);
    kjerneForventet.push(neste === null ? "NONE" : `OK|${Kjerne.kodeTilstand(neste)}`);
  }
}

const kjerneFasit = execFileSync("lake", ["env", "lean", "--run", "tester/Kjerne.lean"], {
  input: kjerneSpørringer.join("\n") + "\n",
  stdio: ["pipe", "pipe", "inherit"],
  encoding: "utf8",
  maxBuffer: 16 * 1024 * 1024,
}).trim().split(/\r?\n/);

strictEqual(kjerneFasit.length, kjerneForventet.length);
for (let idx = 0; idx < kjerneForventet.length; idx++) {
  strictEqual(kjerneFasit[idx], kjerneForventet[idx], kjerneSpørringer[idx]);
}
console.log(`Tilstandsmaskin: alle ${kjerneForventet.length} overganger og klassifiseringer stemmer med Lean.`);

const ProfilRegler = require("../nettside/profilregler.js");
const profilFasit = kjør("env", "lean", "--run", "tester/Konsistenskart.lean")
  .trim()
  .split(/\r?\n/)
  .filter(linje => /^\d+\|/.test(linje));
strictEqual(profilFasit.length, 4096, "Forventet 4 096 tolkningsprofiler fra Lean");
let profilSjekk = 0;
for (let maske = 0; maske < 4096; maske++) {
  const p = ProfilRegler.fraMaske(maske);
  const k = ProfilRegler.konsistenskart(p);
  const jsLinje = `${maske}|${k.bitstreng}|${k.koder}|${k.antall.motstrid},${k.antall.hull},${k.antall.tomRegel},${k.antall.konsistent}`;
  strictEqual(profilFasit[maske], jsLinje, `Avvik i tolkningsprofil ${maske}`);
  profilSjekk += ProfilRegler.SITUASJONER.length;
}
console.log(`Tolkningsprofiler: alle ${profilFasit.length} profiler (${profilSjekk} situasjonsvurderinger) stemmer med Lean.`);

// Milepæl 5: historiske snitt (JSON-inventar), lovlag og diakron kryssjekk mot Lean
const histInv = JSON.parse(readFileSync("kilder/historiske_snitt.json", "utf8"));
strictEqual(histInv.skjemaversjon, 1, "historiske_snitt.json må ha skjemaversjon 1");
strictEqual(histInv.referanse_2026_sha256, inventar.kilde.sha256, "2026-snittet må matche grunnloven_inventar.json sha256");
strictEqual(histInv.lovlag.length, 5, "Forventet 5 lovlag i historiske_snitt.json");
strictEqual(histInv.snitt.length, 6, "Forventet 6 historiske snitt i historiske_snitt.json");
deepStrictEqual(histInv.snitt.map(s => s.aar), [1814, 1884, 1905, 1990, 2014, 2026]);

const LovlagRegler = require("../nettside/lovlagregler.js");
const lovlagFasit = kjør("env", "lean", "--run", "tester/Lovlag.lean")
  .trim()
  .split(/\r?\n/)
  .filter(linje => /^[LVDFRMHT]\|/.test(linje));
let llIdx = 0;

// 1. Alle 480 kombinasjoner av lesning × grunnlovsforslag × lovinstans
let antL = 0;
for (const t90 of ["faste", "alle"]) {
  for (const s of ["lov", "streng"]) {
    for (const f of LovlagRegler.GRUNNLOVSFORSLAG) {
      for (const inst of LovlagRegler.LOV_INSTANSER) {
        const ok = LovlagRegler.prøvInstansUnder(t90, s, f.id, inst.id) ? "1" : "0";
        const eff = LovlagRegler.vurderForslagEffekt(t90, s, f.id, inst.id);
        strictEqual(lovlagFasit[llIdx++], `L|${t90}|${s}|${f.id}|${inst.id}|${ok}|${eff}`);
        antL++;
      }
    }
  }
}
strictEqual(antL, 480);

// 2. 264 parametriske grensetester over de fem lovgrensesnittene
let antP = 0;
for (const alder of [16, 18, 20])
  for (const sperre of [0, 4, 5])
    for (const alleD of [false, true])
      for (const res of [false, true])
        for (const mandater of [165, 169]) {
          const ok = LovlagRegler.prøvValglov({
            stemmerettsalder: alder, manntallVedLov: true, fremgangsmåteVedLov: true,
            harUtenlandsregler: true, totaltAntallMandater: mandater, antallValgdistrikter: 19,
            utjevningsmandater: 19, sperregrenseProsent: sperre, kreverAlleDistrikter: alleD,
            reserveregelUtjevningUtenSperre: res
          }) ? "1" : "0";
          strictEqual(lovlagFasit[llIdx++], `V|${alder},${sperre},${alleD ? 1 : 0},${res ? 1 : 0},${mandater}|${ok}`);
          antP++;
        }
for (const t90 of ["faste", "alle"])
  for (const maksHR of [20, 22, 23])
    for (const konst of [false, true])
      for (const alder of [null, 69, 70])
        for (const forflytt of [false, true]) {
          const ok = LovlagRegler.prøvDomstollov(t90, {
            høyesterettSisteInstans: true, maksHøyesterettsdommere: maksHR,
            prøvingsrettBevart: true, innstillingFaste: true, innstillingKonstituerte: konst,
            aldersgrense: alder, forflytningMotVilje: forflytt
          }) ? "1" : "0";
          const aStr = alder === null ? "-" : String(alder);
          strictEqual(lovlagFasit[llIdx++], `D|${t90},${maksHR},${konst ? 1 : 0},${aStr},${forflytt ? 1 : 0}|${ok}`);
          antP++;
        }
for (const vOpp of [84, 85, 170])
  for (const gOpp of [112, 113, 170])
    for (const dager of [2, 3])
      for (const toG of [false, true])
        for (const åpne of [false, true]) {
          const ok = LovlagRegler.prøvForretningsorden({
            minsteOppmøteVanlig: vOpp, minsteOppmøteGrunnlov: gOpp, statsrådMøterett: true,
            toGangersLovbehandling: toG, dagerMellomBehandlinger: dager, åpneMøterHovedregel: åpne
          }) ? "1" : "0";
          strictEqual(lovlagFasit[llIdx++], `F|${vOpp},${gOpp},${dager},${toG ? 1 : 0},${åpne ? 1 : 0}|${ok}`);
          antP++;
        }
for (const s of ["lov", "streng"])
  for (const frist of [10, 14, 15, 20])
    for (const anke of [false, true])
      for (const stedf of [false, true]) {
        const ok = LovlagRegler.prøvRiksrettslov(s, {
          valgteMedlemmer: 6, høyesterettsMedlemmer: 5, foreldelsesfristÅr: frist,
          kanAnkes: anke, harStedfortrederHøyesterett: stedf
        }) ? "1" : "0";
        strictEqual(lovlagFasit[llIdx++], `R|${s},${frist},${anke ? 1 : 0},${stedf ? 1 : 0}|${ok}`);
        antP++;
      }
for (const emk of [false, true])
  for (const forr of [false, true])
    for (const resp of [false, true])
      for (const sikr of [false, true]) {
        const ok = LovlagRegler.prøvMenneskerettslov({
          inkorporertEMK: emk, inkorporertSP: emk, forrangForanVanligLov: forr,
          respektererRettigheter: resp, sikrerRettigheter: sikr, svekkerGrunnlovsvern: false
        }) ? "1" : "0";
        strictEqual(lovlagFasit[llIdx++], `M|${emk ? 1 : 0},${forr ? 1 : 0},${resp ? 1 : 0},${sikr ? 1 : 0}|${ok}`);
        antP++;
      }
strictEqual(antP, 264);

// 3. Alle 30 kombinasjoner av hovedprofil × 6 historiske snitt (300 temaceller)
let antH = 0;
for (const hp of ProfilRegler.PROFILER) {
  for (const sn of LovlagRegler.SNITT) {
    const res = LovlagRegler.evaluerSnitt(sn.id, hp.profil);
    strictEqual(lovlagFasit[llIdx++], `H|${hp.id}|${sn.id}|${res.koder}|${res.motstrid}`);
    antH += LovlagRegler.HISTORISKE_TEMAER.length;
  }
}
strictEqual(antH, 300);

// 4. Alle 4 096 profiler over alle 6 historiske snitt (24 576 snitt-profil-vurderinger)
let antT = 0;
for (let maske = 0; maske < 4096; maske++) {
  const p = ProfilRegler.fraMaske(maske);
  const tellinger = LovlagRegler.SNITT.map(sn => String(LovlagRegler.evaluerSnitt(sn.id, p).motstrid)).join(",");
  strictEqual(lovlagFasit[llIdx++], `T|${maske}|${tellinger}`);
  antT += LovlagRegler.SNITT.length;
}
strictEqual(llIdx, lovlagFasit.length);
console.log(`Lovlag og historikk: ${antL} forslagstester, ${antP} grensesnittester, ${antH} historiske celler og ${antT} snitt-profil-vurderinger stemmer med Lean.`);

// Milepæl 7: Dokument 12-laboratorium (JSON-inventar + full kryssjekk mot tester/Dokument12.lean)
const dok12Json = JSON.parse(readFileSync("kilder/dokument12_2025_2029.json", "utf8"));
strictEqual(dok12Json.skjemaversjon, 1, "dokument12_2025_2029.json må ha skjemaversjon 1");
strictEqual(dok12Json.antall_forslag, 10, "Forventet 10 Dokument 12-forslag i JSON");
strictEqual(dok12Json.forslag.length, 10);

const Dok12Regler = require("../nettside/dok12regler.js");
strictEqual(Dok12Regler.DOKUMENT12.length, 10);
for (let k = 0; k < 10; k++) {
  const j = dok12Json.forslag[k];
  const d = Dok12Regler.DOKUMENT12[k];
  strictEqual(d.id, j.id);
  strictEqual(d.dokumentNr, j.dokument_nr);
  strictEqual(d.sakId, j.sak_id);
  strictEqual(d.kortTittel, j.kort_tittel);
  strictEqual(d.fullTittel, j.full_tittel);
  strictEqual(d.fremsattDato, j.fremsatt_dato);
  strictEqual(d.status, j.status);
  strictEqual(d.statusTekst, j.status_tekst);
  strictEqual(d.innstilling, j.innstilling);
  strictEqual(d.sakUrl, j.sak_url);
  strictEqual(d.dokumentUrl, j.dokument_url);
  strictEqual(d.sammendrag, j.sammendrag);
  deepStrictEqual(d.paragrafer, j.paragrafer);
  deepStrictEqual(d.forslagsstillere, j.forslagsstillere);
  if (j.votering) {
    strictEqual(d.votering.dato, j.votering.dato);
    strictEqual(d.votering.for, j.votering.for);
    strictEqual(d.votering.mot, j.votering.mot);
    strictEqual(d.votering.ikkeTilstede, j.votering.ikke_tilstede);
    strictEqual(d.votering.vedtatt, j.votering.vedtatt);
  } else {
    strictEqual(d.votering, null);
  }
}
strictEqual(LovlagRegler.prøvValglov(Dok12Regler.VALGLOV_FEM_PROSENT), false);
strictEqual(Dok12Regler.prøvValglovUnderDok12("dok12_27_sperregrense5", Dok12Regler.VALGLOV_FEM_PROSENT), true);

const dok12Fasit = kjør("env", "lean", "--run", "tester/Dokument12.lean")
  .trim()
  .split(/\r?\n/)
  .filter(linje => /^[MLKP]\|/.test(linje));
let dIdx = 0;

// 0. Metadata (sakId og status) for alle 10 Dokument 12-forslag mot Lean og JSON
for (const d of Dok12Regler.DOKUMENT12) {
  strictEqual(dok12Fasit[dIdx++], `M|${d.id}|${d.sakId}|${d.status}`);
}

// 1. Alle 600 kombinasjoner av lesning × Dokument 12-forslag × lovinstans
let antDokL = 0;
for (const t90 of ["faste", "alle"]) {
  for (const s of ["lov", "streng"]) {
    for (const d of Dok12Regler.DOKUMENT12) {
      for (const inst of LovlagRegler.LOV_INSTANSER) {
        const ok = Dok12Regler.prøvInstansUnderDok12(t90, s, d.id, inst.id) ? "1" : "0";
        const eff = Dok12Regler.vurderDok12LovEffekt(t90, s, d.id, inst.id);
        strictEqual(dok12Fasit[dIdx++], `L|${t90}|${s}|${d.id}|${inst.id}|${ok}|${eff}`);
        antDokL++;
      }
    }
  }
}
strictEqual(antDokL, 600);

// 2. Alle 100 kombinasjoner av nødmodus × 5 hovedprofiler × 10 Dokument 12-forslag (1 400 celler)
let antDokK = 0;
for (const modus of ["normal", "derogasjon"]) {
  for (const hp of ProfilRegler.PROFILER) {
    for (const d of Dok12Regler.DOKUMENT12) {
      const k = Dok12Regler.evaluerDok12Kart(modus, hp.profil, d.id);
      const jsLinje = `K|${modus}|${hp.id}|${d.id}|${k.koder}|${k.endringer}|${k.antall.motstrid},${k.antall.hull},${k.antall.tomRegel},${k.antall.konsistent}|${k.løst}`;
      strictEqual(dok12Fasit[dIdx++], jsLinje);
      antDokK += ProfilRegler.SITUASJONER.length;
    }
  }
}
strictEqual(antDokK, 1400);

// 3. Alle 4 096 profiler × 2 nødmodi over alle 10 Dokument 12-forslag (81 920 kartvurderinger)
let antDokP = 0;
for (const modus of ["normal", "derogasjon"]) {
  for (let maske = 0; maske < 4096; maske++) {
    const p = ProfilRegler.fraMaske(maske);
    const løstListe = [];
    const motListe = [];
    for (const d of Dok12Regler.DOKUMENT12) {
      const k = Dok12Regler.evaluerDok12Kart(modus, p, d.id);
      løstListe.push(String(k.løst));
      motListe.push(String(k.antall.motstrid));
      antDokP++;
    }
    strictEqual(dok12Fasit[dIdx++], `P|${modus}|${maske}|${løstListe.join(",")}|${motListe.join(",")}`);
  }
}
strictEqual(dIdx, dok12Fasit.length);
console.log(`Dokument 12-laboratorium: ${antDokL} lovlagstester, ${antDokK} situasjonsceller og ${antDokP} profil-forslag-vurderinger stemmer med Lean.`);

// Milepæl 8 (del 3): Samspill mellom menneskerettigheter og EMK mot tester/Rettighetssamspill.lean
const Samspill = require("../nettside/samspillregler.js");
const samspillLinjer = [];
const samspillForventet = [];
const svarTre = ["ja", "nei", "ukjent"];
// 1. Alle kuraterte eksempler på tvers av de fire konfliktene
for (const k of Samspill.KONFLIKTER) {
  for (const eks of k.eksempler) {
    const linje = Samspill[k.kodeSak](eks.sak);
    const res = Samspill[k.vurder](eks.sak);
    strictEqual(res.samlet, eks.forventet, `Samspill-eksempel ${k.id}/${eks.navn}`);
    samspillLinjer.push(linje);
    samspillForventet.push(Samspill[k.kodeUtfall](res));
  }
}
// 2. Systematiske kombinasjoner for Y (3 tiltak × 2 barnevern × 3^6 utvalgte akser = 4 374)
for (const tiltak of Samspill.MEDIETILTAK)
  for (const bv of valg)
    for (const hjemmel113 of svarTre)
      for (const klar100 of svarTre)
        for (const domstolKrav95 of svarTre)
          for (const privatlivNødvendig of svarTre)
            for (const allmentNødvendig of svarTre)
              for (const emkForholdsmessig of svarTre) {
                const s = {
                  tiltak, barnevernUnntak100: bv, hjemmel113, klar100,
                  tungtveiende100: "ja", forsvarlig100: "ja",
                  domstolKrav95, privatlivNødvendig, allmentNødvendig,
                  emkForholdsmessig
                };
                const linje = Samspill.kodeYtring(s);
                samspillLinjer.push(linje);
                samspillForventet.push(Samspill.kjørLinje(linje));
              }
// 3. Systematiske kombinasjoner for M (2 sakReist × 2 storting × 2 standard × 3^5 = 1 944)
for (const sakReist89 of valg)
  for (const stortingsbehandlet of valg)
    for (const standard of Samspill.PRØVINGSSTANDARDER)
      for (const etterslekt112 of svarTre)
        for (const kunnskapUtredet112 of svarTre)
          for (const ikkeGrovtTilsidesatt112 of svarTre)
            for (const tiltakTilstrekkelig112 of svarTre)
              for (const emkArt8Sikret of svarTre) {
                const s = {
                  sakReist89, stortingsbehandlet, standard,
                  langsiktig112: "ja", allsidig112: "ja", etterslekt112,
                  kunnskapUtredet112, ikkeGrovtTilsidesatt112, tiltakTilstrekkelig112,
                  emkArt8Sikret
                };
                const linje = Samspill.kodeMiljø(s);
                samspillLinjer.push(linje);
                samspillForventet.push(Samspill.kjørLinje(linje));
              }
// 4. Systematiske kombinasjoner for T (2 berørerBarn × 3^6 = 1 458)
for (const berørerBarn of valg)
  for (const brudd93Absolutt of svarTre)
    for (const hjemmel113 of svarTre)
      for (const prøving94 of svarTre)
        for (const barnHørt104 of svarTre)
          for (const familieliv102 of svarTre)
            for (const emkSikret of svarTre) {
              const s = {
                berørerBarn, brudd93Absolutt, hjemmel113,
                fremgang94: "ja", nødvendig94: "ja", forholdsmessig94: "ja",
                prøving94, barnHørt104, barnetsBeste104: "ja", familieliv102, emkSikret
              };
              const linje = Samspill.kodeTvang(s);
              samspillLinjer.push(linje);
              samspillForventet.push(Samspill.kjørLinje(linje));
            }
// 5. Fullstendig kombinasjonssveip for R (2^3 × 3^5 = 1 944 — alle 1 944 mulige tilfeller!)
for (const sakReist89 of valg)
  for (const avståelse105 of valg)
    for (const forskjellsbehandling98 of valg)
      for (const hjemmel113 of svarTre)
        for (const forbudtTilbakevirkning97 of svarTre)
          for (const fullErstatning105 of svarTre)
            for (const sakligForholdsmessig98 of svarTre)
              for (const emkP1_1Forholdsmessig of svarTre) {
                const s = {
                  sakReist89, avståelse105, forskjellsbehandling98,
                  hjemmel113, forbudtTilbakevirkning97, fullErstatning105,
                  sakligForholdsmessig98, emkP1_1Forholdsmessig
                };
                const linje = Samspill.kodeRegulering(s);
                samspillLinjer.push(linje);
                samspillForventet.push(Samspill.kjørLinje(linje));
              }

const samspillFasit = execFileSync("lake", ["env", "lean", "--run", "tester/Rettighetssamspill.lean"], {
  input: samspillLinjer.join("\n") + "\n",
  stdio: ["pipe", "pipe", "inherit"],
  encoding: "utf8",
  maxBuffer: 16 * 1024 * 1024,
}).trim().split(/\r?\n/);

strictEqual(samspillFasit.length, samspillForventet.length);
for (let idx = 0; idx < samspillForventet.length; idx++) {
  strictEqual(samspillFasit[idx], samspillForventet[idx], samspillLinjer[idx]);
}
console.log(`Rettighetssamspill: alle ${samspillForventet.length} flerrettighetsprøver (inkludert alle 1 944 reguleringstilfeller) stemmer med Lean.`);

// Milepæl 8 (del 1 og 2): Beredskap, krisefullmakter og parlamentarisme/budsjettlås mot tester/Krise.lean
const Krise = require("../nettside/kriseregler.js");
const kriseSpørringer = [];
const kriseForventet = [];

// 1. Alle 32 kombinasjoner for Beredskapslov + de 3 navngitte lovene
let antBeredskap = 0;
for (const lov of Krise.BEREDSKAPSLOVER) {
  kriseSpørringer.push(`B|${Krise.kodeBeredskapslov(lov)}`);
  kriseForventet.push(`B|${Krise.prøvBeredskapslov(lov) ? "1" : "0"}`);
  antBeredskap++;
}
for (const kravOmKrigEllerFare of valg)
  for (const kanFravikeGrunnlov of valg)
    for (const straksMeddelelseTilStortinget of valg)
      for (const stortingetsOpphevelsesrett of valg)
        for (const tidsbegrenset of valg) {
          const lov = {
            kravOmKrigEllerFare, kanFravikeVanligLov: true, kanFravikeGrunnlov,
            straksMeddelelseTilStortinget, stortingetsOpphevelsesrett, tidsbegrenset
          };
          kriseSpørringer.push(`B|${Krise.kodeBeredskapslov(lov)}`);
          kriseForventet.push(`B|${Krise.prøvBeredskapslov(lov) ? "1" : "0"}`);
          antBeredskap++;
        }

// 2. Kuraterte krisesaker + systematisk sveip over alle 5 tiltakstyper × 4 krisenivåer
let antKrise = 0;
const grunnSak = Krise.KRISE_EKSEMPLER[0].sak;
for (const eks of Krise.KRISE_EKSEMPLER) {
  const utfall = Krise.vurderKriseSak(eks.sak);
  strictEqual(utfall, eks.forventet, `Krise-eksempel ${eks.id}`);
  kriseSpørringer.push(`K|${Krise.kodeKriseSak(eks.sak)}`);
  kriseForventet.push(`K|${utfall}`);
  antKrise++;
}
for (const tiltak of Krise.TILTAKSTYPER) {
  for (const nivå of Krise.KRISE_NIVÅER) {
    for (const stortingSamlet of valg)
      for (const statsrådBeslutningsdyktig of valg)
        for (const striderMotLov of valg)
          for (const striderMotGrunnlov of valg)
            for (const harLovhjemmel113 of valg)
              for (const meddeltStortinget of valg) {
                const s = {
                  ...grunnSak,
                  tiltak, nivå, stortingSamlet, statsrådBeslutningsdyktig,
                  striderMotLov, striderMotGrunnlov, harLovhjemmel113, meddeltStortinget,
                  nødrettVilkårOppfylt: !stortingSamlet,
                  militærMotInnbyggere: tiltak === "forsvarskommando" && striderMotLov,
                  kreverStortingssamtykke: tiltak === "traktat" && striderMotLov,
                  stortingSamtykke: meddeltStortinget
                };
                kriseSpørringer.push(`K|${Krise.kodeKriseSak(s)}`);
                kriseForventet.push(`K|${Krise.vurderKriseSak(s)}`);
                antKrise++;
              }
    // Spesialtilfeller: ufravikelig § 93, opphevet/utløpt, ulovlig kommandooverføring, formfeil,
    // samt uavhengige prøver for § 25-samtykke og nødrettsvilkår
    for (const ekstra of [
      { berørerUfravikelig93: true, nødrettVilkårOppfylt: true },
      { opphevetEllerUtløpt: true },
      { ulovligKommandooverføring: true },
      { kreverStortingssamtykke: true, stortingSamtykke: false },
      { kreverStortingssamtykke: true, stortingSamtykke: true },
      { stortingSamlet: false, nødrettVilkårOppfylt: false },
      { stortingSamlet: false, nødrettVilkårOppfylt: true },
      { foredrattIStatsråd: false },
      { protokollOgProtestOk: false },
      { opplystStortinget82: false },
      { innenfor17Område: false },
    ]) {
      const s = { ...grunnSak, tiltak, nivå, ...ekstra };
      kriseSpørringer.push(`K|${Krise.kodeKriseSak(s)}`);
      kriseForventet.push(`K|${Krise.vurderKriseSak(s)}`);
      antKrise++;
    }
  }
}

// 3. Parlamentarisme, budsjettlås og krise-overganger (alle 18 ParlHandling-typer over alle scenarier og stier)
const parlHandlinger = [
  Krise.parlHandling("fremBudsjett", false),
  Krise.parlHandling("fremBudsjett", true),
  Krise.parlHandling("rettOpplysninger82"),
  Krise.parlHandling("vedtaBudsjett", 84),
  Krise.parlHandling("vedtaBudsjett", 85),
  Krise.parlHandling("vedtaBudsjett", 115),
  Krise.parlHandling("vedtaBudsjett", 170),
  Krise.parlHandling("forkastBudsjett"),
  Krise.parlHandling("vedtaMidlertidigBevilgning", 84),
  Krise.parlHandling("vedtaMidlertidigBevilgning", 115),
  Krise.parlHandling("vedtaSkatter", 84),
  Krise.parlHandling("vedtaSkatter", 85),
  Krise.parlHandling("stillKabinettspørsmål"),
  Krise.parlHandling("vedtaMistillit", 84),
  Krise.parlHandling("vedtaMistillit", 85),
  Krise.parlHandling("søkAvskjed"),
  Krise.parlHandling("innvilgAvskjed"),
  Krise.parlHandling("utnevnNyRegjering", 60),
  Krise.parlHandling("utnevnNyRegjering", 92),
  Krise.parlHandling("utnevnNyRegjering", 170),
  Krise.parlHandling("utbetalOrdinæreUtgifter"),
  Krise.parlHandling("innkrevSkatter"),
  Krise.parlHandling("utstedProvisorisk17", false),
  Krise.parlHandling("utstedProvisorisk17", true),
  Krise.parlHandling("utstedBeredskapsforskrift", false),
  Krise.parlHandling("utstedBeredskapsforskrift", true),
  Krise.parlHandling("opphevKriseTiltak"),
  Krise.parlHandling("samleStortinget"),
  Krise.parlHandling("gåTilNesteÅr"),
];

const parlTilstander = [];
const settParl = new Set();
function leggTilParl(s) {
  const k = Krise.kodeParlTilstand(s);
  if (!settParl.has(k)) { settParl.add(k); parlTilstander.push(s); }
}
for (const sc of Krise.PARL_SCENARIOER) {
  leggTilParl(sc.tilstand);
  for (const løs of sc.løsninger || []) {
    let cur = sc.tilstand;
    for (const h of løs.sti) {
      cur = Krise.utførParlSteg(cur, h);
      strictEqual(cur !== null, true, `Løsningssti feilet i ${sc.id}`);
      leggTilParl(cur);
    }
  }
}
// Ekstra grensetilstander (aktiv beredskapsforskrift med samlet Storting, aktiv § 17 med samlet Storting)
const kriseStart = Krise.PARL_SCENARIOER.find(s => s.id === "kriseBeredskap").tilstand;
leggTilParl({ ...kriseStart, stortingSamlet: true, kriseTiltak: "beredskap3Aktiv" });
leggTilParl({ ...kriseStart, stortingSamlet: true, kriseTiltak: "provisorisk17Aktiv" });

let antParl = 0;
for (const s of parlTilstander) {
  const sKode = Krise.kodeParlTilstand(s);
  kriseSpørringer.push(`PC|${sKode}`);
  kriseForventet.push(`PC|${Krise.klassifiserParl(s)}`);
  antParl++;
  for (const h of parlHandlinger) {
    kriseSpørringer.push(`PS|${sKode}|${Krise.kodeParlHandling(h)}`);
    const neste = Krise.utførParlSteg(s, h);
    kriseForventet.push(neste === null ? "NONE" : `OK|${Krise.kodeParlTilstand(neste)}`);
    antParl++;
  }
}

const kriseFasit = execFileSync("lake", ["env", "lean", "--run", "tester/Krise.lean"], {
  input: kriseSpørringer.join("\n") + "\n",
  stdio: ["pipe", "pipe", "inherit"],
  encoding: "utf8",
  maxBuffer: 16 * 1024 * 1024,
}).trim().split(/\r?\n/);

strictEqual(kriseFasit.length, kriseForventet.length);
for (let idx = 0; idx < kriseForventet.length; idx++) {
  strictEqual(kriseFasit[idx], kriseForventet[idx], kriseSpørringer[idx]);
}
console.log(`Krise og parlamentarisme: ${antBeredskap} beredskapslovprøver, ${antKrise} krisevurderinger og ${antParl} parlamentarisme-overganger/klassifiseringer stemmer med Lean.`);
