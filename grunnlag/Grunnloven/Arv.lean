import Std

namespace Grunnloven.Arv

/-- § 6. Før 1971 prøves bare kravet til kjønn og mannslinje fra 1905. -/
def historisk (år : Nat) (mann mannslinje : Bool) : Bool :=
  decide (1971 ≤ år) || (mann && mannslinje)

inductive Slektskap where
  | etterkommer | søsken | etterkommerAvSøsken | utenfor
  deriving DecidableEq

def arverett (år : Nat) (mann mannslinje iEkteskap forelderMedRett taptILinjen : Bool)
    (slekt : Slektskap) : Bool :=
  historisk år mann mannslinje && iEkteskap && forelderMedRett &&
    !taptILinjen && decide (slekt ≠ .utenfor)

/-- Retten kan foreligge før fødsel. Nummeret oppgis i fødselsorden. -/
def plassVedFødsel (rett født : Bool) (plass : Nat) : Option Nat :=
  if rett && født then some plass else none

/-- Fravær av plass kan ikke brukes som test på manglende arverett. -/
theorem rettFørPlass (nr : Nat) :
    let rett := arverett 2026 false false true true false .etterkommer
    rett = true ∧ plassVedFødsel rett false nr = plassVedFødsel false true nr ∧
      plassVedFødsel rett true nr = some nr := by
  intro rett
  exact ⟨rfl, rfl, rfl⟩

/-- Før 1990 får menn første gruppe. Senere fødte følger i fødselsorden. -/
def gruppe (år : Nat) (mann : Bool) : Nat :=
  if år < 1990 then (if mann then 0 else 1) else 2

/-- En gren beskrives fra felles opphav med to tall per generasjon.
    Fødselsnummeret er unikt i søskenflokken, også ved samme fødselsår. -/
abbrev Linje := List Nat

def gren (år : Nat) (mann : Bool) (nummer : Nat) : Linje := [gruppe år mann, nummer]

theorem linjerSammenlignbare (a b : Linje) (ulike : a ≠ b) : a < b ∨ b < a := by
  induction a generalizing b with
  | nil => cases b with
    | nil => contradiction
    | cons => exact .inl List.Lex.nil
  | cons x xs ih =>
    cases b with
    | nil => exact .inr List.Lex.nil
    | cons y ys =>
      rcases Nat.lt_trichotomy x y with h | h | h
      · exact .inl (List.Lex.rel h)
      · subst y
        rcases ih ys (by simpa using ulike) with h | h
        · exact .inl (List.Lex.cons h)
        · exact .inr (List.Lex.cons h)
      · exact .inr (List.Lex.rel h)

theorem entydigFørste (kandidater : List Linje) (a b : Linje)
    (ha : a ∈ kandidater) (hb : b ∈ kandidater)
    (førstA : ∀ x ∈ kandidater, ¬x < a) (førstB : ∀ x ∈ kandidater, ¬x < b) : a = b := by
  apply Classical.byContradiction
  intro h
  exact (linjerSammenlignbare a b h).elim (førstB a ha) (førstA b hb)

theorem finnesFørste (kandidater : List Linje) (harArving : kandidater ≠ []) :
    ∃ a ∈ kandidater, ∀ b ∈ kandidater, ¬b < a := by
  refine ⟨kandidater.min harArving, List.min_mem harArving, ?_⟩
  intro b hb
  exact List.not_lt.mpr (List.min_le_of_mem hb)

theorem sammeOpphav (p a b : Linje) (h : a < b) : p ++ a < p ++ b := by
  induction p with
  | nil => exact h
  | cons _ _ ih => exact List.Lex.cons ih

theorem linjeFørSidegren (p a b : Linje) (x y : Nat) (h : x < y) :
    p ++ (x :: a) < p ++ (y :: b) := sammeOpphav p _ _ (List.Lex.rel h)

/-- Ved lik gruppe går også den eldstes etterkommere foran det yngre søskenet. -/
theorem eldreGrenFørYngre (p etter : Linje) (a b i j : Nat) (m n : Bool)
    (lik : gruppe a m = gruppe b n) (eldre : i < j) :
    p ++ (gren a m i ++ etter) < p ++ gren b n j := by
  unfold gren
  rw [lik]
  exact sammeOpphav p _ _ (List.Lex.cons (List.Lex.rel eldre))

theorem forelderFørBarn (p : Linje) (år : Nat) (mann : Bool) (nr : Nat) :
    p < p ++ gren år mann nr := by
  simpa using sammeOpphav p [] (gren år mann nr) List.Lex.nil

