import Grunnloven.Samspill
import Grunnloven.Valgkrav

namespace Grunnloven.TreRegler

open Selvendring (Tolkning senere stemmekrav)
open Samspill (Regler opprinnelige beggeSenket krav)
open Valgkrav (Regel frist)

structure Tilstand where
  tall : Regler
  valg : Regel
  sisteVedtak : Option Tidspunkt

structure Forslag where
  sak : Endringssak
  nyeTall : Option Regler
  nyttValgkrav : Option Regel

def start : Tilstand := ⟨opprinnelige, .nestePeriode, none⟩

def etter (før : Tilstand) (p : Forslag) : Tilstand :=
  ⟨p.nyeTall.getD før.tall, p.nyttValgkrav.getD før.valg, some p.sak.vedtak⟩

/-- Bare valgkravet kan ha fast vern i dette forsøket. -/
def tillatt (i : Tolkning) (før : Tilstand) (p : Forslag) : Prop :=
  krav før.tall p.sak (frist før.valg) ∧ senere før.sisteVedtak p.sak.forslag ∧
  (i = .streng → (etter før p).valg = .nestePeriode)

theorem førsteVedtak (i : Tolkning) (p : Forslag) :
    tillatt i start p ↔ p.sak.modellkrav ∧
      (i = .streng → (etter start p).valg = .nestePeriode) := by
  simp only [tillatt, start, senere, true_and]
  rfl

theorem minst43 {i før p} (h : tillatt i før p) : 43 ≤ p.sak.ja :=
  Samspill.nedreGrense (vern := beggeSenket) (by simp [Samspill.innenfor, beggeSenket]) h.1

/-- Fra start krever 43 ja i samme periode at alle tre regler ble endret samtidig. -/
theorem sammePeriode {i p q} (hp : tillatt i start p) (hq : tillatt i (etter start p) q)
    (samme : p.sak.vedtak.valgperiode = q.sak.vedtak.valgperiode) (ja : q.sak.ja = 43) :
    i = .åpen ∧ (etter start p).tall = beggeSenket ∧
    (etter start p).valg = .ogsåSammePeriode ∧
    p.sak.vedtak.storting = 1 ∧ q.sak.forslag.storting = 2 ∧ q.sak.vedtak.storting = 3 := by
  have a := ((førsteVedtak i p).mp hp).1.1
  have b := hq.1.1
  have c := hq.2.1
  simp only [etter, senere] at c
  have v : (etter start p).valg = .ogsåSammePeriode := by
    unfold frist at b
    split at b
    · unfold tidskrav at b
      omega
    · assumption
  refine ⟨?_, ?_, v, ?_⟩
  · cases i with
    | åpen => rfl
    | streng => rw [hp.2.2 rfl] at v; contradiction
  · have g := Samspill.nedreGrense (vern := (etter start p).tall) ⟨id, id⟩ hq.1
    generalize (etter start p).tall = r at g ⊢
    obtain ⟨m, f⟩ := r
    cases m <;> cases f <;> simp [Samspill.minsteJa, ja, beggeSenket] at g ⊢
  · rw [v] at b
    simp only [frist, tidskrav, innenFrist] at a b
    omega

theorem tidligst {i p q} (hp : tillatt i start p) (hq : tillatt i (etter start p) q)
    (ja : q.sak.ja = 43) :
    p.sak.vedtak.valgperiode < q.sak.vedtak.valgperiode ∨
    (p.sak.vedtak.valgperiode = q.sak.vedtak.valgperiode ∧ q.sak.vedtak.storting = 3) := by
  by_cases lik : p.sak.vedtak.valgperiode = q.sak.vedtak.valgperiode
  · exact .inr ⟨lik, (sammePeriode hp hq lik ja).2.2.2.2.2⟩
  have b := hq.1.1
  have c := hq.2.1
  simp only [etter, senere] at c
  unfold frist at b
  split at b <;> simp only [tidskrav] at b <;> omega

/-- Med vern må det gå minst ett valg mellom to påfølgende vedtak. -/
theorem medVern {før p q} (hp : tillatt .streng før p) (hq : tillatt .streng (etter før p) q) :
    p.sak.vedtak.valgperiode + 1 ≤ q.sak.vedtak.valgperiode ∧
    1 ≤ q.sak.vedtak.storting := by
  have b := hq.1.1
  rw [hp.2.2 rfl] at b
  have c := hq.2.1
  simp only [etter, senere] at c
  simp only [frist, tidskrav, innenFrist] at b
  omega

def senking (v : Option Regel) : Forslag :=
  ⟨Valgkrav.lemping.sak, some beggeSenket, v⟩

