import Grunnloven.Domstoler
import Grunnloven.Rettigheter
import Grunnloven.Vern
import Grunnloven.Riket

/-!
# Punktumdekning for kapittel D, E og F (§§ 86–121)

Kilde: `kilder/grunnloven_lovdata.html`. Statusen for hvert punktum står i
`kilder/punktum_def.json`. Denne modulen gir egne definisjoner og teoremer for
punktum som ennå ikke hadde et eget teorem i de eksisterende modulene, og
typede premisser for åpne rettslige standarder.

Et premiss er en vurdering som gis inn utenfra. Modellen avgjør ikke selv om
vurderingen er oppfylt i en virkelig sak.
-/

namespace Grunnloven.PunktumDEF

open Domstoler

/-! ## § 86. Riksretten -/

/-- § 86 tredje ledd andre punktum. Et valg gjort i år `valgtÅr` løper ut
    når seksårsperioden er omme. Fjerde ledd om pågående saker prøves i
    `Domstoler.sitterIRiksretten`. -/
def periodeLøper (valgtÅr nå : Nat) : Bool :=
  decide (valgtÅr ≤ nå ∧ nå < valgtÅr + valgperiodeRiksretten)

theorem seksÅrsperiode (v n : Nat) :
    periodeLøper v n = true ↔ v ≤ n ∧ n < v + 6 := by
  unfold periodeLøper valgperiodeRiksretten
  exact decide_eq_true_iff

/-- § 86 tredje ledd tredje punktum. Begge medlemskap stenger for valg. -/
theorem velgbarTilRiksretten (statsråd storting : Bool) :
    kanVelgesTilRiksretten statsråd storting = true ↔
      statsråd = false ∧ storting = false := by
  cases statsråd <;> cases storting <;> decide

/-- § 86 tredje ledd fjerde punktum. Den første justitiarius blant medlemmene
    leder retten. -/
def forsete (medlemmer : List Dommer) : Option Dommer :=
  medlemmer.find? (·.justitiarius)

theorem forsetetErJustitiarius (m : List Dommer) (d : Dommer) (h : forsete m = some d) :
    d.justitiarius = true ∧ d ∈ m :=
  ⟨by simpa using List.find?_some h, List.mem_of_find?_eq_some h⟩

/-- Er justitiarius fast utnevnt, får justitiarius forsetet blant de fem
    medlemmene fra Høyesterett. -/
theorem justitiariusHarForsetet (hr : List Dommer) (j : Dommer) (resten : List Dommer)
    (h : (hr.filter (·.fastUtnevnt)).filter (·.justitiarius) = j :: resten) :
    forsete (høyesterettsmedlemmer hr) = some j := by
  have hj : j.justitiarius = true := by
    have mem : j ∈ (hr.filter (·.fastUtnevnt)).filter (·.justitiarius) := by
      rw [h]; exact List.mem_cons_self
    exact (List.mem_filter.mp mem).2
  simp only [høyesterettsmedlemmer, h, forsete]
  simp [hj]

/-- § 86 tredje ledd første punktum. Justitiarius er alltid blant de fem. -/
theorem justitiariusErMed (hr : List Dommer) (j : Dommer) (resten : List Dommer)
    (h : (hr.filter (·.fastUtnevnt)).filter (·.justitiarius) = j :: resten) :
    j ∈ høyesterettsmedlemmer hr :=
  (forsetetErJustitiarius _ _ (justitiariusHarForsetet hr j resten h)).2

/-! ## § 87. De alminnelige domstolene -/

def alminneligeDomstoler : List Domstol := [.høyesterett, .lagmannsrett, .tingrett]

theorem treAlminneligeDomstoler :
    alminneligeDomstoler.length = 3 ∧ ∀ d : Domstol, d ∈ alminneligeDomstoler :=
  ⟨rfl, fun d => by cases d <;> decide⟩

/-- § 87 første ledd andre punktum. Hver av de tre behandler begge sakstypene. -/
theorem beggeSakstyper : ∀ d ∈ alminneligeDomstoler, ∀ s, behandler d s = true :=
  fun _ _ _ => rfl

/-! ## §§ 88 og 90. Høyesterett og dommerutnevnelser -/

/-- § 88 første ledd første punktum. En domstol er siste instans når dommen
    ikke kan ankes etter Grunnloven. -/
def sisteInstans (d : Domstol) : Bool := domKanAnkes d == some false

theorem bareHøyesterettErSisteInstans (d : Domstol) :
    sisteInstans d = true ↔ d = .høyesterett := by
  cases d <;> decide

theorem aldersgrense30 (alder : Nat) : oppfyllerAlderskrav alder = true ↔ 30 ≤ alder := by
  simp [oppfyllerAlderskrav]

theorem utnevnelseKreverBegge (kongen innstilling : Bool) :
    utnevnelseskrav kongen innstilling = true ↔ kongen = true ∧ innstilling = true := by
  cases kongen <;> cases innstilling <;> decide

