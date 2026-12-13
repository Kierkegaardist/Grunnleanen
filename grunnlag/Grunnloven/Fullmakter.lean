import Grunnloven.Statsraad
import Grunnloven.Riket
import Grunnloven.Rettigheter

namespace Grunnloven.Fullmakter

/-- § 13 andre ledd. Ved fravær (none) bruker vi stemmen til det første
    tilstedeværende medlemmet. Tallene skal allerede omfatte den ordinære
    stemmen. Et uforenlig tallpar gir ingen vurdering. -/
def vedtatt (ja nei : Nat) (statsminister : Option Bool) (første : Bool) : Option Bool :=
  let stemme := statsminister.getD første
  if (if stemme then ja else nei) = 0 then none
  else if ja = nei then some stemme
  else some (decide (nei < ja))

theorem bareVedLikhet (ja nei : Nat) (ulik : ja ≠ nei) (s : Option Bool) (f : Bool)
    (medregnet : (if s.getD f then ja else nei) ≠ 0) :
    vedtatt ja nei s f = some (decide (nei < ja)) := by
  simp [vedtatt, medregnet, ulik]

theorem dobbeltstemme (n : Nat) (s : Option Bool) (f : Bool) :
    vedtatt (n + 1) (n + 1) s f = some (s.getD f) := by
  simp [vedtatt]

theorem ingenStemmer (s : Option Bool) (f : Bool) : vedtatt 0 0 s f = none := by
  simp [vedtatt]

/-- § 14. For en utnevnt statssekretær oppgis medlemmet og hvilke
    handlinger dette medlemmet har gitt vedkommende fullmakt til. -/
structure Tilknytning (Medlem Handling : Type) where
  medlem : Medlem
  tillater : Handling → Prop

def innenFullmakt {Medlem Handling : Type} (t : Tilknytning Medlem Handling)
    (påVegneAv : Medlem) (handling : Handling) (utenforStatsrådet : Prop) : Prop :=
  utenforStatsrådet ∧ påVegneAv = t.medlem ∧ t.tillater handling

theorem bareEgetMedlem {Medlem Handling : Type} (t : Tilknytning Medlem Handling)
    (a b : Medlem) (h k : Handling) (u v : Prop)
    (første : innenFullmakt t a h u) (andre : innenFullmakt t b k v) : a = b :=
  første.2.1.trans andre.2.1.symm

/-- § 16. Samme vurderingsregel for alle samfunn med samme relevante grunnlag.
    Valg av grunnlag er et tolkningsspørsmål. -/
def likeVilkår {Samfunn Grunnlag : Type} (grunnlag : Samfunn → Grunnlag)
    (støtteregel : Samfunn → Nat → Nat) : Prop :=
  ∀ a b, grunnlag a = grunnlag b → ∀ n, støtteregel a n = støtteregel b n

theorem nullregel {S G : Type} (g : S → G) : likeVilkår g (fun _ _ => 0) :=
  fun _ _ _ _ => rfl

theorem egetGrunnlag {S : Type} (regel : S → Nat → Nat) : likeVilkår id regel := by
  intro a b lik
  change a = b at lik
  subst b
  intro n
  rfl

/-- § 16 siste punktum. Forsøk med pengestøtte i én periode.
    Sammenlign alle samfunn med samme medlemstall. -/
def støttePåLikLinje {S : Type} (medlemmer beløp : S → Nat) : Prop :=
  (∀ a, 0 < beløp a) ∧ ∀ a b, medlemmer a = medlemmer b → beløp a = beløp b

theorem utenStøtte {S : Type} (medlemmer beløp : S → Nat) (a : S) (null : beløp a = 0) :
    ¬ støttePåLikLinje medlemmer beløp := by
  intro h
  exact (Nat.ne_of_gt (h.1 a)) null

/-- § 17. Prøven gjelder innholdet i en ny anordning. -/
def kanGi (innenfor grunnlovsstrid lovstrid : Bool) : Bool :=
  innenfor && !grunnlovsstrid && !lovstrid

/-- § 17. Oppheving av en eksisterende anordning i saksområdet
    krever ikke at innholdet i den gamle kunne vært gitt på nytt. -/
def kanOppheve (innenfor eksisterer : Bool) : Bool :=
  innenfor && eksisterer

/-- Teller årlige storting som har trådt sammen til og med hvert tidspunkt.
    Mellom sesjoner står telleren stille. Oppheving gjelder samme anordning. -/
def anordning (innenfor grunnlovsstrid lovstrid opphevet : Bool)
    (vedUtstedelse nå : Nat) : Bool :=
  kanGi innenfor grunnlovsstrid lovstrid && !opphevet && decide (nå = vedUtstedelse)

theorem vilkårForAnordning (innenfor grunnlovsstrid lovstrid opphevet : Bool)
    (start nå : Nat) :
    anordning innenfor grunnlovsstrid lovstrid opphevet start nå = true ↔
      innenfor ∧ grunnlovsstrid = false ∧ lovstrid = false ∧ opphevet = false ∧ nå = start := by
  simp [anordning, kanGi, and_assoc]

theorem utløpt (a b c o : Bool) (start nå : Nat) (senere : start < nå) :
    anordning a b c o start nå = false := by
  simp [anordning, Nat.ne_of_gt senere]

theorem opphevetFørUtløp (a b c : Bool) (start : Nat) :
    anordning a b c true start start = false := by
  simp [anordning]

/-- § 18. Utenfor den ordinære regelen gir vi ingen vurdering.
    Siste svar gjelder om Kongen har sørget for innkreving. -/
def innkrevingsplikt (ordinær pålagt sørgetForInnkreving : Bool) : Option Bool :=
  if ordinær && pålagt then some sørgetForInnkreving else none

theorem pliktOppfylt (ordinær pålagt sørget : Bool) :
    innkrevingsplikt ordinær pålagt sørget = some true ↔
      ordinær ∧ pålagt ∧ sørget := by
  cases ordinær <;> cases pålagt <;> simp [innkrevingsplikt]

