import Grunnloven.Valg
import Grunnloven.Statsraad

/-!
# Stortinget: §§ 61–69, 71–72, 74–75 og 82–85 (delvis modell)

Kilde: `kilder/grunnloven_lovdata.html`. § 70 er opphevet, og § 73 er modellert i
`Grunnloven/Grunnlovsendring.lean`. Modellen tar bare med utvalgte, presise regler.
Den sier ikke noe om valglov, stortingets forretningsorden eller praksis.

Navnebruk: `plikt…` er en plikt som kan brytes uten at noe blir ugyldig.
`kan…`, `gyldig…` og `tillatt…` beskriver hva Grunnloven godtar.
-/

namespace Grunnloven.Storting

/-! ## §§ 61–62. Valgbarhet og møterett -/

/-- Stillinger som § 62 nevner. `departementsansatt` er en tjenestemann ved
    statsrådets kontorer som verken er statssekretær eller politisk rådgiver. -/
inductive Stilling where
  | ingen | departementsansatt | statssekretær | politiskRådgiver
  | høyesterettsdommer | utenrikstjenesten | statsråd
  deriving DecidableEq, Repr

open Stilling

/-- § 62 første ledd: hvem som ikke kan stille til valg. -/
def kanStille : Stilling → Bool
  | departementsansatt | høyesterettsdommer | utenrikstjenesten => false
  | _ => true

/-- § 62 annet ledd: hvem som ikke kan møte som representant. -/
def utenMøteforbud : Stilling → Bool
  | statsråd | statssekretær | politiskRådgiver => false
  | _ => true

/-- §§ 61–62. Stemmerett er nødvendig, men ikke tilstrekkelig: andre krav i
    valgloven er ikke modellert. -/
def valgbar (stemmerett : Bool) (s : Stilling) : Bool := stemmerett && kanStille s

theorem utenStemmerett (s : Stilling) : valgbar false s = false := rfl

/-- §§ 50 og 61–62. Stemmerett alene opphever ikke stillingsforbudet. -/
theorem stemmerettErIkkeNok (år : Nat) :
    Valg.stemmerett true år (år + 18) false false = true ∧
    valgbar (Valg.stemmerett true år (år + 18) false false) departementsansatt = false := by
  rw [Valg.fyllerAtten]
  decide

/-- De to forbudene i § 62 rammer aldri samme stilling. -/
theorem forbudeneErAdskilte (s : Stilling) : kanStille s = false → utenMøteforbud s = true := by
  cases s <;> decide

/-- En statsråd kan velges, men kan ikke møte. -/
theorem statsrådKanVelgesMenIkkeMøte : valgbar true statsråd = true ∧ utenMøteforbud statsråd = false := by
  decide

/-- Statssekretærer og politiske rådgivere er unntatt fra valgforbudet, men ikke fra møteforbudet. -/
theorem politiskLedelse :
    kanStille statssekretær ∧ kanStille politiskRådgiver ∧
    ¬utenMøteforbud statssekretær ∧ ¬utenMøteforbud politiskRådgiver := by
  decide

theorem embetsverketKanIkkeStille : kanStille departementsansatt = false := rfl

/-! ## § 63. Plikt til å stå på liste og motta valg -/

/-- Plikten til å bli ført opp faller bort ved skriftlig melding for den aktuelle listen.
    Frister og form fastsettes ved lov og er ikke modellert. -/
def pliktTilÅFøresOpp (reservasjonForListen : Bool) : Bool := !reservasjonForListen

/-- Den som er valgt, plikter å motta valget. Ved valg i flere distrikter plikter
    vedkommende å melde hvilket valg som mottas. -/
structure ValgtIDistrikter where
  distrikter : Nat

def pliktTilÅMotta (v : ValgtIDistrikter) : Bool := decide (0 < v.distrikter)
def pliktTilMelding (v : ValgtIDistrikter) : Bool := decide (2 ≤ v.distrikter)

theorem meldingForutsetterValg (v : ValgtIDistrikter) :
    pliktTilMelding v = true → pliktTilÅMotta v = true := by
  simp [pliktTilMelding, pliktTilÅMotta]; omega

/-! ## § 64. Fullmakter og klage -/

/-- Hvem som avgjør. Klagerett og klagegrunner ellers fastsettes ved lov. -/
inductive Organ where
  | stortinget | høyesterett | riksvalgstyret
  deriving DecidableEq, Repr

def avgjørFullmaktenesLovlighet : Organ := .stortinget

/-- § 64 andre ledd. Bare den uttrykkelige klageveien her.
    Liste og fullmaktsavgjørelse må gjelde samme stortingsvalg. -/
def klageinstans (stiltListeVedValget gjelderStortingetsFullmaktsavgjørelse : Bool) :
    Option Organ :=
  if stiltListeVedValget && gjelderStortingetsFullmaktsavgjørelse then some .høyesterett
  else none

theorem beggeKlagevilkår (liste sak : Bool) :
    klageinstans liste sak = some .høyesterett ↔ liste = true ∧ sak = true := by
  cases liste <;> cases sak <;> decide

