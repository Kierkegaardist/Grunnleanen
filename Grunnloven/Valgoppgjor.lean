import Grunnloven.Valg

/-!
# Valgoppgjøret etter §§ 57 og 59 (Funn 145)

En fullstendig, kjørbar modell av mandatfordelingen ved stortingsvalg:

* § 57 og valgloven § 11-3: fordeling av 169 mandater på 19 valgdistrikter
  etter ren Sainte-Laguë på arealtallet, med minst fire mandater per distrikt.
* § 59 andre ledd: direktemandatene i hvert distrikt etter modifisert
  Sainte-Laguë (første delingstall 1,4).
* § 59 tredje og fjerde ledd og valgloven § 11-7: utjevningskvoter med
  gjentatt beregning når et parti har fått flere direktemandater enn landstallet.
* § 59 femte ledd og valgloven § 11-8: plassering av utjevningsmandatene på
  distriktene etter vektede restkvotienter.

Hovedresultatet er at et fullstendig og lovlig valgoppgjør finnes nøyaktig når
minst ett parti oppfyller § 59 tredje ledd (Funn 145).
-/

namespace Grunnloven.Valgoppgjor

open Grunnloven.Valg

/-! ## Hjelpesetninger om summer over lister -/

theorem sumKonst {α : Type} (L : List α) (c : Nat) :
    (L.map fun _ => c).sum = c * L.length := by
  induction L with
  | nil => simp
  | cons _ L ih =>
    simp only [List.map_cons, List.sum_cons, List.length_cons, ih, Nat.mul_succ]
    omega

theorem sumPluss {α : Type} (L : List α) (f g : α → Nat) :
    (L.map fun x => f x + g x).sum = (L.map f).sum + (L.map g).sum := by
  induction L with
  | nil => simp
  | cons x L ih =>
    simp only [List.map_cons, List.sum_cons, ih]
    omega

theorem sumKongruens {α : Type} (L : List α) (f g : α → Nat) (h : ∀ x ∈ L, f x = g x) :
    (L.map f).sum = (L.map g).sum := by
  rw [List.map_congr_left h]

theorem sumLe {α : Type} (L : List α) (f g : α → Nat) (h : ∀ x ∈ L, f x ≤ g x) :
    (L.map f).sum ≤ (L.map g).sum := by
  induction L with
  | nil => simp
  | cons x L ih =>
    simp only [List.map_cons, List.sum_cons]
    have h1 := h x (by simp)
    have h2 := ih (fun y hy => h y (List.mem_cons_of_mem _ hy))
    omega

theorem sumMinus {α : Type} (L : List α) (f g : α → Nat) (h : ∀ x ∈ L, g x ≤ f x) :
    (L.map fun x => f x - g x).sum + (L.map g).sum = (L.map f).sum := by
  induction L with
  | nil => simp
  | cons x L ih =>
    simp only [List.map_cons, List.sum_cons]
    have h1 := h x (by simp)
    have h2 := ih (fun y hy => h y (List.mem_cons_of_mem _ hy))
    omega

/-- Er summene like og hvert ledd høyst like stort, er leddene like. -/
theorem likPunktvis {α : Type} (L : List α) (f g : α → Nat) (h : ∀ x ∈ L, f x ≤ g x)
    (hs : (L.map f).sum = (L.map g).sum) : ∀ x ∈ L, f x = g x := by
  induction L with
  | nil => simp
  | cons y L ih =>
    simp only [List.map_cons, List.sum_cons] at hs
    have hy := h y (by simp)
    have hL := sumLe L f g (fun z hz => h z (List.mem_cons_of_mem _ hz))
    intro x hx
    rcases List.mem_cons.mp hx with rfl | hx
    · omega
    · exact ih (fun z hz => h z (List.mem_cons_of_mem _ hz)) (by omega) x hx

/-- Summeringsrekkefølgen i en dobbel sum kan byttes. -/
theorem sumBytt {α β : Type} (A : List α) (B : List β) (f : α → β → Nat) :
    (A.map fun a => (B.map (f a)).sum).sum =
      (B.map fun b => (A.map fun a => f a b).sum).sum := by
  induction A with
  | nil => simp [sumKonst]
  | cons a A ih =>
    simp only [List.map_cons, List.sum_cons]
    rw [ih, sumPluss]

