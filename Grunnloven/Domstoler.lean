import Std

/-!
# Domstolene: §§ 86–91 (delvis modell)

Kilde: `kilder/grunnloven_lovdata.html`. Modellen tar med de presise reglene om
Riksretten, de alminnelige domstolene, Høyesterett, prøvingsrett og dommervern.
Domstolloven, riksrettergangsloven og tvisteloven er ikke modellert.

Navnebruk: `plikt…` er en plikt. `kan…`, `gyldig…` og `grunnlovenForbyr…` beskriver
hva delmodellen prøver. `none` betyr at prøven ikke avgjør spørsmålet.
-/

namespace Grunnloven.Domstoler

/-! ## § 86. Riksretten -/

inductive Tiltalt where
  | statsråd | høyesterettsdommer | stortingsrepresentant | annen
  deriving DecidableEq, Repr

/-- Riksretten dømmer i saker Stortinget anlegger mot medlemmer av statsrådet,
    Høyesterett eller Stortinget, for straffbart eller annet rettsstridig forhold
    ved brudd på konstitusjonelle plikter. -/
def riksrettssak (t : Tiltalt) (anlagtAvStortinget rettsstridig bruddPåKonstitusjonellPlikt : Bool) : Bool :=
  t != .annen && anlagtAvStortinget && rettsstridig && bruddPåKonstitusjonellPlikt

theorem bareStortingetAnlegger (t : Tiltalt) (r b : Bool) : riksrettssak t false r b = false := by
  cases t <;> rfl

theorem utenforKretsen (a r b : Bool) : riksrettssak .annen a r b = false := rfl

/-- Første og siste instans: ingen anke fra Riksretten. -/
def riksrettsdomKanAnkes : Bool := false

/-- En lovfestet foreldelsesfrist er grunnlovsmessig bare hvis den er minst 15 år. -/
def gyldigForeldelsesfrist (år : Nat) : Bool := decide (15 ≤ år)

theorem fristMonoton (a b : Nat) (h : a ≤ b) :
    gyldigForeldelsesfrist a = true → gyldigForeldelsesfrist b = true := by
  simp [gyldigForeldelsesfrist]; omega

example : gyldigForeldelsesfrist 10 = false := rfl

/-- En høyesterettsdommer med embetsalder (år i embetet). -/
structure Dommer where
  navn : String
  embetsalder : Nat
  fastUtnevnt : Bool
  justitiarius : Bool
  deriving DecidableEq, Repr

/-- Tolkning av «de 5 etter embetsalder eldste … deriblant justitiarius»: justitiarius
    sitter alltid, og de øvrige fast utnevnte fyller opp etter embetsalder.
    Lik embetsalder avgjøres ikke av Grunnloven; her beholdes listerekkefølgen. -/
def høyesterettsmedlemmer (hr : List Dommer) : List Dommer :=
  let faste := hr.filter (·.fastUtnevnt)
  let just := faste.filter (·.justitiarius)
  let andre := (faste.filter (!·.justitiarius)).mergeSort (fun a b => decide (b.embetsalder ≤ a.embetsalder))
  (just ++ andre).take 5

theorem høyestFem (hr : List Dommer) : (høyesterettsmedlemmer hr).length ≤ 5 := by
  simp only [høyesterettsmedlemmer, List.length_take]
  exact Nat.min_le_left _ _

theorem bareFaste (hr : List Dommer) (d : Dommer) (h : d ∈ høyesterettsmedlemmer hr) :
    d.fastUtnevnt = true := by
  simp only [høyesterettsmedlemmer] at h
  have h' := List.mem_of_mem_take h
  rcases List.mem_append.mp h' with h1 | h1
  · exact (List.mem_filter.mp (List.mem_filter.mp h1).1).2
  · exact (List.mem_filter.mp (List.mem_filter.mp ((List.mem_mergeSort).mp h1)).1).2

