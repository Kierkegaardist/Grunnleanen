import Std

/-!
# Felles grunnlovskjerne og global tilstandsmaskin

Samler grunnbegrepene som går igjen på tvers av modulene i Grunnleanen:

- `Person`, `Verv`, `Embete` — statsborgerskap, alder, verv og embeter.
- `Organ` — Kongen, Statsrådet, Stortinget, Høyesterett og Riksretten.
- `Dato`, `Valgperiode`, `Frist`, `Tid` — datoer, valgperioder og frister.
- `Akt` — utnevnelse, lovvedtak, grunnlovsvedtak, mistillit, valg, sanksjon,
  anklage, dom, konstituering, avskjed og regentskapsakt.
- `Tilstand`, `Handling`, `utførSteg`, `lovligSteg`, `Sti`, `Nåbar` — én global
  overgangsrelasjon over de fem statsorganene for systematiske livlighets- og
  vranglåsbevis på tvers av paragrafer.
- `KriseTilstand` og de tre krisehandlingene `utstedProvisorisk17`,
  `utstedBeredskapsforskrift3` og `opphevKrisetiltak` — § 17 og beredskapsloven
  § 3 er bygd direkte inn i den globale maskinen (28 handlinger), slik at
  vranglåsbevisene også dekker disse skrevne krisefullmaktene (overgangene
  endrer bare `krise`, i tråd med *lex superior* og `Lovlag.ingenGrunnlovsmessigOppgjørsregelLøser145`).
  Ulovfestet konstitusjonell nødrett er bevisst holdt utenfor `Handling` (se `Krise.lean`).

Modellen bygger på den registrerte grunnlovsteksten i `kilder/grunnloven_inventar.json`
uten eksterne avhengigheter eller egne aksiomer.
-/

namespace Grunnloven.Kjerne

/-! ## 1. Organer -/

/-- De fem konstitusjonelle hovedorganene i Grunnloven. -/
inductive Organ where
  | kongen
  | statsrådet
  | stortinget
  | høyesterett
  | riksretten
  deriving DecidableEq, Repr

/-! ## 2. Person, verv og embeter -/

/-- Folkevalgte eller oppnevnte verv omtalt i Grunnloven. -/
inductive Verv where
  | stortingsrepresentant
  | riksrettsmedlemValgt
  | riksvalgstyremedlem
  deriving DecidableEq, Repr

/-- Konstitusjonelle embeter. -/
inductive Embete where
  | statsminister
  | statsråd
  | høyesterettsjustitiarius
  | høyesterettsdommer
  | dommer
  | embetsmann
  deriving DecidableEq, Repr

/-- Felles representasjon av en person på tvers av paragrafene. -/
structure Person where
  id : Nat
  norskStatsborger : Bool
  alder : Nat
  fødselsår : Nat
  bostedINorge : Bool
  harStemmerett : Bool
  verv : List Verv
  embeter : List Embete
  deriving DecidableEq, Repr

/-- § 8 og lov om kongens myndighetsalder (18 år). -/
def Person.erMyndig (p : Person) : Bool :=
  decide (18 ≤ p.alder)

/-- §§ 50 og 61. Valgbarhet til Stortinget forutsetter stemmerett. -/
def Person.valgbarTilStortinget (p : Person) : Bool :=
  p.harStemmerett

/-- § 12. Medlemmer av statsrådet må være norske statsborgere med stemmerett. -/
def Person.kanBliStatsråd (p : Person) : Bool :=
  p.norskStatsborger && p.harStemmerett

/-- §§ 88 og 114. Høyesterettsdommere må være norske statsborgere og minst 30 år. -/
def Person.kanBliHøyesterettsdommer (p : Person) : Bool :=
  p.norskStatsborger && decide (30 ≤ p.alder)

def Person.erStortingsmedlem (p : Person) : Bool :=
  p.verv.contains .stortingsrepresentant

def Person.erStatsrådsmedlem (p : Person) : Bool :=
  p.embeter.contains .statsminister || p.embeter.contains .statsråd

def Person.erHøyesterettsmedlem (p : Person) : Bool :=
  p.embeter.contains .høyesterettsjustitiarius || p.embeter.contains .høyesterettsdommer

def Person.erDommer (p : Person) : Bool :=
  p.embeter.contains .dommer || p.erHøyesterettsmedlem

/-- § 90 andre ledd. Dommervern mot avsetting og forflytning før fylte 70 år. -/
def Person.harDommervern90 (p : Person) : Bool :=
  p.erDommer && decide (p.alder < 70)

/-- § 62. Statsråder og høyesterettsdommere kan ikke møte på Stortinget. -/
def Person.utenMøteforbud (p : Person) : Bool :=
  !p.erStatsrådsmedlem && !p.erHøyesterettsmedlem

/-- § 86 første ledd. Kretsen som kan stilles for Riksretten. -/
def Person.iRiksrettskretsen (p : Person) : Bool :=
  p.erStatsrådsmedlem || p.erHøyesterettsmedlem || p.erStortingsmedlem

/-- § 86 tredje ledd. Medlemmer av statsrådet eller Stortinget kan ikke velges til Riksretten. -/
def Person.kanVelgesTilRiksretten (p : Person) : Bool :=
  !p.erStatsrådsmedlem && !p.erStortingsmedlem