/-! ## § 91 og § 95 andre ledd. Sikringsplikter -/

/-- Statlige sikrings- og tilretteleggingsplikter i kapittel E. Hvert felt er
    en vurdering av om plikten er oppfylt, gitt inn utenfra. -/
structure Sikringsplikter where
  /-- § 95 andre ledd. -/
  domstolenesUavhengighet : Prop
  /-- § 100 sjette ledd. -/
  åpenOffentligSamtale : Prop
  /-- § 102 andre ledd. -/
  personligIntegritet : Prop
  /-- § 104 tredje ledd andre punktum. -/
  barnetsUtvikling : Prop
  /-- § 109 første ledd tredje punktum. -/
  opplæringensInnhold : Prop

/-! ## § 93. Liv, tortur og slaveri -/

section Paragraf93

open Rettigheter

/-- § 93 første ledd andre punktum. En dødsdom bryter vernet uansett tiltak. -/
theorem dødsdomBryterVernet (f m : Handling → Prop) (r b : Prop) (h : f .dødsdom) :
    ¬vern93 f m r b :=
  forbudUavhengigAvTiltak f m r b .dødsdom h

/-- Andre ledd: tortur og umenneskelig eller nedverdigende behandling eller straff. -/
def mishandling : Handling → Bool
  | .tortur | .umenneskelig | .nedverdigende => true
  | _ => false

/-- Tredje ledd: slaveri og tvangsarbeid. -/
def tvang : Handling → Bool
  | .slaveri | .tvangsarbeid => true
  | _ => false

/-- For alle handlinger unntatt dødsdom gjelder både forbudet og plikten til
    å motarbeide etter fjerde ledd. -/
theorem forbudOgTiltak (f m : Handling → Prop) (r b : Prop) (h : Handling)
    (ikkeDødsdom : h ≠ .dødsdom) (v : vern93 f m r b) : ¬f h ∧ m h :=
  ⟨v.1 h, v.2.2.2 h ikkeDødsdom⟩

theorem mishandlingForbudt (f m : Handling → Prop) (r b : Prop) (h : Handling)
    (hm : mishandling h = true) (v : vern93 f m r b) : ¬f h ∧ m h :=
  forbudOgTiltak f m r b h (by intro e; subst e; simp [mishandling] at hm) v

theorem tvangForbudt (f m : Handling → Prop) (r b : Prop) (h : Handling)
    (ht : tvang h = true) (v : vern93 f m r b) : ¬f h ∧ m h :=
  forbudOgTiltak f m r b h (by intro e; subst e; simp [tvang] at ht) v

end Paragraf93

/-! ## § 94. Frihetsberøvelse -/

/-- § 94 andre ledd. Begge tidskravene er åpne standarder og gis inn utenfra. -/
structure Domstolsprøving where
  pågrepet : Bool
  fremstiltSnarestMulig : Prop
  prøvdUtenUgrunnetOpphold : Prop

/-- Den pågrepne må fremstilles. Andre må ha adgang til prøving. -/
def prøvingOppfylt (p : Domstolsprøving) : Prop :=
  if p.pågrepet then p.fremstiltSnarestMulig else p.prøvdUtenUgrunnetOpphold

theorem pågrepetKreverFremstilling (p : Domstolsprøving) (h : p.pågrepet = true) :
    prøvingOppfylt p ↔ p.fremstiltSnarestMulig := by
  simp [prøvingOppfylt, h]

/-- § 94 tredje ledd. Ansvar for den som har berøvet noen friheten, når
    berøvelsen ikke består prøven `Rettigheter.frihet`. Uavklart prøve gir
    uavklart ansvar. -/
def ansvarForBerøvelse (berøvet : Bool) (s : Rettigheter.Opplysninger) : Rettigheter.Svar :=
  if berøvet then Rettigheter.motsatt (Rettigheter.prøv s Rettigheter.frihet) else .nei

theorem ansvarUtenHjemmel (s : Rettigheter.Opplysninger) (h : s .hjemmel = .nei) :
    ansvarForBerøvelse true s = .ja := by
  simp [ansvarForBerøvelse, (Rettigheter.utenHjemmel s h).1, Rettigheter.motsatt]

theorem lovligBerøvelseGirIkkeAnsvar (s : Rettigheter.Opplysninger)
    (h : Rettigheter.prøv s Rettigheter.frihet = .ja) : ansvarForBerøvelse true s = .nei := by
  simp [ansvarForBerøvelse, h, Rettigheter.motsatt]

/-! ## § 98 første ledd. Likhet for loven -/

/-- Om en regel anvendes likt overfor hver person, vurderes utenfra. -/
structure LikhetForLoven (Person : Type) where
  likAnvendt : Person → Prop

/-! ## § 100. Ytringsfrihet og innsyn -/

/-- § 100 andre ledd. Begge vurderingene gis inn utenfra. Vi leser «bør» om
    lovkravet som et krav i denne delmodellen. -/