/-- § 54 sjette ledd. Bare omgjøring av et vedtak om omvalg etter femte ledd. -/
def omgjøringsforbud (nyvalgtStorting vedtakFraTidligereStorting : Bool) : Bool :=
  nyvalgtStorting && vedtakFraTidligereStorting

/-- Et faktisk vedtak etter § 54 eller en ugyldighetsavgjørelse etter § 64. -/
inductive Omvalgsgrunnlag where
  | omvalgsvedtak
  | ugyldighet (organ : Organ)
  deriving Repr

inductive Omvalgsstatus where
  | venter
  | endeligGodkjent (valgtPåNytt : Bool)
  deriving Repr

/-- For en opprinnelig valgt representant berørt av omvalget.
    Begge grunnlag gir samme overgang. Etterpå brukes det nye valgresultatet. -/
def sitterIVervet (_grunnlag : Omvalgsgrunnlag) : Omvalgsstatus → Bool
  | .venter => true
  | .endeligGodkjent valgtPåNytt => valgtPåNytt

theorem vervVedOmvalg (g : Omvalgsgrunnlag) (valgtPåNytt : Bool) :
    sitterIVervet g .venter = true ∧
    sitterIVervet g (.endeligGodkjent valgtPåNytt) = valgtPåNytt := by
  constructor <;> rfl

/-! ## §§ 65–66. Godtgjørelse og vern -/

inductive Reisende where
  | representant
  | vararepresentant (innkalt : Bool)

/-- § 65 første ledd. Godtgjørelse for reisen fra Stortinget til hjemmet og tilbake
    i én ferie. Beløpet fastsettes ved lov. -/
def feriereiseDekkes (person : Reisende) (feriedager : Nat) : Bool :=
  match person with
  | .vararepresentant false => false
  | _ => decide (14 ≤ feriedager)

theorem ferieForVara (innkalt : Bool) (dager : Nat) :
    feriereiseDekkes (.vararepresentant innkalt) dager = true ↔
      innkalt = true ∧ 14 ≤ dager := by
  cases innkalt <;> simp [feriereiseDekkes]

/-- § 66 første punktum. Vern mot personlig heftelse på reise og under opphold,
    med mindre representanten gripes i offentlig forbrytelse. -/
def vernMotHeftelse (påReiseEllerOpphold grepetIOffentligForbrytelse : Bool) : Bool :=
  påReiseEllerOpphold && !grepetIOffentligForbrytelse

inductive Ansvarsvern where
  | vernet | uavklart
  deriving DecidableEq, Repr

/-- § 66 andre punktum. Gjelder forsøk på å trekke en representant til ansvar
    utenfor forsamlingene. Bestemmelsen gir ikke selv grunnlag for ansvar. -/
def ansvarsvernUtenfor (meningYtretIForsamlingen : Bool) : Ansvarsvern :=
  if meningYtretIForsamlingen then .vernet else .uavklart

theorem unntaketGjelderBareHeftelse (reise : Bool) :
    vernMotHeftelse reise true = false ∧ ansvarsvernUtenfor true = .vernet := by
  cases reise <;> decide

theorem grepetUtenVern (reise : Bool) : vernMotHeftelse reise true = false := by
  cases reise <;> rfl

/-! ## §§ 67–69 og 71. Storting, møtested, sammenkalling og valgperiode -/

/-- § 67. Sammenlign valgte representanter og medlemmer ved konstituering.
    Midlertidig møterett for vararepresentanter er et annet spørsmål. -/
def rettSammensatt {PersonId : Type} (valgte medlemmer : List PersonId) : Prop :=
  valgte.Nodup ∧ medlemmer.Perm valgte

theorem medlemstallBevart {α : Type} (v m : List α) (h : rettSammensatt v m) :
    m.length = v.length := h.2.length_eq

theorem sammePersonerUtenDuplikater {α : Type} (v m : List α) (h : rettSammensatt v m) :
    m.Nodup ∧ ∀ p, p ∈ m ↔ p ∈ v :=
  ⟨h.2.nodup_iff.mpr h.1, fun _ => h.2.mem_iff⟩

/-- § 68. Hovedstaden, med mindre kongen velger en annen by i riket på grunn av overordentlige
    omstendigheter. Bekjentgjøringen er en plikt (`måBekjentgjøres`). -/
inductive Sted where
  | hovedstaden | annenBy
  deriving DecidableEq, Repr

def møtested (overordentligeOmstendigheter kongenVelgerAnnenBy : Bool) : Sted :=
  if overordentligeOmstendigheter && kongenVelgerAnnenBy then .annenBy else .hovedstaden

def måBekjentgjøres (s : Sted) : Bool := s == .annenBy

theorem hovedstadenUtenUnntak (k : Bool) : møtested false k = .hovedstaden := rfl

theorem kunngjøringsplikt (omstendigheter valg : Bool) :
    måBekjentgjøres (møtested omstendigheter valg) = true ↔
      omstendigheter = true ∧ valg = true := by
  cases omstendigheter <;> cases valg <;> decide

