import Std

/-!
# Normativt rammeverk (milepæl 4)

Førsteordens skille mellom fem normtyper over vilkårlige aktører og handlinger:

- `plikt`: noe skal gjøres,
- `forbud`: noe skal ikke gjøres,
- `tillatelse`: noe kan gjøres,
- `kompetanse`: et organ kan endre rettsstillingen, og
- `vern`: en rettighet som begrenser andre normer.

Rammeverket definerer lovlige valg, motstrid, tomme regler, hull og
forrangsregler (særregel foran alminnelig regel), og beviser sentrale
strukturelle teoremer — blant annet hvorfor tillatelser og kompetanser alene
aldri skaper motstrid, og hvordan unnlatelse løser konflikter uten plikt.
-/

namespace Grunnloven.Normer

/-- De fem førsteordens normtypene i milepæl 4. -/
inductive Normtype where
  | plikt
  | forbud
  | tillatelse
  | kompetanse
  | vern
  deriving DecidableEq, Repr

/-- En førsteordens norm knyttet til paragraf, aktør, normtype og hvilke
    handlinger normen treffer (`gjelder`). Høyere `rang` uttrykker forrang
    (for eksempel en særregel foran en generell regel). -/
structure Norm (Aktør Handling : Type) where
  id : String
  paragraf : String
  normtype : Normtype
  aktør : Aktør
  gjelder : Handling → Bool
  rang : Nat := 0

/-- Samlet klassifisering av et normsett over et handlingsrom. -/
inductive NormativUtfall where
  | konsistent
  | motstrid
  | hull
  | tomRegel
  deriving DecidableEq, Repr

/-- Avgjørelse av om handling `h` bryter norm `n`:
    - `plikt`: brudd når handlingen ikke oppfyller kravet (`!n.gjelder h`).
    - `forbud`: brudd når handlingen utfører det forbudte (`n.gjelder h`).
    - `tillatelse`: skaper aldri brudd i seg selv.
    - `kompetanse`: skaper aldri brudd ved å la være å bruke den.
    - `vern`: brudd når handlingen krenker den vernede rettigheten (`n.gjelder h`). -/
def bryterNorm {A H : Type} (n : Norm A H) (h : H) : Bool :=
  match n.normtype with
  | .plikt => !n.gjelder h
  | .forbud => n.gjelder h
  | .tillatelse => false
  | .kompetanse => false
  | .vern => n.gjelder h

/-- Om normen kan skape et regelbrudd (plikter, forbud og vern). -/
def erBindende : Normtype → Bool
  | .plikt | .forbud | .vern => true
  | .tillatelse | .kompetanse => false

/-- Om normen gir en positiv adgang eller myndighet (tillatelse eller kompetanse). -/
def erAdgang : Normtype → Bool
  | .tillatelse | .kompetanse => true
  | .plikt | .forbud | .vern => false

/-- En handling er lovlig etter et normsett når den ikke bryter noen norm i settet. -/
def erLovlig {A H : Type} (normer : List (Norm A H)) (h : H) : Bool :=
  normer.all fun n => !bryterNorm n h

/-- Påstandsform for lovlighet. -/
def lovligHandling {A H : Type} (normer : List (Norm A H)) (h : H) : Prop :=
  ∀ n ∈ normer, bryterNorm n h = false

theorem erLovlig_iff {A H : Type} (normer : List (Norm A H)) (h : H) :
    erLovlig normer h = true ↔ lovligHandling normer h := by
  simp [erLovlig, lovligHandling]

/-- Det finnes minst ett lovlig handlingsvalg i handlingsrommet `valg`. -/
def harLovligValg {A H : Type} (normer : List (Norm A H)) (valg : List H) : Bool :=
  valg.any (erLovlig normer)

/-- Motstrid: intet valg i det oppgitte handlingsrommet er lovlig. -/
def erMotstrid {A H : Type} (normer : List (Norm A H)) (valg : List H) : Prop :=
  ∀ h ∈ valg, ¬lovligHandling normer h

theorem erMotstrid_iff {A H : Type} (normer : List (Norm A H)) (valg : List H) :
    erMotstrid normer valg ↔ harLovligValg normer valg = false := by
  simp [erMotstrid, harLovligValg, erLovlig_iff]

/-- En tillatelse eller kompetanse er «tom» når ingen lovlig handling i `valg`
    kan utøve den. -/
def erTomRegel {A H : Type} (normer : List (Norm A H)) (valg : List H) (n : Norm A H) : Prop :=
  erAdgang n.normtype = true ∧ ∀ h ∈ valg, n.gjelder h = true → ¬lovligHandling normer h