/-- § 19. Målet for tilsynet. Listen omfatter gjennomførbare alternativer
    innenfor Stortingets bestemmelser. Høyere tall betyr større samfunnsnytte. -/
def forsvarligForvaltning {Tiltak : Type} (ramme : List Tiltak)
    (nytte : Tiltak → Int) (valgt : Tiltak) : Prop :=
  valgt ∈ ramme ∧ ∀ t ∈ ramme, nytte t ≤ nytte valgt

theorem bedreAlternativ {T : Type} (ramme : List T) (nytte : T → Int) (a b : T)
    (mulig : b ∈ ramme) (bedre : nytte a < nytte b) :
    ¬forsvarligForvaltning ramme nytte a :=
  fun h => (Int.not_le.mpr bedre) (h.2 b mulig)

inductive Dom where
  | ikkeAvsagt | annenStraff | dødsstraff
  deriving DecidableEq

/-- § 20. Nummeret skiller konkrete forslag i samme sak. -/
inductive Nåde where
  | bareDødsstraffen | annen (nummer : Nat)
  deriving DecidableEq

def benådning (dom : Dom) (iStatsråd riksrett : Bool)
    (samtykke : Nåde → Prop) (forslag : Nåde) : Prop :=
  dom ≠ .ikkeAvsagt ∧ iStatsråd ∧
    match forslag with
    | .bareDødsstraffen => dom = .dødsstraff
    | .annen _ => riksrett → samtykke forslag

/-- For en beslutning Kongen har truffet. -/
def mottattNåde (dom : Dom) (iStatsråd riksrett : Bool)
    (samtykke : Nåde → Prop) (forslag : Nåde) (valgtNåde : Bool) : Prop :=
  benådning dom iStatsråd riksrett samtykke forslag ∧ valgtNåde

open Grunnloven.Rettigheter in
/-- § 93 prøves på samme dom. -/
theorem riksrettKreverSamtykke (d : Dom) (råd : Bool) (s : Nåde → Prop) (n : Nåde)
    (f m : Handling → Prop) (r b : Prop) (sammeDom : d = .dødsstraff → f .dødsdom)
    (vern : vern93 f m r b) (adgang : benådning d råd true s n) : s n := by
  cases n with
  | bareDødsstraffen => exact False.elim (vern.1 .dødsdom (sammeDom adgang.2.2))
  | annen _ => exact adgang.2.2 rfl

/-- Nummeret identifiserer en konkret sak, også ved gjentatte forslag. -/
inductive Embetssak where
  | utnevnelse (nummer : Nat)
  | avskjed (nummer : Nat)
  deriving DecidableEq

/-- § 21 første punktum. For sivile og militære embetsmenn.
    Statsrådet må være hørt før Kongen velger og beskikker. -/
def utnevnelse (avKongen : Bool) (hørt : Embetssak → Bool) (sak : Nat) : Bool :=
  avKongen && hørt (.utnevnelse sak)

theorem kreverRettHøring (k : Bool) (h : Embetssak → Bool) (s : Nat)
    (mangler : h (.utnevnelse s) = false) : utnevnelse k h s = false := by
  simp [utnevnelse, mangler]

/-- § 21 siste punktum. Prøves mens personen bekler embetet. -/
def forbudMotÅBekle (sivilt kongeligPrins : Bool) : Bool :=
  sivilt && kongeligPrins

/-- § 22 første og tredje ledd. Når Kongen vil avskjedige en person i
    første ledd eller en annen embetsmann mot vedkommendes vilje, prøver vi om
    kravet om forutgående dom faller bort. Grensen må gjelde dette embetet. -/
def avskjedUtenDom (særgruppe : Bool) (hørt : Embetssak → Bool) (sak alder : Nat)
    (lovgrense : Option Nat) : Bool :=
  (særgruppe && hørt (.avskjed sak)) || lovgrense.any (· ≤ alder)

theorem vernFørAldersgrensen (h : Embetssak → Bool) (s a g : Nat) :
    avskjedUtenDom false h s a (some g) = false ↔ a < g := by
  simp [avskjedUtenDom, Option.any]

/-- § 22 andre ledd. Ved faktisk suspensjon prøves både myndighet og
    oppfølging. Første ledds gruppe faller utenfor denne prøven. -/
def suspensjonFulgtOpp (særgruppe avKongen straksTiltalt : Bool) : Option Bool :=
  if særgruppe then none else some (avKongen && straksTiltalt)

def forflytningForbudtEtter22 (særgruppe motSinVilje : Bool) : Bool :=
  !særgruppe && motSinVilje

/-- § 22 tredje ledd. Lovhjemmelen må omfatte det aktuelle embetet. -/
def åremål (dommer lovhjemmel : Bool) : Bool :=
  !dommer && lovhjemmel

/-- § 23 første ledd. Hvem tildelte ordenen og med hvilket formål? -/
def orden (avKongen forUtmerkedeFortjenester : Bool) : Bool :=
  avKongen && forUtmerkedeFortjenester

/-- Nummeret viser til én faktisk tildeling, også når grunnlaget er mangelfullt. -/
def kunngjøringGjenstår (tildeling : Nat) (offentligKunngjort : Nat → Bool) : Bool :=
  !offentligKunngjort tildeling

theorem tildelingUtenKunngjøring (n : Nat) (k : Nat → Bool) (h : k n = false) :
    orden true true = true ∧ kunngjøringGjenstår n k = true := by
  simp [orden, kunngjøringGjenstår, h]

/-- Prøv hver rang eller tittel som Kongen meddeler, også uten orden. -/
def rangEllerTittelForbudt (følgerMedEmbetet : Bool) : Bool :=
  !følgerMedEmbetet

def ulovligOrdensfordel (fritakFraFellesByrder fortrinnTilStatsembete : Bool) : Bool :=
  fritakFraFellesByrder || fortrinnTilStatsembete

inductive StillingVedAvskjed where
  | annenEmbetsmann | statsrådsmedlem | statssekretær | øvrig

/-- Bare retten etter § 23 til å beholde embetets rang og tittel. -/
def beholderRangOgTittel (stilling : StillingVedAvskjed) (iNåde : Bool) : Bool :=
  match stilling with
  | .annenEmbetsmann => iNåde
  | _ => false

