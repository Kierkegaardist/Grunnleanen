import Grunnloven.Kjerne

/-!
# Systematisk vranglåssøk over den globale tilstandsmaskinen

Milepæl 2, del 2. Modulen bruker `Grunnloven.Kjerne` til å:

1. løfte funn 145 (§§ 57, 59) og funn 137 (§§ 90, 95) fra enkeltstående
   motstridsbevis til globale tilstandsvranglåser bevart av alle 28 handlinger —
   også de innebygde krisefullmaktene (§ 17 og beredskapsloven § 3),
2. gi eksakte karakteriseringer av når valget og en rettssak kan fullføres,
3. skille løsbare kryssparagraf-sperrer (§§ 15, 27, 29, 31, 78, 86, 95) fra
   ekte vranglåser, og vise en konkret total vranglås,
4. klassifisere tilstander systematisk og søke etter vranglåser i lister.
-/

namespace Grunnloven.Vranglås

open Grunnloven.Kjerne

/-! ## 0. Hjelpebegreper -/

/-- Handlingen `h` er direkte sperret i `s`: den har ingen lovlig etterfølger. -/
def ErSperret (s : Tilstand) (h : Handling) : Prop :=
  ∀ s', ¬lovligSteg s h s'

theorem erSperret_iff {s : Tilstand} {h : Handling} :
    ErSperret s h ↔ utførSteg s h = none := by
  unfold ErSperret lovligSteg
  cases utførSteg s h with
  | none => simp
  | some x => exact ⟨fun hs => absurd rfl (hs x), fun hs => absurd hs (by simp)⟩

/-- Bygger `KanNå` fra en konkret, beregnet handlingsrekke. -/
theorem kanNå_av_utførSti {s : Tilstand} {Mål : Tilstand → Prop} (hs : List Handling)
    (h : ∃ s', utførSti s hs = some s' ∧ Mål s') : KanNå s Mål := by
  rcases h with ⟨s', hsti, hM⟩
  exact ⟨s', ⟨hs, (utførSti_eq_some_iff s hs s').mp hsti⟩, hM⟩

/-- Nåbarhet kan forlenges foran et mål som kan nås. -/
theorem kanNå_trans {s s₁ : Tilstand} {Mål : Tilstand → Prop}
    (h₁ : Nåbar s s₁) (h₂ : KanNå s₁ Mål) : KanNå s Mål := by
  rcases h₂ with ⟨s', hNå, hM⟩
  exact ⟨s', Nåbar.trans h₁ hNå, hM⟩

/-- En total vranglås er vranglås for ethvert mål som ikke allerede er nådd. -/
theorem totalVranglås_gir_vranglås {s : Tilstand} {Mål : Tilstand → Prop}
    (hTotal : TotalVranglås s) (hIkke : ¬Mål s) : VranglåsFor Mål s := by
  rintro ⟨s', ⟨hs, hSti⟩, hM⟩
  cases hSti with
  | tom => exact hIkke hM
  | steg hsteg _ => exact hTotal ⟨_, _, hsteg⟩

/-- Ett døgn frem: klokken øker med én dag, og domstolene er uendret. -/
theorem gåTilNesteDag_steg {s : Tilstand} (h : kanGåTilNesteDag s = true) :
    ∃ s', lovligSteg s .gåTilNesteDag s' ∧ s'.tid.dag = s.tid.dag + 1 ∧ s'.domstol = s.domstol := by
  simp [lovligSteg, utførSteg, h, Tid.nesteDag]

/-- Er klokken lovlig å flytte, finnes minst én lovlig handling. -/
theorem harLovligHandling_av_kanGå {s : Tilstand} (h : kanGåTilNesteDag s = true) :
    HarLovligHandling s := by
  obtain ⟨s', hs, _⟩ := gåTilNesteDag_steg h
  exact ⟨.gåTilNesteDag, s', hs⟩

