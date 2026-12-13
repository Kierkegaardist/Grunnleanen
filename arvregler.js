/* Eldste søsken er nr. 0. Øvrige slektsvilkår forutsettes oppfylt. */
function søsken(eldstÅr, eldstMann, yngstÅr, yngstMann) {
  const rekkefølge = [];
  if (eldstÅr >= 1971 || eldstMann) rekkefølge.push(0);
  if (yngstÅr >= 1971 || yngstMann) {
    if (yngstÅr < 1990 && yngstMann && !eldstMann) rekkefølge.unshift(1);
    else rekkefølge.push(1);
  }
  return rekkefølge;
}

function taper(giftUtenLov, annenKrone, kongensSamtykke, ja, stemmer) {
  const samtykke = stemmer > 0 && ja <= stemmer && 3 * ja >= 2 * stemmer;
  return giftUtenLov || (annenKrone && !(kongensSamtykke && samtykke));
}

function regent(s) {
  if (!s.syk && (!s.utenlands || s.iFelt)) return "kongen";
  if (s.nærmestKan && s.alder >= 18) return "nærmeste";
  if (s.barnErNeste && s.barnKan && s.barnAlder >= 18) return "barnet";
  return "statsrådet";
}

function regented(utøver, avlagt, samlet) {
  if (avlagt || (utøver !== "nærmeste" && utøver !== "barnet")) return "ingen";
  return samlet ? "skriftligForStortinget" : "skriftligIStatsrådetOgSendTilNesteStorting";
}

if (typeof module !== "undefined") module.exports = { søsken, taper, regent, regented };
