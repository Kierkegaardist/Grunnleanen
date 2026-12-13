import Grunnloven.Rettigheter

/-!
# Menneskerettigheter: §§ 101, 102, 104, 105, 106, 108, 109, 110 og 112 (delvis modell)

Kilde: `kilder/grunnloven_lovdata.html`. Modellen tar bare med det teksten selv avgjør.
Skjønnsspørsmål (om et inngrep er forholdsmessig, hvor mye vekt et barns mening skal ha,
om en nektelse er «nødvendig», hva eiendommen er verdt) blir ikke avgjort her. De gis
enten inn som fakta fra utsiden, eller svaret blir `Svar.åpent`.

Navnebruk: `rett…` er en rettighet for den enkelte. `plikt…` er en plikt for statens
myndigheter. `forbudt…` er noe Grunnloven selv forbyr. `Svar.åpent` betyr at Grunnloven
ikke avgjør spørsmålet alene.
-/

namespace Grunnloven.Vern

/-- Tre mulige svar. `åpent` betyr at Grunnloven ikke avgjør saken uten et skjønn
    eller regler utenfor modellen. -/
inductive Svar where
  | ja | nei | åpent
  deriving DecidableEq, Repr

/-! ## Rettigheter og plikter -/

inductive Art where
  | rettighet | plikt
  deriving DecidableEq, Repr

inductive Bærer where
  | enhver | alle | barn | borgerne | lovligOppholdt | norskeStatsborgere | utenEgetLivsopphold
  | ansatte | statensMyndigheter | lovgiver
  deriving DecidableEq, Repr

structure Norm where
  paragraf : Nat
  art : Art
  bærer : Bærer
  deriving DecidableEq, Repr

/-- Normene i modellen, punkt for punkt. Pliktene ligger alltid hos statens myndigheter
    eller lovgiver, rettighetene hos personer. -/
def normer : List Norm :=
  [ ⟨101, .rettighet, .enhver⟩, ⟨101, .rettighet, .alle⟩
  , ⟨102, .rettighet, .enhver⟩, ⟨102, .plikt, .statensMyndigheter⟩
  , ⟨104, .rettighet, .barn⟩, ⟨104, .plikt, .statensMyndigheter⟩
  , ⟨105, .rettighet, .enhver⟩
  , ⟨106, .rettighet, .lovligOppholdt⟩, ⟨106, .rettighet, .enhver⟩
  , ⟨106, .rettighet, .norskeStatsborgere⟩
  , ⟨108, .plikt, .statensMyndigheter⟩
  , ⟨109, .rettighet, .enhver⟩, ⟨109, .rettighet, .barn⟩, ⟨109, .plikt, .statensMyndigheter⟩
  , ⟨110, .plikt, .statensMyndigheter⟩, ⟨110, .rettighet, .utenEgetLivsopphold⟩
  , ⟨110, .rettighet, .ansatte⟩, ⟨110, .plikt, .lovgiver⟩
  , ⟨112, .rettighet, .enhver⟩, ⟨112, .rettighet, .borgerne⟩
  , ⟨112, .plikt, .statensMyndigheter⟩ ]

def offentlig : Bærer → Bool
  | .statensMyndigheter | .lovgiver => true
  | _ => false

theorem pliktHosOffentlige : normer.all (fun n => (n.art == .plikt) == offentlig n.bærer) = true := by
  decide

/-- Registeret tar bare med den uttrykkelige tilretteleggingsplikten i § 108. -/
theorem paragraf108BarePlikt :
    (normer.filter (·.paragraf == 108)).all (·.art == .plikt) = true := by decide

/-- § 105 har ingen egen plikt-norm i modellen: kravet retter seg mot statskassen
    gjennom rettigheten selv, og er likevel ikke valgfritt (se `delvisErstatningErBrudd`). -/
theorem paragraf105BareRettighet :
    (normer.filter (·.paragraf == 105)).all (·.art == .rettighet) = true := by decide

/-! ## § 101. Forenings- og forsamlingsfrihet -/