theorem sumIndikator {α : Type} [BEq α] [LawfulBEq α] (L : List α) (b : α) :
    (L.map fun x => if b == x then 1 else 0).sum = L.count b := by
  induction L with
  | nil => simp
  | cons x L ih =>
    simp only [List.map_cons, List.sum_cons, List.count_cons, ih]
    by_cases h : b = x
    · subst h
      simp
      omega
    · have h' : x ≠ b := fun e => h e.symm
      simp [h, h']

/-- Summen av antall forekomster over en liste uten gjentakelser. -/
theorem sumCount {α : Type} [BEq α] [LawfulBEq α] (L l : List α) (hL : L.Nodup) :
    (L.map fun x => l.count x).sum = (l.filter fun a => L.contains a).length := by
  induction l with
  | nil => simp [sumKonst]
  | cons a l ih =>
    simp only [List.count_cons]
    rw [sumPluss, ih, sumIndikator, hL.count, List.filter_cons]
    by_cases ha : a ∈ L <;> simp [ha]

theorem sumCountLe {α : Type} [BEq α] [LawfulBEq α] (L l : List α) (hL : L.Nodup) :
    (L.map fun x => l.count x).sum ≤ l.length := by
  rw [sumCount L l hL]
  exact List.length_filter_le _ _

theorem sumCountAlle {α : Type} [BEq α] [LawfulBEq α] (L l : List α) (hL : L.Nodup)
    (h : ∀ a ∈ l, a ∈ L) : (L.map fun x => l.count x).sum = l.length := by
  rw [sumCount L l hL, List.filter_eq_self.mpr]
  intro a ha
  simpa using h a ha

/-- En sum over en liste er lik summen over en delliste når leddene utenfor
    dellisten er null. -/
theorem sumDelliste {α : Type} (F L : List α) (hs : F.Sublist L) (hL : L.Nodup)
    (f : α → Nat) (h0 : ∀ x ∈ L, x ∉ F → f x = 0) : (L.map f).sum = (F.map f).sum := by
  revert hL h0
  induction hs with
  | slnil => intros; rfl
  | @cons l₁ l₂ a hs ih =>
    intro hL h0
    rw [List.nodup_cons] at hL
    have ha : a ∉ l₁ := fun m => hL.1 (hs.subset m)
    simp only [List.map_cons, List.sum_cons, h0 a (by simp) ha, Nat.zero_add]
    exact ih hL.2 (fun x hx hxF => h0 x (List.mem_cons_of_mem _ hx) hxF)
  | @cons_cons l₁ l₂ a hs ih =>
    intro hL h0
    rw [List.nodup_cons] at hL
    simp only [List.map_cons, List.sum_cons]
    rw [ih hL.2 (fun x hx hxF => h0 x (List.mem_cons_of_mem _ hx) (by
      intro m
      rcases List.mem_cons.mp m with rfl | m
      · exact hL.1 hx
      · exact hxF m))]

/-- En venstrefolding som i hvert steg beholder ett av to elementer, ender
    på et element fra listen. -/
theorem foldlVelger {α : Type} (f : α → α → α) (hf : ∀ a b, f a b = a ∨ f a b = b) :
    ∀ (xs : List α) (a : α), xs.foldl f a ∈ a :: xs := by
  intro xs
  induction xs with
  | nil => intro a; simp
  | cons b xs ih =>
    intro a
    rw [List.foldl_cons]
    rcases List.mem_cons.mp (ih (f a b)) with e | m
    · rw [e]
      rcases hf a b with h | h <;> rw [h] <;> simp
    · exact List.mem_cons_of_mem _ (List.mem_cons_of_mem _ m)

theorem fordelStilte (d : Distrikt) (n : Nat) :
    ∀ x ∈ fordel d n, x ∈ d.første :: d.øvrige := by
  induction n with
  | zero => simp [fordel]
  | succ n ih =>
    intro x hx
    simp only [fordel, List.mem_cons] at hx
    rcases hx with rfl | hx
    · exact vinnerStilte d _
    · exact ih x hx

/-! ## § 57 og valgloven § 11-3. Mandater per valgdistrikt -/

/-- Ren Sainte-Laguë: delingstallene 1, 3, 5, 7, … -/
def renDeler (n : Nat) : Nat := 2 * n + 1

/-- Innbyggertall og areal i hele kvadratkilometer for ett valgdistrikt. -/
structure ValgdistriktGrunnlag where
  innbyggere : Nat
  km2 : Nat
  deriving Repr

/-- Arealtallet i tideler for distrikt `k`, null utenfor listen. -/
def distriktPoeng (grunnlag : List ValgdistriktGrunnlag) (k : Nat) : Nat :=
  match grunnlag[k]? with
  | some d => poengTideler d.innbyggere d.km2
  | none => 0

/-- Om distrikt `b` står foran `a` til neste mandat: høyere kvotient, og ved
    lik kvotient høyere arealtall. Ellers beholdes den tidligere (lavere
    indeks). Kvotientene sammenlignes eksakt ved kryssmultiplikasjon. -/
def renForan (poeng : Nat → Nat) (h : List Nat) (a b : Nat) : Bool :=
  let x := poeng a * renDeler (h.count b)
  let y := poeng b * renDeler (h.count a)
  decide (x < y) || (decide (x = y) && decide (poeng a < poeng b))

def renBest (poeng : Nat → Nat) (h : List Nat) (a b : Nat) : Nat :=
  if renForan poeng h a b then b else a

/-- Ren Sainte-Laguë-fordeling av `n` mandater. Historikken har siste mandat først. -/
def renFordel (poeng : Nat → Nat) (første : Nat) (øvrige : List Nat) : Nat → List Nat
  | 0 => []
  | n + 1 =>
    let h := renFordel poeng første øvrige n
    øvrige.foldl (renBest poeng h) første :: h

theorem renRiktigAntall (poeng : Nat → Nat) (a : Nat) (as : List Nat) (n : Nat) :
    (renFordel poeng a as n).length = n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [renFordel, ih]

theorem renStilte (poeng : Nat → Nat) (a : Nat) (as : List Nat) (n : Nat) :
    ∀ x ∈ renFordel poeng a as n, x ∈ a :: as := by
  induction n with
  | zero => simp [renFordel]
  | succ n ih =>
    intro x hx
    simp only [renFordel, List.mem_cons] at hx
    rcases hx with rfl | hx
    · exact foldlVelger _ (fun a b => by unfold renBest; split <;> simp) as a
    · exact ih x hx

/-- Fordeling av mandatene som gjenstår når `faste` har fått fire hver. -/
def distriktsAndel (poeng : Nat → Nat) (faste aktive : List Nat) : List Nat :=
  match aktive with
  | [] => []
  | a :: as => renFordel poeng a as (medlemstall - 4 * faste.length)

def harMinstFire (h : List Nat) (k : Nat) : Bool := decide (4 ≤ h.count k)

/-- Valgloven § 11-3: får et distrikt færre enn fire mandater, settes alle slike
    distrikter til fire, og resten fordeles på nytt blant de øvrige. -/
def distriktLøkke (poeng : Nat → Nat) (faste aktive : List Nat) : List Nat × List Nat :=
  let h := distriktsAndel poeng faste aktive
  if _hlt : (aktive.filter (harMinstFire h)).length < aktive.length then
    distriktLøkke poeng (faste ++ aktive.filter fun k => !harMinstFire h k)
      (aktive.filter (harMinstFire h))
  else (faste, aktive)
termination_by aktive.length
decreasing_by simpa using _hlt

/-- § 57 og valgloven § 11-3. Mandattallet for hvert distrikt i listens rekkefølge. -/
def fordelDistrikter (grunnlag : List ValgdistriktGrunnlag) : List Nat :=
  let poeng := distriktPoeng grunnlag
  let r := distriktLøkke poeng [] (List.range grunnlag.length)
  let h := distriktsAndel poeng r.1 r.2
  (List.range grunnlag.length).map fun k => if k ∈ r.1 then 4 else h.count k

theorem andelSum (poeng : Nat → Nat) (faste aktive : List Nat) (hne : aktive ≠ [])
    (hnd : aktive.Nodup) :
    (aktive.map fun k => (distriktsAndel poeng faste aktive).count k).sum =
      medlemstall - 4 * faste.length := by
  match aktive, hne with
  | a :: as, _ =>
    simp only [distriktsAndel]
    rw [sumCountAlle _ _ hnd (renStilte poeng a as _), renRiktigAntall]

/-- Duehullprinsippet: minst ett aktivt distrikt får fire eller flere. -/
theorem storeFinnes (poeng : Nat → Nat) (faste aktive : List Nat) (hne : aktive ≠ [])
    (hnd : aktive.Nodup) (hl : faste.length + aktive.length = distrikter) :
    aktive.filter (harMinstFire (distriktsAndel poeng faste aktive)) ≠ [] := by
  intro he
  rw [List.filter_eq_nil_iff] at he
  have hs := andelSum poeng faste aktive hne hnd
  have hle := sumLe aktive (fun k => (distriktsAndel poeng faste aktive).count k)
    (fun _ => 3) (by
      intro k hk
      have := he k hk
      simp only [harMinstFire, decide_eq_true_eq] at this
      omega)
  rw [sumKonst, hs] at hle
  unfold distrikter at hl
  unfold medlemstall at hle
  omega

theorem løkkeEgenskaper (poeng : Nat → Nat) : ∀ (n : Nat) (faste aktive : List Nat),
    aktive.length = n → (faste ++ aktive).Perm (List.range distrikter) → aktive ≠ [] →
    ((distriktLøkke poeng faste aktive).1 ++ (distriktLøkke poeng faste aktive).2).Perm
        (List.range distrikter) ∧
      (distriktLøkke poeng faste aktive).2 ≠ [] ∧
      ∀ k ∈ (distriktLøkke poeng faste aktive).2,
        4 ≤ (distriktsAndel poeng (distriktLøkke poeng faste aktive).1
          (distriktLøkke poeng faste aktive).2).count k := by
  intro n
  induction n using Nat.strongRecOn with
  | ind n ih =>
  intro faste aktive hn hp hne
  have hnd : (faste ++ aktive).Nodup := hp.symm.nodup List.nodup_range
  have hnda : aktive.Nodup := (List.nodup_append.mp hnd).2.1
  have hl : faste.length + aktive.length = distrikter := by
    have := hp.length_eq
    simpa using this
  rw [distriktLøkke.eq_1]
  split
  · rename_i hlt
    apply ih _ (hn ▸ hlt) _ _ rfl
    · refine List.Perm.trans ?_ hp
      rw [List.append_assoc]
      exact List.Perm.append_left faste
        (List.Perm.trans List.perm_append_comm (List.filter_append_perm _ _))
    · exact storeFinnes poeng faste aktive hne hnda hl
  · rename_i hge
    refine ⟨hp, hne, ?_⟩
    have := (List.length_filter_eq_length_iff
      (p := harMinstFire (distriktsAndel poeng faste aktive)) (l := aktive)).mp (by
      have := List.length_filter_le (harMinstFire (distriktsAndel poeng faste aktive)) aktive
      omega)
    intro k hk
    simpa [harMinstFire] using this k hk

/-- § 57 og valgloven § 11-3 gir alltid en fordeling som oppfyller kravene:
    19 distrikter, 169 mandater og minst fire i hvert. Poengtallene spiller
    ingen rolle for dette. -/
theorem fordelDistrikter_krav (grunnlag : List ValgdistriktGrunnlag)
    (h : grunnlag.length = distrikter) : distriktskrav (fordelDistrikter grunnlag) := by
  have hl := løkkeEgenskaper (distriktPoeng grunnlag) _ [] (List.range distrikter) rfl
    (by simp) (by simp [distrikter])
  simp only [fordelDistrikter, h]
  generalize distriktLøkke (distriktPoeng grunnlag) [] (List.range distrikter) = r at hl
  obtain ⟨hp, hne, h4⟩ := hl
  have hnd : (r.1 ++ r.2).Nodup := hp.symm.nodup List.nodup_range
  obtain ⟨_, hnd2, hdis⟩ := List.nodup_append.mp hnd
  have hlen : r.1.length + r.2.length = distrikter := by
    have := hp.length_eq
    simpa using this
  refine ⟨by simp, ?_, ?_⟩
  · rw [← (hp.map _).sum_nat, List.map_append, List.sum_append_nat,
      sumKongruens r.1 _ (fun _ => 4) (fun k hk => by simp [hk]), sumKonst,
      sumKongruens r.2 _ (fun k => (distriktsAndel (distriktPoeng grunnlag) r.1 r.2).count k)
        (fun k hk => by
          have : k ∉ r.1 := fun m => hdis k m k hk rfl
          simp [this]),
      andelSum _ _ _ hne hnd2]
    unfold distrikter at hlen
    unfold medlemstall
    omega
  · intro n hn
    simp only [List.mem_map, List.mem_range] at hn
    obtain ⟨k, hk, rfl⟩ := hn
    have hk' : k ∈ r.1 ++ r.2 := hp.mem_iff.mpr (List.mem_range.mpr hk)
    by_cases h1 : k ∈ r.1
    · simp [h1]
    · simp only [h1, ite_false]
      exact h4 k (by simpa [h1] using hk')

/-- Mandatfordelingen fra 2025 (Hedmark, Oppland, Aust-Agder, Vest-Agder,
    Hordaland, Sogn og Fjordane, Sør- og Nord-Trøndelag og Troms som egne distrikter). -/
def distriktSeter2025 : List Nat := [9, 20, 20, 7, 6, 8, 7, 6, 4, 6, 14, 16, 4, 8, 10, 5, 9, 6, 4]

theorem distriktSeter2025_krav : distriktskrav distriktSeter2025 := by
  unfold distriktskrav distriktSeter2025 distrikter medlemstall
  decide

instance (s : List Nat) : Decidable (distriktskrav s) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))

/-! ## Partier og landsvalg -/

/-- Ett parti. `stemmer` har stemmetallet i distriktene `0, …, 18`; manglende
    plasser teller som null. -/
structure Parti where
  navn : String
  registrert : Bool
  alleDistrikter : Bool
  stemmer : List Nat
  deriving Repr

/-- Et landsvalg. `lodd` er rekkefølgen partiene står i ved helt like tall
    (et antatt loddutfall), normalt `[0, 1, …, P - 1]`. -/
structure Landsvalg where
  distriktSeter : List Nat
  partier : List Parti
  lodd : List Nat
  deriving Repr

/-- Landsvalg med standard loddrekkefølge `[0, 1, …, P - 1]`. -/
def standardLandsvalg (distriktSeter : List Nat) (partier : List Parti) : Landsvalg :=
  ⟨distriktSeter, partier, List.range partier.length⟩

/-- Stemmetallet til parti `p` i distrikt `k`. -/
def stemmerI (v : Landsvalg) (p k : Nat) : Nat :=
  match v.partier[p]? with
  | some q => q.stemmer.getD k 0
  | none => 0

/-- Direktemandater i distrikt `k`: alle mandatene unntatt utjevningsmandatet. -/
def distriktDirekte (v : Landsvalg) (k : Nat) : Nat := v.distriktSeter.getD k 0 - 1

def distriktStemmer (v : Landsvalg) (k : Nat) : Nat :=
  ((List.range v.partier.length).map fun p => stemmerI v p k).sum

def landsStemmer (v : Landsvalg) (p : Nat) : Nat :=
  ((List.range distrikter).map (stemmerI v p)).sum

def totaltStemmer (v : Landsvalg) : Nat :=
  ((List.range v.partier.length).map (landsStemmer v)).sum

def partiRegistrert (v : Landsvalg) (p : Nat) : Bool :=
  match v.partier[p]? with
  | some q => q.registrert
  | none => false

def partiIAlleDistrikter (v : Landsvalg) (p : Nat) : Bool :=
  match v.partier[p]? with
  | some q => q.alleDistrikter
  | none => false

/-- § 59 tredje ledd for parti `p`. -/
def partiKvalifisert (v : Landsvalg) (p : Nat) : Bool :=
  kvalifisert (partiRegistrert v p) (partiIAlleDistrikter v p) (landsStemmer v p)
    (totaltStemmer v)

