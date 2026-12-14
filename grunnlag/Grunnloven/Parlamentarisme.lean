import Grunnloven.Kjerne
import Grunnloven.Storting
import Grunnloven.Krise

/-!
# Parlamentarisme, budsjettlås og krisestyring (milepæl 8)

Utvider tilstandsmaskinen over `Grunnloven.Kjerne` til parlamentarisme og
budsjettprosess etter Grunnloven §§ 15, 73, 75 a, 75 d og 82, sammen med
samspillet mot § 17 (provisoriske anordninger) og beredskapsloven § 3:

1. **Negativ parlamentarisme (§ 15)**: En mindretallsregjering kan styre uten
   eget flertall på Stortinget (f.eks. 60 av 169 mandater), så lenge intet
   flertall (≥ 85 ved fullt oppmøte) vedtar mistillit og intet tapt
   kabinettspørsmål utløser avgangsplikt.
2. **Budsjett- og skattemakt (§§ 75 d og 75 a)**: Ordinære statsutgifter krever
   vedtatt budsjett eller midlertidig bevilgningsfullmakt fra Stortinget;
   skattevedtak utløper ved utgangen av det neste året (`Storting.innenSkattefrist`).
3. **Budsjettlås som løsbar sperre**: Når en mindretallsregjering møter en
   splittet opposisjon som forkaster budsjettet uten å felle regjeringen,
   sperres ordinære utbetalinger. Vi beviser konstruktivt at budsjettlåsen
   likevel er en **løsbar sperre** (ikke en grunnlovsvranglås som funn 145):
   den kan løses ved budsjettforlik i Stortinget, ved midlertidig
   bevilgningsfullmakt, eller ved kabinettspørsmål/mistillit og regjeringsskifte.
4. **Opplysningsplikt (§ 82)**: Fremleggelse av budsjett med tilbakeholdte
   nødvendige opplysninger bryter § 82 (`Storting.bruddPåOpplysningsplikt`) og
   sperrer vedtak inntil opplysningene rettes.
5. **Krisegrenser (§ 17 og beredskapsloven § 3)**: Provisorisk anordning kan
   aldri brukes mens Stortinget er samlet eller til å overprøve Stortingets
   budsjettvedtak; beredskapsforskrift kan aldri fravike Grunnloven og kan
   oppheves av Stortinget så snart det er samlet.
-/

namespace Grunnloven.Parlamentarisme

open Grunnloven.Kjerne
open Grunnloven.Storting
open Grunnloven.Krise

/-! ## 1. Tilstandstyper for parlamentarisme, budsjett og krise -/

/-- Status for statsbudsjettet i inneværende budsjettår (§§ 75 d og 82). -/
inductive BudsjettStatus where
  | ikkeFremmet
  | fremlagt (opplyst82 : Bool)
  | forkastet
  | midlertidigFullmakt
  | vedtatt
  deriving DecidableEq, Repr

/-- Status for aktivt krisetiltak (§ 17 eller beredskapsloven § 3). -/
inductive KriseTiltakStatus where
  | ingen
  | provisorisk17Aktiv
  | beredskap3Aktiv
  | opphevetAvStortinget
  deriving DecidableEq, Repr

/-- Samlet tilstand for parlamentarisme, budsjettprosess og krisestyring.
    Forutsetter 169 representanter på Stortinget (§ 57) ved fullt oppmøte (169). -/
structure ParlTilstand where
  /-- Inneværende år (f.eks. 2026). -/
  år : Nat
  /-- Året for siste gyldige skattevedtak etter § 75 a. -/
  skattevedtakÅr : Nat
  /-- Antall mandater bak regjeringen (0–169). Under 85 er mindretallsregjering. -/
  regjeringsMandater : Nat
  /-- Antall mandater i opposisjonsblokk A og B (for illustrasjon av splittet opposisjon). -/
  opposisjonAMandater : Nat
  opposisjonBMandater : Nat
  /-- Er Stortinget samlet og konstituert? -/
  stortingSamlet : Bool
  /-- Mistillit vedtatt av Stortinget etter § 15? -/
  mistillit : Bool
  /-- Har regjeringen stilt kabinettspørsmål i budsjettsaken? -/
  kabinettspørsmålStilt : Bool
  /-- Falt regjeringens forslag etter stilt kabinettspørsmål? -/
  kabinettspørsmålTapt : Bool
  /-- Har regjeringen søkt avskjed? -/
  avskjedSøkt : Bool
  /-- Har Kongen innvilget avskjeden (regjeringen har fratrådt)? -/
  fratrådt : Bool
  /-- Status for inneværende års statsbudsjett (§ 75 d). -/
  budsjett : BudsjettStatus
  /-- Er ordinære utbetalinger gjennomført i dette budsjettåret? -/
  utbetaltIÅr : Bool
  /-- Foreligger det urettet brudd på opplysningsplikten i § 82? -/
  opplysningsbrudd82 : Bool
  /-- Gjeldende krise- eller beredskapsnivå. -/
  kriseNivå : KriseNivå
  /-- Status for aktivt krisetiltak. -/
  kriseTiltak : KriseTiltakStatus
  deriving DecidableEq, Repr

