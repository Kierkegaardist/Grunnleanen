import Grunnloven.Grunnlovsendring

namespace Grunnloven.Valg

/-- § 51. Vurder lovgrunnlaget for hvert emne uavhengig av praksis ved valget. -/
def manntallsregler (føringVedLov innføringVedLov : Bool) : Bool :=
  føringVedLov && innføringVedLov

/-- §§ 49 første ledd, 55 og 58. For § 55 oppgis etterlevelsen av
    manntallsreglene og av øvrige lovbestemte fremgangsmåter hver for seg. -/
structure Gjennomføring where
  fritt : Bool
  hemmelig : Bool
  manntallsreglerFulgt : Bool
  øvrigeFremgangsmåterFulgt : Bool
  særskiltPerKommune : Bool

/-- Utvalgte krav til et konkret valg. Avgjør ikke valgets gyldighet. -/
def gjennomført (v : Gjennomføring) :=
  v.fritt && v.hemmelig && v.manntallsreglerFulgt &&
    v.øvrigeFremgangsmåterFulgt && v.særskiltPerKommune

theorem beggeEmnerKreves (f i : Bool) :
    manntallsregler f i = true ↔ f = true ∧ i = true := by
  simp [manntallsregler]

/-- Selv når begge emner er lovregulert, kan praksis svikte. -/
theorem lovreguleringSikrerIkkeEtterlevelse :
    manntallsregler true true = true ∧
    gjennomført ⟨true, true, false, true, true⟩ = false := by decide

theorem øvrigeReglerAvgjørNårRestenErOppfylt (fulgt : Bool) :
    gjennomført ⟨true, true, true, fulgt, true⟩ = fulgt := by
  cases fulgt <;> rfl

/-- § 50. For utenlandsbosatte gis resultatet av lovens tilleggsvilkår separat. -/
def stemmerett (norsk : Bool) (fødselsår valgår : Nat) (utenlands lovvilkår : Bool) :=
  norsk && decide (fødselsår + 18 ≤ valgår) && (!utenlands || lovvilkår)

theorem fyllerAtten (år : Nat) (lov : Bool) :
    stemmerett true år (år + 18) false lov := by simp [stemmerett]

/-- § 54 første ledd. Året for forrige ordinære valg og den fastsatte valgdagen. -/
def ordinærtValg (forrige år måned : Nat) : Bool :=
  decide (år = forrige + 4 ∧ 1 ≤ måned ∧ måned ≤ 9)

def toTredjedelerAvAlle (ja : Nat) : Bool :=
  decide (ja ≤ medlemstall ∧ 2 * medlemstall ≤ 3 * ja)

theorem alleMedlemmerTeller (ja : Nat) :
    toTredjedelerAvAlle ja ↔ 113 ≤ ja ∧ ja ≤ 169 := by
  simp [toTredjedelerAvAlle]
  unfold medlemstall
  omega

/-- § 54 andre til fjerde ledd. Varighet i hele dager. -/
inductive Tiltak where
  | forlengelse (dager : Nat)
  | utsettelse (dager : Nat)

inductive Vedtaksorgan where
  | stortinget (ja : Nat)
  | kongenIStatsråd (kanSamles : Bool)

/-- Hendelsen må være egnet til å hindre en vesentlig del av velgerne.
    Fristen gjelder avslutningen regnet fra fastsatt valgdag. -/
def kanEndreValgting (organ : Vedtaksorgan) (tiltak : Tiltak)
    (ekstraordinært egnetTilÅHindre nødvendig avsluttetInnenMåned : Bool) : Bool :=
  ekstraordinært && egnetTilÅHindre && nødvendig && avsluttetInnenMåned &&
    (match organ with
     | .stortinget ja => toTredjedelerAvAlle ja
     | .kongenIStatsråd kanSamles => !kanSamles) &&
    (match tiltak, organ with
     | .forlengelse d, _ => decide (d = 1)
     | .utsettelse d, .stortinget _ => decide (0 < d)
     | .utsettelse d, .kongenIStatsråd _ => decide (0 < d ∧ d ≤ 7))

/-- § 54 femte ledd. Bare det sittende Stortingets stemmer teller.
    Hindringen må ha rammet en vesentlig del av velgerne. -/
def kanVedtaOmvalg (ja : Nat) (ekstraordinært faktiskHindret nødvendig : Bool) : Bool :=
  ekstraordinært && faktiskHindret && nødvendig && toTredjedelerAvAlle ja

theorem fareAleneErIkkeNokTilOmvalg :
    kanEndreValgting (.stortinget 113) (.utsettelse 8) true true true true = true ∧
    kanVedtaOmvalg 113 true false true = false := by decide

