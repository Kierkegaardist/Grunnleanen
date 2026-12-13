import Grunnloven.Grunnlovsendring

namespace Grunnloven.Riket

/-- §§ 1–2. Kjennetegn ved statsformen og uttrykkelige sikringsformål.
    Vurdering av om en faktisk ordning oppfyller dem, ligger utenfor modellen. -/
structure Statsform where
  fritt : Prop
  selvstendig : Prop
  udelelig : Prop
  uavhendelig : Prop
  arveligMonarki : Prop
  innskrenketKongemakt : Prop

def statsformkrav (s : Statsform) : Prop :=
  s.fritt ∧ s.selvstendig ∧ s.udelelig ∧ s.uavhendelig ∧ s.arveligMonarki ∧ s.innskrenketKongemakt

theorem manglendeKjennetegn (s : Statsform)
    (mangler : ¬s.fritt ∨ ¬s.selvstendig ∨ ¬s.udelelig ∨ ¬s.uavhendelig ∨
      ¬s.arveligMonarki ∨ ¬s.innskrenketKongemakt) : ¬statsformkrav s := by
  rintro ⟨a, b, c, d, e, f⟩
  rcases mangler with h | h | h | h | h | h
  · exact h a
  · exact h b
  · exact h c
  · exact h d
  · exact h e
  · exact h f

example : statsformkrav ⟨True, True, True, True, True, True⟩ := by simp [statsformkrav]

/-- § 2 andre punktum. Verdigrunnlaget i første punktum vurderes ikke. -/
inductive Formål where
  | demokrati | rettsstat | menneskerettigheter
  deriving DecidableEq

def formålOppfylt (sikret : Formål → Prop) : Prop := ∀ f, sikret f

/-- Når de to andre formålene er sikret, avgjør den siste vurderingen alene. -/
theorem sisteFormålAvgjør (sikret : Formål → Prop) (siste : Formål)
    (øvrige : ∀ f, f ≠ siste → sikret f) : formålOppfylt sikret ↔ sikret siste := by
  refine ⟨fun alle => alle siste, fun h f => ?_⟩
  by_cases lik : f = siste
  · exact lik.symm ▸ h
  · exact øvrige f lik

example : formålOppfylt (fun _ => True) := fun _ => trivial

example (utelatt : Formål) : ¬formålOppfylt (fun f => f ≠ utelatt) :=
  fun alle => alle utelatt rfl

/-- § 3 andre punktum. Erverv etter henholdsvis §§ 6, 7 og 48 er forutsatt. -/
inductive Grunnlag where
  | arv | valgEtterForslag | nyKongestamme

def likStilling {Regel : Type} (konge : Regel → Prop) (dronning : Grunnlag → Regel → Prop) :=
  ∀ g r, dronning g r ↔ konge r

theorem uavhengigAvErverv {R : Type} (k : R → Prop) (d : Grunnlag → R → Prop)
    (h : likStilling k d) (a b : Grunnlag) (r : R) : d a r ↔ d b r :=
  (h a r).trans (h b r).symm

/-- Samme utelatelse ved alle tre grunnlag gir ikke lik stilling med kongen. -/
theorem sammeUtelatelse :
    ∃ d : Grunnlag → Unit → Prop, (∀ a b r, d a r ↔ d b r) ∧
      ¬likStilling (fun _ => True) d :=
  ⟨fun _ _ => False, fun _ _ _ => Iff.rfl, fun h => (h .arv ()).mpr trivial⟩

/-- § 4. Tidspunktene da personen er monark, oppgis utenfra. -/
def bekjennelsesplikt (erMonark evangeliskLuthersk : Nat → Prop) : Prop :=
  ∀ tid, erMonark tid → evangeliskLuthersk tid

theorem ettAvvikNok (erMonark bekjenner : Nat → Prop) (tid : Nat)
    (regjerer : erMonark tid) (avvik : ¬bekjenner tid) :
    ¬bekjennelsesplikt erMonark bekjenner :=
  fun h => avvik (h tid regjerer)

-- Verken før eller etter regjeringstiden kreves bekjennelse i denne prøven.
example : bekjennelsesplikt (fun t => 1 ≤ t ∧ t < 3) (fun t => t = 1 ∨ t = 2) := by
  intro t h
  omega

/-- § 5. Vernet gjelder adgangen til å laste eller anklage monarken personlig. -/
def personligVern (kanLastes kanAnklages : Prop) := ¬kanLastes ∧ ¬kanAnklages

def ansvarsdeling (kanLastes kanAnklages rådetsAnsvar : Prop) :=
  personligVern kanLastes kanAnklages ∧ rådetsAnsvar