inductive Foreningshandling where
  | danne | sluttSegTil | meldeSegUt
  deriving DecidableEq, Repr

inductive Foreningstype where
  | alminnelig | fagforening | politiskParti
  deriving DecidableEq, Repr

/-- Første ledd: alle tre handlinger og alle typer foreninger er omfattet.
    «Herunder» gjør fagforeninger og partier til eksempler, ikke en uttømmende liste. -/
def omfattetForening (_ : Foreningshandling) (_ : Foreningstype) : Bool := true

/-- Andre ledd. Om forsamlingen eller demonstrasjonen er fredelig, avgjøres utenfra. -/
def omfattetForsamling (fredelig : Bool) : Bool := fredelig

/-- Utenfor virkeområdet avgir modellen ingen vurdering. -/
def inngrepEtter101 (omfattet : Bool) : Option Svar := if omfattet then some .åpent else none

/-- Utmelding og innmelding har samme plass i virkeområdet. -/
theorem utmeldingLikeVernet (t : Foreningstype) :
    omfattetForening .meldeSegUt t = omfattetForening .sluttSegTil t := rfl

/-- Moteksempel: en voldelig demonstrasjon er ikke vernet av § 101. -/
theorem voldeligIkkeVernet : omfattetForsamling false = false := rfl

/-- Selv når møtet faller utenfor andre ledd, må et inngrep i en
    foreningshandling vurderes særskilt etter første ledd. -/
theorem foreningUavhengigAvMøtet (h : Foreningshandling) (t : Foreningstype) :
    inngrepEtter101 (omfattetForening h t) = some .åpent ∧
    inngrepEtter101 (omfattetForsamling false) = none := ⟨rfl, rfl⟩

/-- Et inngrep i en fredelig forsamling blir aldri automatisk godtatt. -/
theorem fredeligAldriAutomatisk : inngrepEtter101 (omfattetForsamling true) ≠ some .ja := by decide

/-! ## § 102. Privatliv og husransakelse -/

inductive Vernegode where
  | privatliv | familieliv | hjem | kommunikasjon
  deriving DecidableEq, Repr

/-- Første ledd første punktum gir rett til respekt for alle fire. -/
def rettTilRespekt (_ : Vernegode) : Bool := true

/-- Første ledd annet punktum. Utenfor kriminelle tilfeller er husransakelse forbudt.
    I kriminelle tilfeller forbyr ikke annet punktum den, men den er ikke dermed lovlig:
    rett til respekt for hjemmet gjelder fortsatt, og lovhjemmel kreves utenfor modellen. -/
def husransakelseTillatt (kriminelt : Bool) : Svar := if kriminelt then .åpent else .nei

/-- Annet ledd: en plikt for staten til å sikre vern om den personlige integritet. -/
def pliktIntegritet : Norm := ⟨102, .plikt, .statensMyndigheter⟩

theorem husransakelseUtenKriminaltilfelle : husransakelseTillatt false = .nei := rfl

/-- Moteksempel: et kriminelt tilfelle gjør ikke en husransakelse automatisk lovlig. -/
theorem kriminaltilfelleIkkeNok : husransakelseTillatt true ≠ .ja := by decide

theorem åpentVedKrimineltTilfelle :
    husransakelseTillatt true = .åpent ∧ rettTilRespekt .hjem = true := ⟨rfl, rfl⟩

/-- Husransakelse er aldri automatisk tillatt etter modellen. -/
theorem husransakelseAldriAutomatisk (k : Bool) : husransakelseTillatt k ≠ .ja := by
  cases k <;> decide

theorem integritetErPlikt : pliktIntegritet ∈ normer := by decide

/-- Brev regnes som kommunikasjon. Prøv sted og hjemmel sammen med en
    ekstern vurdering av respekten for kommunikasjonen. Et ja gjelder
    bare disse tre kravene. Plikten i § 102 andre ledd prøves ikke her. -/