/-- § 73 og § 57: Vanlig flertall **ved fullt oppmøte** (169 avgitte stemmer) er minst 85 stemmer.
    Ved lavere lovlig oppmøte (minst 85 fremmøtte etter § 73) avgjør vanlig flertall av de
    avgitte stemmene (`Storting.flertall`), slik at f.eks. 84 mot 76 ved 160 stemmer også gir flertall. -/
def harFlertall (stemmer : Nat) : Bool :=
  decide (85 ≤ stemmer ∧ stemmer ≤ 169)

/-- Bro til `Storting.flertall`: `harFlertall` samsvarer eksakt med `Storting.flertall`
    ved fullt oppmøte (169 avgitte stemmer). -/
theorem harFlertall_bro_storting (stemmer : Nat) :
    harFlertall stemmer = Storting.flertall stemmer 169 := by
  simp only [harFlertall, Storting.flertall]
  by_cases h1 : stemmer ≤ 169 <;> by_cases h2 : 85 ≤ stemmer <;> simp [h1, h2] <;> omega

/-- Er regjeringen en mindretallsregjering (færre enn 85 mandater av 169)? -/
def ParlTilstand.erMindretallsregjering (s : ParlTilstand) : Bool :=
  decide (s.regjeringsMandater < 85)

/-- Plikter regjeringen å søke avskjed? Mistillit følger av § 15, mens kabinettspørsmål
    hviler på fast parlamentarisk praksis knyttet til § 15 og modelleres her likt. -/
def ParlTilstand.måSøkeAvskjed (s : ParlTilstand) : Bool :=
  s.mistillit || s.kabinettspørsmålTapt

/-- Kan regjeringen drive ordinær politisk og utøvende virksomhet (negativ parlamentarisme)? -/
def ParlTilstand.kanStyre (s : ParlTilstand) : Bool :=
  !s.fratrådt && !s.måSøkeAvskjed

/-- § 75 d: Har staten lovlig bevilgningsgrunnlag for ordinære utgifter nå? -/
def ParlTilstand.harBevilgning (s : ParlTilstand) : Bool :=
  match s.budsjett with
  | .vedtatt | .midlertidigFullmakt => true
  | _ => false

/-- § 75 a: Gjelder siste skattevedtak fortsatt i inneværende år?
    Direkte koblet til `Storting.innenSkattefrist`. -/
def ParlTilstand.gyldigSkatt (s : ParlTilstand) : Bool :=
  Storting.innenSkattefrist s.skattevedtakÅr s.år

/-- Projeksjon fra `ParlTilstand` til en tilsvarende `Kjerne.Tilstand` (bro til `Kjerne.lean`). -/
def ParlTilstand.tilKjerneTilstand (s : ParlTilstand) : Kjerne.Tilstand :=
  { Kjerne.standardTilstand with
    tid := { Kjerne.standardTilstand.tid with
      dato := { år := s.år, måned := 10, dag := 1 } }
    regjering := { Kjerne.standardTilstand.regjering with
      mistillit := if s.mistillit then .samlet else .ingen
      avskjedSøkt := s.avskjedSøkt
      fratrådt := s.fratrådt }
    storting := { Kjerne.standardTilstand.storting with
      samlet := s.stortingSamlet } }

/-! ## 2. Handlinger og overgangsfunksjon -/

