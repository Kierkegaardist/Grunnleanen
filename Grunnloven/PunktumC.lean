import Grunnloven.Storting
import Grunnloven.Valgoppgjor
import Grunnloven.Lovgang

/-!
# Punktumdekning for kapittel C (§§ 49–85)

Egne definisjoner og teoremer for punktum i kapittel C som ikke allerede har
en presis modell i `Valg`, `Valgoppgjor`, `Storting`, `Lovgang` eller
`Grunnlovsendring`, og typede premisser for de åpne rettslige standardene.
Hvilket Lean-navn som dekker hvert punktum, står i `kilder/punktum_c.json`.

Premissene er `Prop`-felt. Modellen avgjør ikke om de er oppfylt; svaret må
begrunnes utenfor modellen og tas inn som antakelse.
-/

namespace Grunnloven.PunktumC

/-! ## Felles: organer og myndighet etter § 75 -/

/-- Organer som kan tenkes å utøve en myndighet i dette kapitlet. -/
inductive Statsorgan where
  | stortinget | kongen | regjeringen | domstolene | annet
  deriving DecidableEq, Repr

/-- § 49 første ledd første punktum. Folket utøver den lovgivende makten
    gjennom Stortinget, ikke gjennom noe annet organ. -/
def lovgivendeOrgan : Statsorgan := .stortinget

/-- § 75. Organet som har hver myndighet. Lovgivningen følger § 49. -/
def innehaver : Storting.Myndighet → Statsorgan
  | .lover => lovgivendeOrgan
  | _ => .stortinget

/-- Om et organ utøver myndigheten i en bokstav i § 75 innenfor sin kompetanse. -/
def gyldigUtøvelse (m : Storting.Myndighet) (o : Statsorgan) : Bool :=
  decide (o = innehaver m)

theorem bareStortinget (m : Storting.Myndighet) (o : Statsorgan) :
    gyldigUtøvelse m o = true ↔ o = .stortinget := by
  cases m <;> exact ⟨of_decide_eq_true, decide_eq_true⟩

/-- § 49 første ledd første punktum. Bare det lovgivende organet kan gi lov,
    og det er Stortinget. -/
theorem lovgivningenErStortingets (o : Statsorgan) :
    gyldigUtøvelse .lover o = true ↔ o = lovgivendeOrgan ∧ lovgivendeOrgan = .stortinget :=
  ⟨fun h => ⟨of_decide_eq_true h, rfl⟩, fun h => decide_eq_true h.1⟩

/-! ## § 49 andre ledd. Lokalt selvstyre -/

/-- § 49 andre ledd første punktum. Om en sak er et lokalt anliggende, og om den
    styres gjennom lokale folkevalgte organer, er vurderinger utenfor modellen. -/
structure LokaltSelvstyre where
  lokaltAnliggende : Prop
  styresAvLokaltFolkevalgtOrgan : Prop

/-- Retten er respektert når et lokalt anliggende styres lokalt. -/
def LokaltSelvstyre.respektert (s : LokaltSelvstyre) : Prop :=
  s.lokaltAnliggende → s.styresAvLokaltFolkevalgtOrgan

/-! ## § 50 andre ledd. Utenlandsbosatte -/

/-- § 50 andre ledd. For en norsk borger med riktig alder og bosted utenfor
    riket avgjør svaret på lovens vilkår alene. -/
theorem utenlandsbosattEtterLov (år valgår : Nat) (h : år + 18 ≤ valgår) (lov : Bool) :
    Valg.stemmerett true år valgår true lov = lov := by
  simp [Valg.stemmerett, h]

/-! ## § 54. Valgtinget, endring og omvalg -/

/-- § 54 første ledd. Fire år etter forrige ordinære valg og senest i september. -/
theorem ordinærtValgHvertFjerdeÅr (forrige år måned : Nat) :
    (Valg.ordinærtValg forrige år måned = true ↔
      år = forrige + 4 ∧ 1 ≤ måned ∧ måned ≤ 9) ∧
    Valg.ordinærtValg forrige (forrige + 4) 10 = false := by
  refine ⟨by simp [Valg.ordinærtValg], by simp [Valg.ordinærtValg]⟩