theorem vernAleneIkkeNok :
    personligVern False False ∧ ¬ansvarsdeling False False False :=
  ⟨⟨id, id⟩, fun h => h.2⟩

example : ¬ansvarsdeling True False True := fun h => h.1.1 trivial
example : ¬ansvarsdeling False True True := fun h => h.1.2 trivial
example : ansvarsdeling False False True := ⟨⟨id, id⟩, trivial⟩

/-- § 11. Sammenhengende opphold. En påbegynt syvende måned regnes som syv.
    Samtykke til utenlandsopphold og til annen krone er forskjellige vedtak. -/
def utenlandsgrense (påbegynteMåneder : Nat) (samtykke : Bool) :=
  decide (påbegynteMåneder ≤ 6) || samtykke

def annenKrone (ja avgitte : Nat) :=
  decide (0 < avgitte ∧ ja ≤ avgitte ∧ 2 * avgitte ≤ 3 * ja)

/-- § 11. Én reise og et eventuelt mottak av en annen krone eller regjering. -/
structure KongensForhold where
  borIRiket : Bool
  påbegynteMåneder : Nat
  samtykkeTilOpphold : Bool
  mottarKroneEllerRegjering : Bool
  jaTilMottak : Nat
  avgitte : Nat

def kongekrav (s : KongensForhold) : Bool :=
  s.borIRiket && utenlandsgrense s.påbegynteMåneder s.samtykkeTilOpphold &&
    (!s.mottarKroneEllerRegjering || annenKrone s.jaTilMottak s.avgitte)

/-- To lesninger av tapsvilkåret i første ledd. Ingen virkning for etterkommere. -/
inductive Tapsgrunn where
  | bareOpphold | ogsåBosted

def personligTap (grunn : Tapsgrunn) (s : KongensForhold) : Bool :=
  !utenlandsgrense s.påbegynteMåneder s.samtykkeTilOpphold ||
    match grunn with
    | .bareOpphold => false
    | .ogsåBosted => !s.borIRiket

theorem samtykkerErUavhengige (s : KongensForhold)
    (bor : s.borIRiket) (langt : 6 < s.påbegynteMåneder)
    (mottar : s.mottarKroneEllerRegjering) :
    kongekrav s ↔ s.samtykkeTilOpphold ∧ annenKrone s.jaTilMottak s.avgitte := by
  simp [kongekrav, utenlandsgrense, bor, Nat.not_le.mpr langt, mottar]

theorem uliktTap (s : KongensForhold) :
    personligTap .bareOpphold s ≠ personligTap .ogsåBosted s ↔
      utenlandsgrense s.påbegynteMåneder s.samtykkeTilOpphold ∧ s.borIRiket = false := by
  unfold personligTap
  cases utenlandsgrense s.påbegynteMåneder s.samtykkeTilOpphold <;> cases s.borIRiket <;> decide

#guard utenlandsgrense 6 false
#guard !utenlandsgrense 7 false
#guard !annenKrone 0 0
#guard !annenKrone 91 90
#guard !kongekrav ⟨true, 7, false, true, 60, 90⟩
#guard !kongekrav ⟨true, 7, true, true, 59, 90⟩
#guard kongekrav ⟨true, 7, true, true, 60, 90⟩
#guard !kongekrav ⟨false, 6, false, false, 0, 0⟩
#guard !personligTap .ogsåBosted ⟨true, 7, true, true, 59, 90⟩
#guard personligTap .bareOpphold ⟨true, 7, false, false, 0, 0⟩

/-- § 32. Utferdigelse av regjeringens beslutninger i kongens fravær. -/
def utferdiget (iKongensNavn underskrevetAvStatsrådet : Bool) :=
  iKongensNavn && underskrevetAvStatsrådet

theorem beggeFormkrav (navn underskrift : Bool) :
    utferdiget navn underskrift ↔ navn ∧ underskrift := by
  simp [utferdiget]

/-- § 34. Tittelmyndigheten for arveberettigede ligger hos kongen. -/
def tittelkrav (arveberettiget fastsattAvKongen : Prop) := arveberettiget → fastsattAvKongen

/-- § 35. Retten gjelder tronarvingen, uavhengig av faktisk oppmøte. -/
def rettTilSete (alder : Nat) := decide (18 ≤ alder)

/-- Er deltakelsen i rollen som tronarving i samsvar med § 35? -/
def rådssete (alder : Nat) (stemme ansvar : Bool) := rettTilSete alder && !stemme && !ansvar