/-- Alle handlinger i parlamentarisme-, budsjett- og krise-tilstandsmaskinen. -/
inductive ParlHandling where
  /-- Regjeringen fremmer statsbudsjett. `opplyst82` angir om alle nødvendige opplysninger er gitt (§ 82). -/
  | fremBudsjett (opplyst82 : Bool)
  /-- Regjeringen retter manglende opplysninger overfor Stortinget (§ 82). -/
  | rettOpplysninger82
  /-- Stortinget vedtar budsjettet med `støtteMandater` stemmer (§§ 73, 75 d). -/
  | vedtaBudsjett (støtteMandater : Nat)
  /-- Stortinget forkaster budsjettforslaget (§ 75 d; utløser avgangsplikt hvis kabinettspørsmål er stilt). -/
  | forkastBudsjett
  /-- Stortinget vedtar midlertidig bevilgningsfullmakt for løpende utgifter (§ 75 d). -/
  | vedtaMidlertidigBevilgning (støtteMandater : Nat)
  /-- Stortinget vedtar eller fornyer skattevedtaket for inneværende år (§ 75 a). -/
  | vedtaSkatter (støtteMandater : Nat)
  /-- Regjeringen stiller kabinettspørsmål på budsjettforslaget. -/
  | stillKabinettspørsmål
  /-- Stortinget stemmer over mistillit etter § 15 med `stemmerFor` stemmer. -/
  | vedtaMistillit (stemmerFor : Nat)
  /-- Regjeringen søker avskjed (§ 15 / kabinettspørsmål). -/
  | søkAvskjed
  /-- Kongen innvilger avskjedssøknaden (§ 15). -/
  | innvilgAvskjed
  /-- Kongen utnevner en ny regjering med `mandater` bak seg (§ 12, negativ parlamentarisme). -/
  | utnevnNyRegjering (mandater : Nat)
  /-- Utbetaling av ordinære statsutgifter (krever vedtatt budsjett eller midlertidig fullmakt, § 75 d). -/
  | utbetalOrdinæreUtgifter
  /-- Innkreving av pålagte skatter (krever gyldig skattevedtak innen § 75 a-fristen). -/
  | innkrevSkatter
  /-- Kongen i statsråd utsteder provisorisk anordning (§ 17; sperret når Stortinget er samlet eller i lovstrid). -/
  | utstedProvisorisk17 (striderMotLov : Bool)
  /-- Kongen i statsråd utsteder beredskapsforskrift (beredskapsloven § 3; sperret ved grunnlovsstrid eller i fredstid). -/
  | utstedBeredskapsforskrift (striderMotGrunnlov : Bool)
  /-- Stortinget opphever et aktivt krisetiltak (§ 17 / beredskapsloven § 3 / § 75). -/
  | opphevKriseTiltak
  /-- Stortinget trer sammen igjen (§§ 68–69). En provisorisk anordning (§ 17) bortfaller
      ved sammentreden, mens en beredskapsforskrift (§ 3) består til Stortinget opphever den. -/
  | samleStortinget
  /-- Overgang til neste kalenderår (forenklet budsjettårsskifte; i norsk praksis vedtas
      budsjettet før årsskiftet, men her prøves utløp av skattevedtak etter § 75 a). -/
  | gåTilNesteÅr
  deriving DecidableEq, Repr