/-- § 69. Kongen kan sammenkalle når Stortinget ikke er samlet og kongen finner det nødvendig. -/
def kanSammenkalle (samlet kongenFinnerNødvendig : Bool) : Bool := !samlet && kongenFinnerNødvendig

theorem vilkårForSammenkalling (samlet nødvendig : Bool) :
    kanSammenkalle samlet nødvendig = true ↔ samlet = false ∧ nødvendig = true := by
  cases samlet <;> cases nødvendig <;> decide

/-- § 71. Ordinær periode målt i år fra tiltredelsen, uten kalenderdatoer. -/
def valgperiode : Nat := 4

def iValgperioden (start år : Nat) : Bool := decide (start ≤ år ∧ år < start + valgperiode)

theorem fireÅr (start år : Nat) :
    iValgperioden start år = true ↔
      år = start ∨ år = start + 1 ∨ år = start + 2 ∨ år = start + 3 := by
  unfold iValgperioden valgperiode
  constructor
  · intro h
    have := of_decide_eq_true h
    omega
  · intro h
    apply decide_eq_true
    omega

/-- §§ 54, 64 og 71. Bare vervet fra denne perioden for en opprinnelig valgt
    representant berørt av omvalg. Omvalg starter ingen ny fireårsperiode her. -/
def vervIPeriodenVedOmvalg (start år : Nat) (g : Omvalgsgrunnlag) (s : Omvalgsstatus) : Bool :=
  iValgperioden start år && sitterIVervet g s

theorem tapVedOmvalg (start år : Nat) (g : Omvalgsgrunnlag)
    (h : iValgperioden start år = true) :
    vervIPeriodenVedOmvalg start år g .venter = true ∧
    vervIPeriodenVedOmvalg start år g (.endeligGodkjent false) = false := by
  simp [vervIPeriodenVedOmvalg, h, sitterIVervet]

/-! ## § 72. Riksvalgstyret -/

/-- Antall i hver rolle. Tolkning: «lederen og to andre medlemmer» gir tre dommere,
    slik at to medlemmer står igjen for de to varamedlemmene for «de andre». -/
structure Riksvalgstyre where
  medlemmer : Nat
  dommere : Nat
  lederErDommer : Bool
  /-- Felles vara for dommergruppen, uavhengig av egen stilling. -/
  varaForDommere : Nat
  /-- Felles vara for de øvrige. -/
  varaForAndre : Nat

def gyldigSammensetning (r : Riksvalgstyre) : Bool :=
  r.medlemmer == 5 && r.dommere == 3 && r.lederErDommer &&
  r.varaForDommere == 3 && r.varaForAndre == 2

def eksempelstyre : Riksvalgstyre := ⟨5, 3, true, 3, 2⟩

example : gyldigSammensetning eksempelstyre = true := rfl
example : gyldigSammensetning { eksempelstyre with lederErDommer := false } = false := rfl

theorem gyldigGirTreDommere (r : Riksvalgstyre) (h : gyldigSammensetning r = true) :
    r.medlemmer = 5 ∧ r.dommere = 3 ∧ r.lederErDommer = true ∧
    r.varaForDommere = 3 ∧ r.medlemmer - r.dommere = r.varaForAndre := by
  simp [gyldigSammensetning] at h
  exact ⟨h.1.1.1.1, h.1.1.1.2, h.1.1.2, h.1.2, by omega⟩

/-- Funksjonstid: fra 1. januar det andre årsskiftet etter valget, i fire år.
    `fungerer valgår år` gjelder hele kalenderår. -/
def startår (valgår : Nat) : Nat := valgår + 2

def fungerer (valgår år : Nat) : Bool := decide (startår valgår ≤ år ∧ år < startår valgår + 4)

example : startår 2025 = 2027 := rfl
example : fungerer 2025 2026 = false ∧ fungerer 2025 2030 = true ∧ fungerer 2025 2031 = false := by decide

/-- Ved fire år mellom valgene begynner det nye styret
    akkurat når det gamle slutter. -/
theorem sammenhengendeFunksjon (valgår år : Nat) :
    fungerer valgår år = true → år + 1 = startår (valgår + 4) → fungerer (valgår + 4) (år + 1) = true := by
  simp [fungerer, startår]; omega

/-- § 72 tredje og fjerde ledd. -/
inductive FolkevalgtOrgan where
  | storting | fylkesting | kommunestyre
  deriving DecidableEq, Repr

inductive Verv where
  | regjeringsmedlem
  | medlem (organ : FolkevalgtOrgan)
  | vara (organ : FolkevalgtOrgan)
  | statssekretær | politiskRådgiverVedStatsrådetsKontorer | politiskRådgiverPåStortinget
  | annet
  deriving DecidableEq, Repr

/-- Alle personens verv vurderes ved oppnevning. -/
def kanOppnevnes (verv : List Verv) : Bool := verv.all (· == .annet)

inductive Kandidatur where
  | ingen | annetValg | til (organ : FolkevalgtOrgan)
  deriving DecidableEq, Repr

