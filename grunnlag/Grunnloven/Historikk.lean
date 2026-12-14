import Grunnloven.Normer
import Grunnloven.Tolkningsprofiler
import Grunnloven.Konsistenskart
import Grunnloven.Arv

/-!
# Historiske grunnlovssnitt: 1814, 1884, 1905, 1990, 2014 og 2026 (milepæl 5)

Modellerer seks historiske snitt av Norges Grunnlov som eksplisitte
regelkonfigurasjoner (`SnittRegler`) og evaluerer ti sentrale grunnlovstemaer
og funn på tvers av tidslinjen ved hjelp av det førsteordens normative
rammeverket i `Grunnloven.Normer`.

Hovedformålet er diakron analyse: Lean beviser når en motstrid, et hull eller
en rettighetsregel oppsto eller forsvant i Grunnloven, og knytter 2026-snittet
eksakt til konsistenskartet i `Grunnloven.Konsistenskart` (milepæl 4).

Historiske årstall følger vedtatte grunnlovsendringer (se `TOLKNINGER.md` og
`kilder/historiske_snitt.json`). Modellen dekker utvalgte hovedregler per snitt
og gir ikke en fullstendig historisk kommentarutgave.
-/

namespace Grunnloven.Historikk

open Grunnloven.Normer Grunnloven.Tolkningsprofiler Grunnloven.Konsistenskart

/-- De seks historiske grunnlovssnittene i veikartet. -/
inductive Snitt where
  /-- 17. mai 1814: Eidsvollsgrunnloven. -/
  | s1814
  /-- 1884 (etter 1. juli): statsrådenes møterett i Stortinget (§ 74) og parlamentarismen. -/
  | s1884
  /-- 1905 (etter unionsoppløsningen): selvstendig norsk monarki. -/
  | s1905
  /-- 1990: 165 representanter med 8 utjevningsmandater (1988), religionsfrihet (1964)
      og kjønnsnøytral arvefølge (§ 6, 1990). -/
  | s1990
  /-- 2014 (etter mai-reformen): 169 representanter med 19 utjevningsmandater (2003),
      ettkammer-Storting og ny Riksrett (2007), menneskerettighetskapittel E (§§ 92–113)
      og § 121 (omnummerert fra § 112), men før § 89 (2015) og § 90-innstillingsrådet (2024). -/
  | s2014
  /-- 2026: gjeldende registrert versjon i `kilder/grunnloven_inventar.json`, inkludert
      § 89 (2015/2020) og domstolreformen i §§ 87–90 (21. mai 2024). -/
  | s2026
  deriving DecidableEq, Repr

def alleSnitt : List Snitt :=
  [.s1814, .s1884, .s1905, .s1990, .s2014, .s2026]

theorem antallSnitt : alleSnitt.length = 6 := rfl

inductive Kammerform where
  | odelstingOgLagting
  | ettKammer
  deriving DecidableEq, Repr

inductive RiksrettForm where
  | lagtingOgHøyesterett
  | seksValgteOgFemHR
  deriving DecidableEq, Repr

inductive Arveform where
  | mannslinje
  | kjønnsnøytralMedOvergang
  deriving DecidableEq, Repr

inductive Stemmerettsform where
  | kvalifisertMenn
  | allmennMenn
  | allmenn18
  deriving DecidableEq, Repr

/-- Strukturell regelkonfigurasjon for et historisk grunnlovssnitt. -/
structure SnittRegler where
  år : Nat
  unionMedSverige : Bool
  representanter : Nat
  utjevningsmandater : Nat
  sperregrenseProsent : Nat
  kammerform : Kammerform
  statsrådMøterett74 : Bool
  mistillitGrunnlovsfestet15 : Bool
  arveform : Arveform
  stemmerett : Stemmerettsform
  jødeparagrafAktiv : Bool
  kongeReligionskrav : Bool
  religionsfrihetGrunnlovsfestet : Bool
  riksrett : RiksrettForm
  kapittelE : Bool
  rimeligTid95 : Bool
  prøvingsrett89 : Bool
  dommerInnstilling90 : Bool
  endringsParagraf : Nat
  deriving DecidableEq, Repr

