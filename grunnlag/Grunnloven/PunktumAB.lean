import Grunnloven.Riket
import Grunnloven.Arv
import Grunnloven.Statsraad
import Grunnloven.Fullmakter

/-!
# Punktumdekning for kapittel A og B (§§ 1–48)

Utfyllende definisjoner, teoremer og typede premisser for ledd og punktum
i kapittel A og B som ikke allerede hadde egne delbevis i de øvrige modulene.
Ingen egne aksiomer og ingen lovtekst.
-/

namespace Grunnloven.PunktumAB

open Grunnloven.Riket Grunnloven.Arv Grunnloven.Statsråd Grunnloven.Fullmakter

/-! ## Typede premisser for åpne rettslige standarder (kapittel A og B) -/

/-- § 2 første punktum. Verdigrunnlaget er en åpen standard som ikke avgjøres i Lean. -/
structure GrunnlovensVerdigrunnlag (Ordning : Type) where
  iSamsvarMedVerdigrunnlaget : Ordning → Prop

/-- § 12 andre ledd første punktum. Skjønnsmessig vurdering av hensiktsmessig oppgavefordeling i statsrådet. -/
structure TjenligForretningsfordeling (Fordeling : Type) where
  tjenlig : Fordeling → Prop

/-- § 19. Vurdering av hvilken forvaltning som tjener samfunnet best. -/
structure SamfunnsnytteVurdering (Tiltak : Type) where
  nytte : Tiltak → Int

/-- § 22 første ledd tredje punktum. Stortingets vurdering av om pensjon bør tilstås etter avskjed. -/
structure PensjonsvurderingAvskjed (Sak : Type) where
  børTilståsPensjon : Sak → Prop

/-- § 25 første ledd andre punktum. Vurdering av om en krigsføring skjer til forsvar av riket. -/
structure ForsvarskrigVurdering (Operasjon : Type) where
  tilForsvarAvLandet : Operasjon → Prop

/-- § 25 fjerde ledd. Vurdering av om utsending svekker rikets forsvar vesentlig. -/
structure VesentligSvekkelseAvForsvaret (Utsending : Type) where
  vesentligSvekkelse : Utsending → Prop

/-- § 26 andre ledd. Vurdering av om en folkerettslig avtale gjelder en sak av særlig stor viktighet. -/
structure SærligStorViktighet (Avtale : Type) where
  særligViktig : Avtale → Prop

/-- § 28 første punktum. Vurdering av om en sak utenfor embetsutnevnelser er en sak av viktighet. -/
structure SakAvViktighet (Sak : Type) where
  viktig : Sak → Prop

/-- § 30 andre ledd andre punktum. Kongens frie skjønn ved endelig beslutning i statsrådet. -/
structure KongensEgetOmdømme (Beslutning : Type) where
  valgtEtterOmdømme : Beslutning → Prop

/-! ## § 1. Rikets kjennetegn og regjeringsform -/

/-- § 1 første punktum. De fire kjennetegnene ved riket i første punktum. -/
def riketsKjennetegn (s : Statsform) : Prop :=
  s.fritt ∧ s.selvstendig ∧ s.udelelig ∧ s.uavhendelig

theorem manglendeRikskjennetegn (s : Statsform)
    (mangler : ¬s.fritt ∨ ¬s.selvstendig ∨ ¬s.udelelig ∨ ¬s.uavhendelig) :
    ¬riketsKjennetegn s := by
  rintro ⟨a, b, c, d⟩
  rcases mangler with h | h | h | h
  · exact h a
  · exact h b
  · exact h c
  · exact h d

/-- § 1 andre punktum. Innskrenket og arvelig monarki som regjeringsform. -/
def regjeringsformkrav (s : Statsform) : Prop :=
  s.innskrenketKongemakt ∧ s.arveligMonarki

