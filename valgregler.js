/* §§ 50 og 59. Lovvilkår for utenlandsbosatte gis som inndata. */
function stemmerett(norsk, fødselsår, valgår, utenlands, lovvilkår) {
  return norsk && fødselsår + 18 <= valgår && (!utenlands || lovvilkår);
}

function kvalifisert(registrert, alleDistrikter, stemmer, totalt) {
  return registrert && alleDistrikter && totalt > 0 && stemmer <= totalt && stemmer * 25 >= totalt;
}

// Fem ganger delingstallet. Kryssproduktene er eksakte heltall innenfor skjemaets grenser.
function deler(n) {
  return n === 0 ? 7 : 5 * (2 * n + 1);
}

function fordel(stemmer, antall, lodd) {
  const mandater = stemmer.map(() => 0);
  const runder = [];
  if (!stemmer.some(s => s > 0)) return { mandater, runder };
  const forskjell = (a, b) => stemmer[a] * deler(mandater[b]) - stemmer[b] * deler(mandater[a]);
  for (let i = 0; i < antall; i++) {
    // Stabil sortering beholder loddrekkefølgen ved helt like tall.
    const [vinner, neste] = [...lodd].sort((a, b) => forskjell(b, a) || stemmer[b] - stemmer[a]);
    const grunn = forskjell(vinner, neste) ? "kvotient"
      : stemmer[vinner] !== stemmer[neste] ? "stemmetall" : "lodd";
    runder.push({ vinner, delingstall: deler(mandater[vinner]) / 5, grunn });
    mandater[vinner]++;
  }
  return { mandater, runder };
}

if (typeof module !== "undefined") module.exports = { stemmerett, kvalifisert, fordel };
