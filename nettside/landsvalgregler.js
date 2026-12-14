/* Landsvalgoppgjøret etter Grunnloven §§ 57 og 59 og valgloven §§ 11-3, 11-7 og 11-8.
   Samme regler og samme likhetsbrudd som Valgoppgjor.lean. Alle kvotienter sammenlignes
   som eksakte kryssprodukter i BigInt, så avrunding kan aldri avgjøre et mandat.
   Hjelpefunksjonene har egne globale navn, fordi valgregler.js allerede har deler og kvalifisert. */

const ANTALL_DISTRIKTER = 19;
const ANTALL_MANDATER = 169;
const MINSTE_DISTRIKT = 4;

// Gjør et BigInt om til tall når det er trygt, ellers til eksakt tekst.
function landsTilTall(x) {
  const n = Number(x);
  return Number.isSafeInteger(n) ? n : x.toString();
}

/* § 57 og valgloven § 11-3: rene Sainte-Laguë-delingstall 1, 3, 5, 7 ... */
function landsRenDeler(n) {
  return 2 * n + 1;
}

/* § 59 annet ledd: modifisert Sainte-Laguë 1,4, 3, 5 ... ganget med fem. */
function landsDeler(n) {
  return n === 0 ? 7n : BigInt(5 * (2 * n + 1));
}

/* Gjeldende sperregrense i § 59 tredje ledd: 4 % = 40 promille. */
const STANDARD_SPERRE_PROMILLE = 40;

/* § 59 tredje ledd med valgfri sperregrense i promille (samme regel som i
   Grunnloven.Valgoppgjor): registrert, lister i alle distrikter og minst sperrePromille/1000 av
   stemmene i hele riket, sammenlignet eksakt som sperrePromille · totalt ≤ 1000 · stemmer. */
function landsKvalifisertMedSperre(sperrePromille, registrert, alleDistrikter, stemmer, totalt) {
  return Boolean(registrert && alleDistrikter) && totalt > 0 && stemmer <= totalt
    && BigInt(sperrePromille) * BigInt(totalt) <= 1000n * BigInt(stemmer);
}

/* § 59 tredje ledd slik den lyder: minst 4 % av stemmene i hele riket. */
function landsKvalifisert(registrert, alleDistrikter, stemmer, totalt) {
  return landsKvalifisertMedSperre(STANDARD_SPERRE_PROMILLE, registrert, alleDistrikter, stemmer, totalt);
}

// Poeng i tideler: én per innbygger og 1,8 per km².
function landsPoengTideler(distrikt) {
  return 10n * BigInt(distrikt.innbyggere) + 18n * BigInt(distrikt.km2);
}

/* Fordeler antall plasser mellom kandidatene med ren Sainte-Laguë.
   Likt: flest poeng, så lavest distriktsnummer. */
function landsRenFordeling(poeng, kandidater, antall) {
  const mandater = poeng.map(() => 0);
  const bedre = (a, b) => {
    const venstre = poeng[a] * BigInt(landsRenDeler(mandater[b]));
    const høyre = poeng[b] * BigInt(landsRenDeler(mandater[a]));
    if (venstre !== høyre) return venstre > høyre;
    if (poeng[a] !== poeng[b]) return poeng[a] > poeng[b];
    return a < b;
  };
  for (let i = 0; i < antall; i++) {
    let vinner = kandidater[0];
    for (const k of kandidater) if (bedre(k, vinner)) vinner = k;
    mandater[vinner]++;
  }
  return mandater;
}

/* Valgloven § 11-3: 169 mandater fordeles etter poeng, og hvert distrikt får minst fire.
   Distrikter under fire låses til fire, og resten fordeles på nytt til alle har minst fire. */
function fordelDistrikter(grunnlag) {
  if (!Array.isArray(grunnlag) || grunnlag.length !== ANTALL_DISTRIKTER)
    throw new Error("Det må være nøyaktig " + ANTALL_DISTRIKTER + " valgdistrikter.");
  const poeng = grunnlag.map(landsPoengTideler);
  const låst = grunnlag.map(() => false);
  let seter;
  for (;;) {
    const aktive = [];
    let låsteSeter = 0;
    for (let k = 0; k < ANTALL_DISTRIKTER; k++) {
      if (låst[k]) låsteSeter += MINSTE_DISTRIKT;
      else aktive.push(k);
    }
    const fordelt = landsRenFordeling(poeng, aktive, ANTALL_MANDATER - låsteSeter);
    seter = fordelt.map((m, k) => (låst[k] ? MINSTE_DISTRIKT : m));
    const forLite = aktive.filter(k => seter[k] < MINSTE_DISTRIKT);
    if (forLite.length === 0) break;
    for (const k of forLite) låst[k] = true;
  }
  return { seter, poengTideler: poeng.map(landsTilTall) };
}