/-- § 95: så lenge fristen ikke passeres, kan klokken flyttes `n` dager frem. -/
theorem dagerFrem {frist : Nat} :
    ∀ (n : Nat) (s : Tilstand), s.domstol.aktivSak = .pågående frist → s.tid.dag + n ≤ frist →
      ∃ s', Nåbar s s' ∧ s'.tid.dag = s.tid.dag + n ∧ s'.domstol = s.domstol
  | 0, s, _, _ => ⟨s, Nåbar.refl s, rfl, rfl⟩
  | n + 1, s, hSak, hn => by
    have hKan : kanGåTilNesteDag s = true := by
      simp only [kanGåTilNesteDag, hSak, decide_eq_true_eq]
      omega
    obtain ⟨s₁, hs₁, hDag₁, hDom₁⟩ := gåTilNesteDag_steg hKan
    obtain ⟨s₂, hNå₂, hDag₂, hDom₂⟩ :=
      dagerFrem n s₁ (by rw [hDom₁]; exact hSak) (by omega)
    exact ⟨s₂, Nåbar.trans (Nåbar.enkelt hs₁) hNå₂, by omega, by rw [hDom₂, hDom₁]⟩

/-! ## 1. Funn 145 som global tilstandsvranglås (§§ 57, 59) -/

/-- §§ 57 og 59: et valg der intet parti kvalifiserer til utjevning, forblir fast
    uansett hvilken av de 28 handlingene som utføres — også provisoriske anordninger
    (§ 17), beredskapsforskrifter (beredskapsloven § 3) og opphevelse av dem. -/