theorem kongensUtsettelsesgrense (d : Nat) (kanSamles : Bool) :
    kanEndreValgting (.kongenIStatsråd kanSamles) (.utsettelse d) true true true true ↔
      kanSamles = false ∧ 1 ≤ d ∧ d ≤ 7 := by
  simp [kanEndreValgting, Nat.lt_iff_add_one_le]

/-- §§ 56–59. Heltallskilometer i kvadrat. Poeng oppgis i tideler. -/
def distrikter : Nat := 19
def poengTideler (innbyggere km2 : Nat) := 10 * innbyggere + 18 * km2
def direkte : Nat := medlemstall - distrikter
def distriktskrav (seter : List Nat) : Prop :=
  seter.length = distrikter ∧ seter.sum = medlemstall ∧ ∀ n ∈ seter, 4 ≤ n

/-- Antall, sum og minstekrav bestemmer ikke fordelingen, selv med
    distriktene i fast rekkefølge. Ingen av testene bruker poengtall. -/
theorem flereFordelingerMulige :
    ∃ a b, distriktskrav a ∧ distriktskrav b ∧ a ≠ b := by
  refine ⟨8 :: 8 :: List.replicate 17 9, 7 :: 9 :: List.replicate 17 9, ?_⟩
  unfold distriktskrav
  decide

theorem direkteTotalt (seter : List Nat) (h : distriktskrav seter) :
    (seter.map (· - 1)).sum = 150 := by
  suffices ∀ xs : List Nat, (∀ n ∈ xs, 4 ≤ n) →
      (xs.map (· - 1)).sum + xs.length = xs.sum by
    have hs := this seter h.2.2
    rw [h.1, h.2.1, distrikter, medlemstall] at hs
    omega
  intro xs
  induction xs with
  | nil => simp
  | cons n xs ih =>
    intro kr
    simp only [List.forall_mem_cons] at kr
    have hs := ih kr.2
    simp only [List.map_cons, List.sum_cons, List.length_cons]
    omega

/-- § 59. Nasjonal adgang til utjevning, ikke en garanti for mandat. -/
def kvalifisert (registrert alleDistrikter : Bool) (stemmer totalt : Nat) :=
  registrert && alleDistrikter && decide (0 < totalt ∧ stemmer ≤ totalt ∧ totalt ≤ 25 * stemmer)

theorem sperregrense (s t : Nat) (positivt : 0 < t) (mulig : s ≤ t) :
    kvalifisert true true s t ↔ (t + 24) / 25 ≤ s := by
  simp [kvalifisert, positivt, mulig]
  omega

/-- § 59 fjerde ledd. Landstallet i mandater må være beregnet uten
    stemmer og mandater til lister som falt utenfor tredje ledd. -/
def kanFåUtjevning (registrert alleDistrikter : Bool)
    (stemmer totalt direktemandater landstall : Nat) : Bool :=
  kvalifisert registrert alleDistrikter stemmer totalt &&
    decide (direktemandater < landstall)

theorem kvalifisertUtenUnderskudd (n : Nat) :
    kvalifisert true true 400 10000 = true ∧
    kanFåUtjevning true true 400 10000 n n = false := by
  exact ⟨by decide, by simp [kanFåUtjevning]⟩

/-- Eksakt divisjon. Fem ganger delingstallet er 7, 15, 25, 35, … -/
def deler (seter : Nat) := if seter = 0 then 7 else 5 * (2 * seter + 1)

theorem voksendeDeler (n : Nat) : deler n < deler (n + 1) := by
  unfold deler
  split <;> split <;> omega

/-- Hver liste har en unik indeks. Rekkefølgen ved helt like tall er gitt
    av et antatt loddutfall. Historikken har siste mandat først. -/
structure Distrikt where
  stemmer : Nat → Nat
  første : Nat
  øvrige : List Nat

def kvotient (d : Distrikt) (historikk : List Nat) (i : Nat) : Rat :=
  (5 * d.stemmer i : Nat) / (deler (historikk.count i) : Rat)

def best (d : Distrikt) (h : List Nat) (a b : Nat) : Nat :=
  if kvotient d h a < kvotient d h b then b
  else if kvotient d h a = kvotient d h b ∧ d.stemmer a < d.stemmer b then b
  else a

def vinner (d : Distrikt) (h : List Nat) := d.øvrige.foldl (best d h) d.første

theorem vedLikKvotient (d : Distrikt) (h : List Nat) (a b : Nat)
    (lik : kvotient d h a = kvotient d h b) :
    best d h a b = if d.stemmer a < d.stemmer b then b else a := by
  simp [best, lik]

