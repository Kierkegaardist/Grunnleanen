import Grunnloven.Valgoppgjor
import Grunnloven.Dommervalg
import Grunnloven.Riksrettsvern
import Grunnloven.Lovgang
import Grunnloven.Rettigheter
import Grunnloven.Tolkningsprofiler

/-!
# Lovlaget under Grunnloven (milepæl 5)

Grunnloven overlater gjennomføring og nærmere regler til vanlig lov på en rekke
områder (28 punktum er registrert med status `lov` i `kilder/punktum_dekning.json`).
Denne modulen innfører fem eksplisitte Lean-typeklasser/grensesnitt for
hovedlovene under Grunnloven:

1. `Valglov` (§§ 50, 51, 55, 56, 57, 59)
2. `Domstollov` (§§ 88, 89, 90, 91)
3. `Forretningsorden` (Stortingets forretningsorden, §§ 72–84)
4. `Riksrettslov` (riksrettergangsloven, § 86)
5. `Menneskerettslov` (§ 92)

For hvert grensesnitt defineres de grunnlovsmessige kravene som både et
predikat (`Prop`) og en beregnbar kontroll (`Bool`) med ekvivalensbevis,
sammen med konkrete lovinstanser (gjeldende ordning og hypotetiske varianter)
og broteoremer mot eksisterende moduler.

Til slutt modelleres sju konkrete grunnlovsforslag (`Grunnlovsforslag`) slik
at Lean kan prøve om et grunnlovsforslag rokker ved forutsetningene til en
eksisterende lovinstans (`ForslagEffekt`).

Modellen avgjør ikke gjeldende lovtolkning, men viser hva som følger når en
lovinstans og en grunnlovslesning holdes fast.
-/

namespace Grunnloven.Lovlag

open Grunnloven.Valg Grunnloven.Valgoppgjor Grunnloven.Domstoler
open Grunnloven.Fullmakter Grunnloven.Prins Grunnloven.Rettigheter

/-! ## 1. Valgloven (§§ 50, 51, 55, 56, 57, 59) -/

/-- Typeklasse/grensesnitt for en norsk valglov under Grunnloven §§ 50–59. -/
class Valglov where
  navn : String
  /-- Stemmerettsalder fastsatt eller forutsatt av loven (§ 50). -/
  stemmerettsalder : Nat
  /-- Om føring av og innføring i manntall er regulert ved lov (§ 51). -/
  manntallVedLov : Bool
  /-- Om valgets fremgangsmåte er regulert ved lov (§ 55). -/
  fremgangsmåteVedLov : Bool
  /-- Om det gjelder særskilte lovvilkår for utenlandsbosatte (§ 50). -/
  harUtenlandsregler : Bool
  /-- Samlet antall mandater som loven fordeler (§ 57). -/
  totaltAntallMandater : Nat
  /-- Antall valgdistrikter loven deler riket i (§ 57). -/
  antallValgdistrikter : Nat
  /-- Antall utjevningsmandater loven deler ut (§ 59). -/
  utjevningsmandater : Nat
  /-- Sperregrense i hele prosent for utjevningsmandater (§ 59 fjerde ledd). -/
  sperregrenseProsent : Nat
  /-- Om loven krever listeforslag i alle valgdistrikter for utjevning (§ 59). -/
  kreverAlleDistrikter : Bool
  /-- Om loven har en reserveregel som tildeler utjevningsmandater til partier
      under sperregrensen eller uten liste i alle distrikter når ingen kvalifiserer. -/
  reserveregelUtjevningUtenSperre : Bool
  deriving DecidableEq, Repr

/-- Grunnlovens krav til en valglov (gjeldende Grunnlov 2026). -/
structure ValglovKrav (L : Valglov) : Prop where
  alder50 : L.stemmerettsalder = 18
  manntall51 : L.manntallVedLov = true
  fremgangsmåte55 : L.fremgangsmåteVedLov = true
  mandater57 : L.totaltAntallMandater = 169
  distrikter57 : L.antallValgdistrikter = 19
  utjevning59 : L.utjevningsmandater = 19
  sperregrense59 : L.sperregrenseProsent = 4
  alleDistrikter59 : L.kreverAlleDistrikter = true
  ingenGrunnlovsstridigReserve59 : L.reserveregelUtjevningUtenSperre = false

/-- Beregnbar grunnlovskontroll for en `Valglov`-instans. -/
def prøvValglov (L : Valglov) : Bool :=
  decide (L.stemmerettsalder = 18) &&
  L.manntallVedLov &&
  L.fremgangsmåteVedLov &&
  decide (L.totaltAntallMandater = 169) &&
  decide (L.antallValgdistrikter = 19) &&
  decide (L.utjevningsmandater = 19) &&
  decide (L.sperregrenseProsent = 4) &&
  L.kreverAlleDistrikter &&
  !L.reserveregelUtjevningUtenSperre