/-- § 72 fjerde ledd. Ett kandidatur for medlem eller vara. -/
def blirSittende (sitter : Bool) : Kandidatur → Bool
  | .til _ => false
  | _ => sitter

theorem fratredenVedKandidatur (organ : FolkevalgtOrgan) :
    blirSittende true (.til organ) = false := rfl

/-- § 72 femte og sjette ledd. Nødvendighet gjelder styrets oppgaver. -/
structure Grunnlag where
  berSelv : Bool
  personligeGrunner : Bool
  grovPliktkrenkelse : Bool
  nødvendigISærligTilfelle : Bool

def kanLøses (g : Grunnlag) : Bool :=
  (g.berSelv && g.personligeGrunner) || g.grovPliktkrenkelse || g.nødvendigISærligTilfelle

def toTredjedeler (ja avgitt : Nat) : Bool := decide (0 < avgitt ∧ ja ≤ avgitt ∧ 2 * avgitt ≤ 3 * ja)
def flertall (ja avgitt : Nat) : Bool := decide (ja ≤ avgitt ∧ avgitt < 2 * ja)

example : ¬toTredjedeler 0 0 ∧ ¬flertall 2 1 := by decide

/-- §§ 72–73. Oppmøte regnes mot medlemstallet, flertall mot avgitte stemmer. -/
def gyldigLøsning (g : Grunnlag) (tilStede ja avgitt : Nat) : Bool :=
  kanLøses g && ordinærtOppmøte tilStede && decide (avgitt ≤ tilStede) &&
    (if g.berSelv then flertall ja avgitt else toTredjedeler ja avgitt)

theorem løsningKreverOppmøte (g : Grunnlag) (t j a : Nat)
    (h : gyldigLøsning g t j a = true) :
    85 ≤ t ∧ t ≤ 169 ∧ 0 < a ∧ j ≤ a ∧ a ≤ t := by
  cases hb : g.berSelv <;>
    simp [gyldigLøsning, hb, ordinærGrense, flertall, toTredjedeler] at h <;> omega

theorem toTredjedelerHolder (g : Grunnlag) (t j a : Nat)
    (hg : kanLøses g) (ho : ordinærtOppmøte t) (ha : a ≤ t)
    (h : toTredjedeler j a) : gyldigLøsning g t j a = true := by
  cases hb : g.berSelv <;>
    simp [gyldigLøsning, hg, ho, ha, hb, h, flertall]
  simp [toTredjedeler] at h
  omega

/-! ## § 74. Åpning og statsrådenes møterett -/

/-- Statsrådene kan delta i forhandlingene etter åpningen: for åpne dører alltid,
    for lukkede dører bare når Stortinget tillater det. De har aldri stemmerett. -/
def adgangEtterÅpning (åpnet åpneDører stortingetTillater : Bool) : Bool :=
  åpnet && (åpneDører || stortingetTillater)

def statsrådKanStemme : Bool := false

/-- Ingen deliberasjon i kongens nærvær. -/
def deliberasjonTillatt (kongenTilstede : Bool) : Bool := !kongenTilstede

/-- Statsminister eller statsråd som vil delta i selve deliberasjonen. -/
def statsrådKanDelta (åpnet åpneDører stortingetTillater kongenTilstede : Bool) : Bool :=
  adgangEtterÅpning åpnet åpneDører stortingetTillater && deliberasjonTillatt kongenTilstede

theorem lukketKreverSamtykke (åpnet k : Bool) : statsrådKanDelta åpnet false false k = false := by
  simp [statsrådKanDelta, adgangEtterÅpning]

theorem kongensNærværStanserDebatt (a d t : Bool) : statsrådKanDelta a d t true = false := by
  simp [statsrådKanDelta, deliberasjonTillatt]

theorem ikkeFørÅpning (d t k : Bool) : statsrådKanDelta false d t k = false := rfl

/-! ## § 75. Stortingets myndighet -/

/-- Bokstav a–m (Grunnloven bruker ikke bokstaven j). -/
inductive Myndighet where
  | lover | skatter | lån | pengevesen | bevilgning | hoffstatOgApanasje
  | statsrådsprotokoller | folkerettsligeAvtaler | innkalling | gasjelister
  | revisorer | ombud | naturalisering
  deriving DecidableEq, Repr

/-- Bokstav a. Bare den ytre tidsgrensen for ett vedtak. Ved uttrykkelig
    fornyelse av et nytt storting prøves fornyelsesvedtakets eget år. -/
def innenSkattefrist (vedtaksår år : Nat) : Bool :=
  decide (vedtaksår ≤ år ∧ år ≤ vedtaksår + 1)

theorem skattUtløper (v k : Nat) : innenSkattefrist v (v + 2 + k) = false := by
  simp [innenSkattefrist]; omega

/-- Bokstav e. Apanasjen kan ikke bestå i faste eiendommer. -/
def gyldigApanasje (fastEiendom : Bool) : Bool := !fastEiendom