/-- § 54 andre ledd. Stortingets eget vedtak krever to tredjedeler av alle
    medlemmer, og forlengelse kan bare gjelde én dag. -/
theorem stortingetsEndringKreverToTredjedeler (ja : Nat) (t : Valg.Tiltak)
    (e g n a : Bool) (h : Valg.kanEndreValgting (.stortinget ja) t e g n a = true) :
    (113 ≤ ja ∧ ja ≤ 169) ∧ ∀ d, t = .forlengelse d → d = 1 := by
  have hk : Valg.toTredjedelerAvAlle ja = true := by
    cases t <;> simp_all [Valg.kanEndreValgting]
  refine ⟨(Valg.alleMedlemmerTeller ja).mp hk, ?_⟩
  intro d hd
  subst hd
  simp_all [Valg.kanEndreValgting]

/-- § 54 tredje ledd andre punktum. Uten avslutning innen én måned fra
    fastsatt valgdag er ingen endring tillatt, uansett organ og tiltak. -/
theorem månedsfristenGjelder (o : Valg.Vedtaksorgan) (t : Valg.Tiltak) (e g n : Bool) :
    Valg.kanEndreValgting o t e g n false = false := by
  simp [Valg.kanEndreValgting]

/-- § 54 andre og tredje ledd. Vurderingene bak forlengelse eller utsettelse
    av valgtinget tas inn som premisser. -/
structure Valghindring where
  ekstraordinærHendelse : Prop
  egnetTilÅHindreVesentligDel : Prop
  nødvendigForÅSikreStemmegivning : Prop

def Valghindring.oppfylt (v : Valghindring) : Prop :=
  v.ekstraordinærHendelse ∧ v.egnetTilÅHindreVesentligDel ∧ v.nødvendigForÅSikreStemmegivning

/-- § 54 femte ledd. Vurderingene bak et vedtak om omvalg. Her kreves faktisk
    hindring, ikke bare fare for den. -/
structure Omvalgsvurdering where
  ekstraordinærHendelse : Prop
  faktiskHindretVesentligDel : Prop
  nødvendigForÅSikreStemmegivning : Prop

def Omvalgsvurdering.oppfylt (v : Omvalgsvurdering) : Prop :=
  v.ekstraordinærHendelse ∧ v.faktiskHindretVesentligDel ∧ v.nødvendigForÅSikreStemmegivning

/-- § 54 femte ledd første punktum. Med vilkårene oppfylt avgjør antall ja
    blant alle 169 medlemmer. -/
theorem omvalgKreverToTredjedeler (ja : Nat) :
    Valg.kanVedtaOmvalg ja true true true = true ↔ 113 ≤ ja ∧ ja ≤ 169 := by
  simp only [Valg.kanVedtaOmvalg, Bool.true_and]
  exact Valg.alleMedlemmerTeller ja

/-- § 54 sjette ledd. Forbudet rammer bare et nyvalgt storting og bare et
    vedtak fra et tidligere storting. -/
theorem nyvalgtKanIkkeOmgjøreOmvalg (tidligere : Bool) :
    Storting.omgjøringsforbud true tidligere = tidligere ∧
    Storting.omgjøringsforbud false tidligere = false := by
  cases tidligere <;> decide

/-! ## §§ 56–58. Distrikter, mandater og kommuner -/

/-- § 56 første ledd. Et gyldig mandattall har nøyaktig 19 distrikter. -/
theorem nittenValgdistrikter (seter : List Nat) (h : Valg.distriktskrav seter) :
    seter.length = 19 := by
  have := h.1
  simpa [Valg.distrikter] using this

/-- § 57 andre ledd første punktum. Fordelingen mellom distriktene avhenger
    bare av poengtallene som innbyggere og areal gir, og av antall distrikter. -/
theorem fordelingBestemmesAvPoeng (a b : List Valgoppgjor.ValgdistriktGrunnlag)
    (hl : a.length = b.length)
    (hp : Valgoppgjor.distriktPoeng a = Valgoppgjor.distriktPoeng b) :
    Valgoppgjor.fordelDistrikter a = Valgoppgjor.fordelDistrikter b := by
  simp only [Valgoppgjor.fordelDistrikter, hl, hp]

