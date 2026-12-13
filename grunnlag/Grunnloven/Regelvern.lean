import Grunnloven.Selvendring

namespace Grunnloven.Regelvern

inductive Vern where
  | fast
  | opphevbart
  deriving DecidableEq

structure Tilstand extends Selvendring.Tilstand where
  vernet : Bool

def start : Tilstand := ⟨Selvendring.start, true⟩

structure Forslag extends Selvendring.Forslag where
  opphev : Bool

/-- Vernet før avstemningen avgjør om senking er tillatt, også ved samtidig oppheving. -/
def tillatt (v : Vern) (før : Tilstand) (p : Forslag) : Prop :=
  Selvendring.tillatt (if før.vernet then .streng else .åpen) før.toTilstand p.toForslag ∧
  (p.opphev → v = .opphevbart ∧ før.vernet)

def etter (før : Tilstand) (p : Forslag) : Tilstand :=
  ⟨Selvendring.etter før.toTilstand p.toForslag, før.vernet && !p.opphev⟩

inductive Forløp (v : Vern) : List Forslag → Tilstand → Prop where
  | tom : Forløp v [] start
  | steg {ps før p} : Forløp v ps før → tillatt v før p → Forløp v (ps ++ [p]) (etter før p)

variable {v : Vern} {ps : List Forslag} {før : Tilstand} {p : Forslag}

theorem ingenSamtidigSenking (h : tillatt v før p) (o : p.opphev) :
    p.nyRegel ≠ some .overHalvparten :=
  h.1.2.2 (by simp [(h.2 o).2])

/-- En lavere terskel krever minst to vedtak, også om begge er enstemmige. -/
theorem rekkefølge (h : Forløp v ps før) :
    (før.vernet = false → v = .opphevbart ∧ 1 ≤ ps.length) ∧
    (før.regel = .overHalvparten → før.vernet = false ∧ 2 ≤ ps.length) := by
  induction h with
  | tom => simp [start, Selvendring.start]
  | @steg ps før p _ lovlig ih =>
    simp only [etter, Selvendring.etter, List.length_append, List.length_singleton]
    constructor
    · intro av
      cases o : p.opphev with
      | true => exact ⟨(lovlig.2 o).1, by omega⟩
      | false =>
        simp [o] at av
        exact ⟨(ih.1 av).1, by omega⟩
    · intro lav
      have av : før.vernet = false := by
        cases vern : før.vernet
        · rfl
        · have sperre := lovlig.1.2.2 (by simp [vern])
          cases e : p.nyRegel with
          | none =>
            rw [e] at lav
            exact absurd (ih.2 lav).1 (by simp [vern])
          | some r =>
            rw [e] at lav
            exact absurd (e.trans (congrArg some lav)) sperre
      exact ⟨by simp [av], by have := (ih.1 av).2; omega⟩

theorem opprinneligeKrav (h : Forløp v ps før) (lovlig : tillatt v før p)
    (tidlig : v = .fast ∨ ps.length < 2) : p.sak.modellkrav := by
  have k := lovlig.1.1
  cases e : før.regel with
  | toTredjedeler => rw [e] at k; exact k
  | overHalvparten =>
    obtain ⟨av, n⟩ := (rekkefølge h).2 e
    have := ((rekkefølge h).1 av).1
    grind

theorem fastVern (h : Forløp .fast ps før) :
    før.vernet ∧ før.regel = .toTredjedeler ∧ ∀ p ∈ ps, p.sak.modellkrav := by
  have grenser := rekkefølge h
  have vern : før.vernet := by cases e : før.vernet <;> grind
  refine ⟨vern, by cases e : før.regel <;> grind, ?_⟩
  clear grenser vern
  induction h with
  | tom => simp
  | steg tidligere lovlig ih =>
    exact List.forall_mem_append.mpr ⟨ih, by simpa using opprinneligeKrav tidligere lovlig (.inl rfl)⟩

/-- Selv etter senking gjelder alle øvrige krav og et absolutt flertall. -/
theorem fellesKrav (h : Forløp v ps før) :
    ∀ p ∈ ps, Selvendring.krav .overHalvparten p.sak := by
  induction h with
  | tom => simp
  | @steg ps før p _ lovlig ih =>
    refine List.forall_mem_append.mpr ⟨ih, ?_⟩
    simp only [List.mem_singleton, forall_eq]
    obtain ⟨tid, ⟨j, t, møte, stemmer⟩, øvrige⟩ := lovlig.1.1
    refine ⟨tid, ⟨j, t, møte, ?_⟩, øvrige⟩
    cases e : før.regel <;> simp [e, Selvendring.stemmekrav, flertall] at stemmer ⊢ <;> omega

def oppheving : Forslag := ⟨{ Selvendring.senking with nyRegel := none }, true⟩
def senking : Forslag :=
  ⟨⟨{ Selvendring.neste.sak with ja := 76 }, some .overHalvparten⟩, false⟩
def neste : Forslag :=
  ⟨⟨{ Selvendring.neste.sak with forslag := ⟨3, 2⟩, vedtak := ⟨4, 1⟩ }, none⟩, false⟩

theorem treVedtak :
    Forløp .opphevbart [oppheving, senking, neste]
      (etter (etter (etter start oppheving) senking) neste) ∧ ¬ neste.sak.modellkrav := by
  refine ⟨.steg (.steg (.steg .tom ?_) ?_) ?_, ?_⟩ <;>
    simp [tillatt, start, etter, oppheving, senking, neste, Selvendring.tillatt,
      Selvendring.start, Selvendring.etter, Selvendring.senking, Selvendring.neste,
      Selvendring.krav, Selvendring.senere, Selvendring.stemmekrav, Endringssak.modellkrav,
      tidskrav, innenFrist, tallkrav, medlemstall, oppmøtegrense, flertall]

end Grunnloven.Regelvern