/-- Medlemmer valgt av Stortinget (seks) og fra Høyesterett (fem). -/
def antallValgte : Nat := 6
def antallFraHøyesterett : Nat := 5

theorem elleveDommere : antallValgte + antallFraHøyesterett = 11 := rfl

/-- Et medlem av statsrådet eller Stortinget kan ikke velges til Riksretten. -/
def kanVelgesTilRiksretten (statsrådsmedlem stortingsmedlem : Bool) : Bool :=
  !statsrådsmedlem && !stortingsmedlem

/-- § 86 fjerde ledd. Grunnlaget ved sakens start, før eventuell fratreden. -/
inductive Sete where
  | valgt (harTattSete : Bool)
  | fraHøyesterett (medlemAvRiksretten : Bool)

/-- Bare videreføring i samme sak. Et nei avgjør ikke medlemskap i andre saker. -/
def sitterIRiksretten (sete : Sete) (sakAvsluttet _periodeUtløpt _fratrådtHøyesterett : Bool) : Bool :=
  match sete with
  | .valgt tattSete => tattSete && !sakAvsluttet
  | .fraHøyesterett medlem => medlem && !sakAvsluttet

theorem fratredenUtenBetydning (s : Sete) (a p f p' f' : Bool) :
    sitterIRiksretten s a p f = sitterIRiksretten s a p' f' := rfl

def valgperiodeRiksretten : Nat := 6

/-! ## § 87. De alminnelige domstolene -/

inductive Domstol where
  | høyesterett | lagmannsrett | tingrett
  deriving DecidableEq, Repr

inductive Sak where
  | sivil | straff
  deriving DecidableEq, Repr

/-- Begge sakstyper hører til alle tre domstolstypene. Om en bestemt
    domstol skal behandle en konkret sak, ligger utenfor modellen. -/
def behandler (_d : Domstol) (_s : Sak) : Bool := true

/-! ## § 88. Høyesterett -/

/-- § 88 tredje ledd gjelder anke over en dom, ikke tilgang til Høyesterett. -/
def domKanAnkes : Domstol → Option Bool
  | .høyesterett => some false
  | _ => none

theorem ingenAnkeOverHøyesterettsdom : domKanAnkes .høyesterett = some false := rfl

/-- En justitiarius og minst 4, høyst 21, andre medlemmer. -/
def gyldigStørrelse (justitiarier andre : Nat) : Bool :=
  justitiarier == 1 && decide (4 ≤ andre ∧ andre ≤ 21)

theorem størrelsesspenn (j a : Nat) (h : gyldigStørrelse j a = true) :
    5 ≤ j + a ∧ j + a ≤ 22 := by
  simp [gyldigStørrelse] at h; omega

example : gyldigStørrelse 1 19 = true := rfl
example : gyldigStørrelse 1 3 = false := rfl
example : gyldigStørrelse 2 19 = false := rfl

/-- Nedre aldersgrense for utnevnelse til Høyesterett. -/
def oppfyllerAlderskrav (alder : Nat) : Bool := decide (30 ≤ alder)

/-! ## § 89. Prøvingsrett -/

/-- Hva som prøves: en lovbestemmelse, eller en annen offentlig myndighetsbeslutning. -/
inductive Norm where
  | lovbestemmelse | annenBeslutning
  deriving DecidableEq, Repr

inductive Målestokk where
  | grunnloven | lovene
  deriving DecidableEq, Repr

/-- Lover prøves mot Grunnloven; andre beslutninger mot Grunnloven og lovene. -/
def målestokker : Norm → List Målestokk
  | .lovbestemmelse => [.grunnloven]
  | .annenBeslutning => [.grunnloven, .lovene]

/-- Retten og plikten til prøving gjelder i saker som er reist for domstolene.
    Abstrakt prøving utenfor en sak hjemles ikke av § 89. -/
def pliktTilPrøving (sakForDomstolene : Bool) : Bool := sakForDomstolene

