import Grunnloven.Selvendring

namespace Grunnloven.Oppmøte

-- Her gjelder «regel» bare oppmøtet. § 121 krever alltid to tredjedeler av stemmene.
open Selvendring (Regel Tolkning Tilstand Forslag start senere etter)

def oppmøtekrav (r : Regel) (t : Nat) : Bool :=
  match r with
  | .toTredjedeler => vedtaksført t
  | .overHalvparten => decide (2 * t > medlemstall)

def krav (r : Regel) (s : Endringssak) : Prop :=
  tidskrav s.forslag s.vedtak ∧
  (s.ja ≤ s.tilStede ∧ s.tilStede ≤ medlemstall ∧ oppmøtekrav r s.tilStede ∧
    flertall s.tilStede s.ja) ∧
  s.forslagKunngjortVedTrykken ∧ s.forenligMedPrinsippene ∧ s.bevarerGrunnlovensÅnd

def tillatt (i : Tolkning) (før : Tilstand) (p : Forslag) : Prop :=
  krav før.regel p.sak ∧ senere før.sisteVedtak p.sak.forslag ∧
  (i = .streng → p.nyRegel ≠ some .overHalvparten)

theorem åpenStart (p : Forslag) : tillatt .åpen start p ↔ p.sak.modellkrav := by
  simp [tillatt, start, senere]
  rfl

theorem førSenking {i før p} (h : tillatt i før p) (g : før.regel = .toTredjedeler) :
    113 ≤ p.sak.tilStede ∧ 76 ≤ p.sak.ja := by
  have k := h.1
  rw [g] at k
  exact ⟨(oppmøtegrense _).mp k.2.1.2.2.1, minsteAntallJa.1 _ _ k.2.1⟩

theorem etterSenking (s : Endringssak) :
    krav .overHalvparten s ↔
      tidskrav s.forslag s.vedtak ∧
      (s.ja ≤ s.tilStede ∧ s.tilStede ≤ 169 ∧ 85 ≤ s.tilStede ∧ flertall s.tilStede s.ja) ∧
      s.forslagKunngjortVedTrykken ∧ s.forenligMedPrinsippene ∧ s.bevarerGrunnlovensÅnd := by
  have grense : oppmøtekrav .overHalvparten s.tilStede ↔ 85 ≤ s.tilStede := by
    change decide (2 * s.tilStede > 169) = true ↔ _
    rw [decide_eq_true_eq]
    omega
  simp only [krav, grense, medlemstall]

theorem minst57 {s : Endringssak} (h : krav .overHalvparten s) : 57 ≤ s.ja := by
  obtain ⟨_, _, t, f⟩ := ((etterSenking s).mp h).2.1
  simp only [flertall, decide_eq_true_eq] at f
  omega

inductive Forløp (i : Tolkning) : List Forslag → Tilstand → Prop where
  | tom : Forløp i [] start
  | steg {ps før p} : Forløp i ps før → tillatt i før p → Forløp i (ps ++ [p]) (etter før p)

/-- Med vern av § 73 sammenfaller alle tillatte steg med fase 8 under streng tolkning. -/
theorem strengtForløp {ps slutt} (h : Forløp .streng ps slutt) :
    Selvendring.Forløp .streng ps slutt := by
  induction h with
  | tom => exact .tom
  | steg _ lovlig ih =>
    apply Selvendring.Forløp.steg ih
    refine ⟨?_, lovlig.2⟩
    have k := lovlig.1
    rw [(Selvendring.strengtVern ih).1] at k ⊢
    exact k

theorem strengtVern {ps slutt} (h : Forløp .streng ps slutt) :
    slutt.regel = .toTredjedeler ∧ ∀ p ∈ ps, p.sak.modellkrav :=
  Selvendring.strengtVern (strengtForløp h)

def senking : Forslag := Selvendring.senking
def neste : Forslag := { Selvendring.neste with sak.tilStede := 85 }

theorem åpentEksempel :
    Forløp .åpen [senking, neste] (etter (etter start senking) neste) ∧
    neste.sak.ja = 57 ∧ ¬ neste.sak.modellkrav := by
  refine ⟨.steg (.steg .tom ?_) ?_, rfl, ?_⟩ <;>
    simp [tillatt, krav, senere, start, etter, senking, neste, Selvendring.senking,
      Selvendring.neste, Endringssak.modellkrav, tidskrav, innenFrist, tallkrav,
      medlemstall, oppmøtekrav, oppmøtegrense, flertall]

end Grunnloven.Oppmøte
