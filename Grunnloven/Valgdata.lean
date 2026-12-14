import Grunnloven.Valgoppgjor

/-!
# Offisielle valgdata for stortingsvalgene 2009, 2013, 2017, 2021 og 2025

Kilde: Valgdirektoratet (`valgresultat.no/api/{2009,2013,2017,2021,2025}/st`),
endelig oppgjør over alle 19 valgdistrikter, uten blanke stemmer (jf. valgloven § 11-7).
Strukturert speil ligger i `kilder/valgdata_2009_2025.json`.

I alle fem valgene reproduserer den formelle modellen i `Grunnloven.Valgoppgjor` samtlige
150 direktemandater og samtlige 19 utjevningsmandater distrikt for distrikt uten avvik
mot Valgdirektoratets offisielle oppgjør (kontrollert med `#guard` i
`tester/Valgoppgjor.lean` og i `tester/kontroller.cjs`), inkludert de historiske
distriktsfordelingene for 2009, 2013/2017, 2021 og 2025. Modulen inneholder også
maskinkontrollerte terskelbevis for 3 % og 5 % sperregrense (jf. NOU 2020: 6 og
Dokument 12:27 (2023–2024)).
-/

namespace Grunnloven.Valgdata

open Grunnloven.Valg
open Grunnloven.Valgoppgjor

/-- Mandatfordelingen mellom de 19 valgdistriktene ved stortingsvalget 2009
    (etter fordelingstabellen for 2005/2009). -/
def distriktSeter2009 : List Nat := [9, 16, 17, 8, 7, 9, 7, 6, 4, 6, 13, 15, 5, 9, 10, 6, 10, 7, 5]

theorem distriktSeter2009_krav : distriktskrav distriktSeter2009 := by
  unfold distriktskrav distriktSeter2009 distrikter medlemstall
  decide

/-- Mandatfordelingen mellom de 19 valgdistriktene ved stortingsvalgene 2013 og 2017
    (etter åtteårsfordelingen for 2013–2017). -/
def distriktSeter2013_2017 : List Nat := [9, 17, 19, 7, 7, 9, 7, 6, 4, 6, 14, 16, 4, 9, 10, 5, 9, 6, 5]

theorem distriktSeter2013_2017_krav : distriktskrav distriktSeter2013_2017 := by
  unfold distriktskrav distriktSeter2013_2017 distrikter medlemstall
  decide

/-- Mandatfordelingen mellom de 19 valgdistriktene ved stortingsvalget 2021
    (Akershus 19, Finnmark 5; endret til 20 og 4 ved valget i 2025). -/
def distriktSeter2021 : List Nat := [9, 19, 20, 7, 6, 8, 7, 6, 4, 6, 14, 16, 4, 8, 10, 5, 9, 6, 5]

theorem distriktSeter2021_krav : distriktskrav distriktSeter2021 := by
  unfold distriktskrav distriktSeter2021 distrikter medlemstall
  decide

/-- De 26 partiene og listene ved stortingsvalget 2021 (endelig oppgjør,
    2 984 187 godkjente partistemmer; 19 103 blanke stemmer holdes utenfor). -/
