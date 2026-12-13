/* Valgdistrikter og eksempelvalg for landsvalgoppgjøret (landsvalgregler.js).

   VALGDISTRIKTER: de 19 valgdistriktene i fast rekkefølge 0–18 med mandattallene for
   stortingsvalget 2025. Innbyggere og km² er avrundede tall i samme størrelsesorden som
   grunnlaget for den offisielle fordelingen, kalibrert slik at fordelDistrikter(VALGDISTRIKTER)
   gir nøyaktig de 2025-tallene som står i seter (sum 169). De er ikke offisiell statistikk.

   LANDSVALG_SCENARIOER: oppdiktede partier og stemmetall til illustrasjon. Ingen av dem
   viser et virkelig valg. Stemmene lages av andeler per distrikt med lagStemmer nedenfor,
   så tallene er heltall og like hver gang filen lastes. */

const VALGDISTRIKTER = [
  { navn: "Østfold", seter: 9, innbyggere: 311000, km2: 4182 },
  { navn: "Akershus", seter: 20, innbyggere: 728000, km2: 5894 },
  { navn: "Oslo", seter: 20, innbyggere: 717710, km2: 454 },
  { navn: "Hedmark", seter: 7, innbyggere: 199000, km2: 27397 },
  { navn: "Oppland", seter: 6, innbyggere: 173000, km2: 25192 },
  { navn: "Buskerud", seter: 8, innbyggere: 268000, km2: 14910 },
  { navn: "Vestfold", seter: 7, innbyggere: 255000, km2: 2225 },
  { navn: "Telemark", seter: 6, innbyggere: 176000, km2: 15298 },
  { navn: "Aust-Agder", seter: 4, innbyggere: 120000, km2: 9155 },
  { navn: "Vest-Agder", seter: 6, innbyggere: 192000, km2: 7278 },
  { navn: "Rogaland", seter: 14, innbyggere: 499000, km2: 9377 },
  { navn: "Hordaland", seter: 16, innbyggere: 535000, km2: 15438 },
  { navn: "Sogn og Fjordane", seter: 4, innbyggere: 109000, km2: 18623 },
  { navn: "Møre og Romsdal", seter: 8, innbyggere: 270000, km2: 15101 },
  { navn: "Sør-Trøndelag", seter: 10, innbyggere: 343000, km2: 18840 },
  { navn: "Nord-Trøndelag", seter: 5, innbyggere: 135000, km2: 22412 },
  { navn: "Nordland", seter: 9, innbyggere: 243000, km2: 38155 },
  { navn: "Troms", seter: 6, innbyggere: 169000, km2: 25877 },
  { navn: "Finnmark", seter: 4, innbyggere: 75000, km2: 48631 },
];

