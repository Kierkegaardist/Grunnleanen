import Grunnloven.Selvendring

namespace Grunnloven.Valgkrav

open Selvendring (Tolkning senere)

inductive Regel where
  | nestePeriode
  | ogsåSammePeriode

structure Tilstand where
  regel : Regel
  sisteVedtak : Option Tidspunkt

structure Forslag where
  sak : Endringssak
  nyRegel : Option Regel

def start : Tilstand := ⟨.nestePeriode, none⟩

def frist (r : Regel) (f v : Tidspunkt) : Prop :=
  match r with
  | .nestePeriode => tidskrav f v
  | .ogsåSammePeriode => tidskrav f v ∨
      (innenFrist f ∧ innenFrist v ∧ f.valgperiode = v.valgperiode ∧ f.storting < v.storting)

def krav (r : Regel) (s : Endringssak) : Prop :=
  frist r s.forslag s.vedtak ∧ tallkrav s.tilStede s.ja ∧
  s.forslagKunngjortVedTrykken ∧ s.forenligMedPrinsippene ∧ s.bevarerGrunnlovensÅnd

def tillatt (i : Tolkning) (før : Tilstand) (p : Forslag) : Prop :=
  krav før.regel p.sak ∧ senere før.sisteVedtak p.sak.forslag ∧
  (i = .streng → p.nyRegel ≠ some .ogsåSammePeriode)

def etter (før : Tilstand) (p : Forslag) : Tilstand :=
  ⟨p.nyRegel.getD før.regel, some p.sak.vedtak⟩

theorem åpenStart (p : Forslag) : tillatt .åpen start p ↔ p.sak.modellkrav := by
  simp [tillatt, start, senere]
  rfl

/-- Også en endring av valgkravet må følge regelen som gjelder før vedtaket. -/
theorem førLemping {i før p} (h : tillatt i før p) (g : før.regel = .nestePeriode) :
    p.sak.vedtak.valgperiode = p.sak.forslag.valgperiode + 1 := by
  have k := h.1
  rw [g] at k
  exact k.1.2.2

inductive Forløp (i : Tolkning) : List Forslag → Tilstand → Prop where
  | tom : Forløp i [] start
  | steg {ps før p} : Forløp i ps før → tillatt i før p → Forløp i (ps ++ [p]) (etter før p)

theorem strengtVern {ps slutt} (h : Forløp .streng ps slutt) :
    slutt.regel = .nestePeriode ∧ ∀ p ∈ ps, p.sak.modellkrav := by
  induction h with
  | tom => exact ⟨rfl, by simp⟩
  | @steg ps før p _ lovlig ih =>
    constructor
    · cases e : p.nyRegel with
      | none => simpa [etter, e] using ih.1
      | some r =>
        cases r
        · simp [etter, e]
        · exact absurd e (lovlig.2.2 rfl)
    · intro q hq
      rcases List.mem_append.mp hq with hq | hq
      · exact ih.2 q hq
      obtain rfl := List.mem_singleton.mp hq
      have k := lovlig.1
      rw [ih.1] at k
      exact k

/-- Skal begge vedtak skje i samme periode, er det bare plass til én tidsplan. -/
theorem enesteTidsplan {i før p q} (hp : tillatt i før p) (hq : tillatt i (etter før p) q)
    (samme : p.sak.vedtak.valgperiode = q.sak.vedtak.valgperiode) :
    p.sak.vedtak.storting = 1 ∧ q.sak.forslag.storting = 2 ∧ q.sak.vedtak.storting = 3 := by
  have a := hp.1.1
  have b := hq.1.1
  have c := hq.2.1
  simp only [etter, senere] at c
  unfold frist at a b
  split at a <;> split at b <;> simp only [tidskrav, innenFrist] at a b <;> omega

def lemping : Forslag :=
  ⟨⟨⟨1, 3⟩, ⟨2, 1⟩, 113, 76, True, True, True⟩, some .ogsåSammePeriode⟩

def neste : Forslag :=
  ⟨⟨⟨2, 2⟩, ⟨2, 3⟩, 113, 76, True, True, True⟩, none⟩

theorem åpentEksempel :
    Forløp .åpen [lemping, neste] (etter (etter start lemping) neste) ∧
    ¬ neste.sak.modellkrav := by
  refine ⟨.steg (.steg .tom ?_) ?_, ?_⟩ <;>
    simp [tillatt, krav, frist, senere, start, etter, lemping, neste,
      Endringssak.modellkrav, tidskrav, innenFrist, tallkrav, medlemstall, oppmøtegrense, flertall]

theorem utelukketMedVern {ps slutt} (h : Forløp .streng ps slutt) : neste ∉ ps :=
  fun hm => åpentEksempel.2 ((strengtVern h).2 neste hm)

end Grunnloven.Valgkrav
