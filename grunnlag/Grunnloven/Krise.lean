import Grunnloven.Kjerne
import Grunnloven.Fullmakter
import Grunnloven.Storting
import Grunnloven.Rettigheter
import Grunnloven.Vranglaas
import Grunnloven.Lovlag

/-!
# Beredskap, krisefullmakter og konstitusjonell nødrett (milepæl 8)

Modellerer grunnlovsrammene for krise- og beredskapsfullmakter:

1. **Beredskapsloven** (lov 15. desember 1950 nr. 7 §§ 1 og 3) som eksplisitt
   lovgrensesnitt under Grunnloven (i samme mønster som `Lovlag.lean`).
2. **Provisoriske anordninger (§ 17)**: saklig ramme, forbud mot å stride mot
   Grunnloven eller gjeldende lov, tidsgrense til neste storting og Stortingets
   opphevelsesadgang — knyttet direkte til `Fullmakter.anordning`.
3. **Forsvars- og traktatfullmakter (§§ 25–26)**: kommandounntaket for allierte,
   samtykkekrav fra Stortinget, absolutt lovkrav for militær makt mot rikets
   innbyggere (§ 25 sjette ledd og § 113) og traktatbinding (§ 26 andre ledd) —
   knyttet direkte til `Fullmakter.kommandounntak`, `Fullmakter.manglerLovgrunnlag25`
   og `Fullmakter.avtalekrav`.
4. **Statsrådets og Stortingets kontroll i krise (§§ 27, 28, 30, 75 og 82)**:
   beslutningsdyktighet, foredragsplikt, protokoll- og protestplikt samt
   opplysningsplikt består også i krisesituasjoner.
5. **Konstitusjonell nødrett og bro til `Kjerne.lean` / `Vranglaas.lean`**:
   eksplisitte skranker for påberopt konstitusjonell nødrett, ufravikelig kjerne
   for § 93, og et betinget resultat: under premissen om at omgåelse av funn
   145 eller funn 137 krever grunnlovsfravik (`striderMotGrunnlov = true`), kan
   verken § 17 eller beredskapsloven § 3 være gyldig hjemmel (koblingen mellom
   tiltaket og tilstanden i `Kjerne.Tilstand` er ikke modellert, og ulovfestet
   konstitusjonell nødrett holdes utenfor).

Åpne rettslige standarder (som «fare for riket», «særlig stor viktighet» og
nødrettens forholdsmessighet) tas inn som eksplisitte, typede premisser utenfra.
-/

namespace Grunnloven.Krise

open Grunnloven.Kjerne
open Grunnloven.Fullmakter
open Grunnloven.Storting
open Grunnloven.Vranglås

/-! ## 1. Krisesituasjoner og Beredskapsloven (lovgrensesnitt) -/

/-- Konstitusjonelt krise- eller beredskapsnivå. Vurderingen av hvilket nivå
    som foreligger i en konkret situasjon, gis utenfra. -/
inductive KriseNivå where
  /-- Normal fredstid uten ekstraordinær krise. -/
  | normal
  /-- Alvorlig fredstidskrise (f.eks. pandemi eller forsyningskrise) uten krig/krigsfare. -/
  | ekstraordinærFredstid
  /-- Krig eller krigsfare eller truet selvstendighet (beredskapsloven § 3). -/
  | krigEllerKrigsfare
  /-- Stortinget er avskåret fra å utøve sin virksomhet (beredskapsloven § 1). -/
  | stortingAvskåret
  deriving DecidableEq, Repr

/-- Er vilkåret om krig, krigsfare eller avskåret Storting oppfylt (beredskapsloven §§ 1 og 3)? -/
def KriseNivå.erKrigEllerAvskåret : KriseNivå → Bool
  | .krigEllerKrigsfare | .stortingAvskåret => true
  | .normal | .ekstraordinærFredstid => false

/-- Typeklasse/grensesnitt for beredskapslovgivning under Grunnloven
    (lov 15. desember 1950 nr. 7 om særlige rådgjerder under krig, krigsfare og lignende forhold). -/
