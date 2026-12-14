import Grunnloven

open Grunnloven.Valg
open Grunnloven.Valgoppgjor
open Grunnloven.Valgdata

-- § 57 og valgloven § 11-3: 2025-mandatene fra befolknings- og arealtall.
private def distrikter2025 : List ValgdistriktGrunnlag := [
  ⟨311000, 4182⟩, ⟨728000, 5894⟩, ⟨717710, 454⟩, ⟨199000, 27397⟩,
  ⟨173000, 25192⟩, ⟨268000, 14910⟩, ⟨255000, 2225⟩, ⟨176000, 15298⟩,
  ⟨120000, 9155⟩, ⟨192000, 7278⟩, ⟨499000, 9377⟩, ⟨535000, 15438⟩,
  ⟨109000, 18623⟩, ⟨270000, 15101⟩, ⟨343000, 18840⟩, ⟨135000, 22412⟩,
  ⟨243000, 38155⟩, ⟨169000, 25877⟩, ⟨75000, 48631⟩
]

example : distriktskrav (fordelDistrikter distrikter2025) :=
  fordelDistrikter_krav distrikter2025 rfl

#guard fordelDistrikter distrikter2025 == distriktSeter2025

-- Minstekrav på fire mandater slår inn for et lite distrikt.
private def distrikterMedLite : List ValgdistriktGrunnlag :=
  List.replicate 18 ⟨1000000, 1000⟩ ++ [⟨100, 1⟩]

example : distriktskrav (fordelDistrikter distrikterMedLite) :=
  fordelDistrikter_krav distrikterMedLite rfl

#guard (fordelDistrikter distrikterMedLite).getD 18 0 == 4

-- Konstruktiv omregning etter § 11-7 femte ledd og 169 mandater samlet.
private def lokalStemmeliste (lokalt ellers : Nat) (distrikt : Nat) : List Nat :=
  (List.range distrikter).map fun k => if k == distrikt then lokalt else ellers

private def omregningValg : Landsvalg :=
  standardLandsvalg distriktSeter2025 [
    ⟨"Fjordlista", true, true, (List.range distrikter).map fun k => if 16 ≤ k then 100 else 1000⟩,
    ⟨"Lyngpartiet", true, true, (List.range distrikter).map fun k => if 16 ≤ k then 100 else 1000⟩,
    ⟨"Måkelista", true, true, (List.range distrikter).map fun k => if 16 ≤ k then 100 else 1000⟩,
    ⟨"Kystpartiet", true, true, (List.range distrikter).map fun k => if 16 ≤ k then 1000 else 1⟩
  ]

#guard (utjevningsRunder omregningValg).length == 2
#guard (beregnUtjevningskvoter omregningValg).isSome

example : GyldigLandsvalg omregningValg := by decide
example : beregningStemmer (landspartier omregningValg) (totaltStemmer omregningValg) :=
  beregningStemmerKonstruktiv omregningValg (by decide)
example : ∃ f, GyldigValgoppgjør omregningValg f :=
  (komplettValgoppgjørMulig omregningValg (by decide)).mpr ⟨0, by decide⟩

-- Ett parti på nøyaktig 4 % får alle de 19 utjevningsmandatene.
private def ettPartiValg : Landsvalg :=
  standardLandsvalg distriktSeter2025 [
    ⟨"Fjordlista", true, false, lokalStemmeliste 0 456 18⟩,
    ⟨"Lyngpartiet", true, true, List.replicate distrikter 19⟩,
    ⟨"Måkelista", true, false, (List.range distrikter).map fun k => if k == 17 then 0 else if k == 18 then 48 else 24⟩
  ]

#guard landsStemmer ettPartiValg 1 * 25 == totaltStemmer ettPartiValg
#guard beregnUtjevningskvoter ettPartiValg == some [0, 19, 0]
#guard fordelUtjevning ettPartiValg == List.replicate distrikter (some 1)

example : ∃ f, GyldigValgoppgjør ettPartiValg f :=
  (komplettValgoppgjørMulig ettPartiValg (by decide)).mpr ⟨1, by decide⟩

-- Funn 145: 26 like store partier under 4 % gir intet lovlig oppgjør.
private def like26Valg : Landsvalg :=
  standardLandsvalg distriktSeter2025
    ((List.range 26).map fun p => ⟨s!"Parti{p}", true, true, List.replicate distrikter 100⟩)

#guard (beregnUtjevningskvoter like26Valg).isNone
#guard fordelUtjevning like26Valg == List.replicate distrikter none