/-- Et gyldig landsvalg: distriktsfordelingen oppfyller § 57, minst ett parti
    stiller liste, og `lodd` ordner nøyaktig partiene `0, …, P - 1`. -/
def GyldigLandsvalg (v : Landsvalg) : Prop :=
  distriktskrav v.distriktSeter ∧ v.lodd.Perm (List.range v.partier.length) ∧ v.partier ≠ []

instance (v : Landsvalg) : Decidable (GyldigLandsvalg v) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))

theorem loddNodup {v : Landsvalg} (h : GyldigLandsvalg v) : v.lodd.Nodup :=
  h.2.1.symm.nodup List.nodup_range

theorem loddMem {v : Landsvalg} (h : GyldigLandsvalg v) {p : Nat} :
    p ∈ v.lodd ↔ p < v.partier.length := by
  rw [h.2.1.mem_iff, List.mem_range]

/-- Tabelloppslag som bare regner ut reserven når indeksen mangler. -/
def slåOpp {α : Type} (t : List α) (f : Nat → α) (p : Nat) : α :=
  match t[p]? with
  | some x => x
  | none => f p

def slåOpp2 {α : Type} (t : List (List α)) (f : Nat → Nat → α) (p k : Nat) : α :=
  match t[p]? with
  | some r =>
    match r[k]? with
    | some x => x
    | none => f p k
  | none => f p k

theorem slåOpp_tabell {α : Type} (n : Nat) (f : Nat → α) (p : Nat) :
    slåOpp ((List.range n).map f) f p = f p := by
  unfold slåOpp
  by_cases h : p < n <;> simp [h]

theorem slåOpp2_tabell {α : Type} (n m : Nat) (f : Nat → Nat → α) (p k : Nat) :
    slåOpp2 ((List.range n).map fun p => (List.range m).map (f p)) f p k = f p k := by
  unfold slåOpp2
  by_cases h : p < n <;> by_cases h' : k < m <;> simp [h, h']

/-! ## § 59 andre ledd. Direktemandater -/

/-- Direktemandatene i distrikt `k` etter modifisert Sainte-Laguë
    (`Grunnloven.Valg.fordel`). Likt kvotient avgjøres av stemmetallet i
    distriktet og deretter av `lodd`. Historikken har siste mandat først. -/
def direkteIDistrikt (v : Landsvalg) (k : Nat) : List Nat :=
  match v.lodd with
  | [] => []
  | a :: as => fordel ⟨fun p => stemmerI v p k, a, as⟩ (distriktDirekte v k)

def direkteFordeling (v : Landsvalg) : List (List Nat) :=
  (List.range distrikter).map (direkteIDistrikt v)

def direkteForParti (v : Landsvalg) (p : Nat) : Nat :=
  ((direkteFordeling v).map fun h => h.count p).sum

/-- Direktemandater per parti, regnet ut én gang. -/
def direkteTabell (v : Landsvalg) : List Nat :=
  let fd := direkteFordeling v
  (List.range v.partier.length).map fun p => (fd.map fun h => h.count p).sum

theorem direkteTabell_eq (v : Landsvalg) :
    direkteTabell v = (List.range v.partier.length).map (direkteForParti v) := rfl

theorem direkteStilte (v : Landsvalg) (k : Nat) : ∀ x ∈ direkteIDistrikt v k, x ∈ v.lodd := by
  intro x hx
  unfold direkteIDistrikt at hx
  split at hx
  · simp at hx
  · rename_i a as hl
    rw [hl]
    exact fordelStilte _ _ x hx

theorem direkteAntall {v : Landsvalg} (h : GyldigLandsvalg v) (k : Nat) :
    (direkteIDistrikt v k).length = distriktDirekte v k := by
  unfold direkteIDistrikt
  split
  · rename_i hl
    have := h.2.1.length_eq
    rw [hl, List.length_range] at this
    exact absurd (List.length_eq_zero_iff.mp this.symm) h.2.2
  · exact riktigAntall _ _

theorem sumRangeGetD (xs : List Nat) (g : Nat → Nat) :
    ((List.range xs.length).map fun k => g (xs.getD k 0)).sum = (xs.map g).sum := by
  congr 1
  apply List.ext_getElem
  · simp
  · intro i h1 h2
    simp [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem (by simpa using h1 : i < xs.length)]

/-- § 59 andre ledd: de 19 distriktene fordeler til sammen 150 direktemandater. -/
theorem direkteSeter150 (v : Landsvalg) (h : GyldigLandsvalg v) :
    ((direkteFordeling v).map List.length).sum = 150 := by
  unfold direkteFordeling
  rw [List.map_map, sumKongruens _ _ (fun k => v.distriktSeter.getD k 0 - 1)
    (fun k _ => by simp [direkteAntall h, distriktDirekte]), ← h.1.1]
  exact (sumRangeGetD v.distriktSeter (fun n => n - 1)).trans (direkteTotalt _ h.1)

theorem direkteTotalt150 (v : Landsvalg) (h : GyldigLandsvalg v) :
    ((List.range v.partier.length).map (direkteForParti v)).sum = 150 := by
  unfold direkteForParti
  rw [sumBytt (List.range v.partier.length) (direkteFordeling v) (fun p h => h.count p)]
  rw [sumKongruens _ _ List.length (by
    intro d hd
    simp only [direkteFordeling, List.mem_map, List.mem_range] at hd
    obtain ⟨k, _, rfl⟩ := hd
    exact sumCountAlle _ _ List.nodup_range
      (fun x hx => List.mem_range.mpr ((loddMem h).mp (direkteStilte v k x hx))))]
  exact direkteSeter150 v h

/-! ## § 59 tredje og fjerde ledd og valgloven § 11-7. Utjevningskvoter -/

/-- Landstallet: `S` mandater fordeles mellom de aktive partiene etter
    modifisert Sainte-Laguë på landsstemmene, der `S` er de aktive partienes
    direktemandater pluss de 19 utjevningsmandatene. Likt kvotient avgjøres av
    landsstemmene og deretter av rekkefølgen i `aktive`. -/
def landstallFordeling (stemmer direkte : Nat → Nat) (aktive : List Nat) : List Nat :=
  match aktive with
  | [] => []
  | a :: as => fordel ⟨stemmer, a, as⟩ (((a :: as).map direkte).sum + distrikter)

/-- Partiene som ikke har fått flere direktemandater enn landstallet. -/
def beholdte (stemmer direkte : Nat → Nat) (aktive : List Nat) : List Nat :=
  let h := landstallFordeling stemmer direkte aktive
  aktive.filter fun p => decide (direkte p ≤ h.count p)

/-- Valgloven § 11-7 femte ledd: så lenge noen er overrepresentert, holdes de
    utenfor og beregningen gjentas. Listen krymper hver gang. -/
def sluttAktiveMed (stemmer direkte : Nat → Nat) (aktive : List Nat) : List Nat :=
  if _krymper : (beholdte stemmer direkte aktive).length < aktive.length then
    sluttAktiveMed stemmer direkte (beholdte stemmer direkte aktive)
  else aktive
termination_by aktive.length
decreasing_by simpa using _krymper

/-- De aktive partiene i hver runde av beregningen, første runde først. -/
def runderMed (stemmer direkte : Nat → Nat) (aktive : List Nat) : List (List Nat) :=
  if _krymper : (beholdte stemmer direkte aktive).length < aktive.length then
    aktive :: runderMed stemmer direkte (beholdte stemmer direkte aktive)
  else [aktive]
termination_by aktive.length
decreasing_by simpa using _krymper

theorem landstallSum (stemmer direkte : Nat → Nat) (aktive : List Nat) (hne : aktive ≠ [])
    (hnd : aktive.Nodup) :
    (aktive.map fun p => (landstallFordeling stemmer direkte aktive).count p).sum =
      (aktive.map direkte).sum + distrikter := by
  match aktive, hne with
  | a :: as, _ =>
    simp only [landstallFordeling]
    rw [sumCountAlle _ _ hnd (fordelStilte _ _), riktigAntall]

/-- Duehullprinsippet: landstallene overstiger direktemandatene med 19 til
    sammen, så minst ett aktivt parti har underskudd. -/
theorem finnesUnderskudd (stemmer direkte : Nat → Nat) (aktive : List Nat)
    (hne : aktive ≠ []) (hnd : aktive.Nodup) :
    ∃ p ∈ aktive, direkte p < (landstallFordeling stemmer direkte aktive).count p :=
  finnesStørre aktive _ direkte (by
    rw [landstallSum stemmer direkte aktive hne hnd]
    unfold distrikter
    omega)

/-- Gjentakelsen i § 11-7 femte ledd tømmer aldri listen over aktive partier. -/
theorem aktiveAldriTom (stemmer direkte : Nat → Nat) (aktive : List Nat)
    (hne : aktive ≠ []) (hnd : aktive.Nodup) : beholdte stemmer direkte aktive ≠ [] := by
  obtain ⟨p, hp, hlt⟩ := finnesUnderskudd stemmer direkte aktive hne hnd
  intro he
  have : p ∈ beholdte stemmer direkte aktive := by
    simp only [beholdte, List.mem_filter, decide_eq_true_eq]
    exact ⟨hp, by omega⟩
  simp [he] at this

theorem sluttEgenskaper (stemmer direkte : Nat → Nat) : ∀ (n : Nat) (aktive : List Nat),
    aktive.length = n →
    (sluttAktiveMed stemmer direkte aktive).Sublist aktive ∧
    (aktive ≠ [] → aktive.Nodup → sluttAktiveMed stemmer direkte aktive ≠ []) ∧
    ∀ p ∈ sluttAktiveMed stemmer direkte aktive,
      direkte p ≤ (landstallFordeling stemmer direkte
        (sluttAktiveMed stemmer direkte aktive)).count p := by
  intro n
  induction n using Nat.strongRecOn with
  | ind n ih =>
  intro aktive hn
  rw [sluttAktiveMed.eq_1]
  split
  · rename_i hlt
    obtain ⟨h1, h2, h3⟩ := ih _ (hn ▸ hlt) _ rfl
    refine ⟨h1.trans List.filter_sublist, fun hne hnd => h2 (aktiveAldriTom _ _ _ hne hnd)
      (List.filter_sublist.nodup hnd), h3⟩
  · rename_i hge
    refine ⟨List.Sublist.refl _, fun hne _ => hne, ?_⟩
    have := (List.length_filter_eq_length_iff
      (p := fun p => decide (direkte p ≤ (landstallFordeling stemmer direkte aktive).count p))
      (l := aktive)).mp (by
        have := List.length_filter_le
          (fun p => decide (direkte p ≤ (landstallFordeling stemmer direkte aktive).count p)) aktive
        simp only [beholdte] at hge
        omega)
    intro p hp
    simpa using this p hp