const LANDSVALG_SCENARIOER = (function () {
  const K = VALGDISTRIKTER.length;
  // Avgitte stemmer per distrikt: tre av fem innbyggere.
  const velgere = VALGDISTRIKTER.map(d => Math.round(d.innbyggere * 3 / 5));
  const distrikt = navn => VALGDISTRIKTER.findIndex(d => d.navn === navn);

  // Faktor per distrikt: 1 der ikke annet er sagt, ellers verdien fra kartet { distriktsnavn: faktor }.
  function faktorer(kart) {
    const f = new Array(K).fill(1);
    for (const navn in kart || {}) f[distrikt(navn)] = kart[navn];
    return f;
  }

  // Fordeler velgerne i hvert distrikt etter andel × faktor og runder til heltall.
  function lagStemmer(partier) {
    const f = partier.map(p => faktorer(p.faktor));
    const stemmer = partier.map(() => []);
    for (let k = 0; k < K; k++) {
      const vekt = partier.map((p, i) => p.andel * f[i][k]);
      const sum = vekt.reduce((a, b) => a + b, 0);
      vekt.forEach((v, i) => stemmer[i].push(Math.round(velgere[k] * v / sum)));
    }
    return partier.map((p, i) => ({
      navn: p.navn,
      registrert: p.registrert !== false,
      alleDistrikter: f[i].every(x => x > 0),
      stemmer: stemmer[i],
    }));
  }

  /* 1. Vanlig valg: sju partier over 4 %. Dalpartiet er under sperregrensen, men så sterkt
     i Hedmark og Oppland at det vinner distriktsmandater der. */
  const normalt = lagStemmer([
    { navn: "Fjordlista", andel: 26, faktor: { Oslo: 1.15, Akershus: 1.1, Finnmark: 1.2 } },
    { navn: "Lyngpartiet", andel: 22, faktor: { Rogaland: 1.3, "Vest-Agder": 1.3, Oslo: 0.8 } },
    { navn: "Måkelista", andel: 13, faktor: { Hordaland: 1.2, "Møre og Romsdal": 1.2 } },
    { navn: "Tindelaget", andel: 9, faktor: { Hedmark: 1.6, Oppland: 1.6, "Nord-Trøndelag": 1.7, "Sogn og Fjordane": 1.6, Oslo: 0.4 } },
    { navn: "Brepartiet", andel: 7.5, faktor: { Oslo: 1.6, "Sør-Trøndelag": 1.3, Hordaland: 1.2 } },
    { navn: "Kystpartiet", andel: 6.5, faktor: { Nordland: 1.4, Troms: 1.4, Finnmark: 1.5 } },
    { navn: "Skoglista", andel: 5.5, faktor: { Oslo: 1.5, Akershus: 1.2 } },
    { navn: "Dalpartiet", andel: 3, faktor: { Hedmark: 5, Oppland: 5, Oslo: 0.3, Akershus: 0.5 } },
    { navn: "Vidda", andel: 1.5 },
  ]);

  /* 2. Omregning: Kystpartiet er svært sterkt i nord, men lite ellers. Partiet vinner flere
     distriktsmandater enn landsfordelingen gir det, og må tas ut før ny beregning (§ 11-7). */
  const omregning = lagStemmer([
    { navn: "Fjordlista", andel: 25 },
    { navn: "Lyngpartiet", andel: 21 },
    { navn: "Måkelista", andel: 14 },
    { navn: "Tindelaget", andel: 10 },
    { navn: "Brepartiet", andel: 8 },
    { navn: "Skoglista", andel: 7 },
    { navn: "Kystpartiet", andel: 1.2, faktor: { Nordland: 120, Troms: 120, Finnmark: 120 } },
    { navn: "Dalpartiet", andel: 3, faktor: { Hedmark: 3, Oppland: 3 } },
    { navn: "Vidda", andel: 2 },
  ]);

  /* 3. Funn 145: 26 nesten like store partier har lister overalt, men alle har under 4 %.
     Ingen er over sperregrensen, så de 19 utjevningsmandatene kan ikke fordeles. */
  const navn26 = ["Fjordlista", "Lyngpartiet", "Måkelista", "Tindelaget", "Brepartiet", "Kystpartiet",
    "Skoglista", "Dalpartiet", "Vidda", "Myrlista", "Elvepartiet", "Holmelista", "Bjørkelaget",
    "Sjøpartiet", "Furulista", "Nespartiet", "Lia", "Strandlista", "Heipartiet", "Bekkelaget",
    "Åslista", "Vikpartiet", "Moenlista", "Ospelaget", "Gårdlista", "Fjellpartiet"];
  const like26 = navn26.map((navn, p) => ({
    navn,
    registrert: true,
    alleDistrikter: true,
    // Små, faste variasjoner (−5 til +5) gjør at ikke hvert mandat avgjøres ved loddtrekning.
    stemmer: velgere.map((v, k) => Math.floor(v / 26) + ((7 * p + 3 * k) % 11) - 5),
  }));

  /* 4. Funn 145: Fjordlista har rundt 40 %, men mangler liste i Finnmark. De 16 andre har
     lister overalt, men under 4 % hver. Ingen kvalifiserer. */
  const regional = lagStemmer([
    { navn: "Fjordlista", andel: 40, faktor: { Finnmark: 0 } },
    ...navn26.slice(1, 17).map((navn, i) => ({
      navn, andel: 3.75, faktor: { [VALGDISTRIKTER[i].navn]: 1.1, [VALGDISTRIKTER[i + 2].navn]: 0.9 },
    })),
  ]);

  /* 5. Tindelaget har nøyaktig 4 % i hvert distrikt og er det eneste partiet som kvalifiserer.
     De store partiene mangler liste i ett distrikt hver, og resten er under sperregrensen.
     Tindelaget får derfor alle de 19 utjevningsmandatene. */
  const ettParti = lagStemmer([
    { navn: "Fjordlista", andel: 34, faktor: { Oslo: 0 } },
    { navn: "Lyngpartiet", andel: 30, faktor: { Finnmark: 0 } },
    { navn: "Måkelista", andel: 22, faktor: { Akershus: 0 } },
    { navn: "Brepartiet", andel: 3.2 },
    { navn: "Skoglista", andel: 2.9 },
    { navn: "Vidda", andel: 2 },
  ]);
  // Gjør de andres sum delelig med 24 (trekk fra hos det største partiet) og gi Tindelaget 1/24 av den.
  const tinde = [];
  for (let k = 0; k < K; k++) {
    let størst = 0;
    ettParti.forEach((p, i) => { if (p.stemmer[k] > ettParti[størst].stemmer[k]) størst = i; });
    const sum = ettParti.reduce((s, p) => s + p.stemmer[k], 0);
    ettParti[størst].stemmer[k] -= sum % 24;
    tinde.push((sum - sum % 24) / 24);
  }
  ettParti.splice(3, 0, { navn: "Tindelaget", registrert: true, alleDistrikter: true, stemmer: tinde });

  return [
    {
      id: "normalt",
      navn: "Vanlig stortingsvalg (9 partier)",
      beskrivelse: "Ni partier stiller i alle 19 distrikter. Sju passerer sperregrensen på 4 % og deler de 19 utjevningsmandatene. Dalpartiet er under 4 %, men vinner distriktsmandater i innlandet. Vidda får ingen mandater.",
      partier: normalt,
    },
    {
      id: "omregning",
      navn: "Omregning etter § 11-7 (overrepresentert parti)",
      beskrivelse: "Kystpartiet er nesten enerådende i Nordland, Troms og Finnmark, men lite ellers, og får om lag 6,6 % i hele landet. Det vinner flere distriktsmandater enn den første landsfordelingen gir det. Partiet beholder distriktsmandatene, men tas ut, og landsfordelingen regnes om for de andre.",
      partier: omregning,
    },
    {
      id: "motstrid-26",
      navn: "Funn 145: 26 like store partier",
      beskrivelse: "26 registrerte partier stiller i alle distrikter og får omtrent 3,85 % hver. Ingen når 4 %. De 150 distriktsmandatene fordeles, men § 59 sier ikke hvem som skal få de 19 utjevningsmandatene.",
      partier: like26,
    },
    {
      id: "motstrid-regional",
      navn: "Funn 145: Stort parti mangler ett distrikt",
      beskrivelse: "Fjordlista får om lag 40 % av stemmene, men stiller ikke liste i Finnmark og kan derfor ikke få utjevningsmandater. De 16 andre partiene stiller overalt, men har under 4 % hver. Ingen kvalifiserer, og utjevningsmandatene blir stående ufordelt.",
      partier: regional,
    },
    {
      id: "ett-parti",
      navn: "Ett parti på nøyaktig 4 %",
      beskrivelse: "Tindelaget får nøyaktig 4 % i alle distrikter og passerer sperregrensen akkurat. De tre store partiene mangler liste i ett distrikt hver, og de små er under 4 %. Tindelaget er alene om å kvalifisere og får alle 19 utjevningsmandatene.",
      partier: ettParti,
    },
  ];
})();

if (typeof module !== "undefined") module.exports = { VALGDISTRIKTER, LANDSVALG_SCENARIOER };
