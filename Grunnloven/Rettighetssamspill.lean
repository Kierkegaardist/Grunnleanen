import Grunnloven.Rettigheter
import Grunnloven.Vern
import Grunnloven.Domstoler

/-!
# Samspill mellom menneskerettigheter (kapittel E, § 89, § 113 og EMK) (milepæl 8)

Utvider de isolerte sjekklistene i `Rettigheter.lean` og `Vern.lean` til
kryssende menneskerettighetskonflikter mellom Grunnloven kapittel E,
domstolsprøving (§ 89), lovkravet (§ 113) og EMK (§ 92 / menneskerettsloven § 3):

1. **Ytringsfrihet (§ 100 / EMK art. 10) mot privatliv (§ 102 / EMK art. 8)
   og offentlig rettergang (§ 95 / EMK art. 6)**:
   lukking av rettsmøte, referatforbud og forhåndssensur (§ 100 fjerde ledd).
2. **Miljørett (§ 112), domstolsprøving (§ 89) og EMK art. 8 (§ 92)**:
   disponering og etterslekt (§ 112 første ledd), utrednings- og kunnskapskrav
   (§ 112 annet ledd), tiltaksplikt under valgt prøvingsstandard (høy terskel
   «grovt tilsidesatt» jf. HR-2020-2472-P mot vanlig forholdsmessighet), og
   selvstendig EMK art. 8-prøving.
3. **Frihetsberøvelse (§ 94 / EMK art. 5), barns beste (§ 104 / BK art. 3),
   familieliv (§ 102 / EMK art. 8) og absolutt vern (§ 93 / EMK art. 3)**.
4. **Regulering, eiendomsvern (§ 105 / EMK P1-1), tilbakevirkning (§ 97),
   likebehandling (§ 98), lovkrav (§ 113) og domstolsprøving (§ 89)**.

For alle fire samspillsmodellene beviser vi treverdig stabilitet
(`presisererUtfall`): et påvist grunnlovs- eller EMK-brudd kan aldri forsvinne
når ukjente svar senere fylles ut, og et positivt utfall står fast.
-/

namespace Grunnloven.Rettighetssamspill

open Grunnloven.Rettigheter
open Grunnloven.Vern
open Grunnloven.Domstoler

/-! ## 1. Felles utfallstype og treverdig stabilitet -/

/-- Samlet konklusjon når Grunnloven kapittel E og EMK prøves parallelt. -/
inductive KonfliktUtfall where
  /-- Alle prøvde vilkår i både Grunnloven og EMK er oppfylt (utelukker ikke andre regler). -/
  | tillattInnenVilkår
  /-- Ingen påviste brudd, men minst én vurdering eller avveining står åpen (`ukjent`). -/
  | avveiningÅpen
  /-- Sperret av Grunnloven (EMK ikke påvist brutt). -/
  | sperretGrunnlov
  /-- Sperret av EMK (§ 92 / menneskerettsloven § 3), selv om Grunnloven ikke er påvist brutt. -/
  | sperretEMK
  /-- Sperret av både Grunnloven og EMK. -/
  | sperretBegge
  deriving DecidableEq, Repr

/-- Er tiltaket sperret av minst ett av de to normsettene (Grunnloven eller EMK)? -/
def KonfliktUtfall.erSperret : KonfliktUtfall → Bool
  | .sperretGrunnlov | .sperretEMK | .sperretBegge => true
  | .tillattInnenVilkår | .avveiningÅpen => false

/-- Kombiner treverdig vurdering etter Grunnloven og EMK til ett samlet utfall. -/
def kombinerUtfall (grl emk : Rettigheter.Svar) : KonfliktUtfall :=
  match grl, emk with
  | .nei, .nei => .sperretBegge
  | .nei, _ => .sperretGrunnlov
  | _, .nei => .sperretEMK
  | .ja, .ja => .tillattInnenVilkår
  | _, _ => .avveiningÅpen

/-- Presisering av samlet utfall: `avveiningÅpen` kan avklares til hva som helst;
    et påvist brudd i ett normsett kan bare skjerpes til brudd i begge, aldri forsvinne;
    `tillattInnenVilkår` og `sperretBegge` står alltid fast. -/
def presisererUtfall (a b : KonfliktUtfall) : Prop :=
  a = .avveiningÅpen ∨ a = b ∨ ((a = .sperretGrunnlov ∨ a = .sperretEMK) ∧ b = .sperretBegge)

theorem kombinerUtfall_stabil {g₁ g₂ e₁ e₂ : Rettigheter.Svar}
    (hg : presiserer g₁ g₂) (he : presiserer e₁ e₂) :
    presisererUtfall (kombinerUtfall g₁ e₁) (kombinerUtfall g₂ e₂) := by
  unfold presiserer at hg he
  cases g₁ <;> cases g₂ <;> cases e₁ <;> cases e₂ <;>
    simp_all [kombinerUtfall, presisererUtfall]