theorem seteUtenStemmeEllerAnsvar (alder : Nat) (stemme ansvar : Bool) :
    rådssete alder stemme ansvar ↔ 18 ≤ alder ∧ stemme = false ∧ ansvar = false := by
  simp [rådssete, rettTilSete, and_assoc]

theorem ikkeStemmeSomArving (alder : Nat) (ansvar : Bool) : rådssete alder true ansvar = false := by
  simp [rådssete]

/-- § 114 annet ledd. Klassifiseringen av stillingen gjøres utenfor modellen. -/
inductive Stilling where
  | ordinærtEmbete | lærerVedUniversitetet | lærerVedLærdSkole | lege | konsulPåFremmedSted
  deriving DecidableEq

/-- Bare prøven etter § 114. Foreldrenes statsborgerskap vurderes ved fødselen. -/
def embetskrav (stilling : Stilling)
    (norsk språk fødtHerAvNorske fødtUteAvBareNorske naturalisertAvStortinget : Bool)
    (tellendeHeleÅr : Nat) :=
  stilling != .ordinærtEmbete || (norsk && språk &&
    (fødtHerAvNorske || fødtUteAvBareNorske || decide (10 ≤ tellendeHeleÅr) ||
      naturalisertAvStortinget))

theorem unntakFraAlleKrav (s : Stilling) (h : s ≠ .ordinærtEmbete)
    (n språk a b d : Bool) (år : Nat) : embetskrav s n språk a b d år = true := by
  simp [embetskrav, h]

theorem oppholdSomEnesteTilknytning (n språk : Bool) (år : Nat) :
    embetskrav .ordinærtEmbete n språk false false false år = true ↔
      n = true ∧ språk = true ∧ 10 ≤ år := by
  simp [embetskrav, and_assoc]

example : embetskrav .ordinærtEmbete true true false false false 9 = false ∧
    embetskrav .ordinærtEmbete true true false false false 10 = true := by decide

/-- § 115. Forutsetter at alle tilstedeværende stemmer. -/
def tallkrav115 (møtt ja : Nat) : Prop :=
  ja ≤ møtt ∧ møtt ≤ medlemstall ∧ vedtaksført møtt ∧ 3 * møtt ≤ 4 * ja

inductive Vurdering where
  | utenfor | manglerVilkår | oppfylt
  deriving DecidableEq

instance (m j : Nat) : Decidable (tallkrav115 m j) := by unfold tallkrav115; infer_instance

/-- For en internasjonal sammenslutning. Utenfor betyr at delprøven ikke brukes. -/
def overføring (rentFolkerettslig statligBeføyelse formål tilsluttet avgrenset
    kanEndreGrunnloven : Bool)
    (møtt ja : Nat) : Vurdering :=
  if rentFolkerettslig || !statligBeføyelse then .utenfor
  else if formål ∧ tilsluttet ∧ avgrenset ∧ ¬kanEndreGrunnloven ∧ tallkrav115 møtt ja
    then .oppfylt else .manglerVilkår

theorem utenfor115 (r s f t a e : Bool) (m j : Nat) :
    overføring r s f t a e m j = .utenfor ↔ r = true ∨ s = false := by
  unfold overføring
  split <;> simp_all
  split <;> simp

theorem ingenEndringsmyndighet (r s f t a : Bool) (m j : Nat) :
    overføring r s f t a true m j ≠ .oppfylt := by
  simp [overføring]
  split <;> simp

theorem endringInnenforPrøven (f t a : Bool) (m j : Nat) :
    overføring false true f t a true m j = .manglerVilkår := by
  simp [overføring]

theorem minsteAntallJa115 :
    (∀ m j, tallkrav115 m j → 85 ≤ j) ∧ tallkrav115 113 85 := by
  simp only [tallkrav115, oppmøtegrense, medlemstall]
  constructor
  · intro m j h
    omega
  · decide

/-- Samme oppmøte og samme antall ja. Bare tallkravene sammenlignes. -/
theorem strengereEnnGrunnlovsendring (m j : Nat) (h : tallkrav115 m j) : tallkrav m j := by
  obtain ⟨le, nok, opp, ja⟩ := h
  exact ⟨le, nok, opp, (stemmegrense m j).mpr (by have := (oppmøtegrense m).mp opp; omega)⟩

/-- Med én som ikke stemmer, ville 84 av 112 avgitte vært tre fjerdedeler. -/
theorem stemmegrunnlagAvgjør :
    tallkrav 113 84 ∧ ¬ tallkrav115 113 84 ∧ 3 * (113 - 1) = 4 * 84 := by
  unfold tallkrav
  decide