def brevvilkår (iAnstalt : Bool) (hjemmel respekt : Rettigheter.Svar) : Rettigheter.Svar :=
  Rettigheter.begge (Rettigheter.inngrepsvilkår (.brevsensur iAnstalt) hjemmel) respekt

theorem stedOgHjemmelIkkeNok (respekt : Rettigheter.Svar) :
    rettTilRespekt .kommunikasjon = true ∧
    Rettigheter.inngrepsvilkår (.brevsensur true) .ja = .ja ∧
    brevvilkår true .ja respekt = respekt := by
  cases respekt <;> decide

theorem utenforAnstalt (hjemmel respekt : Rettigheter.Svar) :
    brevvilkår false hjemmel respekt = .nei := rfl

/-! ## § 104. Barn -/

/-- En avgjørelse sett fra barnets side. Feltene er fakta om saksbehandlingen,
    ikke vurderinger modellen gjør selv. -/
structure Barnesak where
  /-- Spørsmålet gjelder barnet selv (retten til å bli hørt). -/
  gjelderBarnet : Bool
  /-- Handlingen eller avgjørelsen berører barnet (barnets beste). -/
  berørerBarnet : Bool
  rettTilÅBliHørtIvaretatt : Bool
  /-- Ingen mening er uttrykt (none), eller ekstern vurdering av om meningen
      har fått vekt i samsvar med barnets alder og utvikling. -/
  riktigVekt : Option Svar
  /-- Barnets beste er tatt med som et grunnleggende hensyn. -/
  barnetsBesteGrunnleggende : Bool
  deriving DecidableEq, Repr

/-- Første ledd annet punktum: retten til å bli hørt. -/
def bruddPåHøring (s : Barnesak) : Bool := s.gjelderBarnet && !s.rettTilÅBliHørtIvaretatt

/-- Annet ledd: barnets beste skal være et grunnleggende hensyn. -/
def bruddPåBarnetsBeste (s : Barnesak) : Bool := s.berørerBarnet && !s.barnetsBesteGrunnleggende

/-- Første ledd annet punktum. Barnet har ingen plikt til å uttale seg. -/
def bruddPåVekting (s : Barnesak) : Bool :=
  s.gjelderBarnet && s.riktigVekt == some .nei

/-- Vi påviser bare brudd på de tre kravene. Selv uten påvist brudd
    står utfallet åpent. Barnets beste er ikke nødvendigvis avgjørende. -/
def vurder104 (s : Barnesak) : Svar :=
  if bruddPåHøring s || bruddPåVekting s || bruddPåBarnetsBeste s then .nei else .åpent

theorem manglendeHøringsrett (b v : Bool) (vekt : Option Svar) :
    vurder104 ⟨true, b, false, vekt, v⟩ = .nei := rfl

theorem hørtErIkkeNok :
    vurder104 ⟨true, true, true, some .nei, true⟩ = .nei ∧
    vurder104 ⟨true, true, true, some .ja, true⟩ = .åpent := ⟨rfl, rfl⟩

theorem taushetOgUvisshet :
    vurder104 ⟨true, true, true, none, true⟩ = .åpent ∧
    vurder104 ⟨true, true, true, some .åpent, true⟩ = .åpent := ⟨rfl, rfl⟩

theorem berørtUtenEgetSpørsmål (vekt : Option Svar) (hensyn : Bool) :
    vurder104 ⟨false, true, false, vekt, hensyn⟩ =
      if hensyn then .åpent else .nei := by
  cases hensyn <;> rfl

theorem aldriAutomatiskJa (s : Barnesak) : vurder104 s ≠ .ja := by
  unfold vurder104; split <;> decide

theorem utenforKravene (h v : Bool) (vekt : Option Svar) :
    vurder104 ⟨false, false, h, vekt, v⟩ = .åpent := rfl

theorem barnetsUtviklingErPlikt : (⟨104, .plikt, .statensMyndigheter⟩ : Norm) ∈ normer := by decide

/-! ## § 105. Full erstatning ved avståelse -/

inductive Eiendom where
  | rørlig | urørlig
  deriving DecidableEq, Repr