/-- Regelkonfigurasjonen for hvert av de seks historiske snittene. -/
def reglerFor : Snitt → SnittRegler
  | .s1814 =>
    { år := 1814
    , unionMedSverige := false
    , representanter := 100
    , utjevningsmandater := 0
    , sperregrenseProsent := 0
    , kammerform := .odelstingOgLagting
    , statsrådMøterett74 := false
    , mistillitGrunnlovsfestet15 := false
    , arveform := .mannslinje
    , stemmerett := .kvalifisertMenn
    , jødeparagrafAktiv := true
    , kongeReligionskrav := true
    , religionsfrihetGrunnlovsfestet := false
    , riksrett := .lagtingOgHøyesterett
    , kapittelE := false
    , rimeligTid95 := false
    , prøvingsrett89 := false
    , dommerInnstilling90 := false
    , endringsParagraf := 112 }
  | .s1884 =>
    { år := 1884
    , unionMedSverige := true
    , representanter := 114
    , utjevningsmandater := 0
    , sperregrenseProsent := 0
    , kammerform := .odelstingOgLagting
    , statsrådMøterett74 := true
    , mistillitGrunnlovsfestet15 := false
    , arveform := .mannslinje
    , stemmerett := .kvalifisertMenn
    , jødeparagrafAktiv := false
    , kongeReligionskrav := true
    , religionsfrihetGrunnlovsfestet := false
    , riksrett := .lagtingOgHøyesterett
    , kapittelE := false
    , rimeligTid95 := false
    , prøvingsrett89 := false
    , dommerInnstilling90 := false
    , endringsParagraf := 112 }
  | .s1905 =>
    { år := 1905
    , unionMedSverige := false
    , representanter := 117
    , utjevningsmandater := 0
    , sperregrenseProsent := 0
    , kammerform := .odelstingOgLagting
    , statsrådMøterett74 := true
    , mistillitGrunnlovsfestet15 := false
    , arveform := .mannslinje
    , stemmerett := .allmennMenn
    , jødeparagrafAktiv := false
    , kongeReligionskrav := true
    , religionsfrihetGrunnlovsfestet := false
    , riksrett := .lagtingOgHøyesterett
    , kapittelE := false
    , rimeligTid95 := false
    , prøvingsrett89 := false
    , dommerInnstilling90 := false
    , endringsParagraf := 112 }
  | .s1990 =>
    { år := 1990
    , unionMedSverige := false
    , representanter := 165
    , utjevningsmandater := 8
    , sperregrenseProsent := 4
    , kammerform := .odelstingOgLagting
    , statsrådMøterett74 := true
    , mistillitGrunnlovsfestet15 := false
    , arveform := .kjønnsnøytralMedOvergang
    , stemmerett := .allmenn18
    , jødeparagrafAktiv := false
    , kongeReligionskrav := true
    , religionsfrihetGrunnlovsfestet := true
    , riksrett := .lagtingOgHøyesterett
    , kapittelE := false
    , rimeligTid95 := false
    , prøvingsrett89 := false
    , dommerInnstilling90 := false
    , endringsParagraf := 112 }
  | .s2014 =>
    { år := 2014
    , unionMedSverige := false
    , representanter := 169
    , utjevningsmandater := 19
    , sperregrenseProsent := 4
    , kammerform := .ettKammer
    , statsrådMøterett74 := true
    , mistillitGrunnlovsfestet15 := true
    , arveform := .kjønnsnøytralMedOvergang
    , stemmerett := .allmenn18
    , jødeparagrafAktiv := false
    , kongeReligionskrav := true
    , religionsfrihetGrunnlovsfestet := true
    , riksrett := .seksValgteOgFemHR
    , kapittelE := true
    , rimeligTid95 := true
    , prøvingsrett89 := false
    , dommerInnstilling90 := false
    , endringsParagraf := 121 }
  | .s2026 =>
    { år := 2026
    , unionMedSverige := false
    , representanter := 169
    , utjevningsmandater := 19
    , sperregrenseProsent := 4
    , kammerform := .ettKammer
    , statsrådMøterett74 := true
    , mistillitGrunnlovsfestet15 := true
    , arveform := .kjønnsnøytralMedOvergang
    , stemmerett := .allmenn18
    , jødeparagrafAktiv := false
    , kongeReligionskrav := true
    , religionsfrihetGrunnlovsfestet := true
    , riksrett := .seksValgteOgFemHR
    , kapittelE := true
    , rimeligTid95 := true
    , prøvingsrett89 := true
    , dommerInnstilling90 := true
    , endringsParagraf := 121 }