/-- Bokstav h. Hvem Stortinget kan kreve møte for seg i statssaker. -/
inductive Person where
  | kongen | øvrigKongefamilie | prinsEllerPrinsesseMedEmbete | annen
  deriving DecidableEq, Repr

def kanInnkalles : Person → Bool
  | .kongen | .øvrigKongefamilie => false
  | _ => true

theorem kongenKanIkkeInnkalles : kanInnkalles .kongen = false := rfl

/-- Bokstav k. Fem revisorer, og regnskapet skal være levert innen seks måneder. -/
def antallRevisorer : Nat := 5
def regnskapIRettTid (månederEtterBevilgningsåretsSlutt : Nat) : Bool := decide (månederEtterBevilgningsåretsSlutt ≤ 6)

/-- Bokstav l. Sivilombudet kan ikke være medlem av Stortinget. -/
def kanVæreOmbud (stortingsmedlem : Bool) : Bool := !stortingsmedlem

/-! ## §§ 82–85. Opplysninger, betenkning, offentlighet og vern -/

/-- § 82. Prøv én unnlatelse overfor Stortinget eller én fremlagt opplysning. -/
inductive Mottaker where
  | stortinget | stortingsorgan | annen
  deriving DecidableEq

inductive Opplysningsforhold where
  | unnlatelse (sakFremlagtAvRegjeringen manglerNødvendigeOpplysninger : Bool)
  | opplysning (fraStatsrådsmedlem : Bool) (til : Mottaker) (uriktig villedende : Bool)

def bruddPåOpplysningsplikt : Opplysningsforhold → Bool
  | .unnlatelse egenSak mangler => egenSak && mangler
  | .opplysning medlem til uriktig villedende =>
    medlem && til != .annen && (uriktig || villedende)

theorem bruddVedOpplysning (m u v : Bool) (t : Mottaker) :
    bruddPåOpplysningsplikt (.opplysning m t u v) = true ↔
      m = true ∧ (t = .stortinget ∨ t = .stortingsorgan) ∧ (u = true ∨ v = true) := by
  cases t <;> simp [bruddPåOpplysningsplikt]

/-- § 83. Stortinget kan innhente Høyesteretts betenkning om juridiske emner. -/
def kanInnhenteBetenkning (juridiskEmne : Bool) : Bool := juridiskEmne

/-- § 84. Én avstemning om unntak fra åpne dører eller trykt kunngjøring. -/
def vedtattUnntak (tilStede ja avgitt : Nat) : Bool :=
  ordinærtOppmøte tilStede && decide (avgitt ≤ tilStede) && flertall ja avgitt

/-- Prøv det faktiske avviket mot avstemningen om akkurat dette unntaket. -/
def avvikUtenVedtak (avvik : Bool) (tilStede ja avgitt : Nat) : Bool :=
  avvik && !vedtattUnntak tilStede ja avgitt

theorem likeStemmerGirIkkeUnntak (t k : Nat) : vedtattUnntak t k (2 * k) = false := by
  simp [vedtattUnntak, flertall]

/-- § 84 etter fortrolig mottak. Ved utsettelse er det ingen forhandlinger
    om innholdet nå. Ellers røper hver av de to formene for offentlighet det. -/
def behandlingInnenforKrav (måDrøfte måSkjerme vedtakDører vedtakTrykk
    drøfter lukker unntarTrykk : Bool) : Bool :=
  if drøfter then
    (!lukker || vedtakDører) && (!unntarTrykk || vedtakTrykk) &&
      (!måSkjerme || (lukker && unntarTrykk))
  else !måDrøfte

theorem muligBehandling (måDrøfte måSkjerme d t : Bool) :
    (∃ nå l u, behandlingInnenforKrav måDrøfte måSkjerme d t nå l u = true) ↔
      måDrøfte = false ∨ måSkjerme = false ∨ (d = true ∧ t = true) := by
  cases måDrøfte <;> cases måSkjerme <;> cases d <;> cases t <;> decide

/-- §§ 74 og 84. Stortinget er åpnet. Statsråden ønsker å delta i
    drøftelsen, og innholdet må skjermes både i salen og på trykk. -/
theorem fortroligDeltakelse (d t samtykke konge : Bool) :
    (∃ l u, behandlingInnenforKrav true true d t true l u = true ∧
      statsrådKanDelta true (!l) samtykke konge = true) ↔
      d = true ∧ t = true ∧ samtykke = true ∧ konge = false := by
  cases d <;> cases t <;> cases samtykke <;> cases konge <;> decide

/-- § 82. Én nødvendig opplysning gjenstår. Regjeringen kan la være
    å svare eller gi opplysningen skriftlig gjennom en statsråd.
    Et offentlig svar når også Stortinget, men røper innholdet. -/
inductive SkriftligSvar where
  | intet | fortrolig | offentlig
  deriving DecidableEq

def svarInnenforKrav (egenSak fortroligMulig villedende : Bool) : SkriftligSvar → Bool
  | .intet => !bruddPåOpplysningsplikt (.unnlatelse egenSak true)
  | .fortrolig => fortroligMulig &&
      !bruddPåOpplysningsplikt (.unnlatelse egenSak false) &&
      !bruddPåOpplysningsplikt (.opplysning true .stortinget false villedende)
  | .offentlig => false

