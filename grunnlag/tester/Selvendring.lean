import Grunnloven.Selvendring

open Grunnloven Grunnloven.Selvendring

-- §§ 73 og 121: Med 76 ja setter oppmøtet nedre grense og flertallet øvre.
theorem oppmøteMed76Ja (t : Nat) : tallkrav t 76 ↔ t = 113 ∨ t = 114 := by
  simp only [tallkrav, oppmøtegrense, stemmegrense, medlemstall]
  omega

-- Prøv fristene uavhengig av sammenligningen med JavaScript.
example :
    tidskrav ⟨1, 1⟩ ⟨2, 3⟩ ∧ tidskrav ⟨1, 3⟩ ⟨2, 1⟩ ∧
    ¬ tidskrav ⟨1, 0⟩ ⟨2, 1⟩ ∧ ¬ tidskrav ⟨1, 4⟩ ⟨2, 1⟩ ∧
    ¬ tidskrav ⟨1, 1⟩ ⟨2, 0⟩ ∧ ¬ tidskrav ⟨1, 1⟩ ⟨2, 4⟩ ∧
    ¬ tidskrav ⟨1, 1⟩ ⟨1, 3⟩ ∧ ¬ tidskrav ⟨1, 3⟩ ⟨3, 1⟩ := by
  unfold tidskrav innenFrist
  decide

-- § 121: Bare valgperioden for avgjørelsen varierer.
example :
    let sak : Nat → Endringssak := fun periode =>
      ⟨⟨1, 3⟩, ⟨periode, 1⟩, 169, 169, True, True, True⟩
    (sak 2).modellkrav ∧ ¬ (sak 3).modellkrav := by
  constructor
  · simp [Endringssak.modellkrav, tidskrav, innenFrist, fulltOppmøte]
  · exact ingenUtsattAvgjørelse _ (by decide)

-- § 121: Bare de to kunngjøringene varierer.
example :
    let sak : Prop → Endringssak := fun trykt =>
      ⟨⟨1, 3⟩, ⟨2, 1⟩, 113, 76, trykt, True, True⟩
    let etterpå : Prop → EtterVedtak := fun trykt => ⟨True, True, True, trykt⟩
    ¬ (sak False).modellkrav ∧ (sak True).modellkrav ∧
    ¬ (sak False).fulgtOpp (etterpå False) ∧
    ¬ (sak False).fulgtOpp (etterpå True) ∧
    ¬ (sak True).fulgtOpp (etterpå False) ∧
    (sak True).fulgtOpp (etterpå True) := by
  simp [Endringssak.fulgtOpp, Endringssak.modellkrav, tidskrav, innenFrist,
    tallkrav, oppmøtegrense, stemmegrense, medlemstall]

example (s : Endringssak) :
    ¬ s.fulgtOpp ⟨False, True, True, True⟩ ∧
    ¬ s.fulgtOpp ⟨True, False, True, True⟩ ∧
    ¬ s.fulgtOpp ⟨True, True, False, True⟩ := by
  simp [Endringssak.fulgtOpp]

-- To ordinære saker. Bare stortinget som mottar det andre forslaget varierer.
example (i : Tolkning) :
    let første := { senking with nyRegel := none }
    let før := etter start første
    let sak : Nat → Forslag := fun nr =>
      ⟨⟨⟨2, nr⟩, ⟨3, 3⟩, 113, 76, True, True, True⟩, none⟩
    første.sak.modellkrav ∧ tillatt i start første ∧
    (sak 1).sak.modellkrav ∧ ¬ tillatt i før (sak 1) ∧
    (sak 2).sak.modellkrav ∧ tillatt i før (sak 2) := by
  simp [etter, start, senking, tilleggTilModellkrav, senere, Endringssak.modellkrav,
    tidskrav, innenFrist, tallkrav, medlemstall, oppmøtegrense, flertall]

-- Selv enstemmighet opphever ikke det særskilte vernet.
example :
    let p := { senking with sak.ja := 113 }
    tillatt .åpen start p ∧ ¬ tillatt .streng start p := by
  simp [start, senking, tilleggTilModellkrav, senere, Endringssak.modellkrav,
    tidskrav, innenFrist, tallkrav, medlemstall, oppmøtegrense, flertall]

def prøv (streng senk : Bool) (t j : Nat) (f v : Tidspunkt)
    (trykt prinsipper ånd : Bool) : Bool :=
  let i := if streng then Tolkning.streng else .åpen
  let s : Endringssak := ⟨f, v, t, j, trykt, prinsipper, ånd⟩
  if senk then
    @decide (tillatt i start ⟨s, some .overHalvparten⟩) (by
      unfold tillatt krav tidskrav innenFrist senere start
      dsimp [s]
      infer_instance)
  else
    @decide (tillatt i (etter start senking) ⟨s, none⟩) (by
      unfold tillatt krav tidskrav innenFrist senere etter senking
      dsimp [s]
      infer_instance)

def main : IO Unit := do
  for streng in [false, true] do
    for senk in [false, true] do
      for (t, j) in [(0,0), (112,112), (113,56), (113,57), (113,75), (113,76),
          (113,114), (114,57), (114,58), (169,112), (169,113), (170,170)] do
        for (f, v) in [((1,3),(2,1)), ((2,1),(3,1)), ((2,2),(3,1)), ((2,3),(3,3)), ((2,4),(3,1)),
            ((2,2),(2,1)), ((2,2),(4,1)), ((2,2),(3,4)), ((3,1),(4,1)), ((2,0),(3,1)), ((2,2),(3,0))] do
          for a in [false, true] do
            for b in [false, true] do
              for c in [false, true] do
                IO.println (prøv streng senk t j ⟨f.1, f.2⟩ ⟨v.1, v.2⟩ a b c)
