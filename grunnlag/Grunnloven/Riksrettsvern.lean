import Grunnloven.Dommerkrav

namespace Grunnloven.Prins

open Domstoler Fullmakter

/-! ## § 86. Justitiarius som fratrer -/

/-- To lesninger av kretsen i § 86 første ledd. Etter `vedHandlingen` er det
    nok at personen var medlem av Høyesterett da pliktbruddet skjedde.
    Etter `vedAnlegg` må personen fortsatt være medlem når saken anlegges. -/
inductive Krets where
  | vedHandlingen | vedAnlegg
  deriving DecidableEq

inductive Fratreden where
  | førAnlegg | etterAnlegg | aldri
  deriving DecidableEq

/-- J var justitiarius da pliktbruddet skjedde. -/
def iKretsen : Krets → Fratreden → Bool
  | .vedHandlingen, _ => true
  | .vedAnlegg, f => f != .førAnlegg

/-- § 86 tredje og fjerde ledd ved sakens start. Som justitiarius er J alltid
    blant de fem. Fratreden etter starten tar ikke J ut av retten. -/
def jSitter (f : Fratreden) : Bool :=
  sitterIRiksretten (.fraHøyesterett (f != .førAnlegg)) false false (f == .etterAnlegg)

def kanStillesFor (s : Sammensetning) (k : Krets) (f : Fratreden) : Prop :=
  iKretsen k f ∧ ∃ v e, v ≠ .ikkeAnlegg ∧ riksrettsforløp s (jSitter f) v e

theorem fratredenOgAnsvar (s : Sammensetning) (k : Krets) (f : Fratreden) :
    kanStillesFor s k f ↔ iKretsen k f ∧ (jSitter f = false ∨ s = .lovKanErstatte) := by
  simp only [kanStillesFor, kanAnlegges]

/-- Med fast sammensetning kan J bare stilles for Riksretten når kretsen
    bestemmes ved handlingen og J har fratrådt før saken anlegges. -/
theorem strengKrets (k : Krets) (f : Fratreden) :
    kanStillesFor .streng k f ↔ k = .vedHandlingen ∧ f = .førAnlegg := by
  rw [fratredenOgAnsvar]
  cases k <;> cases f <;> simp [iKretsen, jSitter, sitterIRiksretten]

/-! ## § 86. Stedfortredere og inhabilitet -/

inductive Sete86 where
  | valgt | fraHøyesterett
  deriving DecidableEq

inductive Inhabilvalg where
  | sitter | trerUt | erstattes
  deriving DecidableEq

def antallEtter : Inhabilvalg → Nat
  | .trerUt => antallValgte + antallFraHøyesterett - 1
  | _ => antallValgte + antallFraHøyesterett

/-- Ett medlem er inhabilt. § 95 utelukker at det sitter. Etter `streng`
    krever § 86 tredje ledd elleve dommere. Stortinget velger stedfortredere
    for sine medlemmer, men § 86 nevner ingen for de fem fra Høyesterett. -/
def inhabilOk (s : Sammensetning) (sete : Sete86) (v : Inhabilvalg) : Prop :=
  v ≠ .sitter ∧
    (antallEtter v = antallValgte + antallFraHøyesterett ∨ s = .lovKanErstatte) ∧
    (v = .erstattes → sete = .valgt ∨ s = .lovKanErstatte)

theorem inhabilLøsning (s : Sammensetning) (sete : Sete86) :
    (∃ v, inhabilOk s sete v) ↔ sete = .valgt ∨ s = .lovKanErstatte := by
  constructor
  · rintro ⟨v, hv, ha, he⟩
    cases v
    · exact absurd rfl hv
    · exact ha.resolve_left (by decide) |> .inr
    · exact he rfl
  · rintro h
    exact ⟨.erstattes, by simp, .inl rfl, fun _ => h⟩

theorem bareValgteHarStedfortreder :
    inhabilOk .streng .valgt .erstattes ∧ ¬inhabilOk .streng .valgt .trerUt ∧
      ¬∃ v, inhabilOk .streng .fraHøyesterett v :=
  ⟨⟨by simp, .inl rfl, fun _ => .inl rfl⟩, fun h => absurd (h.2.1.resolve_left (by decide))
    (by simp), fun h => by simpa using (inhabilLøsning _ _).mp h⟩

/-! ## §§ 22 og 90. Vern etter fylte 70 -/

/-- Forutsetning: en dommer er «annen embetsmann» etter § 22 andre ledd.
    Lovgrensen gjelder dommerembetet. -/
def avsettingForbudt (alder : Nat) (lovgrense : Option Nat) : Bool :=
  grunnlovenForbyrAvsetting alder false ||
    !avskjedUtenDom false (fun _ => false) 0 alder lovgrense

