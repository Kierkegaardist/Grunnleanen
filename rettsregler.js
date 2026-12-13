/* Et krav kan ha alternative grunnlag. Ukjente svar beholdes inntil
   minst ett grunnlag er bekreftet eller alle er avkreftet. */
const rettsvilkår = {
  frihet: ["hjemmel", "fremgang", "nødvendig", "forholdsmessig", "prøving"],
  lukking: ["uavhengig", "upartisk", "rimeligTid", "rettferdig", ["privatliv", "allment"]],
  ytring: ["hjemmel", "klar", "tungtveiende", "forsvarlig"],
  tilbakevirkning: ["tilbakevirkning"]
};

function vurderRett(tema, svar) {
  const mangler = [], uavklart = [];
  for (const krav of rettsvilkår[tema]) {
    const felt = [krav].flat();
    const ønsket = tema === "tilbakevirkning" ? "nei" : "ja";
    if (felt.some(f => svar[f] === ønsket)) continue;
    const åpne = felt.filter(f => svar[f] !== "ja" && svar[f] !== "nei");
    if (åpne.length) uavklart.push(...åpne);
    else mangler.push(...felt);
  }
  const status = mangler.length ? "mangler" : uavklart.length ? "uavklart" : "oppfylt";
  return { status, mangler, uavklart };
}

if (typeof module !== "undefined") module.exports = { vurderRett };