structure Ytringsansvar where
  forsvarligMotBegrunnelsene : Prop
  foreskrevetILov : Prop

def ansvarTillatt (y : Ytringsansvar) : Prop :=
  y.forsvarligMotBegrunnelsene ∧ y.foreskrevetILov

theorem ansvarKreverLov (y : Ytringsansvar) (h : ¬y.foreskrevetILov) : ¬ansvarTillatt y :=
  fun a => h a.2

theorem forsvarlighetAleneIkkeNok : ¬ansvarTillatt ⟨True, False⟩ := fun a => a.2

/-- § 100 femte ledd. Områdene for innsyn og retten til å følge forhandlinger. -/
inductive Innsynsområde where
  | statensDokumenter | kommunaleDokumenter | rettsmøter | folkevalgteOrganer
  deriving DecidableEq, Repr

/-- Innsyn er utgangspunktet på alle fire områder. En begrensning oppgis som
    paret (personvern, annen tungtveiende grunn) og prøves med
    `Rettigheter.inngrepsvilkår`. Et uavklart lovkrav gir uavklart innsyn. -/
def innsynsrett (_område : Innsynsområde) (begrensning : Option (Bool × Bool))
    (hjemmel : Rettigheter.Svar) : Rettigheter.Svar :=
  match begrensning with
  | none => .ja
  | some (personvern, annet) =>
    Rettigheter.motsatt (Rettigheter.inngrepsvilkår (.innsyn personvern annet) hjemmel)

theorem innsynSomUtgangspunkt (o : Innsynsområde) (h : Rettigheter.Svar) :
    innsynsrett o none h = .ja := rfl

/-- En begrensning uten angitt grunn, eller uten lovgrunnlag, fjerner ikke innsynet. -/
theorem begrensningKreverGrunnOgLov (o : Innsynsområde) (h : Rettigheter.Svar) (p a : Bool) :
    innsynsrett o (some (false, false)) h = .ja ∧ innsynsrett o (some (p, a)) .nei = .ja := by
  constructor
  · simp [innsynsrett, Rettigheter.inngrepsvilkår, Rettigheter.særvilkår, Rettigheter.motsatt]
  · simp [innsynsrett, Rettigheter.særvilkårErIkkeHjemmel, Rettigheter.motsatt]

/-! ## § 102 første ledd. Privatliv -/

/-- Et inngrep i ett av vernegodene. Om respekten er ivaretatt, vurderes utenfra. -/
structure Privatlivsinngrep where
  gode : Vern.Vernegode
  respektIvaretatt : Prop

/-! ## § 104. Barn -/

/-- Barnets egne vern etter § 104. Vurderingene gis inn utenfra. -/
structure Barnevern where
  menneskeverdRespektert : Prop
  integritetVernet : Prop

/-! ## § 109. Grunnleggende opplæring -/

theorem grunnleggendeOpplæringForBarn (barn : Bool) :
    Vern.rettTilGrunnleggendeOpplæring barn = true ↔ barn = true := by
  cases barn <;> decide

/-! ## § 114. Embeter -/

theorem fødtIRiketAvNorske (n s : Bool) (år : Nat) :
    Riket.embetskrav .ordinærtEmbete n s true false false år = (n && s) := by
  cases n <;> cases s <;> simp [Riket.embetskrav]

theorem fødtUtenlandsAvNorske (n s : Bool) (år : Nat) :
    Riket.embetskrav .ordinærtEmbete n s false true false år = (n && s) := by
  cases n <;> cases s <;> simp [Riket.embetskrav]

theorem naturalisertAvStortinget (n s : Bool) (år : Nat) :
    Riket.embetskrav .ordinærtEmbete n s false false true år = (n && s) := by
  cases n <;> cases s <;> simp [Riket.embetskrav]

/-! ## § 115. Oppmøte -/

/-- § 115 første ledd andre punktum. Minst to tredjedeler av medlemmene må være til stede. -/
theorem oppmøte115 (m j : Nat) (h : Riket.tallkrav115 m j) : 113 ≤ m :=
  (oppmøtegrense m).mp h.2.2.1

/-! ## § 120 a. Sentralbanken -/

def erSentralbank (b : Riket.Bank) : Bool := b == Riket.sentralbank

theorem bareNorgesBank (b : Riket.Bank) : erSentralbank b = true ↔ b = .norgesBank := by
  cases b <;> decide

/-! ## § 121. Tidsfrister for grunnlovsforslag -/

theorem forslagInnenTreStorting (f v : Tidspunkt) (h : tidskrav f v) :
    1 ≤ f.storting ∧ f.storting ≤ 3 := h.1

theorem vedtakEtterNesteValg (f v : Tidspunkt) (h : tidskrav f v) :
    v.valgperiode = f.valgperiode + 1 ∧ 1 ≤ v.storting ∧ v.storting ≤ 3 :=
  ⟨h.2.2, h.2.1⟩

end Grunnloven.PunktumDEF