/-! ## 3. Tid, datoer, valgperioder og frister -/

structure Dato where
  år : Nat
  måned : Nat
  dag : Nat
  deriving DecidableEq, Repr

/-- Stortingsperiode og stortingsnummer (1–4) innen perioden. -/
structure Valgperiode where
  periode : Nat
  storting : Nat
  deriving DecidableEq, Repr

/-- En frist regnet i hele dager fra et starttidspunkt. -/
structure Frist where
  startDag : Nat
  lengdeDager : Nat
  deriving DecidableEq, Repr

/-- Global klokke med dagsteller, valgperiode og kalenderdato. -/
structure Tid where
  dag : Nat
  valgperiode : Valgperiode
  dato : Dato
  deriving DecidableEq, Repr

def Frist.utløp (f : Frist) : Nat :=
  f.startDag + f.lengdeDager

def Frist.innenfor (f : Frist) (dag : Nat) : Bool :=
  decide (dag ≤ f.utløp)

/-- § 121 første ledd. Forslag og vedtak skjer på 1., 2. eller 3. storting. -/
def Valgperiode.innenGrunnlovsfrist (v : Valgperiode) : Bool :=
  decide (1 ≤ v.storting ∧ v.storting ≤ 3)

/-- Går fra 1. til 2., 2. til 3., 3. til 4. storting, og fra 4. til 1. i neste periode. -/
def Valgperiode.nesteStorting (v : Valgperiode) : Valgperiode :=
  if v.storting < 4 then { v with storting := v.storting + 1 }
  else { periode := v.periode + 1, storting := 1 }

def Tid.nesteDag (t : Tid) : Tid :=
  { t with dag := t.dag + 1 }

def Tid.nesteStorting (t : Tid) : Tid :=
  { t with valgperiode := t.valgperiode.nesteStorting }

/-! ## 4. Konstitusjonelle akter -/

/-- Klassifisering av konstitusjonelle akter med tilhørende kjerneparametre. -/
inductive Akt where
  | utnevnelse (embete : Embete) (etterInnstilling : Bool)
  | lovvedtak (forslagsrett : Bool) (dagerMellom : Nat)
  | grunnlovsvedtak (tilStede ja : Nat)
  | mistillitsvedtak (samlet : Bool)
  | stortingsvalg (kvalifisertePartier : Nat)
  | sanksjon (godkjent : Bool) (kontrasignertRiktig : Bool)
  | anklage (iKretsen : Bool) (innenForeldelse : Bool)
  | dom (avUavhengigDommer : Bool)
  | konstituering (antall : Nat)
  | avskjed (søkt : Bool)
  | regentskapsakt (avlagtEd : Bool)
  deriving DecidableEq, Repr

/-- Hvilket statsorgan som primært utøver en gitt akt. -/
def Akt.utøver : Akt → Organ
  | .utnevnelse _ _ => .kongen
  | .lovvedtak _ _ => .stortinget
  | .grunnlovsvedtak _ _ => .stortinget
  | .mistillitsvedtak _ => .stortinget
  | .stortingsvalg _ => .stortinget
  | .sanksjon _ _ => .kongen
  | .anklage _ _ => .stortinget
  | .dom _ => .høyesterett
  | .konstituering _ => .kongen
  | .avskjed true => .statsrådet
  | .avskjed false => .kongen
  | .regentskapsakt _ => .kongen

/-! ## 5. Global grunnlovstilstand -/

/-- Utøver av kongemakten etter §§ 3, 40 og 41. -/
inductive Utøver where
  | kongen
  | nærmesteArving
  | arvingensBarn
  | statsrådet
  deriving DecidableEq, Repr

/-- §§ 8, 9, 39, 40, 41, 44 og 46. Monarkens og regentskapets tilstand. -/
structure KongeTilstand where
  myndig : Bool
  utenlands : Bool
  iFelt : Bool
  syk : Bool
  nærmesteKan : Bool
  nærmesteMyndig : Bool
  barnErNeste : Bool
  barnKan : Bool
  barnMyndig : Bool
  edAvlagt : Bool
  innkaltStorting : Bool
  dagerSidenDød : Nat
  deriving DecidableEq, Repr

/-- § 41 og § 40. Hvem som har kompetanse til å utøve regjeringsmakten nå. -/
def KongeTilstand.aktivUtøver (k : KongeTilstand) : Utøver :=
  if !k.myndig then .statsrådet
  else if !(k.syk || (k.utenlands && !k.iFelt)) then .kongen
  else if k.nærmesteMyndig && k.nærmesteKan then .nærmesteArving
  else if k.barnErNeste && k.barnMyndig && k.barnKan then .arvingensBarn
  else .statsrådet

/-- § 9 og § 44. Kongen eller en arveberettiget regent plikter å avlegge ed én gang. -/
def KongeTilstand.kreverEd (k : KongeTilstand) : Bool :=
  k.aktivUtøver != .statsrådet && !k.edAvlagt

/-- § 15. Mistillitsstatus for statsrådet. -/
inductive MistillitStatus where
  | ingen
  | egen
  | samlet
  deriving DecidableEq, Repr