/-- § 57 andre ledd andre punktum. I tideler gir en innbygger 10 og en
    kvadratkilometer 18 poeng, så fem kvadratkilometer veier som ni innbyggere. -/
theorem arealvekt (i a : Nat) :
    Valg.poengTideler i a = 10 * i + 18 * a ∧ Valg.poengTideler 0 5 = Valg.poengTideler 9 0 :=
  ⟨rfl, by decide⟩

/-- § 57 fjerde ledd. Årene med ny mandatfordeling, regnet fra en kjent fordeling. -/
def fordelingsår (kjent år : Nat) : Bool := decide (kjent ≤ år ∧ (år - kjent) % 4 = 0)

theorem fordelingHvertFjerdeÅr (kjent år : Nat) (h : fordelingsår kjent år = true) :
    fordelingsår kjent (år + 4) = true ∧
      ∀ d, 0 < d → d < 4 → fordelingsår kjent (år + d) = false := by
  simp only [fordelingsår, decide_eq_true_eq] at h
  refine ⟨?_, fun d h0 h4 => ?_⟩
  · simp only [fordelingsår, decide_eq_true_eq]
    omega
  · simp only [fordelingsår, decide_eq_false_iff_not, not_and]
    omega

/-- § 58. Et valg som ikke holdes særskilt for hver kommune, oppfyller ikke
    kravene, uansett de øvrige svarene. -/
theorem kommunevisValgKreves (v : Valg.Gjennomføring) (h : v.særskiltPerKommune = false) :
    Valg.gjennomført v = false := by
  simp [Valg.gjennomført, h]

/-! ## § 59. Delingstall og listeforbund -/

/-- § 59 andre ledd. Delingstallene ganget med fem: 7 (altså 1,4), deretter
    5 · 3, 5 · 5, … som i Sainte-Laguës metode. -/
theorem førsteDelingstall :
    Valg.deler 0 = 7 ∧ ∀ n, Valg.deler (n + 1) = 5 * (2 * n + 3) := by
  refine ⟨rfl, fun n => ?_⟩
  simp only [Valg.deler, Nat.add_one_ne_zero, ↓reduceIte]
  omega

/-- § 59 sjette ledd. En liste og listene den eventuelt er forbundet med. -/
structure Liste where
  stemmer : Nat
  forbundetMed : List Nat

/-- Bare lister uten forbund er tillatt. -/
def tillattListe (l : Liste) : Bool := l.forbundetMed.isEmpty

theorem listeforbundUtelukket (l : Liste) :
    tillattListe l = true ↔ l.forbundetMed = [] := by
  simp [tillattListe]

/-! ## §§ 62–63. Valgforbud, møteforbud og plikter -/

/-- § 62 første ledd første punktum. Departementsansatte kan ikke stille,
    men statssekretærer og politiske rådgivere er unntatt. -/
theorem departementsansatteUtenPolitiskLedelse :
    Storting.kanStille .departementsansatt = false ∧
    Storting.kanStille .statssekretær = true ∧
    Storting.kanStille .politiskRådgiver = true := ⟨rfl, rfl, rfl⟩

/-- § 62 første ledd andre punktum. -/
theorem dommereOgUtenrikstjenestenKanIkkeStille :
    Storting.kanStille .høyesterettsdommer = false ∧
    Storting.kanStille .utenrikstjenesten = false := ⟨rfl, rfl⟩

/-- § 62 andre ledd. Nøyaktig de tre gruppene rammes av møteforbudet. -/
theorem møteforbudetsKrets (s : Storting.Stilling) :
    Storting.utenMøteforbud s = false ↔
      s = .statsråd ∨ s = .statssekretær ∨ s = .politiskRådgiver := by
  cases s <;> decide

/-- § 63 første ledd første punktum. Bare skriftlig reservasjon for den
    aktuelle listen opphever plikten. -/
