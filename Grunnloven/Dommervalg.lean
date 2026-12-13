import Grunnloven.Dommerbytte

namespace Grunnloven.Prins

open Domstoler

/-! ## §§ 37 og 88. Prinsens sak og Høyesterett -/

/-- To lesninger av «dømmer i siste instans» i § 88. Etter `kan` er
    Høyesterett øverste instans når en sak kommer dit. Etter `må` skal en
    anket sak kunne avgjøres der, med mindre loven begrenser adgangen. -/
inductive Lesning where
  | kan | må
  deriving DecidableEq

/-- Saken gjelder prinsens personlige ansvar, og en utpekt dommer har dømt
    i første instans. `anket` sier om saken bringes inn for Høyesterett,
    `lovBegrenser` om loven sperrer adgangen, `hrUtpekt` om Kongen har
    utpekt Høyesterett i saken og `hrAvgjør` om Høyesterett avgjør den. -/
def ankeforløp (l : Lesning) (anket lovBegrenser hrUtpekt hrAvgjør : Bool) : Prop :=
  (l = .må → anket → lovBegrenser = false → hrAvgjør) ∧
    (hrAvgjør → anket) ∧
    (hrAvgjør → Arv.rettDommer false hrUtpekt)

/-- Høyesterett kan avgjøre eller la være nøyaktig når ingen av §§ 37
    og 88 sperrer valget. Konflikt oppstår bare under `må`, ved anke uten
    lovbegrensning og uten utpeking. -/
theorem høyesterettISaken (l : Lesning) (anket lov utpekt : Bool) :
    (∃ avgjør, ankeforløp l anket lov utpekt avgjør) ↔
      l = .kan ∨ anket = false ∨ lov = true ∨ utpekt = true := by
  cases l <;> cases anket <;> cases lov <;> cases utpekt <;>
    simp [ankeforløp, Arv.rettDommer]

/-- Kongen kan alltid utpeke Høyesterett. Da finnes et lovlig forløp
    under begge lesninger, og dommen kan ikke ankes videre. -/
theorem utpekingAvHøyesterett (l : Lesning) (anket lov : Bool) :
    (∃ avgjør, ankeforløp l anket lov true avgjør) ∧
      domKanAnkes .høyesterett = some false :=
  ⟨(høyesterettISaken l anket lov true).mpr (.inr (.inr (.inr rfl))), rfl⟩

/-! ## §§ 90 og 95. Utsatt utnevnelse og rimelig tid -/

/-- Fristen er det konkrete innholdet i «rimelig tid» for saken. `klar`
    er første dag da både høring og innstilling foreligger for den nye
    dommeren, om den dagen kommer. `annenDommer` sier om en allerede
    utnevnt dommer kan ta saken fra dag 0. -/
structure Tidsplan where
  frist : Nat
  klar : Option Nat
  annenDommer : Bool

/-- `nyDommer` sier om saken avgjøres av den nye dommeren. Utnevnelsen
    skjer dag `u` og avgjørelsen dag `d`. -/
def lovligTidsplan (t : Tidsplan) (nyDommer : Bool) (u d : Nat) : Prop :=
  (nyDommer → (∃ r, t.klar = some r ∧ r ≤ u) ∧ u ≤ d) ∧
    (nyDommer = false → t.annenDommer) ∧
    d ≤ t.frist

/-- Saken kan avgjøres innen fristen nøyaktig når en annen dommer er
    tilgjengelig eller høring og innstilling foreligger innen fristen. -/
theorem rimeligTidMulig (t : Tidsplan) :
    (∃ n u d, lovligTidsplan t n u d) ↔
      t.annenDommer ∨ ∃ r, t.klar = some r ∧ r ≤ t.frist := by
  constructor
  · rintro ⟨n, u, d, h, a, f⟩
    cases n
    · exact .inl (a rfl)
    · obtain ⟨⟨r, k, ru⟩, ud⟩ := h rfl
      exact .inr ⟨r, k, by omega⟩
  · rintro (a | ⟨r, k, rf⟩)
    · exact ⟨false, 0, 0, by simp, fun _ => a, Nat.zero_le _⟩
    · exact ⟨true, r, r, fun _ => ⟨⟨r, k, Nat.le_refl _⟩, Nat.le_refl _⟩,
        by simp, rf⟩

/-! ## §§ 37 og 95. Utpeking og sikret uavhengighet -/

/-- Forutsetning: en dommer er sikret uavhengig i saken når det ikke er
    Kongen selv, dommeren har vern mot avsetting fra den som utpeker, og
    ingen gir instruks i saken. -/
structure Valg where
  kongenSelv : Bool
  vern : Bool
  instruks : Bool

def sikretUavhengig (v : Valg) : Bool :=
  !v.kongenSelv && v.vern && !v.instruks

/-- § 37 krever Kongen selv eller en dommer han har utpekt. § 95 andre
    ledd prøves gjennom `sikretUavhengig`. -/
def forenlig (v : Valg) (utpekt : Bool) : Prop :=
  Arv.rettDommer v.kongenSelv utpekt ∧ sikretUavhengig v

theorem utpekingForenlig (v : Valg) (utpekt : Bool) :
    forenlig v utpekt ↔
      v.kongenSelv = false ∧ utpekt ∧ v.vern ∧ v.instruks = false := by
  obtain ⟨k, e, i⟩ := v
  cases k <;> cases e <;> cases i <;> cases utpekt <;>
    simp [forenlig, sikretUavhengig, Arv.rettDommer]

/-- Kongen kan dømme selv etter § 37, men ikke samtidig oppfylle
    forutsetningen. Han kan alltid utpeke en vernet dommer uten instruks. -/
theorem utpekingLøser (vern instruks utpekt : Bool) :
    ¬forenlig ⟨true, vern, instruks⟩ utpekt ∧ forenlig ⟨false, true, false⟩ true := by
  simp [utpekingForenlig]

end Grunnloven.Prins