/-- Med bare ordinært oppmøte ville 64 av 85 passert tre fjerdedeler. -/
theorem særskiltOppmøteAvgjør :
    ordinærtOppmøte 85 ∧ 3 * 85 ≤ 4 * 64 ∧ ¬ tallkrav115 85 64 ∧ ¬ tallkrav 85 64 := by
  unfold tallkrav
  decide

/-- § 116. Én eiendom som tilhører en mild stiftelse. -/
def stiftelsesbruk {Stiftelse : Type} (eier : Stiftelse) (disponert : Prop)
    (tilGagnFor : Stiftelse → Prop) : Prop :=
  disponert → tilGagnFor eier

theorem annenStiftelseIkkeNok {Stiftelse : Type} {eier annen : Stiftelse}
    (ulike : eier ≠ annen) :
    ¬ stiftelsesbruk eier True (fun s => s = annen) :=
  fun krav => ulike (krav trivial)

/-- § 117 første punktum. Begge rettene må bestå. -/
def vern (odelOpphevet åseteOpphevet : Bool) := !odelOpphevet && !åseteOpphevet

theorem énOpphevelseNok (odel åsete : Bool) :
    vern odel åsete = false ↔ odel = true ∨ åsete = true := by
  cases odel <;> cases åsete <;> decide

inductive Eiendomsform where
  | grevskap | baroni | stamhus | fideikommiss | annen
  deriving DecidableEq

inductive Handling where
  | opprettelseFørForbudet | opprettelseEtterForbudet | videreføring
  deriving DecidableEq

/-- § 118. Tidspunktet gjelder opprettelsen, ikke når saken vurderes. -/
def forbudtNyopprettelse (form : Eiendomsform) (handling : Handling) :=
  handling == .opprettelseEtterForbudet && form != .annen

theorem bareSenereOpprettelse (form : Eiendomsform) (handling : Handling) :
    forbudtNyopprettelse form handling = true ↔
      handling = .opprettelseEtterForbudet ∧
      (form = .grevskap ∨ form = .baroni ∨ form = .stamhus ∨ form = .fideikommiss) := by
  cases form <;> cases handling <;> decide

/-- § 119 første ledd. Hold øvrige vilkår faste når fødsel og formue varieres.
    Prøven gjelder bare om borgeren har plikt. -/
def likPlikt {Vilkår Fødsel : Type} (plikt : Vilkår → Fødsel → Nat → Prop) :=
  ∀ v a b x y, plikt v a x ↔ plikt v b y

theorem likhetUtenPlikt :
    let plikt := fun (_ _ : Bool) (_ : Nat) => False
    likPlikt plikt ∧ ¬ ∃ v a x, plikt v a x :=
  ⟨fun _ _ _ _ _ => Iff.rfl, fun ⟨_, _, _, h⟩ => h⟩

theorem pliktForSammeVilkår {Vilkår Fødsel : Type} {plikt : Vilkår → Fødsel → Nat → Prop}
    (lik : likPlikt plikt) (v : Vilkår) (én : ∃ a x, plikt v a x) :
    ∀ b y, plikt v b y := by
  obtain ⟨a, x, h⟩ := én
  exact fun b y => (lik v a b x y).mp h

example : likPlikt (fun (v : Bool) (_ : Bool) (_ : Nat) => v = true) :=
  fun _ _ _ _ _ => Iff.rfl

/-- § 120. Prøv lovsformen for hvert kjennetegn. -/
def flaggkrav (formVedLov fargerVedLov : Prop) := formVedLov ∧ fargerVedLov

theorem bareFargerIkkeNok : ¬ flaggkrav False True := fun h => h.1

inductive Bank where
  | norgesBank | annen
  deriving DecidableEq
/-- § 120 a. Fast angivelse av institusjonen, uten regler om oppgavene. -/
def sentralbank : Bank := .norgesBank

/-! ## §§ 4, 6, 11, 16 og 36. En arving uten den evangelisk-lutherske tro -/

/-- To lesninger av forholdet mellom §§ 4 og 16. Etter `særregel` begrenser
    § 4 monarkens religionsfrihet. Etter `likVern` gjelder § 16 fullt også
    for monarken, så en bekjennelse mot egen overbevisning bryter § 16. -/
inductive Religionslesning where
  | særregel | likVern
  deriving DecidableEq

/-- Veier for arvingen når kronen går over etter § 6. `taperFør` er et
    ekteskap uten Kongens tillatelse før tiltredelsen, som gir tap etter § 36.
    `bliUte` er et opphold utenfor riket i over seks måneder etter tiltredelsen.
    § 11 lar monarken velge det mot å tape kronen, men monarken er i mellomtiden
    bundet av § 4. Grunnloven har ingen regel om å frasi seg kronen. -/