structure Avståelse where
  eiendom : Eiendom
  /-- Statens tarv fordrer avståelsen. -/
  statensTarv : Bool
  tilOffentligBruk : Bool
  /-- Full verdi, fastsatt utenfor modellen (for eksempel ved skjønn). -/
  verdi : Nat
  deriving DecidableEq, Repr

def omfattet105 (a : Avståelse) : Bool := a.statensTarv && a.tilOffentligBruk

/-- Kravet: full verdi fra statskassen. «Bør» i teksten leses som en plikt, ikke et valg,
    så kravet er aldri en del av verdien. -/
def erstatningskrav (a : Avståelse) : Option Nat :=
  if omfattet105 a then some a.verdi else none

structure Utbetaling where
  fraStatskassen : Nat
  fraAndre : Nat
  deriving DecidableEq, Repr

/-- Bare beløp som tilskrives statskassen teller i denne lesningen.
    Utenfor virkeområdet prøves ikke betalingen. -/
def oppfylt105 (a : Avståelse) (u : Utbetaling) : Option Bool :=
  (erstatningskrav a).map fun krav => decide (krav ≤ u.fraStatskassen)

theorem utenfor105 (a : Avståelse) (u : Utbetaling) :
    oppfylt105 a u = none ↔ omfattet105 a = false := by
  cases h : omfattet105 a <;> simp [oppfylt105, erstatningskrav, h]

theorem fullErstatningOppfyller (a : Avståelse) (u : Utbetaling) :
    oppfylt105 a u = some true ↔ omfattet105 a = true ∧ a.verdi ≤ u.fraStatskassen := by
  cases h : omfattet105 a <;> simp [oppfylt105, erstatningskrav, h]

theorem delvisErstatningErBrudd (a : Avståelse) (h : omfattet105 a = true) (u : Utbetaling)
    (mindre : u.fraStatskassen < a.verdi) : oppfylt105 a u = some false := by
  simp [oppfylt105, erstatningskrav, h, mindre]

/-- Kravet gjelder rørlig og urørlig eiendom likt. -/
theorem likeForAlleEiendommer (t o : Bool) (v : Nat) :
    erstatningskrav ⟨.rørlig, t, o, v⟩ = erstatningskrav ⟨.urørlig, t, o, v⟩ := rfl

/-- Moteksempel: 99 av 100 er ikke full erstatning. -/
theorem nittiniAvHundre : oppfylt105 ⟨.urørlig, true, true, 100⟩ ⟨99, 0⟩ = some false := by decide

/-- Samme totalsum, ulik kilde. -/
theorem totalsumIkkeNok :
    oppfylt105 ⟨.rørlig, true, true, 100⟩ ⟨99, 1⟩ = some false ∧
    oppfylt105 ⟨.rørlig, true, true, 100⟩ ⟨100, 0⟩ = some true := by decide

/-! ## § 106. Bevegelsesfrihet -/

/-- Personkretsen i første ledd. Et nei sier bare at dette vernet ikke følger her. -/
def rettTilBevegelse (lovligOpphold : Bool) : Bool := lovligOpphold

def rettTilBostedsvalg (lovligOpphold : Bool) : Bool := lovligOpphold

theorem sammePersonkrets (lovlig : Bool) :
    rettTilBevegelse lovlig = rettTilBostedsvalg lovlig := rfl

inductive Utreisegrunn where
  | ingen | effektivRettsforfølgelse | avtjeningAvVerneplikt
  deriving DecidableEq, Repr

/-- Nødvendigheten vurderes utenfra for den oppgitte grunnen.
    «Ingen» betyr at ingen av de to grunnene foreligger. -/
def unntakForUtreise (grunn : Utreisegrunn) (nødvendig : Svar) : Svar :=
  match grunn with
  | .ingen => .nei
  | .effektivRettsforfølgelse | .avtjeningAvVerneplikt => nødvendig