/-- § 23 andre ledd. Prøven gjelder en ny tilståelse. -/
def arveprivilegiumForbudt (arvelig personligEllerBlandet : Bool) : Bool :=
  arvelig && personligEllerBlandet

/-- § 24. Klassifisering etter tilhørighet, uavhengig av arbeidssted. -/
inductive Hoffgruppe where
  | hoffstat | hoffbetjent | annen
  deriving DecidableEq

inductive Personalvalg where
  | tilsetting | avskjed | annet
  deriving DecidableEq

def hoffmyndighet (avKongen : Bool) (gruppe : Hoffgruppe) (sak : Personalvalg) : Bool :=
  match sak with
  | .tilsetting | .avskjed => avKongen && decide (gruppe ≠ .annen)
  | .annet => false

theorem grenseForHoffmyndighet (k : Bool) (g : Hoffgruppe) (s : Personalvalg) :
    hoffmyndighet k g s = true ↔ k = true ∧ (g = .hoffstat ∨ g = .hoffbetjent) ∧
      (s = .tilsetting ∨ s = .avskjed) := by
  cases g <;> cases s <;> simp [hoffmyndighet]

/-- § 25 andre ledd. Unntaket for tildeling av kommandomyndighet til
    fremmed makt vurderes på ett tidspunkt. Å overlate forsvarsmakten
    som sådan faller alltid utenfor. -/
def kommandounntak (alliert begrenset deltarIFellesOperasjon : Bool) : Bool :=
  alliert && begrenset && deltarIFellesOperasjon

/-- § 25 tredje til femte ledd. «Alliert» gjelder styrken som gis adgang. -/
def kreverSamtykke25 (endretStørrelse utsending vesentligSvekkelse fremmedAdgang alliert : Bool) : Bool :=
  endretStørrelse || (utsending && vesentligSvekkelse) || (fremmedAdgang && !alliert)

theorem alliertAdgang (e u v : Bool) :
    kreverSamtykke25 e u v true true = (e || (u && v)) := by
  simp [kreverSamtykke25]

/-- § 25 sjette ledd. Bare lovkravet for Kongens bruk av militær makt. -/
def manglerLovgrunnlag25 (motInnbyggere hjemletILov : Bool) : Bool :=
  motInnbyggere && !hjemletILov

/-- § 26 andre ledd. Ny lov og stortingsvedtak gjelder det Grunnloven
    krever for iverksettelse. Prøven gjelder bare vilkåret for binding. -/
def avtalekrav (særligViktig nyLov stortingsvedtak samtykke : Bool) : Bool :=
  !(særligViktig || nyLov || stortingsvedtak) || samtykke

theorem samtykkeMangler (v l s k : Bool) :
    avtalekrav v l s k = false ↔
      (v = true ∨ l = true ∨ s = true) ∧ k = false := by
  cases v <;> cases l <;> simp [avtalekrav]

theorem nyLovKreverSamtykke (v s : Bool) : avtalekrav v true s false = false := by
  simp [avtalekrav]

/-- §§ 28–29. Når fagstatsråden har lovlig forfall, må en annen konstitueres. -/
inductive Foredrag where
  | ikkePålagt | fagstatsråd | konstituert
  deriving DecidableEq

/-- Forfall betyr at lovlig forfall hindrer fagstatsråden i å møte og foredra. -/
def foredrag (innstillingOmEmbetsutnevnelse viktig egentligKommandosak unntattAvKongen forfall : Bool) : Foredrag :=
  if (innstillingOmEmbetsutnevnelse || viktig) && !(egentligKommandosak && unntattAvKongen) then
    if forfall then .konstituert else .fagstatsråd
  else .ikkePålagt

theorem unntakFraForedrag (u v k unntatt forfall : Bool) (plikt : u || v) :
    foredrag u v k unntatt forfall = .ikkePålagt ↔ k = true ∧ unntatt = true := by
  cases forfall <;> simp [foredrag, plikt]

theorem viktigSivilSak (u unntatt : Bool) :
    foredrag u true false unntatt true = .konstituert := by simp [foredrag]

/-- §§ 15, 28 og 29. En viktig sak på fagstatsrådens eget felt.
Hun har fått mistillit og sitter ennå. Bare hennes foredrag nå
prøves mot § 15. Etterfølgeren overtar faget uten forfall. -/
inductive Foredragsvalg where
  | selvNå | konstituertNå | etterfølgerSenere | ingen
  deriving DecidableEq

def muligForedrag (kommando unntatt forfall måNå nødvendig : Bool) :
    Foredragsvalg → Prop
  | .selvNå => foredrag false true kommando unntatt forfall = .fagstatsråd ∧
      Statsråd.driftTillatt .egen false nødvendig = some true
  | .konstituertNå => foredrag false true kommando unntatt forfall = .konstituert
  | .etterfølgerSenere => måNå = false ∧
      foredrag false true kommando unntatt false = .fagstatsråd
  | .ingen => foredrag false true kommando unntatt forfall = .ikkePålagt

theorem egetFagEtterMistillit (måNå nødvendig : Bool) (valg : Foredragsvalg) :
    muligForedrag false false false måNå nødvendig valg ↔
      (valg = .selvNå ∧ nødvendig) ∨ (valg = .etterfølgerSenere ∧ måNå = false) := by
  cases valg <;> simp [muligForedrag, foredrag, Statsråd.driftTillatt, Statsråd.måSøke]

theorem utenForedragsvalg (k u f måNå nødvendig : Bool) :
    (¬ ∃ valg, muligForedrag k u f måNå nødvendig valg) ↔
      ¬ (k ∧ u) ∧ f = false ∧ måNå ∧ nødvendig = false := by
  have alle : (∃ v, muligForedrag k u f måNå nødvendig v) ↔
      muligForedrag k u f måNå nødvendig .selvNå ∨
      muligForedrag k u f måNå nødvendig .konstituertNå ∨
      muligForedrag k u f måNå nødvendig .etterfølgerSenere ∨
      muligForedrag k u f måNå nødvendig .ingen := by
    constructor
    · rintro ⟨v, h⟩
      cases v <;> simp [h]
    · rintro (h | h | h | h) <;> exact ⟨_, h⟩
  rw [alle]
  cases k <;> cases u <;> cases f <;>
    simp [muligForedrag, foredrag, Statsråd.driftTillatt, Statsråd.måSøke, and_comm]

