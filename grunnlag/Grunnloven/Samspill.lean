import Grunnloven.Oppmote

namespace Grunnloven.Samspill

open Selvendring (Regel stemmekrav senere)
open Oppmøte (oppmøtekrav)

structure Regler where
  oppmøte : Regel
  flertall : Regel

def opprinnelige : Regler := ⟨.toTredjedeler, .toTredjedeler⟩
def lavereOppmøte : Regler := ⟨.overHalvparten, .toTredjedeler⟩
def lavereFlertall : Regler := ⟨.toTredjedeler, .overHalvparten⟩
def beggeSenket : Regler := ⟨.overHalvparten, .overHalvparten⟩

/-- Vernet angir hvor langt hver regel kan senkes gjennom hele rekken. -/
def innenfor (vern r : Regler) : Prop :=
  (vern.oppmøte = .toTredjedeler → r.oppmøte = .toTredjedeler) ∧
  (vern.flertall = .toTredjedeler → r.flertall = .toTredjedeler)

structure Tilstand where
  regler : Regler
  sisteVedtak : Option Tidspunkt

def start : Tilstand := ⟨opprinnelige, none⟩

structure Forslag where
  sak : Endringssak
  /-- Hele regelparet etter endringen. Ingen endring av paret ved en ordinær sak. -/
  nyeRegler : Option Regler

def etter (før : Tilstand) (p : Forslag) : Tilstand :=
  ⟨p.nyeRegler.getD før.regler, some p.sak.vedtak⟩

def krav (r : Regler) (s : Endringssak)
    (frist : Tidspunkt → Tidspunkt → Prop := tidskrav) : Prop :=
  frist s.forslag s.vedtak ∧
  (s.ja ≤ s.tilStede ∧ s.tilStede ≤ medlemstall ∧ oppmøtekrav r.oppmøte s.tilStede ∧
    stemmekrav r.flertall s.tilStede s.ja) ∧
  s.forslagKunngjortVedTrykken ∧ s.forenligMedPrinsippene ∧ s.bevarerGrunnlovensÅnd

def tillatt (vern : Regler) (før : Tilstand) (p : Forslag) : Prop :=
  krav før.regler p.sak ∧ senere før.sisteVedtak p.sak.forslag ∧
  innenfor vern (etter før p).regler

theorem førsteVedtak (vern : Regler) (p : Forslag) :
    tillatt vern start p ↔ p.sak.modellkrav ∧ innenfor vern (etter start p).regler := by
  simp only [tillatt, start, senere, true_and]
  rfl

inductive Forløp (vern : Regler) : List Forslag → Tilstand → Prop where
  | tom : Forløp vern [] start
  | steg {ps før p} : Forløp vern ps før → tillatt vern før p →
      Forløp vern (ps ++ [p]) (etter før p)

def minsteJa (r : Regler) : Nat :=
  match r.oppmøte, r.flertall with
  | .toTredjedeler, .toTredjedeler => 76
  | .overHalvparten, .overHalvparten => 43
  | _, _ => 57

theorem nedreGrense {vern r s frist} (v : innenfor vern r) (h : krav r s frist) :
    minsteJa vern ≤ s.ja := by
  obtain ⟨_, _, t, f⟩ := h.2.1
  rcases vern with ⟨a, b⟩
  rcases r with ⟨c, d⟩
  cases a <;> cases b <;> cases c <;> cases d <;>
    simp [innenfor, minsteJa, oppmøtekrav, oppmøtegrense, medlemstall, stemmekrav,
      flertall] at v t f ⊢ <;> omega

theorem heleRekken {vern ps slutt} (h : Forløp vern ps slutt) :
    innenfor vern slutt.regler ∧ ∀ p ∈ ps, minsteJa vern ≤ p.sak.ja := by
  induction h with
  | tom => simp [innenfor, start, opprinnelige]
  | steg _ lovlig ih =>
    refine ⟨lovlig.2.2, ?_⟩
    simp only [List.mem_append, List.mem_singleton]
    rintro q (hq | rfl)
    · exact ih.2 q hq
    · exact nedreGrense ih.1 lovlig.1

def første (r : Regler) : Forslag := ⟨Selvendring.senking.sak, some r⟩

def ordinær (periode t j : Nat) : Forslag :=
  ⟨⟨⟨periode, 2⟩, ⟨periode + 1, 1⟩, t, j, True, True, True⟩, none⟩

def andre (t : Nat) : Forslag := { ordinær 2 t 57 with nyeRegler := some beggeSenket }

private theorem førsteTillatt (vern : Regler) : tillatt vern start (første vern) := by
  simp [førsteVedtak, innenfor, etter, første, Selvendring.senking, Endringssak.modellkrav,
    tidskrav, innenFrist, tallkrav, medlemstall, oppmøtegrense, flertall]

/-- Etter ett vedtak når en ordinær sak grensen for hvert av de fire vernene. -/
theorem skarpGrense (vern : Regler) :
    ∃ slutt, Forløp vern [første vern, ordinær 2
      (if vern.oppmøte = .toTredjedeler then 113 else 85) (minsteJa vern)] slutt := by
  refine ⟨_, .steg (.steg .tom (førsteTillatt vern)) ?_⟩
  rcases vern with ⟨a, b⟩
  cases a <;> cases b <;>
    simp [tillatt, krav, innenfor, etter, første, ordinær, Selvendring.senking, senere,
      minsteJa, tidskrav, innenFrist, medlemstall, oppmøtekrav, oppmøtegrense, stemmekrav,
      flertall]

theorem beggeRekkefølger :
    (∃ slutt, Forløp beggeSenket [første lavereOppmøte, andre 85, ordinær 3 85 43] slutt) ∧
    (∃ slutt, Forløp beggeSenket [første lavereFlertall, andre 113, ordinær 3 85 43] slutt) := by
  constructor <;> refine ⟨_, .steg (.steg (.steg .tom ?_) ?_) ?_⟩ <;>
    simp [tillatt, krav, innenfor, start, opprinnelige, etter, første, andre, ordinær,
      Selvendring.senking, senere, beggeSenket, lavereOppmøte, lavereFlertall,
      tidskrav, innenFrist, medlemstall, oppmøtekrav, oppmøtegrense, stemmekrav, flertall]

end Grunnloven.Samspill