/-- Beregnbar prøve av om en enkelt adgangsnorm har minst én lovlig utøvelse. -/
def harLovligUtøvelse {A H : Type} (normer : List (Norm A H)) (valg : List H) (n : Norm A H) : Bool :=
  valg.any fun h => n.gjelder h && erLovlig normer h

theorem erTomRegel_iff {A H : Type} (normer : List (Norm A H)) (valg : List H) (n : Norm A H) :
    erTomRegel normer valg n ↔ erAdgang n.normtype = true ∧ harLovligUtøvelse normer valg n = false := by
  simp [erTomRegel, harLovligUtøvelse, erLovlig_iff]

/-- Har normsettet minst én tom tillatelse eller kompetanse over `valg`? -/
def harTomRegel {A H : Type} (normer : List (Norm A H)) (valg : List H) : Bool :=
  normer.any fun n => erAdgang n.normtype && !harLovligUtøvelse normer valg n

/-- En forrangsregel fjerner normer med lavere rang som kolliderer med en
    bindende særregel i settet (lex specialis). -/
def anvendForrang {A H : Type} (særregelId overstyrtId : String) (aktiv : Bool)
    (normer : List (Norm A H)) : List (Norm A H) :=
  if aktiv && normer.any (fun n => n.id == særregelId) then
    normer.filter (fun n => n.id != overstyrtId)
  else
    normer

/-- Generell beregnbar klassifisering av et normsett over et handlingsrom `valg`,
    sammen med en eventuell målprøve `oppgaveLøsbar` for institusjonelle oppgaver (hull). -/
def klassifiserNormsett {A H : Type} (normer : List (Norm A H)) (valg : List H)
    (oppgaveLøsbar : Bool := true) : NormativUtfall :=
  if !harLovligValg normer valg then .motstrid
  else if !oppgaveLøsbar then .hull
  else if harTomRegel normer valg then .tomRegel
  else .konsistent

/-! ## Grunnleggende førsteordens metateoremer -/

/-- Monotonitet: Å legge til en norm kan aldri gjøre en ulovlig handling lovlig. -/
theorem monotonitet {A H : Type} (n : Norm A H) (normer : List (Norm A H)) (h : H)
    (lov : lovligHandling (n :: normer) h) : lovligHandling normer h :=
  fun m hm => lov m (List.mem_cons_of_mem n hm)

/-- Mønster 1 fra MOTSTRID.md: En tillatelse eller kompetanse brytes aldri
    av noen handling og skaper derfor aldri motstrid. -/
theorem adgangSkaperIkkeBrudd {A H : Type} (n : Norm A H) (h : H)
    (ha : erAdgang n.normtype = true) : bryterNorm n h = false := by
  cases ht : n.normtype <;> simp [erAdgang, bryterNorm, ht] at ha ⊢

theorem adgangEndrerIkkeLovlighet {A H : Type} (n : Norm A H) (normer : List (Norm A H)) (h : H)
    (ha : erAdgang n.normtype = true) :
    lovligHandling (n :: normer) h ↔ lovligHandling normer h := by
  constructor
  · exact monotonitet n normer h
  · intro lov m hm
    rcases List.mem_cons.mp hm with rfl | hm'
    · exact adgangSkaperIkkeBrudd m h ha
    · exact lov m hm'

/-- Et normsett som bare består av tillatelser og kompetanser, tillater enhver handling. -/
theorem bareAdgangerAlltidLovlig {A H : Type} (normer : List (Norm A H)) (h : H)
    (alle : ∀ n ∈ normer, erAdgang n.normtype = true) :
    lovligHandling normer h :=
  fun n hn => adgangSkaperIkkeBrudd n h (alle n hn)

/-- Plikt og forbud mot samme handlinger gir alltid motstrid. -/
theorem pliktOgForbudGirMotstrid {A H : Type} (normer : List (Norm A H)) (valg : List H)
    (p f : Norm A H) (hp : p ∈ normer) (hf : f ∈ normer)
    (tp : p.normtype = .plikt) (tf : f.normtype = .forbud)
    (kollisjon : ∀ h ∈ valg, p.gjelder h = true → f.gjelder h = true) :
    erMotstrid normer valg := by
  intro h hv lov
  have bp := lov p hp
  have bf := lov f hf
  simp [bryterNorm, tp] at bp
  simp [bryterNorm, tf] at bf
  have := kollisjon h hv bp
  rw [this] at bf
  cases bf