theorem sperreBestår {a b : KonfliktUtfall}
    (h : presisererUtfall a b) (hs : a.erSperret = true) :
    b.erSperret = true := by
  rcases h with rfl | rfl | ⟨_, rfl⟩
  · cases hs
  · exact hs
  · rfl

/-- Hjelpefunksjon: dersom et boolsk vilkår er `true`, krev `s`, ellers `ja`. -/
def dersomKrev (gjelder : Bool) (s : Rettigheter.Svar) : Rettigheter.Svar :=
  if gjelder then s else .ja

theorem dersomKrev_stabil (g : Bool) {a b : Rettigheter.Svar} (h : presiserer a b) :
    presiserer (dersomKrev g a) (dersomKrev g b) := by
  cases g
  · exact .inr rfl
  · exact h

theorem begge_stabil {a₁ a₂ b₁ b₂ : Rettigheter.Svar}
    (ha : presiserer a₁ a₂) (hb : presiserer b₁ b₂) :
    presiserer (begge a₁ b₁) (begge a₂ b₂) := by
  unfold presiserer at ha hb ⊢
  cases a₁ <;> cases a₂ <;> cases b₁ <;> cases b₂ <;> simp_all [begge]

theorem enten_stabil {a₁ a₂ b₁ b₂ : Rettigheter.Svar}
    (ha : presiserer a₁ a₂) (hb : presiserer b₁ b₂) :
    presiserer (enten a₁ b₁) (enten a₂ b₂) := by
  unfold presiserer at ha hb ⊢
  cases a₁ <;> cases a₂ <;> cases b₁ <;> cases b₂ <;> simp_all [enten]

theorem motsatt_stabil {a b : Rettigheter.Svar} (h : presiserer a b) :
    presiserer (motsatt a) (motsatt b) := by
  unfold presiserer at h ⊢
  cases a <;> cases b <;> simp_all [motsatt]

/-! ## 2. Konflikt 1: Ytringsfrihet (§ 100) mot privatliv (§ 102) og offentlig rettergang (§ 95) -/

/-- Type myndighetstiltak som skjærer mellom §§ 100, 102 og 95. -/
inductive MedieTiltak where
  /-- Lukking av rettsmøte (§ 95 + § 102 + EMK art. 6/8/10). -/
  | lukkingRettsmøte
  /-- Referatforbud eller etterfølgende begrensning av publisering (§ 100 tredje ledd + § 113 + § 102). -/
  | referatforbud
  /-- Forhåndskontroll / forhåndssensur (§ 100 fjerde ledd + § 113 + § 102). -/
  | forhåndssensur
  deriving DecidableEq, Repr

/-- Inndata for samspillet mellom § 100, § 102, § 95, § 113 og EMK art. 6/8/10. -/
structure YtringPrivatlivSak where
  tiltak : MedieTiltak
  /-- § 113: Grunnlag i lov for inngrepet. -/
  hjemmel113 : Rettigheter.Svar
  /-- § 100 tredje ledd: Klart definert grense. -/
  klar100 : Rettigheter.Svar
  /-- § 100 tredje ledd: Særlig tungtveiende hensyn (f.eks. tungtveiende § 102-privatlivsvern). -/
  tungtveiende100 : Rettigheter.Svar
  /-- § 100 tredje ledd: Forsvarlig etter avveining mot ytringsfrihetens begrunnelser. -/
  forsvarlig100 : Rettigheter.Svar
  /-- § 100 fjerde ledd: Gjelder forhåndstiltaket vern av barn og unge mot skadelige levende bilder? -/
  barnevernUnntak100 : Bool
  /-- § 95 første ledd: Domstolens grunnkrav (uavhengig, upartisk, rimelig tid, rettferdig). -/
  domstolKrav95 : Rettigheter.Svar
  /-- § 95 / § 102: Nødvendig av hensyn til partenes privatliv. -/
  privatlivNødvendig : Rettigheter.Svar
  /-- § 95: Nødvendig av hensyn til tungtveiende allmenne interesser. -/
  allmentNødvendig : Rettigheter.Svar
  /-- EMK art. 8 / art. 10 (Axel Springer / Von Hannover): Samlet forholdsmessighet under EMK. -/
  emkForholdsmessig : Rettigheter.Svar
  deriving DecidableEq, Repr

/-- Delresultat og samlet konklusjon for § 100 × § 102 × § 95 × EMK. -/
structure YtringPrivatlivUtfall where
  status100 : Rettigheter.Svar
  status95 : Rettigheter.Svar
  statusEMK : Rettigheter.Svar
  samlet : KonfliktUtfall
  deriving DecidableEq, Repr

/-- Evaluerer samspillet mellom § 100, § 102, § 95, § 113 og EMK art. 6/8/10.
    Kobler direkte til `Rettigheter.inngrepsvilkår` for forhåndssensur (§ 100 fjerde ledd). -/