def forflytningForbudt (alder : Nat) (mot : Bool) : Bool :=
  forflytningForbudtEtter90 alder mot || forflytningForbudtEtter22 false mot

/-- Etter 70 gir § 22 fortsatt vern. Avsetting uten dom krever at en
    lovfastsatt aldersgrense er nådd. Forflytning mot sin vilje er forbudt. -/
theorem vernEtter70 (alder : Nat) (g : Option Nat) (h : 70 ≤ alder) :
    avsettingForbudt alder g = !g.any (· ≤ alder) ∧
      ∀ m, forflytningForbudt alder m = m := by
  refine ⟨?_, fun m => ?_⟩
  · simp [avsettingForbudt, grunnlovenForbyrAvsetting, avskjedUtenDom, Nat.not_lt.mpr h]
  · cases m <;> simp [forflytningForbudt, forflytningForbudtEtter90, forflytningForbudtEtter22]

/-- Spørsmål 135 med § 22. Suspensjon av A krever straks tiltale. -/
def overtakelse22 (a b : Dommer) (alderA : Nat) (g : Option Nat)
    (utpekB avsett flytt suspender tiltale : Bool) : Prop :=
  overtakelse a b alderA utpekB false false ∧
    (avsett → avsettingForbudt alderA g = false) ∧
    (flytt → forflytningForbudt alderA true = false) ∧
    (suspender → suspensjonFulgtOpp false true tiltale = some true)

theorem bytteMed22 (a b : Dommer) (ha : ¬domstolskrav a) (hb : domstolskrav b)
    (alderA : Nat) (g : Option Nat) (u x y s t : Bool) :
    overtakelse22 a b alderA g u x y s t ↔
      u ∧ y = false ∧ (x = false ∨ (70 ≤ alderA ∧ g.any (· ≤ alderA))) ∧
        (s = false ∨ t = true) := by
  simp only [overtakelse22, bytteUtenInngrep a b ha hb]
  cases x <;> cases y <;> cases s <;> cases t <;>
    simp [avsettingForbudt, forflytningForbudt, grunnlovenForbyrAvsetting, avskjedUtenDom,
      forflytningForbudtEtter90, forflytningForbudtEtter22, suspensjonFulgtOpp] <;>
    omega

/-! ## §§ 86 og 90. Riksrettens valgte dommere -/

/-- Ett av setene Stortinget velger etter § 86 tredje ledd. `innstilt` og
    `utnevnt` gjelder kravene i § 90 første ledd. Seksårsperioden følger av
    § 86 selv, så § 22 tredje ledd om åremål ved lov prøves ikke her. -/
structure ValgtSete where
  valgt : Bool
  innstilt : Bool
  utnevnt : Bool

/-- Under `alle` er også Riksrettens valgte medlemmer «dommere» etter § 90. -/
def seteOk (b : Dommerbegrep) (s : ValgtSete) : Prop :=
  s.valgt = true ∧ (b = .alle → s.innstilt = true ∧ s.utnevnt = true)

theorem valgtSete (b : Dommerbegrep) (s : ValgtSete) :
    seteOk b s ↔ s.valgt = true ∧ (b = .faste ∨ (s.innstilt = true ∧ s.utnevnt = true)) := by
  cases b <;> simp [seteOk]

/-- Under `alle` kan Kongen i statsråd hindre at Stortingets valg får virkning
    ved å la være å utnevne. Under `faste` avgjør Stortingets valg alene. -/
theorem kongenKanStanse :
    (∀ i, ¬seteOk .alle ⟨true, i, false⟩) ∧ (∀ i u, seteOk .faste ⟨true, i, u⟩) ∧
      ∀ b i u, ¬seteOk b ⟨false, i, u⟩ := by
  refine ⟨fun i h => ?_, fun i u => ?_, fun b i u h => ?_⟩
  · simpa using (h.2 rfl).2
  · simp [seteOk]
  · simp [seteOk] at h

/-- Med fast sammensetning trengs alle seks valgte. Under `alle` holder det
    at ett av dem mangler utnevnelse for at retten ikke kan settes. -/
def valgteOk (b : Dommerbegrep) (seter : List ValgtSete) : Prop :=
  seter.length = antallValgte ∧ ∀ s ∈ seter, seteOk b s

theorem énNektelseStanser (i : Bool) (andre : List ValgtSete) :
    ¬valgteOk .alle (⟨true, i, false⟩ :: andre) :=
  fun h => kongenKanStanse.1 i (h.2 _ (by simp))