theorem invariant_valg145 :
    BevarerInvariant (fun s => s.storting.valg = .stemmerAvgitt 0) := by
  intro s h s' hI hs
  simp only [lovligSteg] at hs
  cases h <;> simp only [utførSteg, hI] at hs <;> (repeat' split at hs) <;> cases hs <;> simp_all

/-- Funn 145: Stortinget kan aldri konstitueres og valget kan aldri gjøres opp med 169 mandater. -/
theorem vranglåsValg145 {s : Tilstand} (hValg : s.storting.valg = .stemmerAvgitt 0) :
    VranglåsFor (fun s' => s'.storting.erKonstituert = true) s ∧
      VranglåsFor (fun s' => s'.storting.valg = .oppgjort 169) s := by
  constructor
  · refine vranglås_av_invariant invariant_valg145 ?_ hValg
    intro s' hI
    simp [StortingTilstand.erKonstituert, hI]
  · refine vranglås_av_invariant invariant_valg145 ?_ hValg
    intro s' hI
    simp [hI]

/-- §§ 57, 59, 67 og 68: etter avgitte stemmer kan Stortinget konstitueres
    nøyaktig når minst ett parti kvalifiserer til utjevning. -/
theorem valgKanFullføres_iff {s : Tilstand} {k : Nat} (hk : s.storting.valg = .stemmerAvgitt k) :
    KanNå s (fun s' => s'.storting.erKonstituert = true) ↔ 0 < k := by
  constructor
  · intro hNå
    rcases Nat.eq_zero_or_pos k with h0 | hpos
    · subst h0
      exact absurd hNå (vranglåsValg145 hk).1
    · exact hpos
  · intro hpos
    apply kanNå_av_utførSti [.gjennomførValgoppgjør, .konstituerStortinget]
    simp [utførSti, utførSteg, hk, hpos, StortingTilstand.erKonstituert]

/-! ## 2. Funn 137 som global tilstandsvranglås (§§ 90, 95) -/

/-- §§ 90 og 95: uten ledig dommer og uten innstilling innen fristen forblir saken
    uavgjort, klokken står innenfor fristen, og ingen dommer kan utnevnes i tide.
    Invarianten holder over alle 28 handlinger, også krisefullmaktene i § 17 og
    beredskapsloven § 3, som verken rører domstolene eller klokken. -/
theorem invariant_dommer137 (frist : Nat) :
    BevarerInvariant (fun s => s.domstol.aktivSak = .pågående frist ∧
      s.domstol.ledigeDommere = 0 ∧ s.tid.dag ≤ frist ∧
      ∀ r, s.domstol.innstillingKlar = some r → frist < r) := by
  intro s h s' hI hs
  rcases hI with ⟨hSak, hLedig, hDag, hInnst⟩
  simp only [lovligSteg] at hs
  cases h <;> simp only [utførSteg, kanGåTilNesteDag, hSak, hLedig] at hs <;>
    (repeat' split at hs) <;> cases hs <;> simp_all [Tid.nesteDag, Tid.nesteStorting] <;> omega

/-- Funn 137: saken kan aldri avgjøres i tide. -/
theorem vranglåsDommer137 {s : Tilstand} {frist : Nat}
    (hSak : s.domstol.aktivSak = .pågående frist) (hLedig : s.domstol.ledigeDommere = 0)
    (hDag : s.tid.dag ≤ frist) (hInnst : ∀ r, s.domstol.innstillingKlar = some r → frist < r) :
    VranglåsFor (fun s' => s'.domstol.aktivSak = .avgjortITide) s := by
  refine vranglås_av_invariant (invariant_dommer137 frist) ?_ ⟨hSak, hLedig, hDag, hInnst⟩
  intro s' hI hMål
  rw [hI.1] at hMål
  cases hMål

/-- § 95: en frist som allerede er passert, forblir passert, og saken forblir uavgjort
    (over alle 28 handlinger, krisefullmaktene medregnet). -/
theorem invariant_fristBrutt (frist : Nat) :
    BevarerInvariant (fun s => s.domstol.aktivSak = .pågående frist ∧ frist < s.tid.dag) := by
  intro s h s' hI hs
  rcases hI with ⟨hSak, hDag⟩
  simp only [lovligSteg] at hs
  cases h <;> simp only [utførSteg, kanGåTilNesteDag, hSak] at hs <;>
    (repeat' split at hs) <;> cases hs <;> simp_all [Tid.nesteDag, Tid.nesteStorting] <;> omega

/-- § 95: når fristen er passert uten avgjørelse, kan saken aldri avgjøres i tide. -/
theorem vranglåsFristAlleredeBrutt {s : Tilstand} {frist : Nat}
    (hSak : s.domstol.aktivSak = .pågående frist) (hDag : frist < s.tid.dag) :
    BevarerInvariant (fun s => s.domstol.aktivSak = .pågående frist ∧ frist < s.tid.dag) ∧
      VranglåsFor (fun s' => s'.domstol.aktivSak = .avgjortITide) s := by
  refine ⟨invariant_fristBrutt frist, ?_⟩
  refine vranglås_av_invariant (invariant_fristBrutt frist) ?_ ⟨hSak, hDag⟩
  intro s' hI hMål
  rw [hI.1] at hMål
  cases hMål

/-- §§ 90 og 95: en pågående sak innenfor fristen kan avgjøres i tide nøyaktig når
    en dommer er ledig, eller en innstilling foreligger senest på fristdagen. -/
theorem sakKanAvgjøresITide_iff {s : Tilstand} {frist : Nat}
    (hSak : s.domstol.aktivSak = .pågående frist) (hDag : s.tid.dag ≤ frist) :
    KanNå s (fun s' => s'.domstol.aktivSak = .avgjortITide) ↔
      0 < s.domstol.ledigeDommere ∨ ∃ r, s.domstol.innstillingKlar = some r ∧ r ≤ frist := by
  constructor
  · intro hNå
    by_cases hLedig : 0 < s.domstol.ledigeDommere
    · exact Or.inl hLedig
    · by_cases hInnst : ∃ r, s.domstol.innstillingKlar = some r ∧ r ≤ frist
      · exact Or.inr hInnst
      · exfalso
        refine vranglåsDommer137 hSak (by omega) hDag ?_ hNå
        intro r hr
        have : ¬r ≤ frist := fun hle => hInnst ⟨r, hr, hle⟩
        omega
  · rintro (hLedig | ⟨r, hr, hrFrist⟩)
    · apply kanNå_av_utførSti [.avgjørSak]
      simp [utførSti, utførSteg, hSak, hLedig, hDag]
    · obtain ⟨s₁, hNå₁, hDag₁, hDom₁⟩ :=
        dagerFrem (frist := frist) (r - s.tid.dag) s hSak (by omega)
      refine kanNå_trans hNå₁ ?_
      have hKlar : r ≤ s₁.tid.dag := by omega
      have hInnen : s₁.tid.dag ≤ frist := by omega
      apply kanNå_av_utførSti [.utnevnDommer, .avgjørSak]
      simp [utførSti, utførSteg, hDom₁, hr, hSak, hKlar, hInnen]

/-- §§ 90 og 95 på fristdagen: klokken er alltid sperret, utnevnelse er sperret
    nøyaktig uten innstilling i tide, og avgjørelse nøyaktig uten ledig dommer. -/
theorem domstolSperretPåFristdagen {s : Tilstand} {frist : Nat}
    (hSak : s.domstol.aktivSak = .pågående frist) (hDag : s.tid.dag = frist) :
    ErSperret s .gåTilNesteDag ∧
      (ErSperret s .utnevnDommer ↔ ∀ r, s.domstol.innstillingKlar = some r → frist < r) ∧
      (ErSperret s .avgjørSak ↔ s.domstol.ledigeDommere = 0) := by
  refine ⟨?_, ?_, ?_⟩
  · rw [erSperret_iff]
    simp [utførSteg, kanGåTilNesteDag, hSak, hDag]
  · rw [erSperret_iff]
    cases hInnst : s.domstol.innstillingKlar with
    | none => simp [utførSteg, hInnst]
    | some r =>
      simp only [utførSteg, hInnst, hDag, Option.some.injEq, forall_eq']
      split <;> simp <;> omega
  · rw [erSperret_iff]
    simp [utførSteg, hSak, hDag]

/-- Alle tre domstolsgrep (§ 95-klokken, § 90-utnevnelse, avgjørelse) er sperret
    samtidig på fristdagen nøyaktig under vilkårene i funn 137. -/
theorem domstolHeltSperret_iff {s : Tilstand} {frist : Nat}
    (hSak : s.domstol.aktivSak = .pågående frist) (hDag : s.tid.dag = frist) :
    (ErSperret s .gåTilNesteDag ∧ ErSperret s .utnevnDommer ∧ ErSperret s .avgjørSak) ↔
      (s.domstol.ledigeDommere = 0 ∧ ∀ r, s.domstol.innstillingKlar = some r → frist < r) := by
  obtain ⟨hKlokke, hUtnevn, hAvgjør⟩ := domstolSperretPåFristdagen hSak hDag
  rw [hUtnevn, hAvgjør]
  exact ⟨fun ⟨_, hu, ha⟩ => ⟨ha, hu⟩, fun ⟨ha, hu⟩ => ⟨hKlokke, hu, ha⟩⟩

/-! ## 3. Løsbare kryssparagraf-sperrer og ekte vranglåser -/

/-- §§ 15, 78 og 31: et statsråd rammet av mistillit kan ikke kontrasignere en ordinær
    sanksjon, men avskjed, nytt statsråd etter § 12 og så sanksjon løser sperren. -/
theorem løsbarSperreMistillitSanksjon {s : Tilstand} {u : Bool}
    (hLov : s.lov = .forelagt u) (hSesjon : s.storting.sesjonAvsluttet = false)
    (hMistillit : s.regjering.rammetAvMistillit = true) (hFratrådt : s.regjering.fratrådt = false) :
    LøsbarSperre s (.sanksjonerLov true false) (fun s' => s'.lov = .lovMedSanksjon) := by
  simp only [RegjeringsTilstand.rammetAvMistillit, bne_iff_ne, ne_eq] at hMistillit
  refine ⟨erSperret_iff.mpr ?_, ?_⟩
  · simp [utførSteg, hLov, RegjeringsTilstand.rammetAvMistillit, hMistillit]
  · cases hSøkt : s.regjering.avskjedSøkt
    · apply kanNå_av_utførSti
        [.søkAvskjed, .innvilgAvskjed, .utnevnNyttStatsråd 8, .sanksjonerLov true false]
      simp [utførSti, utførSteg, hLov, hSesjon, hMistillit, hFratrådt, hSøkt,
        RegjeringsTilstand.rammetAvMistillit, RegjeringsTilstand.gyldigStørrelse,
        RegjeringsTilstand.beslutningsdyktig]
    · apply kanNå_av_utførSti
        [.innvilgAvskjed, .utnevnNyttStatsråd 8, .sanksjonerLov true false]
      simp [utførSti, utførSteg, hLov, hSesjon, hMistillit, hFratrådt, hSøkt,
        RegjeringsTilstand.rammetAvMistillit, RegjeringsTilstand.gyldigStørrelse,
        RegjeringsTilstand.beslutningsdyktig]

/-- §§ 27, 29 og 78: et underbemannet statsråd kan ikke gi sanksjon, men konstituering
    ved lovlig forfall gjør det beslutningsdyktig, og da kan loven sanksjoneres. -/
theorem løsbarSperreUnderbemanningSanksjon {s : Tilstand} {u : Bool}
    (hLov : s.lov = .forelagt u) (hSesjon : s.storting.sesjonAvsluttet = false)
    (hGyldig : s.regjering.gyldigStørrelse = true) (hForfall : s.regjering.lovligForfall = true)
    (hMøtt : s.regjering.møtt ≤ s.regjering.ordinære)
    (hBesl : s.regjering.beslutningsdyktig = false) (hFratrådt : s.regjering.fratrådt = false)
    (hMistillit : s.regjering.mistillit = .ingen) :
    LøsbarSperre s (.sanksjonerLov true false) (fun s' => s'.lov = .lovMedSanksjon) := by
  refine ⟨erSperret_iff.mpr ?_, ?_⟩
  · simp [utførSteg, hLov, hBesl]
  · have hStørrelse : 8 ≤ s.regjering.ordinære ∧ s.regjering.statsministre = 1 := by
      simpa [RegjeringsTilstand.gyldigStørrelse] using hGyldig
    have hFå : s.regjering.ordinære ≥ 2 * s.regjering.møtt := by
      simp [RegjeringsTilstand.beslutningsdyktig] at hBesl
      have := hBesl
      omega
    apply kanNå_av_utførSti
      [.konstituerStatsråder (s.regjering.ordinære - s.regjering.møtt), .sanksjonerLov true false]
    have hTillegg : 0 < s.regjering.ordinære - s.regjering.møtt := by omega
    have hSum : s.regjering.møtt + (s.regjering.ordinære - s.regjering.møtt) =
        s.regjering.ordinære := by omega
    have hFlertall : s.regjering.ordinære < 2 * s.regjering.ordinære := by omega
    simp [utførSti, utførSteg, hLov, hSesjon, hForfall, hFratrådt, hMistillit,
      hTillegg, hSum, hFlertall, hStørrelse, RegjeringsTilstand.gyldigStørrelse,
      RegjeringsTilstand.beslutningsdyktig, RegjeringsTilstand.rammetAvMistillit]

/-- §§ 86 og 95: under streng sammensetning kan ingen riksrettssak anlegges mens
    tiltalte sitter blant de fem høyesterettsdommerne, uansett krets og foreldelse. -/
theorem riksrettStrengSperrerAlle {s : Tilstand}
    (hStreng : s.domstol.riksrettStreng = true) (hFem : s.domstol.riksrettTiltaltBlantFem = true)
    (iKretsen innenForeldelse : Bool) :
    ErSperret s (.anleggRiksrett iKretsen innenForeldelse) := by
  rw [erSperret_iff]
  simp [utførSteg, hStreng, hFem]

/-- §§ 86 og 95: sperren for riksrett under streng sammensetning er ingen vranglås.
    Å avstå fra riksrett er alltid lovlig; når ingen § 95-frist står på fristdagen,
    kan klokken gå videre. -/
theorem riksrettStrengSperreIkkeVranglås {s : Tilstand}
    (hStreng : s.domstol.riksrettStreng = true) (hFem : s.domstol.riksrettTiltaltBlantFem = true)
    (hFrist : ∀ f, s.domstol.aktivSak = .pågående f → s.tid.dag < f) :
    ErSperret s (.anleggRiksrett true true) ∧ HarLovligHandling s := by
  refine ⟨riksrettStrengSperrerAlle hStreng hFem true true, harLovligHandling_av_kanGå ?_⟩
  unfold kanGåTilNesteDag
  split
  · rename_i frist hSak
    simpa using hFrist frist hSak
  · rfl

/-- Konkret total vranglås i kjernemodellen: funn 145 (intet parti kvalifiserer,
    Stortinget ikke samlet) kombinert med funn 137 på fristdagen (dag 30, ingen ledig
    dommer, ingen innstilling), et fungerende statsråd uten mistillit og en myndig
    konge som har avlagt ed.

    Merk to uttrykkelige modellavgrensninger for at *alle* 28 overganger i `Kjerne`
    skal være sperret her: (1) `Kjerne` bruker én boolsk plass (`provisorisk17Aktiv`)
    for aktive § 17-anordninger (i virkeligheten kan Kongen utstede flere på ulike
    saksområder), og (2) Kongens egen opphevelsesadgang etter § 17 («gi og oppheve»)
    og beredskapsloven § 3 andre ledd er modellert i `Fullmakter.kanOppheve`, ikke
    som egen `Kjerne.Handling`. At `totalVranglås_sperrer_mål` sperrer både valg- og
    domstolsmålet, avhenger derimot ikke av disse to avgrensningene (se `vranglåsValg145`
    og `vranglåsDommer137`). -/
def totalVranglåsTilstand : Tilstand :=
  { standardTilstand with
    tid := { standardTilstand.tid with dag := 30 }
    storting := { standardTilstand.storting with valg := .stemmerAvgitt 0, samlet := false }
    domstol := { standardTilstand.domstol with
      ledigeDommere := 0
      innstillingKlar := none
      aktivSak := .pågående 30 }
    krise := { krigEllerKrigsfare := false, provisorisk17Aktiv := true, beredskap3Aktiv := false } }

/-- Ikke én av de 28 handlingene er lovlig i `totalVranglåsTilstand` — heller ikke
    § 17-anordninger, beredskapsforskrifter eller opphevelse av krisetiltak. -/
theorem totalVranglås_eksempel : TotalVranglås totalVranglåsTilstand := by
  rintro ⟨h, s', hs⟩
  simp only [lovligSteg] at hs
  cases h <;>
    simp [utførSteg, totalVranglåsTilstand, standardTilstand, kanGåTilNesteDag,
      StortingTilstand.erKonstituert, RegjeringsTilstand.gyldigStørrelse,
      RegjeringsTilstand.rammetAvMistillit, KongeTilstand.kreverEd,
      KongeTilstand.aktivUtøver] at hs <;>
    (obtain ⟨⟨hNull, hTall⟩, -⟩ := hs; have hLe := of_decide_eq_true hTall; omega)

/-- Den totale vranglåsen sperrer både valgmålet og domstolsmålet. -/
theorem totalVranglås_sperrer_mål :
    VranglåsFor (fun s' => s'.storting.erKonstituert = true) totalVranglåsTilstand ∧
      VranglåsFor (fun s' => s'.domstol.aktivSak = .avgjortITide) totalVranglåsTilstand :=
  ⟨totalVranglås_gir_vranglås totalVranglås_eksempel (by decide),
    totalVranglås_gir_vranglås totalVranglås_eksempel (by decide)⟩

/-! ## 4. Systematisk klassifisering av tilstander -/

/-- Klasser for systematisk vranglåssøk. Speilet i JavaScript må bruke samme rekkefølge. -/
inductive TilstandsKlasse where
  | livlig
  | løsbarSperre
  | vranglåsValg145
  | vranglåsDommer137
  | vranglåsFristBrutt
  deriving DecidableEq, Repr

/-- § 90: innstillingen kommer for sent (eller aldri) til å utnevne innen fristen. -/
def innstillingForSent (frist : Nat) : Option Nat → Bool
  | none => true
  | some r => decide (frist < r)

/-- Sperrer som kan løses med lovlige handlinger: regjeringsdannelse, ed,
    innkalling av Stortinget eller konstituering. -/
def harLøsbarSperre (s : Tilstand) : Bool :=
  !s.regjering.fungerende || s.konge.kreverEd ||
    (!s.konge.myndig && !s.konge.innkaltStorting) || !s.storting.erKonstituert

/-- Trinn 4 og 5 i klassifiseringen. -/
def sperreKlasse (s : Tilstand) : TilstandsKlasse :=
  if harLøsbarSperre s then .løsbarSperre else .livlig

/-- Klassifisering med fast prioritet: funn 145, brutt frist, funn 137,
    løsbar sperre, ellers livlig. -/
def klassifiserTilstand (s : Tilstand) : TilstandsKlasse :=
  if s.storting.valg = .stemmerAvgitt 0 then .vranglåsValg145
  else
    match s.domstol.aktivSak with
    | .pågående frist =>
      if frist < s.tid.dag then .vranglåsFristBrutt
      else if s.domstol.ledigeDommere = 0 ∧
          innstillingForSent frist s.domstol.innstillingKlar = true then .vranglåsDommer137
      else sperreKlasse s
    | .ingenSak => sperreKlasse s
    | .avgjortITide => sperreKlasse s

theorem innstillingForSent_true_iff {frist : Nat} {o : Option Nat} :
    innstillingForSent frist o = true ↔ ∀ r, o = some r → frist < r := by
  cases o <;> simp [innstillingForSent]

theorem innstillingForSent_false_iff {frist : Nat} {o : Option Nat} :
    innstillingForSent frist o = false ↔ ∃ r, o = some r ∧ r ≤ frist := by
  cases o <;> simp [innstillingForSent]

theorem sperreKlasse_ikke_vranglås {s : Tilstand} :
    sperreKlasse s = .løsbarSperre ∨ sperreKlasse s = .livlig := by
  unfold sperreKlasse
  split
  · exact Or.inl rfl
  · exact Or.inr rfl

theorem sperreKlasse_livlig {s : Tilstand} (h : sperreKlasse s = .livlig) :
    s.storting.erKonstituert = true ∧ s.regjering.fungerende = true := by
  unfold sperreKlasse at h
  split at h
  · cases h
  · rename_i hSperre
    simp only [harLøsbarSperre, Bool.or_eq_true, Bool.not_eq_true', not_or] at hSperre
    simp_all

theorem klassifiser_valg145_gir_vranglås {s : Tilstand}
    (h : klassifiserTilstand s = .vranglåsValg145) :
    VranglåsFor (fun s' => s'.storting.erKonstituert = true) s := by
  unfold klassifiserTilstand at h
  split at h
  · rename_i hValg
    exact (vranglåsValg145 hValg).1
  · exfalso
    split at h
    · split at h
      · cases h
      · split at h
        · cases h
        · rcases (sperreKlasse_ikke_vranglås (s := s)) with h' | h' <;> rw [h'] at h <;> cases h
    all_goals rcases (sperreKlasse_ikke_vranglås (s := s)) with h' | h' <;> rw [h'] at h <;> cases h

theorem klassifiser_dommer137_gir_vranglås {s : Tilstand}
    (h : klassifiserTilstand s = .vranglåsDommer137) :
    VranglåsFor (fun s' => s'.domstol.aktivSak = .avgjortITide) s := by
  unfold klassifiserTilstand at h
  split at h
  · cases h
  · split at h
    · rename_i frist hSak
      split at h
      · cases h
      · rename_i hDag
        split at h
        · rename_i hVilkår
          exact vranglåsDommer137 hSak hVilkår.1 (by omega)
            (innstillingForSent_true_iff.mp hVilkår.2)
        · exfalso
          rcases (sperreKlasse_ikke_vranglås (s := s)) with h' | h' <;> rw [h'] at h <;> cases h
    all_goals
      exfalso
      rcases (sperreKlasse_ikke_vranglås (s := s)) with h' | h' <;> rw [h'] at h <;> cases h

theorem klassifiser_fristBrutt_gir_vranglås {s : Tilstand}
    (h : klassifiserTilstand s = .vranglåsFristBrutt) :
    VranglåsFor (fun s' => s'.domstol.aktivSak = .avgjortITide) s := by
  unfold klassifiserTilstand at h
  split at h
  · cases h
  · split at h
    · rename_i frist hSak
      split at h
      · rename_i hDag
        exact (vranglåsFristAlleredeBrutt hSak hDag).2
      · split at h
        · cases h
        · exfalso
          rcases (sperreKlasse_ikke_vranglås (s := s)) with h' | h' <;> rw [h'] at h <;> cases h
    all_goals
      exfalso
      rcases (sperreKlasse_ikke_vranglås (s := s)) with h' | h' <;> rw [h'] at h <;> cases h

theorem klassifiser_livlig_har_handling {s : Tilstand}
    (h : klassifiserTilstand s = .livlig) :
    s.storting.erKonstituert = true ∧ s.regjering.fungerende = true ∧
      (∀ f, s.domstol.aktivSak = .pågående f →
        KanNå s (fun s' => s'.domstol.aktivSak = .avgjortITide)) := by
  unfold klassifiserTilstand at h
  split at h
  · cases h
  · split at h
    · rename_i frist hSak
      split at h
      · cases h
      · rename_i hDag
        split at h
        · cases h
        · rename_i hVilkår
          obtain ⟨hKonst, hFung⟩ := sperreKlasse_livlig h
          refine ⟨hKonst, hFung, ?_⟩
          intro f hf
          rw [hSak] at hf
          cases hf
          refine (sakKanAvgjøresITide_iff hSak (by omega)).mpr ?_
          by_cases hLedig : s.domstol.ledigeDommere = 0
          · have hFalse : innstillingForSent frist s.domstol.innstillingKlar = false := by
              cases hI : innstillingForSent frist s.domstol.innstillingKlar
              · rfl
              · exact absurd ⟨hLedig, hI⟩ hVilkår
            exact Or.inr (innstillingForSent_false_iff.mp hFalse)
          · exact Or.inl (by omega)
    all_goals
      rename_i hSak
      obtain ⟨hKonst, hFung⟩ := sperreKlasse_livlig h
      refine ⟨hKonst, hFung, ?_⟩
      intro f hf
      rw [hSak] at hf
      cases hf

/-! ### Systematisk søk -/

/-- Er klassen en av de tre vranglåsklassene? -/
def erVranglåsKlasse : TilstandsKlasse → Bool
  | .vranglåsValg145 | .vranglåsDommer137 | .vranglåsFristBrutt => true
  | .livlig | .løsbarSperre => false

/-- Grunnlovsmålet som er uoppnåelig for hver vranglåsklasse. -/
def vranglåsMål : TilstandsKlasse → Tilstand → Prop
  | .vranglåsValg145 => fun s => s.storting.erKonstituert = true
  | .vranglåsDommer137 => fun s => s.domstol.aktivSak = .avgjortITide
  | .vranglåsFristBrutt => fun s => s.domstol.aktivSak = .avgjortITide
  | .livlig => fun _ => False
  | .løsbarSperre => fun _ => False

/-- Klassifiseringen er sunn: hver vranglåsklasse er en ekte vranglås for sitt mål. -/
theorem klassifiser_vranglås_sunn (s : Tilstand)
    (h : erVranglåsKlasse (klassifiserTilstand s) = true) :
    VranglåsFor (vranglåsMål (klassifiserTilstand s)) s := by
  generalize hk : klassifiserTilstand s = k at h ⊢
  cases k with
  | livlig => cases h
  | løsbarSperre => cases h
  | vranglåsValg145 => exact klassifiser_valg145_gir_vranglås hk
  | vranglåsDommer137 => exact klassifiser_dommer137_gir_vranglås hk
  | vranglåsFristBrutt => exact klassifiser_fristBrutt_gir_vranglås hk

/-- Beregnbart søk: alle tilstander i listen som klassifiseres som vranglås, med klasse. -/
def finnVranglåsTilstander (liste : List Tilstand) : List (Tilstand × TilstandsKlasse) :=
  (liste.map fun s => (s, klassifiserTilstand s)).filter fun p => erVranglåsKlasse p.2

/-- Sunnhet: hver tilstand søket returnerer, er fra listen, har riktig klasse og er
    i ekte vranglås for klassens grunnlovsmål. -/
theorem finnVranglåsTilstander_sunn {liste : List Tilstand} {p : Tilstand × TilstandsKlasse}
    (hp : p ∈ finnVranglåsTilstander liste) :
    p.1 ∈ liste ∧ p.2 = klassifiserTilstand p.1 ∧ erVranglåsKlasse p.2 = true ∧
      VranglåsFor (vranglåsMål p.2) p.1 := by
  simp only [finnVranglåsTilstander, List.mem_filter, List.mem_map] at hp
  obtain ⟨⟨s, hs, rfl⟩, hErV⟩ := hp
  exact ⟨hs, rfl, hErV, klassifiser_vranglås_sunn s hErV⟩

/-- Fullstendighet: hver tilstand i listen med vranglåsklasse blir funnet. -/
theorem finnVranglåsTilstander_fullstendig {liste : List Tilstand} {s : Tilstand}
    (hs : s ∈ liste) (h : erVranglåsKlasse (klassifiserTilstand s) = true) :
    (s, klassifiserTilstand s) ∈ finnVranglåsTilstander liste := by
  simp only [finnVranglåsTilstander, List.mem_filter, List.mem_map]
  exact ⟨⟨s, hs, rfl⟩, h⟩

/-- Den konkrete totale vranglåsen klassifiseres etter funn 145, som har høyest prioritet. -/
theorem totalVranglås_klasse :
    klassifiserTilstand totalVranglåsTilstand = .vranglåsValg145 := by
  decide

end Grunnloven.Vranglås