def vurderYtringPrivatliv (s : YtringPrivatlivSak) : YtringPrivatlivUtfall :=
  let ytringGrunn := begge s.hjemmel113 (begge s.klar100 (begge s.tungtveiende100 s.forsvarlig100))
  let status100 := match s.tiltak with
    | .lukkingRettsmøte => .ja
    | .referatforbud => ytringGrunn
    | .forhåndssensur =>
      begge ytringGrunn (Rettigheter.inngrepsvilkår (.forebyggende s.barnevernUnntak100) s.hjemmel113)
  let status95 := match s.tiltak with
    | .lukkingRettsmøte => begge s.domstolKrav95 (enten s.privatlivNødvendig s.allmentNødvendig)
    | .referatforbud | .forhåndssensur => .ja
  let grl := begge status100 status95
  let emk := begge s.emkForholdsmessig (match s.tiltak with
    | .lukkingRettsmøte => status95
    | .referatforbud | .forhåndssensur => s.hjemmel113)
  { status100, status95, statusEMK := emk, samlet := kombinerUtfall grl emk }

/-- § 100 fjerde ledd: Forhåndssensur utenfor barnevernunntaket er alltid sperret av Grunnloven,
    selv når privatlivshensyn (§ 102), lovhjemmel (§ 113) og EMK ellers er oppfylt. -/
theorem forhåndssensurSperrerAlltid (s : YtringPrivatlivSak)
    (ht : s.tiltak = .forhåndssensur) (hb : s.barnevernUnntak100 = false) :
    (vurderYtringPrivatliv s).status100 = .nei ∧
    (vurderYtringPrivatliv s).samlet.erSperret = true := by
  have hBeggeNei : ∀ x, begge x .nei = .nei := fun x => by cases x <;> rfl
  simp only [vurderYtringPrivatliv, ht, hb, Rettigheter.inngrepsvilkår, Rettigheter.særvilkår,
    Bool.false_eq_true, ↓reduceIte, hBeggeNei, true_and]
  cases s.emkForholdsmessig <;> cases s.hjemmel113 <;> decide

/-- § 113 og § 100: Manglende lovhjemmel sperrer referatforbud uansett privatlivshensyn (§ 102). -/
theorem ytringKreverHjemmel113 (s : YtringPrivatlivSak)
    (ht : s.tiltak = .referatforbud) (hh : s.hjemmel113 = .nei) :
    (vurderYtringPrivatliv s).status100 = .nei ∧
    (vurderYtringPrivatliv s).samlet = .sperretBegge := by
  simp only [vurderYtringPrivatliv, ht, hh, begge, true_and]
  cases s.emkForholdsmessig <;> decide

/-- Et rettsmøte kan lovlig lukkes etter § 95 av hensyn til privatliv (§ 102), samtidig som et
    parallelt referatforbud i samme sak svikter på manglende klar lovhjemmel i § 100/§ 113. -/
theorem lukkingOgReferatforbudSkiller :
    ∃ s : YtringPrivatlivSak,
      (vurderYtringPrivatliv { s with tiltak := .lukkingRettsmøte }).samlet = .tillattInnenVilkår ∧
      (vurderYtringPrivatliv { s with tiltak := .referatforbud }).samlet = .sperretGrunnlov :=
  ⟨{ tiltak := .lukkingRettsmøte
     hjemmel113 := .ja, klar100 := .nei, tungtveiende100 := .ja, forsvarlig100 := .ja
     barnevernUnntak100 := false, domstolKrav95 := .ja, privatlivNødvendig := .ja
     allmentNødvendig := .ukjent, emkForholdsmessig := .ja }, rfl, rfl⟩

/-- Treverdig stabilitet for Konflikt 1. -/
theorem samspillStabil_ytring (a b : YtringPrivatlivSak)
    (ht : a.tiltak = b.tiltak) (hb : a.barnevernUnntak100 = b.barnevernUnntak100)
    (h1 : presiserer a.hjemmel113 b.hjemmel113)
    (h2 : presiserer a.klar100 b.klar100)
    (h3 : presiserer a.tungtveiende100 b.tungtveiende100)
    (h4 : presiserer a.forsvarlig100 b.forsvarlig100)
    (h5 : presiserer a.domstolKrav95 b.domstolKrav95)
    (h6 : presiserer a.privatlivNødvendig b.privatlivNødvendig)
    (h7 : presiserer a.allmentNødvendig b.allmentNødvendig)
    (h8 : presiserer a.emkForholdsmessig b.emkForholdsmessig) :
    presisererUtfall (vurderYtringPrivatliv a).samlet (vurderYtringPrivatliv b).samlet := by
  have hy := begge_stabil h1 (begge_stabil h2 (begge_stabil h3 h4))
  have h95 := begge_stabil h5 (enten_stabil h6 h7)
  have hinngrep : presiserer (inngrepsvilkår (.forebyggende a.barnevernUnntak100) a.hjemmel113)
      (inngrepsvilkår (.forebyggende b.barnevernUnntak100) b.hjemmel113) := by
    rw [hb]
    cases b.barnevernUnntak100
    · exact .inr rfl
    · simpa [inngrepsvilkår, særvilkår] using h1
  unfold vurderYtringPrivatliv
  rw [ht]
  cases b.tiltak
  · exact kombinerUtfall_stabil (begge_stabil (.inr rfl) h95) (begge_stabil h8 h95)
  · exact kombinerUtfall_stabil (begge_stabil hy (.inr rfl)) (begge_stabil h8 h1)
  · exact kombinerUtfall_stabil (begge_stabil (begge_stabil hy hinngrep) (.inr rfl)) (begge_stabil h8 h1)