/-- To søsken med kjent fødselsrekkefølge og ellers oppfylte vilkår. -/
def søsken (a : Nat) (m : Bool) (b : Nat) (n : Bool) : List Nat :=
  let eldre := if historisk a m true then [0] else []
  let yngre := if historisk b n true then [1] else []
  if gren b n 1 < gren a m 0 then yngre ++ eldre else eldre ++ yngre

theorem likestilt (a b : Nat) (m n : Bool) (ha : 1990 ≤ a) (hb : a ≤ b) :
    søsken a m b n = [0, 1] := by
  have h : ¬([2, 1] : List Nat) < [2, 0] := by decide
  simp [søsken, gren, gruppe, historisk, show ¬a < 1990 by omega,
    show ¬b < 1990 by omega, show 1971 ≤ a by omega, show 1971 ≤ b by omega, h]

/-- § 36. Stemmer er avgitte stemmer. Bare relevante handlinger vurderes. -/
def taper (giftUtenLov annenKrone kongensSamtykke : Bool) (ja stemmer : Nat) : Bool :=
  giftUtenLov || (annenKrone && !(kongensSamtykke &&
    decide (0 < stemmer ∧ ja ≤ stemmer ∧ 2 * stemmer ≤ 3 * ja)))

/-- Bare personens egne brudd og brudd hos direkte forfedre. -/
def tapILinjen (brudd : List Bool) : Bool := brudd.any id

/-- Ett barn bryter § 36. Søskens gren uten egne brudd følger felles forhistorie. -/
theorem tapIBarnetsGren (forhistorie : List Bool) :
    tapILinjen (true :: forhistorie) = true ∧
    tapILinjen (false :: true :: forhistorie) = true ∧
    tapILinjen (false :: forhistorie) = tapILinjen forhistorie := by
  simp [tapILinjen]

theorem tapGårIArv (før etter : List Bool) :
    tapILinjen (før ++ true :: etter) = true := by simp [tapILinjen]

theorem bruddUtelukkerEtterkommer (før etter : List Bool) (år : Nat)
    (mann mannslinje ekteskap forelder : Bool) (slekt : Slektskap)
    (gift krone samtykke : Bool) (ja stemmer : Nat)
    (brudd : taper gift krone samtykke ja stemmer) :
    arverett år mann mannslinje ekteskap forelder
      (tapILinjen (før ++ taper gift krone samtykke ja stemmer :: etter)) slekt = false := by
  simp [brudd, tapGårIArv, arverett]

theorem samtykkekrav (ja stemmer : Nat) (k : Bool) :
    taper false true k ja stemmer = false ↔
      k ∧ 0 < stemmer ∧ ja ≤ stemmer ∧ 2 * stemmer ≤ 3 * ja := by simp [taper]

/-- § 7. Ett svar om arverett per mulig arving, også for ufødte. -/
def kanForeslå (rettigheter : List Bool) := !(rettigheter.any id)

inductive Forslag where
  | mangler | uavgjort | bifalt | avvist
  deriving DecidableEq

def kanVelge (rettigheter : List Bool) (forslag : Forslag) :=
  kanForeslå rettigheter && decide (forslag = .avvist)

theorem ufødtHindrerForslag (nr : Nat) (andre : List Bool) :
    let rett := arverett 2026 false false true true false .etterkommer
    plassVedFødsel rett false nr = none ∧ kanForeslå (rett :: andre) = false ∧
      kanVelge (rett :: andre) .avvist = false := by
  intro rett
  exact ⟨rfl, rfl, rfl⟩

/-- § 8 og lov 13. mai 1921 nr. 2 § 1. Alder i fylte år. -/
def myndig (alder : Nat) : Bool := decide (18 ≤ alder)

/-- Utestående plikt. Bare en offentlig erklæring etter oppnådd alder teller. -/
def måErklære (alder : Nat) (offentligErklært : Bool) := myndig alder && !offentligErklært

theorem erklæringsplikt (alder : Nat) (offentligErklært : Bool) :
    måErklære alder offentligErklært = true ↔ 18 ≤ alder ∧ offentligErklært = false := by
  simp [måErklære, myndig]

/-- § 37. Personlig ansvar for en kongelig prins eller prinsesse. -/
def rettDommer (kongen utpektAvKongen : Bool) := kongen || utpektAvKongen

/-- § 41. Plassene i arverekken er gitt før vi prøver alder og hindringer.
    Sykdom må hindre Kongen i å ivareta regjeringen. -/
