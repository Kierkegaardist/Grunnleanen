import Grunnloven.Arv
import Grunnloven.Fullmakter
import Grunnloven.Storting

namespace Grunnloven.Prins

open Fullmakter Storting Arv Rettigheter

/-- Samme prins og eneste embete. Utnevnelsen har funnet sted i alle tre faser. -/
inductive Fase where
  | førTiltredelse | iEmbetet | etterFratreden
  deriving DecidableEq

def rolle (f : Fase) : Person :=
  if f = .iEmbetet then .prinsEllerPrinsesseMedEmbete else .øvrigKongefamilie

/-- Også den som har fratrådt, må ha kunnet tiltre. -/
def muligForløp (h : Embetssak → Bool) (s : Nat) (sivilt : Bool) (f : Fase) : Bool :=
  utnevntMedTiltredelsesvalg h s sivilt true (decide (f ≠ .førTiltredelse))

theorem innkallingIEmbetet (h : Embetssak → Bool) (s : Nat) (sivilt : Bool) (f : Fase) :
    (muligForløp h s sivilt f ∧ kanInnkalles (rolle f)) ↔
      h (.utnevnelse s) ∧ sivilt = false ∧ f = .iEmbetet := by
  cases f <;> cases sivilt <;> simp [muligForløp, utnevntMedTiltredelsesvalg,
    utnevnelse, forbudMotÅBekle, rolle, kanInnkalles]

/-- § 75 h og § 37. Stortinget er ikke utpekt til dommer i saken. -/
def stortingsvalgISaken (f : Fase) (kreverMøte dømmer : Bool) : Prop :=
  (kreverMøte → kanInnkalles (rolle f)) ∧ (dømmer → rettDommer false false)

theorem møteUtenDom (f : Fase) (m d : Bool) :
    stortingsvalgISaken f m d ↔ (m = false ∨ f = .iEmbetet) ∧ d = false := by
  cases f <;> cases m <;> cases d <;>
    simp [stortingsvalgISaken, rolle, kanInnkalles, rettDommer]

/-- To mulige enedommere utenom Kongen. Opplysningene gjelder samme sak. -/
structure Dommer where
  tilgjengelig : Bool
  utpekt : Bool
  uavhengig : Svar
  upartisk : Svar

def mandat (d : Dommer) : Prop := d.tilgjengelig ∧ rettDommer false d.utpekt

def domstolskrav (d : Dommer) : Prop :=
  d.tilgjengelig ∧ d.uavhengig = .ja ∧ d.upartisk = .ja

def fellesValg (a b : Dommer) : Prop :=
  ∃ d, (d = a ∨ d = b) ∧ mandat d ∧ domstolskrav d

/-- Når hvert krav kan dekkes isolert, er deling mellom kandidatene
    den eneste måten et bekreftet felles valg kan mangle på. -/
theorem deltOppfyllelse (a b : Dommer) (m : mandat a ∨ mandat b)
    (k : domstolskrav a ∨ domstolskrav b) :
    ¬fellesValg a b ↔
      (mandat a ∧ ¬domstolskrav a ∧ ¬mandat b ∧ domstolskrav b) ∨
      (mandat b ∧ ¬domstolskrav b ∧ ¬mandat a ∧ domstolskrav a) := by
  simp only [fellesValg, or_and_right, exists_or, exists_eq_left]
  grind

end Grunnloven.Prins