/* Modifisert Sainte-Laguë mellom kandidatene i angitt rekkefølge.
   Likt: høyest stemmetall, så tidligst i rekkefølgen. Uten stemmer avgjør rekkefølgen alene. */
function landsModifisertFordeling(stemmer, rekkefølge, antall) {
  const mandater = stemmer.map(() => 0);
  const bedre = (a, b) => {
    const venstre = stemmer[a] * landsDeler(mandater[b]);
    const høyre = stemmer[b] * landsDeler(mandater[a]);
    if (venstre !== høyre) return venstre > høyre;
    return stemmer[a] > stemmer[b];
  };
  for (let i = 0; i < antall; i++) {
    let vinner = rekkefølge[0];
    for (const p of rekkefølge) if (bedre(p, vinner)) vinner = p;
    mandater[vinner]++;
  }
  return mandater;
}

function landsSjekkInndata(distriktSeter, partier, lodd) {
  if (!Array.isArray(distriktSeter) || distriktSeter.length !== ANTALL_DISTRIKTER
      || !distriktSeter.every(s => Number.isInteger(s) && s >= 1))
    throw new Error("distriktSeter må være " + ANTALL_DISTRIKTER + " heltall på minst 1.");
  if (!Array.isArray(partier) || partier.length === 0)
    throw new Error("Det må være minst ett parti.");
  for (const parti of partier) {
    if (!Array.isArray(parti.stemmer) || parti.stemmer.length !== ANTALL_DISTRIKTER
        || !parti.stemmer.every(s => Number.isSafeInteger(s) && s >= 0))
      throw new Error("Stemmene til " + parti.navn + " må være " + ANTALL_DISTRIKTER + " ikke-negative heltall.");
  }
  const sett = new Set(lodd);
  if (lodd.length !== partier.length || sett.size !== partier.length
      || !lodd.every(p => Number.isInteger(p) && p >= 0 && p < partier.length))
    throw new Error("lodd må være en ordning av partinumrene 0 til " + (partier.length - 1) + ".");
}

/* Hele oppgjøret: direktemandater (§ 59 annet ledd), sperregrense og utjevningskvoter
   (§ 59 tredje og fjerde ledd, valgloven § 11-7) og fordeling på distrikter
   (§ 59 femte ledd, valgloven § 11-8). sperrePromille er sperregrensen i promille
   (standard 40 = 4 %, som i § 59 tredje ledd); andre verdier gir et kontrafaktisk oppgjør. */