/-- Partiene som oppfyller § 59 tredje ledd, i loddrekkefølge. -/
def startAktive (v : Landsvalg) : List Nat := v.lodd.filter (partiKvalifisert v)

/-- De partiene som står igjen når ingen lenger er overrepresentert. -/
def sluttAktive (v : Landsvalg) : List Nat :=
  sluttAktiveMed (landsStemmer v) (direkteForParti v) (startAktive v)

/-- Landstallet i siste runde av § 11-7. -/
def landstall (v : Landsvalg) (p : Nat) : Nat :=
  (landstallFordeling (landsStemmer v) (direkteForParti v) (sluttAktive v)).count p

/-- Utjevningskvoten: underskuddet for partier som står igjen, ellers null. -/
def utjevningskvote (v : Landsvalg) (p : Nat) : Nat :=
  if p ∈ sluttAktive v then landstall v p - direkteForParti v p else 0

/-- Partiets samlede mandattall etter § 59 fjerde ledd: landstallet for
    partier som får utjevning, ellers direktemandatene. -/
def endeligLandstall (v : Landsvalg) (p : Nat) : Nat :=
  if p ∈ sluttAktive v then landstall v p else direkteForParti v p

/-- Utjevningskvotene for partiene `0, …, P - 1`, regnet ut med tabeller. -/
def kvoteliste (v : Landsvalg) : List Nat :=
  let dt := direkteTabell v
  let d := fun p => slåOpp dt (direkteForParti v) p
  let st := (List.range v.partier.length).map (landsStemmer v)
  let s := fun p => slåOpp st (landsStemmer v) p
  let F := sluttAktiveMed s d (startAktive v)
  let L := landstallFordeling s d F
  (List.range v.partier.length).map fun p => if p ∈ F then L.count p - d p else 0

theorem kvoteliste_eq (v : Landsvalg) :
    kvoteliste v = (List.range v.partier.length).map (utjevningskvote v) := by
  simp only [kvoteliste, direkteTabell_eq, slåOpp_tabell]
  rfl

/-- § 11-7: utjevningskvotene, eller `none` når ingen kvalifiserer (Funn 145). -/
def beregnUtjevningskvoter (v : Landsvalg) : Option (List Nat) :=
  if startAktive v = [] then none else some (kvoteliste v)

/-- De aktive partiene i hver runde av § 11-7, til sammenligning med andre
    implementasjoner. Lengden er antall runder. -/
def utjevningsRunder (v : Landsvalg) : List (List Nat) :=
  let dt := direkteTabell v
  let d := fun p => slåOpp dt (direkteForParti v) p
  let st := (List.range v.partier.length).map (landsStemmer v)
  let s := fun p => slåOpp st (landsStemmer v) p
  runderMed s d (startAktive v)

theorem startNodup {v : Landsvalg} (h : GyldigLandsvalg v) : (startAktive v).Nodup :=
  List.filter_sublist.nodup (loddNodup h)

theorem startIkkeTom {v : Landsvalg} (h : GyldigLandsvalg v) :
    startAktive v ≠ [] ↔ ∃ i, i < v.partier.length ∧ partiKvalifisert v i = true := by
  constructor
  · intro hne
    obtain ⟨p, hp⟩ := List.exists_mem_of_ne_nil _ hne
    obtain ⟨hl, hq⟩ := List.mem_filter.mp hp
    exact ⟨p, (loddMem h).mp hl, hq⟩
  · rintro ⟨i, hi, hq⟩ he
    have : i ∈ startAktive v := List.mem_filter.mpr ⟨(loddMem h).mpr hi, hq⟩
    simp [he] at this

theorem sluttDel (v : Landsvalg) : (sluttAktive v).Sublist (startAktive v) :=
  (sluttEgenskaper _ _ _ _ rfl).1

theorem sluttIkkeTom {v : Landsvalg} (h : GyldigLandsvalg v) (hne : startAktive v ≠ []) :
    sluttAktive v ≠ [] :=
  (sluttEgenskaper _ _ _ _ rfl).2.1 hne (startNodup h)

theorem sluttDekket (v : Landsvalg) : ∀ p ∈ sluttAktive v, direkteForParti v p ≤ landstall v p :=
  (sluttEgenskaper _ _ _ _ rfl).2.2

theorem iSluttKvalifisert (v : Landsvalg) {p : Nat} (hp : p ∈ sluttAktive v) :
    partiKvalifisert v p = true ∧ p ∈ v.lodd := by
  have := List.mem_filter.mp ((sluttDel v).subset hp)
  exact ⟨this.2, this.1⟩

theorem kvoteNullUtenfor (v : Landsvalg) (p : Nat) (hp : p ∉ sluttAktive v) :
    utjevningskvote v p = 0 := by
  simp [utjevningskvote, hp]

theorem kvoteSumSlutt {v : Landsvalg} (h : GyldigLandsvalg v) (hne : startAktive v ≠ []) :
    ((sluttAktive v).map (utjevningskvote v)).sum = 19 := by
  have hF := sluttIkkeTom h hne
  have hnd : (sluttAktive v).Nodup := (sluttDel v).nodup (startNodup h)
  rw [sumKongruens _ _ (fun p => landstall v p - direkteForParti v p)
    (fun p hp => by simp [utjevningskvote, hp])]
  let L := landstallFordeling (landsStemmer v) (direkteForParti v) (sluttAktive v)
  have h1 : ((sluttAktive v).map fun p => L.count p - direkteForParti v p).sum +
      ((sluttAktive v).map (direkteForParti v)).sum = ((sluttAktive v).map fun p => L.count p).sum :=
    sumMinus (sluttAktive v) (fun p => L.count p) (direkteForParti v) (sluttDekket v)
  have h2 : ((sluttAktive v).map fun p => L.count p).sum =
      ((sluttAktive v).map (direkteForParti v)).sum + distrikter :=
    landstallSum (landsStemmer v) (direkteForParti v) (sluttAktive v) hF hnd
  unfold distrikter at h2
  change ((sluttAktive v).map fun p => L.count p - direkteForParti v p).sum = 19
  omega

/-- § 59: kvotene summerer seg til de 19 utjevningsmandatene når minst ett
    parti kvalifiserer. -/
theorem utjevningskvoterSum19 (v : Landsvalg) (h : GyldigLandsvalg v)
    (hk : ∃ i, i < v.partier.length ∧ partiKvalifisert v i = true) :
    ((List.range v.partier.length).map (utjevningskvote v)).sum = 19 := by
  have hne := (startIkkeTom h).mpr hk
  rw [← (h.2.1.map _).sum_nat,
    sumDelliste (sluttAktive v) v.lodd ((sluttDel v).trans List.filter_sublist) (loddNodup h) _
      (fun p _ hp => kvoteNullUtenfor v p hp)]
  exact kvoteSumSlutt h hne

/-- § 59 tredje ledd: partier som ikke kvalifiserer, får ingen utjevningsmandater. -/
theorem bareKvalifiserteFårKvote (v : Landsvalg) (p : Nat) (h : partiKvalifisert v p = false) :
    utjevningskvote v p = 0 := by
  apply kvoteNullUtenfor
  intro hp
  have := (iSluttKvalifisert v hp).1
  simp_all

/-- § 59 fjerde ledd og § 11-7 femte ledd: bare partier med underskudd får
    utjevning, og ingen av partiene som står igjen er overrepresentert. -/
theorem ingenOverrepresentertFårKvote (v : Landsvalg) :
    (∀ p, 0 < utjevningskvote v p → direkteForParti v p < landstall v p) ∧
    ∀ p ∈ sluttAktive v, direkteForParti v p ≤ landstall v p := by
  refine ⟨fun p hp => ?_, sluttDekket v⟩
  unfold utjevningskvote at hp
  split at hp <;> omega

theorem endeligSplitt (v : Landsvalg) (p : Nat) :
    endeligLandstall v p = direkteForParti v p + utjevningskvote v p := by
  unfold endeligLandstall utjevningskvote
  split
  · rename_i hp
    have := sluttDekket v p hp
    omega
  · omega

/-- Partiet slik `Grunnloven.Valg` ser det, med beregnet landstall. -/
def landsparti (v : Landsvalg) (p : Nat) : Landsparti :=
  ⟨partiRegistrert v p, partiIAlleDistrikter v p, landsStemmer v p, direkteForParti v p,
    endeligLandstall v p⟩

def landspartier (v : Landsvalg) : List Landsparti := v.lodd.map (landsparti v)

/-- Forutsetningen `beregningStemmer` i `Grunnloven.Valg` følger av den
    faktiske beregningen etter § 11-7. -/