/-! ## Diakron evaluering av ti grunnlovstemaer -/

/-- De ti grunnlovstemaene som følges på tvers av 1814–2026. -/
inductive HistoriskTema where
  /-- Funn 145: utjevningsmandater og 4 %-sperregrense (§§ 57, 59). -/
  | h145_utjevning
  /-- Funn 137: uavhengig dommerinnstilling mot rimelig tid (§§ 90, 95). -/
  | h137_dommerfrist
  /-- Funn 148: monarkens bekjennelsesplikt mot grunnlovsfestet religionsfrihet (§§ 4, 16). -/
  | h148_religion
  /-- Funn 149: stortingsvalgt riksrettsmedlem (§§ 63, 86). -/
  | h149_riksrettsmedlem
  /-- Funn 140: justitiarius som tiltalt i Riksretten (§ 86). -/
  | h140_justitiarius
  /-- Funn 143: inhabil høyesterettsdommer i Riksretten (§ 86). -/
  | h143_inhabilDommer
  /-- Funn 154: embetsmannens lydighetsplikt ved grunnlovsstridig ordre (§§ 21, 30, 31). -/
  | h154_lydighet
  /-- Funn 1: selvendring av endringsparagrafen (§ 112 / § 121). -/
  | h1_selvendring
  /-- Arverett for eldre søster (§ 6): overgang fra mannslinje til kjønnsnøytral arv i 1990. -/
  | h_arvefølgeKvinne
  /-- Grunnlovsfestet prøvingsplikt etter § 89 ved grunnlovsstridig lov. -/
  | h_prøvingsplikt89
  deriving DecidableEq, Repr

def alleHistoriskeTemaer : List HistoriskTema :=
  [ .h145_utjevning
  , .h137_dommerfrist
  , .h148_religion
  , .h149_riksrettsmedlem
  , .h140_justitiarius
  , .h143_inhabilDommer
  , .h154_lydighet
  , .h1_selvendring
  , .h_arvefølgeKvinne
  , .h_prøvingsplikt89 ]

theorem antallHistoriskeTemaer : alleHistoriskeTemaer.length = 10 := rfl

/-- Utfall for et tema i et historisk grunnlovssnitt. -/
inductive HistoriskUtfall where
  /-- Regelen/institusjonen som utløser temaet fantes ikke i dette grunnlovssnittet. -/
  | ikkeRelevant
  /-- Regelsettet i dette snittet er konsistent uten åpen konflikt. -/
  | konsistent
  /-- Regelsettet etterlater et uregulert hull under valgt tolkning. -/
  | hull
  /-- En adgang/kompetanse i snittet sperres av en sterkere bindende regel. -/
  | tomRegel
  /-- Bindende regler i dette snittet stenger alle lovlige handlingsvalg. -/
  | motstrid
  deriving DecidableEq, Repr

def fraKartUtfall : NormativUtfall → HistoriskUtfall
  | .konsistent => .konsistent
  | .hull => .hull
  | .tomRegel => .tomRegel
  | .motstrid => .motstrid

/-- Evaluer et tema i et gitt historisk snitt `s` under tolkningsprofil `p`.
    Der reglene er til stede, brukes det eksakte førsteordens normsettet fra
    `Konsistenskart` / `Normer`. -/
