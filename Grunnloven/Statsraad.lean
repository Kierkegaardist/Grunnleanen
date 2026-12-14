import Std

namespace Grunnloven.Statsråd

/-- § 12. Én statsminister inngår i medlemstallet. -/
def størrelse (n : Nat) : Bool := decide (8 ≤ n)

structure OrdinærtRåd where
  antall : Nat
  statsministre : Nat
  alleNorske : Bool
  alleStemmeberettigede : Bool

structure Tilkalt where
  norsk : Bool
  stortingsmedlem : Bool

/-- § 12 tredje ledd. Par blant alle som har sete samtidig. -/
structure Familiepar where
  ektefeller : Bool
  forelderOgBarn : Bool
  søsken : Bool

def sammensetning (råd : OrdinærtRåd) (overordentlig : Bool)
    (andre : List Tilkalt) (par : Familiepar) : Bool :=
  størrelse råd.antall && råd.statsministre == 1 && råd.alleNorske &&
    råd.alleStemmeberettigede &&
    andre.all (fun p => overordentlig && p.norsk && !p.stortingsmedlem) &&
    !(par.ektefeller || par.forelderOgBarn || par.søsken)

theorem stortingsmedlemUtelukket (råd : OrdinærtRåd) (anledning norsk : Bool)
    (før etter : List Tilkalt) (par : Familiepar) :
    sammensetning råd anledning (før ++ ⟨norsk, true⟩ :: etter) par = false := by
  simp [sammensetning]

theorem tilkalteTellerIkke (råd : OrdinærtRåd) (anledning : Bool)
    (andre : List Tilkalt) (par : Familiepar) (forLite : råd.antall < 8) :
    sammensetning råd anledning andre par = false := by
  simp [sammensetning, størrelse, Nat.not_le.mpr forLite]

section
private def åtte : OrdinærtRåd := ⟨8, 1, true, true⟩
private def ingenPar : Familiepar := ⟨false, false, false⟩

#guard sammensetning åtte false [] ingenPar
#guard !sammensetning { åtte with statsministre := 0 } false [] ingenPar
#guard !sammensetning { åtte with statsministre := 2 } false [] ingenPar
#guard !sammensetning { åtte with alleStemmeberettigede := false } false [] ingenPar
#guard !sammensetning { åtte with alleNorske := false } false [] ingenPar
#guard sammensetning åtte true [⟨true, false⟩] ingenPar
#guard !sammensetning åtte false [⟨true, false⟩] ingenPar
#guard !sammensetning åtte true [⟨false, false⟩] ingenPar
#guard !sammensetning åtte true [⟨true, false⟩] { ingenPar with ektefeller := true }
#guard !sammensetning åtte true [] { ingenPar with forelderOgBarn := true }
#guard !sammensetning åtte false [] { ingenPar with søsken := true }
end

/-- § 27 første punktum. Ved fravær gjelder svaret alle som er borte. -/
def møtepliktOppfylt (n møtt : Nat) (alleHarLovligForfall : Bool) : Bool :=
  møtt == n || alleHarLovligForfall

/-- § 27 første ledd første punktum: møteplikten er oppfylt nøyaktig når alle
    medlemmene møter, eller samtlige fraværende har lovlig forfall. -/
theorem møteplikt_iff (n møtt : Nat) (alleHarLovligForfall : Bool) :
    møtepliktOppfylt n møtt alleHarLovligForfall = true ↔
      møtt = n ∨ alleHarLovligForfall = true := by
  simp [møtepliktOppfylt]

/-- § 27 første ledd første punktum: fravær uten lovlig forfall bryter møteplikten. -/
theorem fraværUtenForfallBryterMøteplikt (n møtt : Nat) (h : møtt ≠ n) :
    møtepliktOppfylt n møtt false = false := by
  simp [møtepliktOppfylt, h]

/-- § 27 andre punktum. Fast antall plasser. Oppmøte før konstituering. -/
def beslutningsdyktig (n møtt : Nat) : Bool := decide (n < 2 * møtt)

def mangler (n møtt : Nat) : Nat := n / 2 + 1 - møtt

/-- § 29 andre ledd. Ved for lavt oppmøte krever vi lovlig forfall
for alle fraværende for å tallfeste plikten. -/
def måKonstituere (n møtt : Nat) (lovlig : Bool) : Option Nat :=
  if lovlig || beslutningsdyktig n møtt then some (mangler n møtt) else none

theorem akkuratHalvparten (k : Nat) : beslutningsdyktig (2 * k) k = false := by
  simp [beslutningsdyktig]

theorem minsteTillegg (n møtt tillegg : Nat) :
    beslutningsdyktig n (møtt + tillegg) ↔ mangler n møtt ≤ tillegg := by
  simp [beslutningsdyktig, mangler]
  omega

theorem nokLedigePlasser (n møtt : Nat) (positivt : 0 < n) (mulig : møtt ≤ n) :
    møtt + mangler n møtt ≤ n := by
  simp [mangler]
  omega

/-- § 15. Vurder én statsråd i perioden etter mistillitsvedtaket. -/
inductive Mistillit where
  | ingen | egen | annen | samlet
  deriving DecidableEq, Repr

def måSøke : Mistillit → Bool
  | .egen | .samlet => true
  | _ => false

def måInnvilge (m : Mistillit) (søkt : Bool) : Bool := måSøke m && søkt