theorem prøvValglov_iff (L : Valglov) : prøvValglov L = true ↔ ValglovKrav L := by
  constructor
  · intro h
    simp only [prøvValglov, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at h
    rcases h with ⟨⟨⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩, h8⟩, h9⟩
    exact ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9⟩
  · rintro ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9⟩
    simp [prøvValglov, h1, h2, h3, h4, h5, h6, h7, h8, h9]

/-- Gjeldende valglov (LOV-2023-06-16-62): oppfyller §§ 50–59, uten reserveregel
    som setter 4 %-grensen til side. -/
@[instance_reducible]
def valgloven2023 : Valglov where
  navn := "Valgloven (gjeldende 2023)"
  stemmerettsalder := 18
  manntallVedLov := true
  fremgangsmåteVedLov := true
  harUtenlandsregler := true
  totaltAntallMandater := 169
  antallValgdistrikter := 19
  utjevningsmandater := 19
  sperregrenseProsent := 4
  kreverAlleDistrikter := true
  reserveregelUtjevningUtenSperre := false

/-- Hypotetisk valglov som forsøker å løse funn 145 ved en lovfestet reserveregel
    som deler ut utjevningsmandatene uten 4 %-kravet når ingen kvalifiserer. -/
@[instance_reducible]
def valglovMedReserveregel : Valglov where
  navn := "Valglov med reserveregel uten 4 % (hypotetisk)"
  stemmerettsalder := 18
  manntallVedLov := true
  fremgangsmåteVedLov := true
  harUtenlandsregler := true
  totaltAntallMandater := 169
  antallValgdistrikter := 19
  utjevningsmandater := 19
  sperregrenseProsent := 4
  kreverAlleDistrikter := true
  reserveregelUtjevningUtenSperre := true

/-- Hypotetisk valglov med stemmerettsalder 16 år ved vanlig lov uten grunnlovsendring. -/
@[instance_reducible]
def valglovSenketAlder : Valglov where
  navn := "Valglov med 16-årsgrense (hypotetisk)"
  stemmerettsalder := 16
  manntallVedLov := true
  fremgangsmåteVedLov := true
  harUtenlandsregler := true
  totaltAntallMandater := 169
  antallValgdistrikter := 19
  utjevningsmandater := 19
  sperregrenseProsent := 4
  kreverAlleDistrikter := true
  reserveregelUtjevningUtenSperre := false

theorem valgloven2023_gyldig : ValglovKrav valgloven2023 :=
  (prøvValglov_iff valgloven2023).mp rfl

/-- Bro mot `Valg.manntallsregler` og `Valgoppgjor.ingenKvalifisererHeleValget`:
    En grunnlovsmessig valglov oppfyller manntallskravet i § 51, men kan ikke på
    eget grunnlag oppheve 4 %-kravet for å løse funn 145. -/
theorem valglovKrav_gir_manntall (L : Valglov) (h : ValglovKrav L) :
    Valg.manntallsregler L.manntallVedLov L.manntallVedLov = true := by
  simp [Valg.manntallsregler, h.manntall51]

theorem reserveregelBryterGrunnloven : ¬ValglovKrav valglovMedReserveregel := by
  intro h
  have := h.ingenGrunnlovsstridigReserve59
  contradiction

theorem senketAlderBryter50 : ¬ValglovKrav valglovSenketAlder := by
  intro h
  have := h.alder50
  contradiction

/-! ### 1b. Lovfestede oppgjørsregler prøvd strukturelt mot §§ 57 og 59

Feltet `reserveregelUtjevningUtenSperre` i `Valglov` er bare et flagg. Her
modelleres selve oppgjørsregelen i loven som en funksjon fra landsvalg til et
fullstendig valgoppgjør, og grunnlovsstriden utledes direkte av
`Valgoppgjor.GyldigValgoppgjør`, `Valgoppgjor.direkteSeter150`,
`Valgoppgjor.partiKvalifisert` og `Valgoppgjor.ingenKvalifisererHeleValget`,
i stedet for å følge av en antatt boolsk verdi. -/

/-- En lovfestet oppgjørsregel: loven gir enten et fullstendig valgoppgjør
    (`some f`) eller erklærer at oppgjøret ikke kan gjennomføres (`none`). -/
abbrev LovfestetOppgjørsregel := Landsvalg → Option KomplettFordeling

/-- En total reserveregel: loven gir alltid et valgoppgjør, uansett utfall. -/
abbrev TotalReserveregel := Landsvalg → KomplettFordeling

/-- En lovfestet oppgjørsregel oppfyller §§ 57 og 59 (sunnhetskrav) når hvert
    oppgjør den faktisk gir for et gyldig landsvalg, er et gyldig valgoppgjør.
    Merk at kravet prøver sunnhet, ikke fullstendighet (regelen `fun _ => none`
    oppfyller det vakuumt); hovedpoenget i funn 145 er nettopp at ingen regel kan
    være både sunn og gi et oppgjør når intet parti kvalifiserer. -/
def OppfyllerGrunnloven59 (r : Landsvalg → Option KomplettFordeling) : Prop :=
  ∀ v f, GyldigLandsvalg v → r v = some f → GyldigValgoppgjør v f

/-- § 59 tredje ledd: et oppgjør som gir et utjevningsmandat til et parti som
    ikke oppfyller sperregrensen og listekravene, er grunnlovsstridig. -/
theorem reserveregelUtenSperre_bryter_59 (v : Landsvalg) (f : KomplettFordeling) (p : Nat)
    (hp : some p ∈ f.utjevning) (hq : partiKvalifisert v p = false) :
    ¬GyldigValgoppgjør v f := by
  intro hf
  have := (hf.2.2.2.1 p hp).2
  rw [hq] at this
  exact Bool.false_ne_true this

/-- § 59 tredje ledd, første vilkår: utjevning til et uregistrert parti er
    grunnlovsstridig. -/
theorem uregistrertUtjevning_bryter_59 (v : Landsvalg) (f : KomplettFordeling) (p : Nat)
    (hp : some p ∈ f.utjevning) (hr : partiRegistrert v p = false) :
    ¬GyldigValgoppgjør v f :=
  reserveregelUtenSperre_bryter_59 v f p hp (by simp [partiKvalifisert, kvalifisert, hr])

/-- § 59 tredje ledd, andre vilkår: utjevning til et parti uten liste i alle
    19 valgdistrikter er grunnlovsstridig. -/
theorem ikkeAlleDistrikterUtjevning_bryter_59 (v : Landsvalg) (f : KomplettFordeling) (p : Nat)
    (hp : some p ∈ f.utjevning) (ha : partiIAlleDistrikter v p = false) :
    ¬GyldigValgoppgjør v f :=
  reserveregelUtenSperre_bryter_59 v f p hp (by simp [partiKvalifisert, kvalifisert, ha])

/-- § 59 tredje ledd, tredje vilkår: utjevning til et parti under 4 % av
    stemmene i hele riket er grunnlovsstridig. -/
theorem underSperreUtjevning_bryter_59 (v : Landsvalg) (f : KomplettFordeling) (p : Nat)
    (hp : some p ∈ f.utjevning) (hs : 25 * landsStemmer v p < totaltStemmer v) :
    ¬GyldigValgoppgjør v f := by
  apply reserveregelUtenSperre_bryter_59 v f p hp
  have : ¬(totaltStemmer v ≤ 25 * landsStemmer v p) := by omega
  simp [partiKvalifisert, kvalifisert, this]

/-- § 59 andre ledd: et gyldig landsvalg gir nøyaktig 150 direktemandater, så
    et oppgjør med et annet antall direktemandater er grunnlovsstridig. -/
theorem direkteUlik150_bryter_59 (v : Landsvalg) (hv : GyldigLandsvalg v) (f : KomplettFordeling)
    (hd : (f.direkte.map List.length).sum ≠ 150) : ¬GyldigValgoppgjør v f := by
  intro hf
  apply hd
  rw [hf.1]
  exact direkteSeter150 v hv

/-- § 59 første ledd: et oppgjør som ikke har nøyaktig 19 utjevningsmandater,
    er grunnlovsstridig. -/
theorem utjevningUlik19_bryter_59 (v : Landsvalg) (f : KomplettFordeling)
    (hl : f.utjevning.length ≠ 19) : ¬GyldigValgoppgjør v f :=
  fun hf => hl hf.2.1

/-- §§ 57 og 59: et oppgjør som lar ett av de 19 utjevningsmandatene stå
    ubesatt, er grunnlovsstridig. -/
theorem ledigUtjevningsmandat_bryter_59 (v : Landsvalg) (f : KomplettFordeling)
    (hx : ∃ x ∈ f.utjevning, x.isSome = false) : ¬GyldigValgoppgjør v f := by
  intro hf
  obtain ⟨x, hx, hn⟩ := hx
  have := hf.2.2.1 x hx
  rw [hn] at this
  exact Bool.false_ne_true this

/-- En reserveregel som gjør utjevningsmandatene om til direktemandater, eller
    som lar noen av dem stå ubesatt, er grunnlovsstridig: § 59 andre ledd
    låser direktemandatene til 150, og § 59 første ledd krever 19 besatte
    utjevningsmandater. -/
theorem omgjørUtjevningTilDirekte_bryter_59 (v : Landsvalg) (hv : GyldigLandsvalg v)
    (f : KomplettFordeling)
    (h : (f.direkte.map List.length).sum ≠ 150 ∨ f.utjevning.length ≠ 19 ∨
      ∃ x ∈ f.utjevning, x.isSome = false) :
    ¬GyldigValgoppgjør v f := by
  rcases h with hd | hl | hx
  · exact direkteUlik150_bryter_59 v hv f hd
  · exact utjevningUlik19_bryter_59 v f hl
  · exact ledigUtjevningsmandat_bryter_59 v f hx

/-- Særtilfellet der alle 19 utjevningsmandatene er gjort om til direktemandater
    (169 direktemandater i alt). -/
theorem omgjørUtjevningTilDirekte169_bryter_59 (v : Landsvalg) (hv : GyldigLandsvalg v)
    (f : KomplettFordeling) (hd : (f.direkte.map List.length).sum = 169) :
    ¬GyldigValgoppgjør v f :=
  omgjørUtjevningTilDirekte_bryter_59 v hv f (Or.inl (by omega))

/-- Funn 145 for lovgiver: når ingen parti kvalifiserer i et gyldig landsvalg,
    må enhver grunnlovsmessig oppgjørsregel svare `none`, og enhver total
    reserveregel gir et grunnlovsstridig oppgjør. -/
theorem ingenGrunnlovsmessigOppgjørsregelLøser145 (v : Landsvalg) (hv : GyldigLandsvalg v)
    (hIngen : ∀ i, i < v.partier.length → partiKvalifisert v i = false) :
    (∀ r : Landsvalg → Option KomplettFordeling, OppfyllerGrunnloven59 r → r v = none) ∧
    (∀ r : Landsvalg → KomplettFordeling, ¬GyldigValgoppgjør v (r v)) := by
  have hn := ingenKvalifisererHeleValget v hIngen
  refine ⟨fun r hr => ?_, fun r hg => hn ⟨r v, hg⟩⟩
  cases hrv : r v with
  | none => rfl
  | some f => exact absurd ⟨f, hr v f hv hrv⟩ hn

/-- Oppgjørsregelen i valgloven 2023 §§ 11-7 og 11-8: direktemandatene etter
    § 59 andre ledd og utjevningsmandatene etter § 59 femte ledd, eller `none`
    når ingen parti kvalifiserer (funn 145). -/
def valgloven2023Oppgjørsregel (v : Landsvalg) : Option KomplettFordeling :=
  if startAktive v = [] then none else some ⟨direkteFordeling v, fordelUtjevning v⟩

/-- Oppgjøret etter valgloven 2023 er gyldig når minst ett parti kvalifiserer. -/
theorem valgloven2023Oppgjør_gyldig (v : Landsvalg) (hv : GyldigLandsvalg v)
    (hne : startAktive v ≠ []) :
    GyldigValgoppgjør v ⟨direkteFordeling v, fordelUtjevning v⟩ := by
  have hk := (startIkkeTom hv).mp hne
  obtain ⟨hl, hs, hc⟩ := utjevningPerDistrikt v hv hk
  have hpos : ∀ p, some p ∈ fordelUtjevning v → 0 < utjevningskvote v p := by
    intro p hp
    rw [← hc p]
    exact List.count_pos_iff.mpr hp
  have hslutt : ∀ p, some p ∈ fordelUtjevning v → p ∈ sluttAktive v := by
    intro p hp
    by_cases hn : p ∈ sluttAktive v
    · exact hn
    have := hpos p hp
    rw [kvoteNullUtenfor v p hn] at this
    omega
  refine ⟨rfl, hl, hs, ?_, ?_, hc⟩
  · intro p hp
    have := iSluttKvalifisert v (hslutt p hp)
    exact ⟨(loddMem hv).mp this.2, this.1⟩
  · intro p hp
    exact (ingenOverrepresentertFårKvote v).1 p (hpos p hp)

/-- Valgloven 2023 sin oppgjørsregel oppfyller §§ 57 og 59. -/
theorem valgloven2023Oppgjørsregel_oppfyller_59 :
    OppfyllerGrunnloven59 valgloven2023Oppgjørsregel := by
  intro v f hv hr
  unfold valgloven2023Oppgjørsregel at hr
  split at hr
  · cases hr
  · rename_i hne
    cases hr
    exact valgloven2023Oppgjør_gyldig v hv hne

/-- Valgloven 2023 gir et oppgjør nøyaktig når minst ett parti kvalifiserer. -/
theorem valgloven2023Oppgjørsregel_lykkes_iff (v : Landsvalg) (hv : GyldigLandsvalg v) :
    (∃ f, valgloven2023Oppgjørsregel v = some f) ↔
      ∃ i, i < v.partier.length ∧ partiKvalifisert v i = true := by
  rw [← startIkkeTom hv]
  unfold valgloven2023Oppgjørsregel
  split <;> simp_all

/-- Når ingen parti kvalifiserer, svarer valgloven 2023 `none` (funn 145),
    utledet av `ingenGrunnlovsmessigOppgjørsregelLøser145`. -/
theorem valgloven2023Oppgjørsregel_ingen (v : Landsvalg) (hv : GyldigLandsvalg v)
    (hIngen : ∀ i, i < v.partier.length → partiKvalifisert v i = false) :
    valgloven2023Oppgjørsregel v = none :=
  (ingenGrunnlovsmessigOppgjørsregelLøser145 v hv hIngen).1 _
    valgloven2023Oppgjørsregel_oppfyller_59

/-- Hypotetisk lovfestet reserveregel uten sperregrense: når ingen parti
    kvalifiserer, får første parti i loddrekkefølgen alle 19
    utjevningsmandatene; ellers gjelder valgloven 2023. -/
def reserveOppgjørUtenSperre (v : Landsvalg) : Option KomplettFordeling :=
  if startAktive v = [] then
    match v.lodd with
    | [] => none
    | p :: _ => some ⟨direkteFordeling v, List.replicate distrikter (some p)⟩
  else valgloven2023Oppgjørsregel v

/-- Når ingen parti kvalifiserer, gir reserveregelen alltid et oppgjør, og det
    oppgjøret bryter § 59 tredje ledd. -/
theorem reserveOppgjørUtenSperre_bryter_59 (v : Landsvalg) (hv : GyldigLandsvalg v)
    (hIngen : ∀ i, i < v.partier.length → partiKvalifisert v i = false) :
    ∃ f, reserveOppgjørUtenSperre v = some f ∧ ¬GyldigValgoppgjør v f := by
  have hs : startAktive v = [] := by
    apply Classical.byContradiction
    intro hne
    obtain ⟨i, hi, hq⟩ := (startIkkeTom hv).mp hne
    rw [hIngen i hi] at hq
    exact Bool.false_ne_true hq
  unfold reserveOppgjørUtenSperre
  simp only [hs, ↓reduceIte]
  split
  · rename_i hl
    have := hv.2.1.length_eq
    rw [hl, List.length_range] at this
    exact absurd (List.length_eq_zero_iff.mp this.symm) hv.2.2
  · rename_i p ps hl
    refine ⟨_, rfl, ?_⟩
    have hi : p < v.partier.length := (loddMem hv).mp (by simp [hl])
    exact reserveregelUtenSperre_bryter_59 v _ p
      (List.mem_replicate.mpr ⟨by decide, rfl⟩) (hIngen p hi)

/-- Oppgjørsregelen en `Valglov`-instans står for: reserveregelen uten sperre
    når flagget er satt, ellers valgloven 2023. -/
def oppgjørsregelFor (L : Valglov) : Landsvalg → Option KomplettFordeling :=
  if L.reserveregelUtjevningUtenSperre then reserveOppgjørUtenSperre else valgloven2023Oppgjørsregel

/-- Et gyldig landsvalg (distriktene fra 2025) der det eneste partiet ikke er
    registrert, slik at ingen parti kvalifiserer til utjevning. -/
def eksempelIngenKvalifiserer : Landsvalg :=
  standardLandsvalg distriktSeter2025
    [⟨"Uregistrert liste", false, true, List.replicate distrikter 1000⟩]

theorem eksempelIngenKvalifiserer_gyldig : GyldigLandsvalg eksempelIngenKvalifiserer := by
  decide

theorem eksempelIngenKvalifiserer_ingen :
    ∀ i, i < eksempelIngenKvalifiserer.partier.length →
      partiKvalifisert eksempelIngenKvalifiserer i = false := by
  decide

/-- Knytter de to konkrete oppgjørsreglene (`valgloven2023Oppgjørsregel` og
    `reserveOppgjørUtenSperre`) til flagget i `Valglov`: `oppgjørsregelFor L`
    oppfyller `OppfyllerGrunnloven59` nøyaktig når flagget er `false`. Det generelle,
    flagguavhengige resultatet for enhver mulig lovregel står i
    `ingenGrunnlovsmessigOppgjørsregelLøser145`. -/
theorem oppgjørsregelFor_oppfyller_59_iff (L : Valglov) :
    OppfyllerGrunnloven59 (oppgjørsregelFor L) ↔ L.reserveregelUtjevningUtenSperre = false := by
  unfold oppgjørsregelFor
  cases hb : L.reserveregelUtjevningUtenSperre
  · simpa using valgloven2023Oppgjørsregel_oppfyller_59
  · simp only [↓reduceIte, Bool.true_eq_false, iff_false]
    intro h
    obtain ⟨f, hf, hn⟩ := reserveOppgjørUtenSperre_bryter_59 _ eksempelIngenKvalifiserer_gyldig
      eksempelIngenKvalifiserer_ingen
    exact hn (h _ f eksempelIngenKvalifiserer_gyldig hf)

/-- En grunnlovsmessig valglov har en oppgjørsregel som oppfyller §§ 57 og 59. -/
theorem valglovKrav_oppfyller_59 (L : Valglov) (h : ValglovKrav L) :
    OppfyllerGrunnloven59 (oppgjørsregelFor L) :=
  (oppgjørsregelFor_oppfyller_59_iff L).mpr h.ingenGrunnlovsstridigReserve59

/-- Strukturell variant av `reserveregelBryterGrunnloven`: reserveregelen i
    `valglovMedReserveregel` gir et oppgjør som bryter § 59 tredje ledd. -/
theorem reserveregelBryterGrunnloven_strukturelt :
    ¬OppfyllerGrunnloven59 (oppgjørsregelFor valglovMedReserveregel) := by
  rw [oppgjørsregelFor_oppfyller_59_iff]
  decide

/-- Under `ValglovKrav` kan ikke en gyldig valglov omgå 4 %-kravet i § 59
    tredje ledd. Når intet parti kvalifiserer i et gyldig landsvalg, finnes
    intet gyldig valgoppgjør (`Valgoppgjor.ingenKvalifisererHeleValget`), enhver
    grunnlovsmessig oppgjørsregel må svare `none`, og enhver total reserveregel
    gir et grunnlovsstridig oppgjør. -/
theorem gyldigValglovLøserIkke145 (L : Valglov) (h : ValglovKrav L)
    (v : Landsvalg) (hv : GyldigLandsvalg v)
    (hIngen : ∀ i, i < v.partier.length → partiKvalifisert v i = false) :
    L.reserveregelUtjevningUtenSperre = false ∧ (¬∃ f, GyldigValgoppgjør v f) ∧
    (∀ r : Landsvalg → Option KomplettFordeling, OppfyllerGrunnloven59 r → r v = none) ∧
    (∀ r : Landsvalg → KomplettFordeling, ¬GyldigValgoppgjør v (r v)) :=
  ⟨h.ingenGrunnlovsstridigReserve59, ingenKvalifisererHeleValget v hIngen,
    (ingenGrunnlovsmessigOppgjørsregelLøser145 v hv hIngen).1,
    (ingenGrunnlovsmessigOppgjørsregelLøser145 v hv hIngen).2⟩

/-- Den gjeldende oppgjørsregelen til en grunnlovsmessig valglov svarer `none`
    når intet parti kvalifiserer. -/
theorem gyldigValglovGirIkkeOppgjør145 (L : Valglov) (h : ValglovKrav L)
    (v : Landsvalg) (hv : GyldigLandsvalg v)
    (hIngen : ∀ i, i < v.partier.length → partiKvalifisert v i = false) :
    oppgjørsregelFor L v = none :=
  (gyldigValglovLøserIkke145 L h v hv hIngen).2.2.1 _ (valglovKrav_oppfyller_59 L h)

/-! ## 2. Domstolloven (§§ 88, 89, 90, 91) -/

/-- Typeklasse/grensesnitt for domstolloven under Grunnloven §§ 88–91. -/
class Domstollov where
  navn : String
  /-- Om Høyesterett er øverste og siste instans (§ 88). -/
  høyesterettSisteInstans : Bool
  /-- Maksimumsantall dommere i Høyesterett (grunnlovstak: 22, § 88). -/
  maksHøyesterettsdommere : Nat
  /-- Om domstolenes prøvingsrett overfor lover er bevart (§ 89). -/
  prøvingsrettBevart : Bool
  /-- Om uavhengig innstillingsråd kreves for faste dommere (§ 90). -/
  innstillingFaste : Bool
  /-- Om uavhengig innstillingsråd kreves også for midlertidig konstituerte dommere (§ 90). -/
  innstillingKonstituerte : Bool
  /-- Eventuell lovfestet aldersgrense for dommere (§ 90 / § 22). -/
  aldersgrense : Option Nat
  /-- Om loven tillater forflytning av dommere mot deres vilje (§ 90). -/
  forflytningMotVilje : Bool
  deriving DecidableEq, Repr

/-- Grunnlovens krav til domstolloven under en gitt lesning av § 90 (`Dommerbegrep`). -/
structure DomstollovKrav (t90 : Dommerbegrep) (L : Domstollov) : Prop where
  sisteInstans88 : L.høyesterettSisteInstans = true
  tak88 : 1 ≤ L.maksHøyesterettsdommere ∧ L.maksHøyesterettsdommere ≤ 22
  prøvingsrett89 : L.prøvingsrettBevart = true
  innstillingFaste90 : L.innstillingFaste = true
  innstillingKonst90 : t90 = .alle → L.innstillingKonstituerte = true
  aldersvern90 : ∀ a, L.aldersgrense = some a → 70 ≤ a
  forflytningsvern90 : L.forflytningMotVilje = false

/-- Beregnbar grunnlovskontroll for `Domstollov`. -/
def prøvDomstollov (t90 : Dommerbegrep) (L : Domstollov) : Bool :=
  L.høyesterettSisteInstans &&
  decide (1 ≤ L.maksHøyesterettsdommere ∧ L.maksHøyesterettsdommere ≤ 22) &&
  L.prøvingsrettBevart &&
  L.innstillingFaste &&
  (match t90 with | .faste => true | .alle => L.innstillingKonstituerte) &&
  (match L.aldersgrense with | none => true | some a => decide (70 ≤ a)) &&
  !L.forflytningMotVilje

theorem prøvDomstollov_iff (t90 : Dommerbegrep) (L : Domstollov) :
    prøvDomstollov t90 L = true ↔ DomstollovKrav t90 L := by
  constructor
  · intro h
    simp only [prøvDomstollov, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at h
    rcases h with ⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩
    refine ⟨h1, h2, h3, h4, ?_, ?_, h7⟩
    · intro ht; subst ht; exact h5
    · intro a ha; rw [ha] at h6; exact of_decide_eq_true h6
  · rintro ⟨h1, h2, h3, h4, h5, h6, h7⟩
    have ha : (match L.aldersgrense with | none => true | some a => decide (70 ≤ a)) = true := by
      cases hg : L.aldersgrense with
      | none => rfl
      | some a => exact decide_eq_true (h6 a hg)
    cases t90 with
    | faste => simp [prøvDomstollov, h1, h2, h3, h4, ha, h7]
    | alle => simp [prøvDomstollov, h1, h2, h3, h4, h5 rfl, ha, h7]

/-- Gjeldende domstollov: aldersgrense 70 år, uavhengig innstillingsråd for faste
    dommere, midlertidig konstituering uten full innstilling i særskilte tilfeller. -/
@[instance_reducible]
def domstollovenGjeldende : Domstollov where
  navn := "Domstolloven (gjeldende)"
  høyesterettSisteInstans := true
  maksHøyesterettsdommere := 20
  prøvingsrettBevart := true
  innstillingFaste := true
  innstillingKonstituerte := false
  aldersgrense := some 70
  forflytningMotVilje := false

/-- Domstollov som krever uavhengig innstilling også for alle konstituerte dommere. -/
@[instance_reducible]
def domstollovStrengInnstilling : Domstollov where
  navn := "Domstollov med innstilling for alle konstituerte"
  høyesterettSisteInstans := true
  maksHøyesterettsdommere := 20
  prøvingsrettBevart := true
  innstillingFaste := true
  innstillingKonstituerte := true
  aldersgrense := some 70
  forflytningMotVilje := false

/-- Hypotetisk domstollov som senker aldersgrensen for dommere til 67 år. -/
@[instance_reducible]
def domstollovLavAlder : Domstollov where
  navn := "Domstollov med aldersgrense 67 år (hypotetisk)"
  høyesterettSisteInstans := true
  maksHøyesterettsdommere := 20
  prøvingsrettBevart := true
  innstillingFaste := true
  innstillingKonstituerte := true
  aldersgrense := some 67
  forflytningMotVilje := false

theorem domstolloven_gyldig_faste : DomstollovKrav .faste domstollovenGjeldende :=
  (prøvDomstollov_iff .faste domstollovenGjeldende).mp rfl

theorem domstolloven_strider_alle : ¬DomstollovKrav .alle domstollovenGjeldende := by
  intro h
  have := h.innstillingKonst90 rfl
  contradiction

theorem domstollovLavAlder_ugyldig (t90 : Dommerbegrep) : ¬DomstollovKrav t90 domstollovLavAlder := by
  intro h
  have := h.aldersvern90 67 rfl
  omega

/-- Bro mot `Riksrettsvern.vernEtter70` og `Domstoler.grunnlovenForbyrAvsetting`:
    En lovfastsatt aldersgrense i en grunnlovsmessig domstollov er minst 70 år, og
    tillater derfor aldri avsetting uten dom før fylte 70 år. -/
theorem domstollov_verner_under_70 (t90 : Dommerbegrep) (L : Domstollov)
    (h : DomstollovKrav t90 L) (alder : Nat) (hUnder : alder < 70) :
    (∀ a, L.aldersgrense = some a → alder < a) ∧
    avsettingForbudt alder L.aldersgrense = true := by
  refine ⟨fun a ha => by have := h.aldersvern90 a ha; omega, ?_⟩
  simp [avsettingForbudt, grunnlovenForbyrAvsetting, hUnder]

/-! ## 3. Stortingets forretningsorden (§§ 72–84) -/

/-- Typeklasse/grensesnitt for Stortingets forretningsorden under §§ 72–84. -/
class Forretningsorden where
  navn : String
  /-- Minste oppmøte for vanlige vedtak (§ 73: mer enn halvparten av 169, dvs. ≥ 85). -/
  minsteOppmøteVanlig : Nat
  /-- Minste oppmøte for grunnlovsendringer (§ 73: minst to tredjedeler, dvs. ≥ 113). -/
  minsteOppmøteGrunnlov : Nat
  /-- Om statsråder har møterett i Stortinget (§ 74). -/
  statsrådMøterett : Bool
  /-- Om lovforslag må behandles to ganger (§ 76). -/
  toGangersLovbehandling : Bool
  /-- Minste antall dager mellom første og andre lovbehandling (§ 76: minst 3). -/
  dagerMellomBehandlinger : Nat
  /-- Om Stortingets møter som hovedregel holdes for åpne dører (§ 84). -/
  åpneMøterHovedregel : Bool
  deriving DecidableEq, Repr

/-- Grunnlovens krav til Stortingets forretningsorden (§§ 73, 74, 76, 84). -/
structure ForretningsordenKrav (F : Forretningsorden) : Prop where
  oppmøteVanlig73 : 2 * F.minsteOppmøteVanlig > medlemstall ∧ F.minsteOppmøteVanlig ≤ medlemstall
  oppmøteGrunnlov73 : 3 * F.minsteOppmøteGrunnlov ≥ 2 * medlemstall ∧ F.minsteOppmøteGrunnlov ≤ medlemstall
  statsråd74 : F.statsrådMøterett = true
  toBehandlinger76 : F.toGangersLovbehandling = true
  treDager76 : 3 ≤ F.dagerMellomBehandlinger
  åpneMøter84 : F.åpneMøterHovedregel = true

def prøvForretningsorden (F : Forretningsorden) : Bool :=
  decide (2 * F.minsteOppmøteVanlig > medlemstall ∧ F.minsteOppmøteVanlig ≤ medlemstall) &&
  decide (3 * F.minsteOppmøteGrunnlov ≥ 2 * medlemstall ∧ F.minsteOppmøteGrunnlov ≤ medlemstall) &&
  F.statsrådMøterett &&
  F.toGangersLovbehandling &&
  decide (3 ≤ F.dagerMellomBehandlinger) &&
  F.åpneMøterHovedregel

theorem prøvForretningsorden_iff (F : Forretningsorden) :
    prøvForretningsorden F = true ↔ ForretningsordenKrav F := by
  constructor
  · intro h
    simp only [prøvForretningsorden, Bool.and_eq_true, decide_eq_true_eq] at h
    rcases h with ⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩
    exact ⟨h1, h2, h3, h4, h5, h6⟩
  · rintro ⟨h1, h2, h3, h4, h5, h6⟩
    simp [prøvForretningsorden, h1, h2, h3, h4, h5, h6]

@[instance_reducible]
def forretningsordenGjeldende : Forretningsorden where
  navn := "Stortingets forretningsorden (gjeldende)"
  minsteOppmøteVanlig := 85
  minsteOppmøteGrunnlov := 113
  statsrådMøterett := true
  toGangersLovbehandling := true
  dagerMellomBehandlinger := 3
  åpneMøterHovedregel := true

@[instance_reducible]
def forretningsordenHurtiglov : Forretningsorden where
  navn := "Forretningsorden med 2 dagers lovbehandling (hypotetisk)"
  minsteOppmøteVanlig := 85
  minsteOppmøteGrunnlov := 113
  statsrådMøterett := true
  toGangersLovbehandling := true
  dagerMellomBehandlinger := 2
  åpneMøterHovedregel := true

@[instance_reducible]
def forretningsordenLavtOppmøte : Forretningsorden where
  navn := "Forretningsorden med 84 fremmøtte (hypotetisk)"
  minsteOppmøteVanlig := 84
  minsteOppmøteGrunnlov := 113
  statsrådMøterett := true
  toGangersLovbehandling := true
  dagerMellomBehandlinger := 3
  åpneMøterHovedregel := true

theorem forretningsordenGjeldende_gyldig : ForretningsordenKrav forretningsordenGjeldende :=
  (prøvForretningsorden_iff forretningsordenGjeldende).mp rfl

theorem hurtiglovBryter76 : ¬ForretningsordenKrav forretningsordenHurtiglov := by
  intro h
  have := h.treDager76
  change 3 ≤ 2 at this
  omega

theorem lavtOppmøteBryter73 : ¬ForretningsordenKrav forretningsordenLavtOppmøte := by
  intro h
  have := h.oppmøteVanlig73.1
  change 2 * 84 > 169 at this
  omega

/-- Bro mot `Grunnloven.vedtaksført` og `Grunnloven.ordinærtOppmøte`: Enhver gyldig
    forretningsorden sikrer minst 85 fremmøtte i vanlige saker og 113 ved
    grunnlovsendring, slik `Grunnlovsendring.lean` beviser. -/
theorem forretningsorden_sikrer_oppmøte (F : Forretningsorden)
    (h : ForretningsordenKrav F) :
    ordinærtOppmøte F.minsteOppmøteVanlig = true ∧
    vedtaksført F.minsteOppmøteGrunnlov = true := by
  refine ⟨?_, ?_⟩
  · simp only [ordinærtOppmøte, decide_eq_true_eq]
    exact ⟨Nat.le_of_lt h.oppmøteVanlig73.1, h.oppmøteVanlig73.2⟩
  · simp only [vedtaksført, decide_eq_true_eq]
    exact h.oppmøteGrunnlov73.1

/-! ## 4. Riksrettergangsloven (§ 86) -/

/-- Typeklasse/grensesnitt for riksrettergangsloven under Grunnloven § 86. -/
class Riksrettslov where
  navn : String
  /-- Antall stortingsvalgte medlemmer (§ 86 tredje ledd: 6). -/
  valgteMedlemmer : Nat
  /-- Antall høyesterettsdommere (§ 86 tredje ledd: 5). -/
  høyesterettsMedlemmer : Nat
  /-- Lovfestet foreldelsesfrist i år (§ 86 andre ledd: minst 15). -/
  foreldelsesfristÅr : Nat
  /-- Om riksrettsdom kan ankes (§ 86 første ledd: nei). -/
  kanAnkes : Bool
  /-- Om loven innfører stedfortrederordning for de fem høyesterettsdommerne. -/
  harStedfortrederHøyesterett : Bool
  deriving DecidableEq, Repr

/-- Grunnlovens krav til riksrettergangsloven under sammensetningslesning `s`. -/
structure RiksrettslovKrav (s : Sammensetning) (R : Riksrettslov) : Prop where
  valgte86 : R.valgteMedlemmer = antallValgte
  hr86 : R.høyesterettsMedlemmer = antallFraHøyesterett
  foreldelse86 : gyldigForeldelsesfrist R.foreldelsesfristÅr = true
  ingenAnke86 : R.kanAnkes = riksrettsdomKanAnkes
  stedfortreder86 : s = .streng → R.harStedfortrederHøyesterett = false

def prøvRiksrettslov (s : Sammensetning) (R : Riksrettslov) : Bool :=
  decide (R.valgteMedlemmer = antallValgte) &&
  decide (R.høyesterettsMedlemmer = antallFraHøyesterett) &&
  gyldigForeldelsesfrist R.foreldelsesfristÅr &&
  decide (R.kanAnkes = riksrettsdomKanAnkes) &&
  (match s with | .lovKanErstatte => true | .streng => !R.harStedfortrederHøyesterett)

theorem prøvRiksrettslov_iff (s : Sammensetning) (R : Riksrettslov) :
    prøvRiksrettslov s R = true ↔ RiksrettslovKrav s R := by
  constructor
  · intro h
    simp only [prøvRiksrettslov, Bool.and_eq_true, decide_eq_true_eq] at h
    rcases h with ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩
    refine ⟨h1, h2, h3, h4, ?_⟩
    intro hs; subst hs; exact Bool.eq_false_iff.mpr (by simpa using h5)
  · rintro ⟨h1, h2, h3, h4, h5⟩
    simp only [prøvRiksrettslov, h1, h2, h3, h4, Bool.and_eq_true, decide_eq_true_eq,
      and_true, true_and]
    cases s
    · simp [h5 rfl]
    · simp

/-- Gjeldende riksrettergangslov: 6 + 5 dommere, 15 års foreldelse, ingen anke,
    og lovbestemt vararekkefølge fra Høyesterett ved forfall/inhabilitet. -/
@[instance_reducible]
def riksrettergangslovenGjeldende : Riksrettslov where
  navn := "Riksrettergangsloven (gjeldende)"
  valgteMedlemmer := 6
  høyesterettsMedlemmer := 5
  foreldelsesfristÅr := 15
  kanAnkes := false
  harStedfortrederHøyesterett := true

/-- Riksrettslov uten lovfestet stedfortreder for Høyesteretts fem medlemmer. -/
@[instance_reducible]
def riksrettslovUtenStedfortreder : Riksrettslov where
  navn := "Riksrettslov uten HR-stedfortreder (streng ordlyd)"
  valgteMedlemmer := 6
  høyesterettsMedlemmer := 5
  foreldelsesfristÅr := 15
  kanAnkes := false
  harStedfortrederHøyesterett := false

/-- Hypotetisk riksrettslov med 10 års foreldelsesfrist (under grensen i § 86). -/
@[instance_reducible]
def riksrettslovKortForeldelse : Riksrettslov where
  navn := "Riksrettslov med 10 års foreldelse (hypotetisk)"
  valgteMedlemmer := 6
  høyesterettsMedlemmer := 5
  foreldelsesfristÅr := 10
  kanAnkes := false
  harStedfortrederHøyesterett := false

theorem riksrettergangsloven_gyldig_lovKanErstatte :
    RiksrettslovKrav .lovKanErstatte riksrettergangslovenGjeldende :=
  (prøvRiksrettslov_iff .lovKanErstatte riksrettergangslovenGjeldende).mp rfl

theorem riksrettergangsloven_strider_streng :
    ¬RiksrettslovKrav .streng riksrettergangslovenGjeldende := by
  intro h
  have := h.stedfortreder86 rfl
  contradiction

theorem kortForeldelseBryter86 (s : Sammensetning) :
    ¬RiksrettslovKrav s riksrettslovKortForeldelse := by
  intro h
  have := h.foreldelse86
  contradiction

/-- Bro mot `Prins.inhabilLøsning`: under streng sammensetning kan ingen gyldig
    riksrettslov gi stedfortreder for Høyesteretts fem medlemmer, og funn 143 står. -/
theorem riksrettslov_streng_gir_hull143 (R : Riksrettslov) (h : RiksrettslovKrav .streng R) :
    R.harStedfortrederHøyesterett = false ∧ ¬∃ v, inhabilOk .streng .fraHøyesterett v :=
  ⟨h.stedfortreder86 rfl, bareValgteHarStedfortreder.2.2⟩

/-! ## 5. Menneskerettsloven (§ 92) -/

/-- Typeklasse/grensesnitt for menneskerettsloven under Grunnloven § 92. -/
class Menneskerettslov where
  navn : String
  /-- Om EMK er inkorporert som norsk lov (§ 2). -/
  inkorporertEMK : Bool
  /-- Om FNs konvensjon om sivile og politiske rettigheter er inkorporert. -/
  inkorporertSP : Bool
  /-- Om inkorporerte konvensjoner gis forrang foran annen vanlig lov (§ 3). -/
  forrangForanVanligLov : Bool
  /-- Om myndighetene respekterer de forankrede rettighetene (§ 92). -/
  respektererRettigheter : Bool
  /-- Om effektive rettsmidler sikrer rettighetene i praksis (§ 92). -/
  sikrerRettigheter : Bool
  /-- Om loven svekker kjerneinnholdet i Grunnlovens kapittel E. -/
  svekkerGrunnlovsvern : Bool
  deriving DecidableEq, Repr

/-- Grunnlovens krav til en menneskerettslov (§ 92). -/
structure MenneskerettslovKrav (M : Menneskerettslov) : Prop where
  respekt92 : M.respektererRettigheter = true
  sikring92 : M.sikrerRettigheter = true
  ingenSvekking92 : M.svekkerGrunnlovsvern = false

def prøvMenneskerettslov (M : Menneskerettslov) : Bool :=
  M.respektererRettigheter &&
  M.sikrerRettigheter &&
  !M.svekkerGrunnlovsvern

theorem prøvMenneskerettslov_iff (M : Menneskerettslov) :
    prøvMenneskerettslov M = true ↔ MenneskerettslovKrav M := by
  constructor
  · intro h
    simp only [prøvMenneskerettslov, Bool.and_eq_true, Bool.not_eq_true'] at h
    rcases h with ⟨⟨h1, h2⟩, h3⟩
    exact ⟨h1, h2, h3⟩
  · rintro ⟨h1, h2, h3⟩
    simp [prøvMenneskerettslov, h1, h2, h3]

@[instance_reducible]
def menneskerettsloven1999 : Menneskerettslov where
  navn := "Menneskerettsloven (1999, gjeldende)"
  inkorporertEMK := true
  inkorporertSP := true
  forrangForanVanligLov := true
  respektererRettigheter := true
  sikrerRettigheter := true
  svekkerGrunnlovsvern := false

@[instance_reducible]
def menneskerettslovUtenSikring : Menneskerettslov where
  navn := "Menneskerettslov uten sikringsplikt (hypotetisk)"
  inkorporertEMK := true
  inkorporertSP := true
  forrangForanVanligLov := false
  respektererRettigheter := true
  sikrerRettigheter := false
  svekkerGrunnlovsvern := false

@[instance_reducible]
def menneskerettslovUtenEMK : Menneskerettslov where
  navn := "Menneskerettslov uten EMK-inkorporering (hypotetisk)"
  inkorporertEMK := false
  inkorporertSP := false
  forrangForanVanligLov := false
  respektererRettigheter := true
  sikrerRettigheter := true
  svekkerGrunnlovsvern := false

theorem menneskerettsloven1999_gyldig : MenneskerettslovKrav menneskerettsloven1999 :=
  (prøvMenneskerettslov_iff menneskerettsloven1999).mp rfl

theorem utenSikringBryter92 : ¬MenneskerettslovKrav menneskerettslovUtenSikring := by
  intro h
  have := h.sikring92
  contradiction

/-- Bro mot `Rettigheter.myndighetsplikt`: En gyldig `Menneskerettslov` oppfyller
    myndighetsplikten i § 92 for enhver forankret rettighet. -/
theorem menneskerettslov_oppfyller_92 (M : Menneskerettslov) (h : MenneskerettslovKrav M)
    (g t : Prop) :
    myndighetsplikt g t (M.respektererRettigheter = true) (M.sikrerRettigheter = true) :=
  fun _ => ⟨h.respekt92, h.sikring92⟩

theorem menneskerettslovUtenSikring_bryter_myndighetsplikt :
    ¬myndighetsplikt True False
      (menneskerettslovUtenSikring.respektererRettigheter = true)
      (menneskerettslovUtenSikring.sikrerRettigheter = true) := by
  intro h
  have := (h (.inl trivial)).2
  contradiction

/-! ## 6. Samlet lovpakke og prøve av grunnlovsforslag -/

/-- En samlet pakke av de fem lovinstansene under Grunnloven. -/
structure Lovpakke where
  valg : Valglov
  domstol : Domstollov
  orden : Forretningsorden
  riksrett : Riksrettslov
  menneskerett : Menneskerettslov
  deriving DecidableEq, Repr

/-- Gjeldende norsk lovpakke (2026) slik den er modellert i de fem grensesnittene. -/
def gjeldendeLovpakke : Lovpakke where
  valg := valgloven2023
  domstol := domstollovenGjeldende
  orden := forretningsordenGjeldende
  riksrett := riksrettergangslovenGjeldende
  menneskerett := menneskerettsloven1999

/-- Navngitte lovinstanser på tvers av de fem lagene for kryssjekk og utforsking. -/
inductive LovInstansId where
  | valgGjeldende
  | valgReserveregel
  | valgAlder16
  | domstolGjeldende
  | domstolStrengInnstilling
  | domstolAlder67
  | ordenGjeldende
  | ordenHurtiglov
  | ordenLavtOppmøte
  | riksrettGjeldende
  | riksrettUtenStedfortreder
  | riksrettKortForeldelse
  | mrGjeldende
  | mrUtenSikring
  | mrUtenEMK
  deriving DecidableEq, Repr

def alleLovInstanser : List LovInstansId :=
  [ .valgGjeldende, .valgReserveregel, .valgAlder16
  , .domstolGjeldende, .domstolStrengInnstilling, .domstolAlder67
  , .ordenGjeldende, .ordenHurtiglov, .ordenLavtOppmøte
  , .riksrettGjeldende, .riksrettUtenStedfortreder, .riksrettKortForeldelse
  , .mrGjeldende, .mrUtenSikring, .mrUtenEMK ]

theorem antallLovInstanser : alleLovInstanser.length = 15 := rfl

/-- Sju konkrete grunnlovsforslag som endrer rammene for lovlaget. -/
inductive Grunnlovsforslag where
  /-- Gjeldende Grunnlov uten endring (referanse). -/
  | ingenEndring
  /-- § 50: Senk grunnlovsfestet stemmerettsalder fra 18 til 16 år. -/
  | senkStemmerettTil16
  /-- § 59: Tillat lovfestet reserveregel for utjevningsmandater når ingen når 4 %. -/
  | tillatReserveregel59
  /-- § 90: Grunnlovsfest at uavhengig innstillingsråd gjelder også alle konstituerte dommere. -/
  | innstillingAlleDommere90
  /-- § 90: Hev dommernes vernede aldersgrense i Grunnloven fra 70 til 75 år. -/
  | hevDommerAldersgrense75
  /-- § 76: Øk minste tid mellom første og andre lovbehandling fra 3 til 5 dager. -/
  | femDagerLovbehandling76
  /-- § 86: Grunnlovsfest hjemmel for stedfortrederordning for Høyesteretts fem medlemmer. -/
  | stedfortrederRiksrett86
  /-- § 92: Grunnlovsfest at EMK skal være inkorporert ved lov med forrang. -/
  | grunnlovsfestEMK92
  deriving DecidableEq, Repr

def alleGrunnlovsforslag : List Grunnlovsforslag :=
  [ .ingenEndring
  , .senkStemmerettTil16
  , .tillatReserveregel59
  , .innstillingAlleDommere90
  , .hevDommerAldersgrense75
  , .femDagerLovbehandling76
  , .stedfortrederRiksrett86
  , .grunnlovsfestEMK92 ]

theorem antallGrunnlovsforslag : alleGrunnlovsforslag.length = 8 := rfl

/-- Evaluer om en lovinstans oppfyller Grunnloven under en gitt lesning (`t90`, `s`)
    og et gitt grunnlovsforslag `f`. -/
def prøvInstansUnder (t90 : Dommerbegrep) (s : Sammensetning)
    (f : Grunnlovsforslag) (id : LovInstansId) : Bool :=
  match id with
  | .valgGjeldende | .valgReserveregel | .valgAlder16 =>
    let L := match id with
      | .valgGjeldende => valgloven2023
      | .valgReserveregel => valglovMedReserveregel
      | _ => valglovSenketAlder
    let kravAlder := match f with | .senkStemmerettTil16 => 16 | _ => 18
    let reserveTillatt := match f with | .tillatReserveregel59 => true | _ => false
    decide (L.stemmerettsalder = kravAlder) &&
      L.manntallVedLov &&
      L.fremgangsmåteVedLov &&
      decide (L.totaltAntallMandater = 169) &&
      decide (L.antallValgdistrikter = 19) &&
      decide (L.utjevningsmandater = 19) &&
      decide (L.sperregrenseProsent = 4) &&
      L.kreverAlleDistrikter &&
      (reserveTillatt || !L.reserveregelUtjevningUtenSperre)
  | .domstolGjeldende | .domstolStrengInnstilling | .domstolAlder67 =>
    let L := match id with
      | .domstolGjeldende => domstollovenGjeldende
      | .domstolStrengInnstilling => domstollovStrengInnstilling
      | _ => domstollovLavAlder
    let eff90 : Dommerbegrep := match f with
      | .innstillingAlleDommere90 => .alle
      | _ => t90
    let minAlder := match f with | .hevDommerAldersgrense75 => 75 | _ => 70
    L.høyesterettSisteInstans &&
      decide (1 ≤ L.maksHøyesterettsdommere ∧ L.maksHøyesterettsdommere ≤ 22) &&
      L.prøvingsrettBevart &&
      L.innstillingFaste &&
      (match eff90 with | .faste => true | .alle => L.innstillingKonstituerte) &&
      (match L.aldersgrense with | none => true | some a => decide (minAlder ≤ a)) &&
      !L.forflytningMotVilje
  | .ordenGjeldende | .ordenHurtiglov | .ordenLavtOppmøte =>
    let F := match id with
      | .ordenGjeldende => forretningsordenGjeldende
      | .ordenHurtiglov => forretningsordenHurtiglov
      | _ => forretningsordenLavtOppmøte
    let minDager := match f with | .femDagerLovbehandling76 => 5 | _ => 3
    decide (2 * F.minsteOppmøteVanlig > medlemstall ∧ F.minsteOppmøteVanlig ≤ medlemstall) &&
      decide (3 * F.minsteOppmøteGrunnlov ≥ 2 * medlemstall ∧ F.minsteOppmøteGrunnlov ≤ medlemstall) &&
      F.statsrådMøterett &&
      F.toGangersLovbehandling &&
      decide (minDager ≤ F.dagerMellomBehandlinger) &&
      F.åpneMøterHovedregel
  | .riksrettGjeldende | .riksrettUtenStedfortreder | .riksrettKortForeldelse =>
    let R := match id with
      | .riksrettGjeldende => riksrettergangslovenGjeldende
      | .riksrettUtenStedfortreder => riksrettslovUtenStedfortreder
      | _ => riksrettslovKortForeldelse
    let effS : Sammensetning := match f with
      | .stedfortrederRiksrett86 => .lovKanErstatte
      | _ => s
    prøvRiksrettslov effS R
  | .mrGjeldende | .mrUtenSikring | .mrUtenEMK =>
    let M := match id with
      | .mrGjeldende => menneskerettsloven1999
      | .mrUtenSikring => menneskerettslovUtenSikring
      | _ => menneskerettslovUtenEMK
    let kravEMK := match f with | .grunnlovsfestEMK92 => true | _ => false
    prøvMenneskerettslov M && (!kravEMK || (M.inkorporertEMK && M.forrangForanVanligLov))

/-- Effekt av et grunnlovsforslag på en eksisterende lovinstans. -/
inductive ForslagEffekt where
  /-- Loven var gyldig og forblir gyldig. -/
  | uendretGyldig
  /-- Forslaget rokker ved loven: den var gyldig, men blir grunnlovsstridig. -/
  | blirUgyldig
  /-- Forslaget åpner for loven: den var grunnlovsstridig, men blir gyldig. -/
  | blirGyldig
  /-- Loven var grunnlovsstridig og forblir grunnlovsstridig. -/
  | forblirUgyldig
  deriving DecidableEq, Repr

def vurderForslagEffekt (t90 : Dommerbegrep) (s : Sammensetning)
    (f : Grunnlovsforslag) (id : LovInstansId) : ForslagEffekt :=
  match prøvInstansUnder t90 s .ingenEndring id, prøvInstansUnder t90 s f id with
  | true, true => .uendretGyldig
  | true, false => .blirUgyldig
  | false, true => .blirGyldig
  | false, false => .forblirUgyldig

/-- Under `ingenEndring` samsvarer `prøvInstansUnder` eksakt med hver enkelt
    grensesnittkontroll (`prøvValglov`, `prøvDomstollov`, osv.). -/
theorem ingenEndringSamsvar (t90 : Dommerbegrep) (s : Sammensetning) :
    prøvInstansUnder t90 s .ingenEndring .valgGjeldende = prøvValglov valgloven2023 ∧
    prøvInstansUnder t90 s .ingenEndring .domstolGjeldende = prøvDomstollov t90 domstollovenGjeldende ∧
    prøvInstansUnder t90 s .ingenEndring .ordenGjeldende = prøvForretningsorden forretningsordenGjeldende ∧
    prøvInstansUnder t90 s .ingenEndring .riksrettGjeldende = prøvRiksrettslov s riksrettergangslovenGjeldende ∧
    prøvInstansUnder t90 s .ingenEndring .mrGjeldende = prøvMenneskerettslov menneskerettsloven1999 := by
  cases t90 <;> cases s <;> decide

/-- Under nærliggende lesning (`faste`, `lovKanErstatte`) er hele gjeldende
    lovpakke grunnlovsmessig. -/
theorem gjeldendeLovpakkeGyldigNærliggende :
    prøvValglov gjeldendeLovpakke.valg = true ∧
    prøvDomstollov .faste gjeldendeLovpakke.domstol = true ∧
    prøvForretningsorden gjeldendeLovpakke.orden = true ∧
    prøvRiksrettslov .lovKanErstatte gjeldendeLovpakke.riksrett = true ∧
    prøvMenneskerettslov gjeldendeLovpakke.menneskerett = true := by
  decide

/-- Under streng ordlydslesning (`alle`, `streng`) bryter både gjeldende
    domstollov og gjeldende riksrettergangslov mot Grunnloven. -/
theorem gjeldendeLovpakkeSpenningStreng :
    prøvDomstollov .alle gjeldendeLovpakke.domstol = false ∧
    prøvRiksrettslov .streng gjeldendeLovpakke.riksrett = false := by
  decide

/-- Å senke stemmerettsalderen i § 50 til 16 år rokker ved gjeldende valglov
    (som bygger på 18 år), men gjør 16-årsloven gyldig. -/
theorem stemmerett16RokkerValgloven (t90 : Dommerbegrep) (s : Sammensetning) :
    vurderForslagEffekt t90 s .senkStemmerettTil16 .valgGjeldende = .blirUgyldig ∧
    vurderForslagEffekt t90 s .senkStemmerettTil16 .valgAlder16 = .blirGyldig := by
  cases t90 <;> cases s <;> decide

/-- En grunnlovsendring i § 59 som tillater reserveregel gjør den hypotetiske
    reserveregelen gyldig uten å gjøre gjeldende valglov ugyldig. -/
theorem reserveregelForslagÅpner59 (t90 : Dommerbegrep) (s : Sammensetning) :
    vurderForslagEffekt t90 s .tillatReserveregel59 .valgReserveregel = .blirGyldig ∧
    vurderForslagEffekt t90 s .tillatReserveregel59 .valgGjeldende = .uendretGyldig := by
  cases t90 <;> cases s <;> decide

/-- Å grunnlovsfeste innstillingskrav for alle konstituerte dommere i § 90
    rokker ved gjeldende domstollov under `faste`-lesningen. -/
theorem innstillingAlleRokkerDomstolloven (s : Sammensetning) :
    vurderForslagEffekt .faste s .innstillingAlleDommere90 .domstolGjeldende = .blirUgyldig ∧
    vurderForslagEffekt .faste s .innstillingAlleDommere90 .domstolStrengInnstilling = .uendretGyldig := by
  cases s <;> decide

/-- Å heve dommernes aldersgrensevern fra 70 til 75 år rokker ved gjeldende
    domstollov (aldersgrense 70 år). -/
theorem hevAlder75RokkerDomstolloven (s : Sammensetning) :
    vurderForslagEffekt .faste s .hevDommerAldersgrense75 .domstolGjeldende = .blirUgyldig := by
  cases s <;> decide

/-- Å øke fristen mellom første og andre lovbehandling i § 76 til 5 dager
    rokker ved Stortingets gjeldende forretningsorden (3 dager). -/
theorem femDagerRokkerForretningsorden (t90 : Dommerbegrep) (s : Sammensetning) :
    vurderForslagEffekt t90 s .femDagerLovbehandling76 .ordenGjeldende = .blirUgyldig := by
  cases t90 <;> cases s <;> decide

/-- Å grunnlovsfeste hjemmel for HR-stedfortreder i § 86 gjør gjeldende
    riksrettergangslov gyldig selv under streng sammensetningslesning. -/
theorem stedfortrederForslagRedderRiksrettslov (t90 : Dommerbegrep) :
    vurderForslagEffekt t90 .streng .stedfortrederRiksrett86 .riksrettGjeldende = .blirGyldig := by
  cases t90 <;> decide

/-- Å grunnlovsfeste EMK-inkorporering med forrang i § 92 bevarer gjeldende
    menneskerettslov (1999), men rokker ved en lov uten EMK-inkorporering. -/
theorem emkForslagRokkerUtenEMK (t90 : Dommerbegrep) (s : Sammensetning) :
    vurderForslagEffekt t90 s .grunnlovsfestEMK92 .mrGjeldende = .uendretGyldig ∧
    vurderForslagEffekt t90 s .grunnlovsfestEMK92 .mrUtenEMK = .blirUgyldig := by
  cases t90 <;> cases s <;> decide

end Grunnloven.Lovlag