/-- §§ 12, 15, 27, 29 og 31. Regjeringens (statsrådets) tilstand. -/
structure RegjeringsTilstand where
  ordinære : Nat
  statsministre : Nat
  møtt : Nat
  lovligForfall : Bool
  statsministerTilStede : Bool
  mistillit : MistillitStatus
  avskjedSøkt : Bool
  fratrådt : Bool
  deriving DecidableEq, Repr

/-- § 12. Minst åtte ordinære medlemmer, deriblant nøyaktig én statsminister. -/
def RegjeringsTilstand.gyldigStørrelse (r : RegjeringsTilstand) : Bool :=
  decide (8 ≤ r.ordinære ∧ r.statsministre = 1)

/-- § 27 andre punktum. Over halvparten av medlemmene må være til stede. -/
def RegjeringsTilstand.beslutningsdyktig (r : RegjeringsTilstand) : Bool :=
  decide (r.ordinære < 2 * r.møtt ∧ r.møtt ≤ r.ordinære)

/-- § 29. Minste antall som må konstitueres for å komme over halvparten. -/
def RegjeringsTilstand.manglerTilBeslutning (r : RegjeringsTilstand) : Nat :=
  r.ordinære / 2 + 1 - r.møtt

def RegjeringsTilstand.rammetAvMistillit (r : RegjeringsTilstand) : Bool :=
  r.mistillit != .ingen

/-- En regjering som kan fatte ordinære beslutninger uten å være sperret av §§ 12, 15 eller 27. -/
def RegjeringsTilstand.fungerende (r : RegjeringsTilstand) : Bool :=
  r.gyldigStørrelse && r.beslutningsdyktig && !r.fratrådt && !r.rammetAvMistillit

/-- §§ 54, 57, 59 og 67. Valgets og konstitueringens fase. -/
inductive ValgStatus where
  | førValg
  | stemmerAvgitt (kvalifisertePartier : Nat)
  | oppgjort (mandater : Nat)
  | konstituert
  deriving DecidableEq, Repr

/-- §§ 54, 57, 59, 67, 68, 73 og 121. Stortingets tilstand. -/
structure StortingTilstand where
  valg : ValgStatus
  samlet : Bool
  sesjonAvsluttet : Bool
  tilStede : Nat
  grunnlovsforslagPeriode : Option Nat
  deriving DecidableEq, Repr

def StortingTilstand.erKonstituert (s : StortingTilstand) : Bool :=
  s.valg == .konstituert && s.samlet

/-- §§ 76–81. Lovsakens tilstand i lovgangen. -/
inductive LovStatus where
  | ingenSak
  | foreslått (forslagsrett : Bool)
  | førsteVedtak (dagerMellom : Nat)
  | forelagt (unntak79 : Bool)
  | returnert (unntak79 : Bool)
  | lovMedSanksjon
  | lovUtenSanksjon79
  | forkastet
  deriving DecidableEq, Repr

def LovStatus.erLov : LovStatus → Bool
  | .lovMedSanksjon | .lovUtenSanksjon79 => true
  | _ => false

def LovStatus.erAvsluttet : LovStatus → Bool
  | .lovMedSanksjon | .lovUtenSanksjon79 | .forkastet => true
  | _ => false

/-- § 95. Status for en aktiv rettssak under kravet om rimelig tid. -/
inductive SakStatus where
  | ingenSak
  | pågående (frist : Nat)
  | avgjortITide
  deriving DecidableEq, Repr

/-- §§ 86, 88, 90 og 95. Domstolenes og Riksrettens tilstand. -/
structure DomstolTilstand where
  høyesterettAntall : Nat
  ledigeDommere : Nat
  innstillingKlar : Option Nat
  aktivSak : SakStatus
  riksrettAnlagt : Bool
  riksrettTiltaltBlantFem : Bool
  riksrettStreng : Bool
  deriving DecidableEq, Repr

/-- § 88. Høyesterett består av justitiarius og minst 4, høyst 21 andre medlemmer (5–22). -/
def DomstolTilstand.gyldigHøyesterett (d : DomstolTilstand) : Bool :=
  decide (5 ≤ d.høyesterettAntall ∧ d.høyesterettAntall ≤ 22)

/-- § 17 og beredskapsloven § 3. Beredskaps- og krisetilstand i kjernen. -/
structure KriseTilstand where
  /-- Foreligger krig, krigsfare eller truet selvstendighet (beredskapsloven § 3)? -/
  krigEllerKrigsfare : Bool
  /-- Er en provisorisk anordning (§ 17) i kraft nå? -/
  provisorisk17Aktiv : Bool
  /-- Er en forskrift etter beredskapsloven § 3 i kraft nå? -/
  beredskap3Aktiv : Bool
  deriving DecidableEq, Repr

/-- Samlet konstitusjonell tilstand på tvers av alle fem statsorganer. -/
structure Tilstand where
  tid : Tid
  konge : KongeTilstand
  regjering : RegjeringsTilstand
  storting : StortingTilstand
  lov : LovStatus
  domstol : DomstolTilstand
  krise : KriseTilstand
  deriving DecidableEq, Repr

