function mangler79(s) {
  const mangler = [];
  if (!s.nesteValg) mangler.push("vedtak etter to påfølgende valg");
  if (s.mellom < 2) mangler.push("minst to mellomliggende storting");
  if (!s.uendret) mangler.push("samme lovtekst ved begge vedtak");
  if (s.avvik) mangler.push("en periode uten avvikende lovbeslutninger");
  if (!s.begjæring) mangler.push("særlig begjæring til kongen");
  return mangler;
}

/* Samme innganger og prioritering som Grunnloven.Lovgang.vurder. */
function vurderLov(s) {
  if (!s.forslagsrett) return "stanset";
  if (!s.førsteVedtak) return "ikkeAntatt";
  const merknader = s.andre === "merknader";
  if (s.dager < 3 || (merknader && s.dagerTilTredje < 3)) return "forTidlig";
  if (merknader && !s.tredje) return "henlagt";
  if (s.svar === "ja") return "sanksjonert";
  if (!s.avsluttet) return s.svar === "nei" ? "returnert" : "venter";
  return mangler79(s).length === 0 ? "lov79" : "forkastet";
}

if (typeof module !== "undefined") module.exports = { vurderLov };