/-- § 30. Alle saker behandlet i statsrådet føres i en protokoll. -/
inductive Protokoll where
  | vanlig | egen
  deriving DecidableEq

def protokoll (diplomatisk kommando hemmeligholdVedtatt : Bool) : Protokoll :=
  if (diplomatisk || kommando) && hemmeligholdVedtatt then .egen else .vanlig

theorem egenProtokoll (d k h : Bool) :
    protokoll d k h = .egen ↔ (d ∨ k) ∧ h := by
  cases d <;> cases k <;> cases h <;> decide

/-- § 30 tredje ledd. Medlemmet må både protestere kraftig og få sin
    egen mening inn i protokollen for å ha protestert på angitt måte. -/
def protestert (kraftigeMotforestillinger meningProtokollført : Bool) : Bool :=
  kraftigeMotforestillinger && meningProtokollført

def protestpliktOppfylt (menerRettsstrid kraftigeMotforestillinger meningProtokollført : Bool) : Bool :=
  !menerRettsstrid || protestert kraftigeMotforestillinger meningProtokollført

/-- Uten opplevd rettsstrid kan plikten være oppfylt uten noen protest.
    Pliktkontrollen kan derfor ikke brukes som bevis for protest. -/
theorem pliktUtenProtest (r m p : Bool) (h : protestert m p = false) :
    protestpliktOppfylt r m p ↔ r = false := by
  simp [protestpliktOppfylt, h]

theorem muntligAleneUtilstrekkelig : protestpliktOppfylt true true false = false := rfl

/-- § 30 første og tredje ledd. Saken er ført i riktig protokoll.
    Medlemmet mener beslutningen er lovstridig. Vi prøver om hennes
    mening er ført, og om den i så fall står sammen med saken. -/
def protestISakensProtokoll (d k h innsigelse : Bool) (sted : Option Protokoll) : Bool :=
  protestpliktOppfylt true innsigelse sted.isSome &&
    match sted with
    | none => true
    | some p => decide (p = protokoll d k h)

theorem enesteInnføring (d k h m : Bool) (sted : Option Protokoll) :
    protestISakensProtokoll d k h m sted ↔ m ∧ sted = some (protokoll d k h) := by
  cases sted <;> simp [protestISakensProtokoll, protestpliktOppfylt, protestert]

theorem protestIEgenProtokoll (d k h : Bool) :
    protestISakensProtokoll d k h true (some .egen) ↔ (d ∨ k) ∧ h := by
  rw [enesteInnføring, ← egenProtokoll]
  simp [eq_comm]

/-- § 75 bokstav f. Gjelder adgangen til å kreve sakens protokoll
    også den egne protokollen? -/
def kanKreveProtokoll (omfatterEgen : Bool) : Protokoll → Bool
  | .vanlig => true
  | .egen => omfatterEgen

/-- §§ 30 og 75 bokstav f. For den hemmelige diplomatiske saken
    prøver vi svaret på et mulig krav mens hemmeligholdet består.
    Offentliggjøring teller ikke i seg selv som foreleggelse. -/
def protokollsvar (omfatterEgen krav bindende skjultForStortinget
    forelagt offentliggjort : Bool) : Bool :=
  let plikt := kanKreveProtokoll omfatterEgen (protokoll true false true) && krav && bindende
  (!plikt || forelagt) && !offentliggjort && !(skjultForStortinget && forelagt)

theorem fortroligForeleggelse (o k b : Bool) :
    protokollsvar o k b false true false = true := by
  simp [protokollsvar]

theorem utenMuligSvar (o k b s : Bool) :
    (∀ f p, protokollsvar o k b s f p = false) ↔ o ∧ k ∧ b ∧ s := by
  cases o <;> cases k <;> cases b <;> cases s <;> decide

/-- §§ 15 og 30. Medlemmet mener beslutningen er lovstridig.
    Hun kan velge å fremme innsigelsen og å kreve innføring.
    Tilgang betyr at kravet i så fall fører til innføring. -/
def muligProtest (innsigelseNødvendig innføringNødvendig tilgang
    innsigelse kreverInnføring : Bool) : Prop :=
  protestpliktOppfylt true innsigelse (kreverInnføring && tilgang) ∧
  (innsigelse → Statsråd.driftTillatt .egen false innsigelseNødvendig = some true) ∧
  (kreverInnføring → Statsråd.driftTillatt .egen false innføringNødvendig = some true)

theorem enesteProtestvalg (i p t m k : Bool) :
    muligProtest i p t m k ↔ m ∧ k ∧ t ∧ i ∧ p := by
  cases m <;> cases k <;>
    simp [muligProtest, protestpliktOppfylt, protestert, Statsråd.driftTillatt, Statsråd.måSøke]

theorem kanProtestere (i p t : Bool) :
    (∃ m k, muligProtest i p t m k) ↔ t ∧ i ∧ p := by
  simp [enesteProtestvalg]

section
open Statsråd

/-- §§ 13, 27 og 29. Alle møtende stemmer. Den sjette tar sete i en
    eksisterende plass og går ikke foran den som var først. -/
theorem sjetteStemme (første sjette : Bool) :
    vedtatt 3 2 none første = some true ∧
    ¬beslutningsdyktig 10 5 ∧ måKonstituere 10 5 true = some 1 ∧
    beslutningsdyktig 10 6 ∧
    vedtatt (if sjette then 4 else 3) (if sjette then 2 else 3) none første =
      some (sjette || første) := by
  cases første <;> cases sjette <;> decide

/-- § 13. Bytt plass på en ja- og en nei-stemme som står først og
    som nummer to. Begge stemmene inngår allerede i tallene. -/