def partier2021 : List Parti := [
  ⟨"Arbeiderpartiet", true, true, [49345, 95609, 87158, 38136, 34552, 40575, 37518, 29883, 16147, 21845, 57969, 68945, 16426, 29928, 57621, 25730, 38611, 25168, 12228]⟩,
  ⟨"Høyre", true, true, [30211, 101439, 89342, 12191, 12323, 31544, 34831, 15198, 13305, 22359, 61992, 74282, 8529, 24123, 31837, 8121, 20532, 12493, 2664]⟩,
  ⟨"Senterpartiet", true, true, [22849, 32584, 11953, 32286, 25619, 23068, 13775, 15963, 8907, 10859, 26955, 29981, 17634, 25938, 29181, 22089, 28465, 17698, 7157]⟩,
  ⟨"Fremskrittspartiet", true, true, [20527, 38779, 22784, 9696, 8459, 17509, 17271, 12297, 8728, 13821, 43382, 38352, 5771, 32746, 16650, 6146, 16338, 12998, 4220]⟩,
  ⟨"SV - Sosialistisk Venstreparti", true, true, [9840, 25240, 50382, 7902, 5508, 8062, 8670, 5934, 3644, 5615, 13261, 26901, 3675, 9341, 17635, 4389, 9620, 10029, 2415]⟩,
  ⟨"Rødt", true, true, [7418, 14572, 31352, 3876, 3534, 4941, 6155, 4506, 2456, 3355, 9620, 14150, 2489, 4933, 10852, 3035, 7273, 4455, 1959]⟩,
  ⟨"Venstre", true, true, [4771, 25393, 38142, 2642, 2370, 5207, 5771, 2203, 2136, 3834, 9106, 13163, 2135, 4364, 8435, 1557, 3342, 2298, 564]⟩,
  ⟨"Miljøpartiet De Grønne", true, true, [4782, 17461, 32198, 2382, 2289, 4251, 5428, 2729, 1976, 3330, 6152, 11940, 1542, 3697, 9268, 1424, 3138, 2768, 892]⟩,
  ⟨"Kristelig Folkeparti", true, true, [5414, 7580, 6922, 1876, 1537, 3319, 4861, 4327, 5749, 14598, 20859, 14724, 2389, 7905, 4211, 1726, 2637, 2062, 648]⟩,
  ⟨"Demokratene", true, true, [2348, 4007, 2585, 1355, 930, 1976, 1826, 1379, 917, 2709, 2634, 2876, 453, 1752, 1723, 754, 1807, 1370, 667]⟩,
  ⟨"Pensjonistpartiet", true, false, [1869, 2286, 1312, 1482, 528, 520, 562, 419, 380, 492, 1327, 2286, 173, 790, 3351, 643, 586, 0, 0]⟩,
  ⟨"Partiet De Kristne", true, true, [688, 719, 474, 219, 212, 330, 662, 631, 573, 969, 1400, 1384, 253, 812, 305, 179, 314, 186, 138]⟩,
  ⟨"Industri- og Næringspartiet", true, true, [230, 489, 234, 172, 128, 275, 403, 596, 279, 360, 1646, 1738, 293, 1096, 658, 359, 577, 319, 179]⟩,
  ⟨"Partiet Sentrum", true, true, [336, 953, 1367, 210, 184, 440, 381, 263, 230, 478, 911, 591, 141, 325, 442, 129, 211, 175, 69]⟩,
  ⟨"Helsepartiet", true, true, [393, 1161, 593, 293, 185, 421, 383, 193, 190, 167, 500, 490, 89, 280, 330, 145, 339, 225, 113]⟩,
  ⟨"Pasientfokus", false, false, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4950]⟩,
  ⟨"Liberalistene", true, true, [263, 636, 665, 135, 91, 244, 198, 110, 102, 164, 424, 527, 47, 175, 247, 60, 175, 187, 70]⟩,
  ⟨"Folkeaksjonen Nei til mer bompenger", true, false, [285, 634, 1072, 81, 66, 126, 71, 87, 0, 62, 316, 403, 0, 79, 0, 23, 0, 130, 0]⟩,
  ⟨"Alliansen - Alternativ for Norge", true, true, [172, 309, 232, 100, 81, 147, 146, 107, 45, 53, 212, 206, 43, 126, 216, 79, 99, 66, 50]⟩,
  ⟨"Piratpartiet", true, false, [155, 338, 336, 0, 65, 115, 125, 85, 71, 78, 202, 262, 0, 0, 212, 55, 126, 83, 0]⟩,
  ⟨"Norges Kommunistiske Parti", true, false, [0, 0, 123, 0, 0, 0, 0, 0, 0, 0, 0, 77, 0, 0, 63, 0, 38, 0, 0]⟩,
  ⟨"Feministisk Initiativ", false, false, [0, 0, 275, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"Kystpartiet", true, false, [0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"Generasjonspartiet", false, false, [0, 112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"Redd Naturen", false, false, [0, 0, 0, 97, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"Generasjonspartiet", false, false, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 87, 0, 0, 0, 0, 0, 0, 0]⟩
]

/-- Stortingsvalget 2021 som `Landsvalg`. -/
def stortingsvalg2021 : Landsvalg :=
  standardLandsvalg distriktSeter2021 partier2021

/-- Valgdirektoratets offisielle direktemandater per parti ved stortingsvalget 2021. -/
def offisielleDirekte2021 : List Nat := [48, 35, 28, 17, 8, 4, 3, 3, 3, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

/-- Valgdirektoratets offisielle utjevningsmandater per parti ved stortingsvalget 2021. -/
def offisielleUtjevningKvoter2021 : List Nat := [0, 1, 0, 4, 5, 4, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

/-- Valgdirektoratets offisielle plassering av de 19 utjevningsmandatene i 2021
    (partiindeks i `partier2021` for distrikt 0–18). -/
def offisielleUtjevningDistrikt2021 : List (Option Nat) :=
  [some 4, some 1, some 6, some 3, some 3, some 4, some 4, some 5, some 3, some 6, some 5, some 6, some 6, some 4, some 5, some 6, some 5, some 4, some 3]

theorem stortingsvalg2021_gyldig : GyldigLandsvalg stortingsvalg2021 := by
  refine ⟨distriktSeter2021_krav, List.Perm.refl _, by decide⟩

theorem stortingsvalg2021_harKvalifisert :
    ∃ i, i < stortingsvalg2021.partier.length ∧ partiKvalifisert stortingsvalg2021 i = true :=
  ⟨0, by decide⟩

/-- Stortingsvalget 2021 har et fullstendig og lovlig valgoppgjør med 169 mandater. -/
theorem stortingsvalg2021_oppgjørMulig : ∃ f, GyldigValgoppgjør stortingsvalg2021 f :=
  (komplettValgoppgjørMulig stortingsvalg2021 stortingsvalg2021_gyldig).mpr
    stortingsvalg2021_harKvalifisert

/-- De 22 partiene og listene ved stortingsvalget 2025 (endelig oppgjør,
    3 219 888 godkjente partistemmer; 26 430 blanke stemmer holdes utenfor). -/
def partier2025 : List Parti := [
  ⟨"Arbeiderpartiet", true, true, [52961, 113527, 108268, 41814, 34045, 44347, 41589, 32363, 19346, 26372, 66739, 86852, 19779, 36992, 66378, 28821, 42050, 28812, 11241]⟩,
  ⟨"Fremskrittspartiet", true, true, [51055, 97960, 60432, 25203, 21908, 41658, 41731, 26919, 20001, 31950, 81020, 77372, 13315, 50722, 41123, 15457, 35170, 25124, 9783]⟩,
  ⟨"Høyre", true, true, [22291, 80782, 78043, 10756, 9445, 23109, 24968, 11406, 9375, 15609, 43280, 54809, 6507, 19821, 25893, 7157, 15371, 10606, 2374]⟩,
  ⟨"SV - Sosialistisk Venstreparti", true, true, [7717, 21536, 45181, 5357, 4640, 6572, 6189, 4242, 2811, 4482, 10400, 18875, 2725, 5965, 14265, 3330, 7798, 7027, 2080]⟩,
  ⟨"Senterpartiet", true, true, [8570, 12196, 3166, 16298, 16172, 8353, 4982, 6378, 3655, 4663, 14083, 13732, 10245, 11488, 14026, 11776, 11887, 6136, 2188]⟩,
  ⟨"Rødt", true, true, [9236, 17663, 30176, 5711, 4584, 6110, 7431, 6044, 3305, 4636, 15515, 16145, 2542, 5418, 12422, 4115, 9099, 7260, 3930]⟩,
  ⟨"Miljøpartiet De Grønne", true, true, [6116, 22528, 43326, 3407, 2954, 5383, 6488, 3439, 2432, 4040, 7753, 15802, 2099, 4831, 11953, 1884, 3962, 3524, 861]⟩,
  ⟨"Kristelig Folkeparti", true, true, [6858, 10788, 8920, 2607, 2270, 4280, 6239, 5180, 5824, 15003, 23588, 16127, 2735, 10599, 5184, 2081, 3271, 2845, 831]⟩,
  ⟨"Venstre", true, true, [4437, 22543, 30643, 2296, 2215, 4644, 5291, 2134, 1855, 3581, 7453, 11126, 1867, 4659, 7602, 1447, 2707, 1951, 490]⟩,
  ⟨"Pensjonistpartiet", true, false, [2423, 3770, 1589, 2292, 979, 1107, 1181, 630, 540, 877, 2005, 2723, 263, 1000, 2997, 815, 1034, 614, 0]⟩,
  ⟨"Norgesdemokratene", true, true, [1727, 3043, 1828, 1281, 866, 1362, 1228, 1112, 467, 687, 1959, 1960, 390, 1105, 1504, 563, 1094, 741, 343]⟩,
  ⟨"Generasjonspartiet", true, true, [1198, 2651, 1721, 727, 705, 1035, 1071, 767, 482, 654, 1672, 3589, 531, 1066, 1114, 429, 1057, 730, 390]⟩,
  ⟨"Industri- og Næringspartiet", true, true, [1104, 1737, 802, 739, 658, 870, 969, 862, 516, 591, 2093, 1721, 259, 1123, 1252, 676, 1399, 999, 401]⟩,
  ⟨"Konservativt", true, true, [801, 1317, 704, 329, 316, 615, 754, 717, 879, 1525, 2468, 1807, 273, 958, 456, 264, 455, 383, 486]⟩,
  ⟨"Fred og Rettferdighet (FOR)", true, true, [525, 1313, 2063, 265, 246, 406, 440, 290, 151, 250, 711, 801, 129, 373, 474, 170, 363, 307, 153]⟩,
  ⟨"Partiet Sentrum", true, true, [238, 1147, 1295, 137, 189, 534, 209, 142, 93, 270, 379, 322, 69, 140, 224, 59, 116, 100, 38]⟩,
  ⟨"Partiet DNI", true, true, [236, 438, 202, 170, 153, 264, 287, 447, 138, 145, 479, 489, 110, 320, 367, 225, 397, 261, 152]⟩,
  ⟨"Velferd og Innovasjonspartiet", true, true, [236, 679, 486, 188, 153, 255, 259, 200, 88, 146, 419, 582, 97, 229, 347, 110, 253, 143, 62]⟩,
  ⟨"Pasientfokus", false, false, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4174]⟩,
  ⟨"Redd Ullevål sykehus", false, false, [0, 0, 2361, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"Ensomhetspartiet", true, false, [0, 0, 712, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"Norges Kommunistiske Parti", true, false, [0, 0, 0, 0, 0, 0, 0, 0, 0, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩
]

/-- Stortingsvalget 2025 som `Landsvalg`. -/
def stortingsvalg2025 : Landsvalg :=
  standardLandsvalg distriktSeter2025 partier2025

/-- Valgdirektoratets offisielle direktemandater per parti ved stortingsvalget 2025. -/
def offisielleDirekte2025 : List Nat := [53, 47, 23, 5, 8, 4, 4, 3, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

/-- Valgdirektoratets offisielle utjevningsmandater per parti ved stortingsvalget 2025. -/
def offisielleUtjevningKvoter2025 : List Nat := [0, 0, 1, 4, 1, 5, 4, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

/-- Valgdirektoratets offisielle plassering av de 19 utjevningsmandatene i 2025
    (partiindeks i `partier2025` for distrikt 0–18). -/
def offisielleUtjevningDistrikt2025 : List (Option Nat) :=
  [some 5, some 7, some 5, some 2, some 3, some 3, some 6, some 7, some 7, some 3, some 3, some 4, some 6, some 7, some 5, some 6, some 5, some 5, some 6]

theorem stortingsvalg2025_gyldig : GyldigLandsvalg stortingsvalg2025 := by
  refine ⟨distriktSeter2025_krav, List.Perm.refl _, by decide⟩

theorem stortingsvalg2025_harKvalifisert :
    ∃ i, i < stortingsvalg2025.partier.length ∧ partiKvalifisert stortingsvalg2025 i = true :=
  ⟨0, by decide⟩

/-- Stortingsvalget 2025 har et fullstendig og lovlig valgoppgjør med 169 mandater. -/
theorem stortingsvalg2025_oppgjørMulig : ∃ f, GyldigValgoppgjør stortingsvalg2025 f :=
  (komplettValgoppgjørMulig stortingsvalg2025 stortingsvalg2025_gyldig).mpr
    stortingsvalg2025_harKvalifisert

/-- De 24 partiene og listene ved stortingsvalget 2017 (endelig oppgjør,
    2 926 836 godkjente partistemmer; 18 516 blanke stemmer holdes utenfor). -/
def partier2017 : List Parti := [
  ⟨"Arbeiderpartiet", true, true, [51545, 88689, 104089, 40561, 38056, 43143, 39118, 30931, 16481, 21238, 56340, 68195, 15258, 31353, 59610, 26822, 35196, 21882, 12440]⟩,
  ⟨"Høyre", true, true, [38264, 104451, 97085, 17454, 18163, 41011, 42179, 19445, 16614, 28146, 72201, 90733, 11572, 34708, 37719, 11568, 27273, 18709, 5600]⟩,
  ⟨"Fremskrittspartiet", true, true, [28181, 50741, 35037, 13376, 13285, 26419, 23628, 16013, 11195, 17284, 49451, 45060, 6153, 32750, 21248, 9014, 22248, 16604, 6994]⟩,
  ⟨"Senterpartiet", true, true, [13943, 20219, 7778, 25296, 22990, 16446, 8777, 12457, 5385, 6542, 18897, 22594, 18446, 19046, 19409, 19155, 25207, 13640, 5790]⟩,
  ⟨"Sosialistisk Venstreparti", true, true, [7036, 17859, 34052, 6528, 5028, 7642, 6927, 4800, 2562, 4333, 9895, 20958, 2781, 5745, 14008, 3951, 9467, 9213, 3437]⟩,
  ⟨"Venstre", true, true, [3878, 21853, 30933, 2659, 2776, 5604, 5373, 2591, 2121, 3654, 8851, 13027, 2532, 5088, 7385, 1758, 3509, 2674, 1644]⟩,
  ⟨"Kristelig Folkeparti", true, true, [6811, 7839, 7843, 2051, 2281, 3995, 5159, 4825, 6352, 12747, 21092, 16513, 2683, 9017, 4974, 2115, 3284, 2408, 808]⟩,
  ⟨"Miljøpartiet De Grønne", true, true, [4192, 12459, 21853, 2215, 2550, 4112, 4107, 2392, 1676, 2911, 6444, 10476, 1410, 3167, 7082, 1386, 2932, 2588, 836]⟩,
  ⟨"Rødt", true, true, [3435, 6542, 23083, 1443, 1823, 2260, 2602, 2041, 807, 1376, 2895, 6402, 790, 1809, 5344, 1282, 3905, 2081, 602]⟩,
  ⟨"Pensjonistpartiet", true, false, [1359, 1954, 1335, 1303, 453, 0, 0, 0, 453, 428, 1226, 0, 0, 798, 3083, 463, 0, 0, 0]⟩,
  ⟨"Helsepartiet", true, false, [806, 2052, 1184, 356, 455, 855, 672, 354, 249, 226, 530, 745, 110, 0, 405, 295, 615, 289, 139]⟩,
  ⟨"Partiet De Kristne", true, true, [518, 420, 343, 165, 184, 275, 403, 537, 470, 793, 1256, 1357, 255, 741, 225, 169, 288, 160, 141]⟩,
  ⟨"Liberalistene", true, true, [353, 598, 667, 165, 146, 318, 309, 133, 122, 211, 644, 601, 56, 175, 368, 78, 269, 300, 86]⟩,
  ⟨"Demokratene i Norge", true, true, [190, 268, 326, 192, 132, 201, 160, 129, 102, 748, 240, 328, 43, 129, 168, 98, 186, 119, 71]⟩,
  ⟨"Piratpartiet", true, false, [0, 565, 630, 0, 0, 0, 217, 0, 102, 153, 444, 486, 0, 0, 361, 112, 210, 0, 76]⟩,
  ⟨"Alliansen", true, true, [211, 383, 314, 120, 138, 221, 186, 138, 61, 99, 231, 309, 43, 181, 264, 91, 127, 115, 79]⟩,
  ⟨"Kystpartiet", true, false, [98, 136, 0, 45, 40, 91, 111, 81, 24, 66, 248, 443, 0, 121, 143, 61, 420, 173, 166]⟩,
  ⟨"Nordmørslista", false, false, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2135, 0, 0, 0, 0, 0]⟩,
  ⟨"Feministisk Initiativ", false, false, [0, 0, 326, 0, 0, 0, 0, 0, 0, 0, 0, 370, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"Norges Kommunistiske Parti", true, false, [0, 0, 119, 0, 0, 0, 0, 0, 0, 0, 75, 0, 0, 0, 0, 0, 59, 56, 0]⟩,
  ⟨"Norgespartiet", false, false, [0, 0, 0, 151, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"Verdipartiet", false, false, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 148, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"Samfunnspartiet", true, false, [0, 0, 104, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"Nordting", false, false, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 59, 0]⟩
]

/-- Stortingsvalget 2017 som `Landsvalg`. -/
def stortingsvalg2017 : Landsvalg :=
  standardLandsvalg distriktSeter2013_2017 partier2017

/-- Valgdirektoratets offisielle direktemandater per parti ved stortingsvalget 2017. -/
def offisielleDirekte2017 : List Nat := [49, 42, 27, 18, 5, 4, 3, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

/-- Valgdirektoratets offisielle utjevningsmandater per parti ved stortingsvalget 2017. -/
def offisielleUtjevningKvoter2017 : List Nat := [0, 3, 0, 1, 6, 4, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

/-- Valgdirektoratets offisielle plassering av de 19 utjevningsmandatene i 2017
    (partiindeks i `partier2017` for distrikt 0–18). -/
def offisielleUtjevningDistrikt2017 : List (Option Nat) :=
  [some 4, some 1, some 1, some 4, some 5, some 4, some 5, some 6, some 6, some 6, some 4, some 3, some 6, some 6, some 5, some 5, some 4, some 4, some 1]

theorem stortingsvalg2017_gyldig : GyldigLandsvalg stortingsvalg2017 := by
  refine ⟨distriktSeter2013_2017_krav, List.Perm.refl _, by decide⟩

theorem stortingsvalg2017_harKvalifisert :
    ∃ i, i < stortingsvalg2017.partier.length ∧ partiKvalifisert stortingsvalg2017 i = true :=
  ⟨0, by decide⟩

/-- Stortingsvalget 2017 har et fullstendig og lovlig valgoppgjør med 169 mandater. -/
theorem stortingsvalg2017_oppgjørMulig : ∃ f, GyldigValgoppgjør stortingsvalg2017 f :=
  (komplettValgoppgjørMulig stortingsvalg2017 stortingsvalg2017_gyldig).mpr
    stortingsvalg2017_harKvalifisert

/-- De 21 partiene og listene ved stortingsvalget 2013 (endelig oppgjør,
    2 836 029 godkjente partistemmer; 12 874 blanke stemmer holdes utenfor). -/
def partier2013 : List Parti := [
  ⟨"Arbeiderpartiet", true, true, [54910, 91364, 106001, 48694, 44050, 47572, 40869, 35963, 17623, 23227, 54462, 71216, 17183, 36048, 64351, 32054, 46743, 27436, 15003]⟩,
  ⟨"Høyre", true, true, [39703, 108860, 103834, 20600, 20537, 43515, 41357, 21300, 16303, 26818, 72470, 89682, 11635, 37594, 38930, 11128, 28271, 19663, 8032]⟩,
  ⟨"Fremskrittspartiet", true, true, [30801, 54658, 40660, 15316, 13683, 27854, 26977, 18564, 11278, 17863, 45082, 43357, 6608, 28746, 23871, 9869, 25020, 17315, 6038]⟩,
  ⟨"Kristelig Folkeparti", true, true, [8828, 10377, 9850, 2871, 3418, 4863, 6735, 6610, 7019, 13536, 25585, 22114, 4952, 12786, 6562, 2707, 4886, 3659, 1117]⟩,
  ⟨"Senterpartiet", true, true, [6405, 8111, 2963, 11483, 13162, 9110, 4084, 4360, 2815, 2962, 12621, 12490, 12619, 11749, 11351, 12796, 9237, 5636, 1403]⟩,
  ⟨"Venstre", true, true, [5723, 20217, 28619, 3805, 4248, 6913, 6228, 3393, 3033, 4205, 10827, 16614, 3883, 7965, 9460, 3158, 4938, 3687, 1359]⟩,
  ⟨"Sosialistisk Venstreparti", true, true, [3668, 11305, 21924, 4393, 3165, 4094, 5266, 3192, 1652, 2568, 7908, 14143, 2076, 3532, 9992, 2596, 6907, 5688, 1952]⟩,
  ⟨"Miljøpartiet De Grønne", true, true, [3168, 9804, 19356, 2224, 2583, 3345, 3407, 2116, 1242, 2196, 5267, 9171, 1032, 1963, 5540, 1051, 2653, 2190, 844]⟩,
  ⟨"Rødt", true, true, [1149, 2365, 11133, 773, 817, 905, 932, 884, 345, 460, 1060, 2687, 386, 642, 1667, 423, 2164, 1608, 351]⟩,
  ⟨"De Kristne", true, true, [1123, 792, 734, 414, 460, 736, 691, 1017, 862, 1975, 2296, 2422, 515, 1534, 522, 283, 698, 322, 335]⟩,
  ⟨"Pensjonistpartiet", true, false, [956, 1557, 1172, 1719, 802, 0, 596, 0, 354, 881, 1191, 631, 0, 0, 1590, 0, 416, 0, 0]⟩,
  ⟨"Piratpartiet", true, true, [516, 1106, 1357, 311, 298, 508, 474, 239, 176, 284, 865, 1062, 151, 479, 857, 209, 451, 382, 144]⟩,
  ⟨"Kystpartiet", true, true, [68, 149, 126, 57, 74, 135, 157, 68, 35, 43, 202, 267, 100, 159, 139, 81, 424, 477, 550]⟩,
  ⟨"Demokratene i Norge", true, true, [99, 115, 236, 63, 54, 80, 65, 56, 46, 516, 115, 275, 32, 94, 210, 38, 60, 37, 23]⟩,
  ⟨"Kristent Samlingsparti", true, false, [145, 197, 97, 0, 0, 125, 205, 116, 117, 0, 351, 0, 0, 0, 129, 107, 0, 92, 41]⟩,
  ⟨"Det Liberale Folkepartiet", true, false, [0, 195, 267, 0, 58, 0, 0, 0, 0, 65, 226, 0, 0, 0, 98, 0, 0, 0, 0]⟩,
  ⟨"Norges Kommunistiske Parti", true, false, [0, 0, 143, 0, 0, 0, 0, 0, 0, 41, 67, 127, 0, 0, 97, 0, 58, 78, 0]⟩,
  ⟨"Sykehus til Alta", false, false, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 467]⟩,
  ⟨"Samfunnspartiet", true, false, [0, 77, 70, 0, 0, 56, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 92, 0, 0]⟩,
  ⟨"Folkeliste mot oljeboring i Lofoten, Vesterålen og Senja", false, false, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 268, 0, 0]⟩,
  ⟨"Folkemakten", false, false, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 175, 0, 0, 0, 0, 0, 0, 0]⟩
]

/-- Stortingsvalget 2013 som `Landsvalg`. -/
def stortingsvalg2013 : Landsvalg :=
  standardLandsvalg distriktSeter2013_2017 partier2013

/-- Valgdirektoratets offisielle direktemandater per parti ved stortingsvalget 2013. -/
def offisielleDirekte2013 : List Nat := [54, 47, 29, 5, 8, 4, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

/-- Valgdirektoratets offisielle utjevningsmandater per parti ved stortingsvalget 2013. -/
def offisielleUtjevningKvoter2013 : List Nat := [1, 1, 0, 5, 2, 5, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

/-- Valgdirektoratets offisielle plassering av de 19 utjevningsmandatene i 2013
    (partiindeks i `partier2013` for distrikt 0–18). -/
def offisielleUtjevningDistrikt2013 : List (Option Nat) :=
  [some 3, some 6, some 3, some 6, some 5, some 4, some 3, some 3, some 3, some 0, some 5, some 1, some 5, some 5, some 6, some 5, some 4, some 6, some 6]

theorem stortingsvalg2013_gyldig : GyldigLandsvalg stortingsvalg2013 := by
  refine ⟨distriktSeter2013_2017_krav, List.Perm.refl _, by decide⟩

theorem stortingsvalg2013_harKvalifisert :
    ∃ i, i < stortingsvalg2013.partier.length ∧ partiKvalifisert stortingsvalg2013 i = true :=
  ⟨0, by decide⟩

/-- Stortingsvalget 2013 har et fullstendig og lovlig valgoppgjør med 169 mandater. -/
theorem stortingsvalg2013_oppgjørMulig : ∃ f, GyldigValgoppgjør stortingsvalg2013 f :=
  (komplettValgoppgjørMulig stortingsvalg2013 stortingsvalg2013_gyldig).mpr
    stortingsvalg2013_harKvalifisert

/-- De 24 partiene og listene ved stortingsvalget 2009 (endelig oppgjør,
    2 682 903 godkjente partistemmer; blanke stemmer oppgis ikke separat i 2009-API-et). -/
def partier2009 : List Parti := [
  ⟨"Arbeiderpartiet", true, true, [58613, 101241, 113103, 50855, 47728, 52751, 44169, 39296, 19377, 24450, 59145, 81636, 17375, 42542, 66614, 31466, 50912, 30942, 16834]⟩,
  ⟨"Fremskrittspartiet", true, true, [38853, 73300, 56953, 19326, 18272, 35764, 35687, 21708, 15538, 25296, 60030, 61147, 9287, 37967, 31885, 12641, 31562, 21224, 8277]⟩,
  ⟨"Høyre", true, true, [22041, 69505, 69999, 10994, 11643, 27588, 25752, 12405, 9721, 16214, 44289, 54066, 7112, 22356, 22587, 6465, 14905, 10846, 3970]⟩,
  ⟨"Sosialistisk Venstreparti", true, true, [6501, 17040, 33205, 7078, 5367, 6514, 8551, 5020, 2588, 3647, 10609, 14698, 3418, 5279, 12852, 4685, 10045, 6275, 2989]⟩,
  ⟨"Senterpartiet", true, true, [7250, 9435, 3126, 11096, 12912, 8842, 4257, 5184, 2609, 3296, 13144, 14768, 14782, 11879, 11803, 11259, 10736, 7015, 1613]⟩,
  ⟨"Kristelig Folkeparti", true, true, [8589, 9308, 8786, 2652, 3182, 4500, 6164, 6239, 6663, 14337, 25541, 19138, 3984, 11713, 6189, 2917, 4778, 3042, 1026]⟩,
  ⟨"Venstre", true, true, [3739, 14688, 20784, 2650, 3103, 4324, 3944, 2374, 2054, 2876, 10053, 12361, 1952, 5298, 5871, 2119, 2957, 2150, 847]⟩,
  ⟨"Rødt", true, true, [1041, 2566, 12917, 630, 612, 884, 848, 1147, 377, 427, 908, 6794, 541, 653, 2057, 447, 1829, 1242, 299]⟩,
  ⟨"Pensjonistpartiet", true, false, [1320, 1595, 1146, 2119, 837, 0, 522, 348, 304, 623, 1386, 674, 0, 0, 1026, 0, 0, 0, 0]⟩,
  ⟨"Miljøpartiet De Grønne", true, true, [374, 1181, 1828, 347, 351, 407, 495, 240, 148, 322, 571, 1083, 109, 196, 834, 125, 343, 255, 77]⟩,
  ⟨"Kystpartiet", true, true, [129, 153, 145, 86, 57, 109, 140, 60, 32, 78, 223, 335, 124, 223, 262, 116, 1139, 954, 976]⟩,
  ⟨"Kristent Samlingsparti", true, false, [250, 307, 292, 0, 173, 202, 299, 244, 164, 317, 687, 615, 0, 488, 230, 128, 225, 152, 163]⟩,
  ⟨"Demokratene i Norge", true, true, [110, 164, 157, 75, 49, 86, 106, 68, 48, 461, 128, 332, 22, 74, 219, 37, 74, 49, 26]⟩,
  ⟨"Norges Kommunistiske Parti", true, false, [0, 0, 115, 0, 0, 99, 0, 0, 0, 34, 61, 145, 0, 0, 107, 0, 66, 70, 0]⟩,
  ⟨"Det Liberale Folkepartiet", true, false, [0, 0, 170, 58, 0, 0, 0, 0, 0, 0, 122, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"SAMT", true, false, [0, 0, 264, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"SALL", true, false, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 241, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"NPAT", true, false, [0, 0, 0, 0, 0, 0, 183, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"VIGRID", true, false, [0, 0, 0, 0, 0, 179, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"AML", true, false, [178, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"Samfunnspartiet", true, false, [0, 0, 72, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 68, 0, 0]⟩,
  ⟨"ES", true, false, [0, 103, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩,
  ⟨"TPF", true, false, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 64, 0, 0]⟩,
  ⟨"NRA", true, false, [0, 0, 54, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]⟩
]

/-- Stortingsvalget 2009 som `Landsvalg`. -/
def stortingsvalg2009 : Landsvalg :=
  standardLandsvalg distriktSeter2009 partier2009

/-- Valgdirektoratets offisielle direktemandater per parti ved stortingsvalget 2009. -/
def offisielleDirekte2009 : List Nat := [64, 38, 27, 6, 9, 4, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

/-- Valgdirektoratets offisielle utjevningsmandater per parti ved stortingsvalget 2009. -/
def offisielleUtjevningKvoter2009 : List Nat := [0, 3, 3, 5, 2, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

/-- Valgdirektoratets offisielle plassering av de 19 utjevningsmandatene i 2009
    (partiindeks i `partier2009` for distrikt 0–18). -/
def offisielleUtjevningDistrikt2009 : List (Option Nat) :=
  [some 5, some 5, some 5, some 3, some 3, some 4, some 3, some 5, some 5, some 3, some 3, some 1, some 2, some 1, some 5, some 2, some 1, some 4, some 2]

theorem stortingsvalg2009_gyldig : GyldigLandsvalg stortingsvalg2009 := by
  refine ⟨distriktSeter2009_krav, List.Perm.refl _, by decide⟩

theorem stortingsvalg2009_harKvalifisert :
    ∃ i, i < stortingsvalg2009.partier.length ∧ partiKvalifisert stortingsvalg2009 i = true :=
  ⟨0, by decide⟩

/-- Stortingsvalget 2009 har et fullstendig og lovlig valgoppgjør med 169 mandater. -/
theorem stortingsvalg2009_oppgjørMulig : ∃ f, GyldigValgoppgjør stortingsvalg2009 f :=
  (komplettValgoppgjørMulig stortingsvalg2009 stortingsvalg2009_gyldig).mpr
    stortingsvalg2009_harKvalifisert

/-! ## Kontrafaktiske sperregrenser på ekte valgdata (jf. NOU 2020: 6 og Dok. 12:27) -/

/-- I 2025 (Venstre 3,69 %) kvalifiserer Venstre (indeks 8) ved 3,0 %, men ikke ved 4,0 %. -/
theorem valg2025_sperre3_kvalifisererVenstre :
    partiKvalifisertMed 30 stortingsvalg2025 8 = true ∧
    partiKvalifisertMed 40 stortingsvalg2025 8 = false := by decide

/-- I 2025 mister både MDG (4,74 %, indeks 6) og KrF (4,20 %, indeks 7) utjevning ved 5,0 %. -/
theorem valg2025_sperre5_utelukkerKrFOgMDG :
    partiKvalifisertMed 40 stortingsvalg2025 6 = true ∧
    partiKvalifisertMed 40 stortingsvalg2025 7 = true ∧
    partiKvalifisertMed 50 stortingsvalg2025 6 = false ∧
    partiKvalifisertMed 50 stortingsvalg2025 7 = false := by decide

/-- I 2021 kvalifiserer både MDG (3,94 %, indeks 7) og KrF (3,80 %, indeks 8) ved 3,0 %. -/
theorem valg2021_sperre3_kvalifisererKrFOgMDG :
    partiKvalifisertMed 30 stortingsvalg2021 7 = true ∧
    partiKvalifisertMed 30 stortingsvalg2021 8 = true ∧
    partiKvalifisertMed 40 stortingsvalg2021 7 = false ∧
    partiKvalifisertMed 40 stortingsvalg2021 8 = false := by decide

/-- I 2017 mister både Venstre (4,37 %, indeks 5) og KrF (4,20 %, indeks 6) utjevning ved 5,0 %. -/
theorem valg2017_sperre5_utelukkerKrFOgVenstre :
    partiKvalifisertMed 40 stortingsvalg2017 5 = true ∧
    partiKvalifisertMed 40 stortingsvalg2017 6 = true ∧
    partiKvalifisertMed 50 stortingsvalg2017 5 = false ∧
    partiKvalifisertMed 50 stortingsvalg2017 6 = false := by decide

/-- I 2013 mister SV (4,09 %, indeks 6) utjevning ved 5,0 %, mens 4,0 % akkurat holder. -/
theorem valg2013_sperre5_utelukkerSV :
    partiKvalifisertMed 40 stortingsvalg2013 6 = true ∧
    partiKvalifisertMed 50 stortingsvalg2013 6 = false := by decide

/-- I 2009 (Venstre 3,88 %, indeks 6) kvalifiserer Venstre ved 3,0 %, men ikke ved 4,0 %. -/
theorem valg2009_sperre3_kvalifisererVenstre :
    partiKvalifisertMed 30 stortingsvalg2009 6 = true ∧
    partiKvalifisertMed 40 stortingsvalg2009 6 = false := by decide

end Grunnloven.Valgdata