/-- Hjelpepredikat: kan klokken flyttes frem én dag uten å bryte en aktiv § 95-frist? -/
def kanGåTilNesteDag (s : Tilstand) : Bool :=
  match s.domstol.aktivSak with
  | .pågående frist => decide (s.tid.dag < frist)
  | _ => true

/-! ## 6. Handlinger og global overgangsrelasjon -/

/-- Alle 28 grunnlovshandlinger som kan endre `Tilstand`.

    De skrevne krisefullmaktene — provisoriske anordninger etter § 17 og forskrifter
    etter beredskapsloven § 3 — er egne handlinger, slik at hvert globalt vranglåsbevis
    også omfatter dem. Påberopt ulovfestet konstitusjonell nødrett er derimot bevisst
    *ikke* en `Handling`: den har ingen skreven hjemmel og vurderes bare utenfor
    tilstandsmaskinen (`Krise.vurderNødrett`). -/
inductive Handling where
  -- Valg og konstituering (§§ 54, 57, 59, 67, 68)
  | avholdValg (kvalifisertePartier : Nat)
  | gjennomførValgoppgjør
  | konstituerStortinget
  -- Statsråd, oppmøte og mistillit (§§ 12, 15, 27, 29, 31)
  | konstituerStatsråder (tillegg : Nat)
  | vedtaMistillit (samlet : Bool)
  | søkAvskjed
  | innvilgAvskjed
  | utnevnNyttStatsråd (antall : Nat)
  -- Lovgang og kontrasignatur (§§ 76–81, 15, 27, 31)
  | fremLovforslag (forslagsrett : Bool)
  | vedtaLovFørsteGang (dagerMellom : Nat)
  | foreleggLov (unntak79 : Bool)
  | sanksjonerLov (kontrasignertRiktig : Bool) (nødvendigForretning : Bool)
  | returnerLov
  | avsluttSesjon
  -- Domstoler, utnevnelse og riksrett (§§ 86, 88, 90, 95)
  | reisRettssak (frist : Nat)
  | utnevnDommer
  | avgjørSak
  | anleggRiksrett (iKretsen : Bool) (innenForeldelse : Bool)
  | avsluttRiksrett
  -- Monarki og regentskap (§§ 8, 9, 39, 41, 44, 46)
  | avleggEd
  | innkallStortingetVedDød (avHøyesterett : Bool)
  -- Grunnlovsendring (§§ 73, 121)
  | fremGrunnlovsforslag
  | vedtaGrunnlovsendring (tilStede ja : Nat) (eksterneVilkår : Bool)
  -- Krisefullmakter (§ 17 og beredskapsloven § 3); nødrett er holdt utenfor
  | utstedProvisorisk17 (innenfor17 : Bool) (striderMotLov : Bool) (striderMotGrunnlov : Bool)
  | utstedBeredskapsforskrift3 (striderMotGrunnlov : Bool)
  | opphevKrisetiltak
  -- Tidsfremgang
  | gåTilNesteDag
  | gåTilNesteStorting
  deriving DecidableEq, Repr

/-- Hvilket statsorgan som utfører handlingen. -/
def Handling.organ : Handling → Organ
  | .avholdValg _ => .stortinget
  | .gjennomførValgoppgjør => .stortinget
  | .konstituerStortinget => .stortinget
  | .konstituerStatsråder _ => .kongen
  | .vedtaMistillit _ => .stortinget
  | .søkAvskjed => .statsrådet
  | .innvilgAvskjed => .kongen
  | .utnevnNyttStatsråd _ => .kongen
  | .fremLovforslag _ => .stortinget
  | .vedtaLovFørsteGang _ => .stortinget
  | .foreleggLov _ => .stortinget
  | .sanksjonerLov _ _ => .kongen
  | .returnerLov => .kongen
  | .avsluttSesjon => .stortinget
  | .reisRettssak _ => .høyesterett
  | .utnevnDommer => .kongen
  | .avgjørSak => .høyesterett
  | .anleggRiksrett _ _ => .stortinget
  | .avsluttRiksrett => .riksretten
  | .avleggEd => .kongen
  | .innkallStortingetVedDød true => .høyesterett
  | .innkallStortingetVedDød false => .statsrådet
  | .fremGrunnlovsforslag => .stortinget
  | .vedtaGrunnlovsendring _ _ _ => .stortinget
  | .utstedProvisorisk17 _ _ _ => .kongen
  | .utstedBeredskapsforskrift3 _ => .kongen
  | .opphevKrisetiltak => .stortinget
  | .gåTilNesteDag => .stortinget
  | .gåTilNesteStorting => .stortinget

/-- § 73 og § 121 tallkrav i kjernen: minst 113 av 169 til stede, minst 2/3 ja. -/
def grunnlovsTallkrav (tilStede ja : Nat) : Bool :=
  decide (113 ≤ tilStede ∧ tilStede ≤ 169 ∧ ja ≤ tilStede ∧ 2 * tilStede ≤ 3 * ja)

/-- Beregnbar overgangsfunksjon for den globale tilstandsmaskinen.
    Returnerer `some s'` nøyaktig når handlingen `h` er grunnlovsmessig i `s`. -/