/-- Bare hindringer etter § 89 prøves her. Motstrid mellom to lover
    må vurderes separat etter øvrige rettskilderegler. -/
def kanAnvendes (n : Norm) (stridMotGrunnloven stridMotLov : Bool) : Bool :=
  match n with
  | .lovbestemmelse => !stridMotGrunnloven
  | .annenBeslutning => !stridMotGrunnloven && !stridMotLov

theorem lovPrøvesHerMotGrunnloven (s l l' : Bool) :
    kanAnvendes .lovbestemmelse s l = kanAnvendes .lovbestemmelse s l' := rfl

theorem grunnlovenGårForan (n : Norm) (l : Bool) : kanAnvendes n true l = false := by
  cases n <;> rfl

theorem målestokkSamsvar (n : Norm) (s l : Bool) :
    kanAnvendes n s l = !((s && (målestokker n).contains .grunnloven) ||
                          (l && (målestokker n).contains .lovene)) := by
  cases n <;> cases s <;> cases l <;> rfl

theorem ingenAbstraktPrøving : pliktTilPrøving false = false := rfl

/-! ## §§ 90–91. Utnevnelse, dommervern og domstoladministrasjon -/

/-- § 90 første punktum. Lovens nærmere regler prøves ikke. -/
def utnevnelseskrav (avKongen etterInnstillingFraUavhengigRåd : Bool) : Bool :=
  avKongen && etterInnstillingFraUavhengigRåd

/-- Tre nødvendige vilkår fra §§ 88 og 90 for samme utnevnelse. -/
def kravTilHøyesterettsutnevnelse (alder : Nat) (avKongen etterInnstilling : Bool) : Bool :=
  oppfyllerAlderskrav alder && utnevnelseskrav avKongen etterInnstilling

theorem alderErIkkeNok (alder : Nat) (h : oppfyllerAlderskrav alder = true) :
    kravTilHøyesterettsutnevnelse alder true true = true ∧
    kravTilHøyesterettsutnevnelse alder true false = false := by
  simp [kravTilHøyesterettsutnevnelse, utnevnelseskrav, h]

/-- Før fylte 70 forbyr Grunnloven avsetting uten dom. Etter 70 gir § 90 ikke vern,
    men det betyr ikke at avsetting er tillatt. -/
def grunnlovenForbyrAvsetting (alder : Nat) (etterDom : Bool) : Bool :=
  decide (alder < 70) && !etterDom

/-- Begge vern forutsetter en dommer omfattet av § 90. Uavklart vilje må
    avklares utenfor modellen før forflytning prøves. -/
def forflytningForbudtEtter90 (alder : Nat) (motSinVilje : Bool) : Bool :=
  decide (alder < 70) && motSinVilje

theorem domFjernerForbudet (a : Nat) : grunnlovenForbyrAvsetting a true = false := by
  simp [grunnlovenForbyrAvsetting]

theorem vernTil70 (a : Nat) (h : a < 70) :
    grunnlovenForbyrAvsetting a false = true ∧ forflytningForbudtEtter90 a true = true := by
  simp [grunnlovenForbyrAvsetting, forflytningForbudtEtter90, h]

example : grunnlovenForbyrAvsetting 70 false = false := rfl

/-- § 91. Vi prøver statens sikringsplikt bare for typene i § 87. -/
def uavhengigAdministrasjon (sikret : Domstol → Prop) : Prop :=
  ∀ d, sikret d

theorem treDomstolstyper (sikret : Domstol → Prop) :
    uavhengigAdministrasjon sikret ↔
      sikret .høyesterett ∧ sikret .lagmannsrett ∧ sikret .tingrett := by
  constructor
  · exact fun h => ⟨h _, h _, h _⟩
  · rintro ⟨h, l, t⟩ d
    cases d <;> assumption

theorem omfatterOgsåTingrettene (sikret : Domstol → Prop)
    (h : uavhengigAdministrasjon sikret) : sikret .tingrett := h .tingrett

end Grunnloven.Domstoler