theorem reservasjonOppheverPlikt (r : Bool) :
    Storting.pliktTilÅFøresOpp r = true ↔ r = false := by
  cases r <;> decide

/-- § 63 andre ledd. Den som er valgt i minst ett distrikt, plikter å motta. -/
theorem valgtPlikterÅMotta (n : Nat) : Storting.pliktTilÅMotta ⟨n + 1⟩ = true := by
  simp [Storting.pliktTilÅMotta]

/-- § 63 tredje ledd første punktum. Meldingsplikten gjelder valg i to eller
    flere distrikter. -/
theorem meldingVedFlereDistrikter (n : Nat) :
    Storting.pliktTilMelding ⟨n⟩ = true ↔ 2 ≤ n := by
  simp [Storting.pliktTilMelding]

/-! ## § 64. Fullmakter -/

inductive Fullmaktsstatus where
  | ingen | tildelt | godkjent | underkjent
  deriving DecidableEq, Repr

/-- § 64 første ledd. Den valgte får fullmakt. Bare en avgjørelse fra organet
    som avgjør lovligheten, gjør fullmakten godkjent eller underkjent. -/
def fullmaktsstatus (valgt : Bool) (avgjørelse : Option (Storting.Organ × Bool)) :
    Fullmaktsstatus :=
  if valgt then
    match avgjørelse with
    | some (o, lovlig) =>
      if o = Storting.avgjørFullmaktenesLovlighet then
        (if lovlig then .godkjent else .underkjent)
      else .tildelt
    | none => .tildelt
  else .ingen

/-- § 64 første ledd første punktum. -/
theorem valgtFårFullmakt (valgt : Bool) (a : Option (Storting.Organ × Bool)) :
    fullmaktsstatus valgt a ≠ .ingen ↔ valgt = true := by
  cases valgt with
  | false => simp [fullmaktsstatus]
  | true =>
    simp only [fullmaktsstatus]
    rcases a with _ | ⟨o, l⟩
    · simp
    · cases o <;> cases l <;> simp [Storting.avgjørFullmaktenesLovlighet]

/-- § 64 første ledd andre punktum. Bare Stortinget avgjør lovligheten. -/
theorem stortingetAvgjørFullmakter (o : Storting.Organ) (lovlig : Bool) :
    fullmaktsstatus true (some (o, lovlig)) ≠ .tildelt ↔
      o = Storting.avgjørFullmaktenesLovlighet ∧ Storting.avgjørFullmaktenesLovlighet = .stortinget := by
  cases o <;> cases lovlig <;> simp [fullmaktsstatus, Storting.avgjørFullmaktenesLovlighet]

/-- § 64 andre ledd tredje punktum. Den uttrykkelige klageveien går bare til
    Høyesterett. -/
theorem høyesterettAvgjørKlagene (liste sak : Bool) (o : Storting.Organ)
    (h : Storting.klageinstans liste sak = some o) : o = .høyesterett := by
  cases liste <;> cases sak <;> simp_all [Storting.klageinstans]

/-- § 64 tredje ledd. Ugyldighet, uansett hvem som kjenner valget ugyldig, gir
    samme overgang som et omvalgsvedtak: de valgte sitter til omvalget er
    endelig godkjent. -/
theorem ugyldighetGirSammeOvergang (o : Storting.Organ) (s : Storting.Omvalgsstatus) :
    Storting.sitterIVervet (.ugyldighet o) s = Storting.sitterIVervet .omvalgsvedtak s ∧
    Storting.sitterIVervet (.ugyldighet o) .venter = true := by
  cases s <;> exact ⟨rfl, rfl⟩

/-! ## § 66 tredje punktum. Stortingets orden -/

/-- Hvem som er til stede i Stortingets forsamlinger. -/
inductive Tilstedeværende where
  | representant | statsråd | tilhører | annen
  deriving DecidableEq, Repr

/-- § 66 tredje punktum. Plikten følger av at ordenen er vedtatt av Stortinget
    og gjelder i forsamlingen, ikke av hvem personen er. -/