def vurderHistorisk (s : Snitt) (p : Tolkningsprofil) (t : HistoriskTema) : HistoriskUtfall :=
  let r := reglerFor s
  match t with
  | .h145_utjevning =>
    if r.utjevningsmandater == 0 || r.sperregrenseProsent == 0 then
      .ikkeRelevant
    else
      fraKartUtfall (evaluerSituasjon p .s145_utjevning)
  | .h137_dommerfrist =>
    if !r.rimeligTid95 && !r.dommerInnstilling90 then
      .ikkeRelevant
    else if !r.dommerInnstilling90 then
      -- I 2014 fantes § 95 (rimelig tid), men ikke grunnlovsfestet innstillingsråd i § 90:
      -- Kongen kunne utnevne uten innstilling, slik at ingen konflikt oppsto.
      .konsistent
    else
      fraKartUtfall (evaluerSituasjon p .s137_dommerfrist)
  | .h148_religion =>
    if !r.religionsfrihetGrunnlovsfestet then
      -- Før 1964 fantes § 4 uten motstående grunnlovsfestet religionsfrihet i § 16.
      .konsistent
    else
      fraKartUtfall (evaluerSituasjon p .s148_religion)
  | .h149_riksrettsmedlem =>
    match r.riksrett with
    | .lagtingOgHøyesterett => .ikkeRelevant
    | .seksValgteOgFemHR => fraKartUtfall (evaluerSituasjon p .s149_riksrettsmedlem)
  | .h140_justitiarius =>
    match r.riksrett with
    | .lagtingOgHøyesterett => .ikkeRelevant
    | .seksValgteOgFemHR => fraKartUtfall (evaluerSituasjon p .s140_justitiarius)
  | .h143_inhabilDommer =>
    match r.riksrett with
    | .lagtingOgHøyesterett => .ikkeRelevant
    | .seksValgteOgFemHR => fraKartUtfall (evaluerSituasjon p .s143_inhabilDommer)
  | .h154_lydighet =>
    fraKartUtfall (evaluerSituasjon p .s154_lydighet)
  | .h1_selvendring =>
    fraKartUtfall (evaluerSituasjon p .s1_selvendring)
  | .h_arvefølgeKvinne =>
    match r.arveform with
    | .mannslinje =>
      -- Før 1990 forbyr § 6 kvinnelig arvefølge (søster er utelukket fra arverekken).
      .tomRegel
    | .kjønnsnøytralMedOvergang =>
      .konsistent
  | .h_prøvingsplikt89 =>
    if r.prøvingsrett89 then .konsistent else .ikkeRelevant

/-! ## Diakrone bevis: når oppsto eller forsvant hvert funn? -/

/-- Funn 145 (utjevningsmandater og 4 %-sperre vedtatt 10. mai 1988, første snitt
    1990) fantes ikke i 1814, 1884 eller 1905, men gir motstrid i 1990, 2014 og
    2026 under samtlige 4 096 tolkningsprofiler. -/
theorem funn145_oppsto_i_1990 (p : Tolkningsprofil) :
    vurderHistorisk .s1814 p .h145_utjevning = .ikkeRelevant ∧
    vurderHistorisk .s1884 p .h145_utjevning = .ikkeRelevant ∧
    vurderHistorisk .s1905 p .h145_utjevning = .ikkeRelevant ∧
    vurderHistorisk .s1990 p .h145_utjevning = .motstrid ∧
    vurderHistorisk .s2014 p .h145_utjevning = .motstrid ∧
    vurderHistorisk .s2026 p .h145_utjevning = .motstrid := by
  simp [vurderHistorisk, reglerFor, fraKartUtfall, bro_s145_utjevning]

/-- Funn 137 oppsto først mellom 2014 og 2026 (da § 90 fikk krav om uavhengig
    innstillingsråd 21. mai 2024): i 1814–1990 fantes verken § 95 eller rådet,
    og i 2014 var saken konsistent fordi § 90 ennå ikke stengte utnevnelsen. -/
theorem funn137_oppsto_etter_2014 (p : Tolkningsprofil) :
    vurderHistorisk .s1814 p .h137_dommerfrist = .ikkeRelevant ∧
    vurderHistorisk .s1884 p .h137_dommerfrist = .ikkeRelevant ∧
    vurderHistorisk .s1905 p .h137_dommerfrist = .ikkeRelevant ∧
    vurderHistorisk .s1990 p .h137_dommerfrist = .ikkeRelevant ∧
    vurderHistorisk .s2014 p .h137_dommerfrist = .konsistent := by
  simp [vurderHistorisk, reglerFor]

/-- Under streng lesning av § 90 (`dommer90 = .alle`) blir funn 137 motstrid i 2026. -/
theorem funn137_motstrid_2026_streng :
    vurderHistorisk .s2026 strengOrdlyd .h137_dommerfrist = .motstrid := by
  decide

/-- Funn 148 (§ 4 mot § 16) kunne ikke oppstå før religionsfriheten ble
    grunnlovsfestet i 1964: i 1814–1905 er temaet konsistent under alle profiler,
    mens det under `likVern` blir motstrid fra 1990-snittet. -/