theorem unntakForUtreiseIff (g : Utreisegrunn) (n : Svar) :
    unntakForUtreise g n = .ja ↔
      (g = .effektivRettsforfølgelse ∨ g = .avtjeningAvVerneplikt) ∧ n = .ja := by
  cases g <;> cases n <;> decide

/-- Annet ledd verner alle. Et unntak gir ingen selvstendig hjemmel. -/
def nektUtreiseTillatt (grunn : Utreisegrunn) (nødvendig : Svar) : Svar :=
  if unntakForUtreise grunn nødvendig = .nei then .nei else .åpent

theorem unntakGirIkkeTillatelse (g : Utreisegrunn) (n : Svar)
    (h : unntakForUtreise g n = .ja) : nektUtreiseTillatt g n = .åpent := by
  simp [nektUtreiseTillatt, h]

theorem uavklartNødvendighet (g : Utreisegrunn) (h : g ≠ .ingen) :
    nektUtreiseTillatt g .åpent = .åpent := by
  cases g <;> first | contradiction | rfl

/-- Annet ledd annet punktum: norske statsborgere kan aldri nektes adgang. For andre sier
    paragrafen ingenting. -/
def nektInnreiseTillatt (norskStatsborger : Bool) : Svar :=
  if norskStatsborger then .nei else .åpent

theorem utenGrunnForbudt (n : Svar) : nektUtreiseTillatt .ingen n = .nei := rfl

/-- Et angitt formål alene er ikke nok: kravet om nødvendighet må også være oppfylt. -/
theorem grunnUtenNødvendighet (g : Utreisegrunn) : nektUtreiseTillatt g .nei = .nei := by
  cases g <;> rfl

theorem statsborgerAlltidInn : nektInnreiseTillatt true = .nei := rfl

/-- Moteksempel: en utlending har ingen innreiserett etter § 106, men nektelse er heller
    ikke automatisk tillatt. -/
theorem utlendingÅpent : nektInnreiseTillatt false = .åpent := rfl

/-- Utreisevernet gjelder også uten lovlig opphold, selv om bevegelsesvernet ikke gjør det. -/
theorem utreiseVidereEnnBevegelse :
    rettTilBevegelse false = false ∧ nektUtreiseTillatt .ingen .åpent = .nei := ⟨rfl, rfl⟩

/-! ## § 108. Samene -/

inductive SamiskOmråde where
  | språk | kultur | samfunnsliv
  deriving DecidableEq, Repr

inductive Formål108 where
  | sikre | utvikle
  deriving DecidableEq, Repr

/-- Har statens myndigheter lagt til rette for at det samiske folk som urfolk
    kan sikre eller utvikle sitt eget språk, sin kultur eller sitt samfunnsliv?
    Hver vurdering gis utenfra. Ett tiltak kan dekke flere formål og områder. -/
def dekker108 (tilrettelagt : SamiskOmråde → Formål108 → Prop) : Prop :=
  ∀ o f, tilrettelagt o f

theorem språkAleneIkkeNok : ¬dekker108 (fun o _ => o = .språk) := by
  intro h
  have := h .kultur .sikre
  contradiction

/-- Selv når alle tre områder er med, kan ett formål mangle på ett område. -/
theorem ettHullErNok (område : SamiskOmråde) (formål : Formål108) :
    ¬dekker108 (fun o f => o ≠ område ∨ f ≠ formål) := by
  intro h
  exact (h område formål).elim (· rfl) (· rfl)

/-! ## § 109. Utdanning -/

/-- Bare særregelen for barn. Den allmenne retten står i normregisteret. -/
def rettTilGrunnleggendeOpplæring (barn : Bool) : Bool := barn

theorem utdannelseOgsåForVoksne :
    (⟨109, .rettighet, .enhver⟩ : Norm) ∈ normer ∧
    rettTilGrunnleggendeOpplæring false = false := by decide

/-- Annet ledd. Begge vurderingene av statens innsats må gjøres utenfor modellen. -/
def oppfylt109AndreLedd (adgangTilVideregående likeMuligheterEtterKvalifikasjoner : Prop) : Prop :=
  adgangTilVideregående ∧ likeMuligheterEtterKvalifikasjoner