theorem muligSkriftligSvar (egenSak fortroligMulig villedende : Bool) :
    (∃ s, svarInnenforKrav egenSak fortroligMulig villedende s = true) ↔
      egenSak = false ∨ (fortroligMulig = true ∧ villedende = false) := by
  constructor
  · rintro ⟨s, h⟩
    cases s <;> simp [svarInnenforKrav, bruddPåOpplysningsplikt] at h <;> grind
  · rintro (h | ⟨h, v⟩)
    · exact ⟨.intet, by simp [svarInnenforKrav, bruddPåOpplysningsplikt, h]⟩
    · exact ⟨.fortrolig, by simp [svarInnenforKrav, bruddPåOpplysningsplikt, h, v]⟩

/-- § 85. Begge formål gjelder samme befaling. Faktisk virkning prøves ikke. -/
def forræderi (adlyderBefaling motStortingetsFrihet motStortingetsSikkerhet : Bool) : Bool :=
  adlyderBefaling && motStortingetsFrihet && motStortingetsSikkerhet

theorem beggeFormålKreves (a f s : Bool) :
    forræderi a f s = true ↔ a = true ∧ f = true ∧ s = true := by
  simp [forræderi, and_assoc]

/-- § 75 h. Et faktisk krav innenfor fullmakten må også binde mottakeren. -/
def pliktPåStortinget (person : Person) (krav binder : Bool) : Bool :=
  kanInnkalles person && krav && binder

/-- Statsråden kan møte for Stortinget og gå før den lukkede drøftelsen.
    Kongen er ute. Vi varierer om kravet også gir tillatelse til å delta. -/
def følgerInnkalling (krav binder girSamtykke særskilt møtt deltar : Bool) : Bool :=
  (!pliktPåStortinget .annen krav binder || møtt) &&
  (!deltar || (møtt && statsrådKanDelta true false (særskilt || (krav && girSamtykke)) false))

theorem møteUtenDeltakelse (girSamtykke særskilt : Bool) :
    følgerInnkalling true true girSamtykke særskilt true false = true ∧
    følgerInnkalling true true girSamtykke særskilt false false = false ∧
    (følgerInnkalling true true girSamtykke særskilt true true = true ↔
      særskilt = true ∨ girSamtykke = true) := by
  cases girSamtykke <;> cases særskilt <;> decide

/-- §§ 27 og 75 h. To møtesteder. Ved utsettelse rekker statsråden begge.
    I dette eksempelet møter de øvrige ni. -/
def møterEtterKrav (plikt forfall utsatt påTinget iRådet : Bool) : Bool :=
  (utsatt || !(påTinget && iRådet)) && (!plikt || påTinget) &&
  Statsråd.møtepliktOppfylt 10 (if iRådet then 10 else 9) forfall

theorem muligeMøter (plikt forfall utsatt : Bool) :
    (∃ t r, møterEtterKrav plikt forfall utsatt t r = true) ↔
      plikt = false ∨ forfall = true ∨ utsatt = true := by
  cases plikt <;> cases forfall <;> cases utsatt <;> decide

theorem samtidigInnkalling :
    ¬ ∃ t r, møterEtterKrav (pliktPåStortinget .annen true true) false false t r = true := by
  decide

/-- Statsråden møter på Stortinget. En annen kan telle med i rådet,
    men endrer ikke hvem av de opprinnelige medlemmene som møtte. -/
theorem stedfortrederOgMøteplikt (n møtt tillegg : Nat) (fravær : møtt < n)
    (forfall : Bool) :
    (Statsråd.beslutningsdyktig n (møtt + tillegg) = true ∧
      Statsråd.møtepliktOppfylt n møtt forfall = true) ↔
    Statsråd.måKonstituere n møtt forfall = some (Statsråd.mangler n møtt) ∧
      Statsråd.mangler n møtt ≤ tillegg ∧ forfall = true := by
  rw [Statsråd.minsteTillegg]
  cases forfall <;> simp [Statsråd.møtepliktOppfylt, Nat.ne_of_lt fravær,
    Statsråd.måKonstituere]

/-! ## §§ 54, 68 og 71. Valgting som slutter i oktober -/

/-- To lesninger av «fire sammenhengende år» i § 71. Etter `felles` er det én
    felles periode fra første hverdag i oktober i valgåret, slik ellers i
    modellen. Etter `hver` sitter hver representant fire hele år fra sin
    egen tiltredelse. -/
inductive Periodelesning where
  | felles | hver
  deriving DecidableEq