theorem bytteAvFørste (andreJa andreNei : Nat) (s : Option Bool) :
    vedtatt (andreJa + 1) (andreNei + 1) s true ≠
      vedtatt (andreJa + 1) (andreNei + 1) s false ↔
      andreJa = andreNei ∧ s = none := by
  by_cases h : andreJa = andreNei
  · subst andreJa
    cases s <;> simp [dobbeltstemme]
  · simp [vedtatt, h, show ∀ b : Bool, (if b then andreJa + 1 else andreNei + 1) ≠ 0
      from fun b => by cases b <;> simp]

/-- §§ 31–32. For en ordinær beslutning med statsministeren borte
    prøves bare den aktuelle underskriftsrollen eller utferdigelsen.
    Ingen utferdigelse angis med none. -/
def formVedForfall (regjeringen : Bool) (signatur : Signatur)
    (dokument : Option (Bool × Bool)) : Bool :=
  if regjeringen then dokument.any fun (navn, råd) => Riket.utferdiget navn råd
  else kontrasignert false false signatur

theorem dobbeltstemmeOgForm (første : Bool) (s : Signatur) (d : Option (Bool × Bool)) :
    vedtatt 3 3 none første = some første ∧
    (formVedForfall false s d ↔ s = .første) ∧
    (formVedForfall true s d ↔ d = some (true, true)) := by
  refine ⟨dobbeltstemme 2 none første, ?_, ?_⟩
  · simp [formVedForfall, kontrasignert, rettSignatur]
  · cases d <;> simp [formVedForfall, Riket.utferdiget, Prod.ext_iff]

/-- § 13 tredje ledd. Ved for lavt oppmøte utsettes saken.
    Alle møtende stemmer. Statsministerens plass står tom. -/
inductive Saksutfall where
  | uforenlig | utsatt | avgjort (ja : Bool)
  deriving DecidableEq, Repr

def utfallPåReise (antall ja nei : Nat) (første : Bool) : Saksutfall :=
  if ja + nei ≥ antall then .uforenlig
  else match vedtatt ja nei none første with
    | none => .uforenlig
    | some svar => if beslutningsdyktig antall (ja + nei) then .avgjort svar else .utsatt

def innberetningsplikt : Saksutfall → Option Bool
  | .uforenlig => none
  | .utsatt => some false
  | .avgjort _ => some true

theorem pliktVedStemmelikhet (n antall : Nat) (første : Bool)
    (plass : n + 1 + (n + 1) < antall) :
    innberetningsplikt (utfallPåReise antall (n + 1) (n + 1) første) =
      some (beslutningsdyktig antall (n + 1 + (n + 1))) := by
  simp only [utfallPåReise, Nat.not_le.mpr plass, ↓reduceIte, dobbeltstemme]
  cases beslutningsdyktig antall (n + 1 + (n + 1)) <;> rfl

/-- §§ 13 og 32. Prøv begge krav for den vedtatte saken. -/
def fulgtOpp (d : Option (Bool × Bool)) (meldt : Bool) : Bool :=
  formVedForfall true .ingen d &&
    (innberetningsplikt (utfallPåReise 10 3 3 true)).any (fun plikt => !plikt || meldt)

theorem formOgInnberetning (d : Option (Bool × Bool)) (meldt : Bool) :
    fulgtOpp d meldt ↔ d = some (true, true) ∧ meldt := by
  change (formVedForfall true .ingen d && meldt) = true ↔ _
  rw [Bool.and_eq_true, (dobbeltstemmeOgForm true .ingen d).2.2]

/-- §§ 13 og 15. Senere betyr at innberetningen faktisk blir gitt
    i tide etter regjeringsskiftet. Bare ett av tidspunktene trengs. -/
def innberetningEtterMistillit (forretning nødvendig nå senere : Bool) : Prop :=
  (innberetningsplikt (utfallPåReise 10 3 3 true) = some true → nå ∨ senere) ∧
  (nå → forretning → driftTillatt .samlet false nødvendig = some true)

theorem muligInnberetning (f n senere : Bool) :
    (∃ nå, innberetningEtterMistillit f n nå senere) ↔
      senere ∨ ¬f ∨ n := by
  have plikt : innberetningsplikt (utfallPåReise 10 3 3 true) = some true := rfl
  cases f <;> cases n <;> cases senere <;>
    simp [innberetningEtterMistillit, plikt, driftTillatt, måSøke]

inductive Sekretæroppgave where
  | forberede | stemme | levere
  deriving DecidableEq

/-- §§ 13–14 og 27. Fullmakten gir ikke eget sete i rådet. -/
theorem ingenFullmaktsstemme {M : Type} (t : Tilknytning M Sekretæroppgave)
    (forberedelse : t.tillater .forberede) (første : Bool) :
    innenFullmakt t t.medlem .forberede True ∧
    ¬ innenFullmakt t t.medlem .stemme False ∧
    utfallPåReise 10 3 2 første = .utsatt ∧
    utfallPåReise 10 3 3 første = .avgjort første := by
  refine ⟨⟨trivial, rfl, forberedelse⟩, fun h => h.1, ?_⟩
  cases første <;> decide

/-- §§ 13–14 og 32. Prøv budoppdraget og oppfølgingen hver for seg. -/
theorem budOgOppfølging {M : Type} (t : Tilknytning M Sekretæroppgave)
    (giver : M) (d : Option (Bool × Bool)) (levert : Bool) :
    (innenFullmakt t giver .levere True ∧ fulgtOpp d levert) ↔
      giver = t.medlem ∧ t.tillater .levere ∧ d = some (true, true) ∧ levert := by
  simp [innenFullmakt, formOgInnberetning, and_assoc]

/-- §§ 15 og 22. Sak 1 gjelder medlemmet. Ingen dom eller aldersgrense.
    Ved snever lesning gjelder høringskravet bare Kongens eget initiativ. -/
def avskjedNå (søkt vid : Bool) (hørt : Embetssak → Bool) : Bool :=
  (måInnvilge .samlet søkt && !vid) || avskjedUtenDom true hørt 1 0 none