theorem vinnerStilte (d : Distrikt) (h : List Nat) :
    vinner d h ∈ d.første :: d.øvrige := by
  suffices ∀ (xs : List Nat) (a : Nat), xs.foldl (best d h) a ∈ a :: xs by exact this _ _
  intro xs
  induction xs with
  | nil => simp
  | cons b xs ih =>
    intro a
    rw [List.foldl_cons]
    rcases List.mem_cons.mp (ih (best d h a b)) with lik | med
    · rw [lik]
      unfold best
      grind
    exact List.mem_cons_of_mem _ (List.mem_cons_of_mem _ med)

theorem høyesteKvotient (d : Distrikt) (h : List Nat) (i : Nat)
    (med : i ∈ d.første :: d.øvrige) :
    kvotient d h i ≤ kvotient d h (vinner d h) := by
  suffices ∀ (xs : List Nat) (a i : Nat), i ∈ a :: xs →
      kvotient d h i ≤ kvotient d h (xs.foldl (best d h) a) by exact this _ _ _ med
  intro xs
  induction xs with
  | nil => simp
  | cons b xs ih =>
    intro a j hi
    simp only [List.foldl_cons]
    have neste := ih (best d h a b)
    rcases List.mem_cons.mp hi with rfl | hi
    · refine Rat.le_trans ?_ (neste _ (List.mem_cons_self ..))
      unfold best
      grind
    rcases List.mem_cons.mp hi with rfl | hi
    · refine Rat.le_trans ?_ (neste _ (List.mem_cons_self ..))
      unfold best
      grind
    exact neste _ (List.mem_cons_of_mem _ hi)

def fordel (d : Distrikt) : Nat → List Nat
  | 0 => []
  | n + 1 => let h := fordel d n; vinner d h :: h

theorem riktigAntall (d : Distrikt) (n : Nat) : (fordel d n).length = n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [fordel, ih]

theorem ingenMisterMandat (d : Distrikt) (n i : Nat) :
    (fordel d n).count i ≤ (fordel d (n + 1)).count i := by
  simp [fordel, List.count_cons]

/-! ## §§ 57 og 59. Når ingen parti kvalifiserer -/

/-- Ett parti på landsplan. `landstall` er resultatet av beregningen i
    § 59 fjerde ledd. Det har bare betydning når partiet oppfyller tredje ledd. -/
structure Landsparti where
  registrert : Bool
  alleDistrikter : Bool
  stemmer : Nat
  direkte : Nat
  landstall : Nat

def Landsparti.kvalifiserer (p : Landsparti) (totalt : Nat) : Bool :=
  kvalifisert p.registrert p.alleDistrikter p.stemmer totalt

def Landsparti.kanFå (p : Landsparti) (totalt : Nat) : Bool :=
  kanFåUtjevning p.registrert p.alleDistrikter p.stemmer totalt p.direkte p.landstall

/-- Hva som skjer med utjevningsmandatet i ett distrikt. -/
inductive Utjevningsplass where
  | ubesatt
  | somDirekte (p : Landsparti)
  | utjevning (p : Landsparti)

inductive Valgregel where
  | antall57 | første59 | tredje59 | fjerde59
  deriving DecidableEq

/-- § 57 første ledd krever 169 representanter. § 59 første ledd krever ett
    utjevningsmandat i hvert distrikt. Tredje og fjerde ledd avgjør hvem som
    kan få det. -/
def bryter (totalt : Nat) : Utjevningsplass → Valgregel → Bool
  | .ubesatt, .antall57 => true
  | .somDirekte _, .første59 => true
  | .utjevning p, .tredje59 => !p.kvalifiserer totalt
  | .utjevning p, .fjerde59 => p.kvalifiserer totalt && !decide (p.direkte < p.landstall)
  | _, _ => false

/-- Plassen kan stå tom eller gå til et parti som har stilt liste. -/
def valgmuligheter (ps : List Landsparti) : List Utjevningsplass :=
  .ubesatt :: ps.map .somDirekte ++ ps.map .utjevning

def lovligPlass (ps : List Landsparti) (totalt : Nat) (v : Utjevningsplass) : Prop :=
  v ∈ valgmuligheter ps ∧ ∀ r, bryter totalt v r = false

/-- Plassen kan besettes lovlig nøyaktig når et parti både oppfyller tredje
    ledd og har underskudd etter fjerde ledd. -/