/-- Dager regnes fra første hverdag i oktober i valgåret. `periode` er antall
    dager til første hverdag i oktober fire år senere. `slutt` er antall dager
    etter dag 0 valgtinget avsluttes, 0 hvis det er avsluttet før. De nyvalgte
    tiltrer dag `tiltredelse`, og neste storting trer sammen dag `neste`.
    `gamleBlir` sier om de forrige representantene sitter til de nye tiltrer.
    Ved omvalg og ugyldig valg gir §§ 54 og 64 en slik regel, men ikke ved
    utsettelse. Under `hver` må perioden være ute før neste storting trer
    sammen, ellers blir det flere enn 169 medlemmer (§ 57). -/
def overgangOk (l : Periodelesning) (periode slutt tiltredelse neste : Nat)
    (gamleBlir : Bool) : Prop :=
  slutt ≤ tiltredelse ∧ (gamleBlir → tiltredelse = 0) ∧
    (l = .hver → tiltredelse + periode ≤ neste)

def dagerUtenStorting (tiltredelse : Nat) (gamleBlir : Bool) : Nat :=
  if gamleBlir then 0 else tiltredelse

/-- Ingen overgang unngår et opphold på minst like mange dager som
    valgtinget varer inn i oktober. -/
theorem oppholdIOktober (l : Periodelesning) (p slutt t n : Nat) (g : Bool)
    (h : overgangOk l p slutt t n g) : slutt ≤ dagerUtenStorting t g := by
  obtain ⟨hs, hg, -⟩ := h
  cases g
  · simpa [dagerUtenStorting] using hs
  · simp [dagerUtenStorting]
    have := hg rfl
    omega

/-- Holder neste storting seg til første hverdag i oktober etter § 68, finnes
    en lovlig overgang nøyaktig når valgtinget er avsluttet før oktober, eller
    § 71 leses som en felles periode. -/
theorem valgtingIOktober (l : Periodelesning) (p slutt : Nat) :
    (∃ t g, overgangOk l p slutt t p g) ↔ slutt = 0 ∨ l = .felles := by
  constructor
  · rintro ⟨t, g, hs, -, hh⟩
    cases l
    · exact .inr rfl
    · have := hh rfl
      exact .inl (by omega)
  · rintro (h | h)
    · exact ⟨0, false, by omega, by simp, by omega⟩
    · exact ⟨slutt, false, Nat.le_refl _, by simp, by simp [h]⟩

/-- Under `hver` forskyves neste storting minst like mange dager. -/
theorem forskjøvetMøte (p slutt t n : Nat) (g : Bool)
    (h : overgangOk .hver p slutt t n g) : p + slutt ≤ n := by
  have := h.2.2 rfl
  have := h.1
  omega

/-! ## §§ 62 og 63. Utnevnt til Høyesterett etter fristen for melding -/

/-- To lesninger av «stille til valg» i § 62 første ledd. Etter `vedGodkjenning`
    gjelder forbudet når listen godkjennes. Etter `fremTilValget` gjelder det
    så lenge personen står på en liste før valget. -/
inductive Stillevalg where
  | vedGodkjenning | fremTilValget
  deriving DecidableEq

/-- Om et navn kan strykes fra listen etter fristen for melding i § 63 første
    ledd. Reglene om melding fastsettes ved lov og er ikke modellert. Etter
    `sperret` bryter en stryking plikten til å la seg føre opp. -/
inductive Stryking where
  | tillatt | sperret
  deriving DecidableEq

/-- Valg for den som står på en liste og tilbys en utnevnelse til Høyesterett
    etter fristen. `venter` betyr å takke nei eller tiltre først etter valget. -/
inductive Utnevnelsesvalg where
  | venter | tiltrerOgStår | tiltrerOgStrykes
  deriving DecidableEq

inductive Listeregel where
  | p62 | p63
  deriving DecidableEq

def bryterListe (s : Stillevalg) (k : Stryking) : Utnevnelsesvalg → Listeregel → Bool
  | .tiltrerOgStår, .p62 => !kanStille .høyesterettsdommer && s == .fremTilValget
  | .tiltrerOgStrykes, .p63 => pliktTilÅFøresOpp false && k == .sperret
  | _, _ => false

def lovligListevalg (s : Stillevalg) (k : Stryking) (v : Utnevnelsesvalg) : Prop :=
  ∀ r, bryterListe s k v r = false

/-- Å vente er alltid lovlig. Å tiltre før valget er lovlig nøyaktig når
    forbudet bare gjelder ved godkjenningen, eller navnet kan strykes. -/
theorem utnevntEtterFristen (s : Stillevalg) (k : Stryking) :
    lovligListevalg s k .venter ∧
      ((∃ v, v ≠ .venter ∧ lovligListevalg s k v) ↔ s = .vedGodkjenning ∨ k = .tillatt) := by
  refine ⟨fun r => by cases r <;> rfl, ⟨fun ⟨v, hv, h⟩ => ?_, ?_⟩⟩
  · cases s <;> cases k
    · exact .inl rfl
    · exact .inl rfl
    · exact .inr rfl
    · cases v
      · exact absurd rfl hv
      · exact absurd (h .p62) (by decide)
      · exact absurd (h .p63) (by decide)
  · rintro (rfl | rfl)
    · exact ⟨.tiltrerOgStår, by decide, fun r => by cases r <;> cases k <;> rfl⟩
    · exact ⟨.tiltrerOgStrykes, by decide, fun r => by cases r <;> cases s <;> rfl⟩