def utførSteg (s : Tilstand) (h : Handling) : Option Tilstand :=
  match h with
  | .avholdValg kvalifiserte =>
    match s.storting.valg with
    | .førValg =>
      some { s with storting := { s.storting with valg := .stemmerAvgitt kvalifiserte, samlet := false } }
    | _ => none

  | .gjennomførValgoppgjør =>
    -- §§ 57 og 59: 169 mandater krever at minst ett parti kvalifiserer til utjevning (funn 145).
    match s.storting.valg with
    | .stemmerAvgitt k =>
      if 0 < k then
        some { s with storting := { s.storting with valg := .oppgjort 169 } }
      else none
    | _ => none

  | .konstituerStortinget =>
    -- §§ 57, 67 og 68: 169 valgte representanter konstituerer seg som Storting.
    -- § 17: en provisorisk anordning gjelder bare til neste storting og faller bort nå;
    -- en beredskapsforskrift (§ 3) står til Stortinget opphever den.
    match s.storting.valg with
    | .oppgjort 169 =>
      some { s with
        storting := { s.storting with
          valg := .konstituert
          samlet := true
          sesjonAvsluttet := false
          tilStede := 169 }
        krise := { s.krise with provisorisk17Aktiv := false } }
    | _ => none

  | .konstituerStatsråder tillegg =>
    -- §§ 12, 27 og 29: konstituering ved lovlig forfall innenfor medlemstallet.
    if s.regjering.gyldigStørrelse && s.regjering.lovligForfall &&
        0 < tillegg && s.regjering.møtt + tillegg ≤ s.regjering.ordinære && !s.regjering.fratrådt then
      some { s with regjering := { s.regjering with møtt := s.regjering.møtt + tillegg } }
    else none

  | .vedtaMistillit samlet =>
    -- § 15 første ledd: konstituert Storting kan vedta mistillit mot statsråd eller hele statsrådet.
    if s.storting.erKonstituert && !s.storting.sesjonAvsluttet &&
        !s.regjering.fratrådt && s.regjering.mistillit == .ingen then
      some { s with
        regjering := { s.regjering with
          mistillit := if samlet then .samlet else .egen
          avskjedSøkt := false } }
    else none

  | .søkAvskjed =>
    -- § 15 første ledd: plikt til å søke avskjed etter mistillit.
    if s.regjering.rammetAvMistillit && !s.regjering.avskjedSøkt && !s.regjering.fratrådt then
      some { s with regjering := { s.regjering with avskjedSøkt := true } }
    else none

  | .innvilgAvskjed =>
    -- § 15 første ledd: Kongen plikter å innvilge avskjedssøknaden.
    if s.regjering.rammetAvMistillit && s.regjering.avskjedSøkt && !s.regjering.fratrådt then
      some { s with regjering := { s.regjering with fratrådt := true } }
    else none

  | .utnevnNyttStatsråd antall =>
    -- § 12: etter fratreden utnevnes et nytt ordinært statsråd med minst 8 medlemmer.
    if s.regjering.fratrådt && 8 ≤ antall then
      some { s with
        regjering := {
          ordinære := antall
          statsministre := 1
          møtt := antall
          lovligForfall := true
          statsministerTilStede := true
          mistillit := .ingen
          avskjedSøkt := false
          fratrådt := false } }
    else none

  | .fremLovforslag forslagsrett =>
    -- § 76 første ledd: forslagsrett kreves.
    if s.storting.erKonstituert && !s.storting.sesjonAvsluttet &&
        s.lov == .ingenSak && forslagsrett then
      some { s with lov := .foreslått true }
    else none

  | .vedtaLovFørsteGang dagerMellom =>
    -- § 76 andre ledd: minst tre dager mellom første og andre behandling.
    if s.storting.erKonstituert && !s.storting.sesjonAvsluttet &&
        s.lov == .foreslått true && 3 ≤ dagerMellom then
      some { s with lov := .førsteVedtak dagerMellom }
    else none

  | .foreleggLov unntak79 =>
    -- §§ 76–77: vedtatt lovbeslutning forelegges Kongen.
    match s.lov with
    | .førsteVedtak d =>
      if s.storting.erKonstituert && !s.storting.sesjonAvsluttet && 3 ≤ d then
        some { s with lov := .forelagt unntak79 }
      else none
    | _ => none

  | .sanksjonerLov kontrasignertRiktig nødvendigForretning =>
    -- Kryssparagraf-vilkår: §§ 78, 12, 15, 27 og 31.
    -- Sanksjon krever forelagt sak, gyldig beslutningsdyktig statsråd,
    -- riktig kontrasignatur, og enten ingen mistillit eller nødvendig forretning.
    match s.lov with
    | .forelagt _ =>
      if !s.storting.sesjonAvsluttet &&
          s.regjering.gyldigStørrelse &&
          s.regjering.beslutningsdyktig &&
          !s.regjering.fratrådt &&
          (!s.regjering.rammetAvMistillit || nødvendigForretning) &&
          kontrasignertRiktig then
        some { s with lov := .lovMedSanksjon }
      else none
    | _ => none

  | .returnerLov =>
    -- § 78: retur uten sanksjon i åpen sesjon.
    match s.lov with
    | .forelagt u =>
      if !s.storting.sesjonAvsluttet then
        some { s with lov := .returnert u }
      else none
    | _ => none

  | .avsluttSesjon =>
    -- §§ 79 og 80: endelig sesjonsslutt avgjør forelagte/returnerte lovsaker.
    if s.storting.erKonstituert && !s.storting.sesjonAvsluttet then
      let nyLov := match s.lov with
        | .forelagt true | .returnert true => .lovUtenSanksjon79
        | .forelagt false | .returnert false => .forkastet
        | annen => annen
      some { s with
        storting := { s.storting with sesjonAvsluttet := true }
        lov := nyLov }
    else none

  | .reisRettssak frist =>
    -- § 95: en sak reises for domstolene med konkret rimelig-tid-frist.
    match s.domstol.aktivSak with
    | .ingenSak | .avgjortITide =>
      if s.tid.dag ≤ frist then
        some { s with domstol := { s.domstol with aktivSak := .pågående frist } }
      else none
    | .pågående _ => none

  | .utnevnDommer =>
    -- § 90 første ledd: fast dommerutnevnelse krever innstilling som allerede foreligger.
    match s.domstol.innstillingKlar with
    | some klarDag =>
      if klarDag ≤ s.tid.dag then
        some { s with domstol := { s.domstol with ledigeDommere := s.domstol.ledigeDommere + 1 } }
      else none
    | none => none

  | .avgjørSak =>
    -- §§ 90 og 95: avgjørelse krever en utnevnt dommer innen fristen (funn 137).
    match s.domstol.aktivSak with
    | .pågående frist =>
      if 0 < s.domstol.ledigeDommere && s.tid.dag ≤ frist then
        some { s with domstol := { s.domstol with aktivSak := .avgjortITide } }
      else none
    | _ => none

  | .anleggRiksrett iKretsen innenForeldelse =>
    -- §§ 86, 88 og 95: Stortinget anlegger sak mot medlem i kretsen;
    -- under streng sammensetning kan tiltalte ikke selv sitte blant de fem.
    if s.storting.erKonstituert && !s.domstol.riksrettAnlagt &&
        iKretsen && innenForeldelse && s.domstol.gyldigHøyesterett &&
        (!s.domstol.riksrettStreng || !s.domstol.riksrettTiltaltBlantFem) then
      some { s with domstol := { s.domstol with riksrettAnlagt := true } }
    else none

  | .avsluttRiksrett =>
    if s.domstol.riksrettAnlagt then
      some { s with domstol := { s.domstol with riksrettAnlagt := false } }
    else none

  | .avleggEd =>
    -- §§ 9 og 44: Kongen eller arveberettiget regent avlegger ed.
    if s.konge.kreverEd then
      some { s with konge := { s.konge with edAvlagt := true } }
    else none

  | .innkallStortingetVedDød avHøyesterett =>
    -- §§ 39 og 46: Statsrådet innkaller straks; Høyesterett etter fire uker (28 dager).
    if !s.konge.myndig && !s.konge.innkaltStorting &&
        (!avHøyesterett || 28 ≤ s.konge.dagerSidenDød) then
      some { s with
        konge := { s.konge with innkaltStorting := true }
        storting := { s.storting with samlet := true } }
    else none

  | .fremGrunnlovsforslag =>
    -- § 121 første ledd: forslag fremmes på 1., 2. eller 3. storting.
    if s.storting.erKonstituert && !s.storting.sesjonAvsluttet &&
        s.tid.valgperiode.innenGrunnlovsfrist && s.storting.grunnlovsforslagPeriode.isNone then
      some { s with
        storting := { s.storting with grunnlovsforslagPeriode := some s.tid.valgperiode.periode } }
    else none

  | .vedtaGrunnlovsendring tilStede ja eksterneVilkår =>
    -- §§ 73 og 121: avgjørelse på 1.–3. storting i neste valgperiode med minst 113 fremmøtte og 2/3 ja.
    match s.storting.grunnlovsforslagPeriode with
    | some forslagPeriode =>
      if s.storting.erKonstituert && !s.storting.sesjonAvsluttet &&
          s.tid.valgperiode.innenGrunnlovsfrist &&
          s.tid.valgperiode.periode == forslagPeriode + 1 &&
          grunnlovsTallkrav tilStede ja && eksterneVilkår then
        some { s with storting := { s.storting with grunnlovsforslagPeriode := none } }
      else none
    | none => none

  | .utstedProvisorisk17 innenfor17 striderMotLov striderMotGrunnlov =>
    -- § 17 (og fast konstitusjonell praksis om ikke-samlet Storting): Kongen kan gi
    -- provisoriske anordninger innenfor handel, toll, næringsveier og offentlig regulering,
    -- aldri i strid med Grunnloven eller gjeldende lov. Krever fungerende statsråd (§§ 12, 15, 27, 28).
    if !s.storting.samlet && s.regjering.fungerende && !s.krise.provisorisk17Aktiv &&
        innenfor17 && !striderMotLov && !striderMotGrunnlov then
      some { s with krise := { s.krise with provisorisk17Aktiv := true } }
    else none

  | .utstedBeredskapsforskrift3 striderMotGrunnlov =>
    -- Beredskapsloven § 3: under krig, krigsfare eller truet selvstendighet kan Kongen
    -- i statsråd gi forskrifter som utfyller eller fraviker vanlig lov — aldri Grunnloven.
    if s.krise.krigEllerKrigsfare && s.regjering.fungerende && !s.krise.beredskap3Aktiv &&
        !striderMotGrunnlov then
      some { s with krise := { s.krise with beredskap3Aktiv := true } }
    else none

  | .opphevKrisetiltak =>
    -- Beredskapsloven § 3 andre ledd (Stortingets opphevelsesrett) og stortingsoppheving/lovendring
    -- av § 17-anordninger (som uansett faller bort ved neste storting). Kongens egen
    -- opphevelsesadgang (§ 17 / § 3 andre ledd) er modellert separat i `Fullmakter.kanOppheve`.
    if s.storting.erKonstituert && !s.storting.sesjonAvsluttet &&
        (s.krise.provisorisk17Aktiv || s.krise.beredskap3Aktiv) then
      some { s with krise := { s.krise with provisorisk17Aktiv := false, beredskap3Aktiv := false } }
    else none

  | .gåTilNesteDag =>
    -- § 95: klokken kan ikke passere fristen for en uavgjort sak.
    if kanGåTilNesteDag s then
      let nyKonge :=
        if !s.konge.myndig && !s.konge.innkaltStorting then
          { s.konge with dagerSidenDød := s.konge.dagerSidenDød + 1 }
        else s.konge
      some { s with tid := s.tid.nesteDag, konge := nyKonge }
    else none

  | .gåTilNesteStorting =>
    -- Nytt storting åpnes etter avsluttet sesjon når Stortinget er konstituert.
    -- § 17: provisoriske anordninger gjelder bare «til neste storting» og faller bort;
    -- beredskapsforskrifter (§ 3) står til Stortinget opphever dem (`opphevKrisetiltak`).
    if s.storting.valg == .konstituert && s.storting.sesjonAvsluttet then
      let nyLov := if s.lov.erAvsluttet then .ingenSak else s.lov
      some { s with
        tid := s.tid.nesteStorting
        storting := { s.storting with samlet := true, sesjonAvsluttet := false }
        lov := nyLov
        krise := { s.krise with provisorisk17Aktiv := false } }
    else none