theorem manglendeRegjeringsform (s : Statsform)
    (mangler : ¬s.innskrenketKongemakt ∨ ¬s.arveligMonarki) :
    ¬regjeringsformkrav s := by
  rintro ⟨a, b⟩
  rcases mangler with h | h
  · exact h a
  · exact h b

/-! ## § 3 første punktum. Utøvende makt hos konge eller dronning -/

inductive Monarkrolle where
  | konge
  | dronning (erverv : Option Grunnlag)

/-- § 3 første punktum. Dronningens utøvende makt forutsetter erverv etter §§ 6, 7 eller 48. -/
def utøvendeMaktInnehaver : Monarkrolle → Bool
  | .konge => true
  | .dronning g => g.isSome

theorem dronningKreverGrunnlag (g : Option Grunnlag) :
    utøvendeMaktInnehaver (.dronning g) = true ↔ g.isSome = true := by
  rfl

/-! ## § 6. Slektskrets, fødselsmelding og 1971-overgangsregel -/

/-- § 6 tredje ledd. Kravet om nedstamning fra siste monark eller dennes søsken. -/
def innenforSlektskrets (slekt : Slektskap) : Bool :=
  decide (slekt ≠ .utenfor)

theorem utenforSlektskretsIngenArv (år : Nat) (m ml ek f t : Bool) :
    innenforSlektskrets .utenfor = false ∧
      arverett år m ml ek f t .utenfor = false := by
  simp [innenforSlektskrets, arverett]

/-- § 6 fjerde ledd. Melding til første storting og protokollføring ved fødsel av arveberettiget. -/
def fødselsmeldingOppfylt (meldtFørsteStorting førtIProtokoll : Bool) : Bool :=
  meldtFørsteStorting && førtIProtokoll

theorem protokollføringKreves (m p : Bool) :
    fødselsmeldingOppfylt m p = true ↔ m = true ∧ p = true := by
  simp [fødselsmeldingOppfylt]

/-- § 6 femte ledd første punktum. Personer født før 1971 må oppfylle 1905-vilkårene. -/
theorem før1971KreverMannslinje (år : Nat) (h : år < 1971) (mann mannslinje : Bool) :
    historisk år mann mannslinje = true ↔ mann = true ∧ mannslinje = true := by
  simp [historisk, Nat.not_le.mpr h]

/-! ## § 9 første ledd. Ed for samlet Storting -/

/-- § 9 første ledd. Når Stortinget er samlet ved myndig tiltredelse, avlegges eden der. -/
def kongeedVedSamletStorting (alder : Nat) (tiltrer : Bool) : Bool :=
  decide (kongeed alder tiltrer true = .forStortinget)

theorem edForSamletStorting (alder : Nat) (tiltrer : Bool) :
    kongeedVedSamletStorting alder tiltrer = true ↔ 18 ≤ alder ∧ tiltrer = true := by
  by_cases h : 18 ≤ alder <;> cases tiltrer <;> simp [kongeedVedSamletStorting, kongeed, myndig, h]

/-! ## § 12 første og tredje ledd. Borgerskap, stemmerett og familieforbud -/

/-- § 12 første ledd første punktum. Rådets medlemmer må være stemmeberettigede norske borgere. -/
def valgbareRådsmedlemmer (råd : OrdinærtRåd) : Bool :=
  råd.alleNorske && råd.alleStemmeberettigede

theorem kreverNorskOgStemmerett (råd : OrdinærtRåd) (o : Bool)
    (andre : List Tilkalt) (par : Familiepar)
    (h : valgbareRådsmedlemmer råd = false) :
    sammensetning råd o andre par = false := by
  cases hn : råd.alleNorske <;> cases hs : råd.alleStemmeberettigede <;>
    simp_all [valgbareRådsmedlemmer, sammensetning]

/-- § 12 tredje ledd. Ingen nære familiemedlemmer samtidig i statsrådet. -/
def utenNærFamilieIRådet (par : Familiepar) : Bool :=
  !(par.ektefeller || par.forelderOgBarn || par.søsken)

