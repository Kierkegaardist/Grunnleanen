import Std

namespace Grunnloven

/-- § 57. Antall representanter på Stortinget. -/
def medlemstall : Nat := 169

/-- § 73. Ordinært oppmøte med kontroll av medlemstallet. -/
def ordinærtOppmøte (t : Nat) : Bool := decide (medlemstall ≤ 2 * t ∧ t ≤ medlemstall)

theorem ordinærGrense (t : Nat) : ordinærtOppmøte t ↔ 85 ≤ t ∧ t ≤ 169 := by
  unfold ordinærtOppmøte
  rw [decide_eq_true_eq]
  unfold medlemstall
  omega

/-- § 73. Nedre grense ved grunnlovsforslag. Øvre grense prøves i tallkrav. -/
def vedtaksført (tilStede : Nat) : Bool :=
  decide (3 * tilStede ≥ 2 * medlemstall)

/-- § 121. Alle tilstedeværende forutsettes å stemme ja eller nei. -/
def flertall (tilStede ja : Nat) : Bool :=
  decide (0 < tilStede ∧ 3 * ja ≥ 2 * tilStede)

def tallkrav (tilStede ja : Nat) : Prop :=
  ja ≤ tilStede ∧ tilStede ≤ medlemstall ∧ vedtaksført tilStede ∧ flertall tilStede ja

theorem oppmøtegrense (t : Nat) : vedtaksført t ↔ 113 ≤ t := by
  simp only [vedtaksført, decide_eq_true_eq]
  unfold medlemstall
  omega

theorem stemmegrense (t j : Nat) : flertall t j ↔ 0 < t ∧ (2 * t + 2) / 3 ≤ j := by
  simp only [flertall, decide_eq_true_eq]
  omega

/-- Nedre grense og et konkret tilfelle der den nås. -/
theorem minsteAntallJa :
    (∀ t j, tallkrav t j → 76 ≤ j) ∧ tallkrav 113 76 := by
  simp only [tallkrav, oppmøtegrense, stemmegrense, medlemstall]
  constructor
  · intro t j h
    omega
  · decide

theorem fulltOppmøte (j : Nat) : tallkrav 169 j ↔ 113 ≤ j ∧ j ≤ 169 := by
  simp only [tallkrav, oppmøtegrense, stemmegrense, medlemstall]
  omega

/-- § 121 første ledd. Nummereringen begynner på én etter hvert valg. -/
structure Tidspunkt where
  valgperiode : Nat
  storting : Nat

def innenFrist (tid : Tidspunkt) : Prop :=
  1 ≤ tid.storting ∧ tid.storting ≤ 3

def tidskrav (forslag vedtak : Tidspunkt) : Prop :=
  innenFrist forslag ∧ innenFrist vedtak ∧ vedtak.valgperiode = forslag.valgperiode + 1

/-- Rettslige vurderinger og faktiske opplysninger må begrunnes utenfor modellen. -/
structure Endringssak where
  forslag : Tidspunkt
  vedtak : Tidspunkt
  tilStede : Nat
  ja : Nat
  forslagKunngjortVedTrykken : Prop
  forenligMedPrinsippene : Prop
  bevarerGrunnlovensÅnd : Prop

def Endringssak.modellkrav (sak : Endringssak) : Prop :=
  tidskrav sak.forslag sak.vedtak ∧ tallkrav sak.tilStede sak.ja ∧
  sak.forslagKunngjortVedTrykken ∧ sak.forenligMedPrinsippene ∧ sak.bevarerGrunnlovensÅnd

theorem kreverMellomliggendeValg (sak : Endringssak) (h : sak.modellkrav) :
    sak.forslag.valgperiode < sak.vedtak.valgperiode := by
  rw [h.1.2.2]
  exact Nat.lt_succ_self _

/-- § 121 andre ledd. Opplysningene gjelder samme bestemmelse etter vedtaket. -/
structure EtterVedtak where
  presidentUnderskrift : Prop
  sekretærUnderskrift : Prop
  sendtKongenTilKunngjøring : Prop
  kunngjortVedTrykkenSomGjeldende : Prop

/-- Samlet kontroll av sak og oppfølging, uten å fastsette ikrafttredelsen. -/
def Endringssak.fulgtOpp (sak : Endringssak) (e : EtterVedtak) : Prop :=
  sak.modellkrav ∧ e.presidentUnderskrift ∧ e.sekretærUnderskrift ∧
  e.sendtKongenTilKunngjøring ∧ e.kunngjortVedTrykkenSomGjeldende

theorem kunngjøringeneErUavhengige (sak : Endringssak) (h : sak.modellkrav) :
    ¬ sak.fulgtOpp ⟨True, True, True, False⟩ ∧
    ¬ ({ sak with forslagKunngjortVedTrykken := False } : Endringssak).fulgtOpp
      ⟨True, True, True, True⟩ ∧
    sak.fulgtOpp ⟨True, True, True, True⟩ :=
  ⟨fun k => k.2.2.2.2, fun k => k.1.2.2.1, h, trivial, trivial, trivial, trivial⟩

theorem ingenUtsattAvgjørelse (sak : Endringssak)
    (h : sak.forslag.valgperiode + 2 ≤ sak.vedtak.valgperiode) : ¬ sak.modellkrav := by
  intro k
  rw [k.1.2.2] at h
  omega

end Grunnloven