def pliktTilÅFølgeOrden (vedtattAvStortinget iForsamlingen : Bool)
    (_hvem : Tilstedeværende) : Bool :=
  vedtattAvStortinget && iForsamlingen

theorem ordenenGjelderEnhver (a b : Tilstedeværende) (v i : Bool) :
    pliktTilÅFølgeOrden v i a = pliktTilÅFølgeOrden v i b ∧
    (pliktTilÅFølgeOrden v i a = true ↔ v = true ∧ i = true) := by
  cases v <;> cases i <;> simp [pliktTilÅFølgeOrden]

/-! ## §§ 68–69. Møtested og sammenkalling -/

/-- § 68 første punktum. Om det foreligger overordentlige omstendigheter, og om
    den valgte byen ligger i riket, er premisser utenfor modellen. -/
structure Møtestedsvurdering where
  overordentligeOmstendigheter : Prop
  annenByIRiket : Prop

/-- § 69. Om Kongen finner sammenkalling nødvendig, er Kongens egen vurdering. -/
structure Sammenkallingsvurdering where
  kongenFinnerNødvendig : Prop

/-! ## § 72. Riksvalgstyret -/

/-- § 72 første ledd første punktum. -/
theorem riksvalgstyretHarFemMedlemmer (r : Storting.Riksvalgstyre)
    (h : Storting.gyldigSammensetning r = true) : r.medlemmer = 5 := by
  simp [Storting.gyldigSammensetning] at h
  exact h.1.1.1.1

/-- § 72 første ledd andre punktum. Lederen og to andre er dommere. -/
theorem lederenOgToAndreErDommere (r : Storting.Riksvalgstyre)
    (h : Storting.gyldigSammensetning r = true) :
    r.lederErDommer = true ∧ r.dommere - 1 = 2 := by
  simp [Storting.gyldigSammensetning] at h
  exact ⟨h.1.1.2, by omega⟩

/-- § 72 første ledd tredje punktum. Tre felles vara for dommerne og to for de
    øvrige. -/
theorem varamedlemmerIToGrupper (r : Storting.Riksvalgstyre)
    (h : Storting.gyldigSammensetning r = true) :
    r.varaForDommere = 3 ∧ r.varaForAndre = 2 := by
  simp [Storting.gyldigSammensetning] at h
  exact ⟨h.1.2, h.2⟩

/-- § 72 tredje ledd bokstav a. -/
theorem regjeringsmedlemKanIkkeOppnevnes (vs : List Storting.Verv) :
    Storting.kanOppnevnes (.regjeringsmedlem :: vs) = false := by
  simp [Storting.kanOppnevnes]

/-- § 72 tredje ledd bokstav b. Gjelder medlemmer og varamedlemmer av alle
    tre folkevalgte organer. -/
theorem folkevalgtKanIkkeOppnevnes (o : Storting.FolkevalgtOrgan) (vs : List Storting.Verv) :
    Storting.kanOppnevnes (.medlem o :: vs) = false ∧
    Storting.kanOppnevnes (.vara o :: vs) = false := by
  simp [Storting.kanOppnevnes]

/-- § 72 tredje ledd bokstav c. -/
theorem politiskLedelseKanIkkeOppnevnes (vs : List Storting.Verv) :
    Storting.kanOppnevnes (.statssekretær :: vs) = false ∧
    Storting.kanOppnevnes (.politiskRådgiverVedStatsrådetsKontorer :: vs) = false ∧
    Storting.kanOppnevnes (.politiskRådgiverPåStortinget :: vs) = false := by
  simp [Storting.kanOppnevnes]

/-- § 72 sjuende ledd. Med grunnlag og oppmøte avgjør stemmeregelen: vanlig
    flertall når vedkommende selv ber om det, ellers to tredjedeler. -/
theorem løsningsflertall (g : Storting.Grunnlag) (t j a : Nat)
    (hg : Storting.kanLøses g = true) (ho : ordinærtOppmøte t = true) (ha : a ≤ t) :
    Storting.gyldigLøsning g t j a =
      (if g.berSelv then Storting.flertall j a else Storting.toTredjedeler j a) := by
  simp [Storting.gyldigLøsning, hg, ho, ha]