/-! ## 3. Konflikt 2: Miljørett (§ 112), domstolsprøving (§ 89) og EMK art. 8 (§ 92) -/

/-- Tolkningsakse for domstolenes prøvingsintensitet overfor § 112 tredje ledd
    når Stortinget har behandlet saken (jf. HR-2020-2472-P *Klimasøksmålet*). -/
inductive Prøvingsstandard where
  /-- Høy terskel ved stortingsbehandling: overprøving krever «grovt tilsidesatt» plikt. -/
  | grovTilsidesettelse
  /-- Vanlig forholdsmessighets- og tiltakskontroll etter § 112 tredje ledd. -/
  | vanligForholdsmessighet
  deriving DecidableEq, Repr

/-- Inndata for samspillet mellom § 112, § 89, § 92 og EMK art. 8. -/
structure MiljøPrøvingSak where
  /-- Er konkret rettssak reist for domstolene (§ 89)? -/
  sakReist89 : Bool
  /-- Har Stortinget selv behandlet eller tatt stilling til tiltaket? -/
  stortingsbehandlet : Bool
  /-- Valgt prøvingsstandard for § 112 tredje ledd ved stortingsbehandling. -/
  standard : Prøvingsstandard
  /-- § 112 første ledd annet punktum: langsiktig disponering. -/
  langsiktig112 : Rettigheter.Svar
  /-- § 112 første ledd annet punktum: allsidig disponering. -/
  allsidig112 : Rettigheter.Svar
  /-- § 112 første ledd annet punktum: ivaretar også etterslektens rett. -/
  etterslekt112 : Rettigheter.Svar
  /-- § 112 annet ledd: tilstrekkelig utredning av miljøvirkninger ved planlagt/iverksatt inngrep. -/
  kunnskapUtredet112 : Rettigheter.Svar
  /-- § 112 tredje ledd (høy terskel): har myndighetene *ikke* grovt tilsidesatt sine plikter? -/
  ikkeGrovtTilsidesatt112 : Rettigheter.Svar
  /-- § 112 tredje ledd (vanlig terskel): gjennomfører tiltakene grunnsetningene på forsvarlig vis? -/
  tiltakTilstrekkelig112 : Rettigheter.Svar
  /-- § 92 / EMK art. 8 (og art. 2): oppfyller staten EMKs krav om effektiv beskyttelse mot miljø- og helsefare? -/
  emkArt8Sikret : Rettigheter.Svar
  deriving DecidableEq, Repr

structure MiljøPrøvingUtfall where
  prøvingsplikt89 : Bool
  statusDisponering112 : Rettigheter.Svar
  statusKunnskap112 : Rettigheter.Svar
  statusTiltak112 : Rettigheter.Svar
  statusEMK8 : Rettigheter.Svar
  samlet : KonfliktUtfall
  deriving DecidableEq, Repr

/-- Evaluerer § 112 × § 89 × EMK art. 8. Kobler direkte til `Domstoler.pliktTilPrøving`. -/
def vurderMiljøPrøving (s : MiljøPrøvingSak) : MiljøPrøvingUtfall :=
  let plikt := Domstoler.pliktTilPrøving s.sakReist89
  let disp := begge s.langsiktig112 (begge s.allsidig112 s.etterslekt112)
  let kunnskap := s.kunnskapUtredet112
  let tiltak :=
    if s.stortingsbehandlet && s.standard == .grovTilsidesettelse then
      s.ikkeGrovtTilsidesatt112
    else
      s.tiltakTilstrekkelig112
  let grl := begge disp (begge kunnskap tiltak)
  { prøvingsplikt89 := plikt
    statusDisponering112 := disp
    statusKunnskap112 := kunnskap
    statusTiltak112 := tiltak
    statusEMK8 := s.emkArt8Sikret
    samlet := kombinerUtfall grl s.emkArt8Sikret }