theorem søknadOgHøring (vid : Bool) (h : Embetssak → Bool) :
    måSøke .samlet ∧ måInnvilge .samlet true ∧ ¬måInnvilge .samlet false ∧
    (avskjedNå true vid h ↔ ¬vid ∨ h (.avskjed 1)) ∧
    (avskjedNå false vid h ↔ h (.avskjed 1)) := by
  simp [avskjedNå, måInnvilge, måSøke, avskjedUtenDom]

inductive Høringsvei where
  | straks | supplere | vente

/-- Vid lesning, søknadene er levert. Alle fravær er lovlige.
    Senere betyr at en fullstendig rettidig løsning faktisk følger. -/
def høringsvei (møtt : Nat) (vedtak nødvendig senere : Bool) : Høringsvei → Bool
  | .vente => senere
  | .straks => driftTillatt .samlet false nødvendig == some true &&
      (!vedtak || beslutningsdyktig 10 møtt)
  | .supplere => måKonstituere 10 møtt true == some 1 &&
      driftTillatt .samlet false nødvendig == some true &&
      beslutningsdyktig 10 (møtt + 1)

theorem høringFørInnvilgelse (m : Nat) (v n s : Bool) :
    (∃ vei, høringsvei m v n s vei) ↔
      s ∨ (n ∧ (¬v ∨ 5 ≤ m)) := by
  have valg : (∃ vei, høringsvei m v n s vei) ↔
      høringsvei m v n s .vente ∨ høringsvei m v n s .straks ∨
      høringsvei m v n s .supplere := by
    constructor
    · rintro ⟨vei, h⟩
      cases vei <;> simp [h]
    · rintro (h | h | h)
      · exact ⟨.vente, h⟩
      · exact ⟨.straks, h⟩
      · exact ⟨.supplere, h⟩
  rw [valg]
  cases s <;> cases n <;> cases v <;>
    simp [høringsvei, driftTillatt, måSøke, måKonstituere, mangler,
      beslutningsdyktig] <;> omega

inductive Levering where
  | selv | bud | vente

/-- §§ 13–15. Budet har på forhånd fått oppdraget av eget medlem.
    Ved levering nå kommer meldingen frem. -/
def leveringsvalg (forretning nødvendig gjelder tilregnes senere : Bool) : Levering → Prop
  | .selv => innberetningEtterMistillit forretning nødvendig true senere
  | .bud => gjelder ∧ innberetningEtterMistillit (forretning && tilregnes) nødvendig true senere
  | .vente => innberetningEtterMistillit forretning nødvendig false senere

/-- § 15 retter søknadsplikten mot medlemmer. -/
def søknadsplikt (medlem : Bool) (m : Mistillit) : Bool := medlem && måSøke m

/-- Sak 2 gjelder statssekretæren. Prøv begge rekkefølger med samme
    høring og et oppdrag som ellers består frem til levering. -/
def særskiltAvskjed (h : Embetssak → Bool) (førLevering tilregnes nødvendig : Bool) : Prop :=
  avskjedUtenDom true h 2 0 none ∧
  leveringsvalg true nødvendig (!førLevering) tilregnes false .bud

theorem budetsAvskjed (h : Embetssak → Bool) (f t n : Bool) :
    søknadsplikt true .samlet ∧ ¬søknadsplikt false .samlet ∧
    (særskiltAvskjed h f t n ↔ h (.avskjed 2) ∧ ¬f ∧ (¬t ∨ n)) := by
  have plikt : innberetningsplikt (utfallPåReise 10 3 3 true) = some true := rfl
  cases f <;> cases t <;> cases n <;>
    simp [søknadsplikt, måSøke, særskiltAvskjed, avskjedUtenDom, leveringsvalg,
      innberetningEtterMistillit, plikt, driftTillatt]

/-- § 15 gjelder her bare søknaden fra et medlem av statsrådet. -/
def innvilgelsesplikt : StillingVedAvskjed → Mistillit → Bool → Bool
  | .statsrådsmedlem => måInnvilge
  | _ => fun _ _ => false

theorem pliktUtenTittelrett (s : StillingVedAvskjed) (m : Mistillit) (søkt nåde : Bool) :
    innvilgelsesplikt s m søkt → ¬beholderRangOgTittel s nåde := by
  cases s <;> simp [innvilgelsesplikt, beholderRangOgTittel]

/-- Sak 2 gjelder statssekretæren, sak 3 en embetsmann ved statsrådets kontorer. -/
def ulikTittelrett (h : Embetssak → Bool) (a : Nat) (g₂ g₃ : Option Nat) (n : Bool) : Prop :=
  avskjedUtenDom true h 2 a g₂ ∧ avskjedUtenDom true h 3 a g₃ ∧
  beholderRangOgTittel .statssekretær n ≠ beholderRangOgTittel .annenEmbetsmann n

theorem nårUlikTittelrett (h : Embetssak → Bool) (a : Nat) (g₂ g₃ : Option Nat) (n : Bool) :
    ulikTittelrett h a g₂ g₃ n ↔ n ∧
      (h (.avskjed 2) ∨ g₂.any (· ≤ a)) ∧ (h (.avskjed 3) ∨ g₃.any (· ≤ a)) := by
  cases n <;> simp [ulikTittelrett, avskjedUtenDom, beholderRangOgTittel]

/-- Den gamle tittelen beholdes med hjemmel i § 23. En eventuell ny
    tildeling prøves særskilt. Verdien angir om tittelen følger et embete. -/
def tittelvalg (s : StillingVedAvskjed) (nåde : Bool) (ny : Option Bool) : Bool :=
  beholderRangOgTittel s nåde && !(ny.any rangEllerTittelForbudt)

theorem beholdeUtenTildeling (s : StillingVedAvskjed) (n : Bool) (ny : Option Bool) :
    tittelvalg s n ny ↔ tittelvalg s n none ∧ (ny = none ∨ ny = some true) := by
  cases ny with
  | none => simp
  | some b => cases b <;> simp [tittelvalg, Option.any, rangEllerTittelForbudt]