/-! ## §§ 73–74. Presidentskap og åpning -/

/-- § 73 første punktum. -/
structure Presidentskap where
  presidenter : Nat
  visepresidenter : Nat
  sekretærer : Nat

def riktigUtnevnt (p : Presidentskap) : Bool :=
  p.presidenter == 1 && p.visepresidenter == 5 && p.sekretærer == 2

theorem åttePlasser (p : Presidentskap) (h : riktigUtnevnt p = true) :
    p.presidenter = 1 ∧ p.visepresidenter = 5 ∧ p.sekretærer = 2 ∧
    p.presidenter + p.visepresidenter + p.sekretærer = 8 := by
  simp [riktigUtnevnt] at h
  omega

/-- § 74 første ledd første punktum. Hvem som åpner forhandlingene. -/
inductive Åpner where
  | kongen | beskikketAvKongen | annen
  deriving DecidableEq, Repr

/-- Åpningen skjer etter konstitueringen, av Kongen eller den Kongen beskikker,
    med en tale om rikets tilstand. -/
def gyldigÅpning (konstituert : Bool) (å : Åpner) (tale : Bool) : Bool :=
  konstituert && decide (å ≠ .annen) && tale

theorem åpningensVilkår (k t : Bool) (å : Åpner) :
    gyldigÅpning k å t = true ↔
      k = true ∧ (å = .kongen ∨ å = .beskikketAvKongen) ∧ t = true := by
  cases k <;> cases t <;> cases å <;> decide

/-! ## § 75. Bokstav a–m -/

/-- § 75 bokstav a. Lover og skatter hører til Stortinget, og et skattevedtak
    gjelder høyst ut neste kalenderår. -/
theorem lovOgSkatt (o : Statsorgan) (v k : Nat) :
    (gyldigUtøvelse .lover o = true ↔ o = .stortinget) ∧
    (gyldigUtøvelse .skatter o = true ↔ o = .stortinget) ∧
    Storting.innenSkattefrist v (v + 1) = true ∧
    Storting.innenSkattefrist v (v + 2 + k) = false :=
  ⟨bareStortinget _ _, bareStortinget _ _,
    by simp [Storting.innenSkattefrist], Storting.skattUtløper v k⟩

/-- § 75 bokstav b. Lån på rikets kreditt. -/
def kanÅpneLån (o : Statsorgan) (påRiketsKreditt : Bool) : Bool :=
  !påRiketsKreditt || gyldigUtøvelse .lån o

theorem lånPåRiketsKreditt (o : Statsorgan) :
    kanÅpneLån o true = true ↔ o = .stortinget := by
  simp [kanÅpneLån, bareStortinget]

/-- § 75 bokstav c. Oppsyn med rikets pengevesen. -/
def kanFøreOppsynMedPengevesenet (o : Statsorgan) : Bool := gyldigUtøvelse .pengevesen o

theorem pengevesenetsTilsyn (o : Statsorgan) :
    kanFøreOppsynMedPengevesenet o = true ↔ o = .stortinget :=
  bareStortinget _ _

/-- § 75 bokstav d. En statsutgift er dekket når Stortinget har bevilget minst
    beløpet. Hva som er nødvendig, er Stortingets egen vurdering. -/
def utgiftDekket (o : Statsorgan) (bevilget utgift : Nat) : Bool :=
  gyldigUtøvelse .bevilgning o && decide (utgift ≤ bevilget)

theorem utgifterKreverBevilgning (o : Statsorgan) (b u : Nat) :
    utgiftDekket o b u = true ↔ o = .stortinget ∧ u ≤ b := by
  simp [utgiftDekket, bareStortinget]

/-- § 75 bokstav e. Stortinget fastsetter hoffstat og apanasje, og apanasjen
    kan ikke bestå i faste eiendommer. -/
theorem apanasjeUtenFastEiendom (o : Statsorgan) (f : Bool) :
    (gyldigUtøvelse .hoffstatOgApanasje o = true ↔ o = .stortinget) ∧
    (Storting.gyldigApanasje f = true ↔ f = false) := by
  refine ⟨bareStortinget _ _, ?_⟩
  cases f <;> decide

