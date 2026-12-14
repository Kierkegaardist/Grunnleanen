/* Valgdistrikter, offisielle stortingsvalg (2009, 2013, 2017, 2021 og 2025) og eksempelvalg
   for landsvalgoppgjøret (landsvalgregler.js).

   VALGDISTRIKTER: de 19 valgdistriktene i fast rekkefølge 0–18 med mandattallene for
   stortingsvalget 2025. Innbyggere og km² er avrundede tall i samme størrelsesorden som
   grunnlaget for den offisielle fordelingen, kalibrert slik at fordelDistrikter(VALGDISTRIKTER)
   gir nøyaktig de 2025-tallene som står i seter (sum 169).

   Stortingsvalgene 2025, 2021, 2017, 2013 og 2009: ekte, endelige stemmetall fra
   Valgdirektoratet (valgresultat.no/api/<år>/st), lagret i kilder/valgdata_2009_2025.json
   og kontrollert distrikt for distrikt i Grunnloven/Valgdata.lean. Mandattallene per
   distrikt (distriktSeter) er de som gjaldt det året. 2009-API-et oppgir ikke blanke stemmer
   separat, så blankeStemmer er null der.

   Øvrige scenarioer: oppdiktede partier og stemmetall til illustrasjon av omregning og funn 145. */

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
  // Avgitte stemmer per distrikt for de oppdiktede scenarioene: tre av fem innbyggere.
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

  /* Offisielle valgdata fra Valgdirektoratet (2025, 2021, 2017, 2013 og 2009). */
  const offisiell2025 = {
    id: "stortingsvalg-2025",
    navn: "Stortingsvalget 2025 (offisielt)",
    offisiell: true,
    aar: 2025,
    beskrivelse: "Offisielt endelig oppgjør fra stortingsvalget 8. september 2025 (Valgdirektoratet, 22 lister, 3 219 888 godkjente partistemmer; 26 430 blanke holdes utenfor). Åtte partier passerer 4 %; Venstre (3,7 %) beholder 3 direktemandater. Ap og FrP er overrepresentert i runde 1, så § 11-7 krever 2 runder. Prøv å skru Venstre opp til 108 % for å se hva som skjer når det krysser sperregrensen.",
    kilde: {
      tekst: "Valgdirektoratet (valgresultat.no, endelig oppgjør)",
      url: "https://valgresultat.no/?type=st&year=2025",
      api: "https://valgresultat.no/api/2025/st",
      rapportGenerert: "2025-09-17T12:10:27",
      godkjentePartistemmer: 3219888,
      blankeStemmer: 26430,
    },
    distriktSeter: [9, 20, 20, 7, 6, 8, 7, 6, 4, 6, 14, 16, 4, 8, 10, 5, 9, 6, 4],
    offisielt: {
      direktePerParti: [53, 47, 23, 5, 8, 4, 4, 3, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      utjevningskvoter: [0, 0, 1, 4, 1, 5, 4, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      totaltPerParti: [53, 47, 24, 9, 9, 9, 8, 7, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      utjevningPerDistrikt: [5, 7, 5, 2, 3, 3, 6, 7, 7, 3, 3, 4, 6, 7, 5, 6, 5, 5, 6],
      omregningsrunder: 2,
    },
    partier: [
    { navn: "Arbeiderpartiet", kode: "A", registrert: true, alleDistrikter: true, stemmer: [52961, 113527, 108268, 41814, 34045, 44347, 41589, 32363, 19346, 26372, 66739, 86852, 19779, 36992, 66378, 28821, 42050, 28812, 11241] },
    { navn: "Fremskrittspartiet", kode: "FRP", registrert: true, alleDistrikter: true, stemmer: [51055, 97960, 60432, 25203, 21908, 41658, 41731, 26919, 20001, 31950, 81020, 77372, 13315, 50722, 41123, 15457, 35170, 25124, 9783] },
    { navn: "Høyre", kode: "H", registrert: true, alleDistrikter: true, stemmer: [22291, 80782, 78043, 10756, 9445, 23109, 24968, 11406, 9375, 15609, 43280, 54809, 6507, 19821, 25893, 7157, 15371, 10606, 2374] },
    { navn: "SV - Sosialistisk Venstreparti", kode: "SV", registrert: true, alleDistrikter: true, stemmer: [7717, 21536, 45181, 5357, 4640, 6572, 6189, 4242, 2811, 4482, 10400, 18875, 2725, 5965, 14265, 3330, 7798, 7027, 2080] },
    { navn: "Senterpartiet", kode: "SP", registrert: true, alleDistrikter: true, stemmer: [8570, 12196, 3166, 16298, 16172, 8353, 4982, 6378, 3655, 4663, 14083, 13732, 10245, 11488, 14026, 11776, 11887, 6136, 2188] },
    { navn: "Rødt", kode: "RØDT", registrert: true, alleDistrikter: true, stemmer: [9236, 17663, 30176, 5711, 4584, 6110, 7431, 6044, 3305, 4636, 15515, 16145, 2542, 5418, 12422, 4115, 9099, 7260, 3930] },
    { navn: "Miljøpartiet De Grønne", kode: "MDG", registrert: true, alleDistrikter: true, stemmer: [6116, 22528, 43326, 3407, 2954, 5383, 6488, 3439, 2432, 4040, 7753, 15802, 2099, 4831, 11953, 1884, 3962, 3524, 861] },
    { navn: "Kristelig Folkeparti", kode: "KRF", registrert: true, alleDistrikter: true, stemmer: [6858, 10788, 8920, 2607, 2270, 4280, 6239, 5180, 5824, 15003, 23588, 16127, 2735, 10599, 5184, 2081, 3271, 2845, 831] },
    { navn: "Venstre", kode: "V", registrert: true, alleDistrikter: true, stemmer: [4437, 22543, 30643, 2296, 2215, 4644, 5291, 2134, 1855, 3581, 7453, 11126, 1867, 4659, 7602, 1447, 2707, 1951, 490] },
    { navn: "Pensjonistpartiet", kode: "PP", registrert: true, alleDistrikter: false, stemmer: [2423, 3770, 1589, 2292, 979, 1107, 1181, 630, 540, 877, 2005, 2723, 263, 1000, 2997, 815, 1034, 614, 0] },
    { navn: "Norgesdemokratene", kode: "DEMN", registrert: true, alleDistrikter: true, stemmer: [1727, 3043, 1828, 1281, 866, 1362, 1228, 1112, 467, 687, 1959, 1960, 390, 1105, 1504, 563, 1094, 741, 343] },
    { navn: "Generasjonspartiet", kode: "GENP", registrert: true, alleDistrikter: true, stemmer: [1198, 2651, 1721, 727, 705, 1035, 1071, 767, 482, 654, 1672, 3589, 531, 1066, 1114, 429, 1057, 730, 390] },
    { navn: "Industri- og Næringspartiet", kode: "INP", registrert: true, alleDistrikter: true, stemmer: [1104, 1737, 802, 739, 658, 870, 969, 862, 516, 591, 2093, 1721, 259, 1123, 1252, 676, 1399, 999, 401] },
    { navn: "Konservativt", kode: "KRISTNE", registrert: true, alleDistrikter: true, stemmer: [801, 1317, 704, 329, 316, 615, 754, 717, 879, 1525, 2468, 1807, 273, 958, 456, 264, 455, 383, 486] },
    { navn: "Fred og Rettferdighet (FOR)", kode: "FRED", registrert: true, alleDistrikter: true, stemmer: [525, 1313, 2063, 265, 246, 406, 440, 290, 151, 250, 711, 801, 129, 373, 474, 170, 363, 307, 153] },
    { navn: "Partiet Sentrum", kode: "PS", registrert: true, alleDistrikter: true, stemmer: [238, 1147, 1295, 137, 189, 534, 209, 142, 93, 270, 379, 322, 69, 140, 224, 59, 116, 100, 38] },
    { navn: "Partiet DNI", kode: "DNI", registrert: true, alleDistrikter: true, stemmer: [236, 438, 202, 170, 153, 264, 287, 447, 138, 145, 479, 489, 110, 320, 367, 225, 397, 261, 152] },
    { navn: "Velferd og Innovasjonspartiet", kode: "HELSE", registrert: true, alleDistrikter: true, stemmer: [236, 679, 486, 188, 153, 255, 259, 200, 88, 146, 419, 582, 97, 229, 347, 110, 253, 143, 62] },
    { navn: "Pasientfokus", kode: "PASF", registrert: false, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4174] },
    { navn: "Redd Ullevål sykehus", kode: "RUS", registrert: false, alleDistrikter: false, stemmer: [0, 0, 2361, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "Ensomhetspartiet", kode: "ENSOM", registrert: true, alleDistrikter: false, stemmer: [0, 0, 712, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "Norges Kommunistiske Parti", kode: "NKP", registrert: true, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 0, 0, 0, 0, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0] }
    ],
  };

  const offisiell2021 = {
    id: "stortingsvalg-2021",
    navn: "Stortingsvalget 2021 (offisielt)",
    offisiell: true,
    aar: 2021,
    beskrivelse: "Offisielt endelig oppgjør fra stortingsvalget 13. september 2021 (Valgdirektoratet, 26 lister, 2 984 187 godkjente partistemmer; 19 103 blanke holdes utenfor; Akershus hadde 19 og Finnmark 5 mandater). Sju partier passerer 4 %; MDG (3,94 %), KrF (3,80 %) og uregistrerte Pasientfokus i Finnmark vinner direktemandater. § 11-7 krever 3 omregningsrunder.",
    kilde: {
      tekst: "Valgdirektoratet (valgresultat.no, endelig oppgjør)",
      url: "https://valgresultat.no/?type=st&year=2021",
      api: "https://valgresultat.no/api/2021/st",
      rapportGenerert: "2023-05-11T14:50:29",
      godkjentePartistemmer: 2984187,
      blankeStemmer: 19103,
    },
    distriktSeter: [9, 19, 20, 7, 6, 8, 7, 6, 4, 6, 14, 16, 4, 8, 10, 5, 9, 6, 5],
    offisielt: {
      direktePerParti: [48, 35, 28, 17, 8, 4, 3, 3, 3, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      utjevningskvoter: [0, 1, 0, 4, 5, 4, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      totaltPerParti: [48, 36, 28, 21, 13, 8, 8, 3, 3, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      utjevningPerDistrikt: [4, 1, 6, 3, 3, 4, 4, 5, 3, 6, 5, 6, 6, 4, 5, 6, 5, 4, 3],
      omregningsrunder: 3,
    },
    partier: [
    { navn: "Arbeiderpartiet", kode: "A", registrert: true, alleDistrikter: true, stemmer: [49345, 95609, 87158, 38136, 34552, 40575, 37518, 29883, 16147, 21845, 57969, 68945, 16426, 29928, 57621, 25730, 38611, 25168, 12228] },
    { navn: "Høyre", kode: "H", registrert: true, alleDistrikter: true, stemmer: [30211, 101439, 89342, 12191, 12323, 31544, 34831, 15198, 13305, 22359, 61992, 74282, 8529, 24123, 31837, 8121, 20532, 12493, 2664] },
    { navn: "Senterpartiet", kode: "SP", registrert: true, alleDistrikter: true, stemmer: [22849, 32584, 11953, 32286, 25619, 23068, 13775, 15963, 8907, 10859, 26955, 29981, 17634, 25938, 29181, 22089, 28465, 17698, 7157] },
    { navn: "Fremskrittspartiet", kode: "FRP", registrert: true, alleDistrikter: true, stemmer: [20527, 38779, 22784, 9696, 8459, 17509, 17271, 12297, 8728, 13821, 43382, 38352, 5771, 32746, 16650, 6146, 16338, 12998, 4220] },
    { navn: "SV - Sosialistisk Venstreparti", kode: "SV", registrert: true, alleDistrikter: true, stemmer: [9840, 25240, 50382, 7902, 5508, 8062, 8670, 5934, 3644, 5615, 13261, 26901, 3675, 9341, 17635, 4389, 9620, 10029, 2415] },
    { navn: "Rødt", kode: "RØDT", registrert: true, alleDistrikter: true, stemmer: [7418, 14572, 31352, 3876, 3534, 4941, 6155, 4506, 2456, 3355, 9620, 14150, 2489, 4933, 10852, 3035, 7273, 4455, 1959] },
    { navn: "Venstre", kode: "V", registrert: true, alleDistrikter: true, stemmer: [4771, 25393, 38142, 2642, 2370, 5207, 5771, 2203, 2136, 3834, 9106, 13163, 2135, 4364, 8435, 1557, 3342, 2298, 564] },
    { navn: "Miljøpartiet De Grønne", kode: "MDG", registrert: true, alleDistrikter: true, stemmer: [4782, 17461, 32198, 2382, 2289, 4251, 5428, 2729, 1976, 3330, 6152, 11940, 1542, 3697, 9268, 1424, 3138, 2768, 892] },
    { navn: "Kristelig Folkeparti", kode: "KRF", registrert: true, alleDistrikter: true, stemmer: [5414, 7580, 6922, 1876, 1537, 3319, 4861, 4327, 5749, 14598, 20859, 14724, 2389, 7905, 4211, 1726, 2637, 2062, 648] },
    { navn: "Demokratene", kode: "DEMN", registrert: true, alleDistrikter: true, stemmer: [2348, 4007, 2585, 1355, 930, 1976, 1826, 1379, 917, 2709, 2634, 2876, 453, 1752, 1723, 754, 1807, 1370, 667] },
    { navn: "Pensjonistpartiet", kode: "PP", registrert: true, alleDistrikter: false, stemmer: [1869, 2286, 1312, 1482, 528, 520, 562, 419, 380, 492, 1327, 2286, 173, 790, 3351, 643, 586, 0, 0] },
    { navn: "Partiet De Kristne", kode: "KRISTNE", registrert: true, alleDistrikter: true, stemmer: [688, 719, 474, 219, 212, 330, 662, 631, 573, 969, 1400, 1384, 253, 812, 305, 179, 314, 186, 138] },
    { navn: "Industri- og Næringspartiet", kode: "INP", registrert: true, alleDistrikter: true, stemmer: [230, 489, 234, 172, 128, 275, 403, 596, 279, 360, 1646, 1738, 293, 1096, 658, 359, 577, 319, 179] },
    { navn: "Partiet Sentrum", kode: "PS", registrert: true, alleDistrikter: true, stemmer: [336, 953, 1367, 210, 184, 440, 381, 263, 230, 478, 911, 591, 141, 325, 442, 129, 211, 175, 69] },
    { navn: "Helsepartiet", kode: "HELSE", registrert: true, alleDistrikter: true, stemmer: [393, 1161, 593, 293, 185, 421, 383, 193, 190, 167, 500, 490, 89, 280, 330, 145, 339, 225, 113] },
    { navn: "Pasientfokus", kode: "PF", registrert: false, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4950] },
    { navn: "Liberalistene", kode: "LIBS", registrert: true, alleDistrikter: true, stemmer: [263, 636, 665, 135, 91, 244, 198, 110, 102, 164, 424, 527, 47, 175, 247, 60, 175, 187, 70] },
    { navn: "Folkeaksjonen Nei til mer bompenger", kode: "FNB", registrert: true, alleDistrikter: false, stemmer: [285, 634, 1072, 81, 66, 126, 71, 87, 0, 62, 316, 403, 0, 79, 0, 23, 0, 130, 0] },
    { navn: "Alliansen - Alternativ for Norge", kode: "AAN", registrert: true, alleDistrikter: true, stemmer: [172, 309, 232, 100, 81, 147, 146, 107, 45, 53, 212, 206, 43, 126, 216, 79, 99, 66, 50] },
    { navn: "Piratpartiet", kode: "PIR", registrert: true, alleDistrikter: false, stemmer: [155, 338, 336, 0, 65, 115, 125, 85, 71, 78, 202, 262, 0, 0, 212, 55, 126, 83, 0] },
    { navn: "Norges Kommunistiske Parti", kode: "NKP", registrert: true, alleDistrikter: false, stemmer: [0, 0, 123, 0, 0, 0, 0, 0, 0, 0, 0, 77, 0, 0, 63, 0, 38, 0, 0] },
    { navn: "Feministisk Initiativ", kode: "FI", registrert: false, alleDistrikter: false, stemmer: [0, 0, 275, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "Kystpartiet", kode: "KYST", registrert: true, alleDistrikter: false, stemmer: [0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "Generasjonspartiet", kode: "GENE", registrert: false, alleDistrikter: false, stemmer: [0, 112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "Redd Naturen", kode: "RN", registrert: false, alleDistrikter: false, stemmer: [0, 0, 0, 97, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "Generasjonspartiet", kode: "GT", registrert: false, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 87, 0, 0, 0, 0, 0, 0, 0] }
    ],
  };

  const offisiell2017 = {
    id: "stortingsvalg-2017",
    navn: "Stortingsvalget 2017 (offisielt)",
    offisiell: true,
    aar: 2017,
    beskrivelse: "Offisielt endelig oppgjør fra stortingsvalget 11. september 2017 (Valgdirektoratet, 24 lister, 2 926 836 godkjente partistemmer; 18 516 blanke holdes utenfor; Akershus hadde 17 og Oslo 19 mandater). Sju partier passerer 4 %: Venstre (4,37 %) og KrF (4,20 %) bare så vidt, og de får 4 og 5 utjevningsmandater. MDG (3,24 %) og Rødt (2,41 %) er under sperregrensen, men vinner ett direktemandat hver i Oslo. Ingen er overrepresentert, så § 11-7 krever bare 1 runde. Prøv 5 % for å se Venstre og KrF falle ut, eller 3 % for å se MDG komme inn.",
    kilde: {
      tekst: "Valgdirektoratet (valgresultat.no, endelig oppgjør)",
      url: "https://valgresultat.no/?type=st&year=2017",
      api: "https://valgresultat.no/api/2017/st",
      rapportGenerert: "2023-05-11T13:48:28",
      godkjentePartistemmer: 2926836,
      blankeStemmer: 18516,
    },
    distriktSeter: [9, 17, 19, 7, 7, 9, 7, 6, 4, 6, 14, 16, 4, 9, 10, 5, 9, 6, 5],
    offisielt: {
      direktePerParti: [49, 42, 27, 18, 5, 4, 3, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      utjevningskvoter: [0, 3, 0, 1, 6, 4, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      totaltPerParti: [49, 45, 27, 19, 11, 8, 8, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      utjevningPerDistrikt: [4, 1, 1, 4, 5, 4, 5, 6, 6, 6, 4, 3, 6, 6, 5, 5, 4, 4, 1],
      omregningsrunder: 1,
    },
    partier: [
    { navn: "Arbeiderpartiet", kode: "A", registrert: true, alleDistrikter: true, stemmer: [51545, 88689, 104089, 40561, 38056, 43143, 39118, 30931, 16481, 21238, 56340, 68195, 15258, 31353, 59610, 26822, 35196, 21882, 12440] },
    { navn: "Høyre", kode: "H", registrert: true, alleDistrikter: true, stemmer: [38264, 104451, 97085, 17454, 18163, 41011, 42179, 19445, 16614, 28146, 72201, 90733, 11572, 34708, 37719, 11568, 27273, 18709, 5600] },
    { navn: "Fremskrittspartiet", kode: "FRP", registrert: true, alleDistrikter: true, stemmer: [28181, 50741, 35037, 13376, 13285, 26419, 23628, 16013, 11195, 17284, 49451, 45060, 6153, 32750, 21248, 9014, 22248, 16604, 6994] },
    { navn: "Senterpartiet", kode: "SP", registrert: true, alleDistrikter: true, stemmer: [13943, 20219, 7778, 25296, 22990, 16446, 8777, 12457, 5385, 6542, 18897, 22594, 18446, 19046, 19409, 19155, 25207, 13640, 5790] },
    { navn: "Sosialistisk Venstreparti", kode: "SV", registrert: true, alleDistrikter: true, stemmer: [7036, 17859, 34052, 6528, 5028, 7642, 6927, 4800, 2562, 4333, 9895, 20958, 2781, 5745, 14008, 3951, 9467, 9213, 3437] },
    { navn: "Venstre", kode: "V", registrert: true, alleDistrikter: true, stemmer: [3878, 21853, 30933, 2659, 2776, 5604, 5373, 2591, 2121, 3654, 8851, 13027, 2532, 5088, 7385, 1758, 3509, 2674, 1644] },
    { navn: "Kristelig Folkeparti", kode: "KRF", registrert: true, alleDistrikter: true, stemmer: [6811, 7839, 7843, 2051, 2281, 3995, 5159, 4825, 6352, 12747, 21092, 16513, 2683, 9017, 4974, 2115, 3284, 2408, 808] },
    { navn: "Miljøpartiet De Grønne", kode: "MDG", registrert: true, alleDistrikter: true, stemmer: [4192, 12459, 21853, 2215, 2550, 4112, 4107, 2392, 1676, 2911, 6444, 10476, 1410, 3167, 7082, 1386, 2932, 2588, 836] },
    { navn: "Rødt", kode: "RØDT", registrert: true, alleDistrikter: true, stemmer: [3435, 6542, 23083, 1443, 1823, 2260, 2602, 2041, 807, 1376, 2895, 6402, 790, 1809, 5344, 1282, 3905, 2081, 602] },
    { navn: "Pensjonistpartiet", kode: "PP", registrert: true, alleDistrikter: false, stemmer: [1359, 1954, 1335, 1303, 453, 0, 0, 0, 453, 428, 1226, 0, 0, 798, 3083, 463, 0, 0, 0] },
    { navn: "Helsepartiet", kode: "HELSE", registrert: true, alleDistrikter: false, stemmer: [806, 2052, 1184, 356, 455, 855, 672, 354, 249, 226, 530, 745, 110, 0, 405, 295, 615, 289, 139] },
    { navn: "Partiet De Kristne", kode: "KRISTNE", registrert: true, alleDistrikter: true, stemmer: [518, 420, 343, 165, 184, 275, 403, 537, 470, 793, 1256, 1357, 255, 741, 225, 169, 288, 160, 141] },
    { navn: "Liberalistene", kode: "LIBS", registrert: true, alleDistrikter: true, stemmer: [353, 598, 667, 165, 146, 318, 309, 133, 122, 211, 644, 601, 56, 175, 368, 78, 269, 300, 86] },
    { navn: "Demokratene i Norge", kode: "DEMN", registrert: true, alleDistrikter: true, stemmer: [190, 268, 326, 192, 132, 201, 160, 129, 102, 748, 240, 328, 43, 129, 168, 98, 186, 119, 71] },
    { navn: "Piratpartiet", kode: "PIR", registrert: true, alleDistrikter: false, stemmer: [0, 565, 630, 0, 0, 0, 217, 0, 102, 153, 444, 486, 0, 0, 361, 112, 210, 0, 76] },
    { navn: "Alliansen", kode: "ALLI", registrert: true, alleDistrikter: true, stemmer: [211, 383, 314, 120, 138, 221, 186, 138, 61, 99, 231, 309, 43, 181, 264, 91, 127, 115, 79] },
    { navn: "Kystpartiet", kode: "KYST", registrert: true, alleDistrikter: false, stemmer: [98, 136, 0, 45, 40, 91, 111, 81, 24, 66, 248, 443, 0, 121, 143, 61, 420, 173, 166] },
    { navn: "Nordmørslista", kode: "NML", registrert: false, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2135, 0, 0, 0, 0, 0] },
    { navn: "Feministisk Initiativ", kode: "FI", registrert: false, alleDistrikter: false, stemmer: [0, 0, 326, 0, 0, 0, 0, 0, 0, 0, 0, 370, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "Norges Kommunistiske Parti", kode: "NKP", registrert: true, alleDistrikter: false, stemmer: [0, 0, 119, 0, 0, 0, 0, 0, 0, 0, 75, 0, 0, 0, 0, 0, 59, 56, 0] },
    { navn: "Norgespartiet", kode: "NP", registrert: false, alleDistrikter: false, stemmer: [0, 0, 0, 151, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "Verdipartiet", kode: "VERDI", registrert: false, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 148, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "Samfunnspartiet", kode: "SAMFS", registrert: true, alleDistrikter: false, stemmer: [0, 0, 104, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "Nordting", kode: "NORDT", registrert: false, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 59, 0] }
    ],
  };

  const offisiell2013 = {
    id: "stortingsvalg-2013",
    navn: "Stortingsvalget 2013 (offisielt)",
    offisiell: true,
    aar: 2013,
    beskrivelse: "Offisielt endelig oppgjør fra stortingsvalget 9. september 2013 (Valgdirektoratet, 21 lister, 2 836 029 godkjente partistemmer; 12 874 blanke holdes utenfor; Akershus hadde 17 og Oslo 19 mandater). Sju partier passerer 4 %. SV (4,09 %) klarer grensen med under en tidels prosentpoeng og får 5 utjevningsmandater i tillegg til 2 direktemandater. MDG (2,79 %) er under, men vinner sitt første stortingsmandat som direktemandat i Oslo. Ingen er overrepresentert, så § 11-7 krever bare 1 runde. Med 5 % sperregrense ville SV falt fra 7 til 2 mandater.",
    kilde: {
      tekst: "Valgdirektoratet (valgresultat.no, endelig oppgjør)",
      url: "https://valgresultat.no/?type=st&year=2013",
      api: "https://valgresultat.no/api/2013/st",
      rapportGenerert: "2023-05-11T12:52:22",
      godkjentePartistemmer: 2836029,
      blankeStemmer: 12874,
    },
    distriktSeter: [9, 17, 19, 7, 7, 9, 7, 6, 4, 6, 14, 16, 4, 9, 10, 5, 9, 6, 5],
    offisielt: {
      direktePerParti: [54, 47, 29, 5, 8, 4, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      utjevningskvoter: [1, 1, 0, 5, 2, 5, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      totaltPerParti: [55, 48, 29, 10, 10, 9, 7, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      utjevningPerDistrikt: [3, 6, 3, 6, 5, 4, 3, 3, 3, 0, 5, 1, 5, 5, 6, 5, 4, 6, 6],
      omregningsrunder: 1,
    },
    partier: [
    { navn: "Arbeiderpartiet", kode: "A", registrert: true, alleDistrikter: true, stemmer: [54910, 91364, 106001, 48694, 44050, 47572, 40869, 35963, 17623, 23227, 54462, 71216, 17183, 36048, 64351, 32054, 46743, 27436, 15003] },
    { navn: "Høyre", kode: "H", registrert: true, alleDistrikter: true, stemmer: [39703, 108860, 103834, 20600, 20537, 43515, 41357, 21300, 16303, 26818, 72470, 89682, 11635, 37594, 38930, 11128, 28271, 19663, 8032] },
    { navn: "Fremskrittspartiet", kode: "FRP", registrert: true, alleDistrikter: true, stemmer: [30801, 54658, 40660, 15316, 13683, 27854, 26977, 18564, 11278, 17863, 45082, 43357, 6608, 28746, 23871, 9869, 25020, 17315, 6038] },
    { navn: "Kristelig Folkeparti", kode: "KRF", registrert: true, alleDistrikter: true, stemmer: [8828, 10377, 9850, 2871, 3418, 4863, 6735, 6610, 7019, 13536, 25585, 22114, 4952, 12786, 6562, 2707, 4886, 3659, 1117] },
    { navn: "Senterpartiet", kode: "SP", registrert: true, alleDistrikter: true, stemmer: [6405, 8111, 2963, 11483, 13162, 9110, 4084, 4360, 2815, 2962, 12621, 12490, 12619, 11749, 11351, 12796, 9237, 5636, 1403] },
    { navn: "Venstre", kode: "V", registrert: true, alleDistrikter: true, stemmer: [5723, 20217, 28619, 3805, 4248, 6913, 6228, 3393, 3033, 4205, 10827, 16614, 3883, 7965, 9460, 3158, 4938, 3687, 1359] },
    { navn: "Sosialistisk Venstreparti", kode: "SV", registrert: true, alleDistrikter: true, stemmer: [3668, 11305, 21924, 4393, 3165, 4094, 5266, 3192, 1652, 2568, 7908, 14143, 2076, 3532, 9992, 2596, 6907, 5688, 1952] },
    { navn: "Miljøpartiet De Grønne", kode: "MDG", registrert: true, alleDistrikter: true, stemmer: [3168, 9804, 19356, 2224, 2583, 3345, 3407, 2116, 1242, 2196, 5267, 9171, 1032, 1963, 5540, 1051, 2653, 2190, 844] },
    { navn: "Rødt", kode: "RØDT", registrert: true, alleDistrikter: true, stemmer: [1149, 2365, 11133, 773, 817, 905, 932, 884, 345, 460, 1060, 2687, 386, 642, 1667, 423, 2164, 1608, 351] },
    { navn: "De Kristne", kode: "KRISTNE", registrert: true, alleDistrikter: true, stemmer: [1123, 792, 734, 414, 460, 736, 691, 1017, 862, 1975, 2296, 2422, 515, 1534, 522, 283, 698, 322, 335] },
    { navn: "Pensjonistpartiet", kode: "PP", registrert: true, alleDistrikter: false, stemmer: [956, 1557, 1172, 1719, 802, 0, 596, 0, 354, 881, 1191, 631, 0, 0, 1590, 0, 416, 0, 0] },
    { navn: "Piratpartiet", kode: "PIR", registrert: true, alleDistrikter: true, stemmer: [516, 1106, 1357, 311, 298, 508, 474, 239, 176, 284, 865, 1062, 151, 479, 857, 209, 451, 382, 144] },
    { navn: "Kystpartiet", kode: "KYST", registrert: true, alleDistrikter: true, stemmer: [68, 149, 126, 57, 74, 135, 157, 68, 35, 43, 202, 267, 100, 159, 139, 81, 424, 477, 550] },
    { navn: "Demokratene i Norge", kode: "DEMN", registrert: true, alleDistrikter: true, stemmer: [99, 115, 236, 63, 54, 80, 65, 56, 46, 516, 115, 275, 32, 94, 210, 38, 60, 37, 23] },
    { navn: "Kristent Samlingsparti", kode: "KSP", registrert: true, alleDistrikter: false, stemmer: [145, 197, 97, 0, 0, 125, 205, 116, 117, 0, 351, 0, 0, 0, 129, 107, 0, 92, 41] },
    { navn: "Det Liberale Folkepartiet", kode: "DLF", registrert: true, alleDistrikter: false, stemmer: [0, 195, 267, 0, 58, 0, 0, 0, 0, 65, 226, 0, 0, 0, 98, 0, 0, 0, 0] },
    { navn: "Norges Kommunistiske Parti", kode: "NKP", registrert: true, alleDistrikter: false, stemmer: [0, 0, 143, 0, 0, 0, 0, 0, 0, 41, 67, 127, 0, 0, 97, 0, 58, 78, 0] },
    { navn: "Sykehus til Alta", kode: "SJALTA", registrert: false, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 467] },
    { navn: "Samfunnspartiet", kode: "SFP", registrert: true, alleDistrikter: false, stemmer: [0, 77, 70, 0, 0, 56, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 92, 0, 0] },
    { navn: "Folkeliste mot oljeboring i Lofoten, Vesterålen og Senja", kode: "AKSJOLJE", registrert: false, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 268, 0, 0] },
    { navn: "Folkemakten", kode: "FOLKEM", registrert: false, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 175, 0, 0, 0, 0, 0, 0, 0] }
    ],
  };

  const offisiell2009 = {
    id: "stortingsvalg-2009",
    navn: "Stortingsvalget 2009 (offisielt)",
    offisiell: true,
    aar: 2009,
    beskrivelse: "Offisielt endelig oppgjør fra stortingsvalget 14. september 2009 (Valgdirektoratet, 24 lister, 2 682 903 godkjente partistemmer; blanke stemmer oppgis ikke separat i 2009-API-et; Akershus hadde 16 og Oslo 17 mandater). Seks partier passerer 4 %. Venstre (3,88 %) havner rett under sperregrensen og må nøye seg med 2 direktemandater, i Akershus og Oslo. Ap vinner 64 direktemandater, men landstallet i runde 1 er 63, så Ap er overrepresentert og § 11-7 krever 2 runder. Med 3 % sperregrense ville Venstre fått 7 mandater.",
    kilde: {
      tekst: "Valgdirektoratet (valgresultat.no, endelig oppgjør)",
      url: "https://valgresultat.no/?type=st&year=2009",
      api: "https://valgresultat.no/api/2009/st",
      rapportGenerert: "2019-06-06T11:56:08",
      godkjentePartistemmer: 2682903,
      // 2009-API-et oppgir ikke blanke stemmer separat.
      blankeStemmer: null,
    },
    distriktSeter: [9, 16, 17, 8, 7, 9, 7, 6, 4, 6, 13, 15, 5, 9, 10, 6, 10, 7, 5],
    offisielt: {
      direktePerParti: [64, 38, 27, 6, 9, 4, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      utjevningskvoter: [0, 3, 3, 5, 2, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      totaltPerParti: [64, 41, 30, 11, 11, 10, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      utjevningPerDistrikt: [5, 5, 5, 3, 3, 4, 3, 5, 5, 3, 3, 1, 2, 1, 5, 2, 1, 4, 2],
      omregningsrunder: 2,
    },
    partier: [
    { navn: "Arbeiderpartiet", kode: "A", registrert: true, alleDistrikter: true, stemmer: [58613, 101241, 113103, 50855, 47728, 52751, 44169, 39296, 19377, 24450, 59145, 81636, 17375, 42542, 66614, 31466, 50912, 30942, 16834] },
    { navn: "Fremskrittspartiet", kode: "FRP", registrert: true, alleDistrikter: true, stemmer: [38853, 73300, 56953, 19326, 18272, 35764, 35687, 21708, 15538, 25296, 60030, 61147, 9287, 37967, 31885, 12641, 31562, 21224, 8277] },
    { navn: "Høyre", kode: "H", registrert: true, alleDistrikter: true, stemmer: [22041, 69505, 69999, 10994, 11643, 27588, 25752, 12405, 9721, 16214, 44289, 54066, 7112, 22356, 22587, 6465, 14905, 10846, 3970] },
    { navn: "Sosialistisk Venstreparti", kode: "SV", registrert: true, alleDistrikter: true, stemmer: [6501, 17040, 33205, 7078, 5367, 6514, 8551, 5020, 2588, 3647, 10609, 14698, 3418, 5279, 12852, 4685, 10045, 6275, 2989] },
    { navn: "Senterpartiet", kode: "SP", registrert: true, alleDistrikter: true, stemmer: [7250, 9435, 3126, 11096, 12912, 8842, 4257, 5184, 2609, 3296, 13144, 14768, 14782, 11879, 11803, 11259, 10736, 7015, 1613] },
    { navn: "Kristelig Folkeparti", kode: "KRF", registrert: true, alleDistrikter: true, stemmer: [8589, 9308, 8786, 2652, 3182, 4500, 6164, 6239, 6663, 14337, 25541, 19138, 3984, 11713, 6189, 2917, 4778, 3042, 1026] },
    { navn: "Venstre", kode: "V", registrert: true, alleDistrikter: true, stemmer: [3739, 14688, 20784, 2650, 3103, 4324, 3944, 2374, 2054, 2876, 10053, 12361, 1952, 5298, 5871, 2119, 2957, 2150, 847] },
    { navn: "Rødt", kode: "RØDT", registrert: true, alleDistrikter: true, stemmer: [1041, 2566, 12917, 630, 612, 884, 848, 1147, 377, 427, 908, 6794, 541, 653, 2057, 447, 1829, 1242, 299] },
    { navn: "Pensjonistpartiet", kode: "PP", registrert: true, alleDistrikter: false, stemmer: [1320, 1595, 1146, 2119, 837, 0, 522, 348, 304, 623, 1386, 674, 0, 0, 1026, 0, 0, 0, 0] },
    { navn: "Miljøpartiet De Grønne", kode: "MDG", registrert: true, alleDistrikter: true, stemmer: [374, 1181, 1828, 347, 351, 407, 495, 240, 148, 322, 571, 1083, 109, 196, 834, 125, 343, 255, 77] },
    { navn: "Kystpartiet", kode: "KYST", registrert: true, alleDistrikter: true, stemmer: [129, 153, 145, 86, 57, 109, 140, 60, 32, 78, 223, 335, 124, 223, 262, 116, 1139, 954, 976] },
    { navn: "Kristent Samlingsparti", kode: "KSP", registrert: true, alleDistrikter: false, stemmer: [250, 307, 292, 0, 173, 202, 299, 244, 164, 317, 687, 615, 0, 488, 230, 128, 225, 152, 163] },
    { navn: "Demokratene i Norge", kode: "DEMN", registrert: true, alleDistrikter: true, stemmer: [110, 164, 157, 75, 49, 86, 106, 68, 48, 461, 128, 332, 22, 74, 219, 37, 74, 49, 26] },
    { navn: "Norges Kommunistiske Parti", kode: "NKP", registrert: true, alleDistrikter: false, stemmer: [0, 0, 115, 0, 0, 99, 0, 0, 0, 34, 61, 145, 0, 0, 107, 0, 66, 70, 0] },
    { navn: "Det Liberale Folkepartiet", kode: "DLF", registrert: true, alleDistrikter: false, stemmer: [0, 0, 170, 58, 0, 0, 0, 0, 0, 0, 122, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "SAMT", kode: "SAMT", registrert: true, alleDistrikter: false, stemmer: [0, 0, 264, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "SALL", kode: "SALL", registrert: true, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 241, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "NPAT", kode: "NPAT", registrert: true, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 0, 183, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "VIGRID", kode: "VIGRID", registrert: true, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 179, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "AML", kode: "AML", registrert: true, alleDistrikter: false, stemmer: [178, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "Samfunnspartiet", kode: "SFP", registrert: true, alleDistrikter: false, stemmer: [0, 0, 72, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 68, 0, 0] },
    { navn: "ES", kode: "ES", registrert: true, alleDistrikter: false, stemmer: [0, 103, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { navn: "TPF", kode: "TPF", registrert: true, alleDistrikter: false, stemmer: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 64, 0, 0] },
    { navn: "NRA", kode: "NRA", registrert: true, alleDistrikter: false, stemmer: [0, 0, 54, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] }
    ],
  };

  /* 1. Vanlig valg (konstruert): sju partier over 4 %. Dalpartiet er under sperregrensen, men så sterkt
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
    offisiell2025,
    offisiell2021,
    offisiell2017,
    offisiell2013,
    offisiell2009,
    {
      id: "normalt",
      navn: "Konstruert valg (9 partier)",
      beskrivelse: "Ni oppdiktede partier stiller i alle 19 distrikter. Sju passerer sperregrensen på 4 % og deler de 19 utjevningsmandatene. Dalpartiet er under 4 %, men vinner distriktsmandater i innlandet. Vidda får ingen mandater.",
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