/-- Bro til `Domstoler.pliktTilPrøving`: om sak er reist endrer domstolens prøvingsplikt etter § 89,
    men endrer ikke den materielle vurderingen etter § 112 og EMK (parallell til `Rettigheter.sammeVurdering`). -/
theorem miljøPrøvingspliktFra89 (s : MiljøPrøvingSak) :
    (vurderMiljøPrøving { s with sakReist89 := false }).prøvingsplikt89 = false ∧
    (vurderMiljøPrøving { s with sakReist89 := true }).prøvingsplikt89 = true ∧
    (vurderMiljøPrøving { s with sakReist89 := false }).samlet =
      (vurderMiljøPrøving { s with sakReist89 := true }).samlet := by
  simp [vurderMiljøPrøving, Domstoler.pliktTilPrøving]

/-- Når Stortinget har behandlet vedtaket og plikten ikke er grovt tilsidesatt, men vanlige
    tiltakskrav ikke er oppfylt, skiller prøvingsstandarden i utfallet. -/
theorem miljøPrøvingAvhengerAvStandard :
    ∃ s : MiljøPrøvingSak,
      (vurderMiljøPrøving { s with standard := .grovTilsidesettelse }).samlet = .tillattInnenVilkår ∧
      (vurderMiljøPrøving { s with standard := .vanligForholdsmessighet }).samlet = .sperretGrunnlov :=
  ⟨{ sakReist89 := true, stortingsbehandlet := true, standard := .grovTilsidesettelse
     langsiktig112 := .ja, allsidig112 := .ja, etterslekt112 := .ja
     kunnskapUtredet112 := .ja, ikkeGrovtTilsidesatt112 := .ja
     tiltakTilstrekkelig112 := .nei, emkArt8Sikret := .ja }, rfl, rfl⟩

/-- Selv når § 112 passerer den høye terskelen (HR-2020-2472-P), feller et selvstendig brudd
    på EMK art. 8 tiltaket via § 92 og menneskerettsloven § 3 (`sperretEMK`). -/
theorem miljøEMK8KanFelleSelvOm112Passerer :
    ∃ s : MiljøPrøvingSak,
      (vurderMiljøPrøving s).statusTiltak112 = .ja ∧
      (vurderMiljøPrøving s).samlet = .sperretEMK :=
  ⟨{ sakReist89 := true, stortingsbehandlet := true, standard := .grovTilsidesettelse
     langsiktig112 := .ja, allsidig112 := .ja, etterslekt112 := .ja
     kunnskapUtredet112 := .ja, ikkeGrovtTilsidesatt112 := .ja
     tiltakTilstrekkelig112 := .ja, emkArt8Sikret := .nei }, rfl, rfl⟩

/-- § 112 annet ledd: manglende utredning av miljøvirkninger sperrer selvstendig. -/
theorem miljøKunnskapSelvstendig (s : MiljøPrøvingSak) (hk : s.kunnskapUtredet112 = .nei) :
    (vurderMiljøPrøving s).samlet.erSperret = true := by
  have hBeggeNeiL : ∀ x, begge .nei x = .nei := fun x => by cases x <;> rfl
  have hBeggeNeiR : ∀ x, begge x .nei = .nei := fun x => by cases x <;> rfl
  simp only [vurderMiljøPrøving, hk, hBeggeNeiL, hBeggeNeiR]
  cases s.emkArt8Sikret <;> decide

/-- Bro til `Vern.vurder112`: projiserer disponeringsfeltene direkte fra `s` til
    `Vern.Disponering`. Når hensynet til etterslekten svikter (`nei`), svikter både
    `Vern.vurder112` på den projiserte disponeringen og den utvidede samspillsmodellen. -/
theorem miljøEtterslektBro (s : MiljøPrøvingSak) (he : s.etterslekt112 = .nei) :
    Vern.vurder112 ⟨decide (s.langsiktig112 = .ja), decide (s.allsidig112 = .ja),
      decide (s.etterslekt112 = .ja)⟩ = .nei ∧
    (vurderMiljøPrøving s).statusDisponering112 = .nei ∧
    (vurderMiljøPrøving s).samlet.erSperret = true := by
  have hBeggeNeiL : ∀ x, begge .nei x = .nei := fun x => by cases x <;> rfl
  have hBeggeNeiR : ∀ x, begge x .nei = .nei := fun x => by cases x <;> rfl
  refine ⟨?_, ?_, ?_⟩
  · simp [he, Vern.utenEtterslektenBrudd]
  · simp [vurderMiljøPrøving, he, hBeggeNeiR]
  · simp only [vurderMiljøPrøving, he, hBeggeNeiR, hBeggeNeiL]
    cases s.emkArt8Sikret <;> decide