theorem familieparUtelukket (råd : OrdinærtRåd) (o : Bool)
    (andre : List Tilkalt) (par : Familiepar)
    (h : utenNærFamilieIRådet par = false) :
    sammensetning råd o andre par = false := by
  cases h1 : par.ektefeller <;> cases h2 : par.forelderOgBarn <;> cases h3 : par.søsken <;>
    simp_all [utenNærFamilieIRådet, sammensetning]

/-! ## § 13 første ledd. Innenlandsreise, representasjon og instruks -/

/-- § 13 første ledd første punktum. Adgang til å overdra styret ved reise innen riket. -/
def kanOverdraStyrePåReise (reiseInnenRiket : Bool) : Bool := reiseInnenRiket

theorem overdragelseKreverInnenlandsreise (r : Bool) :
    kanOverdraStyrePåReise r = true ↔ r = true := by
  rfl

/-- § 13 første ledd andre punktum. Regjeringen føres i kongens navn og på hans vegne. -/
def regjeringIKongensNavn (iNavn påVegne : Bool) : Bool := iNavn && påVegne

theorem beggeRepresentasjonskrav (a b : Bool) :
    regjeringIKongensNavn a b = true ↔ a = true ∧ b = true := by
  simp [regjeringIKongensNavn]

/-- § 13 første ledd tredje punktum. Etterlevelse av Grunnloven og grunnlovsmessige instrukser. -/
def instruksEtterlevelse (følgerGrunnloven instruksLovlig følgerInstruks : Bool) : Bool :=
  følgerGrunnloven && (!instruksLovlig || følgerInstruks)

theorem grunnlovsstridigInstruksBinderIkke (f : Bool) :
    instruksEtterlevelse true false f = true := by
  simp [instruksEtterlevelse]

/-! ## § 14 første punktum. Utnevnelse av statssekretærer -/

/-- § 14 første punktum. Utnevnelse til bistand utenfor statsrådet. -/
def utnevnelseAvStatssekretær (utnevntAvKongen bistårUtenforStatsrådet : Bool) : Bool :=
  utnevntAvKongen && bistårUtenforStatsrådet

theorem statssekretærBistårUtenforRådet (k u : Bool) :
    utnevnelseAvStatssekretær k u = true ↔ k = true ∧ u = true := by
  simp [utnevnelseAvStatssekretær]

/-! ## § 16 første og andre punktum. Religionsfrihet og folkekirken -/

/-- § 16 første punktum. Alle innbyggere har vern om fri religionsutøvelse. -/
def friReligionsutøvelse (innbygger hindretUtenGrunnlag : Bool) : Bool :=
  !innbygger || !hindretUtenGrunnlag

theorem religionsinngrepKreverGrunnlag (h : Bool) :
    friReligionsutøvelse true h = true ↔ h = false := by
  simp [friReligionsutøvelse]

/-- § 16 andre punktum. Folkekirken består som evangelisk-luthersk og understøttes av staten. -/
def folkekirkeStøtte (evangeliskLuthersk understøttetAvStaten : Bool) : Bool :=
  evangeliskLuthersk && understøttetAvStaten

theorem folkekirkeKreverStøtte (e s : Bool) :
    folkekirkeStøtte e s = true ↔ e = true ∧ s = true := by
  simp [folkekirkeStøtte]

/-! ## § 20 første ledd. Benådning etter dom og domfeltes valgrett -/

/-- § 20 første ledd første punktum. Benådning forutsetter avsagt dom og behandling i statsrådet. -/
def benådningEtterDom (d : Dom) (iStatsråd : Bool) : Prop :=
  benådning d iStatsråd false (fun _ => True) (.annen 0)

theorem benådningKreverDomOgRåd (d : Dom) (r : Bool) :
    benådningEtterDom d r ↔ d ≠ .ikkeAvsagt ∧ r = true := by
  simp [benådningEtterDom, benådning]