/-- § 75 bokstav f. Dokumenter Stortinget kan kreve forelagt. -/
inductive Dokument where
  | statsrådsprotokoll | offentligInnberetning | offentligPapir | privat
  deriving DecidableEq, Repr

def kanKrevesForelagt : Dokument → Bool
  | .privat => false
  | _ => true

theorem protokollerOgOffentligePapirer (d : Dokument) :
    kanKrevesForelagt d = true ↔ d ≠ .privat := by
  cases d <;> decide

/-- § 75 bokstav g. Folkerettslige avtaler Kongen har inngått på statens vegne
    med fremmede makter, skal meddeles Stortinget. -/
def avtaleMåMeddeles (inngåttAvKongenPåStatensVegne medFremmedMakt : Bool) : Bool :=
  inngåttAvKongenPåStatensVegne && medFremmedMakt

theorem avtalerMeddeles (a b : Bool) :
    avtaleMåMeddeles a b = true ↔ a = true ∧ b = true := by
  simp [avtaleMåMeddeles]

/-- § 75 bokstav h. Kongen og kongefamilien er unntatt, men ikke prinser og
    prinsesser med embete. -/
theorem innkallingsunntak (p : Storting.Person) :
    Storting.kanInnkalles p = false ↔ p = .kongen ∨ p = .øvrigKongefamilie := by
  cases p <;> decide

/-- § 75 bokstav i. Bare midlertidige gasje- og pensjonslister kan revideres. -/
def kanRevidereListe (o : Statsorgan) (midlertidig : Bool) : Bool :=
  midlertidig && gyldigUtøvelse .gasjelister o

theorem bareMidlertidigeLister (o : Statsorgan) (m : Bool) :
    kanRevidereListe o m = true ↔ m = true ∧ o = .stortinget := by
  simp [kanRevidereListe, bareStortinget]

/-- § 75 bokstav k. Fem revisorer, og regnskapet innen seks måneder. -/
theorem revisjonAvRegnskapene (m : Nat) :
    Storting.antallRevisorer = 5 ∧ (Storting.regnskapIRettTid m = true ↔ m ≤ 6) := by
  simp [Storting.antallRevisorer, Storting.regnskapIRettTid]

/-- § 75 bokstav l. Ombudet kan ikke være medlem av Stortinget. -/
theorem ombudetStårUtenforStortinget (s : Bool) :
    Storting.kanVæreOmbud s = true ↔ s = false := by
  cases s <;> decide

/-- § 75 bokstav m. Naturalisering gjelder fremmede. -/
def kanNaturaliseres (o : Statsorgan) (fremmed : Bool) : Bool :=
  fremmed && gyldigUtøvelse .naturalisering o

theorem naturaliseringAvFremmede (o : Statsorgan) (f : Bool) :
    kanNaturaliseres o f = true ↔ f = true ∧ o = .stortinget := by
  simp [kanNaturaliseres, bareStortinget]

/-! ## §§ 76–80. Lovgangen -/

/-- § 76 første ledd. Hvem som fremmer lovforslaget. -/
inductive Forslagsstiller where
  | stortingsmedlem | regjeringenVedStatsråd | annen
  deriving DecidableEq, Repr

def harForslagsrett : Forslagsstiller → Bool
  | .annen => false
  | _ => true

/-- Et forslag fra andre enn medlemmene eller regjeringen ved en statsråd
    stanser før behandling. -/
theorem forslagFraAndreStanser (b : Lovgang.Behandling)
    (h : b.forslagsrett = harForslagsrett .annen) : Lovgang.forelegg b = .stanset := by
  simp [Lovgang.forelegg, h, harForslagsrett]

/-- § 76 andre ledd andre punktum. Med merknader og uten tredje antakelse
    henlegges forslaget. -/