inductive Arvingvei where
  | bekjenner | utenBekjennelse | taperFør | bliUte
  deriving DecidableEq

inductive Religionsregel where
  | p4 | p16 | p36
  deriving DecidableEq

/-- `overbevist` sier om arvingen selv har den evangelisk-lutherske tro. -/
def bryterVei (l : Religionslesning) (overbevist : Bool) : Arvingvei → Religionsregel → Bool
  | .bekjenner, .p16 => l == .likVern && !overbevist
  | .utenBekjennelse, .p4 => true
  | .taperFør, .p36 => true
  | .bliUte, .p4 => true
  | _, _ => false

def lovligVei (l : Religionslesning) (o : Bool) (v : Arvingvei) : Prop :=
  ∀ r, bryterVei l o v r = false

/-- Uten troen og under lik vern bryter hver vei en regel. -/
theorem ingenVeiUtenTro (v : Arvingvei) : ∃ r, bryterVei .likVern false v r = true := by
  cases v
  · exact ⟨.p16, rfl⟩
  · exact ⟨.p4, rfl⟩
  · exact ⟨.p36, rfl⟩
  · exact ⟨.p4, rfl⟩

/-- Det finnes en lovlig vei nøyaktig når arvingen har troen eller § 4 er en
    særregel. Da er bekjennelsen alltid lovlig, og den er eneste lovlige vei. -/
theorem arvingensVei (l : Religionslesning) (o : Bool) :
    ((∃ v, lovligVei l o v) ↔ o = true ∨ l = .særregel) ∧
      ∀ v, lovligVei l o v → v = .bekjenner := by
  refine ⟨⟨fun ⟨v, h⟩ => ?_, fun h => ⟨.bekjenner, fun r => ?_⟩⟩, fun v h => ?_⟩
  · cases l <;> cases o
    · exact .inr rfl
    · exact .inr rfl
    · obtain ⟨r, hr⟩ := ingenVeiUtenTro v
      simp [h r] at hr
    · exact .inl rfl
  · cases r <;> cases l <;> cases o <;> simp_all [bryterVei]
  · cases v
    · rfl
    · exact absurd (h .p4) (by simp [bryterVei])
    · exact absurd (h .p36) (by simp [bryterVei])
    · exact absurd (h .p4) (by simp [bryterVei])

/-! ## §§ 12, 30 og 35. Tronarvingen i statsrådet -/

/-- Tronarvingens forhold til kongen. -/
inductive Arvingforhold where
  | barn | søsken | barnebarn | annen
  deriving DecidableEq

/-- Etter `rådet` gjelder § 12 tredje ledd bare rådets medlemmer og dem kongen
    tilkaller. Etter `alleSeter` har også kongen og tronarvingen sete i § 12s
    forstand, slik tronarvingen har det i § 35 og «enhver som har sete» i § 30. -/
inductive Setebegrep where
  | rådet | alleSeter
  deriving DecidableEq

/-- Etter `særregel` går retten i § 35 foran forbudet i § 12 tredje ledd. -/
inductive Seteforrang where
  | særregel | ingen
  deriving DecidableEq

/-- «Foreldre og barn eller to søsken». Ektefeller er ikke aktuelt her. -/
def nærSlekt : Arvingforhold → Bool
  | .barn | .søsken => true
  | _ => false

/-- Kan tronarvingen over 18 år ta sete sammen med kongen uten å bryte § 12
    tredje ledd? Å la være er alltid lovlig, fordi § 35 gir en rett, ikke en plikt. -/
def kanTaSete (b : Setebegrep) (f : Seteforrang) (a : Arvingforhold) : Bool :=
  b == .rådet || f == .særregel || !nærSlekt a

theorem arvingensSete (b : Setebegrep) (f : Seteforrang) (a : Arvingforhold) :
    kanTaSete b f a = false ↔ b = .alleSeter ∧ f = .ingen ∧ (a = .barn ∨ a = .søsken) := by
  cases b <;> cases f <;> cases a <;> simp [kanTaSete, nærSlekt]

/-- Under den vide lesningen uten særregel blir retten i § 35 tom for et barn
    av kongen, men ikke for et barnebarn. Under den snevre lesningen kan
    retten alltid brukes. -/
theorem tomRett :
    kanTaSete .alleSeter .ingen .barn = false ∧ kanTaSete .alleSeter .ingen .barnebarn = true ∧
      ∀ f a, kanTaSete .rådet f a = true := by
  refine ⟨rfl, rfl, fun f a => ?_⟩
  simp [kanTaSete]

end Grunnloven.Riket