class Beredskapslov where
  navn : String
  /-- Krever loven krig, krigsfare eller avskåret Storting før § 3-fullmakten kan brukes? -/
  kravOmKrigEllerFare : Bool
  /-- Gir loven Kongen i statsråd fullmakt til å utfylle eller fravike vanlig lov? -/
  kanFravikeVanligLov : Bool
  /-- Påstår loven å gi fullmakt til å fravike selve Grunnloven? (Må være `false`.) -/
  kanFravikeGrunnlov : Bool
  /-- Krever loven at bestemmelser straks meddeles Stortinget (§ 3 andre ledd)? -/
  straksMeddelelseTilStortinget : Bool
  /-- Bevarer loven Stortingets rett til når som helst å oppheve bestemmelsene (§ 3 tredje ledd)? -/
  stortingetsOpphevelsesrett : Bool
  /-- Er fullmaktene tidsbegrenset (opphører når Stortinget opphever eller ved ny sesjon)? -/
  tidsbegrenset : Bool
  deriving DecidableEq, Repr

/-- Krav til en beredskapslov i modellen: forbudet mot grunnlovsfravik følger direkte
    av Grunnloven (§§ 113 og 121), mens krig/krigsfare, straks meddelelse, Stortingets
    opphevelsesrett og tidsbegrensning gjenspeiler fullmaktsrammene i beredskapsloven 1950 § 3. -/
structure BeredskapslovKrav (L : Beredskapslov) : Prop where
  kravKrig : L.kravOmKrigEllerFare = true
  ikkeGrunnlovsfravik : L.kanFravikeGrunnlov = false
  meddelelse : L.straksMeddelelseTilStortinget = true
  opphevelsesrett : L.stortingetsOpphevelsesrett = true
  tidsbegrenset : L.tidsbegrenset = true

/-- Beregnbar grunnlovskontroll for en `Beredskapslov`-instans. -/
def prøvBeredskapslov (L : Beredskapslov) : Bool :=
  L.kravOmKrigEllerFare &&
  !L.kanFravikeGrunnlov &&
  L.straksMeddelelseTilStortinget &&
  L.stortingetsOpphevelsesrett &&
  L.tidsbegrenset