function beregnLandsvalg({ distriktSeter, partier, lodd, sperrePromille = STANDARD_SPERRE_PROMILLE }) {
  if (!Number.isInteger(sperrePromille) || sperrePromille < 0 || sperrePromille > 1000)
    throw new Error("sperrePromille må være et heltall fra 0 til 1000.");
  const P = partier.length;
  if (lodd === undefined) lodd = partier.map((_, p) => p);
  landsSjekkInndata(distriktSeter, partier, lodd);
  const K = ANTALL_DISTRIKTER;
  const plass = [];
  lodd.forEach((p, i) => { plass[p] = i; });

  const distriktDirekte = distriktSeter.map(s => s - 1);
  const distriktStemmer = [];
  for (let k = 0; k < K; k++) distriktStemmer.push(partier.reduce((sum, parti) => sum + parti.stemmer[k], 0));

  // § 59 annet ledd: alle mandater i distriktet unntatt ett fordeles mellom alle lister.
  const direkteMatrise = [];
  for (let k = 0; k < K; k++) {
    const stemmer = partier.map(parti => BigInt(parti.stemmer[k]));
    direkteMatrise.push(landsModifisertFordeling(stemmer, lodd, distriktDirekte[k]));
  }
  const direktePerParti = partier.map((_, p) => direkteMatrise.reduce((sum, rad) => sum + rad[p], 0));

  const landsStemmer = partier.map(parti => parti.stemmer.reduce((a, b) => a + b, 0));
  const totaltStemmer = landsStemmer.reduce((a, b) => a + b, 0);
  const kvalifisert = partier.map((parti, p) =>
    landsKvalifisertMedSperre(sperrePromille, parti.registrert, parti.alleDistrikter, landsStemmer[p], totaltStemmer));
  const harKvalifisert = kvalifisert.some(Boolean);

  const omregninger = [];
  const utjevningskvoter = partier.map(() => 0);
  let utjevningPerDistrikt = new Array(K).fill(null);
  let status = "ok";

  let aktive = lodd.filter(p => kvalifisert[p]);
  if (aktive.length === 0) {
    // Funn 145: ingen parti er over sperregrensen, så de 19 utjevningsmandatene kan ikke fordeles.
    status = "motstrid_145";
  } else {
    // Valgloven § 11-7: regn om uten overrepresenterte partier til ingen er overrepresentert.
    const landsBig = landsStemmer.map(s => BigInt(s));
    for (let runde = 1; ; runde++) {
      const seterTilFordeling = aktive.reduce((sum, p) => sum + direktePerParti[p], 0) + K;
      const landstall = landsModifisertFordeling(landsBig, aktive, seterTilFordeling)
        .map((m, p) => (aktive.includes(p) ? m : 0));
      const overrepresentert = aktive.filter(p => landstall[p] < direktePerParti[p]);
      omregninger.push({ runde, aktive: [...aktive], seterTilFordeling, landstall: [...landstall], overrepresentert: [...overrepresentert] });
      if (overrepresentert.length === 0) {
        for (const p of aktive) utjevningskvoter[p] = landstall[p] - direktePerParti[p];
        break;
      }
      aktive = aktive.filter(p => landstall[p] >= direktePerParti[p]);
    }

    // Valgloven § 11-8: ett utjevningsmandat per distrikt etter høyeste vektede restkvotient.
    const gjenstående = [...utjevningskvoter];
    const tildelt = new Array(K).fill(false);
    const brøk = (p, k) => (distriktStemmer[k] === 0
      ? { t: 0n, n: 1n }
      : {
        t: BigInt(partier[p].stemmer[k]) * BigInt(distriktDirekte[k]),
        n: BigInt(2 * direkteMatrise[k][p] + 1) * BigInt(distriktStemmer[k]),
      });
    const bedre = (a, b) => {
      const venstre = a.b.t * b.b.n;
      const høyre = b.b.t * a.b.n;
      if (venstre !== høyre) return venstre > høyre;
      if (landsStemmer[a.p] !== landsStemmer[b.p]) return landsStemmer[a.p] > landsStemmer[b.p];
      const sa = partier[a.p].stemmer[a.k], sb = partier[b.p].stemmer[b.k];
      if (sa !== sb) return sa > sb;
      if (plass[a.p] !== plass[b.p]) return plass[a.p] < plass[b.p];
      return a.k < b.k;
    };
    for (let runde = 0; runde < K; runde++) {
      let best = null;
      for (let p = 0; p < P; p++) {
        if (gjenstående[p] <= 0) continue;
        for (let k = 0; k < K; k++) {
          if (tildelt[k]) continue;
          const kandidat = { p, k, b: brøk(p, k) };
          if (best === null || bedre(kandidat, best)) best = kandidat;
        }
      }
      if (best === null) break;
      const { p, k } = best;
      utjevningPerDistrikt[k] = {
        distrikt: k,
        parti: p,
        vektetTeller: landsTilTall(best.b.t),
        vektetNevner: landsTilTall(best.b.n),
        vektetDesimal: Number(best.b.t) / Number(best.b.n),
        restDeler: 2 * direkteMatrise[k][p] + 1,
        direkteIDistrikt: direkteMatrise[k][p],
        rekkefølge: runde + 1,
      };
      gjenstående[p]--;
      tildelt[k] = true;
    }
  }

  const totaltPerParti = partier.map((_, p) => direktePerParti[p] + utjevningskvoter[p]);
  const totaltMandater = totaltPerParti.reduce((a, b) => a + b, 0);
  return {
    sperrePromille, totaltStemmer, distriktDirekte, distriktStemmer, direkteMatrise, direktePerParti,
    landsStemmer, kvalifisert, harKvalifisert, status, omregninger, utjevningskvoter,
    utjevningPerDistrikt, totaltPerParti, totaltMandater,
  };
}

if (typeof module !== "undefined") module.exports = {
  fordelDistrikter, beregnLandsvalg,
  renDeler: landsRenDeler, deler: landsDeler, kvalifisert: landsKvalifisert,
  landsRenDeler, landsDeler, landsKvalifisert, landsKvalifisertMedSperre, landsPoengTideler,
  ANTALL_DISTRIKTER, ANTALL_MANDATER, MINSTE_DISTRIKT, STANDARD_SPERRE_PROMILLE,
};