example : ¬∃ f, GyldigValgoppgjør like26Valg f := by
  apply ingenKvalifisererHeleValget
  intro i hi
  have : i < 26 := by simpa [like26Valg, standardLandsvalg] using hi
  revert i
  decide

-- Funn 145: stort parti mangler ett distrikt, øvrige under 4 %.
private def regionaltValg : Landsvalg :=
  standardLandsvalg distriktSeter2025
    (⟨"Fjordlista", true, false, lokalStemmeliste 0 400 18⟩ ::
      List.replicate 16 ⟨"Småparti", true, true, List.replicate distrikter 37⟩)

#guard (beregnUtjevningskvoter regionaltValg).isNone

example : ¬∃ f, GyldigValgoppgjør regionaltValg f := by
  apply ingenKvalifisererHeleValget
  intro i hi
  have : i < 17 := by simpa [regionaltValg, standardLandsvalg] using hi
  revert i
  decide

-- Offisielle valgdata for stortingsvalget 2021 (Valgdirektoratet, 26 lister, 3 omregningsrunder).
#guard direkteTabell stortingsvalg2021 == offisielleDirekte2021
#guard beregnUtjevningskvoter stortingsvalg2021 == some offisielleUtjevningKvoter2021
#guard fordelUtjevning stortingsvalg2021 == offisielleUtjevningDistrikt2021
#guard (utjevningsRunder stortingsvalg2021).length == 3

example : ∃ f, GyldigValgoppgjør stortingsvalg2021 f := stortingsvalg2021_oppgjørMulig

-- Offisielle valgdata for stortingsvalget 2025 (Valgdirektoratet, 22 lister, 2 omregningsrunder).
#guard direkteTabell stortingsvalg2025 == offisielleDirekte2025
#guard beregnUtjevningskvoter stortingsvalg2025 == some offisielleUtjevningKvoter2025
#guard fordelUtjevning stortingsvalg2025 == offisielleUtjevningDistrikt2025
#guard (utjevningsRunder stortingsvalg2025).length == 2

example : ∃ f, GyldigValgoppgjør stortingsvalg2025 f := stortingsvalg2025_oppgjørMulig

-- Offisielle valgdata for stortingsvalget 2017 (Valgdirektoratet, 24 lister, 1 omregningsrunde).
#guard direkteTabell stortingsvalg2017 == offisielleDirekte2017
#guard beregnUtjevningskvoter stortingsvalg2017 == some offisielleUtjevningKvoter2017
#guard fordelUtjevning stortingsvalg2017 == offisielleUtjevningDistrikt2017
#guard (utjevningsRunder stortingsvalg2017).length == 1

example : ∃ f, GyldigValgoppgjør stortingsvalg2017 f := stortingsvalg2017_oppgjørMulig

-- Offisielle valgdata for stortingsvalget 2013 (Valgdirektoratet, 21 lister, 1 omregningsrunde).
#guard direkteTabell stortingsvalg2013 == offisielleDirekte2013
#guard beregnUtjevningskvoter stortingsvalg2013 == some offisielleUtjevningKvoter2013
#guard fordelUtjevning stortingsvalg2013 == offisielleUtjevningDistrikt2013
#guard (utjevningsRunder stortingsvalg2013).length == 1

example : ∃ f, GyldigValgoppgjør stortingsvalg2013 f := stortingsvalg2013_oppgjørMulig

-- Offisielle valgdata for stortingsvalget 2009 (Valgdirektoratet, 24 lister, 2 omregningsrunder).
#guard direkteTabell stortingsvalg2009 == offisielleDirekte2009
#guard beregnUtjevningskvoter stortingsvalg2009 == some offisielleUtjevningKvoter2009
#guard fordelUtjevning stortingsvalg2009 == offisielleUtjevningDistrikt2009
#guard (utjevningsRunder stortingsvalg2009).length == 2

example : ∃ f, GyldigValgoppgjør stortingsvalg2009 f := stortingsvalg2009_oppgjørMulig

-- Kontrafaktiske sperregrenser (3 %, 4 %, 5 %, jf. NOU 2020: 6) på ekte valgdata.
#guard beregnUtjevningskvoterMedSperre 40 stortingsvalg2025 == some offisielleUtjevningKvoter2025
#guard beregnUtjevningskvoterMedSperre 30 stortingsvalg2025 != some offisielleUtjevningKvoter2025
#guard beregnUtjevningskvoterMedSperre 50 stortingsvalg2017 != some offisielleUtjevningKvoter2017
#guard beregnUtjevningskvoterMedSperre 30 stortingsvalg2009 != some offisielleUtjevningKvoter2009