/-- Opptakskriterier til høyere utdanning. -/
inductive Kriterium where
  | karakterer | opptaksprøve | bosted | foreldresInntekt | kjønn
  deriving DecidableEq, Repr

/-- Eksempel på en avgrenset kvalifikasjonsmodell. Vi tar ikke stilling
    til om andre kriterier, positive tiltak eller kvoter er lovlige. -/
def kvalifikasjon : Kriterium → Bool
  | .karakterer | .opptaksprøve => true
  | _ => false

/-- En søker beskrives ved verdien for hvert kriterium. -/
abbrev Søker := Kriterium → Nat

/-- Vi krever like poeng for samme karakterer og opptaksprøve i eksempelet. -/
structure Opptaksregel where
  poeng : Søker → Nat
  /-- Søkere med like kvalifikasjoner får like poeng. -/
  bareKvalifikasjoner : ∀ a b : Søker,
    (∀ k, kvalifikasjon k = true → a k = b k) → poeng a = poeng b

def likeKvalifisert (a b : Søker) : Prop := ∀ k, kvalifikasjon k = true → a k = b k

theorem likeKvalifiserteLikePoeng (r : Opptaksregel) (a b : Søker) (h : likeKvalifisert a b) :
    r.poeng a = r.poeng b := r.bareKvalifikasjoner a b h

/-- Tenkt vilkår for å delta i rangeringen. -/
def oppfyllerBostedskrav (s : Søker) : Prop := s .bosted = 0

/-- Et separat bostedskrav kan stenge én søker ute før rangeringen,
    uansett hvilken poengregel som brukes. -/
theorem likePoengUlikAdgang (r : Opptaksregel) :
    ∃ a b : Søker, likeKvalifisert a b ∧ r.poeng a = r.poeng b ∧
      oppfyllerBostedskrav a ∧ ¬oppfyllerBostedskrav b := by
  let a : Søker := fun _ => 0
  let b : Søker := fun k => if k = .bosted then 1 else 0
  have h : likeKvalifisert a b := by
    intro k hk
    cases k <;> simp_all [kvalifikasjon, a, b]
  exact ⟨a, b, h, likeKvalifiserteLikePoeng r a b h, rfl, by simp [oppfyllerBostedskrav, b]⟩

/-- En regel som summerer karakterer og prøve, oppfyller kravet. -/
def summeregel : Opptaksregel where
  poeng s := s .karakterer + s .opptaksprøve
  bareKvalifikasjoner a b h := by
    simp only [h .karakterer rfl, h .opptaksprøve rfl]

/-- Moteksempel til poenglikhet i den valgte modellen. -/
theorem bostedspoengBryterPoenglikhet :
    ¬∃ r : Opptaksregel, ∀ s, r.poeng s = s .karakterer + s .bosted := by
  intro ⟨r, hr⟩
  obtain ⟨a, b, h, lik, ha, hb⟩ := likePoengUlikAdgang r
  rw [hr, hr] at lik
  rw [h .karakterer rfl] at lik
  exact hb ((Nat.add_left_cancel lik).symm.trans ha)

/-! ## § 110. Arbeid og livsopphold -/

/-- For hver arbeidsdyktig person vurderes statens tilrettelegging for
    livsopphold ved arbeid eller næring utenfor modellen. -/
structure Livsopphold where
  arbeidsdyktig : Bool
  lagtTilRette : Bool
  harBestemtJobb : Bool
  kanSørgeSelv : Bool

def oppfyltForPerson (p : Livsopphold) : Prop :=
  p.arbeidsdyktig = true → p.lagtTilRette = true

/-- Bare grunnlaget i første ledd annet punktum. -/
def rettTilStøtte (kanSørgeSelv : Bool) : Bool := !kanSørgeSelv

/-- Nivået på støtten står ikke i Grunnloven. -/
def støttenivå (_ : Bool) : Option Nat := none

/-- Tilrettelegging kan i modellen gå sammen med både fravær av en bestemt
    jobb og behov for offentlig støtte. -/