/-- Treverdig stabilitet for Konflikt 2. -/
theorem samspillStabil_miljø (a b : MiljøPrøvingSak)
    (hsb : a.stortingsbehandlet = b.stortingsbehandlet) (hst : a.standard = b.standard)
    (h1 : presiserer a.langsiktig112 b.langsiktig112)
    (h2 : presiserer a.allsidig112 b.allsidig112)
    (h3 : presiserer a.etterslekt112 b.etterslekt112)
    (h4 : presiserer a.kunnskapUtredet112 b.kunnskapUtredet112)
    (h5 : presiserer a.ikkeGrovtTilsidesatt112 b.ikkeGrovtTilsidesatt112)
    (h6 : presiserer a.tiltakTilstrekkelig112 b.tiltakTilstrekkelig112)
    (h7 : presiserer a.emkArt8Sikret b.emkArt8Sikret) :
    presisererUtfall (vurderMiljøPrøving a).samlet (vurderMiljøPrøving b).samlet := by
  unfold vurderMiljøPrøving
  rw [hsb, hst]
  have hdisp := begge_stabil h1 (begge_stabil h2 h3)
  have htiltak : presiserer
      (if b.stortingsbehandlet && b.standard == .grovTilsidesettelse then a.ikkeGrovtTilsidesatt112 else a.tiltakTilstrekkelig112)
      (if b.stortingsbehandlet && b.standard == .grovTilsidesettelse then b.ikkeGrovtTilsidesatt112 else b.tiltakTilstrekkelig112) := by
    split <;> assumption
  exact kombinerUtfall_stabil (begge_stabil hdisp (begge_stabil h4 htiltak)) h7

/-! ## 4. Konflikt 3: Frihetsberøvelse (§ 94), barns beste (§ 104), familieliv (§ 102) og absolutt vern (§ 93) -/

/-- Inndata for tvangsinngrep som krysser §§ 93, 94, 102, 104, 113 og EMK art. 3/5/8. -/
structure TvangBarnFamilieSak where
  /-- § 93 / EMK art. 3: innebærer tiltaket tortur eller umenneskelig/nedverdigende behandling?
      (Ja = absolutt brudd!) -/
  brudd93Absolutt : Rettigheter.Svar
  /-- §§ 94 og 113: lovbestemt tilfelle / lovhjemmel. -/
  hjemmel113 : Rettigheter.Svar
  /-- § 94: lovlig fremgangsmåte. -/
  fremgang94 : Rettigheter.Svar
  /-- § 94: nødvendig inngrep. -/
  nødvendig94 : Rettigheter.Svar
  /-- § 94: forholdsmessig inngrep. -/
  forholdsmessig94 : Rettigheter.Svar
  /-- § 94: rettidig domstolskontroll. -/
  prøving94 : Rettigheter.Svar
  /-- Berører tiltaket et barn (§ 104)? -/
  berørerBarn : Bool
  /-- § 104 første ledd: har barnet fått bli hørt med riktig vekt? -/
  barnHørt104 : Rettigheter.Svar
  /-- § 104 annet ledd: er barnets beste ivaretatt som grunnleggende hensyn? -/
  barnetsBeste104 : Rettigheter.Svar
  /-- § 102 / EMK art. 8: er inngrepet i familieliv/privatliv forholdsmessig? -/
  familieliv102 : Rettigheter.Svar
  /-- EMK art. 5 og 8 / BK art. 3: oppfyller tiltaket internasjonale konvensjonskrav? -/
  emkSikret : Rettigheter.Svar
  deriving DecidableEq, Repr

structure TvangBarnFamilieUtfall where
  status93 : Rettigheter.Svar
  status94 : Rettigheter.Svar
  status104 : Rettigheter.Svar
  status102 : Rettigheter.Svar
  statusEMK : Rettigheter.Svar
  samlet : KonfliktUtfall
  deriving DecidableEq, Repr

/-- Evaluerer samspillet mellom §§ 93, 94, 102, 104, 113 og EMK art. 3/5/8. -/
def vurderTvangBarnFamilie (s : TvangBarnFamilieSak) : TvangBarnFamilieUtfall :=
  let s93 := motsatt s.brudd93Absolutt
  let s94 := begge s.hjemmel113 (begge s.fremgang94 (begge s.nødvendig94 (begge s.forholdsmessig94 s.prøving94)))
  let s104 := dersomKrev s.berørerBarn (begge s.barnHørt104 s.barnetsBeste104)
  let s102 := s.familieliv102
  let grl := begge s93 (begge s94 (begge s104 s102))
  let emk := begge s93 s.emkSikret
  { status93 := s93, status94 := s94, status104 := s104, status102 := s102,
    statusEMK := emk, samlet := kombinerUtfall grl emk }

/-- § 93 / EMK art. 3: et absolutt brudd på § 93 sperrer alltid i både Grunnloven og EMK,
    uansett om alle øvrige vilkår i §§ 94, 102, 104 og 113 er oppfylt. -/
