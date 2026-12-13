import Grunnloven.Samspill

open Grunnloven Grunnloven.Samspill
open Grunnloven.Selvendring (senere stemmekrav)
open Grunnloven.Oppmøte (oppmøtekrav)

-- Samme sak prøves med tre ulike regelpar som allerede gjelder.
theorem trengerBeggeSenkinger {s : Endringssak} (h : krav beggeSenket s) :
    (¬ krav lavereFlertall s ∧ ¬ krav lavereOppmøte s) ↔
      s.tilStede < 113 ∧ 3 * s.ja < 2 * s.tilStede := by
  obtain ⟨tid, ⟨ja, antall, oppmøte, flert⟩, øvrige⟩ := h
  simp [krav, tid, ja, øvrige, lavereFlertall, lavereOppmøte, beggeSenket,
    oppmøtekrav, oppmøtegrense, stemmekrav, flertall, medlemstall] at antall oppmøte flert ⊢
  omega

example :
    let a := (ordinær 2 85 56).sak
    let b := (ordinær 2 85 57).sak
    let c := (ordinær 2 112 57).sak
    let d := (ordinær 2 113 57).sak
    (krav beggeSenket a ∧ ¬ krav lavereFlertall a ∧ ¬ krav lavereOppmøte a) ∧
    (krav beggeSenket b ∧ ¬ krav lavereFlertall b ∧ krav lavereOppmøte b) ∧
    (krav beggeSenket c ∧ ¬ krav lavereFlertall c ∧ ¬ krav lavereOppmøte c) ∧
    (krav beggeSenket d ∧ krav lavereFlertall d ∧ ¬ krav lavereOppmøte d) := by
  simp [ordinær, krav, beggeSenket, lavereFlertall, lavereOppmøte, tidskrav,
    innenFrist, medlemstall, oppmøtekrav, oppmøtegrense, stemmekrav, flertall]

theorem høyst74Ja {s : Endringssak} (h : krav beggeSenket s)
    (begge : ¬ krav lavereFlertall s ∧ ¬ krav lavereOppmøte s) :
    s.ja ≤ 74 ∧ (s.ja = 74 → s.tilStede = 112) := by
  obtain ⟨oppmøte, andel⟩ := (trengerBeggeSenkinger h).mp begge
  omega

example :
    let a := (ordinær 2 111 74).sak
    let b := (ordinær 2 112 74).sak
    let c := (ordinær 2 112 75).sak
    (krav beggeSenket a ∧ ¬ krav lavereFlertall a ∧ krav lavereOppmøte a) ∧
    (krav beggeSenket b ∧ ¬ krav lavereFlertall b ∧ ¬ krav lavereOppmøte b) ∧
    (krav beggeSenket c ∧ ¬ krav lavereFlertall c ∧ krav lavereOppmøte c) := by
  simp [ordinær, krav, beggeSenket, lavereFlertall, lavereOppmøte, tidskrav,
    innenFrist, medlemstall, oppmøtekrav, oppmøtegrense, stemmekrav, flertall]

theorem muligeJaVedBeggeSenkinger (j : Nat) :
    (∃ t, let s := (ordinær 2 t j).sak
      krav beggeSenket s ∧ ¬ krav lavereFlertall s ∧ ¬ krav lavereOppmøte s) ↔
      43 ≤ j ∧ j ≤ 74 := by
  constructor
  · rintro ⟨t, h, begge⟩
    exact ⟨nedreGrense (vern := beggeSenket) (by simp [innenfor, beggeSenket]) h,
      (høyst74Ja h begge).1⟩
  · rintro ⟨nedre, øvre⟩
    let t := if j ≤ 56 then 85 else 112
    have h : krav beggeSenket (ordinær 2 t j).sak := by
      simp [ordinær, krav, beggeSenket, tidskrav, innenFrist, medlemstall,
        oppmøtekrav, stemmekrav, t]
      split <;> omega
    refine ⟨t, h, (trengerBeggeSenkinger h).mpr ?_⟩
    change t < 113 ∧ 3 * j < 2 * t
    unfold t
    split <;> omega