theorem ingenJobbgaranti :
    ∃ p : Livsopphold, p.arbeidsdyktig = true ∧ oppfyltForPerson p ∧
      p.harBestemtJobb = false ∧ rettTilStøtte p.kanSørgeSelv = true :=
  ⟨⟨true, true, false, false⟩, rfl, fun _ => rfl, rfl, rfl⟩

theorem støttevilkår (k : Bool) : rettTilStøtte k = true ↔ k = false := by
  cases k <;> decide
theorem nivåIkkeFastsatt (k : Bool) : støttenivå k = none := rfl
/-- Registeret skiller ansatte på egen arbeidsplass fra den som gir nærmere regler. -/
theorem medbestemmelseVedLov :
    (⟨110, .rettighet, .ansatte⟩ : Norm) ∈ normer ∧
    (⟨110, .plikt, .lovgiver⟩ : Norm) ∈ normer := by decide

/-! ## § 112. Miljø -/

/-- Første ledd første punktum. De tre miljøvilkårene vurderes utenfra. -/
def miljøvilkår (helsenSikret produksjonsevneBevart mangfoldBevart : Prop) : Prop :=
  helsenSikret ∧ produksjonsevneBevart ∧ mangfoldBevart

inductive Inngrepsfase where
  | planlagt | iverksatt
  deriving DecidableEq, Repr

inductive Opplysning where
  | tilstand | virkninger
  deriving DecidableEq, Repr

/-- Hvilke emner omfattes av borgernes kunnskapsrett i annet ledd?
    Uten angitt fase vet vi ikke om det finnes et planlagt eller iverksatt inngrep. -/
def rettTilKunnskap : Opplysning → Option Inngrepsfase → Svar
  | .tilstand, _ | .virkninger, some _ => .ja
  | .virkninger, none => .åpent

/-- Kjente vurderinger av samme disponering. Det siste feltet angir om
    betraktningen ivaretar miljøretten også for etterslekten. -/
structure Disponering where
  langsiktig : Bool
  allsidig : Bool
  etterslekten : Bool
  deriving DecidableEq, Repr

/-- Første ledd annet punktum. Et kjent avvik gir nei til disponeringen.
    Oppfylte delkrav avgjør ikke om miljøretten i første punktum er sikret. -/
def vurder112 (d : Disponering) : Svar :=
  if d.langsiktig && d.allsidig && d.etterslekten then .åpent else .nei

theorem kunnskapFørOgEtter (fase : Inngrepsfase) :
    rettTilKunnskap .virkninger (some fase) = .ja := rfl

theorem utenAngittFase :
    rettTilKunnskap .tilstand none = .ja ∧
    rettTilKunnskap .virkninger none = .åpent := ⟨rfl, rfl⟩

theorem utenEtterslektenBrudd (l a : Bool) : vurder112 ⟨l, a, false⟩ = .nei := by
  cases l <;> cases a <;> rfl

/-- Delprøven gir aldri en positiv konklusjon om hele disponeringen. -/
theorem helVurderingIkkeFasit : vurder112 ⟨true, true, true⟩ = .åpent := rfl

theorem helseKanSvikte :
    vurder112 ⟨true, true, true⟩ = .åpent ∧ ¬miljøvilkår False True True :=
  ⟨rfl, fun h => h.1⟩

theorem miljøAldriAutomatisk (d : Disponering) : vurder112 d ≠ .ja := by
  unfold vurder112; split <;> decide

/-- Tredje ledd. Det må vurderes utenfra om tiltakene gjennomfører grunnsetningene. -/
def oppfyltTiltaksplikt (iverksatt gjennomfører : Prop) : Prop :=
  iverksatt ∧ gjennomfører

theorem iverksettingAleneIkkeNok : ¬oppfyltTiltaksplikt True False := fun h => h.2

theorem tiltaksplikt : (⟨112, .plikt, .statensMyndigheter⟩ : Norm) ∈ normer := by decide

end Grunnloven.Vern