/-- To plikter med disjunkte målmengder gir alltid motstrid. -/
theorem toDisjunktePlikterGirMotstrid {A H : Type} (normer : List (Norm A H)) (valg : List H)
    (p₁ p₂ : Norm A H) (h₁ : p₁ ∈ normer) (h₂ : p₂ ∈ normer)
    (t₁ : p₁.normtype = .plikt) (t₂ : p₂.normtype = .plikt)
    (disjunkt : ∀ h ∈ valg, !(p₁.gjelder h && p₂.gjelder h) = true) :
    erMotstrid normer valg := by
  intro h hv lov
  have b₁ := lov p₁ h₁
  have b₂ := lov p₂ h₂
  simp [bryterNorm, t₁] at b₁
  simp [bryterNorm, t₂] at b₂
  have hd := disjunkt h hv
  simp [b₁, b₂] at hd

/-- En plikt som krever inngrep i et vern uten unntak, gir motstrid. -/
theorem pliktOgVernGirMotstrid {A H : Type} (normer : List (Norm A H)) (valg : List H)
    (p v : Norm A H) (hp : p ∈ normer) (hv : v ∈ normer)
    (tp : p.normtype = .plikt) (tv : v.normtype = .vern)
    (krenker : ∀ h ∈ valg, p.gjelder h = true → v.gjelder h = true) :
    erMotstrid normer valg := by
  intro h hvalg lov
  have bp := lov p hp
  have bv := lov v hv
  simp [bryterNorm, tp] at bp
  simp [bryterNorm, tv] at bv
  have := krenker h hvalg bp
  rw [this] at bv
  cases bv

/-- Deontisk dualitet: En plikt til `P` har nøyaktig samme lovlighetsbetingelse
    som et forbud mot `¬P`. -/
theorem plikt_dual_forbud {A H : Type} (id par : String) (a : A) (P : H → Bool) (r : Nat) (h : H) :
    bryterNorm (⟨id, par, .plikt, a, P, r⟩ : Norm A H) h =
      bryterNorm (⟨id, par, .forbud, a, fun x => !P x, r⟩ : Norm A H) h := rfl

/-- Unnlatelsesprinsippet: Hvis handlingsrommet inneholder en passiv handling `u`
    som ikke rammes av noe forbud eller vern, og ingen plikt finnes i settet,
    er `u` alltid lovlig — motstrid er dermed umulig. -/
theorem unnlatelseLøserUtenPlikt {A H : Type} (normer : List (Norm A H)) (valg : List H) (u : H)
    (hu : u ∈ valg)
    (ingenPlikt : ∀ n ∈ normer, n.normtype ≠ .plikt)
    (passiv : ∀ n ∈ normer, (n.normtype = .forbud ∨ n.normtype = .vern) → n.gjelder u = false) :
    ¬erMotstrid normer valg := by
  intro hm
  apply hm u hu
  intro n hn
  cases ht : n.normtype
  · exact absurd ht (ingenPlikt n hn)
  · simp [bryterNorm, ht, passiv n hn (.inl ht)]
  · simp [bryterNorm, ht]
  · simp [bryterNorm, ht]
  · simp [bryterNorm, ht, passiv n hn (.inr ht)]

/-- En særregel som overstyrer en kolliderende norm, gjenoppretter lovlighet
    for enhver handling som oppfyller de øvrige normene. -/
theorem særregelLøserKonflikt {A H : Type} (sær overstyrt : String) (normer : List (Norm A H))
    (h : H) (finnes : normer.any (fun n => n.id == sær) = true)
    (øvrige : ∀ n ∈ normer, n.id ≠ overstyrt → bryterNorm n h = false) :
    lovligHandling (anvendForrang sær overstyrt true normer) h := by
  intro n hn
  simp [anvendForrang, finnes] at hn
  exact øvrige n hn.1 hn.2

/-- Dersom klassifiseringen er `motstrid`, finnes intet lovlig valg. -/
theorem klassifiser_motstrid_iff {A H : Type} (normer : List (Norm A H)) (valg : List H)
    (løsbar : Bool) :
    klassifiserNormsett normer valg løsbar = .motstrid ↔ erMotstrid normer valg := by
  unfold klassifiserNormsett
  rw [erMotstrid_iff]
  cases harLovligValg normer valg <;> cases løsbar <;> cases harTomRegel normer valg <;> simp

/-- Dersom klassifiseringen er `tomRegel`, finnes minst ett lovlig valg, oppgaven
    er løsbar, og minst én tillatelse eller kompetanse er tom. -/
theorem klassifiser_tomRegel_iff {A H : Type} (normer : List (Norm A H)) (valg : List H)
    (løsbar : Bool) :
    klassifiserNormsett normer valg løsbar = .tomRegel ↔
      harLovligValg normer valg = true ∧ løsbar = true ∧ harTomRegel normer valg = true := by
  unfold klassifiserNormsett
  cases harLovligValg normer valg <;> cases løsbar <;> cases harTomRegel normer valg <;> simp

end Grunnloven.Normer