theorem funn148_oppsto_mellom_1905_og_1990 (p : Tolkningsprofil) :
    vurderHistorisk .s1814 p .h148_religion = .konsistent ∧
    vurderHistorisk .s1884 p .h148_religion = .konsistent ∧
    vurderHistorisk .s1905 p .h148_religion = .konsistent := by
  simp [vurderHistorisk, reglerFor]

theorem funn148_motstrid_fra_1990_streng :
    vurderHistorisk .s1990 strengOrdlyd .h148_religion = .motstrid ∧
    vurderHistorisk .s2014 strengOrdlyd .h148_religion = .motstrid ∧
    vurderHistorisk .s2026 strengOrdlyd .h148_religion = .motstrid := by
  decide

/-- Riksrettsspenningene (funn 140, 143 og 149) fantes ikke i 1814–1990 da
    Lagtinget og Høyesterett utgjorde Riksretten, og oppsto først etter
    2007-reformen (synlig i 2014 og 2026). -/
theorem riksrettSpenninger_oppsto_etter_1990 (p : Tolkningsprofil) :
    (∀ s ∈ [Snitt.s1814, .s1884, .s1905, .s1990],
      vurderHistorisk s p .h149_riksrettsmedlem = .ikkeRelevant ∧
      vurderHistorisk s p .h140_justitiarius = .ikkeRelevant ∧
      vurderHistorisk s p .h143_inhabilDommer = .ikkeRelevant) ∧
    vurderHistorisk .s2014 strengOrdlyd .h149_riksrettsmedlem = .motstrid ∧
    vurderHistorisk .s2014 strengOrdlyd .h140_justitiarius = .hull ∧
    vurderHistorisk .s2014 strengOrdlyd .h143_inhabilDommer = .hull := by
  refine ⟨?_, by decide, by decide, by decide⟩
  intro s hs
  rcases List.mem_cons.mp hs with rfl | hs
  · simp [vurderHistorisk, reglerFor]
  rcases List.mem_cons.mp hs with rfl | hs
  · simp [vurderHistorisk, reglerFor]
  rcases List.mem_cons.mp hs with rfl | hs
  · simp [vurderHistorisk, reglerFor]
  rcases List.mem_cons.mp hs with rfl | hs
  · simp [vurderHistorisk, reglerFor]
  cases hs

/-- Funn 1 (selvendring av § 112/§ 121) og funn 154 (lydighetsplikt i §§ 21, 30, 31)
    er til stede i alle seks historiske snitt fra 1814 til 2026. -/
theorem selvendring_og_lydighet_fra_1814 :
    (∀ s ∈ alleSnitt, vurderHistorisk s åpenEndring .h1_selvendring = .hull) ∧
    (∀ s ∈ alleSnitt, vurderHistorisk s nærliggende .h1_selvendring = .konsistent) ∧
    (∀ s ∈ alleSnitt, vurderHistorisk s strengOrdlyd .h154_lydighet = .motstrid) := by
  decide

/-- Kjønnsnøytral arvefølge (§ 6) endrer stillingen for eldre søster fra 1990,
    i samsvar med overgangsgrensen i `Grunnloven.Arv.eldsteFørstFra1990`. -/
theorem arvefølge_endret_i_1990 (p : Tolkningsprofil) :
    vurderHistorisk .s1814 p .h_arvefølgeKvinne = .tomRegel ∧
    vurderHistorisk .s1884 p .h_arvefølgeKvinne = .tomRegel ∧
    vurderHistorisk .s1905 p .h_arvefølgeKvinne = .tomRegel ∧
    vurderHistorisk .s1990 p .h_arvefølgeKvinne = .konsistent ∧
    vurderHistorisk .s2014 p .h_arvefølgeKvinne = .konsistent ∧
    vurderHistorisk .s2026 p .h_arvefølgeKvinne = .konsistent := by
  simp [vurderHistorisk, reglerFor]

/-- § 89 (eksplisitt prøvingsplikt) fantes ikke i grunnlovsteksten ved
    200-årsjubileet i mai 2014, men ble kodifisert 1. juni 2015 (aktiv i 2026). -/