example : ¬∃ f, GyldigValgoppgjørMedSperre 50 like26Valg f :=
  høyereSperreBevarerMotstrid145 (s1 := 40) (by decide) like26Valg (by decide) (by
    intro ⟨f, hf⟩
    have hf40 : GyldigValgoppgjør like26Valg f := (gyldigValgoppgjørMedSperre_40 _ _).mp hf
    exact (ingenKvalifisererHeleValget like26Valg (by
      intro i hi
      have : i < 26 := by simpa [like26Valg, standardLandsvalg] using hi
      revert i
      decide)) ⟨f, hf40⟩)

-- Kjører for eksakt sammenligning med landsvalgregler.js i tester/kontroller.cjs.
private def rens (s : String) : String :=
  String.ofList (s.toList.filter fun c => c != '\r' && c != ' ' && c != '\t')

private def parseNat (s : String) : Nat :=
  (rens s).toNat!

private def parseBool (s : String) : Bool :=
  let t := rens s
  t == "1" || t == "true"

private def parseCsvNats (s : String) : List Nat :=
  let t := rens s
  if t.isEmpty then [] else (t.splitOn ",").map parseNat

private def parseDistrikt (s : String) : ValgdistriktGrunnlag :=
  match s.splitOn "," with
  | [inn, km] => ⟨parseNat inn, parseNat km⟩
  | _ => ⟨0, 0⟩

private def parseParti (idx : Nat) (s : String) : Parti :=
  match s.splitOn "," with
  | reg :: alle :: stemmer =>
    ⟨s!"P{idx}", parseBool reg, parseBool alle, stemmer.map parseNat⟩
  | _ => ⟨s!"P{idx}", false, false, []⟩

private def kjørLinje (linje : String) : IO String := do
  let felt := linje.splitOn "|"
  match felt with
  | ["D", data] =>
    let grunnlag := (data.splitOn ";").map parseDistrikt
    let seter := fordelDistrikter grunnlag
    pure ("D|" ++ String.intercalate "," (seter.map toString))
  | ["V", seterStr, loddStr, partierStr] =>
    let seter := parseCsvNats seterStr
    let lodd := parseCsvNats loddStr
    let partierRaw := partierStr.splitOn ";"
    let partier := (List.range partierRaw.length).map fun i =>
      parseParti i (partierRaw.getD i "")
    let v : Landsvalg := ⟨seter, partier, lodd⟩
    let direkte := direkteTabell v
    let kvOpt := beregnUtjevningskvoter v
    let utj := fordelUtjevning v
    let status := if kvOpt.isSome then "ok" else "motstrid_145"
    let runderStr := match kvOpt with
      | none => ""
      | some _ => String.intercalate ";" ((utjevningsRunder v).map fun (r : List Nat) =>
          String.intercalate "," (r.map toString))
    let kvoter := kvOpt.getD (List.replicate v.partier.length 0)
    let utjStr := String.intercalate "," (utj.map fun o =>
      match o with | none => "-" | some p => toString p)
    pure s!"V|{status}|{String.intercalate "," (direkte.map toString)}|{runderStr}|{String.intercalate "," (kvoter.map toString)}|{utjStr}"
  | ["S", sperreStr, seterStr, loddStr, partierStr] =>
    let sp := parseNat sperreStr
    let seter := parseCsvNats seterStr
    let lodd := parseCsvNats loddStr
    let partierRaw := partierStr.splitOn ";"
    let partier := (List.range partierRaw.length).map fun i =>
      parseParti i (partierRaw.getD i "")
    let v : Landsvalg := ⟨seter, partier, lodd⟩
    let direkte := direkteTabell v
    let kvOpt := beregnUtjevningskvoterMedSperre sp v
    let utj := fordelUtjevningMedSperre sp v
    let status := if kvOpt.isSome then "ok" else "motstrid_145"
    let runderStr := match kvOpt with
      | none => ""
      | some _ => String.intercalate ";" ((utjevningsRunderMedSperre sp v).map fun (r : List Nat) =>
          String.intercalate "," (r.map toString))
    let kvoter := kvOpt.getD (List.replicate v.partier.length 0)
    let utjStr := String.intercalate "," (utj.map fun o =>
      match o with | none => "-" | some p => toString p)
    pure s!"S|{sp}|{status}|{String.intercalate "," (direkte.map toString)}|{runderStr}|{String.intercalate "," (kvoter.map toString)}|{utjStr}"
  | _ => throw (IO.userError s!"Ukjent testlinje: {linje}")

def main : IO Unit := do
  let innhold ← (← IO.getStdin).readToEnd
  for linje in innhold.splitOn "\n" do
    let l := rens linje
    if !l.isEmpty then
      IO.println (← kjørLinje l)
