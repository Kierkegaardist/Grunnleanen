/*
 * Grunnleanen – ren tallberegning for Grunnloven §§ 73 og 121.
 *
 * Klassisk skript (ingen moduler, ingen avhengigheter). Definerer den globale
 * funksjonen beregn(tilStede, ja). Alle til stede antas å stemme enten ja eller nei.
 *
 *   vedtaksført: minst to tredjedeler av Stortingets 169 medlemmer er til stede
 *                (3 · tilStede ≥ 2 · 169, altså tilStede ≥ 113)
 *   flertall:    minst to tredjedeler av de tilstedeværende stemmer ja
 *                (3 · ja ≥ 2 · tilStede)
 *
 * Kun heltallsaritmetikk, slik at resultatet kan sammenlignes eksakt med Lean.
 */
var ANTALL_REPRESENTANTER = 169;

function beregn(tilStede, ja) {
  return {
    "vedtaksført": 3 * tilStede >= 2 * ANTALL_REPRESENTANTER,
    flertall: tilStede > 0 && 3 * ja >= 2 * tilStede
  };
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = { beregn: beregn, ANTALL_REPRESENTANTER: ANTALL_REPRESENTANTER };
}