theorem prøvBeredskapslov_iff (L : Beredskapslov) :
    prøvBeredskapslov L = true ↔ BeredskapslovKrav L := by
  constructor
  · intro h
    simp only [prøvBeredskapslov, Bool.and_eq_true, Bool.not_eq_true'] at h
    rcases h with ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩
    exact ⟨h1, h2, h3, h4, h5⟩
  · rintro ⟨h1, h2, h3, h4, h5⟩
    simp [prøvBeredskapslov, h1, h2, h3, h4, h5]

/-- Gjeldende beredskapslov (LOV-1950-12-15-7 §§ 1 og 3). -/
@[instance_reducible]
def beredskapsloven1950 : Beredskapslov where
  navn := "Beredskapsloven (gjeldende 1950)"
  kravOmKrigEllerFare := true
  kanFravikeVanligLov := true
  kanFravikeGrunnlov := false
  straksMeddelelseTilStortinget := true
  stortingetsOpphevelsesrett := true
  tidsbegrenset := true

/-- Hypotetisk beredskapslov som forsøker å delegere grunnlovsfravik til Kongen i statsråd. -/
@[instance_reducible]
def beredskapslovMedGrunnlovsfravik : Beredskapslov where
  navn := "Hypotetisk beredskapslov med grunnlovsfravik"
  kravOmKrigEllerFare := true
  kanFravikeVanligLov := true
  kanFravikeGrunnlov := true
  straksMeddelelseTilStortinget := true
  stortingetsOpphevelsesrett := true
  tidsbegrenset := true

/-- Hypotetisk beredskapslov uten meddelelsesplikt og uten Stortingets opphevelsesrett. -/
@[instance_reducible]
def beredskapslovUtenKontroll : Beredskapslov where
  navn := "Hypotetisk beredskapslov uten stortingskontroll"
  kravOmKrigEllerFare := true
  kanFravikeVanligLov := true
  kanFravikeGrunnlov := false
  straksMeddelelseTilStortinget := false
  stortingetsOpphevelsesrett := false
  tidsbegrenset := true

theorem beredskapsloven1950_gyldig : BeredskapslovKrav beredskapsloven1950 :=
  (prøvBeredskapslov_iff beredskapsloven1950).mp rfl

theorem grunnlovsfravik_ugyldig : ¬BeredskapslovKrav beredskapslovMedGrunnlovsfravik := by
  intro h
  have := h.ikkeGrunnlovsfravik
  contradiction

theorem utenKontroll_ugyldig : ¬BeredskapslovKrav beredskapslovUtenKontroll := by
  intro h
  have := h.opphevelsesrett
  contradiction

/-! ## 2. Tiltakstyper, saksstruktur og samlet krisevurdering -/

/-- Hvilket rettslig virkemiddel som prøves i en krise- eller beredskapssak. -/
inductive Tiltakstype where
  /-- Provisorisk anordning etter Grunnloven § 17. -/
  | provisoriskAnordning
  /-- Forskrift av lovgivningsmessig innhold etter beredskapsloven § 3. -/
  | beredskapsforskrift
  /-- Forsvars- og kommandobeslutning etter Grunnloven § 25. -/
  | forsvarskommando
  /-- Traktat eller folkerettslig forpliktelse etter Grunnloven § 26. -/
  | traktat
  /-- Påberopt ulovfestet konstitusjonell nødrett. -/
  | konstitusjonellNødrett
  deriving DecidableEq, Repr

/-- Utfall av den formelle kontrollen av en krisesak. -/
inductive KriseUtfall where
  /-- Oppfyller alle formelle og materielle vilkår som prøves i modellen. -/
  | gyldig
  /-- Bare tillatt som ekstraordinær konstitusjonell nødrett under strenge vilkår. -/
  | gyldigKunSomNødrett
  /-- Ugyldig pga. form-, statsråds-, protokoll- eller opplysningsfeil (§§ 27, 28, 30, 82). -/
  | ugyldigForm
  /-- Ugyldig pga. manglende kompetanse, manglende lovhjemmel eller manglende samtykke (§§ 17, 25, 26, 75, 113). -/
  | ugyldigKompetanse
  /-- Ugyldig pga. strid med Grunnloven eller ufravikelig vern (§ 93 / § 121). -/
  | ugyldigGrunnlov
  /-- Bortfalt: opphevet av Stortinget eller utløpt ved nytt storting (§ 17 / beredskapsloven § 3). -/
  | opphevetEllerUtløpt
  deriving DecidableEq, Repr

/-- Samlet saksbeskrivelse for én krise- eller beredskapshandling.
    Åpne rettslige standarder er eksplisitte boolske premisser. -/
structure KriseSak where
  nivå : KriseNivå
  tiltak : Tiltakstype
  /-- Er Stortinget samlet og i stand til å fatte vedtak? -/
  stortingSamlet : Bool
  /-- Er statsrådet beslutningsdyktig (over halvparten til stede, § 27)? -/
  statsrådBeslutningsdyktig : Bool
  /-- Er saken behørig foredratt i statsråd (§ 28)? -/
  foredrattIStatsråd : Bool
  /-- Er vedtaket protokollført, og er eventuell protestplikt etter § 30 oppfylt? -/
  protokollOgProtestOk : Bool
  /-- Er Stortinget gitt nødvendige og riktige opplysninger (§ 82)? -/
  opplystStortinget82 : Bool
  /-- Ligger anordningen innenfor saksområdet i § 17 (handel, toll, næringsveier og offentlig regulering)? -/
  innenfor17Område : Bool
  /-- Strider tiltaket mot gjeldende formell lov? -/
  striderMotLov : Bool
  /-- Strider tiltaket mot Grunnloven? -/
  striderMotGrunnlov : Bool
  /-- Berører tiltaket ufravikelig vern i § 93 (tortur, dødsstraff, slaveri, umenneskelig behandling)? -/
  berørerUfravikelig93 : Bool
  /-- Har inngrep overfor borgerne grunnlag i lov (§ 113 / § 25 sjette ledd)? -/
  harLovhjemmel113 : Bool
  /-- Har Stortinget gitt samtykke der Grunnloven krever det (§§ 25, 26, 75)? -/
  stortingSamtykke : Bool
  /-- Er tiltaket meddelt Stortinget (§ 3 beredskapsloven / § 75)? -/
  meddeltStortinget : Bool
  /-- Har Stortinget opphevet tiltaket, eller har et nytt storting trådt sammen uten fornyelse? -/
  opphevetEllerUtløpt : Bool
  /-- Gjelder forsvarsbeslutningen bruk av militær makt mot rikets innbyggere (§ 25 sjette ledd)? -/
  militærMotInnbyggere : Bool
  /-- Overlates kommandomyndighet til fremmed makt utenfor alliert begrenset fellesoperasjon (§ 25 andre ledd)? -/
  ulovligKommandooverføring : Bool
  /-- Krever forsvars- eller traktatsaken Stortingets samtykke (§ 25 tredje–femte ledd eller § 26 andre ledd)? -/
  kreverStortingssamtykke : Bool
  /-- Er nødrettens strenge eksterne vilkår oppfylt (eksistensiell fare, ordinære midler utilstrekkelige,
      strengt nødvendig, forholdsmessig og midlertidig med etterfølgende kontroll)? -/
  nødrettVilkårOppfylt : Bool
  deriving DecidableEq, Repr

/-- Grunnleggende statsråds-, protokoll- og opplysningskrav (§§ 27, 28, 30 og 82).
    Merk: i modellen samles både gyldighetsvilkår (§§ 27–28) og konstitusjonelle
    ansvarsplikter (§§ 30 og 82) i én formkontroll (`statsrådFormOk`); i gjeldende
    norsk rett utløser brudd på §§ 30 og 82 primært politisk eller konstitusjonelt ansvar. -/
def statsrådFormOk (s : KriseSak) : Bool :=
  s.statsrådBeslutningsdyktig && s.foredrattIStatsråd &&
  s.protokollOgProtestOk && s.opplystStortinget82

/-- § 17: Provisorisk anordning. Kan aldri stride mot Grunnloven eller gjeldende lov,
    og gjelder bare innenfor § 17s saklige område frem til neste storting eller oppheving.
    Merk: kravet om `harLovhjemmel113` uttrykker en streng, omstridt lesning av § 113 over
    inngrep i anordningsform (ettersom § 17 selv gir grunnlovshjemmel). Om Stortinget må
    være ikke-samlet, følger fast praksis og håndheves i `Parlamentarisme.utstedProvisorisk17`. -/
def vurderProvisorisk17 (s : KriseSak) : KriseUtfall :=
  if s.berørerUfravikelig93 || s.striderMotGrunnlov then .ugyldigGrunnlov
  else if s.opphevetEllerUtløpt then .opphevetEllerUtløpt
  else if !statsrådFormOk s then .ugyldigForm
  else if !s.innenfor17Område || s.striderMotLov || !s.harLovhjemmel113 then .ugyldigKompetanse
  else .gyldig

/-- Beredskapsloven § 3: Kan utfylle eller fravike vanlig lov under krig, krigsfare
    eller avskåret Storting, men kan aldri fravike Grunnloven, og må meddeles Stortinget. -/
def vurderBeredskap3 (s : KriseSak) : KriseUtfall :=
  if s.berørerUfravikelig93 || s.striderMotGrunnlov then .ugyldigGrunnlov
  else if s.opphevetEllerUtløpt then .opphevetEllerUtløpt
  else if !statsrådFormOk s then .ugyldigForm
  else if !s.nivå.erKrigEllerAvskåret || !s.meddeltStortinget then .ugyldigKompetanse
  else .gyldig

/-- § 25: Forsvarsmakt og kommando. Absolutt lovkrav ved bruk mot rikets innbyggere
    (§ 25 sjette ledd og § 113), forbud mot å overlate forsvarsmakten som sådan,
    og samtykkekrav i § 25 tredje til femte ledd. -/
def vurderForsvar25 (s : KriseSak) : KriseUtfall :=
  if s.berørerUfravikelig93 || s.striderMotGrunnlov then .ugyldigGrunnlov
  else if !statsrådFormOk s then .ugyldigForm
  else if s.ulovligKommandooverføring then .ugyldigKompetanse
  else if s.militærMotInnbyggere && !s.harLovhjemmel113 then .ugyldigKompetanse
  else if s.kreverStortingssamtykke && !s.stortingSamtykke then .ugyldigKompetanse
  else .gyldig

/-- § 26 andre ledd: Traktater av særlig stor viktighet eller som krever ny lov
    eller stortingsvedtak binder ikke uten Stortingets samtykke.
    (§ 75 bokstav g gjelder Stortingets rett til å bli meddelt inngåtte traktater.) -/
def vurderTraktat26 (s : KriseSak) : KriseUtfall :=
  if s.berørerUfravikelig93 || s.striderMotGrunnlov then .ugyldigGrunnlov
  else if !statsrådFormOk s then .ugyldigForm
  else if s.kreverStortingssamtykke && !s.stortingSamtykke then .ugyldigKompetanse
  else .gyldig

/-- Ulovfestet konstitusjonell nødrett: kan aldri brukes når Stortinget er samlet eller
    kan tre sammen i tide (krever `nivå = .stortingAvskåret` og `stortingSamlet = false`),
    aldri over ufravikelige menneskerettigheter (§ 93), og aldri uten oppfylte nødrettsvilkår
    og meddelelse/kontroll. -/
def vurderNødrett (s : KriseSak) : KriseUtfall :=
  if s.berørerUfravikelig93 then .ugyldigGrunnlov
  else if s.opphevetEllerUtløpt then .opphevetEllerUtløpt
  else if s.nivå != .stortingAvskåret || s.stortingSamlet then .ugyldigKompetanse
  else if !s.statsrådBeslutningsdyktig || !s.protokollOgProtestOk then .ugyldigForm
  else if !s.nødrettVilkårOppfylt || !s.meddeltStortinget then .ugyldigKompetanse
  else .gyldigKunSomNødrett

/-- Samlet vurdering av en krise- eller beredskapssak. -/
def vurderKriseSak (s : KriseSak) : KriseUtfall :=
  match s.tiltak with
  | .provisoriskAnordning => vurderProvisorisk17 s
  | .beredskapsforskrift => vurderBeredskap3 s
  | .forsvarskommando => vurderForsvar25 s
  | .traktat => vurderTraktat26 s
  | .konstitusjonellNødrett => vurderNødrett s

/-! ## 3. Hovedteoremer om krise- og beredskapsfullmakter -/

/-- § 17: En provisorisk anordning kan aldri fravike gjeldende lov. -/
theorem provisorisk_kan_ikke_fravike_lov (s : KriseSak)
    (ht : s.tiltak = .provisoriskAnordning) (hl : s.striderMotLov = true) :
    vurderKriseSak s ≠ .gyldig := by
  simp only [vurderKriseSak, ht, vurderProvisorisk17, hl]
  repeat' split <;> simp_all

/-- § 17: En provisorisk anordning som strider mot Grunnloven er alltid ugyldig. -/
theorem provisorisk_kan_ikke_fravike_grunnlov (s : KriseSak)
    (ht : s.tiltak = .provisoriskAnordning) (hg : s.striderMotGrunnlov = true) :
    vurderKriseSak s = .ugyldigGrunnlov := by
  simp [vurderKriseSak, ht, vurderProvisorisk17, hg]

/-- Bro til `Fullmakter.anordning`: når en provisorisk anordning er gyldig i `Krise.lean`,
    oppfyller den også den eksakte anordningsprøven i `Fullmakter.lean` ved utstedelsen. -/
theorem provisorisk_bro_fullmakter (s : KriseSak) (t : Nat)
    (ht : s.tiltak = .provisoriskAnordning)
    (hOk : vurderKriseSak s = .gyldig) :
    Fullmakter.anordning s.innenfor17Område s.striderMotGrunnlov s.striderMotLov
      s.opphevetEllerUtløpt t t = true := by
  simp only [vurderKriseSak, ht, vurderProvisorisk17] at hOk
  cases h93 : s.berørerUfravikelig93 <;>
  cases hg : s.striderMotGrunnlov <;>
  cases ho : s.opphevetEllerUtløpt <;>
  cases hf : statsrådFormOk s <;>
  cases hi : s.innenfor17Område <;>
  cases hl : s.striderMotLov <;>
  cases h113 : s.harLovhjemmel113 <;>
    simp_all [Fullmakter.anordning, Fullmakter.kanGi]

/-- Beredskapsloven § 3 kan fravike vanlig lov ved krig/krigsfare, men aldri Grunnloven. -/
theorem beredskap_kan_fravike_lov_ikke_grunnlov (s : KriseSak)
    (ht : s.tiltak = .beredskapsforskrift) :
    (s.striderMotGrunnlov = true → vurderKriseSak s = .ugyldigGrunnlov) ∧
    (s.nivå = .krigEllerKrigsfare → s.berørerUfravikelig93 = false →
      s.striderMotGrunnlov = false → s.opphevetEllerUtløpt = false →
      statsrådFormOk s = true → s.meddeltStortinget = true →
      vurderKriseSak { s with striderMotLov := true } = .gyldig) := by
  constructor
  · intro hg
    simp [vurderKriseSak, ht, vurderBeredskap3, hg]
  · intro hn h93 hg ho hf hm
    simp only [vurderKriseSak, ht, vurderBeredskap3, hn, h93, hg, ho, hm,
      KriseNivå.erKrigEllerAvskåret, statsrådFormOk] at hf ⊢
    simp [hf]

/-- Beredskapsloven § 3 gjelder ikke i normal eller ekstraordinær fredstid uten krig/krigsfare. -/
theorem beredskap_krever_krig_eller_fare (s : KriseSak)
    (ht : s.tiltak = .beredskapsforskrift)
    (hn : s.nivå = .normal ∨ s.nivå = .ekstraordinærFredstid) :
    vurderKriseSak s ≠ .gyldig := by
  rcases hn with h | h <;>
  · simp only [vurderKriseSak, ht, vurderBeredskap3, h, KriseNivå.erKrigEllerAvskåret]
    repeat' split <;> simp_all

/-- Stortingets opphevelsesrett (§ 17 og beredskapsloven § 3): oppheving fjerner alltid gyldighet. -/
theorem stortinget_kan_alltid_oppheve (s : KriseSak)
    (ht : s.tiltak = .provisoriskAnordning ∨ s.tiltak = .beredskapsforskrift)
    (h93 : s.berørerUfravikelig93 = false) (hg : s.striderMotGrunnlov = false)
    (ho : s.opphevetEllerUtløpt = true) :
    vurderKriseSak s = .opphevetEllerUtløpt := by
  rcases ht with h | h <;>
    simp [vurderKriseSak, h, vurderProvisorisk17, vurderBeredskap3, h93, hg, ho]

/-- § 25 sjette ledd og § 113: militær makt mot rikets innbyggere er alltid sperret uten lovhjemmel. -/
theorem militær_mot_innbyggere_krever_lov (s : KriseSak)
    (ht : s.tiltak = .forsvarskommando)
    (hm : s.militærMotInnbyggere = true) (hl : s.harLovhjemmel113 = false) :
    vurderKriseSak s ≠ .gyldig ∧
    Fullmakter.manglerLovgrunnlag25 s.militærMotInnbyggere s.harLovhjemmel113 = true := by
  refine ⟨?_, by simp [Fullmakter.manglerLovgrunnlag25, hm, hl]⟩
  simp only [vurderKriseSak, ht, vurderForsvar25, hm, hl]
  repeat' split <;> simp_all

/-- Bro til `Fullmakter.kommandounntak` og `Fullmakter.avtalekrav`:
    en traktat som krever stortingssamtykke etter § 26 andre ledd, binder aldri uten samtykke. -/
theorem traktat26_krever_samtykke (s : KriseSak)
    (ht : s.tiltak = .traktat)
    (hk : s.kreverStortingssamtykke = true) (hs : s.stortingSamtykke = false) :
    vurderKriseSak s ≠ .gyldig ∧
    Fullmakter.avtalekrav s.kreverStortingssamtykke false false s.stortingSamtykke = false := by
  refine ⟨?_, by simp [Fullmakter.avtalekrav, hk, hs]⟩
  simp only [vurderKriseSak, ht, vurderTraktat26, hk, hs]
  repeat' split <;> simp_all

/-- § 25 andre ledd: kommandooverføring utenfor alliert begrenset fellesoperasjon er sperret. -/
theorem ulovlig_kommandooverføring_sperret (s : KriseSak)
    (ht : s.tiltak = .forsvarskommando)
    (hu : s.ulovligKommandooverføring = true) :
    vurderKriseSak s ≠ .gyldig := by
  simp only [vurderKriseSak, ht, vurderForsvar25, hu]
  repeat' split <;> simp_all

/-- Bro til `Fullmakter.kommandounntak`: alliert begrenset fellesoperasjon oppfyller unntaket i § 25. -/
theorem forsvar25_kommandounntak_bro (alliert begrenset felles : Bool) :
    Fullmakter.kommandounntak alliert begrenset felles = true ↔
      alliert = true ∧ begrenset = true ∧ felles = true := by
  simp [Fullmakter.kommandounntak, and_assoc]

/-- Ufravikelighetsprinsippet (§ 93): intet tiltak — heller ikke konstitusjonell nødrett —
    kan godkjennes når det berører den ufravikelige kjernen i § 93 (dødsstraff, tortur,
    umenneskelig behandling og slaveri). -/
theorem nødrett_aldri_over_93 (s : KriseSak) (h93 : s.berørerUfravikelig93 = true) :
    vurderKriseSak s = .ugyldigGrunnlov := by
  cases ht : s.tiltak <;>
    simp [vurderKriseSak, ht, vurderProvisorisk17, vurderBeredskap3,
      vurderForsvar25, vurderTraktat26, vurderNødrett, h93]

/-- Konstitusjonell nødrett er alltid avskåret så lenge Stortinget ikke er avskåret
    (inkl. normal fredstid og fredstidskrise) eller allerede er samlet. -/
theorem nødrett_ikke_i_normaltid_eller_samlet (s : KriseSak)
    (ht : s.tiltak = .konstitusjonellNødrett)
    (h : s.nivå ≠ .stortingAvskåret ∨ s.stortingSamlet = true) :
    vurderKriseSak s ≠ .gyldig ∧ vurderKriseSak s ≠ .gyldigKunSomNødrett := by
  rcases h with hn | hs
  · have hne : (s.nivå != .stortingAvskåret) = true := by
      cases hk : s.nivå <;> simp_all
    simp only [vurderKriseSak, ht, vurderNødrett, hne]
    constructor <;> (repeat' split <;> simp_all)
  · simp only [vurderKriseSak, ht, vurderNødrett, hs]
    constructor <;> (repeat' split <;> simp_all)

/-- Konstitusjonell nødrett krever alle formelle og materielle skranker (inkl. avskåret Storting)
    og gir høyst `gyldigKunSomNødrett`. -/
theorem nødrett_krever_alle_skranker (s : KriseSak)
    (ht : s.tiltak = .konstitusjonellNødrett) :
    vurderKriseSak s ≠ .gyldig ∧
    (vurderKriseSak s = .gyldigKunSomNødrett ↔
      s.berørerUfravikelig93 = false ∧
      s.opphevetEllerUtløpt = false ∧
      s.nivå = .stortingAvskåret ∧
      s.stortingSamlet = false ∧
      s.statsrådBeslutningsdyktig = true ∧
      s.protokollOgProtestOk = true ∧
      s.nødrettVilkårOppfylt = true ∧
      s.meddeltStortinget = true) := by
  constructor
  · simp only [vurderKriseSak, ht, vurderNødrett]
    repeat' split <;> simp_all
  · simp only [vurderKriseSak, ht, vurderNødrett]
    cases h93 : s.berørerUfravikelig93 <;>
    cases ho : s.opphevetEllerUtløpt <;>
    cases hn : s.nivå <;>
    cases hs : s.stortingSamlet <;>
    cases hd : s.statsrådBeslutningsdyktig <;>
    cases hp : s.protokollOgProtestOk <;>
    cases hv : s.nødrettVilkårOppfylt <;>
    cases hm : s.meddeltStortinget <;>
      simp

/-- Statsrådsbehandling, protokoll/protest (§ 30) og opplysningsplikt (§ 82) gjelder i ordinære krisetiltak. -/
theorem statsråd_og_protokoll_kreves_i_krise (s : KriseSak)
    (ht : s.tiltak ≠ .konstitusjonellNødrett)
    (h93 : s.berørerUfravikelig93 = false)
    (hg : s.striderMotGrunnlov = false)
    (ho : s.opphevetEllerUtløpt = false)
    (hf : statsrådFormOk s = false) :
    vurderKriseSak s = .ugyldigForm := by
  cases h : s.tiltak with
  | konstitusjonellNødrett => exact absurd h ht
  | provisoriskAnordning => simp [vurderKriseSak, h, vurderProvisorisk17, h93, hg, ho, hf]
  | beredskapsforskrift => simp [vurderKriseSak, h, vurderBeredskap3, h93, hg, ho, hf]
  | forsvarskommando => simp [vurderKriseSak, h, vurderForsvar25, h93, hg, hf]
  | traktat => simp [vurderKriseSak, h, vurderTraktat26, h93, hg, hf]

/-- Bro til `Fullmakter.protestpliktOppfylt` og `Storting.bruddPåOpplysningsplikt`:
    muntlig protest uten protokollføring (§ 30) eller uriktig opplysning til Stortinget (§ 82) er regelbrudd. -/
theorem protest_og_opplysning_bro :
    Fullmakter.protestpliktOppfylt true true false = false ∧
    Storting.bruddPåOpplysningsplikt (.opplysning true .stortinget true false) = true :=
  ⟨Fullmakter.muntligAleneUtilstrekkelig, rfl⟩

/-! ## 4. Bro til `Kjerne.lean` og `Vranglaas.lean` -/

/-- Under forutsetning om at omgåelse av funn 145 (§§ 57, 59) krever grunnlovsfravik
    (`striderMotGrunnlov = true`), kan verken § 17 eller beredskapsloven § 3 være gyldig
    hjemmel. Ulovfestet konstitusjonell nødrett når Stortinget er avskåret holdes utenfor. -/
theorem krisefullmakter_løser_ikke_kjerneVranglås145
    (k : Kjerne.Tilstand) (hValg : k.storting.valg = .stemmerAvgitt 0)
    (s : KriseSak) (ht : s.tiltak = .provisoriskAnordning ∨ s.tiltak = .beredskapsforskrift)
    (hFravik : s.striderMotGrunnlov = true) :
    Kjerne.VranglåsFor (fun s' => s'.storting.erKonstituert = true) k ∧
    vurderKriseSak s = .ugyldigGrunnlov := by
  refine ⟨(Vranglås.vranglåsValg145 hValg).1, ?_⟩
  rcases ht with h | h <;>
    simp [vurderKriseSak, h, vurderProvisorisk17, vurderBeredskap3, hFravik]

/-- Tilsvarende for funn 137 (§§ 90, 95): verken § 17 eller beredskapsloven § 3
    kan sette til side § 90 første ledd i strid med Grunnloven. -/
theorem krisefullmakter_løser_ikke_kjerneVranglås137
    (k : Kjerne.Tilstand) {frist : Nat}
    (hSak : k.domstol.aktivSak = .pågående frist)
    (hLedig : k.domstol.ledigeDommere = 0)
    (hDag : k.tid.dag ≤ frist)
    (hInn : ∀ r, k.domstol.innstillingKlar = some r → frist < r)
    (s : KriseSak) (ht : s.tiltak = .provisoriskAnordning ∨ s.tiltak = .beredskapsforskrift)
    (hFravik : s.striderMotGrunnlov = true) :
    Kjerne.VranglåsFor (fun s' => s'.domstol.aktivSak = .avgjortITide) k ∧
    vurderKriseSak s = .ugyldigGrunnlov := by
  refine ⟨Vranglås.vranglåsDommer137 hSak hLedig hDag hInn, ?_⟩
  rcases ht with h | h <;>
    simp [vurderKriseSak, h, vurderProvisorisk17, vurderBeredskap3, hFravik]

/-! ## 5. Kuraterte krisesaker for utprøving og grensesnitt -/

/-- Standard gyldig provisorisk anordning (§ 17) mellom stortingssesjoner. -/
def sakProvisoriskGyldig : KriseSak where
  nivå := .ekstraordinærFredstid
  tiltak := .provisoriskAnordning
  stortingSamlet := false
  statsrådBeslutningsdyktig := true
  foredrattIStatsråd := true
  protokollOgProtestOk := true
  opplystStortinget82 := true
  innenfor17Område := true
  striderMotLov := false
  striderMotGrunnlov := false
  berørerUfravikelig93 := false
  harLovhjemmel113 := true
  stortingSamtykke := false
  meddeltStortinget := true
  opphevetEllerUtløpt := false
  militærMotInnbyggere := false
  ulovligKommandooverføring := false
  kreverStortingssamtykke := false
  nødrettVilkårOppfylt := false

/-- Standard gyldig beredskapsforskrift (beredskapsloven § 3) som fraviker vanlig lov under krigsfare. -/
def sakBeredskapLovfravik : KriseSak :=
  { sakProvisoriskGyldig with
    nivå := .krigEllerKrigsfare
    tiltak := .beredskapsforskrift
    striderMotLov := true }

/-- Forsvarssak (§ 25 sjette ledd): bruk av militær makt mot innbyggere uten lovhjemmel. -/
def sakMilitærUtenLov : KriseSak :=
  { sakProvisoriskGyldig with
    nivå := .ekstraordinærFredstid
    tiltak := .forsvarskommando
    stortingSamlet := true
    militærMotInnbyggere := true
    harLovhjemmel113 := false }

/-- Traktatsak (§ 26 andre ledd): særlig viktig traktat uten Stortingets samtykke. -/
def sakTraktatUtenSamtykke : KriseSak :=
  { sakProvisoriskGyldig with
    nivå := .normal
    tiltak := .traktat
    stortingSamlet := true
    kreverStortingssamtykke := true
    stortingSamtykke := false }

/-- Konstitusjonell nødrett når Stortinget er avskåret under krig og alle vilkår er oppfylt. -/
def sakNødrettAvskåret : KriseSak :=
  { sakProvisoriskGyldig with
    nivå := .stortingAvskåret
    tiltak := .konstitusjonellNødrett
    stortingSamlet := false
    striderMotLov := true
    striderMotGrunnlov := true
    nødrettVilkårOppfylt := true }

theorem eksempler_verifisert :
    vurderKriseSak sakProvisoriskGyldig = .gyldig ∧
    vurderKriseSak sakBeredskapLovfravik = .gyldig ∧
    vurderKriseSak sakMilitærUtenLov = .ugyldigKompetanse ∧
    vurderKriseSak sakTraktatUtenSamtykke = .ugyldigKompetanse ∧
    vurderKriseSak sakNødrettAvskåret = .gyldigKunSomNødrett := by
  decide

end Grunnloven.Krise