/-- § 20 første ledd andre punktum. Domfelte må selv velge å motta nåde. -/
def domfeltesValgrett (d : Dom) (iStatsråd valgtNåde : Bool) : Prop :=
  mottattNåde d iStatsråd false (fun _ => True) (.annen 0) valgtNåde

theorem utenSamtykkeIngenNåde (d : Dom) (r : Bool) :
    ¬domfeltesValgrett d r false := by
  simp [domfeltesValgrett, mottattNåde]

/-! ## § 22. Særgruppe, mellomtidsgasje, suspensjon, stillingsvern og åremål -/

/-- § 22 første ledd andre punktum. Utvidet særgruppe kan avskjediges uten dom etter høring. -/
def avskjedSærgruppe (hørt : Embetssak → Bool) (sak : Nat) : Bool :=
  avskjedUtenDom true hørt sak 0 none

theorem særgruppeKreverHøring (h : Embetssak → Bool) (s : Nat) :
    avskjedSærgruppe h s = true ↔ h (.avskjed s) = true := by
  simp [avskjedSærgruppe, avskjedUtenDom]

/-- § 22 første ledd fjerde punktum. Minst to tredjedeler av tidligere gasje i mellomtiden. -/
def mellomtidGasje (utbetalt tidligereGasje : Nat) : Prop :=
  2 * tidligereGasje ≤ 3 * utbetalt

theorem mellomtidGasjeGrense (tidligere : Nat) :
    mellomtidGasje (2 * tidligere) (3 * tidligere) ∧
      (0 < tidligere → ¬mellomtidGasje (2 * tidligere - 1) (3 * tidligere)) := by
  unfold mellomtidGasje
  constructor
  · omega
  · intro h
    omega

/-- § 22 andre ledd første punktum. Suspensjon av ordinære embetsmenn krever straks tiltale. -/
def suspensjonKrav22 (avKongen straksTiltalt : Bool) : Bool :=
  (suspensjonFulgtOpp false avKongen straksTiltalt).getD false

theorem suspensjonKreverStraksTiltale (k t : Bool) :
    suspensjonKrav22 k t = true ↔ k = true ∧ t = true := by
  simp [suspensjonKrav22, suspensjonFulgtOpp]

/-- § 22 andre ledd andre punktum. Ordinære embetsmenn vernes mot forflytning mot sin vilje. -/
def stillingsvern22 (avskjedMedDom motSinVilje : Bool) : Bool :=
  avskjedMedDom && !forflytningForbudtEtter22 false motSinVilje

theorem forflytningMotViljeForbudt (d v : Bool) :
    stillingsvern22 d v = true ↔ d = true ∧ v = false := by
  simp [stillingsvern22, forflytningForbudtEtter22]

/-- § 22 tredje ledd andre punktum. Dommere kan ikke utnevnes på åremål selv med lovhjemmel. -/
theorem dommerIkkeÅremål (lovhjemmel : Bool) : åremål true lovhjemmel = false := by
  simp [åremål]

/-! ## § 23 andre ledd. Arvelige privilegier -/

/-- § 23 andre ledd. Forbudet rammer nye personlige og blandede arvelige privilegier. -/
def arveprivilegiumForbud (arvelig personligEllerBlandet : Bool) : Bool :=
  !arveprivilegiumForbudt arvelig personligEllerBlandet

theorem nyttArveprivilegiumForbudt : arveprivilegiumForbud true true = false := rfl

/-! ## § 25. Høyeste befaling, alliert kommando, fremmede styrker og lovkrav -/

/-- § 25 første ledd første punktum. Høyeste befaling over rikets forsvarsmakt ligger hos kongen. -/
def øverstkommanderende (erKonge : Bool) : Bool := erKonge

theorem befalingTilkommerKongen (k : Bool) : øverstkommanderende k = true ↔ k = true := by
  rfl