structure Situasjon where
  utenlands : Bool
  iFelt : Bool
  syk : Bool
  nærmestKan : Bool
  barnErNeste : Bool
  barnKan : Bool
  alder : Nat
  barnAlder : Nat

inductive Utøver where
  | kongen | nærmeste | barnet | statsrådet
  deriving Repr, DecidableEq

def behov (s : Situasjon) := (s.utenlands && !s.iFelt) || s.syk
def førsteKlar (s : Situasjon) := s.nærmestKan && myndig s.alder
def barnKlar (s : Situasjon) := s.barnErNeste && s.barnKan && myndig s.barnAlder

def regent (s : Situasjon) : Utøver :=
  if !behov s then .kongen
  else if førsteKlar s then .nærmeste
  else if barnKlar s then .barnet
  else .statsrådet

theorem feltunntak (s : Situasjon) (h : s.iFelt = true) :
    regent s = .kongen ↔ s.syk = false := by
  simp [regent, behov, h]
  grind

theorem nærmestFørst (s : Situasjon) :
    regent s = .nærmeste ↔ behov s ∧ s.nærmestKan ∧ 18 ≤ s.alder := by
  simp [regent, førsteKlar, myndig]
  grind

theorem barnetsVilkår (s : Situasjon) :
    regent s = .barnet ↔ behov s ∧ ¬førsteKlar s ∧ s.barnErNeste ∧ s.barnKan ∧ 18 ≤ s.barnAlder := by
  simp [regent, barnKlar, myndig]
  grind

theorem rådetsVilkår (s : Situasjon) :
    regent s = .statsrådet ↔ behov s ∧ ¬førsteKlar s ∧ ¬barnKlar s := by
  unfold regent
  grind

/-- §§ 9 og 44. Kongen gjentar eden høytidelig. Regentens ed sendes videre. -/
inductive Ed where
  | ingen | forStortinget | skriftligForStortinget
  | skriftligIStatsrådetOgGjentaPåFørsteStorting | skriftligIStatsrådetOgSendTilNesteStorting
  deriving Repr, DecidableEq

/-- Plikten som oppstår nå. Samlet gjelder Stortinget ved tiltredelsen. -/
def kongeed (alder : Nat) (tiltrer samlet : Bool) : Ed :=
  if !(myndig alder && tiltrer) then .ingen
  else if samlet then .forStortinget else .skriftligIStatsrådetOgGjentaPåFørsteStorting

theorem måGjentaEden (alder : Nat) (tiltrer samlet : Bool) :
    kongeed alder tiltrer samlet = .skriftligIStatsrådetOgGjentaPåFørsteStorting ↔
      18 ≤ alder ∧ tiltrer = true ∧ samlet = false := by
  by_cases h : 18 ≤ alder <;> cases tiltrer <;> cases samlet <;> simp [kongeed, myndig, h]

/-- § 44. Avlagt gjelder samme person, også ved senere skifte av plass i arverekken. -/
def regented (u : Utøver) (avlagt samlet : Bool) : Ed :=
  if avlagt || u == .kongen || u == .statsrådet then .ingen
  else if samlet then .skriftligForStortinget else .skriftligIStatsrådetOgSendTilNesteStorting

theorem edsplikt (u : Utøver) (avlagt samlet : Bool) :
    regented u avlagt samlet ≠ .ingen ↔
      (u = .nærmeste ∨ u = .barnet) ∧ avlagt = false := by
  cases u <;> cases avlagt <;> cases samlet <;> decide

theorem edssted (u : Utøver) (samlet : Bool) (h : u = .nærmeste ∨ u = .barnet) :
    regented u false samlet =
      if samlet then .skriftligForStortinget else .skriftligIStatsrådetOgSendTilNesteStorting := by
  rcases h with rfl | rfl <;> cases samlet <;> rfl

theorem ingenGjentakelse (u : Utøver) (samlet : Bool) : regented u true samlet = .ingen := rfl

/-- § 39. Alderen ved dødsfallet avgjør om plikten oppstår. -/
def straksinnkalling (død : Bool) (alderVedDødsfall : Nat) :=
  død && !myndig alderVedDødsfall

theorem innkallingsvilkår (død : Bool) (alder : Nat) :
    straksinnkalling død alder ↔ død = true ∧ alder < 18 := by
  simp [straksinnkalling, myndig]

inductive Innkalling where
  | straks | forsinket | uteblitt
  deriving DecidableEq

def bruddPåStrakskrav (død : Bool) (alder : Nat) (status : Innkalling) :=
  straksinnkalling død alder && decide (status ≠ .straks)

