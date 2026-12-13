import Grunnloven.Kjerne
import Grunnloven.Grunnlovsendring
import Grunnloven.Statsraad
import Grunnloven.Lovgang
import Grunnloven.Domstoler
import Grunnloven.Dommervalg
import Grunnloven.Arv
import Grunnloven.Valgoppgjor

/-!
# Broer fra enkeltmodulene til den felles kjernen

Gradvis migrering: hver eldre modul beholder sine egne definisjoner og teoremer,
men her viser vi hvordan de svarer til typene og den globale tilstandsmaskinen i
`Grunnloven.Kjerne`. Teoremene i enkeltmodulene blir dermed korollarer av kjernen
(eller kjernen arver dem), uten at noen eksisterende modul endres.

1. Grunnlovsendring (§§ 73 og 121)
2. Statsrådet (§§ 12, 15, 27, 29 og 31)
3. Lovgangen (§§ 76–81)
4. Domstolene og funn 137 (§§ 86, 88, 90 og 95)
5. Arv og regentskap (§§ 8, 9, 40, 41 og 44)
6. Valgoppgjøret og funn 145 (§§ 57 og 59)
-/

namespace Grunnloven.KjerneBro

/-! ## 1. Grunnlovsendring (§§ 73 og 121) -/

/-- Valgperioden i kjernen som tidspunkt i `Grunnlovsendring`. -/
def tilTidspunkt (v : Kjerne.Valgperiode) : Grunnloven.Tidspunkt :=
  ⟨v.periode, v.storting⟩

/-- Tidspunkt i `Grunnlovsendring` som valgperiode i kjernen. -/
def fraTidspunkt (t : Grunnloven.Tidspunkt) : Kjerne.Valgperiode :=
  ⟨t.valgperiode, t.storting⟩

theorem fraTidspunkt_tilTidspunkt (v : Kjerne.Valgperiode) :
    fraTidspunkt (tilTidspunkt v) = v := rfl

theorem tilTidspunkt_fraTidspunkt (t : Grunnloven.Tidspunkt) :
    tilTidspunkt (fraTidspunkt t) = t := rfl

/-- § 121 første ledd: samme frist (1., 2. eller 3. storting) i begge modellene. -/
theorem frist_samsvar (v : Kjerne.Valgperiode) :
    v.innenGrunnlovsfrist = true ↔ Grunnloven.innenFrist (tilTidspunkt v) := by
  simp [Kjerne.Valgperiode.innenGrunnlovsfrist, Grunnloven.innenFrist, tilTidspunkt]

/-- §§ 73 og 121: tallkravet i kjernen er nøyaktig `tallkrav` fra `Grunnlovsendring`. -/
theorem tallkrav_samsvar (t j : Nat) :
    Kjerne.grunnlovsTallkrav t j = true ↔ Grunnloven.tallkrav t j := by
  simp only [Kjerne.grunnlovsTallkrav, Grunnloven.tallkrav, Grunnloven.oppmøtegrense,
    Grunnloven.flertall, Grunnloven.medlemstall, decide_eq_true_eq]
  omega

