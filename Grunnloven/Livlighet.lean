import Grunnloven.Kjerne

/-!
# Livlighet på tvers av paragrafer

Systematiske, konstruktive livlighetsbevis over den globale tilstandsmaskinen i
`Grunnloven.Kjerne`. Hvert teorem gir en eksplisitt lovlig handlingsrekke (`Sti`)
og ikke bare et abstrakt eksistensutsagn:

1. Konstituert Storting (§§ 54, 57, 59, 67, 68, 39, 46).
2. Fungerende regjering (§§ 12, 15, 27, 29).
3. Lovgang til sanksjon eller avslutning (§§ 76–81, sammen med §§ 12, 15, 27, 29, 31).
4. Domstolsavgjørelse innen rimelig tid (§§ 90, 95).
5. Utøvende myndighet, ed og innkalling ved tronledighet (§§ 8, 9, 39, 40, 41, 44, 46).
6. Grunnlovsendring over to valgperioder (§§ 73, 121).
7. Et samlet teorem som setter 1, 2 og 4 sammen uten at stegene bryter
   hverandres resultater.

Bevisene bruker rammelemmaer: hver delsti endrer bare sin egen del av
tilstanden, slik at delstiene kan settes etter hverandre.
-/

namespace Grunnloven.Livlighet

open Grunnloven.Kjerne

/-! ## 0. Hjelpesetninger om `KanNå` og `Sti` -/

/-- Målet holder allerede: den tomme stien holder. -/
theorem kanNå_her {s : Tilstand} {Mål : Tilstand → Prop} (h : Mål s) : KanNå s Mål :=
  ⟨s, Nåbar.refl s, h⟩