/-- Global overgangsrelasjon: `Tilstand → Handling → Tilstand → Prop`. -/
def lovligSteg (s : Tilstand) (h : Handling) (s' : Tilstand) : Prop :=
  utførSteg s h = some s'

/-- Boolsk prøve på om en handling er lovlig i en tilstand. -/
def kanUtføre (s : Tilstand) (h : Handling) : Bool :=
  (utførSteg s h).isSome

/-- Utfør en hel rekke handlinger sekvensielt. -/
def utførSti (s : Tilstand) : List Handling → Option Tilstand
  | [] => some s
  | h :: hs =>
    match utførSteg s h with
    | some s' => utførSti s' hs
    | none => none

/-- Induktiv fler-stegs overgangsrelasjon: lovlig sti av handlinger. -/
inductive Sti : Tilstand → List Handling → Tilstand → Prop where
  | tom (s : Tilstand) : Sti s [] s
  | steg {s s' s'' : Tilstand} {h : Handling} {hs : List Handling} :
      lovligSteg s h s' → Sti s' hs s'' → Sti s (h :: hs) s''

/-- Tilstand `s'` kan nås lovlig fra `s` gjennom null eller flere lovlige steg. -/
def Nåbar (s s' : Tilstand) : Prop :=
  ∃ hs, Sti s hs s'

/-! ## 7. Generelle begreper for livlighet, sperre og vranglås -/

/-- Fra `s` finnes en lovlig sti til en tilstand som oppfyller `Mål`. -/
def KanNå (s : Tilstand) (Mål : Tilstand → Prop) : Prop :=
  ∃ s', Nåbar s s' ∧ Mål s'

/-- Vranglås for et grunnlovsmål: ingen lovlig handlingsrekke fra `s` kan noen gang nå `Mål`. -/
def VranglåsFor (Mål : Tilstand → Prop) (s : Tilstand) : Prop :=
  ¬KanNå s Mål

/-- Det finnes minst én lovlig handling i `s`. -/
def HarLovligHandling (s : Tilstand) : Prop :=
  ∃ h s', lovligSteg s h s'

/-- Total vranglås: ikke ett eneste lovlig steg finnes fra `s`. -/
def TotalVranglås (s : Tilstand) : Prop :=
  ¬HarLovligHandling s

/-- En handling `h` er direkte sperret i `s`, men målet `Mål` kan likevel nås via en omvei. -/
def LøsbarSperre (s : Tilstand) (h : Handling) (Mål : Tilstand → Prop) : Prop :=
  (∀ s', ¬lovligSteg s h s') ∧ KanNå s Mål

/-- Et predikat er en tilstandsinvariant hvis hvert lovlig steg bevarer det. -/
def BevarerInvariant (I : Tilstand → Prop) : Prop :=
  ∀ s h s', I s → lovligSteg s h s' → I s'

/-! ## 8. Grunnleggende teoremer om tilstandsmaskinen -/

theorem lovligSteg_entydig {s s₁ s₂ : Tilstand} {h : Handling}
    (h₁ : lovligSteg s h s₁) (h₂ : lovligSteg s h s₂) : s₁ = s₂ := by
  unfold lovligSteg at h₁ h₂
  rw [h₁] at h₂
  exact Option.some.inj h₂

theorem kanUtføre_iff (s : Tilstand) (h : Handling) :
    kanUtføre s h = true ↔ ∃ s', lovligSteg s h s' := by
  unfold kanUtføre lovligSteg
  cases utførSteg s h <;> simp

theorem utførSti_eq_some_iff (s : Tilstand) (hs : List Handling) (s' : Tilstand) :
    utførSti s hs = some s' ↔ Sti s hs s' := by
  induction hs generalizing s with
  | nil =>
    constructor
    · intro h
      simp only [utførSti, Option.some.injEq] at h
      subst h
      exact Sti.tom s
    · intro h
      cases h
      rfl
  | cons h hs ih =>
    constructor
    · intro heq
      simp only [utførSti] at heq
      cases hsteg : utførSteg s h with
      | none => simp [hsteg] at heq
      | some sm =>
        simp [hsteg] at heq
        exact Sti.steg hsteg ((ih sm).mp heq)
    · intro hsti
      cases hsti with
      | steg h1 h2 =>
        simp only [utførSti, lovligSteg] at *
        rw [h1]
        exact (ih _).mpr h2

theorem Sti.append {s₁ s₂ s₃ : Tilstand} {hs₁ hs₂ : List Handling}
    (h₁ : Sti s₁ hs₁ s₂) (h₂ : Sti s₂ hs₂ s₃) : Sti s₁ (hs₁ ++ hs₂) s₃ := by
  induction h₁ with
  | tom => exact h₂
  | steg hsteg _ ih => exact Sti.steg hsteg (ih h₂)

theorem Nåbar.refl (s : Tilstand) : Nåbar s s :=
  ⟨[], Sti.tom s⟩

theorem Nåbar.enkelt {s s' : Tilstand} {h : Handling} (hs : lovligSteg s h s') :
    Nåbar s s' :=
  ⟨[h], Sti.steg hs (Sti.tom s')⟩

theorem Nåbar.trans {s₁ s₂ s₃ : Tilstand} (h₁ : Nåbar s₁ s₂) (h₂ : Nåbar s₂ s₃) :
    Nåbar s₁ s₃ := by
  rcases h₁ with ⟨hs₁, p₁⟩
  rcases h₂ with ⟨hs₂, p₂⟩
  exact ⟨hs₁ ++ hs₂, Sti.append p₁ p₂⟩

theorem Sti.bevarer {I : Tilstand → Prop} (hInv : BevarerInvariant I)
    {s s' : Tilstand} {hs : List Handling} (hI : I s) (hSti : Sti s hs s') : I s' := by
  induction hSti with
  | tom => exact hI
  | steg hsteg _ ih => exact ih (hInv _ _ _ hI hsteg)

theorem Nåbar.bevarer {I : Tilstand → Prop} (hInv : BevarerInvariant I)
    {s s' : Tilstand} (hI : I s) (hNå : Nåbar s s') : I s' := by
  rcases hNå with ⟨_, hSti⟩
  exact Sti.bevarer hInv hI hSti

/-- Hovedverktøy for vranglåsbevis: en invariant som utelukker målet gir `VranglåsFor`. -/
theorem vranglås_av_invariant {I Mål : Tilstand → Prop} (hInv : BevarerInvariant I)
    (hUtelukker : ∀ s, I s → ¬Mål s) {s : Tilstand} (hI : I s) :
    VranglåsFor Mål s := by
  rintro ⟨s', hNå, hMål⟩
  exact hUtelukker s' (Nåbar.bevarer hInv hI hNå) hMål

/-- Standard lovlig utgangstilstand for eksempler og tester. -/
def standardTilstand : Tilstand :=
  { tid := { dag := 0, valgperiode := { periode := 1, storting := 1 }, dato := { år := 2026, måned := 10, dag := 1 } }
    konge := {
      myndig := true
      utenlands := false
      iFelt := false
      syk := false
      nærmesteKan := true
      nærmesteMyndig := true
      barnErNeste := true
      barnKan := true
      barnMyndig := true
      edAvlagt := true
      innkaltStorting := true
      dagerSidenDød := 0 }
    regjering := {
      ordinære := 10
      statsministre := 1
      møtt := 10
      lovligForfall := true
      statsministerTilStede := true
      mistillit := .ingen
      avskjedSøkt := false
      fratrådt := false }
    storting := {
      valg := .konstituert
      samlet := true
      sesjonAvsluttet := false
      tilStede := 169
      grunnlovsforslagPeriode := none }
    lov := .ingenSak
    domstol := {
      høyesterettAntall := 20
      ledigeDommere := 1
      innstillingKlar := none
      aktivSak := .ingenSak
      riksrettAnlagt := false
      riksrettTiltaltBlantFem := false
      riksrettStreng := true }
    krise := {
      krigEllerKrigsfare := false
      provisorisk17Aktiv := false
      beredskap3Aktiv := false } }

end Grunnloven.Kjerne
