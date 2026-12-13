import Grunnloven.Grunnlovsendring

namespace Grunnloven.Selvendring

inductive Regel where
  | toTredjedeler
  | overHalvparten
  deriving DecidableEq

inductive Tolkning where
  | åpen
  | streng
  deriving DecidableEq

structure Tilstand where
  regel : Regel
  sisteVedtak : Option Tidspunkt

def start : Tilstand := ⟨.toTredjedeler, none⟩

structure Forslag where
  sak : Endringssak
  /-- Ingen ny regel betyr en ordinær endring. -/
  nyRegel : Option Regel

def stemmekrav (r : Regel) (t j : Nat) : Bool :=
  match r with
  | .toTredjedeler => flertall t j
  | .overHalvparten => decide (2 * j > t)

def krav (r : Regel) (s : Endringssak) : Prop :=
  tidskrav s.forslag s.vedtak ∧
  (s.ja ≤ s.tilStede ∧ s.tilStede ≤ medlemstall ∧ vedtaksført s.tilStede ∧
    stemmekrav r s.tilStede s.ja) ∧
  s.forslagKunngjortVedTrykken ∧ s.forenligMedPrinsippene ∧ s.bevarerGrunnlovensÅnd

theorem opprinneligeKrav (s : Endringssak) : krav start.regel s ↔ s.modellkrav := Iff.rfl

/-- Vi ser bare på saker som fremmes på et senere storting enn forrige vedtak. -/
def senere (sist : Option Tidspunkt) (nå : Tidspunkt) : Prop :=
  match sist with
  | none => True
  | some t => t.valgperiode < nå.valgperiode ∨
      (t.valgperiode = nå.valgperiode ∧ t.storting < nå.storting)

def tillatt (i : Tolkning) (før : Tilstand) (p : Forslag) : Prop :=
  krav før.regel p.sak ∧ senere før.sisteVedtak p.sak.forslag ∧
  (i = .streng → p.nyRegel ≠ some .overHalvparten)

/-- Bare ved et tillatt vedtak trer den nye regelen i kraft, straks etter avstemningen. -/
def etter (før : Tilstand) (p : Forslag) : Tilstand :=
  ⟨p.nyRegel.getD før.regel, some p.sak.vedtak⟩

theorem åpenStart (p : Forslag) : tillatt .åpen start p ↔ p.sak.modellkrav := by
  simp [tillatt, opprinneligeKrav, show start.sisteVedtak = none from rfl, senere]

/-- Med opprinnelig flertallskrav er dette de eneste tilleggene til enkeltsaken. -/
theorem tilleggTilModellkrav (i : Tolkning) (sist : Option Tidspunkt) (p : Forslag) :
    tillatt i ⟨.toTredjedeler, sist⟩ p ↔
      p.sak.modellkrav ∧ senere sist p.sak.forslag ∧
      (i = .streng → p.nyRegel ≠ some .overHalvparten) := Iff.rfl

theorem kanIkkeSenkeSegSelv (i : Tolkning) (p : Forslag) (h : tillatt i start p) :
    flertall p.sak.tilStede p.sak.ja := h.1.2.1.2.2.2

inductive Forløp (i : Tolkning) : List Forslag → Tilstand → Prop where
  | tom : Forløp i [] start
  | steg {ps før p} : Forløp i ps før → tillatt i før p → Forløp i (ps ++ [p]) (etter før p)

theorem strengtVern {ps slutt} (h : Forløp .streng ps slutt) :
    slutt.regel = .toTredjedeler ∧ ∀ p ∈ ps, p.sak.modellkrav := by
  induction h with
  | tom => exact ⟨rfl, by simp⟩
  | @steg ps før p _ lovlig ih =>
    constructor
    · have vern := lovlig.2.2 rfl
      cases e : p.nyRegel with
      | none => simpa [etter, e] using ih.1
      | some r =>
        cases r
        · simp [etter, e]
        · exact absurd e vern
    · intro q hq
      rcases List.mem_append.mp hq with hq | hq
      · exact ih.2 q hq
      · obtain rfl := List.mem_singleton.mp hq
        have k := lovlig.1
        rw [ih.1] at k
        exact k

def senking : Forslag :=
  ⟨⟨⟨1, 3⟩, ⟨2, 1⟩, 113, 76, True, True, True⟩, some .overHalvparten⟩

def neste : Forslag :=
  ⟨⟨⟨2, 2⟩, ⟨3, 1⟩, 113, 57, True, True, True⟩, none⟩

theorem åpentEksempel :
    Forløp .åpen [senking, neste] (etter (etter start senking) neste) ∧
    ¬ neste.sak.modellkrav := by
  refine ⟨.steg (.steg .tom ?_) ?_, ?_⟩ <;>
    simp [tillatt, krav, senere, start, etter, senking, neste, Endringssak.modellkrav,
      tidskrav, innenFrist, tallkrav, medlemstall, oppmøtegrense, stemmekrav, flertall]

theorem ordinærMulig :
    tillatt .streng start { senking with nyRegel := none } := by
  simp [tillatt, krav, senere, start, senking, tidskrav, innenFrist, medlemstall,
    oppmøtegrense, stemmekrav, flertall]

end Grunnloven.Selvendring