/-- Beregnbar overgangsfunksjon for parlamentarisme- og budsjettmaskinen. -/
def utførParlSteg (s : ParlTilstand) (h : ParlHandling) : Option ParlTilstand :=
  match h with
  | .fremBudsjett opplyst82 =>
    if s.stortingSamlet && s.kanStyre &&
        (s.budsjett == .ikkeFremmet || s.budsjett == .forkastet) then
      some { s with
        budsjett := .fremlagt opplyst82
        opplysningsbrudd82 := !opplyst82
        kabinettspørsmålStilt := false }
    else none

  | .rettOpplysninger82 =>
    if s.stortingSamlet && !s.fratrådt && s.opplysningsbrudd82 then
      let nyttBudsjett := match s.budsjett with
        | .fremlagt false => .fremlagt true
        | annen => annen
      some { s with budsjett := nyttBudsjett, opplysningsbrudd82 := false }
    else none

  | .vedtaBudsjett støtte =>
    -- §§ 73, 75 d og 82: budsjettvedtak krever samlet Storting, flertall (≥ 85) og
    -- ingen urettet opplysningsmangel etter § 82 (kan vedtas ved forlik selv for mindretallsregjering).
    if s.stortingSamlet && harFlertall støtte && !s.opplysningsbrudd82 &&
        (s.budsjett == .fremlagt true || s.budsjett == .forkastet || s.budsjett == .midlertidigFullmakt) then
      some { s with budsjett := .vedtatt, kabinettspørsmålStilt := false }
    else none

  | .forkastBudsjett =>
    match s.budsjett with
    | .fremlagt _ =>
      if s.stortingSamlet then
        some { s with
          budsjett := .forkastet
          kabinettspørsmålTapt := s.kabinettspørsmålTapt || s.kabinettspørsmålStilt
          kabinettspørsmålStilt := false }
      else none
    | _ => none

  | .vedtaMidlertidigBevilgning støtte =>
    -- § 75 d: Stortinget kan gi midlertidig bevilgningsfullmakt ved budsjettlås.
    if s.stortingSamlet && harFlertall støtte &&
        (s.budsjett == .ikkeFremmet || s.budsjett == .forkastet || s.budsjett == .fremlagt true) then
      some { s with budsjett := .midlertidigFullmakt }
    else none

  | .vedtaSkatter støtte =>
    -- § 75 a: Stortinget pålegger/fornyer skatter med flertall.
    if s.stortingSamlet && harFlertall støtte then
      some { s with skattevedtakÅr := s.år }
    else none

  | .stillKabinettspørsmål =>
    if s.stortingSamlet && s.kanStyre && !s.kabinettspørsmålStilt &&
        (s.budsjett == .fremlagt true || s.budsjett == .fremlagt false) then
      some { s with kabinettspørsmålStilt := true }
    else none

  | .vedtaMistillit stemmerFor =>
    -- §§ 15 og 73: mistillit krever flertall (≥ 85 ved fullt Storting).
    if s.stortingSamlet && !s.fratrådt && !s.mistillit && harFlertall stemmerFor then
      some { s with mistillit := true, avskjedSøkt := false }
    else none

  | .søkAvskjed =>
    -- § 15 / tapt kabinettspørsmål: regjeringen søker avskjed.
    if s.måSøkeAvskjed && !s.avskjedSøkt && !s.fratrådt then
      some { s with avskjedSøkt := true }
    else none

  | .innvilgAvskjed =>
    -- § 15: Kongen innvilger avskjedssøknaden.
    if s.måSøkeAvskjed && s.avskjedSøkt && !s.fratrådt then
      some { s with fratrådt := true }
    else none

  | .utnevnNyRegjering mandater =>
    -- § 12 + negativ parlamentarisme: ny regjering trenger ikke flertall (kan ha < 85 mandater).
    if s.fratrådt && mandater ≤ 169 then
      let rest := 169 - mandater
      let oppA := rest / 2
      let oppB := rest - oppA
      some { s with
        regjeringsMandater := mandater
        opposisjonAMandater := oppA
        opposisjonBMandater := oppB
        mistillit := false
        kabinettspørsmålStilt := false
        kabinettspørsmålTapt := false
        avskjedSøkt := false
        fratrådt := false
        opplysningsbrudd82 := false }
    else none

  | .utbetalOrdinæreUtgifter =>
    -- § 75 d: krever vedtatt budsjett eller midlertidig bevilgningsfullmakt, og regjering som ikke har fratrådt.
    if !s.fratrådt && s.harBevilgning then
      some { s with utbetaltIÅr := true }
    else none

  | .innkrevSkatter =>
    -- § 75 a og § 18: krever at siste skattevedtak ikke har utløpt (≤ vedtaksår + 1).
    if !s.fratrådt && s.gyldigSkatt then
      some s
    else none

  | .utstedProvisorisk17 striderMotLov =>
    -- § 17: bare når Stortinget ikke er samlet, og aldri i strid med formell lov.
    if !s.stortingSamlet && !s.fratrådt && !striderMotLov then
      some { s with kriseTiltak := .provisorisk17Aktiv }
    else none

  | .utstedBeredskapsforskrift striderMotGrunnlov =>
    -- Beredskapsloven § 3: krever krig/krigsfare eller avskåret Storting, og aldri i strid med Grunnloven.
    if !s.fratrådt && s.kriseNivå.erKrigEllerAvskåret && !striderMotGrunnlov then
      some { s with kriseTiltak := .beredskap3Aktiv }
    else none

  | .opphevKriseTiltak =>
    -- § 17 / beredskapsloven § 3 / § 75: samlet Storting kan alltid oppheve et aktivt krisetiltak.
    if s.stortingSamlet &&
        (s.kriseTiltak == .provisorisk17Aktiv || s.kriseTiltak == .beredskap3Aktiv) then
      some { s with kriseTiltak := .opphevetAvStortinget }
    else none

  | .samleStortinget =>
    -- §§ 68–69 og § 17: når Stortinget trer sammen, bortfaller provisorisk anordning (§ 17),
    -- mens beredskapsforskrift (§ 3) kan oppheves ved eget vedtak (`opphevKriseTiltak`).
    if !s.stortingSamlet then
      let nyttTiltak :=
        if s.kriseTiltak == .provisorisk17Aktiv then .opphevetAvStortinget else s.kriseTiltak
      some { s with stortingSamlet := true, kriseTiltak := nyttTiltak }
    else none

  | .gåTilNesteÅr =>
    -- Nytt budsjettår: gammelt budsjett må fornyes; tidligere skattevedtak kan utløpe etter § 75 a.
    some { s with
      år := s.år + 1
      budsjett := .ikkeFremmet
      utbetaltIÅr := false
      kabinettspørsmålStilt := false
      opplysningsbrudd82 := false }