/-- § 25 andre ledd. Overlatelse av forsvarsmakten er forbudt, med avgrenset alliert unntak. -/
def kommandotildelingTillatt (overlaterHele alliert begrenset fellesOperasjon : Bool) : Bool :=
  !overlaterHele && kommandounntak alliert begrenset fellesOperasjon

theorem utenAlliertOperasjonIngenKommando (o a b : Bool) :
    kommandotildelingTillatt o a b false = false := by
  simp [kommandotildelingTillatt, kommandounntak]

/-- § 25 femte ledd. Fremmede styrker som ikke er allierte krever Stortingets samtykke. -/
def fremmedAdgangKreverSamtykke (fremmed alliert : Bool) : Bool :=
  kreverSamtykke25 false false false fremmed alliert

theorem ikkeAlliertKreverSamtykke : fremmedAdgangKreverSamtykke true false = true := rfl

/-- § 25 sjette ledd. Militær makt mot innbyggere uten lovhjemmel er forbudt. -/
theorem militærMaktKreverLov : manglerLovgrunnlag25 true false = true := rfl

/-! ## § 26 første ledd. Traktat- og diplomatikompetanse -/

/-- § 26 første ledd. Kompetansen til å inngå/oppheve avtaler og sende/motta diplomater. -/
def traktatKompetanse (avKongen : Bool) : Bool := avKongen

theorem avtaleOgDiplomatiTilkommerKongen (k : Bool) :
    traktatKompetanse k = true ↔ k = true := by
  rfl

/-! ## § 30 første og tredje ledd. Protokollføring og passivitetsansvar -/

/-- § 30 første ledd første punktum. Alle statsrådssaker skal føres i enten vanlig eller egen protokoll. -/
def protokollføringsplikt (d k h førtIValgtProtokoll : Bool) : Bool :=
  let _ := protokoll d k h
  førtIValgtProtokoll

theorem alleSakerProtokollføres (d k h f : Bool) :
    protokollføringsplikt d k h f = true ↔ f = true := by
  rfl

/-- § 30 tredje ledd andre punktum. Uten protest anses medlemmet enig og ansvarlig. -/
def ansvarVedUteblittProtest (kraftigeMotforestillinger meningProtokollført : Bool) : Bool :=
  !protestert kraftigeMotforestillinger meningProtokollført

theorem utenProtestAnsesEnig (m p : Bool) :
    ansvarVedUteblittProtest m p = true ↔ m = false ∨ p = false := by
  cases m <;> cases p <;> decide

/-! ## § 36 første ledd første og tredje punktum. Ekteskap og to tredjedels flertall -/

/-- § 36 første ledd første punktum. Ekteskap uten kongens tillatelse medfører tap av arverett. -/
def ekteskapUtenTillatelse (tillatelse : Bool) : Bool :=
  taper (!tillatelse) false true 0 0

theorem ekteskapUtenLovGirTap (t : Bool) :
    ekteskapUtenTillatelse t = true ↔ t = false := by
  cases t <;> decide

/-- § 36 første ledd tredje punktum. Samtykke til annen krone krever minst to tredjedeler. -/
def samtykkeFlertall36 (ja stemmer : Nat) : Bool :=
  !taper false true true ja stemmer

theorem toTredjedelerKreves36 (ja stemmer : Nat) :
    samtykkeFlertall36 ja stemmer = true ↔
      0 < stemmer ∧ ja ≤ stemmer ∧ 2 * stemmer ≤ 3 * ja := by
  simp [samtykkeFlertall36, taper]

/-! ## § 48 første punktum. Stortingets valg ved utdødd kongestamme -/

/-- § 48 første punktum. Kongevalg i Stortinget utløses når stammen er utdødd og ingen er utkåret. -/
def kongevalgUtløst (utdødd utpekt : Bool) : Bool :=
  stortingetMåVelge utdødd utpekt false

theorem nyvalgKreverUtdøddStamme (u p : Bool) :
    kongevalgUtløst u p = true ↔ u = true ∧ p = false := by
  cases u <;> cases p <;> decide

end Grunnloven.PunktumAB
