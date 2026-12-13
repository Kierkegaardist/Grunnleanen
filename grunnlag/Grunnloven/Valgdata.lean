import Grunnloven.Valgoppgjor

/-!
# Offisielle valgdata for stortingsvalgene 2021 og 2025

Kilde: Valgdirektoratet (`valgresultat.no/api/2021/st` og `valgresultat.no/api/2025/st`),
endelig oppgjør over alle 19 valgdistrikter, uten blanke stemmer (jf. valgloven § 11-7).
Strukturert speil ligger i `kilder/valgdata_2021_2025.json`.

I begge valgene reproduserer den formelle modellen i `Grunnloven.Valgoppgjor` samtlige
150 direktemandater og samtlige 19 utjevningsmandater distrikt for distrikt uten avvik
mot Valgdirektoratets offisielle oppgjør (kontrollert med `#guard` i
`tester/Valgoppgjor.lean` og i `tester/kontroller.cjs`).
-/

namespace Grunnloven.Valgdata

open Grunnloven.Valg
open Grunnloven.Valgoppgjor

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

end Grunnloven.Valgdata