theorem prøvingsplikt89_kodifisert_etter_2014 (p : Tolkningsprofil) :
    vurderHistorisk .s2014 p .h_prøvingsplikt89 = .ikkeRelevant ∧
    vurderHistorisk .s2026 p .h_prøvingsplikt89 = .konsistent := by
  simp [vurderHistorisk, reglerFor]

/-- Stortingets representanttall vokste monotont fra 1814 til 2026 (100 → 114 → 117 → 165 → 169 → 169). -/
theorem representanter_monotont :
    (reglerFor .s1814).representanter ≤ (reglerFor .s1884).representanter ∧
    (reglerFor .s1884).representanter ≤ (reglerFor .s1905).representanter ∧
    (reglerFor .s1905).representanter ≤ (reglerFor .s1990).representanter ∧
    (reglerFor .s1990).representanter ≤ (reglerFor .s2014).representanter ∧
    (reglerFor .s2014).representanter = (reglerFor .s2026).representanter := by
  decide

/-- Eksakt broteorem mot milepæl 4 (`Grunnloven.Konsistenskart`):
    For alle 4 096 tolkningsprofiler samsvarer 2026-snittet på samtlige åtte
    delte situasjoner ordrett med `Konsistenskart.evaluerSituasjon`. -/
theorem snitt2026_samsvarer_med_konsistenskart (p : Tolkningsprofil) :
    vurderHistorisk .s2026 p .h145_utjevning = fraKartUtfall (evaluerSituasjon p .s145_utjevning) ∧
    vurderHistorisk .s2026 p .h137_dommerfrist = fraKartUtfall (evaluerSituasjon p .s137_dommerfrist) ∧
    vurderHistorisk .s2026 p .h148_religion = fraKartUtfall (evaluerSituasjon p .s148_religion) ∧
    vurderHistorisk .s2026 p .h149_riksrettsmedlem = fraKartUtfall (evaluerSituasjon p .s149_riksrettsmedlem) ∧
    vurderHistorisk .s2026 p .h140_justitiarius = fraKartUtfall (evaluerSituasjon p .s140_justitiarius) ∧
    vurderHistorisk .s2026 p .h143_inhabilDommer = fraKartUtfall (evaluerSituasjon p .s143_inhabilDommer) ∧
    vurderHistorisk .s2026 p .h154_lydighet = fraKartUtfall (evaluerSituasjon p .s154_lydighet) ∧
    vurderHistorisk .s2026 p .h1_selvendring = fraKartUtfall (evaluerSituasjon p .s1_selvendring) := by
  simp [vurderHistorisk, reglerFor]

/-- Antall aktive motstrider i et snitt under profil `p` blant de ti sporede temaene. -/
def antallMotstridISnitt (s : Snitt) (p : Tolkningsprofil) : Nat :=
  (alleHistoriskeTemaer.filter (fun t => vurderHistorisk s p t == .motstrid)).length

/-- Under `nærliggende` tolkningsprofil hadde 1814–1905 null registrerte motstrider
    blant de ti sporede temaene, mens 1990–2026 har én (funn 145). -/
theorem motstridsutvikling_nærliggende :
    antallMotstridISnitt .s1814 nærliggende = 0 ∧
    antallMotstridISnitt .s1884 nærliggende = 0 ∧
    antallMotstridISnitt .s1905 nærliggende = 0 ∧
    antallMotstridISnitt .s1990 nærliggende = 1 ∧
    antallMotstridISnitt .s2014 nærliggende = 1 ∧
    antallMotstridISnitt .s2026 nærliggende = 1 := by
  decide

/-- Under `strengOrdlyd` vokser antall motstrider blant de ti sporede temaene
    i takt med grunnlovsreformene: 1 (1814–1905) → 3 (1990) → 4 (2014) → 5 (2026). -/
theorem motstridsutvikling_streng :
    antallMotstridISnitt .s1814 strengOrdlyd = 1 ∧
    antallMotstridISnitt .s1884 strengOrdlyd = 1 ∧
    antallMotstridISnitt .s1905 strengOrdlyd = 1 ∧
    antallMotstridISnitt .s1990 strengOrdlyd = 3 ∧
    antallMotstridISnitt .s2014 strengOrdlyd = 4 ∧
    antallMotstridISnitt .s2026 strengOrdlyd = 5 := by
  decide

end Grunnloven.Historikk