theorem lovligPlassFinnes (ps : List Landsparti) (totalt : Nat) :
    (∃ v, lovligPlass ps totalt v) ↔ ∃ p ∈ ps, p.kanFå totalt = true := by
  constructor
  · rintro ⟨v, hv, hr⟩
    simp only [valgmuligheter, List.mem_cons, List.mem_append, List.mem_map] at hv
    rcases hv with (rfl | ⟨p, _, rfl⟩) | ⟨p, hp, rfl⟩
    · exact absurd (hr .antall57) (by simp [bryter])
    · exact absurd (hr .første59) (by simp [bryter])
    · refine ⟨p, hp, ?_⟩
      have h3 := hr .tredje59
      have h4 := hr .fjerde59
      simp only [bryter, Landsparti.kvalifiserer] at h3 h4
      simp only [Landsparti.kanFå, kanFåUtjevning]
      revert h3 h4
      cases kvalifisert p.registrert p.alleDistrikter p.stemmer totalt <;>
        cases decide (p.direkte < p.landstall) <;> simp
  · rintro ⟨p, hp, h⟩
    refine ⟨.utjevning p, ?_, ?_⟩
    · simp [valgmuligheter, hp]
    · simp only [Landsparti.kanFå, kanFåUtjevning, Bool.and_eq_true, decide_eq_true_eq] at h
      intro r
      cases r <;> simp [bryter, Landsparti.kvalifiserer, h.1, h.2]

/-- Uten et parti som oppfyller tredje ledd bryter hvert valg en regel:
    en tom plass bryter § 57, et direktemandat bryter § 59 første ledd, og
    et utjevningsmandat bryter tredje ledd. -/
theorem ingenKvalifiserer (ps : List Landsparti) (totalt : Nat)
    (h : ∀ p ∈ ps, p.kvalifiserer totalt = false) (v : Utjevningsplass)
    (hv : v ∈ valgmuligheter ps) : ∃ r, bryter totalt v r = true := by
  simp only [valgmuligheter, List.mem_cons, List.mem_append, List.mem_map] at hv
  rcases hv with (rfl | ⟨p, _, rfl⟩) | ⟨p, hp, rfl⟩
  · exact ⟨.antall57, rfl⟩
  · exact ⟨.første59, rfl⟩
  · exact ⟨.tredje59, by simp [bryter, h p hp]⟩

theorem finnesStørre {α : Type} (xs : List α) (a b : α → Nat)
    (h : (xs.map b).sum < (xs.map a).sum) : ∃ x ∈ xs, b x < a x := by
  induction xs with
  | nil => simp at h
  | cons y ys ih =>
    simp only [List.map_cons, List.sum_cons] at h
    by_cases hy : b y < a y
    · exact ⟨y, by simp, hy⟩
    · obtain ⟨x, hx, hlt⟩ := ih (by omega)
      exact ⟨x, by simp [hx], hlt⟩

/-- Fjerde ledd holder stemmer og mandater til partier utenfor tredje ledd
    utenfor. Fordeler beregningen da 169 minus deres direktemandater, får de
    kvalifiserte partiene til sammen 19 flere mandater enn de har direkte.
    Forutsetningen gir bare mening når minst ett parti kvalifiserer. -/
def beregningStemmer (ps : List Landsparti) (totalt : Nat) : Prop :=
  let qs := ps.filter (·.kvalifiserer totalt)
  qs ≠ [] → (qs.map (·.landstall)).sum = (qs.map (·.direkte)).sum + distrikter

/-- Under forutsetningen avgjør tredje ledd alene om plassen kan besettes
    lovlig. Underskuddet i fjerde ledd kan ikke mangle for alle. -/
theorem utjevningMulig (ps : List Landsparti) (totalt : Nat)
    (hb : beregningStemmer ps totalt) :
    (∃ v, lovligPlass ps totalt v) ↔ ∃ p ∈ ps, p.kvalifiserer totalt = true := by
  rw [lovligPlassFinnes]
  constructor
  · rintro ⟨p, hp, h⟩
    simp only [Landsparti.kanFå, kanFåUtjevning, Bool.and_eq_true] at h
    exact ⟨p, hp, h.1⟩
  · rintro ⟨p, hp, hq⟩
    have hne : ps.filter (·.kvalifiserer totalt) ≠ [] := by
      intro he
      have : p ∈ ps.filter (·.kvalifiserer totalt) := List.mem_filter.mpr ⟨hp, hq⟩
      simp [he] at this
    have hs := hb hne
    obtain ⟨q, hq, hlt⟩ := finnesStørre _ (fun x : Landsparti => x.landstall)
      (fun x : Landsparti => x.direkte)
      (by rw [hs, distrikter]; omega)
    obtain ⟨hqps, hqk⟩ := List.mem_filter.mp hq
    refine ⟨q, hqps, ?_⟩
    simp only [Landsparti.kanFå, kanFåUtjevning, Bool.and_eq_true, decide_eq_true_eq]
    exact ⟨by simpa [Landsparti.kvalifiserer] using hqk, hlt⟩

end Grunnloven.Valg