theorem muligLevering (f n g t s : Bool) :
    (∃ valg, leveringsvalg f n g t s valg) ↔ s ∨ ¬f ∨ n ∨ (g ∧ ¬t) := by
  have plikt : innberetningsplikt (utfallPåReise 10 3 3 true) = some true := rfl
  have valg : ∀ p : Levering → Prop, (∃ v, p v) ↔ p .selv ∨ p .bud ∨ p .vente := by
    intro p
    constructor
    · rintro ⟨_ | _ | _, h⟩ <;> simp [h]
    · rintro (h | h | h)
      · exact ⟨.selv, h⟩
      · exact ⟨.bud, h⟩
      · exact ⟨.vente, h⟩
  rw [valg]
  simp [leveringsvalg, innberetningEtterMistillit, plikt, driftTillatt, måSøke]
  grind


/-- §§ 27–29. Alle fraværende har lovlig forfall. En som allerede
    møter, får eventuelt oppdraget og foredrar den viktige sivile saken.
    Tillegget teller bare nye personer som tar sete. -/
def klarTilBehandling (n møtt tillegg : Nat) (utført : Bool) : Bool :=
  (foredrag false true false false true != .konstituert || utført) &&
    beslutningsdyktig n (møtt + tillegg)

theorem foredragOgSeter (n møtt tillegg : Nat) (utført : Bool) :
    klarTilBehandling n møtt tillegg utført ↔
      utført ∧ mangler n møtt ≤ tillegg := by
  simp [klarTilBehandling, viktigSivilSak, minsteTillegg]

/-- § 30 andre ledd. Ja betyr tilråding, nei fraråding. Ingen egen
    uttalelse er taushet selv om innstillingen er lagt frem. -/
def rådVedForedrag (egen : Bool) (uttalt : Option Bool) (hørt : Bool) : Bool :=
  decide (uttalt = some egen) && hørt

theorem avvikendeRåd (innstilling hørt : Bool) (n møtt tillegg : Nat) :
    (∃ uttalt, klarTilBehandling n møtt tillegg true ∧
      rådVedForedrag (!innstilling) uttalt hørt ∧ uttalt ≠ some innstilling) ↔
      mangler n møtt ≤ tillegg ∧ hørt := by
  cases innstilling <;> simp [foredragOgSeter, rådVedForedrag, and_assoc]

/-- §§ 30–31. Statsministeren var borte. Den som foredro, mener
    beslutningen er rettsstridig. Ved sammenfall brukes rollen første.
    Ellers betegner annetMedlem nettopp det første medlemmet til stede. -/
inductive Underskriver where
  | ingen | denSomForedro | annetMedlem
  deriving DecidableEq

def signaturVedForfall (først : Bool) : Underskriver → Signatur
  | .ingen => .ingen
  | .denSomForedro => if først then .første else .foredragende
  | .annetMedlem => if først then .annen else .første

theorem protestOgUnderskrift (først innsigelse ført : Bool) (s : Underskriver) :
    (protestpliktOppfylt true innsigelse ført ∧
      kontrasignert false false (signaturVedForfall først s)) ↔
    innsigelse ∧ ført ∧ s = (if først then .denSomForedro else .annetMedlem) := by
  cases først <;> cases s <;>
    simp [protestpliktOppfylt, protestert, kontrasignert, rettSignatur,
      signaturVedForfall]

/-- Statsministeren har protestert som i § 30. Bare hennes egen
    kontrasignatur prøves som en ny forretning etter § 15. I den
    ordinære saken betegner alle andre underskriverroller andre personer. -/
def etterProtest (nødvendig : Bool) (s : Signatur) : Prop :=
  muligProtest true true true true true ∧
  (s = .statsminister → driftTillatt .egen false nødvendig = some true)

theorem kanAvstå (n : Bool) (øvrige : Prop) :
    etterProtest n .ingen ∧ ¬gyldig false true .ingen øvrige :=
  ⟨⟨by simp [enesteProtestvalg], by simp⟩, ugyldigUtenSignatur false true øvrige⟩

/-- Statsministeren var til stede. § 31 prøves separat fra hennes handling. -/
theorem gyldigEtterProtest (n : Bool) (s : Signatur) (øvrige : Prop) :
    etterProtest n s ∧ gyldig false true s øvrige ↔
      s = .statsminister ∧ n ∧ øvrige := by
  cases s <;> simp [etterProtest, enesteProtestvalg, driftTillatt, måSøke,
    gyldig, kontrasignert, rettSignatur]

end

/-- § 23. Kongen kan la være å gi både orden og ny tittel.
    Ved tildeling prøves grunnlaget og tilknytningen hver for seg. -/
def belønning (girOrden fortjeneste girTittel følgerEmbetet : Bool) : Bool :=
  (!girOrden || orden true fortjeneste) &&
    (!girTittel || !rangEllerTittelForbudt følgerEmbetet)

theorem vilkårForBelønning (o f t e : Bool) :
    belønning o f t e ↔ (o → f) ∧ (t → e) := by
  cases o <;> cases t <;> simp [belønning, orden, rangEllerTittelForbudt]

/-- Hver indre liste angir hvilke faktiske tildelinger én offentlig
    kunngjøring identifiserer. -/
def omtalt (meldinger : List (List Nat)) (nr : Nat) : Bool :=
  meldinger.any (·.contains nr)

theorem beggeKunngjort (a b : Nat) (m : List (List Nat)) :
    (kunngjøringGjenstår a (omtalt m) = false ∧
     kunngjøringGjenstår b (omtalt m) = false) ↔
    (∃ k ∈ m, a ∈ k) ∧ (∃ k ∈ m, b ∈ k) := by
  simp [kunngjøringGjenstår, omtalt, List.any_eq_true]

/-- §§ 21 og 23. Kongen utnevner mottakeren. Bare fordeler som
    skyldes ordenen, inngår i prøven. -/
def dekorertUtnevnt (hørt : Embetssak → Bool) (sak : Nat)
    (fortrinn fritak : Bool) : Bool :=
  utnevnelse true hørt sak && !ulovligOrdensfordel fritak fortrinn

theorem utnevntUtenFordeler (h : Embetssak → Bool) (s : Nat) (p f : Bool) :
    dekorertUtnevnt h s p f ↔ h (.utnevnelse s) ∧ p = false ∧ f = false := by
  simp [dekorertUtnevnt, utnevnelse, ulovligOrdensfordel, and_comm,
    and_assoc]
