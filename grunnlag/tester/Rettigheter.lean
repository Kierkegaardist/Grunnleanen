import Grunnloven
open Grunnloven.Rettigheter

-- § 92. Kolonnene viser ingen av delene, bare respekt, bare sikring og begge.
private def pliktrad (grunnlov traktat : Bool) : List Bool :=
  [(false, false), (true, false), (false, true), (true, true)].map fun (r, s) =>
    @decide (myndighetsplikt grunnlov traktat r s) (by unfold myndighetsplikt; infer_instance)

#guard pliktrad true  false == [false, false, false, true]
#guard pliktrad false true  == [false, false, false, true]
#guard pliktrad true  true  == [false, false, false, true]
#guard pliktrad false false == [true, true, true, true]

-- § 93. Bare forekomst av tortur og tiltak mot tortur varierer.
private def torturvern (forekomst tiltak : Prop) : Prop :=
  vern93 (fun h => h = .tortur ∧ forekomst)
    (fun h => h = .tortur → tiltak) True True

example : torturvern False True :=
  ⟨fun _ h => h.2, trivial, trivial, fun _ _ _ => trivial⟩

example : ¬torturvern False False :=
  fun v => (vernKreverTiltak _ _ _ _ v).2 rfl

example : ¬torturvern True True :=
  forbudUavhengigAvTiltak _ _ _ _ .tortur ⟨rfl, trivial⟩

example : ¬torturvern True False :=
  forbudUavhengigAvTiltak _ _ _ _ .tortur ⟨rfl, trivial⟩

-- §§ 94 og 113. Fremgangsmåte, nødvendighet og forholdsmessighet er oppfylt.
private def frihetsrad (hjemmel : Svar) : List Svar :=
  [Svar.ja, .nei, .ukjent].map fun kontroll =>
    prøv (fun
      | .hjemmel => hjemmel
      | .prøving => kontroll
      | _ => .ja) frihet

#guard frihetsrad .ja  == [.ja, .nei, .ukjent]
#guard frihetsrad .nei == [.nei, .nei, .nei]

-- § 95. Kolonnene gjelder tungtveiende allmenne interesser.
private def lukkingsrad (privatliv upartisk : Svar) : List Svar :=
  [Svar.ja, .nei, .ukjent].map fun allment =>
    prøv (fun
      | .privatliv => privatliv
      | .allment => allment
      | .upartisk => upartisk
      | _ => .ja) lukking

#guard lukkingsrad .ja     .ja  == [.ja, .ja, .ja]
#guard lukkingsrad .nei    .ja  == [.ja, .nei, .ukjent]
#guard lukkingsrad .ukjent .ja  == [.ja, .ukjent, .ukjent]
#guard lukkingsrad .ja     .nei == [.nei, .nei, .nei]

-- § 96. Dom med lovgrunnlag, ingen straff. De to siste svarene følger tabellen i spørsmål 47.
example : ¬straffekrav True True False False False := domErIkkeBevispremiss
example : straffekrav True True False False True := by simp [straffekrav]
example : straffekrav True True False True False := by simp [straffekrav]
example : straffekrav True True False True True := by simp [straffekrav]

-- § 96 tredje ledd. Kolonnene viser ingen tilknytning, bare bruk, bare utbytte og begge.
private def avståelsesrad (fast samlet : Bool) : List Bool :=
  [(false, false), (true, false), (false, true), (true, true)].map fun (bruk, utbytte) =>
    avståelseForbudt fast samlet bruk utbytte

#guard avståelsesrad false false == [false, false, false, false]
#guard avståelsesrad true  false == [true,  false, false, false]
#guard avståelsesrad false true  == [true,  false, false, false]
#guard avståelsesrad true  true  == [true,  false, false, false]

private def vurdering (sakReist : Bool) (svar : Svar) :=
  prøvingVedTilbakevirkning sakReist fun f =>
    if f = .tilbakevirkning then svar else .ukjent

#guard vurdering false .ja     == (false, Svar.nei)
#guard vurdering false .nei    == (false, Svar.ja)
#guard vurdering false .ukjent == (false, Svar.ukjent)
#guard vurdering true .ja      == (true, Svar.nei)
#guard vurdering true .nei     == (true, Svar.ja)
#guard vurdering true .ukjent  == (true, Svar.ukjent)

-- § 98 andre ledd. Hver rad i spørsmål 49 prøves med og uten forskjellsbehandling.
example : ¬likebehandling True False False := by simp [likebehandling]
example : likebehandling False False False := utenForskjell _ _

example : ¬likebehandling True False True := by simp [likebehandling]
example : likebehandling False False True := utenForskjell _ _

example : ¬likebehandling True True False := saklighetIkkeNok
example : likebehandling False True False := utenForskjell _ _

example : likebehandling True True True := by simp [likebehandling]
example : likebehandling False True True := utenForskjell _ _

