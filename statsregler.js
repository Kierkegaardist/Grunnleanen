function vurderRåd(s) {
  const måSøke = s.mistillit === "egen" || s.mistillit === "samlet";
  const rettSignatur = s.kommando ? "foredragende" : s.statsminister ? "statsminister" : "første";
  return {
    størrelse: s.medlemmer >= 8,
    møtepliktOppfylt: s.møtt === s.medlemmer || s.lovlig,
    beslutningsdyktig: 2 * s.møtt > s.medlemmer,
    måKonstituere: !s.lovlig && 2 * s.møtt <= s.medlemmer
      ? null : Math.max(0, Math.floor(s.medlemmer / 2) + 1 - s.møtt),
    måSøke,
    måInnvilge: måSøke && s.søkt,
    driftTillatt: s.fratrådt ? null : !måSøke || s.nødvendig,
    rettSignatur,
    kontrasignert: s.signert === rettSignatur
  };
}

if (typeof module !== "undefined") module.exports = { vurderRåd };