theorem absolutt93OverstyrerAlleVilkår (s : TvangBarnFamilieSak)
    (h93 : s.brudd93Absolutt = .ja) :
    (vurderTvangBarnFamilie s).status93 = .nei ∧
    (vurderTvangBarnFamilie s).samlet = .sperretBegge := by
  simp [vurderTvangBarnFamilie, h93, motsatt, begge, kombinerUtfall]

/-- § 104 skjerper § 94: et tvangsinngrep som oppfyller samtlige fem vilkår i § 94/§ 113,
    sperres likevel dersom det berører et barn og bryter § 104. -/
theorem barn104SkjerperFrihetsberøvelse :
    ∃ s : TvangBarnFamilieSak,
      (vurderTvangBarnFamilie s).status94 = .ja ∧
      (vurderTvangBarnFamilie s).status104 = .nei ∧
      (vurderTvangBarnFamilie s).samlet = .sperretGrunnlov :=
  ⟨{ brudd93Absolutt := .nei, hjemmel113 := .ja, fremgang94 := .ja, nødvendig94 := .ja
     forholdsmessig94 := .ja, prøving94 := .ja, berørerBarn := true
     barnHørt104 := .nei, barnetsBeste104 := .ja, familieliv102 := .ja
     emkSikret := .ja }, rfl, rfl, rfl⟩

/-- Bro til `Rettigheter.frihet` og `Vern.vurder104`: § 94-delen i samspillsmodellen samsvarer
    eksakt med `Rettigheter.prøv _ frihet`. -/
theorem tvang94BroTilRettigheter (s : TvangBarnFamilieSak) :
    (vurderTvangBarnFamilie s).status94 =
      Rettigheter.prøv (fun
        | .hjemmel => s.hjemmel113
        | .fremgang => s.fremgang94
        | .nødvendig => s.nødvendig94
        | .forholdsmessig => s.forholdsmessig94
        | .prøving => s.prøving94
        | _ => .ukjent) Rettigheter.frihet := rfl

/-- Treverdig stabilitet for Konflikt 3. -/
theorem samspillStabil_tvang (a b : TvangBarnFamilieSak)
    (hb : a.berørerBarn = b.berørerBarn)
    (h0 : presiserer a.brudd93Absolutt b.brudd93Absolutt)
    (h1 : presiserer a.hjemmel113 b.hjemmel113)
    (h2 : presiserer a.fremgang94 b.fremgang94)
    (h3 : presiserer a.nødvendig94 b.nødvendig94)
    (h4 : presiserer a.forholdsmessig94 b.forholdsmessig94)
    (h5 : presiserer a.prøving94 b.prøving94)
    (h6 : presiserer a.barnHørt104 b.barnHørt104)
    (h7 : presiserer a.barnetsBeste104 b.barnetsBeste104)
    (h8 : presiserer a.familieliv102 b.familieliv102)
    (h9 : presiserer a.emkSikret b.emkSikret) :
    presisererUtfall (vurderTvangBarnFamilie a).samlet (vurderTvangBarnFamilie b).samlet := by
  unfold vurderTvangBarnFamilie
  rw [hb]
  have hs93 := motsatt_stabil h0
  have hs94 := begge_stabil h1 (begge_stabil h2 (begge_stabil h3 (begge_stabil h4 h5)))
  have hs104 := dersomKrev_stabil b.berørerBarn (begge_stabil h6 h7)
  exact kombinerUtfall_stabil
    (begge_stabil hs93 (begge_stabil hs94 (begge_stabil hs104 h8)))
    (begge_stabil hs93 h9)

/-! ## 5. Konflikt 4: Regulering, eiendomsvern (§ 105), tilbakevirkning (§ 97), likhet (§ 98) og prøving (§ 89) -/

/-- Inndata for samspillet mellom §§ 89, 97, 98, 105, 113 og EMK P1-1. -/
structure ReguleringEiendomSak where
  /-- Er sak reist for domstolene (§ 89)? -/
  sakReist89 : Bool
  /-- § 113: Grunnlag i lov for inngrepet. -/
  hjemmel113 : Rettigheter.Svar
  /-- § 97: Har loven forbudt tilbakevirkende kraft? (Ja = forbudet er brutt!) -/
  forbudtTilbakevirkning97 : Rettigheter.Svar
  /-- § 105: Innebærer tiltaket tvungen avståelse til offentlig bruk? -/
  avståelse105 : Bool
  /-- § 105: Ytes full erstatning av statskassen? -/
  fullErstatning105 : Rettigheter.Svar
  /-- § 98: Innebærer tiltaket forskjellsbehandling? -/
  forskjellsbehandling98 : Bool
  /-- § 98: Er forskjellsbehandlingen både saklig og forholdsmessig? -/
  sakligForholdsmessig98 : Rettigheter.Svar
  /-- EMK P1-1 (eiendomsvern): Er inngrepet lovlig og forholdsmessig under EMK? -/
  emkP1_1Forholdsmessig : Rettigheter.Svar
  deriving DecidableEq, Repr