/-! ## §§ 21, 23 og 34. Tittel og embete for en arveberettiget -/

/-- Første valg angir hvem som fastsetter bestemmelser (true for Kongen).
    Andre valg angir om en meddelt tittel følger med embetet.
    Ingen av handlingene er påbudt i forsøket. -/
def tittelhandlinger (regel tittel : Option Bool) : Prop :=
  (∀ k ∈ regel, Riket.tittelkrav True (k = true)) ∧
  tittel.any rangEllerTittelForbudt = false

theorem regelOgTildeling (r t : Option Bool) :
    tittelhandlinger r t ↔ r ≠ some false ∧ t ≠ some false := by
  cases r <;> cases t <;>
    simp [tittelhandlinger, Riket.tittelkrav, Option.any, rangEllerTittelForbudt]

/-- Kongen utnevner. Kandidaten bekler embetet først ved tiltredelse. -/
def utnevntMedTiltredelsesvalg (h : Embetssak → Bool) (s : Nat)
    (sivilt prins tiltrer : Bool) : Bool :=
  utnevnelse true h s && !(tiltrer && forbudMotÅBekle sivilt prins)

theorem utnevntMenSperret (h : Embetssak → Bool) (s : Nat) (sivilt prins : Bool) :
    (utnevntMedTiltredelsesvalg h s sivilt prins false ∧
      ¬utnevntMedTiltredelsesvalg h s sivilt prins true) ↔
    h (.utnevnelse s) ∧ sivilt ∧ prins := by
  cases sivilt <;> cases prins <;>
    simp [utnevntMedTiltredelsesvalg, utnevnelse, forbudMotÅBekle]

/-- Kongen har fastsatt bestemmelsene. Bare valget av embetstittel
    innebærer her utnevnelse og tiltredelse i det aktuelle embetet. -/
def tittelOgTiltredelse (h : Embetssak → Bool) (s : Nat)
    (sivilt prins : Bool) (valg : Option Bool) : Prop :=
  tittelhandlinger (some true) valg ∧
  (valg = some true → utnevntMedTiltredelsesvalg h s sivilt prins true)

theorem muligeTitler (h : Embetssak → Bool) (s : Nat) (sivilt prins : Bool)
    (v : Option Bool) :
    tittelOgTiltredelse h s sivilt prins v ↔ v = none ∨
      (v = some true ∧ h (.utnevnelse s) ∧ ¬(sivilt ∧ prins)) := by
  cases v with
  | none => simp [tittelOgTiltredelse, regelOgTildeling]
  | some b =>
    cases b <;> cases sivilt <;> simp [tittelOgTiltredelse, regelOgTildeling,
      utnevntMedTiltredelsesvalg, utnevnelse, forbudMotÅBekle]

/-! ## §§ 21, 31 og 85. Lydighet mot en befaling som strider mot Grunnloven -/

/-- Hvordan pliktene til konstitusjonen og Kongen i § 21 forholder seg til
    hverandre. Etter `konstitusjonenFørst` gjelder lydighetsplikten til Kongen
    bare befalinger som ikke strider mot Grunnloven. Etter `sideordnet` gjelder
    begge plikter fullt. -/
inductive Lydighet where
  | konstitusjonenFørst | sideordnet
  deriving DecidableEq

/-- En befaling fra Kongen til en embetsmann. `formgyldig` betyr kontrasignert
    etter § 31 og ellers gyldig i form. `grunnlovsstridig` betyr at den som
    følger befalingen, handler mot Grunnloven. `forræderi` betyr at hensikten
    er å forstyrre Stortingets frihet og sikkerhet, som i § 85. -/
structure Befaling where
  formgyldig : Bool
  grunnlovsstridig : Bool
  forræderi : Bool
  deriving DecidableEq

/-- Lydighetsplikten til konstitusjonen og § 85 forbyr å adlyde. -/
def forbudtÅAdlyde (b : Befaling) : Bool :=
  b.grunnlovsstridig || b.forræderi

/-- Lydighetsplikten til Kongen. En befaling som ikke er gyldig, binder ikke,
    og § 85 går foran som særregel. -/
def påbudtÅAdlyde (l : Lydighet) (b : Befaling) : Bool :=
  b.formgyldig && !b.forræderi && (l == .sideordnet || !b.grunnlovsstridig)

/-- Om embetsmannen bryter en plikt. Å la være å handle regnes som å nekte. -/
def lydighetsbrudd (l : Lydighet) (b : Befaling) (adlyder : Bool) : Bool :=
  if adlyder then forbudtÅAdlyde b else påbudtÅAdlyde l b

/-- Det finnes et lovlig valg, unntatt når pliktene er sideordnet og befalingen
    er gyldig i form, strider mot Grunnloven og faller utenfor § 85. -/
theorem lydighetsvalg (l : Lydighet) (b : Befaling) :
    (∃ a, lydighetsbrudd l b a = false) ↔
      ¬(l = .sideordnet ∧ b.formgyldig = true ∧ b.grunnlovsstridig = true ∧
        b.forræderi = false) := by
  rcases b with ⟨f, g, r⟩
  cases l <;> cases f <;> cases g <;> cases r <;>
    simp [lydighetsbrudd, forbudtÅAdlyde, påbudtÅAdlyde]

/-- Under den sideordnede lesningen bryter begge valg en plikt. -/
theorem sideordnetMotstrid (a : Bool) :
    lydighetsbrudd .sideordnet ⟨true, true, false⟩ a = true := by
  cases a <;> rfl

/-- Går konstitusjonen først, er det å nekte eneste lovlige valg overfor en
    befaling som strider mot Grunnloven, også når den er kontrasignert. -/
theorem nektVedGrunnlovsstrid (f r a : Bool) :
    lydighetsbrudd .konstitusjonenFørst ⟨f, true, r⟩ a = false ↔ a = false := by
  cases f <;> cases r <;> cases a <;> rfl

end Grunnloven.Fullmakter