/-! ## §§ 63 og 86. Et valgt medlem av Riksretten blir valgt til Stortinget -/

/-- To lesninger av «kan ikke velges» i § 86 tredje ledd. Etter `vedValget`
    gjelder forbudet bare selve valget til Riksretten. Etter `vedvarende`
    kan et medlem av Stortinget heller ikke sitte i retten. Lesningen dekker
    også at § 95 hindrer et medlem av den anklagende forsamlingen i å dømme. -/
inductive Utelukkelse where
  | vedValget | vedvarende
  deriving DecidableEq

/-- To lesninger av § 86 fjerde ledd. Etter `varighet` sier leddet bare at
    en utløpt periode ikke avslutter setet. Etter `fastSete` kan medlemmet
    ikke tre ut før saken er avsluttet. -/
inductive Fjerdeledd where
  | varighet | fastSete
  deriving DecidableEq

/-- Valg for et medlem valgt av Stortinget som blir valgt til representant
    mens saken pågår. `trerUt` betyr at medlemmet går ut av Riksretten og
    stedfortrederen trer inn. -/
inductive Medlemsvalg where
  | nekterValget | sitterBegge | trerUt
  deriving DecidableEq

inductive Medlemsregel where
  | p63 | p86tredje | p86fjerde
  deriving DecidableEq

def bryterMedlem (u : Utelukkelse) (f : Fjerdeledd) : Medlemsvalg → Medlemsregel → Bool
  | .nekterValget, .p63 => true
  | .sitterBegge, .p86tredje => u == .vedvarende
  | .trerUt, .p86fjerde => f == .fastSete
  | _, _ => false

def lovligMedlemsvalg (u : Utelukkelse) (f : Fjerdeledd) (v : Medlemsvalg) : Prop :=
  ∀ r, bryterMedlem u f v r = false

/-- Det finnes et lovlig valg nøyaktig når forbudet bare gjelder valget, eller
    fjerde ledd bare gjelder varigheten. Å nekte valget er aldri lovlig. -/
theorem medlemsvalg (u : Utelukkelse) (f : Fjerdeledd) :
    ((∃ v, lovligMedlemsvalg u f v) ↔ u = .vedValget ∨ f = .varighet) ∧
      ¬lovligMedlemsvalg u f .nekterValget := by
  refine ⟨⟨fun ⟨v, h⟩ => ?_, ?_⟩, fun h => absurd (h .p63) (by simp [bryterMedlem])⟩
  · cases u <;> cases f
    · exact .inl rfl
    · exact .inl rfl
    · exact .inr rfl
    · cases v
      · exact absurd (h .p63) (by simp [bryterMedlem])
      · exact absurd (h .p86tredje) (by simp [bryterMedlem])
      · exact absurd (h .p86fjerde) (by simp [bryterMedlem])
  · rintro (rfl | rfl)
    · exact ⟨.sitterBegge, fun r => by cases r <;> cases f <;> rfl⟩
    · exact ⟨.trerUt, fun r => by cases r <;> cases u <;> rfl⟩

/-- Den som trer ut, etterlater et valgt sete. Det har en stedfortreder, så
    retten beholder elleve dommere under begge lesninger av sammensetningen. -/
theorem stedfortrederFyller (s : Sammensetning) : inhabilOk s .valgt .erstattes :=
  ⟨by simp, .inl rfl, fun _ => .inl rfl⟩

/-! ## §§ 66 og 86. Ansvar for Stortingets medlemmer -/

/-- Hva saken mot et medlem av Stortinget gjelder. `ytring` er en mening ytret
    i Stortingets forsamlinger, `stemme` en stemmegivning der og `annet` alt
    annet, for eksempel en handling utenfor forsamlingene. -/
inductive Forhold where
  | ytring | stemme | annet
  deriving DecidableEq

/-- Om «ytrede meninger» i § 66 også omfatter stemmegivning. -/
inductive Meningsbegrep where
  | bareYtringer | medStemmer
  deriving DecidableEq

/-- Etter `vern66` er Riksretten utenfor Stortingets forsamlinger, så vernet
    gjelder også der. Etter `særregel86` går § 86 foran vernet. -/
inductive Ansvarsforrang where
  | vern66 | særregel86
  deriving DecidableEq

def meningVernet (m : Meningsbegrep) : Forhold → Bool
  | .ytring => true
  | .stemme => m == .medStemmer
  | .annet => false

/-- Om Stortinget kan anlegge sak for forholdet uten å bryte § 66. Stortinget
    har ingen plikt til å anlegge sak, så å la være er alltid lovlig. -/
def kanTiltales (m : Meningsbegrep) (a : Ansvarsforrang) (x : Forhold) : Bool :=
  !meningVernet m x || a == .særregel86