/-- Vilkårene et lovlig grunnlovsvedtak i den globale maskinen må ha oppfylt. -/
theorem grunnlovsvedtak_vilkår {s s' : Kjerne.Tilstand} {t j : Nat} {e : Bool}
    (h : Kjerne.lovligSteg s (.vedtaGrunnlovsendring t j e) s') :
    Kjerne.grunnlovsTallkrav t j = true ∧ s.tid.valgperiode.innenGrunnlovsfrist = true ∧
      ∃ fp, s.storting.grunnlovsforslagPeriode = some fp ∧
        s.tid.valgperiode.periode = fp + 1 := by
  simp only [Kjerne.lovligSteg, Kjerne.utførSteg] at h
  split at h
  · rename_i fp hfp
    split at h
    · rename_i hv
      simp only [Bool.and_eq_true, beq_iff_eq] at hv
      obtain ⟨⟨⟨⟨⟨_, _⟩, hfrist⟩, hper⟩, htall⟩, _⟩ := hv
      exact ⟨htall, hfrist, fp, hfp, hper⟩
    · exact absurd h (by simp)
  · exact absurd h (by simp)

/-- Et lovlig grunnlovsvedtak i kjernen oppfyller `tallkrav` og tidsfristen fra
    `Grunnlovsendring`, og forslaget ble fremmet i forrige valgperiode. -/
theorem grunnlovsvedtak_samsvar {s s' : Kjerne.Tilstand} {t j : Nat} {e : Bool}
    (h : Kjerne.lovligSteg s (.vedtaGrunnlovsendring t j e) s') :
    Grunnloven.tallkrav t j ∧ Grunnloven.innenFrist (tilTidspunkt s.tid.valgperiode) ∧
      ∃ fp, s.storting.grunnlovsforslagPeriode = some fp ∧
        fp < (tilTidspunkt s.tid.valgperiode).valgperiode := by
  obtain ⟨htall, hfrist, fp, hfp, hper⟩ := grunnlovsvedtak_vilkår h
  refine ⟨(tallkrav_samsvar t j).mp htall, (frist_samsvar _).mp hfrist, fp, hfp, ?_⟩
  simp [tilTidspunkt, hper]

/-- Korollar av `Grunnloven.minsteAntallJa`: minst 76 ja-stemmer, og 113/76 er nok.
    Den globale maskinen håndhever dermed `76 ≤ ja` for hvert lovlig grunnlovsvedtak. -/
theorem korollar_minsteAntallJa :
    (∀ t j, Kjerne.grunnlovsTallkrav t j = true → 76 ≤ j) ∧
      Kjerne.grunnlovsTallkrav 113 76 = true ∧
      (∀ {s s' : Kjerne.Tilstand} {t j : Nat} {e : Bool},
        Kjerne.lovligSteg s (.vedtaGrunnlovsendring t j e) s' → 76 ≤ j) := by
  obtain ⟨nedre, vitne⟩ := Grunnloven.minsteAntallJa
  refine ⟨fun t j h => nedre t j ((tallkrav_samsvar t j).mp h),
    (tallkrav_samsvar 113 76).mpr vitne, ?_⟩
  intro s s' t j e h
  exact nedre t j (grunnlovsvedtak_samsvar h).1

/-! ## 2. Statsrådet (§§ 12, 15, 27, 29 og 31) -/

/-- Mistillitsstatus i kjernen som mistillit i `Statsråd`. -/
def fraMistillit : Kjerne.MistillitStatus → Statsråd.Mistillit
  | .ingen => .ingen
  | .egen => .egen
  | .samlet => .samlet

/-- § 12: gyldig størrelse i kjernen gir gyldig størrelse i `Statsråd`. -/
theorem størrelse_samsvar (r : Kjerne.RegjeringsTilstand) (h : r.gyldigStørrelse = true) :
    Statsråd.størrelse r.ordinære = true := by
  simp only [Kjerne.RegjeringsTilstand.gyldigStørrelse, decide_eq_true_eq] at h
  simp only [Statsråd.størrelse, decide_eq_true_eq]
  exact h.1

/-- § 27: beslutningsdyktighet er den samme når oppmøtet ikke overstiger medlemstallet. -/
theorem beslutningsdyktig_samsvar (r : Kjerne.RegjeringsTilstand) (h : r.møtt ≤ r.ordinære) :
    r.beslutningsdyktig = Statsråd.beslutningsdyktig r.ordinære r.møtt := by
  simp [Kjerne.RegjeringsTilstand.beslutningsdyktig, Statsråd.beslutningsdyktig, h]

/-- § 29: manglende antall er definert likt. -/
theorem mangler_samsvar (r : Kjerne.RegjeringsTilstand) :
    r.manglerTilBeslutning = Statsråd.mangler r.ordinære r.møtt := rfl

/-- § 15: rammet av mistillit i kjernen er nøyaktig plikten til å søke avskjed. -/
theorem mistillit_samsvar (r : Kjerne.RegjeringsTilstand) :
    r.rammetAvMistillit = Statsråd.måSøke (fraMistillit r.mistillit) := by
  cases hm : r.mistillit <;>
    simp [Kjerne.RegjeringsTilstand.rammetAvMistillit, hm, fraMistillit, Statsråd.måSøke]

/-- §§ 15, 27, 31 og 78: sanksjon med riktig kontrasignatur i den globale maskinen er
    lovlig nøyaktig når `Statsråd.driftTillatt` tillater driften. -/
theorem sanksjon_samsvar_med_drift (s : Kjerne.Tilstand) (u nødvendig : Bool)
    (hfr : s.regjering.fratrådt = false) (hlov : s.lov = .forelagt u)
    (hses : s.storting.sesjonAvsluttet = false)
    (hstr : s.regjering.gyldigStørrelse = true) (hbes : s.regjering.beslutningsdyktig = true) :
    Kjerne.kanUtføre s (.sanksjonerLov true nødvendig) = true ↔
      Statsråd.driftTillatt (fraMistillit s.regjering.mistillit) false nødvendig = some true := by
  simp [Kjerne.kanUtføre, Kjerne.utførSteg, hlov, hses, hstr, hbes, hfr,
    Statsråd.driftTillatt, ← mistillit_samsvar]

/-- § 29 og `Statsråd.minsteTillegg`: et lovlig konstitueringssteg gir et
    beslutningsdyktig statsråd nøyaktig når tillegget dekker det som mangler. -/
theorem korollar_minsteTillegg {s s' : Kjerne.Tilstand} {t : Nat}
    (h : Kjerne.lovligSteg s (.konstituerStatsråder t) s') :
    s'.regjering.beslutningsdyktig = true ↔
      Statsråd.mangler s.regjering.ordinære s.regjering.møtt ≤ t := by
  simp only [Kjerne.lovligSteg, Kjerne.utførSteg] at h
  split at h
  · rename_i hv
    have hle : s.regjering.møtt + t ≤ s.regjering.ordinære := by simp_all
    cases h
    rw [beslutningsdyktig_samsvar _ hle]
    exact Statsråd.minsteTillegg _ _ _
  · exact absurd h (by simp)

/-- § 29 i den globale maskinen: med lovlig forfall kan Kongen alltid konstituere
    nøyaktig `Statsråd.mangler` medlemmer og gjøre statsrådet beslutningsdyktig. -/
theorem konstituering_mulig (s : Kjerne.Tilstand)
    (hstr : s.regjering.gyldigStørrelse = true) (hfor : s.regjering.lovligForfall = true)
    (hfr : s.regjering.fratrådt = false) (hmøtt : s.regjering.møtt ≤ s.regjering.ordinære)
    (hikke : s.regjering.beslutningsdyktig = false) :
    ∃ s', Kjerne.lovligSteg s
        (.konstituerStatsråder (Statsråd.mangler s.regjering.ordinære s.regjering.møtt)) s' ∧
      s'.regjering.beslutningsdyktig = true := by
  have hn : 0 < s.regjering.ordinære := by
    simp only [Kjerne.RegjeringsTilstand.gyldigStørrelse, decide_eq_true_eq] at hstr
    omega
  have hplass := Statsråd.nokLedigePlasser _ _ hn hmøtt
  have hpos : 0 < Statsråd.mangler s.regjering.ordinære s.regjering.møtt := by
    simp only [Kjerne.RegjeringsTilstand.beslutningsdyktig, decide_eq_false_iff_not] at hikke
    simp only [Statsråd.mangler]
    omega
  have hsteg : Kjerne.lovligSteg s
      (.konstituerStatsråder (Statsråd.mangler s.regjering.ordinære s.regjering.møtt))
      { s with regjering := { s.regjering with
          møtt := s.regjering.møtt + Statsråd.mangler s.regjering.ordinære s.regjering.møtt } } := by
    simp [Kjerne.lovligSteg, Kjerne.utførSteg, hstr, hfor, hfr, hpos, hplass]
  exact ⟨_, hsteg, (korollar_minsteTillegg hsteg).mpr (Nat.le_refl _)⟩

/-! ## 3. Lovgangen (§§ 76–81) -/

/-- Lovsakens status i kjernen som tilstand i `Lovgang`. `Lovgang` har ingen egen
    tilstand for en sak som er under behandling, men ennå ikke forelagt Kongen;
    slike saker regnes som `stanset` (ingen sak eller uten forslagsrett),
    `ikkeAntatt` (ennå ikke vedtatt) eller `forTidlig` (ennå ikke forelagt). -/
def tilLovTilstand : Kjerne.LovStatus → Lovgang.Tilstand
  | .ingenSak => .stanset
  | .foreslått false => .stanset
  | .foreslått true => .ikkeAntatt
  | .førsteVedtak _ => .forTidlig
  | .forelagt _ => .venter
  | .returnert _ => .returnert
  | .lovMedSanksjon => .sanksjonert
  | .lovUtenSanksjon79 => .lov79
  | .forkastet => .forkastet

/-- Begrepet «lov» er det samme i begge modellene. -/
theorem erLov_samsvar (l : Kjerne.LovStatus) :
    Lovgang.erLov (tilLovTilstand l) ↔ l.erLov = true := by
  cases l with
  | foreslått b => cases b <;> simp [tilLovTilstand, Lovgang.erLov, Kjerne.LovStatus.erLov]
  | _ => simp [tilLovTilstand, Lovgang.erLov, Kjerne.LovStatus.erLov]

/-- En historikk etter § 79 der unntaket gjelder nøyaktig når `u` er sann. -/
def historikkFra (u : Bool) : Lovgang.Historikk :=
  ⟨u, 2, true, false, true⟩

theorem unntak_historikkFra (u : Bool) : Lovgang.unntak (historikkFra u) = u := by
  cases u <;> rfl

/-- En fullstendig og rettidig behandling som fører til foreleggelse. -/
def standardBehandling : Lovgang.Behandling :=
  ⟨true, true, 3, false, 0, false⟩

theorem standardBehandling_venter : Lovgang.forelegg standardBehandling = .venter := rfl

/-- §§ 79 og 80: sesjonsslutt i den globale maskinen avgjør en forelagt eller
    returnert sak nøyaktig som `Lovgang.steg` med `.avslutning`, for enhver historikk
    med samme § 79-unntak. Saken blir lov uten sanksjon nøyaktig når `u` er sann. -/
theorem avsluttSesjon_samsvar_med_lovgang (s : Kjerne.Tilstand) (u : Bool)
    (hkon : s.storting.erKonstituert = true) (hses : s.storting.sesjonAvsluttet = false)
    (hlov : s.lov = .forelagt u ∨ s.lov = .returnert u) :
    ∃ s', Kjerne.lovligSteg s .avsluttSesjon s' ∧
      (s'.lov = .lovUtenSanksjon79 ↔ u = true) ∧
      ∀ hist : Lovgang.Historikk, Lovgang.unntak hist = u →
        tilLovTilstand s'.lov = Lovgang.steg hist (tilLovTilstand s.lov) .avslutning := by
  have hsteg : Kjerne.lovligSteg s .avsluttSesjon
      { s with
        storting := { s.storting with sesjonAvsluttet := true }
        lov := if u then .lovUtenSanksjon79 else .forkastet } := by
    rcases hlov with hl | hl <;> cases u <;> simp [Kjerne.lovligSteg, Kjerne.utførSteg, hkon, hses, hl]
  refine ⟨_, hsteg, by cases u <;> simp, ?_⟩
  intro hist hu
  rcases hlov with hl | hl <;> rw [hl] <;> cases u <;> simp [tilLovTilstand, Lovgang.steg, hu]

/-- Korollar av `Lovgang.ingenVarigBlokkering`: når § 79 er oppfylt, gir sesjonsslutt
    i den globale maskinen alltid lov, også uten Kongens sanksjon. -/
theorem korollar_ingenVarigBlokkering (s : Kjerne.Tilstand)
    (hkon : s.storting.erKonstituert = true) (hses : s.storting.sesjonAvsluttet = false)
    (hlov : s.lov = .forelagt true ∨ s.lov = .returnert true) :
    ∃ s', Kjerne.lovligSteg s .avsluttSesjon s' ∧ s'.lov.erLov = true := by
  obtain ⟨s', hsteg, _, hsamsvar⟩ := avsluttSesjon_samsvar_med_lovgang s true hkon hses hlov
  refine ⟨s', hsteg, (erLov_samsvar _).mp ?_⟩
  rw [hsamsvar (historikkFra true) (unntak_historikkFra true)]
  have hlov' := Lovgang.ingenVarigBlokkering standardBehandling (historikkFra true)
  rcases hlov with hl | hl
  · have := hlov' .avventer standardBehandling_venter (unntak_historikkFra true)
    simpa [hl, tilLovTilstand, Lovgang.vurder, standardBehandling_venter] using this
  · have := hlov' .nei standardBehandling_venter (unntak_historikkFra true)
    simpa [hl, tilLovTilstand, Lovgang.vurder, standardBehandling_venter, Lovgang.steg] using this

/-! ## 4. Domstolene og funn 137 (§§ 86, 88, 90 og 95) -/

/-- Den aktive saken i kjernen som tidsplan i `Prins` (§§ 90 og 95). -/
def tilTidsplan (s : Kjerne.Tilstand) (frist : Nat) : Prins.Tidsplan :=
  { frist := frist
    klar := s.domstol.innstillingKlar
    annenDommer := decide (0 < s.domstol.ledigeDommere) }

/-- Funn 137, lokal del: en lovlig tidsplan finnes nøyaktig når en dommer er ledig
    eller innstillingen er klar innen fristen (direkte fra `Prins.rimeligTidMulig`). -/
theorem dommer137_samsvar (s : Kjerne.Tilstand) (frist : Nat) :
    (∃ n u d, Prins.lovligTidsplan (tilTidsplan s frist) n u d) ↔
      (0 < s.domstol.ledigeDommere ∨
        ∃ r, s.domstol.innstillingKlar = some r ∧ r ≤ frist) := by
  rw [Prins.rimeligTidMulig]
  simp [tilTidsplan]

/-- Ett lovlig steg fra en tilstand med en pågående sak innen fristen: enten avgjøres
    saken av en allerede ledig dommer, eller saken løper videre innen fristen med
    uendret innstilling og flere ledige dommere bare etter en klar innstilling. -/
theorem steg_under_sak {s s₁ : Kjerne.Tilstand} {h : Kjerne.Handling} {f : Nat}
    (hsak : s.domstol.aktivSak = .pågående f) (hdag : s.tid.dag ≤ f)
    (hs : Kjerne.utførSteg s h = some s₁) :
    (s₁.domstol.aktivSak = .avgjortITide ∧ 0 < s.domstol.ledigeDommere) ∨
    (s₁.domstol.aktivSak = .pågående f ∧ s₁.tid.dag ≤ f ∧
      s₁.domstol.innstillingKlar = s.domstol.innstillingKlar ∧
      (s₁.domstol.ledigeDommere = s.domstol.ledigeDommere ∨
        ∃ r, s.domstol.innstillingKlar = some r ∧ r ≤ s.tid.dag)) := by
  cases h <;> simp only [Kjerne.utførSteg] at hs <;> (repeat' split at hs) <;> cases hs <;>
    simp_all [Kjerne.kanGåTilNesteDag, Kjerne.Tid.nesteDag, Kjerne.Tid.nesteStorting] <;> omega

/-- Ett døgn frem i den globale maskinen er lovlig når `kanGåTilNesteDag` holder,
    og endrer verken domstolene eller annet enn klokken og § 46-telleren. -/
theorem nesteDag_steg (s : Kjerne.Tilstand) (hkan : Kjerne.kanGåTilNesteDag s = true) :
    ∃ s₁, Kjerne.lovligSteg s .gåTilNesteDag s₁ ∧ s₁.tid.dag = s.tid.dag + 1 ∧
      s₁.domstol = s.domstol := by
  simp [Kjerne.lovligSteg, Kjerne.utførSteg, hkan, Kjerne.Tid.nesteDag]

/-- Klokken kan flyttes `k` dager frem så lenge fristen for den pågående saken holder. -/
theorem gå_dager (k : Nat) : ∀ (s : Kjerne.Tilstand) {f : Nat},
    s.domstol.aktivSak = .pågående f → s.tid.dag + k ≤ f →
    ∃ s', Kjerne.Sti s (List.replicate k .gåTilNesteDag) s' ∧
      s'.tid.dag = s.tid.dag + k ∧ s'.domstol = s.domstol := by
  induction k with
  | zero => exact fun s _ _ _ => ⟨s, .tom s, rfl, rfl⟩
  | succ k ih =>
    intro s f hsak hk
    have hkan : Kjerne.kanGåTilNesteDag s = true := by
      simp [Kjerne.kanGåTilNesteDag, hsak]
      omega
    obtain ⟨s₁, hsteg, hdag₁, hdom₁⟩ := nesteDag_steg s hkan
    have hsak₁ : s₁.domstol.aktivSak = .pågående f := by rw [hdom₁]; exact hsak
    obtain ⟨s', hsti, hdag', hdom'⟩ := ih s₁ hsak₁ (by omega)
    exact ⟨s', .steg hsteg hsti, by omega, hdom'.trans hdom₁⟩

/-- Invariant langs enhver lovlig sti: hvis saken til slutt avgjøres i tide, var en
    dommer allerede ledig, eller innstillingen var klar innen fristen. -/
theorem sti_under_sak {s s' : Kjerne.Tilstand} {hs : List Kjerne.Handling}
    (hsti : Kjerne.Sti s hs s') :
    ∀ {f : Nat}, s.domstol.aktivSak = .pågående f → s.tid.dag ≤ f →
      s'.domstol.aktivSak = .avgjortITide →
      0 < s.domstol.ledigeDommere ∨ ∃ r, s.domstol.innstillingKlar = some r ∧ r ≤ f := by
  induction hsti with
  | tom s =>
    intro f hsak _ hmål
    rw [hsak] at hmål
    cases hmål
  | steg hsteg _ ih =>
    intro f hsak hdag hmål
    rcases steg_under_sak hsak hdag hsteg with ⟨_, hled⟩ | ⟨hsak₁, hdag₁, hinn, hled⟩
    · exact .inl hled
    · rcases ih hsak₁ hdag₁ hmål with hpos | ⟨r, hr, hrf⟩
      · rcases hled with heq | ⟨r, hr, hrd⟩
        · exact .inl (heq ▸ hpos)
        · exact .inr ⟨r, hr, by omega⟩
      · exact .inr ⟨r, by rw [← hinn]; exact hr, hrf⟩

/-- Funn 137 som korollar av den globale maskinen: fra en pågående sak innen fristen
    finnes en lovlig `Kjerne.Sti` til en avgjørelse i tide nøyaktig når
    `Prins.lovligTidsplan` har en løsning. Sammen med `dommer137_samsvar` er dette
    `Prins.rimeligTidMulig` uttrykt for hele tilstandsmaskinen. -/
theorem dommer137_sti (s : Kjerne.Tilstand) {frist : Nat}
    (hsak : s.domstol.aktivSak = .pågående frist) (hdag : s.tid.dag ≤ frist) :
    Kjerne.KanNå s (fun s' => s'.domstol.aktivSak = .avgjortITide) ↔
      ∃ n u d, Prins.lovligTidsplan (tilTidsplan s frist) n u d := by
  rw [dommer137_samsvar]
  constructor
  · rintro ⟨s', ⟨_, hsti⟩, hmål⟩
    exact sti_under_sak hsti hsak hdag hmål
  · rintro (hpos | ⟨r, hr, hrf⟩)
    · have hsteg : Kjerne.lovligSteg s .avgjørSak
          { s with domstol := { s.domstol with aktivSak := .avgjortITide } } := by
        simp [Kjerne.lovligSteg, Kjerne.utførSteg, hsak, hpos, hdag]
      exact ⟨_, Kjerne.Nåbar.enkelt hsteg, rfl⟩
    · obtain ⟨s₁, hsti₁, hdag₁, hdom₁⟩ := gå_dager (r - s.tid.dag) s hsak (by omega)
      have hsak₁ : s₁.domstol.aktivSak = .pågående frist := by rw [hdom₁]; exact hsak
      have hinn₁ : s₁.domstol.innstillingKlar = some r := by rw [hdom₁]; exact hr
      have h₂ : Kjerne.lovligSteg s₁ .utnevnDommer
          { s₁ with domstol := { s₁.domstol with
              ledigeDommere := s₁.domstol.ledigeDommere + 1 } } := by
        simp [Kjerne.lovligSteg, Kjerne.utførSteg, hinn₁]
        omega
      have h₃ : Kjerne.lovligSteg
          { s₁ with domstol := { s₁.domstol with
              ledigeDommere := s₁.domstol.ledigeDommere + 1 } } .avgjørSak
          { s₁ with domstol := { s₁.domstol with
              ledigeDommere := s₁.domstol.ledigeDommere + 1
              aktivSak := .avgjortITide } } := by
        simp [Kjerne.lovligSteg, Kjerne.utførSteg, hsak₁]
        omega
      exact ⟨_, Kjerne.Nåbar.trans ⟨_, hsti₁⟩
        (Kjerne.Nåbar.trans (.enkelt h₂) (.enkelt h₃)), rfl⟩

/-- Funn 137 som vranglås: uten ledig dommer og uten innstilling klar innen fristen
    kan ingen lovlig handlingsrekke avgjøre saken i tide. -/
theorem dommer137_vranglås (s : Kjerne.Tilstand) {frist : Nat}
    (hsak : s.domstol.aktivSak = .pågående frist) (hdag : s.tid.dag ≤ frist)
    (hingen : s.domstol.ledigeDommere = 0)
    (hinn : s.domstol.innstillingKlar = none ∨
      ∃ r, s.domstol.innstillingKlar = some r ∧ frist < r) :
    Kjerne.VranglåsFor (fun s' => s'.domstol.aktivSak = .avgjortITide) s := by
  intro hnå
  rcases (dommer137_samsvar s frist).mp ((dommer137_sti s hsak hdag).mp hnå) with
    hpos | ⟨r, hr, hrf⟩
  · omega
  · rcases hinn with hn | ⟨r', hr', hfr⟩
    · rw [hn] at hr; cases hr
    · rw [hr'] at hr
      cases hr
      omega

/-- §§ 86, 88 og 90: personkravene i kjernen er de samme som i `Domstoler`. -/
theorem person_høyesterett_samsvar (p : Kjerne.Person) :
    p.kanBliHøyesterettsdommer =
        (p.norskStatsborger && Domstoler.oppfyllerAlderskrav p.alder) ∧
      p.harDommervern90 = (p.erDommer && Domstoler.grunnlovenForbyrAvsetting p.alder false) ∧
      p.kanVelgesTilRiksretten =
        Domstoler.kanVelgesTilRiksretten p.erStatsrådsmedlem p.erStortingsmedlem := by
  refine ⟨rfl, ?_, rfl⟩
  simp [Kjerne.Person.harDommervern90, Domstoler.grunnlovenForbyrAvsetting]

/-- § 88 og § 90: en kandidat som oppfyller kjernens krav, oppfyller alderskravet, og
    utnevnelsen er gyldig etter `Domstoler` nøyaktig når den skjer etter innstilling. -/
theorem høyesterettsutnevnelse_samsvar (p : Kjerne.Person)
    (h : p.kanBliHøyesterettsdommer = true) (innstilling : Bool) :
    Domstoler.kravTilHøyesterettsutnevnelse p.alder true innstilling = innstilling := by
  simp only [Kjerne.Person.kanBliHøyesterettsdommer, Bool.and_eq_true] at h
  simp [Domstoler.kravTilHøyesterettsutnevnelse, Domstoler.oppfyllerAlderskrav,
    Domstoler.utnevnelseskrav, h.2]

/-! ## 5. Arv og regentskap (§§ 8, 9, 40, 41 og 44) -/

/-- Utøver av kongemakten i kjernen som utøver i `Arv`. -/
def tilArvUtøver : Kjerne.Utøver → Arv.Utøver
  | .kongen => .kongen
  | .nærmesteArving => .nærmeste
  | .arvingensBarn => .barnet
  | .statsrådet => .statsrådet

/-- Kjernen lagrer bare om en arving er myndig; vi velger alder 18 eller 17 (§ 8). -/
def alderFra (myndig : Bool) : Nat :=
  if myndig then 18 else 17

theorem myndig_alderFra (b : Bool) : Arv.myndig (alderFra b) = b := by
  cases b <;> rfl

/-- Monarkens tilstand i kjernen som situasjon i `Arv` (§ 41). -/
def tilSituasjon (k : Kjerne.KongeTilstand) : Arv.Situasjon :=
  { utenlands := k.utenlands
    iFelt := k.iFelt
    syk := k.syk
    nærmestKan := k.nærmesteKan
    barnErNeste := k.barnErNeste
    barnKan := k.barnKan
    alder := alderFra k.nærmesteMyndig
    barnAlder := alderFra k.barnMyndig }

/-- § 41: med myndig konge velger kjernen samme utøver som `Arv.regent`. -/
theorem regent_samsvar (k : Kjerne.KongeTilstand) (h : k.myndig = true) :
    tilArvUtøver k.aktivUtøver = Arv.regent (tilSituasjon k) := by
  obtain ⟨m, ut, fe, sy, nk, nm, be, bk, bm, _, _, _⟩ := k
  subst h
  cases ut <;> cases fe <;> cases sy <;> cases nk <;> cases nm <;> cases be <;> cases bk <;>
    cases bm <;> rfl

/-- §§ 40 og 41: med umyndig konge utøver statsrådet kongemakten i kjernen. -/
theorem umyndig_statsrådet (k : Kjerne.KongeTilstand) (h : k.myndig = false) :
    k.aktivUtøver = .statsrådet := by
  simp [Kjerne.KongeTilstand.aktivUtøver, h]

/-! ## 6. Valgoppgjøret og funn 145 (§§ 57 og 59) -/

/-- Partiene (etter indeks) som oppfyller § 59 tredje ledd i et landsvalg. -/
def kvalifiserte (v : Valgoppgjor.Landsvalg) : List Nat :=
  (List.range v.partier.length).filter (Valgoppgjor.partiKvalifisert v)

theorem mem_kvalifiserte (v : Valgoppgjor.Landsvalg) (i : Nat) :
    i ∈ kvalifiserte v ↔ i < v.partier.length ∧ Valgoppgjor.partiKvalifisert v i = true := by
  simp [kvalifiserte]

/-- Et landsvalg etter stemmegivningen som valgstatus i kjernen. -/
def tilValgStatus (v : Valgoppgjor.Landsvalg) : Kjerne.ValgStatus :=
  .stemmerAvgitt (kvalifiserte v).length

/-- §§ 57 og 59: valgoppgjøret i den globale maskinen er mulig nøyaktig når minst
    ett parti i landsvalget kvalifiserer til utjevning. -/
theorem valgoppgjør_samsvar (s : Kjerne.Tilstand) (v : Valgoppgjor.Landsvalg)
    (hv : s.storting.valg = .stemmerAvgitt (kvalifiserte v).length) :
    Kjerne.kanUtføre s .gjennomførValgoppgjør = true ↔ ∃ i, i ∈ kvalifiserte v := by
  simp [Kjerne.kanUtføre, Kjerne.utførSteg, hv, List.length_pos_iff_exists_mem]

/-- Korollar av `Valgoppgjor.komplettValgoppgjørMulig`: for et gyldig landsvalg er
    valgoppgjøret i kjernen lovlig nøyaktig når et fullstendig lovlig oppgjør finnes. -/
theorem korollar_komplettValgoppgjørMulig (s : Kjerne.Tilstand) (v : Valgoppgjor.Landsvalg)
    (h : Valgoppgjor.GyldigLandsvalg v)
    (hv : s.storting.valg = .stemmerAvgitt (kvalifiserte v).length) :
    Kjerne.kanUtføre s .gjennomførValgoppgjør = true ↔
      ∃ f, Valgoppgjor.GyldigValgoppgjør v f := by
  rw [valgoppgjør_samsvar s v hv, Valgoppgjor.komplettValgoppgjørMulig v h]
  simp [mem_kvalifiserte]

/-- Korollar av `Valgoppgjor.ingenKvalifisererHeleValget` (funn 145): uten kvalifisert
    parti er valgoppgjøret sperret både i kjernen og i den detaljerte modellen. -/
theorem korollar_ingenKvalifisererHeleValget (s : Kjerne.Tilstand) (v : Valgoppgjor.Landsvalg)
    (hv : s.storting.valg = .stemmerAvgitt (kvalifiserte v).length)
    (hingen : ∀ i, i < v.partier.length → Valgoppgjor.partiKvalifisert v i = false) :
    Kjerne.kanUtføre s .gjennomførValgoppgjør = false ∧
      ¬∃ f, Valgoppgjor.GyldigValgoppgjør v f := by
  refine ⟨?_, Valgoppgjor.ingenKvalifisererHeleValget v hingen⟩
  cases hk : Kjerne.kanUtføre s .gjennomførValgoppgjør
  · rfl
  · obtain ⟨i, hi⟩ := (valgoppgjør_samsvar s v hv).mp hk
    obtain ⟨hlt, hq⟩ := (mem_kvalifiserte v i).mp hi
    rw [hingen i hlt] at hq
    cases hq

/-- Funn 145 i kjernen: uten kvalifisert parti er valgstatusen `.stemmerAvgitt 0`. -/
theorem ingenKvalifisert_null (v : Valgoppgjor.Landsvalg)
    (hingen : ∀ i, i < v.partier.length → Valgoppgjor.partiKvalifisert v i = false) :
    tilValgStatus v = .stemmerAvgitt 0 := by
  have : kvalifiserte v = [] := by
    apply List.eq_nil_iff_forall_not_mem.mpr
    intro i hi
    obtain ⟨hlt, hq⟩ := (mem_kvalifiserte v i).mp hi
    rw [hingen i hlt] at hq
    cases hq
  simp [tilValgStatus, this]

/-- §§ 57 og 59: et lovlig valgoppgjør i kjernen gir 169 mandater, og for et gyldig
    landsvalg finnes da et fullstendig oppgjør som besetter alle 169 plassene. -/
theorem valgoppgjør_169 {s s' : Kjerne.Tilstand} (v : Valgoppgjor.Landsvalg)
    (h : Valgoppgjor.GyldigLandsvalg v)
    (hv : s.storting.valg = .stemmerAvgitt (kvalifiserte v).length)
    (hsteg : Kjerne.lovligSteg s .gjennomførValgoppgjør s') :
    s'.storting.valg = .oppgjort 169 ∧
      ∃ f, Valgoppgjor.GyldigValgoppgjør v f ∧
        (f.direkte.map List.length).sum + (f.utjevning.filter Option.isSome).length = 169 := by
  have hkan : Kjerne.kanUtføre s .gjennomførValgoppgjør = true :=
    (Kjerne.kanUtføre_iff s _).mpr ⟨s', hsteg⟩
  obtain ⟨f, hf⟩ := (korollar_komplettValgoppgjørMulig s v h hv).mp hkan
  refine ⟨?_, f, hf, Valgoppgjor.gyldigValgoppgjørGir169 v h f hf⟩
  simp only [Kjerne.lovligSteg, Kjerne.utførSteg, hv] at hsteg
  split at hsteg
  · cases hsteg
    rfl
  · cases hsteg

end Grunnloven.KjerneBro