/-- Tredje ledd fra vedtaket, også før søknaden. Etter fratreden
    vurderer vi ikke lenger handlinger i dette embetet. -/
def driftTillatt (m : Mistillit) (fratrådt nødvendig : Bool) : Option Bool :=
  if fratrådt then none else some (!måSøke m || nødvendig)

theorem etterFratreden (m : Mistillit) (n : Bool) : driftTillatt m true n = none := rfl

theorem bareEnAnnen (s n : Bool) :
    ¬måSøke .annen ∧ ¬måInnvilge .annen s ∧ driftTillatt .annen false n = some true := by
  cases s <;> cases n <;> decide

theorem plikterVedMistillit (m : Mistillit) (rammet : m = .egen ∨ m = .samlet) :
    måSøke m ∧ måInnvilge m true ∧
      driftTillatt m false false = some false ∧ driftTillatt m false true = some true := by
  rcases rammet with rfl | rfl <;> decide

theorem ingenAutomatiskSøknad (m : Mistillit) : måInnvilge m false = false := by
  simp [måInnvilge]

/-- § 31. Rollen viser i hvilken egenskap en person kontrasignerer. -/
inductive Signatur where
  | ingen | statsminister | første | foredragende | annen
  deriving DecidableEq, Repr

def rettSignatur (kommando statsminister : Bool) : Signatur :=
  if kommando then .foredragende else if statsminister then .statsminister else .første

def kontrasignert (kommando statsminister : Bool) (signert : Signatur) : Bool :=
  decide (signert = rettSignatur kommando statsminister)

/-- Nødvendig vilkår for en utferdiget beslutning. Andre krav er uavhengige. -/
def gyldig (kommando statsminister : Bool) (signert : Signatur) (øvrigeKrav : Prop) : Prop :=
  øvrigeKrav ∧ kontrasignert kommando statsminister signert

theorem ugyldigUtenSignatur (k p : Bool) (øvrige : Prop) : ¬gyldig k p .ingen øvrige := by
  cases k <;> cases p <;> simp [gyldig, kontrasignert, rettSignatur]

theorem entydigRolle (k p : Bool) (a b : Signatur)
    (ha : kontrasignert k p a) (hb : kontrasignert k p b) : a = b := by
  simp [kontrasignert] at ha hb
  exact ha.trans hb.symm

theorem stedfortreder (k p : Bool) : kontrasignert k p .første ↔ ¬k ∧ ¬p := by
  cases k <;> cases p <;> decide

theorem kommandosak (p : Bool) (s : Signatur) (øvrige : Prop) :
    gyldig true p s øvrige ↔ øvrige ∧ s = .foredragende := by
  simp [gyldig, kontrasignert, rettSignatur]

/-- Ordinær sak i statsrådet, med lovlig forfall og en beslutning som
    utferdiges av Kongen. Bare tallkrav og kontrasignatur prøves. -/
def rådskrav (n møtt tillegg : Nat) (p : Bool) (signert : Signatur) : Prop :=
  størrelse n ∧ møtt + tillegg ≤ n ∧ beslutningsdyktig n (møtt + tillegg) ∧
    kontrasignert false p signert

theorem minsteLovligeTillegg (n møtt : Nat) (p : Bool) (mulig : møtt ≤ n)
    (stortNok : størrelse n) :
    rådskrav n møtt (mangler n møtt) p (rettSignatur false p) ∧
    ∀ t s, rådskrav n møtt t p s → mangler n møtt ≤ t ∧ s = rettSignatur false p := by
  have minst : 8 ≤ n := of_decide_eq_true stortNok
  constructor
  · exact ⟨stortNok, nokLedigePlasser n møtt (by omega) mulig,
      (minsteTillegg n møtt _).mpr (Nat.le_refl _), by simp [kontrasignert]⟩
  · rintro t s ⟨_, _, nok, rett⟩
    exact ⟨(minsteTillegg n møtt t).mp nok, of_decide_eq_true rett⟩

/-- Valg når en ny sak tas opp etter personlig mistillit, før fratreden.
    Råd om realiteten omfatter også råd som i tillegg ber om utsettelse. -/
inductive Rådsvalg where
  | fravær | taus | bareUtsettelse | realitetsråd
  deriving DecidableEq

/-- Sju andre møter. Medlemmet har ikke lovlig forfall. Selve oppmøtet
    regnes ikke som en forretning. Realitetsbehandling er ikke nødvendig.
    Vi prøver særskilt om et frimodig råd om utsettelse er nødvendig (§ 15)
    og om det er nok til å si sin mening (§ 30 andre ledd). -/
def forenligEtterMistillit (nødvendig nok : Bool) (valg : Rådsvalg) : Prop :=
  møtepliktOppfylt 8 (if valg = .fravær then 7 else 8) false ∧
  (valg = .bareUtsettelse → driftTillatt .egen false nødvendig = some true) ∧
  (valg = .realitetsråd → driftTillatt .egen false false = some true) ∧
  (valg = .realitetsråd ∨ (valg = .bareUtsettelse ∧ nok))

theorem enesteRådsvalg (nødvendig nok : Bool) (valg : Rådsvalg) :
    forenligEtterMistillit nødvendig nok valg ↔
      valg = .bareUtsettelse ∧ nødvendig ∧ nok := by
  cases valg <;> simp [forenligEtterMistillit, møtepliktOppfylt, driftTillatt, måSøke]

end Grunnloven.Statsråd