-- § 100 og § 113. Samme fire ja i begge radene i spørsmål 50.
private def ytringsrad (nødvendig : Bool) : Svar × Svar :=
  let s : Opplysninger := fun _ => .ja
  (prøv s ytring, inngrepsvilkår (.forebyggende nødvendig) (s .hjemmel))

#guard ytringsrad false == (Svar.ja, Svar.nei)
#guard ytringsrad true  == (Svar.ja, Svar.ja)

-- § 101. Samme utmelding i begge radene i spørsmål 51.
open Grunnloven.Vern in
private def utmeldingsrad (fredelig : Bool) :=
  (inngrepEtter101 (omfattetForening .meldeSegUt .fagforening),
   inngrepEtter101 (omfattetForsamling fredelig))

example : utmeldingsrad true = (some .åpent, some .åpent) := rfl
example : utmeldingsrad false = (some .åpent, none) := rfl

-- § 102. Begge radene i spørsmål 52 gjelder husransakelse i et hjem.
open Grunnloven.Vern in
private def ransakingsrad (kriminelt : Bool) :=
  (husransakelseTillatt kriminelt, rettTilRespekt .hjem)

example : ransakingsrad false = (.nei, true) := rfl
example : ransakingsrad true = (.åpent, true) := rfl

-- §§ 100, 102 og 113. Spørsmål 53 har fast lovhjemmel i begge kolonner.
open Grunnloven.Vern in
private def brevrad (respekt : Grunnloven.Rettigheter.Svar) :=
  (brevvilkår true .ja respekt, brevvilkår false .ja respekt)

example : brevrad .ja = (.ja, .nei) := rfl
example : brevrad .nei = (.nei, .nei) := rfl
example : brevrad .ukjent = (.ukjent, .nei) := rfl

-- § 104. I spørsmål 54 varierer bare opplysningene om barnets mening.
open Grunnloven.Vern in
private def høringsrad (vekt : Option Grunnloven.Vern.Svar) :=
  vurder104 ⟨true, true, true, vekt, true⟩

example : høringsrad (some .nei) = .nei := rfl
example : høringsrad (some .ja) = .åpent := rfl
example : høringsrad none = .åpent := rfl
example : høringsrad (some .åpent) = .åpent := rfl

-- § 105. Alle tre radene i spørsmål 55 gjelder begge typer eiendom.
open Grunnloven.Vern in
example (eiendom : Eiendom) :
    let a : Avståelse := ⟨eiendom, true, true, 100⟩
    oppfylt105 a ⟨99, 0⟩ = some false ∧
    oppfylt105 a ⟨99, 1⟩ = some false ∧
    oppfylt105 a ⟨100, 0⟩ = some true := by
  cases eiendom <;> decide

-- § 106. I spørsmål 56 er effektiv rettsforfølgelse eneste aktuelle grunn.
open Grunnloven.Vern in
private def utreiserad (nødvendig : Grunnloven.Vern.Svar) :=
  let grunn := Utreisegrunn.effektivRettsforfølgelse
  (unntakForUtreise grunn nødvendig, nektUtreiseTillatt grunn nødvendig)

example : utreiserad .nei = (.nei, .nei) := rfl
example : utreiserad .åpent = (.åpent, .åpent) := rfl
example : utreiserad .ja = (.ja, .åpent) := rfl

-- § 108. I spørsmål 57 varierer bare tilrettelegging for å utvikle samfunnslivet.
open Grunnloven.Vern in
private def tilrettelagt108 (utvikleSamfunnslivet : Prop) : SamiskOmråde → Formål108 → Prop
  | .samfunnsliv, .utvikle => utvikleSamfunnslivet
  | _, _ => True

open Grunnloven.Vern in
example : ¬dekker108 (tilrettelagt108 False) := by
  intro h
  exact h .samfunnsliv .utvikle

open Grunnloven.Vern in
example : dekker108 (tilrettelagt108 True) := by
  intro område formål
  cases område <;> cases formål <;> trivial

-- § 109 første ledd. I spørsmål 58 gjelder oppføringen for enhver i begge rader.
open Grunnloven.Vern in
example :
    (⟨109, .rettighet, .enhver⟩ : Norm) ∈ normer ∧
    (⟨109, .rettighet, .barn⟩ : Norm) ∈ normer ∧
    rettTilGrunnleggendeOpplæring true = true := by decide

open Grunnloven.Vern in
example :
    (⟨109, .rettighet, .enhver⟩ : Norm) ∈ normer ∧
    rettTilGrunnleggendeOpplæring false = false := utdannelseOgsåForVoksne

-- § 109 annet ledd. I spørsmål 59 varierer bare bostedskoden.
open Grunnloven.Vern in
private def søker109 (kode : Nat) : Søker
  | .karakterer => 4
  | .opptaksprøve => 3
  | .bosted => kode
  | _ => 0