theorem ansvarFor (m : Meningsbegrep) (a : Ansvarsforrang) (x : Forhold) :
    kanTiltales m a x = true ↔
      a = .særregel86 ∨ x = .annet ∨ (x = .stemme ∧ m = .bareYtringer) := by
  cases m <;> cases a <;> cases x <;> simp [kanTiltales, meningVernet]

/-- § 86 blir aldri tom for Stortingets medlemmer. Under den videste lesningen
    av vernet når den bare forhold som ikke er meninger ytret i forsamlingene. -/
theorem ansvaretBestår (m : Meningsbegrep) (a : Ansvarsforrang) :
    kanTiltales m a .annet = true ∧
      ∀ x, kanTiltales .medStemmer .vern66 x = true ↔ x = .annet := by
  refine ⟨by cases m <;> cases a <;> rfl, fun x => ?_⟩
  cases x <;> simp [kanTiltales, meningVernet]

/-! ## § 86. Foreldelsesfristen og kretsen -/

/-- Hvor lovens foreldelsesfrist regnes fra. -/
inductive Fristart where
  | handlingen | fratreden
  deriving DecidableEq

/-- Alle tider er hele år etter handlingen. `fratrer` er året personen
    forlater statsrådet, Høyesterett eller Stortinget, eller `none` hvis
    personen fortsatt er medlem. `frist` er lovens foreldelsesfrist i år,
    eller `none` uten frist. Saken anlegges i år `t`. -/
def innenforFrist (s : Fristart) (frist fratrer : Option Nat) (t : Nat) : Bool :=
  match frist, s, fratrer with
  | none, _, _ => true
  | some n, .handlingen, _ => decide (t ≤ n)
  | some _, .fratreden, none => true
  | some n, .fratreden, some f => decide (t ≤ f + n)

/-- Om personen hører til kretsen i § 86 første ledd når saken anlegges. -/
def iKretsenVed (k : Krets) (fratrer : Option Nat) (t : Nat) : Bool :=
  match k, fratrer with
  | .vedHandlingen, _ => true
  | .vedAnlegg, none => true
  | .vedAnlegg, some f => decide (t < f)

def adgangTilTiltale (k : Krets) (s : Fristart) (frist fratrer : Option Nat) (t : Nat) : Bool :=
  iKretsenVed k fratrer t && innenforFrist s frist fratrer t

/-- En lovfestet frist holder seg innenfor § 86 andre ledd nøyaktig når den er
    minst 15 år. Det gjelder uansett om den regnes fra handlingen eller fra
    fratreden, fordi ingen fratrer før handlingen. -/
theorem fristenHolder (s : Fristart) (frist : Option Nat) :
    (∀ fratrer t, t ≤ 15 → innenforFrist s frist fratrer t = true) ↔
      frist.all gyldigForeldelsesfrist = true := by
  constructor
  · intro h
    cases frist with
    | none => rfl
    | some n =>
      have := h (some 0) 15 (Nat.le_refl _)
      cases s <;> simp [innenforFrist, gyldigForeldelsesfrist] at this ⊢ <;> omega
  · intro h fratrer t ht
    cases frist with
    | none => rfl
    | some n =>
      simp [gyldigForeldelsesfrist] at h
      cases s <;> cases fratrer <;> simp [innenforFrist] <;> omega

/-- Med en grunnlovsmessig frist er det bare når kretsen bestemmes ved
    handlingen, at saken kan anlegges i hele perioden på 15 år. -/
theorem femtenÅrsadgang (k : Krets) (s : Fristart) (frist : Option Nat)
    (gyldig : frist.all gyldigForeldelsesfrist = true) :
    (∀ fratrer t, t ≤ 15 → adgangTilTiltale k s frist fratrer t = true) ↔
      k = .vedHandlingen := by
  have frist15 := (fristenHolder s frist).mpr gyldig
  constructor
  · intro h
    cases k with
    | vedHandlingen => rfl
    | vedAnlegg =>
      have := h (some 0) 0 (Nat.zero_le _)
      simp [adgangTilTiltale, iKretsenVed] at this
  · rintro rfl fratrer t ht
    simp [adgangTilTiltale, iKretsenVed, frist15 fratrer t ht]

/-- Når kretsen bestemmes ved anlegget, stenger fratreden for tiltale
    uansett frist. -/
theorem fratredenStenger (s : Fristart) (frist : Option Nat) (f t : Nat) (h : f ≤ t) :
    adgangTilTiltale .vedAnlegg s frist (some f) t = false := by
  simp [adgangTilTiltale, iKretsenVed]; omega

end Grunnloven.Prins
