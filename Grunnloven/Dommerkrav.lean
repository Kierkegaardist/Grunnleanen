import Grunnloven.Dommervalg

namespace Grunnloven.Prins

open Domstoler

/-! ## §§ 90 og 95. Konstituert dommer -/

/-- To lesninger av «dommere» i § 90. Etter `alle` gjelder både innstilling
    og vern også for en konstituert dommer. Etter `faste` gjelder § 90 bare
    fast utnevnte, og konstitusjonen følger loven. -/
inductive Dommerbegrep where
  | alle | faste
  deriving DecidableEq

/-- `klar` er første dag med innstilling for den konstituerte, om den kommer.
    `lovVern` sier om loven gir vern mot avsetting i konstitusjonstiden. -/
structure Konstitusjon where
  klar : Option Nat
  lovVern : Bool

/-- Under `alle` gir § 90 vern, fordi dommeren er under 70 år. -/
def vernFor (b : Dommerbegrep) (k : Konstitusjon) : Bool :=
  b == .alle || k.lovVern

/-- Den konstituerte avgjør saken dag `dag`. Uavhengigheten prøves med
    forutsetningen fra spørsmål 138, uten Kongen selv og uten instruks. -/
def konstitusjonOk (b : Dommerbegrep) (k : Konstitusjon) (frist dag : Nat) : Prop :=
  dag ≤ frist ∧ (b = .alle → ∃ r, k.klar = some r ∧ r ≤ dag) ∧
    sikretUavhengig ⟨false, vernFor b k, false⟩

/-- Under `alle` hjelper konstitusjonen bare med en innstilling innen fristen.
    Under `faste` hjelper den nøyaktig når loven gir vern. -/
theorem konstitusjonFyllerHullet (b : Dommerbegrep) (k : Konstitusjon) (frist : Nat) :
    (∃ dag, konstitusjonOk b k frist dag) ↔
      (b = .alle ∧ ∃ r, k.klar = some r ∧ r ≤ frist) ∨ (b = .faste ∧ k.lovVern) := by
  cases b
  · simp only [konstitusjonOk, sikretUavhengig, vernFor]
    constructor
    · rintro ⟨d, f, h, -⟩
      obtain ⟨r, e, rd⟩ := h trivial
      exact .inl ⟨trivial, r, e, by omega⟩
    · rintro (⟨-, r, e, rf⟩ | ⟨h, -⟩)
      · exact ⟨r, rf, fun _ => ⟨r, e, Nat.le_refl _⟩, by simp⟩
      · cases h
  · simp [konstitusjonOk, sikretUavhengig, vernFor]
    intro _
    exact ⟨0, Nat.zero_le _⟩

/-! ## §§ 86 og 88. Riksrett mot en høyesterettsdommer -/

/-- Etter `streng` er sammensetningen i § 86 tredje ledd fast. Etter
    `lovKanErstatte` kan loven om sammensetningen (femte ledd) sette inn
    en stedfortreder når den tiltalte selv skulle sitte i retten. -/
inductive Sammensetning where
  | streng | lovKanErstatte
  deriving DecidableEq

inductive Riksrettsvalg where
  | anleggUendret | anleggMedErstatter | ikkeAnlegg
  deriving DecidableEq

/-- `blantFem` sier om den tiltalte er blant de fem høyesterettsdommerne
    i Riksretten. Ingen kan dømme i egen sak (§ 95). `endrerDommen` sier
    om riksrettsdommen endrer høyesterettsdommen. -/
def riksrettsforløp (s : Sammensetning) (blantFem : Bool) (v : Riksrettsvalg)
    (endrerDommen : Bool) : Prop :=
  (endrerDommen → domKanAnkes .høyesterett ≠ some false) ∧
    match v with
    | .anleggUendret => blantFem = false
    | .anleggMedErstatter => s = .lovKanErstatte
    | .ikkeAnlegg => True

/-- Tiltalen er ingen anke. Riksrettsdommen endrer aldri høyesterettsdommen. -/
theorem tiltaleErIkkeAnke (s : Sammensetning) (b : Bool) (v : Riksrettsvalg) (e : Bool)
    (h : riksrettsforløp s b v e) : e = false := by
  cases e
  · rfl
  · exact absurd rfl (h.1 rfl)

/-- Saken kan anlegges nøyaktig når den tiltalte ikke sitter i retten,
    eller loven kan sette inn en stedfortreder. Å la være er alltid lovlig. -/
theorem kanAnlegges (s : Sammensetning) (b : Bool) :
    (∃ v e, v ≠ .ikkeAnlegg ∧ riksrettsforløp s b v e) ↔
      b = false ∨ s = .lovKanErstatte := by
  constructor
  · rintro ⟨v, e, hv, -, h⟩
    cases v
    · exact .inl h
    · exact .inr h
    · exact absurd rfl hv
  · rintro (h | h)
    · exact ⟨.anleggUendret, false, by simp, by simp, h⟩
    · exact ⟨.anleggMedErstatter, false, by simp, by simp, h⟩

theorem ikkeAnleggAlltid (s : Sammensetning) (b : Bool) :
    riksrettsforløp s b .ikkeAnlegg false := ⟨by simp, trivial⟩

theorem dommerKanTiltales : riksrettssak .høyesterettsdommer true true true = true := rfl

/-! ## §§ 37 og 96. Kongens avgjørelse og dom -/

/-- Etter `bareDomstol` er bare en domstols avgjørelse en dom etter § 96.
    Etter `ogsåKongen` er også Kongens egen avgjørelse etter § 37 en dom. -/
inductive Domsbegrep where
  | bareDomstol | ogsåKongen
  deriving DecidableEq

inductive Avgjør where
  | kongen | utpekt | ingen
  deriving DecidableEq

def erDom (b : Domsbegrep) : Avgjør → Bool
  | .kongen => b == .ogsåKongen
  | .utpekt => true
  | .ingen => false

/-- § 96 for prinsens straff, med § 37 for den som avgjør. Skyld anses
    bevist etter loven, så uskyldspresumsjonen er oppfylt. -/
def prinsestraff (b : Domsbegrep) (a : Avgjør) (lov straffet : Bool) : Prop :=
  Rettigheter.straffekrav (erDom b a) lov straffet True True ∧
    (a ≠ .ingen → Arv.rettDommer (a == .kongen) (a == .utpekt))

theorem straffEtterDom (b : Domsbegrep) (a : Avgjør) (lov : Bool) :
    prinsestraff b a lov true ↔
      lov ∧ (a = .utpekt ∨ (a = .kongen ∧ b = .ogsåKongen)) := by
  cases b <;> cases a <;> cases lov <;>
    simp [prinsestraff, Rettigheter.straffekrav, erDom, Arv.rettDommer]

/-- Med forutsetningen om uavhengighet fra spørsmål 138 er utpeking den
    eneste veien til straff under begge lesninger. -/
theorem bareUtpektDommer (b : Domsbegrep) (a : Avgjør) (lov vern instruks : Bool) :
    (prinsestraff b a lov true ∧
      (a = .kongen → sikretUavhengig ⟨true, vern, instruks⟩)) ↔
      lov ∧ a = .utpekt := by
  rw [straffEtterDom]
  cases a <;> simp [sikretUavhengig]

end Grunnloven.Prins