open Grunnloven.Vern in
example :
    likeKvalifisert (søker109 0) (søker109 1) ∧
    summeregel.poeng (søker109 0) = 7 ∧ summeregel.poeng (søker109 1) = 7 ∧
    oppfyllerBostedskrav (søker109 0) ∧ ¬oppfyllerBostedskrav (søker109 1) ∧
    søker109 0 .karakterer + søker109 0 .bosted = 4 ∧
    søker109 1 .karakterer + søker109 1 .bosted = 5 := by
  constructor
  · intro k hk
    cases k <;> simp_all [kvalifikasjon, søker109]
  · simp [summeregel, oppfyllerBostedskrav, søker109]

-- § 110 første ledd. I spørsmål 60 varierer bare evnen til selvforsørgelse.
open Grunnloven.Vern in
private def person110 (kanSørgeSelv : Bool) : Livsopphold :=
  { arbeidsdyktig := true, lagtTilRette := true, harBestemtJobb := false, kanSørgeSelv }

open Grunnloven.Vern in
example :
    oppfyltForPerson (person110 false) ∧
    rettTilStøtte (person110 false).kanSørgeSelv = true ∧
    oppfyltForPerson (person110 true) ∧
    rettTilStøtte (person110 true).kanSørgeSelv = false := by
  simp [oppfyltForPerson, person110, rettTilStøtte]

-- § 110 annet ledd. Spørsmål 61 prøver også oppslag med ombyttede roller.
open Grunnloven.Vern in
example :
    (⟨110, .rettighet, .ansatte⟩ : Norm) ∈ normer ∧
    (⟨110, .plikt, .lovgiver⟩ : Norm) ∈ normer :=
  medbestemmelseVedLov

open Grunnloven.Vern in
example :
    (⟨110, .plikt, .ansatte⟩ : Norm) ∉ normer ∧
    (⟨110, .rettighet, .lovgiver⟩ : Norm) ∉ normer := by decide

-- § 112 første ledd. I spørsmål 62 endres bare hensynet til etterslekten.
open Grunnloven.Vern in
example :
    vurder112 ⟨true, true, false⟩ = .nei ∧
    vurder112 ⟨true, true, true⟩ = .åpent ∧
    ¬miljøvilkår False True True :=
  ⟨utenEtterslektenBrudd true true, helseKanSvikte⟩

-- § 112 annet ledd. Hver rad i spørsmål 63 prøver begge emnene.
open Grunnloven.Vern in
example :
    rettTilKunnskap .tilstand (some .planlagt) = .ja ∧
    rettTilKunnskap .virkninger (some .planlagt) = .ja ∧
    rettTilKunnskap .tilstand (some .iverksatt) = .ja ∧
    rettTilKunnskap .virkninger (some .iverksatt) = .ja ∧
    rettTilKunnskap .tilstand none = .ja ∧
    rettTilKunnskap .virkninger none = .åpent :=
  ⟨rfl, kunnskapFørOgEtter .planlagt, rfl, kunnskapFørOgEtter .iverksatt, utenAngittFase⟩

-- § 112 tredje ledd. Registeroppføringen og de fire radene i spørsmål 64.
open Grunnloven.Vern in
example :
    (⟨112, .plikt, .statensMyndigheter⟩ : Norm) ∈ normer ∧
    ¬oppfyltTiltaksplikt False False ∧
    ¬oppfyltTiltaksplikt False True ∧
    ¬oppfyltTiltaksplikt True False ∧
    oppfyltTiltaksplikt True True :=
  ⟨tiltaksplikt, fun h => h.1, fun h => h.1, iverksettingAleneIkkeNok, ⟨trivial, trivial⟩⟩

-- § 113. Kolonnene i spørsmål 65 gjelder inngrep og adressat.
private def virkeområderad (myndighet : Bool) : List (Option Svar) :=
  [(false, false), (false, true), (true, false), (true, true)].map fun (i, e) =>
    vurder113 myndighet i e (fun _ => .ukjent)

#guard virkeområderad false == [none, none, none, none]
#guard virkeområderad true  == [none, none, none, some .ukjent]

private def innenfor113 (hjemmel : Svar) : Option Svar :=
  vurder113 true true true (fun | .hjemmel => hjemmel | _ => .ukjent)

#guard innenfor113 .ja == some .ja
#guard innenfor113 .nei == some .nei

def kombinasjoner : List Felt → List Opplysninger
  | [] => [fun _ => .ukjent]
  | f :: fs => [Svar.ja, .nei, .ukjent].flatMap fun svar =>
      (kombinasjoner fs).map fun s felt => if felt = f then svar else s felt

def hovedprøve (krav : Krav) (felt : List Felt) : IO Unit := do
  for s in kombinasjoner felt do
    IO.println (match prøv s krav with
      | .ja => "oppfylt"
      | .nei => "mangler"
      | .ukjent => "uavklart")

def main : IO Unit := do
  hovedprøve frihet [.hjemmel, .fremgang, .nødvendig, .forholdsmessig, .prøving]
  hovedprøve lukking [.uavhengig, .upartisk, .rimeligTid, .rettferdig, .privatliv, .allment]
  hovedprøve ytring [.hjemmel, .klar, .tungtveiende, .forsvarlig]
  hovedprøve tilbakevirkning [.tilbakevirkning]