theorem merknaderUtenAntakelseHenlegges (b : Lovgang.Behandling)
    (hr : b.forslagsrett = true) (hv : b.førsteVedtak = true) (hd : 3 ≤ b.dager)
    (hm : b.merknader = true) (ht : 3 ≤ b.dagerTilTredje) (hn : b.tredje = false) :
    Lovgang.forelegg b = .henlagt := by
  simp [Lovgang.forelegg, hr, hv, hm, hn, Nat.not_lt.mpr hd, Nat.not_lt.mpr ht]

/-- § 76 tredje ledd. Under tre dager mellom behandlingene er for tidlig. -/
theorem underTreDagerForTidlig (b : Lovgang.Behandling)
    (hr : b.forslagsrett = true) (hv : b.førsteVedtak = true) (hd : b.dager < 3) :
    Lovgang.forelegg b = .forTidlig := by
  simp [Lovgang.forelegg, hr, hv, hd]

/-- § 78 første ledd. Underskrift gjør beslutningen til lov. -/
theorem underskriftGirLov (h : Lovgang.Historikk) :
    Lovgang.steg h .venter .underskrift = .sanksjonert ∧
    Lovgang.erLov (Lovgang.steg h .venter .underskrift) :=
  ⟨rfl, Or.inl rfl⟩

/-- § 78 andre ledd første punktum. Retur gir ikke lov. -/
theorem returGirIkkeLov (h : Lovgang.Historikk) :
    Lovgang.steg h .venter .retur = .returnert ∧
    ¬ Lovgang.erLov (Lovgang.steg h .venter .retur) := by
  simp [Lovgang.steg, Lovgang.erLov]

/-- § 80 første ledd. Om Stortinget finner det nødvendig å fortsette, og om
    forretningene er tilendebrakt, er Stortingets egne vurderinger. -/
structure Sesjonsvurdering where
  finnerNødvendigÅFortsette : Prop
  forretningeneTilendebrakt : Prop

/-- § 80 andre ledd. Dager regnes i sesjonen, og `sisteFrist` er siste hverdag
    i september. Gjenopptakelse må følge forretningsordenen. -/
def kanForhandle (etterForretningsorden : Bool) (dag sisteFrist : Nat) : Bool :=
  etterForretningsorden && decide (dag ≤ sisteFrist)

theorem senestSisteHverdagISeptember (e : Bool) (d s : Nat) :
    kanForhandle e d s = true ↔ e = true ∧ d ≤ s := by
  simp [kanForhandle]

/-- § 80 tredje ledd andre punktum. Uten uttrykkelig antakelse regnes en forelagt
    beslutning som forkastet av Kongen ved avslutningen. -/
theorem taushetErForkastelse (b : Lovgang.Behandling) (sendt : Lovgang.forelegg b = .venter) :
    Lovgang.regnesSomForkastetAvKongen b .avventer true ∧
    Lovgang.regnesSomForkastetAvKongen b .nei true ∧
    ¬ Lovgang.regnesSomForkastetAvKongen b .ja true := by
  simp [Lovgang.regnesSomForkastetAvKongen, sendt]

/-! ## §§ 82–83. Opplysninger og betenkning -/

/-- § 82 første punktum. Hvilke opplysninger som er nødvendige for behandlingen
    av en sak regjeringen fremlegger, er en vurdering utenfor modellen. -/
structure Opplysningsbehov where
  sakFremlagtAvRegjeringen : Prop
  nødvendigForBehandlingen : Prop
  meddelt : Prop

def Opplysningsbehov.oppfylt (o : Opplysningsbehov) : Prop :=
  o.sakFremlagtAvRegjeringen → o.nødvendigForBehandlingen → o.meddelt

/-- § 83. Stortinget kan be Høyesterett om betenkning om et juridisk emne. -/
def kanBeOmBetenkning (anmoder : Statsorgan) (juridiskEmne : Bool) : Bool :=
  decide (anmoder = .stortinget) && Storting.kanInnhenteBetenkning juridiskEmne

theorem betenkningFraHøyesterett (o : Statsorgan) (j : Bool) :
    kanBeOmBetenkning o j = true ↔ o = .stortinget ∧ j = true := by
  simp [kanBeOmBetenkning, Storting.kanInnhenteBetenkning]

end Grunnloven.PunktumC