/-- § 46. Gjenstående oppgave etter hele uker fra dødsfallet. -/
def høyesterett (død : Bool) (alderVedDødsfall : Nat) (status : Innkalling) (uker : Nat) :=
  bruddPåStrakskrav død alderVedDødsfall status &&
    decide (status = .uteblitt) && decide (4 ≤ uker)

theorem fireUker (død : Bool) (alder : Nat) (status : Innkalling) (uker : Nat) :
    høyesterett død alder status uker ↔
      død = true ∧ alder < 18 ∧ status = .uteblitt ∧ 4 ≤ uker := by
  cases status <;> simp [høyesterett, bruddPåStrakskrav, innkallingsvilkår, and_assoc]

/-- § 43. Hvem har foretatt valget for den mindreårige? -/
inductive Formyndervalg where
  | ikkeForetatt | avStortinget | avAndre
  deriving DecidableEq

def rettValgorgan (valg : Formyndervalg) := decide (valg = .avStortinget)

inductive Styre where
  | statsrådet | stortingsvalgteFormyndere | myndigMonark
  deriving DecidableEq

/-- § 40. Sammentreden og ordning er hendelser som har funnet sted.
    Ved oppgitt ordning uten påvist valg etter § 43 står styret åpent. -/
def underMindreårighet (alder : Nat) (harMøtt ordnet : Bool) (valg : Formyndervalg) :
    Option Styre :=
  if myndig alder then some .myndigMonark
  else if !(harMøtt && ordnet) then some .statsrådet
  else if rettValgorgan valg then some .stortingsvalgteFormyndere else none

theorem formynderstyre (alder : Nat) (harMøtt ordnet : Bool) (valg : Formyndervalg) :
    underMindreårighet alder harMøtt ordnet valg = some .stortingsvalgteFormyndere ↔
      alder < 18 ∧ harMøtt = true ∧ ordnet = true ∧ rettValgorgan valg := by
  by_cases h : 18 ≤ alder <;> cases harMøtt <;> cases ordnet <;>
    simp [underMindreårighet, myndig, h, ← Nat.not_le]

theorem bareStortinget (alder : Nat) (møtt ordnet : Bool) (valg : Formyndervalg)
    (h : underMindreårighet alder møtt ordnet valg = some .stortingsvalgteFormyndere) :
    rettValgorgan valg ∧ valg = .avStortinget := by
  have v := ((formynderstyre ..).mp h).2.2.2
  exact ⟨v, of_decide_eq_true v⟩

/-- § 48. De to første svarene gjelder tronskiftet, det siste gjelder nå. -/
def stortingetMåVelge (utdødd utpekt valgt : Bool) := utdødd && !utpekt && !valgt

def nyvalg (utdødd utpekt valgt : Bool) : Option Styre :=
  if stortingetMåVelge utdødd utpekt valgt then some .statsrådet else none

theorem mellomstyreVedNyvalg (utdødd utpekt valgt : Bool) :
    nyvalg utdødd utpekt valgt = some .statsrådet ↔
      utdødd = true ∧ utpekt = false ∧ valgt = false := by
  cases utdødd <;> cases utpekt <;> cases valgt <;> decide

/-- § 45. Før opphøret er det ingen forfalt plikt å bryte. -/
inductive Regnskap where
  | mangler | sent | iTide
  deriving DecidableEq

def regnskapspliktOppfylt (opphørt : Bool) (tilKongen tilStortinget : Regnskap) :=
  !opphørt || (tilKongen == .iTide && tilStortinget == .iTide)

theorem beggeMottakere (konge storting : Regnskap) :
    regnskapspliktOppfylt true konge storting = true ↔
      konge = .iTide ∧ storting = .iTide := by
  cases konge <;> cases storting <;> decide

/-- § 47. Vi spør om hver av foreldrene har gitt skriftlig bestemmelse om oppdragelsen. -/
def børOrdneOppdragelse (alder : Nat) (beggeDøde skriftligA skriftligB : Bool) :=
  !myndig alder && beggeDøde && !(skriftligA || skriftligB)

theorem vilkårForOppdragelse (alder : Nat) (døde a b : Bool) :
    børOrdneOppdragelse alder døde a b = true ↔
      alder < 18 ∧ døde = true ∧ a = false ∧ b = false := by
  cases døde <;> cases a <;> cases b <;> simp [børOrdneOppdragelse, myndig, ← Nat.not_le]

end Grunnloven.Arv