theorem oppmøteVedFastJa (j t : Nat) :
    (let s := (ordinær 2 t j).sak
     krav beggeSenket s ∧ ¬ krav lavereFlertall s ∧ ¬ krav lavereOppmøte s) ↔
      max 85 (3 * j / 2 + 1) ≤ t ∧ t ≤ min 112 (2 * j - 1) := by
  constructor
  · rintro ⟨h, begge⟩
    have grenser := (trengerBeggeSenkinger h).mp begge
    change t < 113 ∧ 3 * j < 2 * t at grenser
    simp [ordinær, krav, beggeSenket, tidskrav, innenFrist, medlemstall,
      oppmøtekrav, stemmekrav] at h
    omega
  · intro grenser
    have h : krav beggeSenket (ordinær 2 t j).sak := by
      simp [ordinær, krav, beggeSenket, tidskrav, innenFrist, medlemstall,
        oppmøtekrav, stemmekrav]
      omega
    refine ⟨h, (trengerBeggeSenkinger h).mpr ?_⟩
    change t < 113 ∧ 3 * j < 2 * t
    omega

example :
    let s := fun t => (ordinær 2 t 56).sak
    ¬ krav beggeSenket (s 84) ∧
    (krav beggeSenket (s 85) ∧ ¬ krav lavereFlertall (s 85) ∧ ¬ krav lavereOppmøte (s 85)) ∧
    (krav beggeSenket (s 111) ∧ ¬ krav lavereFlertall (s 111) ∧ ¬ krav lavereOppmøte (s 111)) ∧
    ¬ krav beggeSenket (s 112) := by
  simp [ordinær, krav, beggeSenket, lavereFlertall, lavereOppmøte, tidskrav,
    innenFrist, medlemstall, oppmøtekrav, oppmøtegrense, stemmekrav, flertall]

def muligeOppmøtetall (j : Nat) : List Nat :=
  let nedre := max 85 (3 * j / 2 + 1)
  let øvre := min 112 (2 * j - 1)
  List.range' nedre (øvre + 1 - nedre)