/-- En konkret lovlig sti til en tilstand som oppfyller målet. -/
theorem kanNå_av_sti {s s' : Tilstand} {hs : List Handling} {Mål : Tilstand → Prop}
    (hSti : Sti s hs s') (h : Mål s') : KanNå s Mål :=
  ⟨s', ⟨hs, hSti⟩, h⟩

/-- Et sterkere mål gir et svakere mål. -/
theorem kanNå_svekk {s : Tilstand} {Mål Mål' : Tilstand → Prop}
    (h : KanNå s Mål) (hImp : ∀ t, Mål t → Mål' t) : KanNå s Mål' := by
  rcases h with ⟨s', hNå, hMål⟩
  exact ⟨s', hNå, hImp s' hMål⟩

/-- Ett enkelt lovlig steg som sti. -/
theorem sti_enkelt {s s' : Tilstand} {h : Handling} (hSteg : lovligSteg s h s') :
    Sti s [h] s' :=
  Sti.steg hSteg (Sti.tom s')

/-! ## 1. Konstituert Storting (§§ 54, 57, 59, 67, 68) -/

theorem steg_avholdValg {s : Tilstand} (k : Nat) (hv : s.storting.valg = .førValg) :
    lovligSteg s (.avholdValg k)
      { s with storting := { s.storting with valg := .stemmerAvgitt k, samlet := false } } := by
  simp only [lovligSteg, utførSteg, hv]

theorem steg_gjennomførValgoppgjør {s : Tilstand} {k : Nat}
    (hv : s.storting.valg = .stemmerAvgitt k) (hk : 0 < k) :
    lovligSteg s .gjennomførValgoppgjør
      { s with storting := { s.storting with valg := .oppgjort 169 } } := by
  simp only [lovligSteg, utførSteg, hv, hk, ite_true]

theorem steg_konstituerStortinget {s : Tilstand} (hv : s.storting.valg = .oppgjort 169) :
    lovligSteg s .konstituerStortinget
      { s with
        storting := { s.storting with
          valg := .konstituert, samlet := true, sesjonAvsluttet := false, tilStede := 169 }
        krise := { s.krise with provisorisk17Aktiv := false } } := by
  simp only [lovligSteg, utførSteg, hv]

theorem steg_gåTilNesteStorting {s : Tilstand} (hv : s.storting.valg = .konstituert)
    (ha : s.storting.sesjonAvsluttet = true) :
    lovligSteg s .gåTilNesteStorting
      { s with
        tid := s.tid.nesteStorting
        storting := { s.storting with samlet := true, sesjonAvsluttet := false }
        lov := if s.lov.erAvsluttet then .ingenSak else s.lov
        krise := { s.krise with provisorisk17Aktiv := false } } := by
  simp [lovligSteg, utførSteg, hv, ha]

theorem steg_innkallVedDød {s : Tilstand} (avHøyesterett : Bool)
    (hM : s.konge.myndig = false) (hI : s.konge.innkaltStorting = false)
    (hFrist : avHøyesterett = false ∨ 28 ≤ s.konge.dagerSidenDød) :
    lovligSteg s (.innkallStortingetVedDød avHøyesterett)
      { s with
        konge := { s.konge with innkaltStorting := true }
        storting := { s.storting with samlet := true } } := by
  rcases hFrist with hF | hF
  · subst hF
    simp [lovligSteg, utførSteg, hM, hI]
  · simp [lovligSteg, utførSteg, hM, hI, hF]

/-- Tilstanden etter at 169 valgte representanter har konstituert seg (§§ 57, 67, 68).
    En provisorisk anordning etter § 17 faller samtidig bort («til neste storting»). -/
def konstituertStorting (s : Tilstand) : Tilstand :=
  { s with
    storting := { s.storting with
      valg := .konstituert, samlet := true, sesjonAvsluttet := false, tilStede := 169 }
    krise := { s.krise with provisorisk17Aktiv := false } }

/-- §§ 54, 57, 59, 67, 68: valg, oppgjør og konstituering fra før valget. -/
theorem sti_fraFørValg {s : Tilstand} (k : Nat) (hk : 0 < k)
    (hv : s.storting.valg = .førValg) :
    Sti s [.avholdValg k, .gjennomførValgoppgjør, .konstituerStortinget]
      (konstituertStorting s) :=
  Sti.steg (steg_avholdValg k hv)
    (Sti.steg (steg_gjennomførValgoppgjør rfl hk)
      (sti_enkelt (steg_konstituerStortinget rfl)))

/-- §§ 57, 59, 67, 68: oppgjør og konstituering når stemmene er avgitt og
    minst ett parti kvalifiserer til utjevning (funn 145 utelukket). -/
theorem sti_fraStemmerAvgitt {s : Tilstand} {k : Nat}
    (hv : s.storting.valg = .stemmerAvgitt k) (hk : 0 < k) :
    Sti s [.gjennomførValgoppgjør, .konstituerStortinget] (konstituertStorting s) :=
  Sti.steg (steg_gjennomførValgoppgjør hv hk) (sti_enkelt (steg_konstituerStortinget rfl))

/-- §§ 67, 68: konstituering etter fullført oppgjør med 169 mandater. -/
theorem sti_fraOppgjort {s : Tilstand} (hv : s.storting.valg = .oppgjort 169) :
    Sti s [.konstituerStortinget] (konstituertStorting s) :=
  sti_enkelt (steg_konstituerStortinget hv)

/-- Tilstander der Stortinget kan konstitueres eller samles igjen. Utelukker
    funn 145 (`stemmerAvgitt 0`) og et oppgjør med feil mandattall. -/
def StortingGjenopprettbar (s : Tilstand) : Prop :=
  s.storting.valg = .førValg ∨
  (∃ k, s.storting.valg = .stemmerAvgitt k ∧ 0 < k) ∨
  s.storting.valg = .oppgjort 169 ∨
  (s.storting.valg = .konstituert ∧
    (s.storting.samlet = true ∨ s.storting.sesjonAvsluttet = true ∨
      (s.konge.myndig = false ∧ s.konge.innkaltStorting = false)))

/-- Den kanoniske stien til et konstituert og samlet Storting. -/
def stortingsSti (s : Tilstand) : List Handling :=
  match s.storting.valg with
  | .førValg => [.avholdValg 1, .gjennomførValgoppgjør, .konstituerStortinget]
  | .stemmerAvgitt _ => [.gjennomførValgoppgjør, .konstituerStortinget]
  | .oppgjort _ => [.konstituerStortinget]
  | .konstituert =>
    if s.storting.samlet then []
    else if s.storting.sesjonAvsluttet then [.gåTilNesteStorting]
    else [.innkallStortingetVedDød false]

/-- Rammelemma for Stortinget: stien når et konstituert Storting og rører verken
    regjeringen, domstolene eller dagstelleren. -/
theorem sti_storting (s : Tilstand) (h : StortingGjenopprettbar s) :
    ∃ s', Sti s (stortingsSti s) s' ∧ s'.storting.erKonstituert = true ∧
      s'.regjering = s.regjering ∧ s'.domstol = s.domstol ∧ s'.tid.dag = s.tid.dag := by
  rcases h with hv | ⟨k, hv, hk⟩ | hv | ⟨hv, hS | hA | ⟨hM, hI⟩⟩
  · have hl : stortingsSti s = [.avholdValg 1, .gjennomførValgoppgjør, .konstituerStortinget] := by
      simp [stortingsSti, hv]
    rw [hl]
    exact ⟨_, sti_fraFørValg 1 (by decide) hv, rfl, rfl, rfl, rfl⟩
  · have hl : stortingsSti s = [.gjennomførValgoppgjør, .konstituerStortinget] := by
      simp [stortingsSti, hv]
    rw [hl]
    exact ⟨_, sti_fraStemmerAvgitt hv hk, rfl, rfl, rfl, rfl⟩
  · have hl : stortingsSti s = [.konstituerStortinget] := by
      simp [stortingsSti, hv]
    rw [hl]
    exact ⟨_, sti_fraOppgjort hv, rfl, rfl, rfl, rfl⟩
  · have hl : stortingsSti s = [] := by
      simp [stortingsSti, hv, hS]
    rw [hl]
    refine ⟨s, Sti.tom s, ?_, rfl, rfl, rfl⟩
    simp [StortingTilstand.erKonstituert, hv, hS]
  · cases hS : s.storting.samlet with
    | true =>
      have hl : stortingsSti s = [] := by
        simp [stortingsSti, hv, hS]
      rw [hl]
      refine ⟨s, Sti.tom s, ?_, rfl, rfl, rfl⟩
      simp [StortingTilstand.erKonstituert, hv, hS]
    | false =>
      have hl : stortingsSti s = [.gåTilNesteStorting] := by
        simp [stortingsSti, hv, hS, hA]
      rw [hl]
      refine ⟨_, sti_enkelt (steg_gåTilNesteStorting hv hA), ?_, rfl, rfl, rfl⟩
      simp [StortingTilstand.erKonstituert, hv]
  · cases hS : s.storting.samlet with
    | true =>
      have hl : stortingsSti s = [] := by
        simp [stortingsSti, hv, hS]
      rw [hl]
      refine ⟨s, Sti.tom s, ?_, rfl, rfl, rfl⟩
      simp [StortingTilstand.erKonstituert, hv, hS]
    | false =>
      cases hA : s.storting.sesjonAvsluttet with
      | true =>
        have hl : stortingsSti s = [.gåTilNesteStorting] := by
          simp [stortingsSti, hv, hS, hA]
        rw [hl]
        refine ⟨_, sti_enkelt (steg_gåTilNesteStorting hv hA), ?_, rfl, rfl, rfl⟩
        simp [StortingTilstand.erKonstituert, hv]
      | false =>
        have hl : stortingsSti s = [.innkallStortingetVedDød false] := by
          simp [stortingsSti, hv, hS, hA]
        rw [hl]
        refine ⟨_, sti_enkelt (steg_innkallVedDød false hM hI (Or.inl rfl)), ?_, rfl, rfl, rfl⟩
        simp [StortingTilstand.erKonstituert, hv]

/-- **Livlighet for Stortinget (§§ 54, 57, 59, 67, 68, 39, 46).** Fra før valget, etter
    avgitte stemmer med minst ett kvalifisert parti, etter oppgjør med 169 mandater,
    eller fra et konstituert Storting som er samlet, har avsluttet sesjonen eller
    kan innkalles ved tronledighet, finnes en lovlig sti til et konstituert Storting. -/
theorem livlighetValgTilStorting (s : Tilstand) (h : StortingGjenopprettbar s) :
    KanNå s (fun s' => s'.storting.erKonstituert = true) := by
  obtain ⟨s', hSti, hK, -⟩ := sti_storting s h
  exact kanNå_av_sti hSti hK

/-! ## 2. Fungerende regjering (§§ 12, 15, 27, 29) -/

/-- § 12: et nytt ordinært statsråd med `antall` medlemmer, alle til stede. -/
def nyttStatsråd (antall : Nat) : RegjeringsTilstand :=
  { ordinære := antall
    statsministre := 1
    møtt := antall
    lovligForfall := true
    statsministerTilStede := true
    mistillit := .ingen
    avskjedSøkt := false
    fratrådt := false }

theorem nyttStatsråd_fungerende {antall : Nat} (h : 8 ≤ antall) :
    (nyttStatsråd antall).fungerende = true := by
  simp [nyttStatsråd, RegjeringsTilstand.fungerende, RegjeringsTilstand.gyldigStørrelse,
    RegjeringsTilstand.beslutningsdyktig, RegjeringsTilstand.rammetAvMistillit]
  omega

theorem steg_konstituerStatsråder {s : Tilstand} {tillegg : Nat}
    (hG : s.regjering.gyldigStørrelse = true) (hF : s.regjering.lovligForfall = true)
    (hT : 0 < tillegg) (hM : s.regjering.møtt + tillegg ≤ s.regjering.ordinære)
    (hR : s.regjering.fratrådt = false) :
    lovligSteg s (.konstituerStatsråder tillegg)
      { s with regjering := { s.regjering with møtt := s.regjering.møtt + tillegg } } := by
  simp [lovligSteg, utførSteg, hG, hF, hT, hM, hR]

theorem steg_søkAvskjed {s : Tilstand} (hM : s.regjering.rammetAvMistillit = true)
    (hA : s.regjering.avskjedSøkt = false) (hR : s.regjering.fratrådt = false) :
    lovligSteg s .søkAvskjed
      { s with regjering := { s.regjering with avskjedSøkt := true } } := by
  simp [lovligSteg, utførSteg, hM, hA, hR]

theorem steg_innvilgAvskjed {s : Tilstand} (hM : s.regjering.rammetAvMistillit = true)
    (hA : s.regjering.avskjedSøkt = true) (hR : s.regjering.fratrådt = false) :
    lovligSteg s .innvilgAvskjed
      { s with regjering := { s.regjering with fratrådt := true } } := by
  simp [lovligSteg, utførSteg, hM, hA, hR]

theorem steg_utnevnNyttStatsråd {s : Tilstand} {antall : Nat}
    (hR : s.regjering.fratrådt = true) (hA : 8 ≤ antall) :
    lovligSteg s (.utnevnNyttStatsråd antall) { s with regjering := nyttStatsråd antall } := by
  simp [lovligSteg, utførSteg, hR, hA, nyttStatsråd]

/-- Regjeringer som kan gjøres fungerende: allerede fungerende, fratrådt, rammet av
    mistillit, eller med gyldig størrelse og lovlig forfall innenfor medlemstallet. -/
def RegjeringGjenopprettbar (r : RegjeringsTilstand) : Prop :=
  r.fungerende = true ∨ r.fratrådt = true ∨ r.rammetAvMistillit = true ∨
  (r.gyldigStørrelse = true ∧ r.lovligForfall = true ∧ r.møtt ≤ r.ordinære)

/-- Den kanoniske stien til en fungerende regjering. -/
def regjeringsSti (r : RegjeringsTilstand) : List Handling :=
  if r.fratrådt then [.utnevnNyttStatsråd 8]
  else if r.rammetAvMistillit then
    if r.avskjedSøkt then [.innvilgAvskjed, .utnevnNyttStatsråd 8]
    else [.søkAvskjed, .innvilgAvskjed, .utnevnNyttStatsråd 8]
  else if r.beslutningsdyktig then []
  else [.konstituerStatsråder r.manglerTilBeslutning]

/-- Regjeringen etter `regjeringsSti`. -/
def gjenopprettetRegjering (r : RegjeringsTilstand) : RegjeringsTilstand :=
  if r.fratrådt || r.rammetAvMistillit then nyttStatsråd 8
  else if r.beslutningsdyktig then r
  else { r with møtt := r.møtt + r.manglerTilBeslutning }

/-- § 29: konstituering av `manglerTilBeslutning` medlemmer gir beslutningsdyktighet. -/
theorem konstituering_gir_flertall {r : RegjeringsTilstand}
    (hG : r.gyldigStørrelse = true) (hle : r.møtt ≤ r.ordinære)
    (hB : r.beslutningsdyktig = false) :
    0 < r.manglerTilBeslutning ∧ r.møtt + r.manglerTilBeslutning ≤ r.ordinære ∧
      ({ r with møtt := r.møtt + r.manglerTilBeslutning }).beslutningsdyktig = true := by
  simp [RegjeringsTilstand.gyldigStørrelse] at hG
  simp [RegjeringsTilstand.beslutningsdyktig] at hB ⊢
  have hB' : r.ordinære ≥ 2 * r.møtt := by
    by_cases h : r.ordinære < 2 * r.møtt
    · exact absurd hle (by have := hB h; omega)
    · omega
  simp only [RegjeringsTilstand.manglerTilBeslutning]
  omega

/-- Rammelemma for regjeringen: stien endrer bare `regjering`. -/
theorem sti_regjering (t : Tilstand) (h : RegjeringGjenopprettbar t.regjering) :
    Sti t (regjeringsSti t.regjering)
      { t with regjering := gjenopprettetRegjering t.regjering } := by
  cases hF : t.regjering.fratrådt with
  | true =>
    have hl : regjeringsSti t.regjering = [.utnevnNyttStatsråd 8] := by
      simp [regjeringsSti, hF]
    have hr : gjenopprettetRegjering t.regjering = nyttStatsråd 8 := by
      simp [gjenopprettetRegjering, hF]
    rw [hl, hr]
    exact sti_enkelt (steg_utnevnNyttStatsråd hF (by decide))
  | false =>
    cases hM : t.regjering.rammetAvMistillit with
    | true =>
      have hr : gjenopprettetRegjering t.regjering = nyttStatsråd 8 := by
        simp [gjenopprettetRegjering, hF, hM]
      rw [hr]
      cases hA : t.regjering.avskjedSøkt with
      | true =>
        have hl : regjeringsSti t.regjering = [.innvilgAvskjed, .utnevnNyttStatsråd 8] := by
          simp [regjeringsSti, hF, hM, hA]
        rw [hl]
        exact Sti.steg (steg_innvilgAvskjed hM hA hF)
          (sti_enkelt (steg_utnevnNyttStatsråd rfl (by decide)))
      | false =>
        have hl : regjeringsSti t.regjering =
            [.søkAvskjed, .innvilgAvskjed, .utnevnNyttStatsråd 8] := by
          simp [regjeringsSti, hF, hM, hA]
        rw [hl]
        exact Sti.steg (steg_søkAvskjed hM hA hF)
          (Sti.steg (steg_innvilgAvskjed hM rfl hF)
            (sti_enkelt (steg_utnevnNyttStatsråd rfl (by decide))))
    | false =>
      cases hB : t.regjering.beslutningsdyktig with
      | true =>
        have hl : regjeringsSti t.regjering = [] := by
          simp [regjeringsSti, hF, hM, hB]
        have hr : gjenopprettetRegjering t.regjering = t.regjering := by
          simp [gjenopprettetRegjering, hF, hM, hB]
        rw [hl, hr]
        exact Sti.tom _
      | false =>
        have hl : regjeringsSti t.regjering =
            [.konstituerStatsråder t.regjering.manglerTilBeslutning] := by
          simp [regjeringsSti, hF, hM, hB]
        have hr : gjenopprettetRegjering t.regjering =
            { t.regjering with møtt := t.regjering.møtt + t.regjering.manglerTilBeslutning } := by
          simp [gjenopprettetRegjering, hF, hM, hB]
        rw [hl, hr]
        rcases h with hFu | hFr | hMi | ⟨hG, hLF, hle⟩
        · simp [RegjeringsTilstand.fungerende, hB] at hFu
        · rw [hF] at hFr; cases hFr
        · rw [hM] at hMi; cases hMi
        · obtain ⟨hT, hMøtt, -⟩ := konstituering_gir_flertall hG hle hB
          exact sti_enkelt (steg_konstituerStatsråder hG hLF hT hMøtt hF)

/-- Regjeringen etter `regjeringsSti` er fungerende. -/
theorem gjenopprettet_fungerende {r : RegjeringsTilstand} (h : RegjeringGjenopprettbar r) :
    (gjenopprettetRegjering r).fungerende = true := by
  cases hF : r.fratrådt with
  | true =>
    simp only [gjenopprettetRegjering, hF, Bool.true_or, ite_true]
    exact nyttStatsråd_fungerende (by decide)
  | false =>
    cases hM : r.rammetAvMistillit with
    | true =>
      simp only [gjenopprettetRegjering, hF, hM, Bool.or_true, ite_true]
      exact nyttStatsråd_fungerende (by decide)
    | false =>
      cases hB : r.beslutningsdyktig with
      | true =>
        rcases h with hFu | hFr | hMi | ⟨hG, -, -⟩
        · simpa [gjenopprettetRegjering, hF, hM, hB] using hFu
        · rw [hF] at hFr; cases hFr
        · rw [hM] at hMi; cases hMi
        · simp [gjenopprettetRegjering, hF, hM, hB, RegjeringsTilstand.fungerende, hG]
      | false =>
        rcases h with hFu | hFr | hMi | ⟨hG, -, hle⟩
        · simp [RegjeringsTilstand.fungerende, hB] at hFu
        · rw [hF] at hFr; cases hFr
        · rw [hM] at hMi; cases hMi
        · obtain ⟨-, -, hNy⟩ := konstituering_gir_flertall hG hle hB
          have hl : gjenopprettetRegjering r =
              { r with møtt := r.møtt + r.manglerTilBeslutning } := by
            simp [gjenopprettetRegjering, hF, hM, hB]
          rw [hl]
          unfold RegjeringsTilstand.fungerende
          rw [hNy]
          show (r.gyldigStørrelse && true && !r.fratrådt && !r.rammetAvMistillit) = true
          rw [hG, hF, hM]
          rfl

/-- **§§ 12, 27, 29: konstituering ved lovlig forfall.** En regjering med gyldig størrelse,
    lovlig forfall og uten mistillit eller fratreden er enten allerede beslutningsdyktig,
    eller blir det ved `[.konstituerStatsråder r.manglerTilBeslutning]`. Det er samme
    regjering etterpå: bare oppmøtet (`møtt`) kan ha endret seg. -/
theorem livlighetKonstituering (s : Tilstand)
    (hG : s.regjering.gyldigStørrelse = true) (hF : s.regjering.lovligForfall = true)
    (hle : s.regjering.møtt ≤ s.regjering.ordinære) (hR : s.regjering.fratrådt = false)
    (hM : s.regjering.mistillit = .ingen) :
    KanNå s (fun s' => s'.regjering.fungerende = true ∧
      s'.regjering = { s.regjering with møtt := s'.regjering.møtt }) := by
  have hGj : RegjeringGjenopprettbar s.regjering := Or.inr (Or.inr (Or.inr ⟨hG, hF, hle⟩))
  have hRa : s.regjering.rammetAvMistillit = false := by
    simp [RegjeringsTilstand.rammetAvMistillit, hM]
  refine kanNå_av_sti (sti_regjering s hGj) ⟨gjenopprettet_fungerende hGj, ?_⟩
  show gjenopprettetRegjering s.regjering =
    { s.regjering with møtt := (gjenopprettetRegjering s.regjering).møtt }
  cases hB : s.regjering.beslutningsdyktig with
  | true =>
    have hl : gjenopprettetRegjering s.regjering = s.regjering := by
      simp [gjenopprettetRegjering, hR, hRa, hB]
    rw [hl]
  | false =>
    have hl : gjenopprettetRegjering s.regjering =
        { s.regjering with møtt := s.regjering.møtt + s.regjering.manglerTilBeslutning } := by
      simp [gjenopprettetRegjering, hR, hRa, hB]
    rw [hl]

/-- Den eksplisitte konstitueringsstien når regjeringen ikke er beslutningsdyktig. -/
theorem sti_konstituering (s : Tilstand)
    (hG : s.regjering.gyldigStørrelse = true) (hF : s.regjering.lovligForfall = true)
    (hle : s.regjering.møtt ≤ s.regjering.ordinære) (hR : s.regjering.fratrådt = false)
    (hB : s.regjering.beslutningsdyktig = false) :
    ∃ s', Sti s [.konstituerStatsråder s.regjering.manglerTilBeslutning] s' ∧
      s'.regjering.beslutningsdyktig = true := by
  obtain ⟨hT, hMøtt, hNy⟩ := konstituering_gir_flertall hG hle hB
  exact ⟨_, sti_enkelt (steg_konstituerStatsråder hG hF hT hMøtt hR), hNy⟩

/-- § 15 første ledd og § 12: den eksplisitte kjeden etter mistillit. -/
theorem sti_etterMistillit (s : Tilstand) (hM : s.regjering.rammetAvMistillit = true)
    (hA : s.regjering.avskjedSøkt = false) (hR : s.regjering.fratrådt = false) :
    Sti s [.søkAvskjed, .innvilgAvskjed, .utnevnNyttStatsråd 8]
      { s with regjering := nyttStatsråd 8 } :=
  Sti.steg (steg_søkAvskjed hM hA hR)
    (Sti.steg (steg_innvilgAvskjed hM rfl hR)
      (sti_enkelt (steg_utnevnNyttStatsråd rfl (by decide))))

/-- **§§ 15 og 12: regjering etter mistillit eller fratreden.** Kjeden
    `søkAvskjed → innvilgAvskjed → utnevnNyttStatsråd 8` (eller en hale av den)
    gir alltid en fungerende regjering. -/
theorem livlighetRegjeringEtterMistillit (s : Tilstand)
    (h : s.regjering.rammetAvMistillit = true ∨ s.regjering.fratrådt = true) :
    KanNå s (fun s' => s'.regjering.fungerende = true) := by
  have hGj : RegjeringGjenopprettbar s.regjering := by
    rcases h with h | h
    · exact Or.inr (Or.inr (Or.inl h))
    · exact Or.inr (Or.inl h)
  exact kanNå_av_sti (sti_regjering s hGj) (gjenopprettet_fungerende hGj)

/-- **Samlet regjeringslivlighet (§§ 12, 15, 27, 29).** Enhver regjering som er
    underbemannet med lovlig forfall, rammet av mistillit, fratrådt eller allerede
    fungerende, kan gjøres fungerende med en lovlig sti som bare endrer regjeringen. -/
theorem livlighetFungerendeRegjering (s : Tilstand) (h : RegjeringGjenopprettbar s.regjering) :
    KanNå s (fun s' => s'.regjering.fungerende = true ∧ s'.storting = s.storting ∧
      s'.lov = s.lov ∧ s'.domstol = s.domstol ∧ s'.tid = s.tid ∧ s'.konge = s.konge) :=
  kanNå_av_sti (sti_regjering s h) ⟨gjenopprettet_fungerende h, rfl, rfl, rfl, rfl, rfl⟩

/-! ## 3. Lovgang og sanksjon på tvers av paragrafer (§§ 76–81, 12, 15, 27, 29, 31) -/

/-- Lovsaker som kan føres frem til sanksjon i en åpen sesjon. -/
def LovKanSanksjoneres (l : LovStatus) : Prop :=
  l = .ingenSak ∨ l = .foreslått true ∨ (∃ d, l = .førsteVedtak d ∧ 3 ≤ d) ∨ (∃ u, l = .forelagt u)

/-- Den kanoniske lovgangen fra lovsakens nåværende fase til sanksjon (§§ 76–78). -/
def lovsti : LovStatus → List Handling
  | .ingenSak =>
    [.fremLovforslag true, .vedtaLovFørsteGang 3, .foreleggLov false, .sanksjonerLov true false]
  | .foreslått _ => [.vedtaLovFørsteGang 3, .foreleggLov false, .sanksjonerLov true false]
  | .førsteVedtak _ => [.foreleggLov false, .sanksjonerLov true false]
  | .forelagt _ => [.sanksjonerLov true false]
  | _ => []

/-- En fungerende regjering oppfyller hvert regjeringsvilkår for sanksjon (§§ 12, 15, 27, 31). -/
theorem fungerende_vilkår {r : RegjeringsTilstand} (h : r.fungerende = true) :
    r.gyldigStørrelse = true ∧ r.beslutningsdyktig = true ∧ r.fratrådt = false ∧
      r.rammetAvMistillit = false := by
  simp only [RegjeringsTilstand.fungerende, Bool.and_eq_true, Bool.not_eq_true'] at h
  exact ⟨h.1.1.1, h.1.1.2, h.1.2, h.2⟩

/-- Rammelemma for lovgangen: stien endrer bare `lov`. -/
theorem sti_lov (t : Tilstand) (hK : t.storting.erKonstituert = true)
    (hA : t.storting.sesjonAvsluttet = false) (hR : t.regjering.fungerende = true)
    (hL : LovKanSanksjoneres t.lov) :
    Sti t (lovsti t.lov) { t with lov := .lovMedSanksjon } := by
  obtain ⟨hG, hB, hF, hM⟩ := fungerende_vilkår hR
  rw [← utførSti_eq_some_iff]
  rcases hL with hl | hl | ⟨d, hl, hd⟩ | ⟨u, hl⟩
  · simp [hl, lovsti, utførSti, utførSteg, hK, hA, hG, hB, hF, hM]
  · simp [hl, lovsti, utførSti, utførSteg, hK, hA, hG, hB, hF, hM]
  · simp [hl, lovsti, utførSti, utførSteg, hK, hA, hG, hB, hF, hM, hd]
  · simp [hl, lovsti, utførSti, utførSteg, hA, hG, hB, hF, hM]

/-- Den samlede kryssparagraf-stien: først gjenopprettes regjeringen (§§ 12, 15, 27, 29),
    deretter føres lovsaken frem til sanksjon med riktig kontrasignatur (§§ 76–78, 31). -/
theorem sti_lovTilSanksjon (s : Tilstand) (hK : s.storting.erKonstituert = true)
    (hA : s.storting.sesjonAvsluttet = false) (hL : LovKanSanksjoneres s.lov)
    (hR : RegjeringGjenopprettbar s.regjering) :
    Sti s (regjeringsSti s.regjering ++ lovsti s.lov)
      { s with regjering := gjenopprettetRegjering s.regjering, lov := .lovMedSanksjon } :=
  Sti.append (sti_regjering s hR)
    (sti_lov { s with regjering := gjenopprettetRegjering s.regjering } hK hA
      (gjenopprettet_fungerende hR) hL)

/-- **Lov til sanksjon (§§ 76–81, 12, 15, 27, 29, 31).** Fra et konstituert Storting i åpen
    sesjon, med en lovsak som kan føres videre og en regjering som kan gjenopprettes,
    finnes en lovlig sti til en sanksjonert lov. Er regjeringen rammet av mistillit eller
    ikke beslutningsdyktig, går stien først gjennom ny eller konstituert regjering. -/
theorem livlighetLovTilSanksjon (s : Tilstand) (hK : s.storting.erKonstituert = true)
    (hA : s.storting.sesjonAvsluttet = false) (hL : LovKanSanksjoneres s.lov)
    (hR : RegjeringGjenopprettbar s.regjering) :
    KanNå s (fun s' => s'.lov = .lovMedSanksjon ∧ s'.regjering.fungerende = true) :=
  kanNå_av_sti (sti_lovTilSanksjon s hK hA hL hR) ⟨rfl, gjenopprettet_fungerende hR⟩

/-- § 15 og § 31: en gyldig og beslutningsdyktig regjering som er rammet av mistillit,
    men ikke har fratrådt, kan likevel sanksjonere som nødvendig forretning. -/
theorem sanksjonSomNødvendigForretning (s : Tilstand) {u : Bool} (hl : s.lov = .forelagt u)
    (hA : s.storting.sesjonAvsluttet = false) (hG : s.regjering.gyldigStørrelse = true)
    (hB : s.regjering.beslutningsdyktig = true) (hF : s.regjering.fratrådt = false) :
    Sti s [.sanksjonerLov true true] { s with lov := .lovMedSanksjon } :=
  sti_enkelt (by simp [lovligSteg, utførSteg, hl, hA, hG, hB, hF])

/-- §§ 79 og 80: sesjonsslutt avgjør en forelagt eller returnert lovsak. -/
theorem sti_lovTilAvslutning (s : Tilstand) {u : Bool} (hK : s.storting.erKonstituert = true)
    (hA : s.storting.sesjonAvsluttet = false)
    (hL : s.lov = .forelagt u ∨ s.lov = .returnert u) :
    Sti s [.avsluttSesjon]
      { s with
        storting := { s.storting with sesjonAvsluttet := true }
        lov := if u then .lovUtenSanksjon79 else .forkastet } := by
  apply sti_enkelt
  rcases hL with hl | hl <;> cases u <;> simp [lovligSteg, utførSteg, hK, hA, hl]

/-- **Lov til avslutning (§§ 78–80).** En forelagt eller returnert lovsak blir alltid
    avsluttet ved sesjonsslutt, uansett regjeringens tilstand. Med § 79-unntaket blir
    den lov uten sanksjon. -/
theorem livlighetLovTilAvslutning (s : Tilstand) {u : Bool}
    (hK : s.storting.erKonstituert = true) (hA : s.storting.sesjonAvsluttet = false)
    (hL : s.lov = .forelagt u ∨ s.lov = .returnert u) :
    KanNå s (fun s' => s'.lov.erAvsluttet = true ∧ (u = true → s'.lov = .lovUtenSanksjon79) ∧
      s'.regjering = s.regjering) := by
  refine kanNå_av_sti (sti_lovTilAvslutning s hK hA hL) ⟨?_, ?_, rfl⟩
  · cases u <;> rfl
  · intro hu
    subst hu
    rfl

/-! ## 4. Domstolsavgjørelse innen rimelig tid (§§ 90, 95) -/

/-- `n` dager frem i tid. -/
def nesteDager (n : Nat) : List Handling :=
  List.replicate n .gåTilNesteDag

/-- Tilstanden etter `n` dager: dagstelleren og eventuelt § 46-telleren øker. -/
def etterDager (s : Tilstand) (n : Nat) : Tilstand :=
  { s with
    tid := { s.tid with dag := s.tid.dag + n }
    konge :=
      if !s.konge.myndig && !s.konge.innkaltStorting then
        { s.konge with dagerSidenDød := s.konge.dagerSidenDød + n }
      else s.konge }

theorem steg_gåTilNesteDag {s : Tilstand}
    (h : ∀ f, s.domstol.aktivSak = .pågående f → s.tid.dag < f) :
    lovligSteg s .gåTilNesteDag (etterDager s 1) := by
  have hk : kanGåTilNesteDag s = true := by
    unfold kanGåTilNesteDag
    cases hA : s.domstol.aktivSak with
    | ingenSak => rfl
    | pågående f => simpa using h f hA
    | avgjortITide => rfl
  simp only [lovligSteg, utførSteg, hk, ↓reduceIte]
  rfl

theorem etterDager_null (s : Tilstand) : etterDager s 0 = s := by
  unfold etterDager
  split <;> rfl

theorem etterDager_etterDager (s : Tilstand) (n : Nat) :
    etterDager (etterDager s 1) n = etterDager s (n + 1) := by
  cases hM : s.konge.myndig <;> cases hI : s.konge.innkaltStorting <;>
    simp [etterDager, hM, hI, Nat.add_assoc, Nat.add_comm 1 n]

/-- Generell form: så lenge ingen aktiv § 95-frist passeres, går `nesteDager n` frem `n` dager. -/
theorem sti_nesteDager_generelt (n : Nat) : ∀ (s : Tilstand),
    (∀ f, s.domstol.aktivSak = .pågående f → s.tid.dag + n ≤ f) →
    Sti s (nesteDager n) (etterDager s n) := by
  induction n with
  | zero =>
    intro s _
    rw [etterDager_null]
    exact Sti.tom s
  | succ n ih =>
    intro s h
    have h1 : lovligSteg s .gåTilNesteDag (etterDager s 1) :=
      steg_gåTilNesteDag (fun f hf => by have := h f hf; omega)
    have h2 : Sti (etterDager s 1) (nesteDager n) (etterDager (etterDager s 1) n) :=
      ih (etterDager s 1) (fun f hf => by
        have := h f hf
        show s.tid.dag + 1 + n ≤ f
        omega)
    rw [etterDager_etterDager] at h2
    exact Sti.steg h1 h2

/-- **§ 95: `nesteDager n` flytter klokken nøyaktig `n` dager** når en pågående sak har
    frist minst `n` dager frem. Domstolstilstanden er uendret. -/
theorem sti_nesteDager {s : Tilstand} {frist n : Nat}
    (hA : s.domstol.aktivSak = .pågående frist) (hn : s.tid.dag + n ≤ frist) :
    Sti s (nesteDager n) (etterDager s n) ∧ (etterDager s n).tid.dag = s.tid.dag + n ∧
      (etterDager s n).domstol = s.domstol :=
  ⟨sti_nesteDager_generelt n s (fun f hf => by rw [hA] at hf; cases hf; exact hn), rfl, rfl⟩

theorem steg_utnevnDommer {s : Tilstand} {r : Nat} (hK : s.domstol.innstillingKlar = some r)
    (hr : r ≤ s.tid.dag) :
    lovligSteg s .utnevnDommer
      { s with domstol := { s.domstol with ledigeDommere := s.domstol.ledigeDommere + 1 } } := by
  simp [lovligSteg, utførSteg, hK, hr]

theorem steg_avgjørSak {s : Tilstand} {frist : Nat} (hA : s.domstol.aktivSak = .pågående frist)
    (hL : 0 < s.domstol.ledigeDommere) (hd : s.tid.dag ≤ frist) :
    lovligSteg s .avgjørSak
      { s with domstol := { s.domstol with aktivSak := .avgjortITide } } := by
  simp [lovligSteg, utførSteg, hA, hL, hd]

/-- En aktiv sak kan avgjøres i tide: fristen er ikke passert, og enten finnes en ledig
    dommer, eller en innstilling blir klar innen fristen (funn 137 løst). -/
def DomstolLøsbar (d : DomstolTilstand) (dag : Nat) : Prop :=
  ∀ frist, d.aktivSak = .pågående frist →
    dag ≤ frist ∧ (0 < d.ledigeDommere ∨ ∃ r, d.innstillingKlar = some r ∧ r ≤ frist)

/-- Ingen sak står uavgjort for domstolene. -/
def SakAvklart (s : Tilstand) : Prop :=
  ∀ f, s.domstol.aktivSak ≠ .pågående f

/-- Den kanoniske stien til avgjørelse: dom straks, eller vent på innstillingen,
    utnevn dommer og døm (§§ 90, 95). -/
def domstolsSti (d : DomstolTilstand) (dag : Nat) : List Handling :=
  match d.aktivSak with
  | .pågående _ =>
    if 0 < d.ledigeDommere then [.avgjørSak]
    else
      match d.innstillingKlar with
      | some r => nesteDager (r - dag) ++ [.utnevnDommer, .avgjørSak]
      | none => []
  | _ => []

/-- Rammelemma for domstolene: stien endrer verken Storting, regjering eller lovsak. -/
theorem sti_domstol (s : Tilstand) (h : DomstolLøsbar s.domstol s.tid.dag) :
    ∃ s', Sti s (domstolsSti s.domstol s.tid.dag) s' ∧ SakAvklart s' ∧
      s'.storting = s.storting ∧ s'.regjering = s.regjering ∧ s'.lov = s.lov ∧
      (∀ f, s.domstol.aktivSak = .pågående f → s'.domstol.aktivSak = .avgjortITide) := by
  cases hA : s.domstol.aktivSak with
  | ingenSak =>
    have hl : domstolsSti s.domstol s.tid.dag = [] := by simp [domstolsSti, hA]
    rw [hl]
    refine ⟨s, Sti.tom s, ?_, rfl, rfl, rfl, ?_⟩
    · intro f hf
      rw [hA] at hf
      cases hf
    · intro f hf
      cases hf
  | avgjortITide =>
    have hl : domstolsSti s.domstol s.tid.dag = [] := by simp [domstolsSti, hA]
    rw [hl]
    refine ⟨s, Sti.tom s, ?_, rfl, rfl, rfl, ?_⟩
    · intro f hf
      rw [hA] at hf
      cases hf
    · intro f hf
      cases hf
  | pågående frist =>
    obtain ⟨hd, hDom⟩ := h frist hA
    by_cases hL : 0 < s.domstol.ledigeDommere
    · have hl : domstolsSti s.domstol s.tid.dag = [.avgjørSak] := by
        simp [domstolsSti, hA, hL]
      rw [hl]
      refine ⟨_, sti_enkelt (steg_avgjørSak hA hL hd), ?_, rfl, rfl, rfl, fun _ _ => rfl⟩
      intro f hf
      cases hf
    · obtain ⟨r, hK, hr⟩ : ∃ r, s.domstol.innstillingKlar = some r ∧ r ≤ frist := by
        rcases hDom with hL' | hR
        · exact absurd hL' hL
        · exact hR
      have hl : domstolsSti s.domstol s.tid.dag =
          nesteDager (r - s.tid.dag) ++ [.utnevnDommer, .avgjørSak] := by
        simp [domstolsSti, hA, hL, hK]
      rw [hl]
      have h1 := (sti_nesteDager (n := r - s.tid.dag) hA (by omega)).1
      have h2 := steg_utnevnDommer (s := etterDager s (r - s.tid.dag)) (r := r) hK
        (show r ≤ s.tid.dag + (r - s.tid.dag) by omega)
      have h3 := steg_avgjørSak
        (s := { etterDager s (r - s.tid.dag) with
          domstol := { s.domstol with ledigeDommere := s.domstol.ledigeDommere + 1 } })
        hA (show 0 < s.domstol.ledigeDommere + 1 by omega)
        (show s.tid.dag + (r - s.tid.dag) ≤ frist by omega)
      refine ⟨_, Sti.append h1 (Sti.steg h2 (sti_enkelt h3)), ?_, rfl, rfl, rfl,
        fun _ _ => rfl⟩
      intro f hf
      cases hf

/-- **Domstolsavgjørelse innen rimelig tid (§§ 90, 95).** En pågående sak med frist som
    ikke er passert, og med ledig dommer eller en innstilling som blir klar innen fristen,
    kan avgjøres i tide. -/
theorem livlighetDomstol (s : Tilstand) {frist : Nat}
    (hA : s.domstol.aktivSak = .pågående frist) (hd : s.tid.dag ≤ frist)
    (hDom : 0 < s.domstol.ledigeDommere ∨
      ∃ r, s.domstol.innstillingKlar = some r ∧ r ≤ frist) :
    KanNå s (fun s' => s'.domstol.aktivSak = .avgjortITide) := by
  have h : DomstolLøsbar s.domstol s.tid.dag := by
    intro f hf
    rw [hA] at hf
    cases hf
    exact ⟨hd, hDom⟩
  obtain ⟨s', hSti, -, -, -, -, hAvg⟩ := sti_domstol s h
  exact kanNå_av_sti hSti (hAvg frist hA)

/-! ## 5. Utøvende myndighet, ed og innkalling (§§ 8, 9, 39, 40, 41, 44, 46) -/

/-- § 41 og § 39: en umyndig konge betyr at Statsrådet utøver kongemakten. -/
theorem aktivUtøver_umyndig {k : KongeTilstand} (h : k.myndig = false) :
    k.aktivUtøver = .statsrådet := by
  simp [KongeTilstand.aktivUtøver, h]

/-- Eden endrer ikke hvem som utøver kongemakten. -/
theorem aktivUtøver_etterEd (k : KongeTilstand) :
    ({ k with edAvlagt := true } : KongeTilstand).aktivUtøver = k.aktivUtøver :=
  rfl

/-- **§§ 3, 9, 40, 41, 44.** Kongemakten har alltid en av de fire grunnlovsbestemte
    utøverne, og en utøver som skylder ed kan avlegge den med `[.avleggEd]`. -/
theorem alltidAktivUtøver (s : Tilstand) :
    (s.konge.aktivUtøver = .kongen ∨ s.konge.aktivUtøver = .nærmesteArving ∨
      s.konge.aktivUtøver = .arvingensBarn ∨ s.konge.aktivUtøver = .statsrådet) ∧
    (s.konge.kreverEd = true →
      Sti s [.avleggEd] { s with konge := { s.konge with edAvlagt := true } } ∧
      ({ s.konge with edAvlagt := true } : KongeTilstand).kreverEd = false) := by
  refine ⟨?_, fun hE => ⟨sti_enkelt ?_, ?_⟩⟩
  · cases s.konge.aktivUtøver <;> simp
  · simp [lovligSteg, utførSteg, hE]
  · simp [KongeTilstand.kreverEd]

/-- Tilstanden etter innkalling ved tronledighet. -/
def innkaltTilstand (s : Tilstand) : Tilstand :=
  { s with
    konge := { s.konge with innkaltStorting := true }
    storting := { s.storting with samlet := true } }

/-- § 39: Statsrådet innkaller Stortinget straks. -/
theorem innkallingAvStatsrådet (s : Tilstand) (hM : s.konge.myndig = false)
    (hI : s.konge.innkaltStorting = false) :
    Sti s [.innkallStortingetVedDød false] (innkaltTilstand s) :=
  sti_enkelt (steg_innkallVedDød false hM hI (Or.inl rfl))

theorem etterDager_konge {s : Tilstand} {n : Nat} (hM : s.konge.myndig = false)
    (hI : s.konge.innkaltStorting = false) :
    (etterDager s n).konge = { s.konge with dagerSidenDød := s.konge.dagerSidenDød + n } := by
  simp [etterDager, hM, hI]

/-- § 46: har Statsrådet ikke innkalt Stortinget, gjør Høyesterett det etter fire uker. -/
theorem innkallingAvHøyesterett (s : Tilstand) (hM : s.konge.myndig = false)
    (hI : s.konge.innkaltStorting = false)
    (hFrist : ∀ f, s.domstol.aktivSak = .pågående f →
      s.tid.dag + (28 - s.konge.dagerSidenDød) ≤ f) :
    Sti s (nesteDager (28 - s.konge.dagerSidenDød) ++ [.innkallStortingetVedDød true])
      (innkaltTilstand (etterDager s (28 - s.konge.dagerSidenDød))) := by
  have h1 := sti_nesteDager_generelt _ s hFrist
  have hK := etterDager_konge (n := 28 - s.konge.dagerSidenDød) hM hI
  have hM' : (etterDager s (28 - s.konge.dagerSidenDød)).konge.myndig = false := by
    rw [hK]; exact hM
  have hI' : (etterDager s (28 - s.konge.dagerSidenDød)).konge.innkaltStorting = false := by
    rw [hK]; exact hI
  have hD : 28 ≤ (etterDager s (28 - s.konge.dagerSidenDød)).konge.dagerSidenDød := by
    rw [hK]
    show 28 ≤ s.konge.dagerSidenDød + (28 - s.konge.dagerSidenDød)
    omega
  exact Sti.append h1 (sti_enkelt (steg_innkallVedDød true hM' hI' (Or.inr hD)))

/-- **Innkalling ved tronledighet (§§ 39, 46).** Både Statsrådets umiddelbare innkalling og
    Høyesteretts innkalling etter fire uker (når ingen aktiv § 95-frist sperrer de dagene)
    gir et innkalt og samlet Storting. -/
theorem livlighetInnkallingVedDød (s : Tilstand) (hM : s.konge.myndig = false)
    (hI : s.konge.innkaltStorting = false) :
    KanNå s (fun s' => s'.konge.innkaltStorting = true ∧ s'.storting.samlet = true) ∧
    ((∀ f, s.domstol.aktivSak = .pågående f →
        s.tid.dag + (28 - s.konge.dagerSidenDød) ≤ f) →
      ∃ s', Sti s (nesteDager (28 - s.konge.dagerSidenDød) ++ [.innkallStortingetVedDød true]) s' ∧
        s'.konge.innkaltStorting = true ∧ s'.storting.samlet = true) :=
  ⟨kanNå_av_sti (innkallingAvStatsrådet s hM hI) ⟨rfl, rfl⟩,
    fun hFrist => ⟨_, innkallingAvHøyesterett s hM hI hFrist, rfl, rfl⟩⟩

/-! ## 6. Grunnlovsendring over to valgperioder (§§ 73, 121) -/

/-- `m` sesjonsskifter: avslutt sesjonen og åpne neste storting. -/
def sesjonsskifter : Nat → List Handling
  | 0 => []
  | m + 1 => .avsluttSesjon :: .gåTilNesteStorting :: sesjonsskifter m

/-- `m` storting frem i valgperiodene. -/
def nesteStortingGanger : Nat → Valgperiode → Valgperiode
  | 0, v => v
  | m + 1, v => nesteStortingGanger m v.nesteStorting

theorem steg_avsluttSesjon {s : Tilstand} (hK : s.storting.erKonstituert = true)
    (hA : s.storting.sesjonAvsluttet = false) :
    ∃ s', lovligSteg s .avsluttSesjon s' ∧
      s'.storting = { s.storting with sesjonAvsluttet := true } ∧ s'.tid = s.tid := by
  simp [lovligSteg, utførSteg, hK, hA]

theorem sti_sesjonsskifter (m : Nat) : ∀ (t : Tilstand),
    t.storting.valg = .konstituert → t.storting.samlet = true →
    t.storting.sesjonAvsluttet = false →
    ∃ t', Sti t (sesjonsskifter m) t' ∧ t'.storting.valg = .konstituert ∧
      t'.storting.samlet = true ∧ t'.storting.sesjonAvsluttet = false ∧
      t'.storting.grunnlovsforslagPeriode = t.storting.grunnlovsforslagPeriode ∧
      t'.tid.valgperiode = nesteStortingGanger m t.tid.valgperiode := by
  induction m with
  | zero =>
    intro t hv hs ha
    exact ⟨t, Sti.tom t, hv, hs, ha, rfl, rfl⟩
  | succ m ih =>
    intro t hv hs ha
    have hK : t.storting.erKonstituert = true := by
      simp [StortingTilstand.erKonstituert, hv, hs]
    obtain ⟨t1, h1, hS1, hT1⟩ := steg_avsluttSesjon hK ha
    have hv1 : t1.storting.valg = .konstituert := by rw [hS1]; exact hv
    have ha1 : t1.storting.sesjonAvsluttet = true := by rw [hS1]
    have h2 := steg_gåTilNesteStorting hv1 ha1
    obtain ⟨t', h3, hv', hs', ha', hg', hp'⟩ := ih
      { t1 with
        tid := t1.tid.nesteStorting
        storting := { t1.storting with samlet := true, sesjonAvsluttet := false }
        lov := if t1.lov.erAvsluttet then .ingenSak else t1.lov
        krise := { t1.krise with provisorisk17Aktiv := false } } hv1 rfl rfl
    refine ⟨t', Sti.steg h1 (Sti.steg h2 h3), hv', hs', ha', ?_, ?_⟩
    · rw [hg']
      show t1.storting.grunnlovsforslagPeriode = _
      rw [hS1]
    · rw [hp']
      show nesteStortingGanger m t1.tid.valgperiode.nesteStorting = _
      rw [hT1]
      rfl

theorem nesteStortingGanger_nestePeriode (p k : Nat) (hk : 1 ≤ k ∧ k ≤ 3) :
    nesteStortingGanger (5 - k) ⟨p, k⟩ = ⟨p + 1, 1⟩ := by
  obtain rfl | rfl | rfl : k = 1 ∨ k = 2 ∨ k = 3 := by omega
  all_goals rfl

theorem steg_fremGrunnlovsforslag {s : Tilstand} (hK : s.storting.erKonstituert = true)
    (hA : s.storting.sesjonAvsluttet = false)
    (hF : s.tid.valgperiode.innenGrunnlovsfrist = true)
    (hG : s.storting.grunnlovsforslagPeriode = none) :
    lovligSteg s .fremGrunnlovsforslag
      { s with
        storting := { s.storting with
          grunnlovsforslagPeriode := some s.tid.valgperiode.periode } } := by
  simp [lovligSteg, utførSteg, hK, hA, hF, hG]

theorem steg_vedtaGrunnlovsendring {s : Tilstand} {p tilStede ja : Nat}
    (hK : s.storting.erKonstituert = true) (hA : s.storting.sesjonAvsluttet = false)
    (hF : s.tid.valgperiode.innenGrunnlovsfrist = true)
    (hG : s.storting.grunnlovsforslagPeriode = some p)
    (hP : s.tid.valgperiode.periode = p + 1) (hT : grunnlovsTallkrav tilStede ja = true) :
    lovligSteg s (.vedtaGrunnlovsendring tilStede ja true)
      { s with storting := { s.storting with grunnlovsforslagPeriode := none } } := by
  simp [lovligSteg, utførSteg, hK, hA, hF, hG, hP, hT]

/-- Hele grunnlovsendringen: forslag, sesjonsskifter til 1. storting i neste periode,
    og vedtak med 113 til stede og 76 ja (§ 121 første og annet ledd, § 73). -/
def grunnlovsSti (k : Nat) : List Handling :=
  .fremGrunnlovsforslag :: sesjonsskifter (5 - k) ++ [.vedtaGrunnlovsendring 113 76 true]

/-- **Grunnlovsendring (§§ 73, 121).** Fra et konstituert Storting i åpen sesjon på
    1., 2. eller 3. storting i periode `p`, uten verserende forslag, finnes en eksplisitt
    lovlig sti: forslag, sesjonsskifter til 1. storting i periode `p + 1`, og vedtak med
    113 fremmøtte og 76 ja. Den åpne § 121-vurderingen («Grunnlovens ånd») er tatt inn
    som premisset `eksterneVilkår = true` i vedtakshandlingen. -/
theorem livlighetGrunnlovsendring (s : Tilstand) {p k : Nat}
    (hK : s.storting.erKonstituert = true) (hA : s.storting.sesjonAvsluttet = false)
    (hV : s.tid.valgperiode = ⟨p, k⟩) (hk : 1 ≤ k ∧ k ≤ 3)
    (hG : s.storting.grunnlovsforslagPeriode = none) :
    ∃ s₁ s', Sti s (.fremGrunnlovsforslag :: sesjonsskifter (5 - k)) s₁ ∧
      s₁.storting.grunnlovsforslagPeriode = some p ∧
      s₁.tid.valgperiode = ⟨p + 1, 1⟩ ∧
      lovligSteg s₁ (.vedtaGrunnlovsendring 113 76 true) s' ∧
      Sti s (grunnlovsSti k) s' ∧
      s'.storting.grunnlovsforslagPeriode = none ∧ s'.storting.erKonstituert = true ∧
      s'.tid.valgperiode = ⟨p + 1, 1⟩ := by
  have hF : s.tid.valgperiode.innenGrunnlovsfrist = true := by
    simpa [Valgperiode.innenGrunnlovsfrist, hV] using hk
  have hKv := hK
  simp only [StortingTilstand.erKonstituert, Bool.and_eq_true, beq_iff_eq] at hKv
  obtain ⟨hv, hs⟩ := hKv
  have h0 := steg_fremGrunnlovsforslag hK hA hF hG
  obtain ⟨s₁, h1, hv1, hs1, ha1, hg1, hp1⟩ := sti_sesjonsskifter (5 - k)
    { s with
      storting := { s.storting with
        grunnlovsforslagPeriode := some s.tid.valgperiode.periode } } hv hs hA
  have hg1' : s₁.storting.grunnlovsforslagPeriode = some p := by
    rw [hg1]
    show some s.tid.valgperiode.periode = some p
    rw [hV]
  have hp1' : s₁.tid.valgperiode = ⟨p + 1, 1⟩ := by
    rw [hp1]
    show nesteStortingGanger (5 - k) s.tid.valgperiode = _
    rw [hV]
    exact nesteStortingGanger_nestePeriode p k hk
  have hK1 : s₁.storting.erKonstituert = true := by
    simp [StortingTilstand.erKonstituert, hv1, hs1]
  have hF1 : s₁.tid.valgperiode.innenGrunnlovsfrist = true := by
    rw [hp1']
    rfl
  have hP1 : s₁.tid.valgperiode.periode = p + 1 := by
    rw [hp1']
  have h2 := steg_vedtaGrunnlovsendring (tilStede := 113) (ja := 76) hK1 ha1 hF1 hg1' hP1
    (by decide)
  have hSti1 : Sti s (.fremGrunnlovsforslag :: sesjonsskifter (5 - k)) s₁ := Sti.steg h0 h1
  refine ⟨s₁, _, hSti1, hg1', hp1', h2, Sti.append hSti1 (sti_enkelt h2), rfl, hK1, hp1'⟩

/-! ## 7. Samlet livlighet -/

/-- Rene forutsetninger: valget kan fullføres (ikke funn 145), regjeringen kan gjenopprettes,
    og en eventuell aktiv sak kan avgjøres i tide (funn 137 løst). -/
structure RenForutsetning (s : Tilstand) : Prop where
  storting : StortingGjenopprettbar s
  regjering : RegjeringGjenopprettbar s.regjering
  domstol : DomstolLøsbar s.domstol s.tid.dag

/-- Samlet mål: konstituert Storting, fungerende regjering og ingen uavgjort sak. -/
def SamletMål (s : Tilstand) : Prop :=
  s.storting.erKonstituert = true ∧ s.regjering.fungerende = true ∧ SakAvklart s

/-- Den samlede stien: Storting, deretter regjering, deretter domstol. -/
def samletSti (s : Tilstand) : List Handling :=
  stortingsSti s ++ regjeringsSti s.regjering ++ domstolsSti s.domstol s.tid.dag

/-- Den samlede stien er lovlig og når det samlede målet. Hver delsti bevarer
    resultatene til de foregående: Stortingsstien rører ikke regjering, domstol eller
    dagsteller; regjeringsstien endrer bare regjeringen; domstolsstien rører verken
    Storting eller regjering. -/
theorem sti_samlet (s : Tilstand) (h : RenForutsetning s) :
    ∃ s', Sti s (samletSti s) s' ∧ SamletMål s' := by
  obtain ⟨s1, h1, hK1, hR1, hD1, hT1⟩ := sti_storting s h.storting
  have hGj1 : RegjeringGjenopprettbar s1.regjering := by
    rw [hR1]
    exact h.regjering
  have h2 := sti_regjering s1 hGj1
  have hD2 : DomstolLøsbar s1.domstol s1.tid.dag := by
    rw [hD1, hT1]
    exact h.domstol
  obtain ⟨s3, h3, hAvk, hS3, hR3, -, -⟩ :=
    sti_domstol { s1 with regjering := gjenopprettetRegjering s1.regjering } hD2
  have hl : samletSti s =
      stortingsSti s ++ regjeringsSti s1.regjering ++ domstolsSti s1.domstol s1.tid.dag := by
    unfold samletSti
    rw [hR1, hD1, hT1]
  rw [hl]
  refine ⟨s3, Sti.append (Sti.append h1 h2) h3, ?_, ?_, hAvk⟩
  · rw [hS3]
    exact hK1
  · rw [hR3]
    exact gjenopprettet_fungerende hGj1

/-- **Samlet livlighetsteorem.** Fra enhver tilstand med rene forutsetninger finnes én
    lovlig handlingsrekke som gir et konstituert Storting, en fungerende regjering og
    ingen uavgjort sak for domstolene. -/
theorem samletLivlighet (s : Tilstand) (h : RenForutsetning s) : KanNå s SamletMål := by
  obtain ⟨s', hSti, hMål⟩ := sti_samlet s h
  exact kanNå_av_sti hSti hMål

end Grunnloven.Livlighet