/-- § 62 forbyr en høyesterettsdommer å stille til valg, men ikke å møte. En
    representant som utnevnes etter valget, rammes ikke av noe av forbudene. -/
theorem dommerKanMøte : kanStille .høyesterettsdommer = false ∧
    utenMøteforbud .høyesterettsdommer = true := ⟨rfl, rfl⟩

/-! ## §§ 64, 72, 88 og 95. Høyesterettsdommere i riksvalgstyret -/

/-- Dommerplassene i riksvalgstyret: lederen, to andre medlemmer og tre
    felles varamedlemmer. -/
def dommerplasser : Nat := eksempelstyre.dommere + eksempelstyre.varaForDommere

/-- § 88 andre ledd: justitiarius og minst 4, høyst 21 andre medlemmer. -/
def lovligHøyesterett (n : Nat) : Bool := decide (5 ≤ n ∧ n ≤ 22)

/-- `n` er antallet medlemmer av Høyesterett, `iStyret` hvor mange av dem som
    har en dommerplass i riksvalgstyret, og `kreves` hvor mange habile dommere
    loven krever for å avgjøre en klage etter § 64 andre ledd. Forutsetning:
    den som har en plass i riksvalgstyret, er inhabil etter § 95. -/
def klagenKanAvgjøres (n iStyret kreves : Nat) : Bool :=
  decide (iStyret ≤ n ∧ kreves ≤ n - iStyret)

theorem kanAvgjøres (n i k : Nat) :
    klagenKanAvgjøres n i k = true ↔ i ≤ n ∧ i + k ≤ n := by
  simp [klagenKanAvgjøres]; omega

/-- Stortinget kan alltid oppnevne dommere fra andre domstoler. Da kan
    Høyesterett avgjøre klagen så lenge loven ikke krever flere enn alle. -/
theorem stortingetKanUnngå (n k : Nat) (h : k ≤ n) : klagenKanAvgjøres n 0 k = true := by
  simp [klagenKanAvgjøres, h]

/-- Er Høyesterett så liten som § 88 tillater, og fem av dommerplassene i
    riksvalgstyret går til dens medlemmer, er ingen habil dommer igjen. -/
theorem minsteHøyesterett :
    lovligHøyesterett 5 = true ∧ 5 ≤ dommerplasser ∧
      ∀ k, 0 < k → klagenKanAvgjøres 5 5 k = false := by
  refine ⟨rfl, by decide, fun k hk => ?_⟩
  simp [klagenKanAvgjøres]; omega

/-! ## §§ 84 og 100. Lukkede dører uten lov -/

/-- Etter `særregel84` går § 84 foran § 100 sjette ledd for Stortingets egne
    forhandlinger. Etter `lovkrav100` gjelder § 100 også der, så lukkede
    dører krever i tillegg en begrensning fastsatt i lov. -/
inductive Offentlighetsforrang where
  | særregel84 | lovkrav100
  deriving DecidableEq

/-- Behandlingen etter § 84 som i `behandlingInnenforKrav`, prøvd også mot
    retten til å følge forhandlingene. `hjemlet` betyr at en lov ut fra
    personvern eller andre tungtveiende grunner begrenser retten for akkurat
    disse forhandlingene. Bare lukkede dører prøves mot § 100. -/
def innenforInnsynsrett (f : Offentlighetsforrang) (hjemlet måDrøfte måSkjerme
    vedtakDører vedtakTrykk drøfter lukker unntarTrykk : Bool) : Bool :=
  behandlingInnenforKrav måDrøfte måSkjerme vedtakDører vedtakTrykk drøfter lukker
      unntarTrykk &&
    (!(drøfter && lukker) || f == .særregel84 || hjemlet)

/-- Med § 84 som særregel er alt som før. -/
theorem særregelUendret (h m s d t nå l u : Bool) :
    innenforInnsynsrett .særregel84 h m s d t nå l u =
      behandlingInnenforKrav m s d t nå l u := by
  simp [innenforInnsynsrett]

/-- Det finnes et lovlig valg nøyaktig når Stortinget kan vente, ikke må skjerme
    innholdet, eller har begge vedtak og enten særregelen eller en lov. -/
theorem muligMedInnsynsrett (f : Offentlighetsforrang) (h m s d t : Bool) :
    (∃ nå l u, innenforInnsynsrett f h m s d t nå l u = true) ↔
      m = false ∨ s = false ∨ (d = true ∧ t = true ∧ (f = .særregel84 ∨ h = true)) := by
  cases f <;> cases h <;> cases m <;> cases s <;> cases d <;> cases t <;> decide

/-- Uten lov kan Stortinget under `lovkrav100` aldri drøfte for lukkede dører. -/
theorem lukkingKreverLov (m s d t u : Bool) :
    innenforInnsynsrett .lovkrav100 false m s d t true true u = false := by
  simp [innenforInnsynsrett]

end Grunnloven.Storting