theorem alleOppmøtetall (j : Nat) :
    (muligeOppmøtetall j).Nodup ∧
    ∀ t, t ∈ muligeOppmøtetall j ↔
      (let s := (ordinær 2 t j).sak
       krav beggeSenket s ∧ ¬ krav lavereFlertall s ∧ ¬ krav lavereOppmøte s) := by
  refine ⟨List.nodup_range', ?_⟩
  intro t
  rw [oppmøteVedFastJa]
  simp only [muligeOppmøtetall, List.mem_range', Nat.one_mul]
  constructor
  · rintro ⟨i, hi, rfl⟩
    omega
  · intro h
    exact ⟨t - max 85 (3 * j / 2 + 1), by omega, by omega⟩

def dekkerIntervall (j n ø : Nat) : Prop :=
  ∀ t, n ≤ t → t ≤ ø → t ∈ muligeOppmøtetall j

theorem endepunkter (j n ø : Nat) (h : n ≤ ø) :
    dekkerIntervall j n ø ↔ n ∈ muligeOppmøtetall j ∧ ø ∈ muligeOppmøtetall j := by
  constructor
  · exact fun alle => ⟨alle n (by omega) h, alle ø h (by omega)⟩
  · intro begge t hn hø
    simp only [(alleOppmøtetall _).2, oppmøteVedFastJa] at begge ⊢
    omega

theorem jaVedUsikkertOppmøte (j n ø : Nat) (h : n ≤ ø) :
    dekkerIntervall j n ø ↔
      85 ≤ n ∧ ø ≤ 112 ∧ ø / 2 + 1 ≤ j ∧ j ≤ (2 * n - 1) / 3 := by
  rw [endepunkter j n ø h]
  simp only [(alleOppmøtetall _).2, oppmøteVedFastJa]
  omega

theorem finnesFastJa (n ø : Nat) (h : n ≤ ø) :
    (∃ j, dekkerIntervall j n ø) ↔
      85 ≤ n ∧ ø ≤ 112 ∧ ø / 2 + 1 ≤ (2 * n - 1) / 3 := by
  simp only [jaVedUsikkertOppmøte _ n ø h]
  constructor
  · rintro ⟨j, grenser⟩
    omega
  · exact fun ⟨hn, hø, hj⟩ => ⟨ø / 2 + 1, hn, hø, Nat.le_refl _, hj⟩

example (j : Nat) :
    (dekkerIntervall j 85 111 ↔ j = 56) ∧
    (dekkerIntervall j 86 112 ↔ j = 57) ∧
    ¬ dekkerIntervall j 85 112 := by
  simp only [jaVedUsikkertOppmøte j 85 111 (by decide),
    jaVedUsikkertOppmøte j 86 112 (by decide), jaVedUsikkertOppmøte j 85 112 (by decide)]
  omega

def tålerStemmebytte (j n ø : Nat) : Prop :=
  dekkerIntervall (j - 1) n ø ∧ dekkerIntervall j n ø ∧ dekkerIntervall (j + 1) n ø

theorem lengstMedStemmebytte (j n ø : Nat) (h : n ≤ ø) :
    (tålerStemmebytte j n ø → ø - n + 1 ≤ 24) ∧
    ((tålerStemmebytte j n ø ∧ ø - n + 1 = 24) ↔
      (n = 86 ∧ ø = 109 ∧ j = 56) ∨
      (n = 88 ∧ ø = 111 ∧ j = 57) ∨
      (n = 89 ∧ ø = 112 ∧ j = 58)) := by
  simp only [tålerStemmebytte, jaVedUsikkertOppmøte _ n ø h]
  have tilfeller : j ≤ 55 ∨ j = 56 ∨ j = 57 ∨ 58 ≤ j := by omega
  rcases tilfeller with hj | hj | hj | hj <;> omega

def tålerStemmebytter (j k n ø : Nat) : Prop :=
  k ≤ j ∧ ∀ a, j - k ≤ a → a ≤ j + k → dekkerIntervall a n ø

theorem plassTilStemmebytter (k n ø : Nat) (h : n ≤ ø) :
    (∃ j, tålerStemmebytter j k n ø) ↔
      85 ≤ n ∧ ø ≤ 112 ∧ ø / 2 + 1 + 2 * k ≤ (2 * n - 1) / 3 := by
  simp only [tålerStemmebytter, jaVedUsikkertOppmøte _ n ø h]
  constructor
  · rintro ⟨j, hj, alle⟩
    have nedre := alle (j - k) (by omega) (by omega)
    have øvre := alle (j + k) (by omega) (by omega)
    omega
  · intro grenser
    refine ⟨ø / 2 + 1 + k, by omega, ?_⟩
    intro a ha hb
    omega

theorem lengstMedStemmebytter (k n ø : Nat) (h : n ≤ ø)
    (mulig : ∃ j, tålerStemmebytter j k n ø) :
    ø - n + 1 + 3 * k ≤ 27 := by
  rw [plassTilStemmebytter k n ø h] at mulig
  omega

theorem nårLengsteIntervall (k : Nat) (hk : k ≤ 8) :
    tålerStemmebytter (56 + k) k (85 + 3 * k) 111 ∧
      111 - (85 + 3 * k) + 1 = 27 - 3 * k := by
  have h : 85 + 3 * k ≤ 111 := by omega
  simp only [tålerStemmebytter, jaVedUsikkertOppmøte _ _ _ h]
  refine ⟨⟨by omega, ?_⟩, by omega⟩
  intro a ha hb
  omega

theorem flestStemmebytter (k : Nat) :
    (∃ n ø, n ≤ ø ∧ ∃ j, tålerStemmebytter j k n ø) ↔ k ≤ 8 := by
  constructor
  · rintro ⟨n, ø, h, finnes⟩
    rw [plassTilStemmebytter k n ø h] at finnes
    omega
  · intro hk
    refine ⟨110, 111, by decide, ?_⟩
    rw [plassTilStemmebytter k 110 111 (by decide)]
    omega

example :
    tålerStemmebytter 64 8 110 111 ∧
    tålerStemmebytter 56 0 85 111 ∧
    ¬ (∃ j, tålerStemmebytter j 1 85 111) ∧
    ¬ (∃ j, tålerStemmebytter j 0 85 112) := by
  rw [plassTilStemmebytter 1 85 111 (by decide), plassTilStemmebytter 0 85 112 (by decide)]
  simp only [tålerStemmebytter, jaVedUsikkertOppmøte _ 110 111 (by decide),
    jaVedUsikkertOppmøte _ 85 111 (by decide)]
  refine ⟨⟨by decide, ?_⟩, ⟨by decide, ?_⟩, by decide, by decide⟩ <;>
    intro a ha hb <;> omega

theorem flestOppmøtetall (j : Nat) :
    (muligeOppmøtetall j).length ≤ 27 ∧
    ((muligeOppmøtetall j).length = 27 ↔ j = 56 ∨ j = 57) := by
  simp only [muligeOppmøtetall, List.length_range']
  omega

example :
    muligeOppmøtetall 56 = List.range' 85 27 ∧
    muligeOppmøtetall 57 = List.range' 86 27 := by decide

example :
    krav lavereOppmøte (ordinær 2 85 57).sak ∧
    ¬ krav beggeSenket (ordinær 2 112 56).sak := by
  simp [ordinær, krav, beggeSenket, lavereOppmøte, tidskrav, innenFrist,
    medlemstall, oppmøtekrav, stemmekrav, flertall]

theorem dekkerAlleMedNabostemmetall (j : Nat) :
    (∀ t, 85 ≤ t → t ≤ 112 →
      t ∈ muligeOppmøtetall j ∨ t ∈ muligeOppmøtetall (j + 1)) ↔ j = 56 := by
  simp only [(alleOppmøtetall _).2, oppmøteVedFastJa]
  constructor
  · intro h
    have nedre := h 85 (by decide) (by decide)
    have øvre := h 112 (by decide) (by decide)
    omega
  · intro hj t h₁ h₂
    omega

theorem fellesOppmøtetall (t : Nat) :
    (t ∈ muligeOppmøtetall 56 ∧ t ∈ muligeOppmøtetall 57) ↔
      86 ≤ t ∧ t ≤ 111 := by
  simp only [(alleOppmøtetall _).2, oppmøteVedFastJa]
  omega

theorem dekningUtenOverlapp (t : Nat) :
    (t ∈ muligeOppmøtetall 43 ↔ t = 85) ∧
    (t ∈ muligeOppmøtetall 57 ↔ 86 ≤ t ∧ t ≤ 112) := by
  simp only [(alleOppmøtetall _).2, oppmøteVedFastJa]
  omega

theorem hullIDekningen (t : Nat) (hn : 85 ≤ t) (hø : t ≤ 112) :
    (t ∉ muligeOppmøtetall 43 ∧ t ∉ muligeOppmøtetall 58) ↔
      t = 86 ∨ t = 87 := by
  simp only [(alleOppmøtetall _).2, oppmøteVedFastJa]
  omega

theorem alleParUtenOverlapp (a b : Nat) (hab : a < b) :
    (∀ t, 85 ≤ t → t ≤ 112 →
      (t ∈ muligeOppmøtetall a ↔ t ∉ muligeOppmøtetall b)) ↔
      43 ≤ a ∧ a ≤ 56 ∧ 3 * b / 2 + 1 = 2 * a := by
  simp only [(alleOppmøtetall _).2, oppmøteVedFastJa]
  constructor
  · intro h
    have nedre := h 85 (by decide) (by decide)
    have øvre := h 112 (by decide) (by decide)
    have siste := h (2 * a - 1) (by omega) (by omega)
    have neste := h (2 * a) (by omega) (by omega)
    omega
  · intro grenser t hn hø
    omega

theorem entydigStemmepar (a b : Nat) (hn : 43 ≤ a) (hø : a ≤ 56) :
    (a < b ∧ ∀ t, 85 ≤ t → t ≤ 112 →
      (t ∈ muligeOppmøtetall a ↔ t ∉ muligeOppmøtetall b)) ↔
      a % 3 ≠ 0 ∧ b = 4 * a / 3 := by
  by_cases hab : a < b
  · rw [and_iff_right hab, alleParUtenOverlapp a b hab]
    have rest : a % 3 = 0 ∨ a % 3 = 1 ∨ a % 3 = 2 := by omega
    rcases rest with h | h | h <;> omega
  · omega

theorem jevnesteDeling (a b : Nat) (hab : a < b)
    (h : ∀ t, 85 ≤ t → t ≤ 112 →
      (t ∈ muligeOppmøtetall a ↔ t ∉ muligeOppmøtetall b)) :
    let m := (muligeOppmøtetall a).length
    let n := (muligeOppmøtetall b).length
    m = 2 * a - 85 ∧ m + n = 28 ∧ m ≠ n ∧
      ((m = 13 ∧ n = 15) ↔ a = 49 ∧ b = 65) ∧
      ((m = 15 ∧ n = 13) ↔ a = 50 ∧ b = 66) := by
  obtain ⟨hn, hø, grense⟩ := (alleParUtenOverlapp a b hab).mp h
  have lengder : (muligeOppmøtetall a).length = 2 * a - 85 ∧
      (muligeOppmøtetall b).length = 113 - 2 * a := by
    simp only [muligeOppmøtetall, List.length_range']
    omega
  dsimp only
  omega

-- Samlet senking krever begge gamle grenser og fri adgang til å endre begge regler.
example :
    let p := første beggeSenket
    tillatt beggeSenket start p ∧
    ¬ tillatt beggeSenket start { p with sak.ja := 75 } ∧
    ¬ tillatt beggeSenket start { p with sak.tilStede := 112, sak.ja := 112 } ∧
    ¬ tillatt lavereOppmøte start p ∧ ¬ tillatt lavereFlertall start p ∧
    ¬ tillatt opprinnelige start p := by
  simp [førsteVedtak, første, etter, innenfor, Selvendring.senking, beggeSenket,
    lavereOppmøte, lavereFlertall, opprinnelige, Endringssak.modellkrav, tidskrav,
    innenFrist, tallkrav, medlemstall, oppmøtegrense, flertall]

-- Med bare én senking er 56 ja utilstrekkelig i begge rekkefølger.
example :
    let a := etter start (første lavereOppmøte)
    let b := etter start (første lavereFlertall)
    ¬ tillatt beggeSenket a { andre 85 with sak.ja := 56 } ∧
    ¬ tillatt beggeSenket b { andre 113 with sak.ja := 56 } ∧
    ¬ tillatt beggeSenket b (andre 85) := by
  simp [tillatt, krav, etter, første, andre, ordinær, Selvendring.senking, lavereOppmøte,
    lavereFlertall, oppmøtekrav, oppmøtegrense, stemmekrav, flertall]

example :
    let før := etter start (første beggeSenket)
    let p := ordinær 2 85 43
    tillatt beggeSenket før p ∧
    ¬ tillatt beggeSenket før (ordinær 2 85 42) ∧
    ¬ tillatt beggeSenket før (ordinær 2 84 84) ∧
    ¬ tillatt beggeSenket før (ordinær 2 86 43) ∧
    ¬ tillatt beggeSenket før { p with sak.forslag := ⟨2, 1⟩ } ∧
    ¬ tillatt beggeSenket før { p with sak.vedtak := ⟨2, 3⟩ } ∧
    ¬ tillatt beggeSenket før { p with sak.forslagKunngjortVedTrykken := False } ∧
    ¬ tillatt beggeSenket før { p with sak.forenligMedPrinsippene := False } ∧
    ¬ tillatt beggeSenket før { p with sak.bevarerGrunnlovensÅnd := False } := by
  simp [tillatt, krav, innenfor, etter, første, ordinær, Selvendring.senking, senere,
    beggeSenket, tidskrav, innenFrist, medlemstall, oppmøtekrav, stemmekrav]