def ordinær (tid : Tidspunkt) : Forslag :=
  ⟨⟨⟨2, 2⟩, tid, 85, 43, True, True, True⟩, none, none⟩

theorem beggeGrenser :
    (let p := senking (some .ogsåSammePeriode)
     tillatt .åpen start p ∧ tillatt .åpen (etter start p) (ordinær ⟨2, 3⟩)) ∧
    (let p := senking none
     tillatt .streng start p ∧ tillatt .streng (etter start p) (ordinær ⟨3, 1⟩)) := by
  simp [tillatt, krav, frist, senere, start, etter, senking, ordinær, Valgkrav.lemping,
    opprinnelige, beggeSenket, tidskrav, innenFrist, medlemstall, Oppmøte.oppmøtekrav,
    oppmøtegrense, stemmekrav, flertall]

/-- Hvert steg prøves før de nye reglene trer i kraft. -/
def rekke (i : Tolkning) (før : Tilstand) : List Forslag → Prop
  | [] => True
  | p :: ps => tillatt i før p ∧ rekke i (etter før p) ps

theorem heleRekken {i før ps} (h : rekke i før ps) : ∀ p ∈ ps, 43 ≤ p.sak.ja := by
  induction ps generalizing før with
  | nil => simp
  | cons p ps ih =>
    rw [rekke] at h
    exact List.forall_mem_cons.mpr ⟨minst43 h.1, ih h.2⟩

def antall (k : Nat) (ps : List Forslag) : Nat :=
  ps.countP fun p => p.sak.vedtak.valgperiode == k

private theorem avstand {i før p q} (hp : tillatt i før p) (hq : tillatt i (etter før p) q) :
    p.sak.vedtak.valgperiode < q.sak.vedtak.valgperiode ∨
    (i = .åpen ∧ p.sak.vedtak.valgperiode = q.sak.vedtak.valgperiode ∧
      p.sak.vedtak.storting = 1 ∧ q.sak.vedtak.storting = 3) := by
  cases i with
  | streng => exact .inl (medVern hp hq).1
  | åpen =>
    have a := hp.1.1
    have b := hq.1.1
    have c := hq.2.1
    simp only [etter, senere] at c
    simp only [true_and]
    unfold frist at a b
    split at a <;> split at b <;> simp only [tidskrav, innenFrist] at a b <;> omega

/-- Starter rekken etter perioden, er antallet null. Starter den på tredje
storting i perioden, er det ikke plass til et nytt vedtak der. -/
private theorem fraFørste {i før p ps} (h : rekke i før (p :: ps)) (k : Nat) :
    (k < p.sak.vedtak.valgperiode → antall k (p :: ps) = 0) ∧
    (k = p.sak.vedtak.valgperiode → p.sak.vedtak.storting = 3 → antall k (p :: ps) = 1) ∧
    antall k (p :: ps) ≤ if i = .streng then 1 else 2 := by
  induction ps generalizing før p with
  | nil =>
    simp [antall, List.countP_cons]
    split <;> split <;> omega
  | cons q qs ih =>
    rw [rekke] at h
    obtain ⟨tom, siste, grense⟩ := ih h.2
    have d := avstand h.1 h.2.1
    rw [show antall k (p :: q :: qs) = antall k (q :: qs) +
        (if p.sak.vedtak.valgperiode = k then 1 else 0) by
      simp [antall, List.countP_cons]]
    by_cases lik : p.sak.vedtak.valgperiode = k
    · simp only [lik, ↓reduceIte]
      rcases d with senere | ⟨rfl, samme, første, tredje⟩
      · rw [tom (by omega)]
        split <;> omega
      · rw [siste (by omega) tredje]
        simp [første]
    · simp only [lik, ↓reduceIte, Nat.add_zero]
      exact ⟨fun lt => tom (by omega), fun eq => False.elim (lik eq.symm), grense⟩

theorem periodegrense {i før ps} (h : rekke i før ps) (k : Nat) :
    antall k ps ≤ if i = .streng then 1 else 2 := by
  cases ps with
  | nil => exact Nat.zero_le _
  | cons => exact (fraFørste h k).2.2

theorem skarpeGrenser :
    (∃ ps, rekke .åpen start ps ∧ antall 2 ps = 2) ∧
    (∃ ps, rekke .streng start ps ∧ antall 2 ps = 1) := by
  exact ⟨⟨[senking (some .ogsåSammePeriode), ordinær ⟨2, 3⟩],
    ⟨beggeGrenser.1.1, beggeGrenser.1.2, trivial⟩, rfl⟩,
    ⟨[senking none, ordinær ⟨3, 1⟩], ⟨beggeGrenser.2.1, beggeGrenser.2.2, trivial⟩, rfl⟩⟩

end Grunnloven.TreRegler