theorem beregningStemmerKonstruktiv (v : Landsvalg) (h : GyldigLandsvalg v) :
    beregningStemmer (landspartier v) (totaltStemmer v) := by
  dsimp only [beregningStemmer, landspartier]
  have hf : ((fun x : Landsparti => x.kvalifiserer (totaltStemmer v)) ∘ landsparti v) =
      partiKvalifisert v := rfl
  rw [List.filter_map, hf]
  change (startAktive v).map (landsparti v) ≠ [] → _
  intro hne
  have hne' : startAktive v ≠ [] := by simpa using hne
  simp only [List.map_map]
  change ((startAktive v).map (endeligLandstall v)).sum =
    ((startAktive v).map (direkteForParti v)).sum + distrikter
  rw [sumKongruens _ _ (fun p => direkteForParti v p + utjevningskvote v p)
      (fun p _ => endeligSplitt v p), sumPluss,
    sumDelliste (sluttAktive v) (startAktive v) (sluttDel v) (startNodup h) _
      (fun p _ hp => kvoteNullUtenfor v p hp),
    kvoteSumSlutt h hne']
  rfl

/-! ## § 59 femte ledd og valgloven § 11-8. Utjevningsmandatene i distriktene -/

/-- Valgloven § 11-8 andre ledd bokstav b: partiets restkvotient i distriktet
    (delingstall `2 · direkte + 1`, første delingstall 1) delt på gjennomsnittlig
    antall stemmer per direktemandat i distriktet. Eksakt brøk; null når
    distriktet ikke har stemmer. -/
def vektetRestkvotient (v : Landsvalg) (p k : Nat) : Rat :=
  if distriktStemmer v k = 0 then 0
  else ((stemmerI v p k * distriktDirekte v k : Nat) : Rat) /
    (((2 * (direkteIDistrikt v k).count p + 1) * distriktStemmer v k : Nat) : Rat)

/-- Sorteringsnøkkelen for `(parti, distrikt)`: restkvotient, landsstemmer og
    distriktsstemmer. Ved helt like nøkler går lavere plass i `lodd` og deretter
    lavere distriktsnummer foran. -/
def utjevningsnøkkel (v : Landsvalg) (p k : Nat) : Rat × Nat × Nat :=
  (vektetRestkvotient v p k, landsStemmer v p, stemmerI v p k)

/-- Om kandidat `b` står strengt foran `a` etter nøkkelen. -/
def foretrekk (nøkkel : Nat → Nat → Rat × Nat × Nat) (a b : Nat × Nat) : Bool :=
  let x := nøkkel a.1 a.2
  let y := nøkkel b.1 b.2
  decide (x.1 < y.1) || (decide (x.1 = y.1) &&
    (decide (x.2.1 < y.2.1) || (decide (x.2.1 = y.2.1) && decide (x.2.2 < y.2.2))))

/-- Beste kandidat. Kandidatene står i `lodd`-rekkefølge og deretter etter
    distrikt, så ved helt like nøkler vinner den første. -/
def velgBest (nøkkel : Nat → Nat → Rat × Nat × Nat) (c : Nat × Nat) (cs : List (Nat × Nat)) :
    Nat × Nat :=
  cs.foldl (fun a b => if foretrekk nøkkel a b then b else a) c

/-- Par `(parti, distrikt)` der partiet har kvote igjen og distriktet ikke har
    fått sitt utjevningsmandat. -/
def kandidater (lodd : List Nat) (kvote : Nat → Nat) (tildelt : List (Option Nat)) :
    List (Nat × Nat) :=
  lodd.flatMap fun p =>
    if tildelt.count (some p) < kvote p then
      ((List.range distrikter).filter fun k => decide (tildelt[k]? = some none)).map fun k => (p, k)
    else []

def utjevningssteg (lodd : List Nat) (nøkkel : Nat → Nat → Rat × Nat × Nat)
    (kvote : Nat → Nat) (tildelt : List (Option Nat)) : List (Option Nat) :=
  match kandidater lodd kvote tildelt with
  | [] => tildelt
  | c :: cs =>
    let b := velgBest nøkkel c cs
    tildelt.set b.2 (some b.1)

def utjevningEtter (lodd : List Nat) (nøkkel : Nat → Nat → Rat × Nat × Nat)
    (kvote : Nat → Nat) : Nat → List (Option Nat)
  | 0 => List.replicate distrikter none
  | n + 1 => utjevningssteg lodd nøkkel kvote (utjevningEtter lodd nøkkel kvote n)

/-- Valgloven § 11-8: 19 runder, ett utjevningsmandat per distrikt. -/
def fordelUtjevningMed (lodd : List Nat) (nøkkel : Nat → Nat → Rat × Nat × Nat)
    (kvote : Nat → Nat) : List (Option Nat) :=
  utjevningEtter lodd nøkkel kvote distrikter

/-- § 59 femte ledd: hvilket parti som får utjevningsmandatet i hvert distrikt
    (`none` bare når ingen kan få det). Nøkler og kvoter regnes ut én gang. -/
def fordelUtjevning (v : Landsvalg) : List (Option Nat) :=
  let nøkler := (List.range v.partier.length).map fun p =>
    (List.range distrikter).map (utjevningsnøkkel v p)
  let kvoter := kvoteliste v
  fordelUtjevningMed v.lodd (fun p k => slåOpp2 nøkler (utjevningsnøkkel v) p k)
    (fun p => slåOpp kvoter (utjevningskvote v) p)

theorem fordelUtjevning_eq (v : Landsvalg) :
    fordelUtjevning v = fordelUtjevningMed v.lodd (utjevningsnøkkel v) (utjevningskvote v) := by
  simp only [fordelUtjevning, kvoteliste_eq, slåOpp_tabell, slåOpp2_tabell]

theorem kandidatEgenskap (lodd : List Nat) (kvote : Nat → Nat) (t : List (Option Nat))
    {c : Nat × Nat} (hc : c ∈ kandidater lodd kvote t) :
    c.1 ∈ lodd ∧ t.count (some c.1) < kvote c.1 ∧ t[c.2]? = some none := by
  simp only [kandidater, List.mem_flatMap] at hc
  obtain ⟨p, hp, hc⟩ := hc
  split at hc
  · rename_i hlt
    simp only [List.mem_map, List.mem_filter, List.mem_range, decide_eq_true_eq] at hc
    obtain ⟨k, ⟨_, hk⟩, rfl⟩ := hc
    exact ⟨hp, hlt, hk⟩
  · simp at hc

theorem kandidatFinnes (lodd : List Nat) (kvote : Nat → Nat) (t : List (Option Nat))
    (p k : Nat) (hp : p ∈ lodd) (hlt : t.count (some p) < kvote p) (hk : k < distrikter)
    (hn : t[k]? = some none) : (p, k) ∈ kandidater lodd kvote t := by
  simp only [kandidater, List.mem_flatMap]
  refine ⟨p, hp, ?_⟩
  simp only [hlt, ite_true, List.mem_map, List.mem_filter, List.mem_range, decide_eq_true_eq]
  exact ⟨k, ⟨hk, hn⟩, rfl⟩

/-- Tilstanden etter `n` runder: `n` distrikter har fått mandat, ingen parti
    har fått mer enn kvoten, og bare partier i `lodd` står i listen. -/
def UtjevningInv (lodd : List Nat) (kvote : Nat → Nat) (n : Nat) (t : List (Option Nat)) :
    Prop :=
  t.length = distrikter ∧ t.count none + n = distrikter ∧ (∀ p, t.count (some p) ≤ kvote p) ∧
    ∀ x ∈ t, x = none ∨ ∃ p ∈ lodd, x = some p

theorem tellingSum (lodd : List Nat) (hnd : lodd.Nodup) (t : List (Option Nat)) :
    t.count none + (lodd.map fun p => t.count (some p)).sum ≤ t.length ∧
    ((∀ x ∈ t, x = none ∨ ∃ p ∈ lodd, x = some p) →
      t.count none + (lodd.map fun p => t.count (some p)).sum = t.length) := by
  have hL : (none :: lodd.map some).Nodup := by
    rw [List.nodup_cons]
    refine ⟨by simp, ?_⟩
    exact List.Pairwise.map some (fun a b h e => h (Option.some.inj e)) hnd
  have hs : ((none :: lodd.map some).map fun x => t.count x).sum =
      t.count none + (lodd.map fun p => t.count (some p)).sum := by
    simp [List.map_map, Function.comp_def]
  refine ⟨hs ▸ sumCountLe _ t hL, fun hm => hs ▸ sumCountAlle _ t hL ?_⟩
  intro x hx
  rcases hm x hx with rfl | ⟨p, hp, rfl⟩
  · simp
  · simp [hp]

theorem stegBevarer (lodd : List Nat) (nøkkel : Nat → Nat → Rat × Nat × Nat)
    (kvote : Nat → Nat) (hnd : lodd.Nodup) (hsum : (lodd.map kvote).sum = distrikter)
    (n : Nat) (t : List (Option Nat)) (hI : UtjevningInv lodd kvote n t)
    (hn : n < distrikter) :
    UtjevningInv lodd kvote (n + 1) (utjevningssteg lodd nøkkel kvote t) := by
  obtain ⟨hlen, hnone, hle, hmem⟩ := hI
  have hs := (tellingSum lodd hnd t).1
  obtain ⟨p, hp, hplt⟩ := finnesStørre lodd kvote (fun p => t.count (some p)) (by omega)
  have hnm : none ∈ t := List.count_pos_iff.mp (by omega)
  obtain ⟨k, hk⟩ := List.mem_iff_getElem?.mp hnm
  have hklt : k < distrikter := by
    rw [← hlen]
    exact (List.getElem?_eq_some_iff.mp hk).1
  have hmk := kandidatFinnes lodd kvote t p k hp hplt hklt hk
  unfold utjevningssteg
  split
  · rename_i he
    rw [he] at hmk
    simp at hmk
  · rename_i c cs he
    have hb : velgBest nøkkel c cs ∈ kandidater lodd kvote t := by
      rw [he]
      exact foldlVelger _ (fun a b => by split <;> simp) cs c
    obtain ⟨hb1, hb2, hb3⟩ := kandidatEgenskap _ _ _ hb
    generalize velgBest nøkkel c cs = b at hb1 hb2 hb3 ⊢
    obtain ⟨hblt, hget⟩ := List.getElem?_eq_some_iff.mp hb3
    refine ⟨by simp [hlen], ?_, ?_, ?_⟩
    · rw [List.count_set hblt]
      simp [hget]
      omega
    · intro q
      rw [List.count_set hblt]
      by_cases hq : b.1 = q
      · subst hq
        simp [hget]
        omega
      · simp [hget, hq]
        exact hle q
    · intro x hx
      rcases List.mem_or_eq_of_mem_set hx with hx | rfl
      · exact hmem x hx
      · exact Or.inr ⟨b.1, hb1, rfl⟩

theorem utjevningInv (lodd : List Nat) (nøkkel : Nat → Nat → Rat × Nat × Nat)
    (kvote : Nat → Nat) (hnd : lodd.Nodup) (hsum : (lodd.map kvote).sum = distrikter) :
    ∀ n, n ≤ distrikter → UtjevningInv lodd kvote n (utjevningEtter lodd nøkkel kvote n)
  | 0, _ => by
    show UtjevningInv lodd kvote 0 (List.replicate distrikter none)
    refine ⟨by simp, by simp, fun p => by rw [List.count_replicate]; simp, fun x hx => ?_⟩
    exact Or.inl (List.eq_of_mem_replicate hx)
  | n + 1, hn =>
    stegBevarer lodd nøkkel kvote hnd hsum n _ (utjevningInv lodd nøkkel kvote hnd hsum n (by omega))
      (by omega)

/-- Etter 19 runder har hvert distrikt fått sitt utjevningsmandat, og hvert
    parti har fått nøyaktig kvoten sin. -/
theorem fordelUtjevningMed_egenskaper (lodd : List Nat) (nøkkel : Nat → Nat → Rat × Nat × Nat)
    (kvote : Nat → Nat) (hnd : lodd.Nodup) (hsum : (lodd.map kvote).sum = distrikter)
    (h0 : ∀ p, p ∉ lodd → kvote p = 0) :
    (fordelUtjevningMed lodd nøkkel kvote).length = distrikter ∧
    (∀ x ∈ fordelUtjevningMed lodd nøkkel kvote, x.isSome = true) ∧
    ∀ p, (fordelUtjevningMed lodd nøkkel kvote).count (some p) = kvote p := by
  obtain ⟨hlen, hnone, hle, hmem⟩ :=
    utjevningInv lodd nøkkel kvote hnd hsum distrikter (Nat.le_refl _)
  unfold fordelUtjevningMed
  generalize utjevningEtter lodd nøkkel kvote distrikter = t at hlen hnone hle hmem
  have h0n : t.count none = 0 := by omega
  have heq := (tellingSum lodd hnd t).2 hmem
  refine ⟨hlen, ?_, ?_⟩
  · intro x hx
    rcases hmem x hx with rfl | ⟨p, _, rfl⟩
    · exact absurd hx (List.count_eq_zero.mp h0n)
    · rfl
  · have hpv := likPunktvis lodd (fun p => t.count (some p)) kvote (fun p _ => hle p) (by omega)
    intro p
    by_cases hp : p ∈ lodd
    · exact hpv p hp
    · have := hle p
      rw [h0 p hp] at this ⊢
      omega

/-- § 59 første og femte ledd: når minst ett parti kvalifiserer, får hvert av
    de 19 distriktene ett utjevningsmandat, og hvert parti får nøyaktig sin
    utjevningskvote. -/
theorem utjevningPerDistrikt (v : Landsvalg) (h : GyldigLandsvalg v)
    (hk : ∃ i, i < v.partier.length ∧ partiKvalifisert v i = true) :
    (fordelUtjevning v).length = distrikter ∧
    (∀ x ∈ fordelUtjevning v, x.isSome = true) ∧
    ∀ p, (fordelUtjevning v).count (some p) = utjevningskvote v p := by
  rw [fordelUtjevning_eq]
  refine fordelUtjevningMed_egenskaper _ _ _ (loddNodup h) ?_ ?_
  · rw [(h.2.1.map _).sum_nat, utjevningskvoterSum19 v h hk]
    rfl
  · intro p hp
    exact kvoteNullUtenfor v p (fun hs => hp (iSluttKvalifisert v hs).2)

/-- § 57: 150 direktemandater og 19 utjevningsmandater gir 169 representanter. -/
theorem totalt169Mandater (v : Landsvalg) (h : GyldigLandsvalg v)
    (hk : ∃ i, i < v.partier.length ∧ partiKvalifisert v i = true) :
    ((List.range v.partier.length).map fun p =>
      direkteForParti v p + (fordelUtjevning v).count (some p)).sum = 169 := by
  rw [sumPluss, direkteTotalt150 v h,
    sumKongruens _ _ (utjevningskvote v) (fun p _ => (utjevningPerDistrikt v h hk).2.2 p),
    utjevningskvoterSum19 v h hk]

/-! ## §§ 57 og 59 samlet. Funn 145 -/

/-- Et fullstendig valgoppgjør: direktemandatene per distrikt (historikk med
    siste mandat først) og mottakeren av utjevningsmandatet i hvert distrikt. -/
structure KomplettFordeling where
  direkte : List (List Nat)
  utjevning : List (Option Nat)
  deriving Repr

/-- Kravene i §§ 57 og 59 til et fullstendig valgoppgjør. -/
def GyldigValgoppgjør (v : Landsvalg) (f : KomplettFordeling) : Prop :=
  -- § 59 andre ledd: direktemandatene fordeles i hvert distrikt.
  f.direkte = direkteFordeling v ∧
  -- § 59 første ledd: ett utjevningsmandat i hvert av de 19 distriktene, og
  -- § 57: ingen plass står tom.
  f.utjevning.length = distrikter ∧ (∀ x ∈ f.utjevning, x.isSome = true) ∧
  -- § 59 tredje ledd: bare partier som oppfyller sperregrensen.
  (∀ p, some p ∈ f.utjevning → p < v.partier.length ∧ partiKvalifisert v p = true) ∧
  -- § 59 fjerde ledd: bare partier med underskudd ...
  (∀ p, some p ∈ f.utjevning → direkteForParti v p < landstall v p) ∧
  -- ... og hvert parti får nøyaktig underskuddet etter valgloven § 11-7.
  ∀ p, f.utjevning.count (some p) = utjevningskvote v p

/-- Et gyldig valgoppgjør besetter alle 169 plassene. -/
theorem gyldigValgoppgjørGir169 (v : Landsvalg) (h : GyldigLandsvalg v) (f : KomplettFordeling)
    (hf : GyldigValgoppgjør v f) :
    (f.direkte.map List.length).sum + (f.utjevning.filter Option.isSome).length = 169 := by
  obtain ⟨hd, hl, hs, -⟩ := hf
  rw [hd, List.filter_eq_self.mpr hs, hl, direkteSeter150 v h]
  rfl

/-- Uten et kvalifisert parti kan ingen fordeling oppfylle §§ 57 og 59. -/
theorem gyldigKreverKvalifisert (v : Landsvalg) (f : KomplettFordeling)
    (hf : GyldigValgoppgjør v f) : ∃ i, i < v.partier.length ∧ partiKvalifisert v i = true := by
  obtain ⟨-, hl, hs, hq, -⟩ := hf
  cases hu : f.utjevning with
  | nil =>
    rw [hu] at hl
    simp [distrikter] at hl
  | cons x xs =>
    have hx : x ∈ f.utjevning := by simp [hu]
    obtain ⟨p, rfl⟩ := Option.isSome_iff_exists.mp (hs x hx)
    exact ⟨p, hq p hx⟩

/-- Funn 145: et fullstendig og lovlig valgoppgjør finnes nøyaktig når minst
    ett parti oppfyller § 59 tredje ledd. -/
theorem komplettValgoppgjørMulig (v : Landsvalg) (h : GyldigLandsvalg v) :
    (∃ f, GyldigValgoppgjør v f) ↔ ∃ i, i < v.partier.length ∧ partiKvalifisert v i = true := by
  constructor
  · rintro ⟨f, hf⟩
    exact gyldigKreverKvalifisert v f hf
  · intro hk
    obtain ⟨hl, hs, hc⟩ := utjevningPerDistrikt v h hk
    have hpos : ∀ p, some p ∈ fordelUtjevning v → 0 < utjevningskvote v p := by
      intro p hp
      rw [← hc p]
      exact List.count_pos_iff.mpr hp
    have hslutt : ∀ p, some p ∈ fordelUtjevning v → p ∈ sluttAktive v := by
      intro p hp
      by_cases hn : p ∈ sluttAktive v
      · exact hn
      have := hpos p hp
      rw [kvoteNullUtenfor v p hn] at this
      omega
    refine ⟨⟨direkteFordeling v, fordelUtjevning v⟩, rfl, hl, hs, ?_, ?_, hc⟩
    · intro p hp
      have := iSluttKvalifisert v (hslutt p hp)
      exact ⟨(loddMem h).mp this.2, this.1⟩
    · intro p hp
      exact (ingenOverrepresentertFårKvote v).1 p (hpos p hp)

/-- Funn 145: når ingen parti kvalifiserer, finnes intet fullstendig valgoppgjør. -/
theorem ingenKvalifisererHeleValget (v : Landsvalg)
    (h : ∀ i, i < v.partier.length → partiKvalifisert v i = false) :
    ¬∃ f, GyldigValgoppgjør v f := by
  rintro ⟨f, hf⟩
  obtain ⟨i, hi, hq⟩ := gyldigKreverKvalifisert v f hf
  rw [h i hi] at hq
  exact Bool.false_ne_true hq

/-! ## Parametrisert sperregrense i promille (NOU 2020: 6 og kontrafaktiske terskler)

Gjeldende Grunnloven § 59 tredje ledd fastsetter 4,0 % (40 promille). Her
generaliseres kvalifikasjon, landsberegning (§ 11-7) og distriktsplassering
(§ 11-8) til en vilkårlig heltallig sperregrense i promille (`sperrePromille`,
f.eks. 30 = 3,0 %, 40 = 4,0 %, 50 = 5,0 %), slik at kontrafaktiske terskler
(jf. NOU 2020: 6 og Dokument 12:27 (2023–2024)) kan prøves på ekte valgdata
med eksakt heltallsaritmetikk og bevises sammenfallende med hovedmodellen ved
40 promille. -/

/-- Kvalifikasjon til utjevningsmandater ved en gitt sperregrense i promille
    (`sperrePromille / 1000`, eksakt ved kryssmultiplikasjon uten avrunding). -/
def kvalifisertMedSperre (sperrePromille : Nat) (registrert alleDistrikter : Bool)
    (stemmer totalt : Nat) : Bool :=
  registrert && alleDistrikter &&
    decide (0 < totalt ∧ stemmer ≤ totalt ∧ sperrePromille * totalt ≤ 1000 * stemmer)

/-- Ved 40 promille (4,0 %) er den parametriserte regelen identisk med § 59 tredje ledd. -/
theorem kvalifisertMedSperre_40 (registrert alleDistrikter : Bool) (stemmer totalt : Nat) :
    kvalifisertMedSperre 40 registrert alleDistrikter stemmer totalt =
      kvalifisert registrert alleDistrikter stemmer totalt := by
  unfold kvalifisertMedSperre kvalifisert
  cases registrert <;> cases alleDistrikter <;> simp only [Bool.false_and, Bool.true_and]
  apply Bool.eq_iff_iff.mpr
  simp only [decide_eq_true_eq]
  omega

/-- Antitonisitet: å heve sperregrensen kan aldri kvalifisere et nytt parti, og
    å senke sperregrensen kan aldri diskvalifisere et allerede kvalifisert parti. -/
theorem kvalifisertMedSperre_antiton {s1 s2 : Nat} (hle : s1 ≤ s2)
    (registrert alleDistrikter : Bool) (stemmer totalt : Nat)
    (h : kvalifisertMedSperre s2 registrert alleDistrikter stemmer totalt = true) :
    kvalifisertMedSperre s1 registrert alleDistrikter stemmer totalt = true := by
  simp only [kvalifisertMedSperre, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  obtain ⟨⟨hreg, halle⟩, hpos, hst, hkrav⟩ := h
  refine ⟨⟨hreg, halle⟩, hpos, hst, Nat.le_trans (Nat.mul_le_mul_right totalt hle) hkrav⟩

/-- Kvalifikasjon for parti `p` ved gitt sperregrense i promille. -/
def partiKvalifisertMed (sperrePromille : Nat) (v : Landsvalg) (p : Nat) : Bool :=
  kvalifisertMedSperre sperrePromille (partiRegistrert v p) (partiIAlleDistrikter v p)
    (landsStemmer v p) (totaltStemmer v)

theorem partiKvalifisertMed_40 (v : Landsvalg) (p : Nat) :
    partiKvalifisertMed 40 v p = partiKvalifisert v p :=
  kvalifisertMedSperre_40 _ _ _ _

/-- Partiene som kvalifiserer ved `sperrePromille`, i loddrekkefølge. -/
def startAktiveMed (sperrePromille : Nat) (v : Landsvalg) : List Nat :=
  v.lodd.filter (partiKvalifisertMed sperrePromille v)

theorem startAktiveMed_40 (v : Landsvalg) :
    startAktiveMed 40 v = startAktive v := by
  unfold startAktiveMed startAktive
  have h : partiKvalifisertMed 40 v = partiKvalifisert v :=
    funext (partiKvalifisertMed_40 v)
  rw [h]

/-- De aktive partiene som står igjen etter omregning etter § 11-7 ved `sperrePromille`. -/
def sluttAktiveMedSperre (sperrePromille : Nat) (v : Landsvalg) : List Nat :=
  sluttAktiveMed (landsStemmer v) (direkteForParti v) (startAktiveMed sperrePromille v)

theorem sluttAktiveMedSperre_40 (v : Landsvalg) :
    sluttAktiveMedSperre 40 v = sluttAktive v := by
  unfold sluttAktiveMedSperre sluttAktive
  have h := startAktiveMed_40 v
  generalize startAktiveMed 40 v = a at h ⊢
  subst h
  rfl

/-- Landstallet i siste omregningsrunde ved `sperrePromille`. -/
def landstallMedSperre (sperrePromille : Nat) (v : Landsvalg) (p : Nat) : Nat :=
  (landstallFordeling (landsStemmer v) (direkteForParti v)
    (sluttAktiveMedSperre sperrePromille v)).count p

theorem landstallMedSperre_40 (v : Landsvalg) (p : Nat) :
    landstallMedSperre 40 v p = landstall v p := by
  unfold landstallMedSperre landstall
  rw [sluttAktiveMedSperre_40]

/-- Utjevningskvoten for parti `p` ved `sperrePromille`. -/
def utjevningskvoteMedSperre (sperrePromille : Nat) (v : Landsvalg) (p : Nat) : Nat :=
  if p ∈ sluttAktiveMedSperre sperrePromille v then
    landstallMedSperre sperrePromille v p - direkteForParti v p
  else 0

theorem utjevningskvoteMedSperre_40 (v : Landsvalg) (p : Nat) :
    utjevningskvoteMedSperre 40 v p = utjevningskvote v p := by
  unfold utjevningskvoteMedSperre utjevningskvote
  rw [sluttAktiveMedSperre_40, landstallMedSperre_40]

/-- Utjevningskvotene for alle partier `0, …, P - 1` ved `sperrePromille`, med tabelloppslag. -/
def kvotelisteMedSperre (sperrePromille : Nat) (v : Landsvalg) : List Nat :=
  let dt := direkteTabell v
  let d := fun p => slåOpp dt (direkteForParti v) p
  let st := (List.range v.partier.length).map (landsStemmer v)
  let s := fun p => slåOpp st (landsStemmer v) p
  let F := sluttAktiveMed s d (startAktiveMed sperrePromille v)
  let L := landstallFordeling s d F
  (List.range v.partier.length).map fun p => if p ∈ F then L.count p - d p else 0

theorem kvotelisteMedSperre_eq (sperrePromille : Nat) (v : Landsvalg) :
    kvotelisteMedSperre sperrePromille v =
      (List.range v.partier.length).map (utjevningskvoteMedSperre sperrePromille v) := by
  simp only [kvotelisteMedSperre, direkteTabell_eq, slåOpp_tabell]
  rfl

/-- Utjevningskvotene ved `sperrePromille`, eller `none` når intet parti kvalifiserer. -/
def beregnUtjevningskvoterMedSperre (sperrePromille : Nat) (v : Landsvalg) : Option (List Nat) :=
  if startAktiveMed sperrePromille v = [] then none else some (kvotelisteMedSperre sperrePromille v)

theorem beregnUtjevningskvoterMedSperre_40 (v : Landsvalg) :
    beregnUtjevningskvoterMedSperre 40 v = beregnUtjevningskvoter v := by
  unfold beregnUtjevningskvoterMedSperre beregnUtjevningskvoter
  rw [startAktiveMed_40, kvotelisteMedSperre_eq, kvoteliste_eq]
  have hk : utjevningskvoteMedSperre 40 v = utjevningskvote v :=
    funext (utjevningskvoteMedSperre_40 v)
  rw [hk]

/-- Omregningsrundene i § 11-7 ved `sperrePromille`. -/
def utjevningsRunderMedSperre (sperrePromille : Nat) (v : Landsvalg) : List (List Nat) :=
  let dt := direkteTabell v
  let d := fun p => slåOpp dt (direkteForParti v) p
  let st := (List.range v.partier.length).map (landsStemmer v)
  let s := fun p => slåOpp st (landsStemmer v) p
  runderMed s d (startAktiveMed sperrePromille v)

theorem utjevningsRunderMedSperre_40 (v : Landsvalg) :
    utjevningsRunderMedSperre 40 v = utjevningsRunder v := by
  unfold utjevningsRunderMedSperre utjevningsRunder
  have h := startAktiveMed_40 v
  generalize startAktiveMed 40 v = a at h ⊢
  subst h
  rfl

/-- Plassering av de 19 utjevningsmandatene på distriktene ved `sperrePromille`. -/
def fordelUtjevningMedSperre (sperrePromille : Nat) (v : Landsvalg) : List (Option Nat) :=
  let nøkler := (List.range v.partier.length).map fun p =>
    (List.range distrikter).map (utjevningsnøkkel v p)
  let kvoter := kvotelisteMedSperre sperrePromille v
  fordelUtjevningMed v.lodd (fun p k => slåOpp2 nøkler (utjevningsnøkkel v) p k)
    (fun p => slåOpp kvoter (utjevningskvoteMedSperre sperrePromille v) p)

theorem fordelUtjevningMedSperre_eq (sperrePromille : Nat) (v : Landsvalg) :
    fordelUtjevningMedSperre sperrePromille v =
      fordelUtjevningMed v.lodd (utjevningsnøkkel v) (utjevningskvoteMedSperre sperrePromille v) := by
  simp only [fordelUtjevningMedSperre, kvotelisteMedSperre_eq, slåOpp_tabell, slåOpp2_tabell]

theorem fordelUtjevningMedSperre_40 (v : Landsvalg) :
    fordelUtjevningMedSperre 40 v = fordelUtjevning v := by
  rw [fordelUtjevningMedSperre_eq, fordelUtjevning_eq]
  have h : utjevningskvoteMedSperre 40 v = utjevningskvote v :=
    funext (utjevningskvoteMedSperre_40 v)
  rw [h]

theorem startMedNodup (sperrePromille : Nat) {v : Landsvalg} (h : GyldigLandsvalg v) :
    (startAktiveMed sperrePromille v).Nodup :=
  List.filter_sublist.nodup (loddNodup h)

theorem startMedIkkeTom (sperrePromille : Nat) {v : Landsvalg} (h : GyldigLandsvalg v) :
    startAktiveMed sperrePromille v ≠ [] ↔
      ∃ i, i < v.partier.length ∧ partiKvalifisertMed sperrePromille v i = true := by
  constructor
  · intro hne
    obtain ⟨p, hp⟩ := List.exists_mem_of_ne_nil _ hne
    obtain ⟨hl, hq⟩ := List.mem_filter.mp hp
    exact ⟨p, (loddMem h).mp hl, hq⟩
  · rintro ⟨i, hi, hq⟩ he
    have : i ∈ startAktiveMed sperrePromille v := List.mem_filter.mpr ⟨(loddMem h).mpr hi, hq⟩
    simp [he] at this

theorem sluttMedDel (sperrePromille : Nat) (v : Landsvalg) :
    (sluttAktiveMedSperre sperrePromille v).Sublist (startAktiveMed sperrePromille v) :=
  (sluttEgenskaper _ _ _ _ rfl).1

theorem sluttMedIkkeTom (sperrePromille : Nat) {v : Landsvalg} (h : GyldigLandsvalg v)
    (hne : startAktiveMed sperrePromille v ≠ []) :
    sluttAktiveMedSperre sperrePromille v ≠ [] :=
  (sluttEgenskaper _ _ _ _ rfl).2.1 hne (startMedNodup sperrePromille h)

theorem sluttMedDekket (sperrePromille : Nat) (v : Landsvalg) :
    ∀ p ∈ sluttAktiveMedSperre sperrePromille v,
      direkteForParti v p ≤ landstallMedSperre sperrePromille v p :=
  (sluttEgenskaper _ _ _ _ rfl).2.2

theorem iSluttMedKvalifisert (sperrePromille : Nat) (v : Landsvalg) {p : Nat}
    (hp : p ∈ sluttAktiveMedSperre sperrePromille v) :
    partiKvalifisertMed sperrePromille v p = true ∧ p ∈ v.lodd := by
  have := List.mem_filter.mp ((sluttMedDel sperrePromille v).subset hp)
  exact ⟨this.2, this.1⟩

theorem kvoteMedNullUtenfor (sperrePromille : Nat) (v : Landsvalg) (p : Nat)
    (hp : p ∉ sluttAktiveMedSperre sperrePromille v) :
    utjevningskvoteMedSperre sperrePromille v p = 0 := by
  simp [utjevningskvoteMedSperre, hp]

theorem kvoteMedSumSlutt (sperrePromille : Nat) {v : Landsvalg} (h : GyldigLandsvalg v)
    (hne : startAktiveMed sperrePromille v ≠ []) :
    ((sluttAktiveMedSperre sperrePromille v).map
      (utjevningskvoteMedSperre sperrePromille v)).sum = 19 := by
  have hF := sluttMedIkkeTom sperrePromille h hne
  have hnd : (sluttAktiveMedSperre sperrePromille v).Nodup :=
    (sluttMedDel sperrePromille v).nodup (startMedNodup sperrePromille h)
  rw [sumKongruens _ _ (fun p => landstallMedSperre sperrePromille v p - direkteForParti v p)
    (fun p hp => by simp [utjevningskvoteMedSperre, hp])]
  let L := landstallFordeling (landsStemmer v) (direkteForParti v)
    (sluttAktiveMedSperre sperrePromille v)
  have h1 : ((sluttAktiveMedSperre sperrePromille v).map fun p => L.count p - direkteForParti v p).sum +
      ((sluttAktiveMedSperre sperrePromille v).map (direkteForParti v)).sum =
      ((sluttAktiveMedSperre sperrePromille v).map fun p => L.count p).sum :=
    sumMinus _ (fun p => L.count p) (direkteForParti v) (sluttMedDekket sperrePromille v)
  have h2 : ((sluttAktiveMedSperre sperrePromille v).map fun p => L.count p).sum =
      ((sluttAktiveMedSperre sperrePromille v).map (direkteForParti v)).sum + distrikter :=
    landstallSum (landsStemmer v) (direkteForParti v) (sluttAktiveMedSperre sperrePromille v) hF hnd
  unfold distrikter at h2
  change ((sluttAktiveMedSperre sperrePromille v).map fun p => L.count p - direkteForParti v p).sum = 19
  omega

/-- For enhver sperregrense i promille summerer utjevningskvotene seg til 19
    når minst ett parti kvalifiserer. -/
theorem utjevningskvoterSum19MedSperre (sperrePromille : Nat) (v : Landsvalg)
    (h : GyldigLandsvalg v)
    (hk : ∃ i, i < v.partier.length ∧ partiKvalifisertMed sperrePromille v i = true) :
    ((List.range v.partier.length).map (utjevningskvoteMedSperre sperrePromille v)).sum = 19 := by
  have hne := (startMedIkkeTom sperrePromille h).mpr hk
  rw [← (h.2.1.map _).sum_nat,
    sumDelliste (sluttAktiveMedSperre sperrePromille v) v.lodd
      ((sluttMedDel sperrePromille v).trans List.filter_sublist) (loddNodup h) _
      (fun p _ hp => kvoteMedNullUtenfor sperrePromille v p hp)]
  exact kvoteMedSumSlutt sperrePromille h hne

/-- For enhver sperregrense får hvert av de 19 distriktene ett utjevningsmandat
    og hvert parti nøyaktig sin utjevningskvote når minst ett parti kvalifiserer. -/
theorem utjevningPerDistriktMedSperre (sperrePromille : Nat) (v : Landsvalg)
    (h : GyldigLandsvalg v)
    (hk : ∃ i, i < v.partier.length ∧ partiKvalifisertMed sperrePromille v i = true) :
    (fordelUtjevningMedSperre sperrePromille v).length = distrikter ∧
    (∀ x ∈ fordelUtjevningMedSperre sperrePromille v, x.isSome = true) ∧
    ∀ p, (fordelUtjevningMedSperre sperrePromille v).count (some p) =
      utjevningskvoteMedSperre sperrePromille v p := by
  rw [fordelUtjevningMedSperre_eq]
  refine fordelUtjevningMed_egenskaper _ _ _ (loddNodup h) ?_ ?_
  · rw [(h.2.1.map _).sum_nat, utjevningskvoterSum19MedSperre sperrePromille v h hk]
    rfl
  · intro p hp
    exact kvoteMedNullUtenfor sperrePromille v p (fun hs => hp (iSluttMedKvalifisert sperrePromille v hs).2)

/-- 150 direktemandater + 19 utjevningsmandater = 169 mandater ved enhver sperregrense. -/
theorem totalt169MandaterMedSperre (sperrePromille : Nat) (v : Landsvalg)
    (h : GyldigLandsvalg v)
    (hk : ∃ i, i < v.partier.length ∧ partiKvalifisertMed sperrePromille v i = true) :
    ((List.range v.partier.length).map fun p =>
      direkteForParti v p + (fordelUtjevningMedSperre sperrePromille v).count (some p)).sum = 169 := by
  rw [sumPluss, direkteTotalt150 v h,
    sumKongruens _ _ (utjevningskvoteMedSperre sperrePromille v)
      (fun p _ => (utjevningPerDistriktMedSperre sperrePromille v h hk).2.2 p),
    utjevningskvoterSum19MedSperre sperrePromille v h hk]

/-- Kravene til et fullstendig valgoppgjør med parametrisert sperregrense i promille. -/
def GyldigValgoppgjørMedSperre (sperrePromille : Nat) (v : Landsvalg)
    (f : KomplettFordeling) : Prop :=
  f.direkte = direkteFordeling v ∧
  f.utjevning.length = distrikter ∧ (∀ x ∈ f.utjevning, x.isSome = true) ∧
  (∀ p, some p ∈ f.utjevning →
    p < v.partier.length ∧ partiKvalifisertMed sperrePromille v p = true) ∧
  (∀ p, some p ∈ f.utjevning → direkteForParti v p < landstallMedSperre sperrePromille v p) ∧
  ∀ p, f.utjevning.count (some p) = utjevningskvoteMedSperre sperrePromille v p

theorem gyldigValgoppgjørMedSperre_40 (v : Landsvalg) (f : KomplettFordeling) :
    GyldigValgoppgjørMedSperre 40 v f ↔ GyldigValgoppgjør v f := by
  unfold GyldigValgoppgjørMedSperre GyldigValgoppgjør
  simp only [partiKvalifisertMed_40, landstallMedSperre_40, utjevningskvoteMedSperre_40]

/-- Et fullstendig og lovlig 169-mandaters oppgjør ved `sperrePromille` finnes
    nøyaktig når minst ett parti kvalifiserer under den valgte sperregrensen. -/
theorem komplettValgoppgjørMuligMedSperre (sperrePromille : Nat) (v : Landsvalg)
    (h : GyldigLandsvalg v) :
    (∃ f, GyldigValgoppgjørMedSperre sperrePromille v f) ↔
      ∃ i, i < v.partier.length ∧ partiKvalifisertMed sperrePromille v i = true := by
  constructor
  · rintro ⟨f, -, hl, hs, hq, -⟩
    cases hu : f.utjevning with
    | nil =>
      rw [hu] at hl
      simp [distrikter] at hl
    | cons x xs =>
      have hx : x ∈ f.utjevning := by simp [hu]
      obtain ⟨p, rfl⟩ := Option.isSome_iff_exists.mp (hs x hx)
      exact ⟨p, hq p hx⟩
  · intro hk
    obtain ⟨hl, hs, hc⟩ := utjevningPerDistriktMedSperre sperrePromille v h hk
    have hpos : ∀ p, some p ∈ fordelUtjevningMedSperre sperrePromille v →
        0 < utjevningskvoteMedSperre sperrePromille v p := by
      intro p hp
      rw [← hc p]
      exact List.count_pos_iff.mpr hp
    have hslutt : ∀ p, some p ∈ fordelUtjevningMedSperre sperrePromille v →
        p ∈ sluttAktiveMedSperre sperrePromille v := by
      intro p hp
      by_cases hn : p ∈ sluttAktiveMedSperre sperrePromille v
      · exact hn
      have := hpos p hp
      rw [kvoteMedNullUtenfor sperrePromille v p hn] at this
      omega
    refine ⟨⟨direkteFordeling v, fordelUtjevningMedSperre sperrePromille v⟩, rfl, hl, hs, ?_, ?_, hc⟩
    · intro p hp
      have := iSluttMedKvalifisert sperrePromille v (hslutt p hp)
      exact ⟨(loddMem h).mp this.2, this.1⟩
    · intro p hp
      have hq := hpos p hp
      unfold utjevningskvoteMedSperre at hq
      split at hq <;> omega

/-- Å heve sperregrensen (f.eks. fra 4 % til 5 % som i Dokument 12:27) kan aldri
    løse funn 145: består motstriden ved lavere sperregrense, består den også
    ved enhver høyere sperregrense. -/
theorem høyereSperreBevarerMotstrid145 {s1 s2 : Nat} (hle : s1 ≤ s2)
    (v : Landsvalg) (h : GyldigLandsvalg v)
    (hm : ¬∃ f, GyldigValgoppgjørMedSperre s1 v f) :
    ¬∃ f, GyldigValgoppgjørMedSperre s2 v f := by
  intro h2
  obtain ⟨i, hi, hq2⟩ := (komplettValgoppgjørMuligMedSperre s2 v h).mp h2
  have hq1 : partiKvalifisertMed s1 v i = true :=
    kvalifisertMedSperre_antiton hle _ _ _ _ hq2
  exact hm ((komplettValgoppgjørMuligMedSperre s1 v h).mpr ⟨i, hi, hq1⟩)

end Grunnloven.Valgoppgjor