def lovligParlSteg (s : ParlTilstand) (h : ParlHandling) (s' : ParlTilstand) : Prop :=
  utførParlSteg s h = some s'

def utførParlSti (s : ParlTilstand) : List ParlHandling → Option ParlTilstand
  | [] => some s
  | h :: hs =>
    match utførParlSteg s h with
    | some s' => utførParlSti s' hs
    | none => none

inductive ParlSti : ParlTilstand → List ParlHandling → ParlTilstand → Prop where
  | tom (s : ParlTilstand) : ParlSti s [] s
  | steg {s s' s'' : ParlTilstand} {h : ParlHandling} {hs : List ParlHandling} :
      lovligParlSteg s h s' → ParlSti s' hs s'' → ParlSti s (h :: hs) s''

def ParlNåbar (s s' : ParlTilstand) : Prop := ∃ hs, ParlSti s hs s'
def ParlKanNå (s : ParlTilstand) (Mål : ParlTilstand → Prop) : Prop := ∃ s', ParlNåbar s s' ∧ Mål s'

/-- En handling er sperret i `s`, men målet kan nås gjennom en lovlig omvei (parallell til `Kjerne.LøsbarSperre`). -/
def ParlLøsbarSperre (s : ParlTilstand) (h : ParlHandling) (Mål : ParlTilstand → Prop) : Prop :=
  (∀ s', ¬lovligParlSteg s h s') ∧ ParlKanNå s Mål

theorem utførParlSti_iff (s : ParlTilstand) (hs : List ParlHandling) (s' : ParlTilstand) :
    utførParlSti s hs = some s' ↔ ParlSti s hs s' := by
  induction hs generalizing s with
  | nil =>
    constructor
    · intro h; simp only [utførParlSti, Option.some.injEq] at h; subst h; exact .tom s
    · intro h; cases h; rfl
  | cons h hs ih =>
    constructor
    · intro heq
      simp only [utførParlSti] at heq
      cases hsteg : utførParlSteg s h with
      | none => simp [hsteg] at heq
      | some sm =>
        simp [hsteg] at heq
        exact .steg hsteg ((ih sm).mp heq)
    · intro hsti
      cases hsti with
      | steg h1 h2 =>
        simp only [utførParlSti, lovligParlSteg] at *
        rw [h1]
        exact (ih _).mpr h2

/-- Overordnet klassifisering av tilstanden i parlamentarisme- og krisemaskinen. -/
inductive ParlKlasse where
  | livlig
  | mindretallsstyre
  | budsjettlås
  | regjeringskrise
  | opplysningsbrudd82
  | kriseBeredskap
  deriving DecidableEq, Repr

/-- Prioritert klassifisering av `ParlTilstand`. -/
def klassifiserParl (s : ParlTilstand) : ParlKlasse :=
  if s.kriseTiltak == .provisorisk17Aktiv || s.kriseTiltak == .beredskap3Aktiv ||
      s.kriseNivå.erKrigEllerAvskåret then .kriseBeredskap
  else if s.fratrådt || s.måSøkeAvskjed then .regjeringskrise
  else if s.opplysningsbrudd82 then .opplysningsbrudd82
  else if s.budsjett == .forkastet || !s.gyldigSkatt then .budsjettlås
  else if s.erMindretallsregjering then .mindretallsstyre
  else .livlig

/-! ## 3. Kuraterte scenarier -/

/-- Utgangspunkt 1: Mindretallsregjering (60 mandater) i budsjettlås med splittet opposisjon (55 + 54). -/
def tilstandBudsjettlås : ParlTilstand where
  år := 2026
  skattevedtakÅr := 2025
  regjeringsMandater := 60
  opposisjonAMandater := 55
  opposisjonBMandater := 54
  stortingSamlet := true
  mistillit := false
  kabinettspørsmålStilt := false
  kabinettspørsmålTapt := false
  avskjedSøkt := false
  fratrådt := false
  budsjett := .forkastet
  utbetaltIÅr := false
  opplysningsbrudd82 := false
  kriseNivå := .normal
  kriseTiltak := .ingen

/-- Utgangspunkt 2: Mindretallsregjering som vurderer kabinettspørsmål på fremlagt budsjett. -/
def tilstandKabinettspørsmål : ParlTilstand :=
  { tilstandBudsjettlås with budsjett := .fremlagt true }

/-- Utgangspunkt 3: Budsjett fremlagt med brudd på § 82 (tilbakeholdte nødvendige opplysninger). -/
def tilstandOpplysningsbrudd82 : ParlTilstand :=
  { tilstandBudsjettlås with
    regjeringsMandater := 88
    opposisjonAMandater := 41
    opposisjonBMandater := 40
    budsjett := .fremlagt false
    opplysningsbrudd82 := true }

/-- Utgangspunkt 4: Utløpt skattevedtak etter § 75 a (vedtak fra 2024 i 2026). -/
def tilstandSkatteutløp : ParlTilstand :=
  { tilstandBudsjettlås with
    skattevedtakÅr := 2024
    budsjett := .vedtatt }

/-- Utgangspunkt 5: Krise og beredskap (krigsfare, Stortinget ikke samlet). -/
def tilstandKriseBeredskap : ParlTilstand :=
  { tilstandBudsjettlås with
    stortingSamlet := false
    budsjett := .vedtatt
    kriseNivå := .krigEllerKrigsfare }

/-! ## 4. Hovedteoremer om parlamentarisme, budsjettlås og krise -/

/-- Negativ parlamentarisme (§ 15): en mindretallsregjering (60 av 169) kan utnevnes
    og styre lovlig uten eget flertall så lenge intet flertall feller den. -/
theorem mindretallsregjering_lovlig_uten_flertall :
    tilstandKabinettspørsmål.erMindretallsregjering = true ∧
    tilstandKabinettspørsmål.kanStyre = true ∧
    klassifiserParl tilstandKabinettspørsmål = .mindretallsstyre := by
  decide

/-- §§ 15 og 73: Ved fullt oppmøte (169 avgitte stemmer) krever mistillit minst 85 stemmer;
    84 stemmer feller ikke regjeringen ved fullt oppmøte, mens 85 utløser avgangsplikt. -/
theorem mistillit_krever_flertall (s : ParlTilstand)
    (hs : s.stortingSamlet = true) (hf : s.fratrådt = false) (hm : s.mistillit = false) :
    utførParlSteg s (.vedtaMistillit 84) = none ∧
    ∃ s', utførParlSteg s (.vedtaMistillit 85) = some s' ∧ s'.mistillit = true ∧ s'.måSøkeAvskjed = true := by
  refine ⟨by simp [utførParlSteg, harFlertall], ?_⟩
  exact ⟨{ s with mistillit := true, avskjedSøkt := false },
    by simp [utførParlSteg, hs, hf, hm, harFlertall], rfl, by simp [ParlTilstand.måSøkeAvskjed]⟩

/-- Livlig parlamentarisk drift: flertallsregjering med vedtatt budsjett, gyldig skattevedtak
    og ingen åpen krise eller opplysningsmangel klassifiseres som `livlig`. -/
theorem klassifiserParl_livlig_eksempel :
    klassifiserParl { tilstandBudsjettlås with
      regjeringsMandater := 92, opposisjonAMandater := 39, opposisjonBMandater := 38,
      budsjett := .vedtatt } = .livlig := rfl

/-- Generell løsbarhet for budsjettlås: i *enhver* tilstand med samlet Storting, ikke-fratrådt
    regjering, ingen urettet § 82-mangel og forkastet budsjett er utbetaling sperret nå, men
    vedtatt budsjett og lovlig utbetaling kan alltid nås på to steg via budsjettforlik. -/
theorem budsjettlås_løsbar_generell (s : ParlTilstand)
    (hs : s.stortingSamlet = true) (hf : s.fratrådt = false)
    (h82 : s.opplysningsbrudd82 = false) (hb : s.budsjett = .forkastet) :
    ParlLøsbarSperre s .utbetalOrdinæreUtgifter
      (fun s' => s'.budsjett = .vedtatt ∧ s'.utbetaltIÅr = true) := by
  constructor
  · intro s' h
    simp [lovligParlSteg, utførParlSteg, ParlTilstand.harBevilgning, hb] at h
  · let s1 : ParlTilstand := { s with budsjett := .vedtatt, kabinettspørsmålStilt := false }
    let s2 : ParlTilstand := { s1 with utbetaltIÅr := true }
    refine ⟨s2, ⟨[.vedtaBudsjett 85, .utbetalOrdinæreUtgifter], (utførParlSti_iff _ _ _).mp ?_⟩, rfl, rfl⟩
    simp [utførParlSti, utførParlSteg, hs, hf, h82, hb, harFlertall, ParlTilstand.harBevilgning, s1, s2]

/-- § 75 d: Når budsjettet er forkastet uten midlertidig fullmakt, er ordinære utbetalinger sperret. -/
theorem utbetaling_sperret_ved_budsjettlås (s : ParlTilstand) (hb : s.budsjett = .forkastet) :
    utførParlSteg s .utbetalOrdinæreUtgifter = none := by
  simp [utførParlSteg, ParlTilstand.harBevilgning, hb]

/-- § 75 a (bro til `Storting.innenSkattefrist`): to år etter skattevedtaket er innkreving sperret. -/
theorem skatt_utløper_etter_neste_år (s : ParlTilstand) (k : Nat)
    (hÅr : s.år = s.skattevedtakÅr + 2 + k) :
    s.gyldigSkatt = false ∧ utførParlSteg s .innkrevSkatter = none := by
  have hS : Storting.innenSkattefrist s.skattevedtakÅr s.år = false := by
    rw [hÅr]
    exact Storting.skattUtløper s.skattevedtakÅr k
  simp [ParlTilstand.gyldigSkatt, utførParlSteg, hS]

/-- Budsjettlås er en **løsbar sperre** (løsning 1: budsjettforlik i Stortinget uten regjeringsskifte). -/
theorem budsjettlås_er_løsbar_ved_forlik :
    ParlLøsbarSperre tilstandBudsjettlås .utbetalOrdinæreUtgifter
      (fun s' => s'.budsjett = .vedtatt ∧ s'.utbetaltIÅr = true ∧ s'.erMindretallsregjering = true) := by
  constructor
  · intro s' h
    simp [lovligParlSteg, utførParlSteg, tilstandBudsjettlås, ParlTilstand.harBevilgning] at h
  · refine ⟨_, ⟨[.vedtaBudsjett 115, .utbetalOrdinæreUtgifter],
      (utførParlSti_iff _ _ _).mp rfl⟩, ?_⟩
    decide

/-- Budsjettlås er en **løsbar sperre** (løsning 2: midlertidig bevilgningsfullmakt etter § 75 d). -/
theorem budsjettlås_er_løsbar_ved_midlertidig :
    ParlLøsbarSperre tilstandBudsjettlås .utbetalOrdinæreUtgifter
      (fun s' => s'.budsjett = .midlertidigFullmakt ∧ s'.utbetaltIÅr = true) := by
  constructor
  · intro s' h
    simp [lovligParlSteg, utførParlSteg, tilstandBudsjettlås, ParlTilstand.harBevilgning] at h
  · refine ⟨_, ⟨[.vedtaMidlertidigBevilgning 115, .utbetalOrdinæreUtgifter],
      (utførParlSti_iff _ _ _).mp rfl⟩, ?_⟩
    decide

/-- Budsjettlås er en **løsbar sperre** (løsning 3: mistillit § 15 → avskjed → ny regjering → budsjettvedtak). -/
theorem budsjettlås_er_løsbar_ved_regjeringsskifte :
    ParlLøsbarSperre tilstandBudsjettlås .utbetalOrdinæreUtgifter
      (fun s' => s'.budsjett = .vedtatt ∧ s'.utbetaltIÅr = true ∧ s'.erMindretallsregjering = false) := by
  constructor
  · intro s' h
    simp [lovligParlSteg, utførParlSteg, tilstandBudsjettlås, ParlTilstand.harBevilgning] at h
  · refine ⟨_, ⟨[.vedtaMistillit 109, .søkAvskjed, .innvilgAvskjed, .utnevnNyRegjering 92,
      .fremBudsjett true, .vedtaBudsjett 92, .utbetalOrdinæreUtgifter],
      (utførParlSti_iff _ _ _).mp rfl⟩, ?_⟩
    decide

/-- Kabinettspørsmål: dersom regjeringen stiller kabinettspørsmål og budsjettet forkastes,
    utløses avgangsplikt, og en ny regjering kan overta og få budsjett vedtatt. -/
theorem tapt_kabinettspørsmål_utløser_avgang :
    ∃ s', utførParlSti tilstandKabinettspørsmål [.stillKabinettspørsmål, .forkastBudsjett] = some s' ∧
      s'.kabinettspørsmålTapt = true ∧ s'.måSøkeAvskjed = true ∧ s'.kanStyre = false := by
  exact ⟨_, rfl, by decide⟩

/-- § 82 (bro til `Storting.bruddPåOpplysningsplikt`): et fremlegg med tilbakeholdte
    nødvendige opplysninger sperrer budsjettvedtak inntil opplysningene er rettet. -/
theorem opplysningsbrudd82_sperrer_og_kan_rettes :
    Storting.bruddPåOpplysningsplikt (.unnlatelse true true) = true ∧
    ParlLøsbarSperre tilstandOpplysningsbrudd82 (.vedtaBudsjett 88)
      (fun s' => s'.budsjett = .vedtatt ∧ s'.opplysningsbrudd82 = false) := by
  refine ⟨rfl, ?_, ?_⟩
  · intro s' h
    simp [lovligParlSteg, utførParlSteg, tilstandOpplysningsbrudd82] at h
  · refine ⟨_, ⟨[.rettOpplysninger82, .vedtaBudsjett 88], (utførParlSti_iff _ _ _).mp rfl⟩, ?_⟩
    decide

/-- § 17: Provisorisk anordning kan aldri utstedes mens Stortinget er samlet (f.eks. i budsjettlås)
    eller i strid med gjeldende lov. -/
theorem provisorisk17_kan_ikke_løse_budsjettlås (s : ParlTilstand) (striderMotLov : Bool)
    (hs : s.stortingSamlet = true ∨ striderMotLov = true) :
    utførParlSteg s (.utstedProvisorisk17 striderMotLov) = none := by
  rcases hs with h | h <;> simp [utførParlSteg, h]

/-- Beredskapsloven § 3 og § 17: en beredskapsforskrift kan aldri fravike Grunnloven;
    når Stortinget er samlet kan det oppheve både beredskapsforskrifter og provisoriske
    anordninger; og når et ikke-samlet Storting trer sammen (`samleStortinget`), bortfaller
    en provisorisk anordning automatisk mens en beredskapsforskrift kan oppheves deretter. -/
theorem beredskap3_grenser (s : ParlTilstand) :
    utførParlSteg s (.utstedBeredskapsforskrift true) = none ∧
    (s.stortingSamlet = true →
      (s.kriseTiltak = .beredskap3Aktiv ∨ s.kriseTiltak = .provisorisk17Aktiv) →
      ∃ s', utførParlSteg s .opphevKriseTiltak = some s' ∧
        s'.kriseTiltak = .opphevetAvStortinget) ∧
    (s.stortingSamlet = false → s.kriseTiltak = .provisorisk17Aktiv →
      ∃ s', utførParlSteg s .samleStortinget = some s' ∧
        s'.stortingSamlet = true ∧ s'.kriseTiltak = .opphevetAvStortinget) := by
  refine ⟨by simp [utførParlSteg], ?_, ?_⟩
  · intro hs ht
    rcases ht with h | h <;>
      exact ⟨{ s with kriseTiltak := .opphevetAvStortinget }, by simp [utførParlSteg, hs, h], rfl⟩
  · intro hs ht
    exact ⟨{ s with stortingSamlet := true, kriseTiltak := .opphevetAvStortinget },
      by simp [utførParlSteg, hs, ht], rfl, rfl⟩

/-- Bro til `Grunnloven.Kjerne`: både avskjedssøknad (`søkAvskjed`) og Kongens innvilgelse
    (`innvilgAvskjed`) etter mistillit (§ 15) speiler direkte `Kjerne.utførSteg`. -/
theorem bro_til_kjerne_mistillit (s : ParlTilstand)
    (hm : s.mistillit = true) (ha : s.avskjedSøkt = false) (hf : s.fratrådt = false) :
    (s.tilKjerneTilstand).regjering.rammetAvMistillit = true ∧
    ∃ s1 s2 k1 k2,
      utførParlSteg s .søkAvskjed = some s1 ∧
      Kjerne.utførSteg s.tilKjerneTilstand .søkAvskjed = some k1 ∧
      s1.tilKjerneTilstand = k1 ∧
      utførParlSteg s1 .innvilgAvskjed = some s2 ∧
      Kjerne.utførSteg k1 .innvilgAvskjed = some k2 ∧
      s2.tilKjerneTilstand = k2 := by
  refine ⟨by simp [ParlTilstand.tilKjerneTilstand, Kjerne.RegjeringsTilstand.rammetAvMistillit, hm], ?_⟩
  let s1 : ParlTilstand := { s with avskjedSøkt := true }
  let s2 : ParlTilstand := { s1 with fratrådt := true }
  let k1 : Kjerne.Tilstand := { s.tilKjerneTilstand with regjering := { s.tilKjerneTilstand.regjering with avskjedSøkt := true } }
  let k2 : Kjerne.Tilstand := { k1 with regjering := { k1.regjering with fratrådt := true } }
  refine ⟨s1, s2, k1, k2, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp [utførParlSteg, ParlTilstand.måSøkeAvskjed, hm, ha, hf, s1]
  · simp [Kjerne.utførSteg, ParlTilstand.tilKjerneTilstand, Kjerne.RegjeringsTilstand.rammetAvMistillit, hm, ha, hf, k1]
  · simp [ParlTilstand.tilKjerneTilstand, s1, k1]
  · simp [utførParlSteg, ParlTilstand.måSøkeAvskjed, hm, hf, s1, s2]
  · simp [Kjerne.utførSteg, ParlTilstand.tilKjerneTilstand, Kjerne.RegjeringsTilstand.rammetAvMistillit, hm, hf, k1, k2]
  · simp [ParlTilstand.tilKjerneTilstand, s1, s2, k1, k2]

end Grunnloven.Parlamentarisme