structure ReguleringEiendomUtfall where
  prøvingsplikt89 : Bool
  status113 : Rettigheter.Svar
  status97 : Rettigheter.Svar
  status105 : Rettigheter.Svar
  status98 : Rettigheter.Svar
  statusEMK : Rettigheter.Svar
  samlet : KonfliktUtfall
  deriving DecidableEq, Repr

/-- Evaluerer samspillet mellom §§ 89, 97, 98, 105, 113 og EMK P1-1. -/
def vurderReguleringEiendom (s : ReguleringEiendomSak) : ReguleringEiendomUtfall :=
  let plikt := Domstoler.pliktTilPrøving s.sakReist89
  let s97 := motsatt s.forbudtTilbakevirkning97
  let s105 := dersomKrev s.avståelse105 s.fullErstatning105
  let s98 := dersomKrev s.forskjellsbehandling98 s.sakligForholdsmessig98
  let grl := begge s.hjemmel113 (begge s97 (begge s105 s98))
  let emk := begge s.hjemmel113 s.emkP1_1Forholdsmessig
  { prøvingsplikt89 := plikt
    status113 := s.hjemmel113
    status97 := s97
    status105 := s105
    status98 := s98
    statusEMK := emk
    samlet := kombinerUtfall grl emk }

/-- Bro til `Domstoler.kanAnvendes` og `Vern.oppfylt105`: projiserer feltene fra `s`
    direkte til `Domstoler.kanAnvendes` og `Vern.oppfylt105`. Forbudt tilbakevirkning (§ 97)
    eller avståelse med delvis utbetaling (`betalt < verdi`) sperrer selv med lovhjemmel (§ 113). -/
theorem reguleringTilbakevirkningOgErstatning (s : ReguleringEiendomSak) (verdi betalt : Nat) :
    (s.forbudtTilbakevirkning97 = .ja →
      (vurderReguleringEiendom s).samlet.erSperret = true ∧
      Domstoler.kanAnvendes .lovbestemmelse (decide (s.forbudtTilbakevirkning97 = .ja)) false = false) ∧
    (s.avståelse105 = true → s.fullErstatning105 = .nei → betalt < verdi →
      (vurderReguleringEiendom s).samlet.erSperret = true ∧
      Vern.oppfylt105 ⟨.urørlig, s.avståelse105, s.avståelse105, verdi⟩ ⟨betalt, 0⟩ = some false) := by
  have hBeggeNeiL : ∀ x, begge .nei x = .nei := fun x => by cases x <;> rfl
  have hBeggeNeiR : ∀ x, begge x .nei = .nei := fun x => by cases x <;> rfl
  constructor
  · intro h97
    refine ⟨?_, by simp [h97, Domstoler.kanAnvendes]⟩
    simp only [vurderReguleringEiendom, h97, motsatt, hBeggeNeiL, hBeggeNeiR]
    cases s.hjemmel113 <;> cases s.emkP1_1Forholdsmessig <;> decide
  · intro ha he hmindre
    refine ⟨?_, ?_⟩
    · simp only [vurderReguleringEiendom, ha, he, dersomKrev, ↓reduceIte, hBeggeNeiL, hBeggeNeiR]
      cases s.hjemmel113 <;> cases s.emkP1_1Forholdsmessig <;> decide
    · exact Vern.delvisErstatningErBrudd ⟨.urørlig, s.avståelse105, s.avståelse105, verdi⟩
        (by simp [Vern.omfattet105, ha]) ⟨betalt, 0⟩ hmindre

/-- Treverdig stabilitet for Konflikt 4. -/
theorem samspillStabil_regulering (a b : ReguleringEiendomSak)
    (ha : a.avståelse105 = b.avståelse105) (hf : a.forskjellsbehandling98 = b.forskjellsbehandling98)
    (h1 : presiserer a.hjemmel113 b.hjemmel113)
    (h2 : presiserer a.forbudtTilbakevirkning97 b.forbudtTilbakevirkning97)
    (h3 : presiserer a.fullErstatning105 b.fullErstatning105)
    (h4 : presiserer a.sakligForholdsmessig98 b.sakligForholdsmessig98)
    (h5 : presiserer a.emkP1_1Forholdsmessig b.emkP1_1Forholdsmessig) :
    presisererUtfall (vurderReguleringEiendom a).samlet (vurderReguleringEiendom b).samlet := by
  unfold vurderReguleringEiendom
  rw [ha, hf]
  have hs97 := motsatt_stabil h2
  have hs105 := dersomKrev_stabil b.avståelse105 h3
  have hs98 := dersomKrev_stabil b.forskjellsbehandling98 h4
  exact kombinerUtfall_stabil
    (begge_stabil h1 (begge_stabil hs97 (begge_stabil hs105 hs98)))
    (begge_stabil h1 h5)

end Grunnloven.Rettighetssamspill
