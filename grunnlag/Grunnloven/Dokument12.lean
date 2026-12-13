import Grunnloven.Lovlag
import Grunnloven.Konsistenskart

/-!
# Reelle grunnlovsforslag — Dokument 12-laboratorium for 2025–2029 (milepæl 7)

Denne modulen bygger videre på `Grunnloven.Lovlag` (milepæl 5) og
`Grunnloven.Konsistenskart` (milepæl 4) for å modellere ti reelle, fremsatte
*Dokument 12*-grunnlovsforslag fra stortingssesjonen 2023–2024 til behandling
i stortingsperioden 2025–2029 (jf. `kilder/dokument12_2025_2029.json`).

For hvert forslag kontrolleres to lag maskinelt i Lean:

1. **Lovlaget (`Lovlag.lean`):** Hvilke av de 15 navngitte lovinstansene på
   tvers av `Valglov`, `Domstollov`, `Forretningsorden`, `Riksrettslov` og
   `Menneskerettslov` som forblir gyldige, rokkes eller krever lovtilpasning
   (`blirUgyldig`), eller åpnes (`blirGyldig`) dersom forslaget vedtas.
2. **Konsistenskartet (`Konsistenskart.lean`):** Hvordan forslaget påvirker de
   14 dokumenterte grunnlovssituasjonene over samtlige 4 096 tolkningsprofiler —
   hvilke motstrider, hull eller tomme regler som løses (eller midlertidig
   fravikes ved nødderogasjon), og hvilke som består.

Hovedfunn bevist i modulen:
- `ingenDok12LøserFunn145`: Intet av de ti reelle Dokument 12-forslagene løser
  funn 145 (§§ 57 og 59) under noen av de 4 096 tolkningsprofilene.
- `dok12_27_skjerper145Grense`: Dokument 12:27 (5 % sperregrense) rokker ved
  gjeldende valglov, og overgang fra 4 % til 5 % er strengt strengere: 20 like
  store partier klarer 5 %, mens 21 faller under 5 % (selv om 21–25 like store
  partier klarer dagens 4 %, og først 26 faller under 4 %).
- `dok12_34_løser148`: Dokument 12:34 (oppheving av § 4) gjør funn 148 (§§ 4 og
  16) konsistent i alle 4 096 profiler og løser motstriden i alle 2 048 profiler
  med likt religionsfrihetsvern (`p.religion = .likVern`).
- `dok12_13_løserTreFunn`: Dokument 12:13 (republikk) gjør funn 148 (§ 4), funn
  151 (§ 35) og funn 154 (§ 21) konsistente i alle 4 096 profiler (og løser dem
  eksakt der de tidligere utgjorde en spenning), men både funn 145 og funn 137
  består (gitt at omformuleringen av §§ 86, 90 og 121 ikke endrer disse).
- `dok12_15_stengerToVedtakISammePeriode`: Dokument 12:15 (§ 121-prosedyre med
  frist på 2. storting) utelukker to påfølgende vedtak i samme valgperiode under
  samme forutsetninger som i `Valgkrav.lean`, men løser ikke `s1_selvendring`.
- `dok12_19_derogasjonSkiller95Fra16Og145`: Dokument 12:19 Alternativ 1 (ny
  § 113 b) løser ingen motstrid i normalsituasjon. Ved vedtatt derogasjon
  (inntil 30 dager om gangen) kan § 95 første ledd (funn 137) midlertidig
  fravikes, mens § 16 første punktum (funn 148) er uttrykkelig ufravikelig og
  §§ 57 og 59 (funn 145) er strukturregler utenfor rettighetsderogasjonen.

Modellen prøver bare de grunnlovsrelevante vilkårene som er formalisert i
`Lovlag` og `Konsistenskart`, og avgjør verken politiske vurderinger eller
gjeldende lovtolkning.
-/

namespace Grunnloven.Dokument12

open Grunnloven.Lovlag Grunnloven.Konsistenskart
open Grunnloven.Normer Grunnloven.Tolkningsprofiler
open Grunnloven.Domstoler Grunnloven.Prins Grunnloven.Riket

/-! ## 1. De ti reelle Dokument 12-forslagene (2023–2024 → 2025–2029) -/

/-- Stortingets behandlingsstatus per desember 2026 for forslag fremsatt i 2023–2024. -/
inductive Behandlingsstatus where
  | tilBehandling
  | forkastet
  | vedtatt
  deriving DecidableEq, Repr

/-- Modus for prøving av derogasjonshjemmelen i Dokument 12:19 Alternativ 1 (ny § 113 b). -/
inductive NødtilstandModus where
  /-- Normal statsdrift uten vedtatt derogasjon etter § 113 b. -/
  | normal
  /-- Vedtatt derogasjon (inntil 30 dager om gangen) med 2/3 flertall i krig/nødtilstand. -/
  | vedtattDerogasjon30Dager
  deriving DecidableEq, Repr

/-- Ti reelle Dokument 12-grunnlovsforslag fra sesjonen 2023–2024 til behandling
    i stortingsperioden 2025–2029. -/
inductive Dokument12Id where
  /-- Dokument 12:35 (2023–2024), sak 100034: §§ 12, 50 og 61 (16 års stemmerettsalder). -/
  | dok12_35_stemmerett16
  /-- Dokument 12:27 (2023–2024), sak 100026: § 59 tredje ledd (5 % sperregrense). -/
  | dok12_27_sperregrense5
  /-- Dokument 12:39 (2023–2024), sak 100038: § 90 første ledd nynorsk (stor «K» i Kongen). -/
  | dok12_39_nynorsk90
  /-- Dokument 12:41 (2023–2024), sak 100055: § 89 nytt annet ledd (Høyesteretts initiativrett). -/
  | dok12_41_initiativ89
  /-- Dokument 12:17 (2023–2024), sak 100016: §§ 49 og 76 nytt fjerde ledd (rådgivende folkeavstemning). -/
  | dok12_17_folkeavstemning76
  /-- Dokument 12:19 (2023–2024), sak 100018: ny § 113 b Alt. 1 (derogasjon ved krig/nødtilstand). -/
  | dok12_19_derogasjon113b
  /-- Dokument 12:15 (2023–2024), sak 100014: § 121 (tverrpolitisk prosedyre, frist 2. storting). -/
  | dok12_15_prosedyre121
  /-- Dokument 12:34 (2023–2024), sak 100033: §§ 2, 4, 9, 16, 44 og ny § 99 (opphever § 4). -/
  | dok12_34_statKirke
  /-- Dokument 12:13 (2023–2024), sak 100012: om republikk (opphever §§ 4 og 35, endrer § 21 m.fl.). -/
  | dok12_13_republikk
  /-- Dokument 12:16 (2023–2024), sak 100015: § 41 nytt annet punktum (vedtatt 3.11.2026). -/
  | dok12_16_regent41
  deriving DecidableEq, Repr

/-- Alle ti reelle Dokument 12-forslag i fast visningsrekkefølge. -/
def alleDokument12 : List Dokument12Id :=
  [ .dok12_35_stemmerett16
  , .dok12_27_sperregrense5
  , .dok12_39_nynorsk90
  , .dok12_41_initiativ89
  , .dok12_17_folkeavstemning76
  , .dok12_19_derogasjon113b
  , .dok12_15_prosedyre121
  , .dok12_34_statKirke
  , .dok12_13_republikk
  , .dok12_16_regent41 ]

theorem antallDokument12 : alleDokument12.length = 10 := rfl

/-- Stortingets offisielle saksnummer (`sakid` i `data.stortinget.no`) for hvert forslag. -/
def sakIdFor : Dokument12Id → Nat
  | .dok12_35_stemmerett16 => 100034
  | .dok12_27_sperregrense5 => 100026
  | .dok12_39_nynorsk90 => 100038
  | .dok12_41_initiativ89 => 100055
  | .dok12_17_folkeavstemning76 => 100016
  | .dok12_19_derogasjon113b => 100018
  | .dok12_15_prosedyre121 => 100014
  | .dok12_34_statKirke => 100033
  | .dok12_13_republikk => 100012
  | .dok12_16_regent41 => 100015

/-- Registrert behandlingsstatus per desember 2026. -/
def statusFor : Dokument12Id → Behandlingsstatus
  | .dok12_35_stemmerett16 => .tilBehandling
  | .dok12_27_sperregrense5 => .tilBehandling
  | .dok12_39_nynorsk90 => .tilBehandling
  | .dok12_41_initiativ89 => .tilBehandling
  | .dok12_17_folkeavstemning76 => .tilBehandling
  | .dok12_19_derogasjon113b => .tilBehandling
  | .dok12_15_prosedyre121 => .forkastet
  | .dok12_34_statKirke => .forkastet
  | .dok12_13_republikk => .forkastet
  | .dok12_16_regent41 => .vedtatt

/-! ## 2. Konsekvenskontroll mot de fem lovgrensesnittene (`Lovlag.lean`) -/

/-- Hypotetisk valglov tilpasset Dokument 12:27 (5 % sperregrense for utjevningsmandater). -/
@[instance_reducible]
def valglovFemProsent : Valglov where
  navn := "Valglov med 5 % sperregrense (tilpasset Dok. 12:27)"
  stemmerettsalder := 18
  manntallVedLov := true
  fremgangsmåteVedLov := true
  harUtenlandsregler := true
  totaltAntallMandater := 169
  antallValgdistrikter := 19
  utjevningsmandater := 19
  sperregrenseProsent := 5
  kreverAlleDistrikter := true
  reserveregelUtjevningUtenSperre := false

/-- Beregnbar grunnlovskontroll for en vilkårlig `Valglov` under et Dokument 12-forslag. -/
def prøvValglovUnderDok12 (d : Dokument12Id) (L : Valglov) : Bool :=
  let kravAlder := match d with | .dok12_35_stemmerett16 => 16 | _ => 18
  let kravSperre := match d with | .dok12_27_sperregrense5 => 5 | _ => 4
  decide (L.stemmerettsalder = kravAlder) &&
    L.manntallVedLov &&
    L.fremgangsmåteVedLov &&
    decide (L.totaltAntallMandater = 169) &&
    decide (L.antallValgdistrikter = 19) &&
    decide (L.utjevningsmandater = 19) &&
    decide (L.sperregrenseProsent = kravSperre) &&
    L.kreverAlleDistrikter &&
    !L.reserveregelUtjevningUtenSperre

/-- Eksplisitt registrert egenskap for om en av de 15 navngitte lovinstansene har
    prosessuell hjemmel for abstrakt initiativprøving i Høyesterett (jf. Dok. 12:41).
    Ingen av de tre eksisterende `Domstollov`-instansene (som speiler kravet om
    konkret tvist) har slik hjemmel. -/
def harAbstraktPrøvingshjemmel : LovInstansId → Bool
  | _ => false

/-- Eksplisitt registrert egenskap for om en av de 15 navngitte lovinstansene har
    vedtakssperre ved krevd rådgivende folkeavstemning (jf. Dok. 12:17).
    Ingen av de tre eksisterende `Forretningsorden`-instansene har slik regel. -/
def harFolkeavstemningSperre : LovInstansId → Bool
  | _ => false

/-- Evaluer om en av de 15 navngitte lovinstansene fra `Lovlag.lean` oppfyller
    Grunnloven (og tilhørende tilpasningskrav) under tolkningslesning (`t90`, `s`)
    og Dokument 12-forslag `d`.

    Merknad om tilpasningsforutsetningene for 12:41 og 12:17:
    - Under `dok12_41_initiativ89` (§ 89 nytt annet ledd) og `dok12_17_folkeavstemning76`
      (§ 76 nytt fjerde ledd) blir en taus vanlig lov eller forretningsorden ikke
      nødvendigvis ugyldig i sin helhet, men krever prosessuell lovtilpasning (og
      viker der den avskjærer grunnlovsregelen). I denne boolske kontrollen fanges
      dette opp ved at `prøvInstansUnderDok12` krever `harAbstraktPrøvingshjemmel`
      henholdsvis `harFolkeavstemningSperre` i tillegg til grunnkravene. -/
def prøvInstansUnderDok12 (t90 : Dommerbegrep) (s : Sammensetning)
    (d : Dokument12Id) (id : LovInstansId) : Bool :=
  match d with
  | .dok12_35_stemmerett16 =>
    prøvInstansUnder t90 s .senkStemmerettTil16 id
  | .dok12_27_sperregrense5 =>
    match id with
    | .valgGjeldende => prøvValglovUnderDok12 .dok12_27_sperregrense5 valgloven2023
    | .valgReserveregel => prøvValglovUnderDok12 .dok12_27_sperregrense5 valglovMedReserveregel
    | .valgAlder16 => prøvValglovUnderDok12 .dok12_27_sperregrense5 valglovSenketAlder
    | _ => prøvInstansUnder t90 s .ingenEndring id
  | .dok12_41_initiativ89 =>
    match id with
    | .domstolGjeldende | .domstolStrengInnstilling | .domstolAlder67 =>
      prøvInstansUnder t90 s .ingenEndring id && harAbstraktPrøvingshjemmel id
    | _ => prøvInstansUnder t90 s .ingenEndring id
  | .dok12_17_folkeavstemning76 =>
    match id with
    | .ordenGjeldende | .ordenHurtiglov | .ordenLavtOppmøte =>
      prøvInstansUnder t90 s .ingenEndring id && harFolkeavstemningSperre id
    | _ => prøvInstansUnder t90 s .ingenEndring id
  | .dok12_39_nynorsk90
  | .dok12_19_derogasjon113b
  | .dok12_15_prosedyre121
  | .dok12_34_statKirke
  | .dok12_13_republikk
  | .dok12_16_regent41 =>
    prøvInstansUnder t90 s .ingenEndring id

/-- Effekt av et reelt Dokument 12-forslag på en av de 15 navngitte lovinstansene. -/
def vurderDok12LovEffekt (t90 : Dommerbegrep) (s : Sammensetning)
    (d : Dokument12Id) (id : LovInstansId) : ForslagEffekt :=
  match prøvInstansUnder t90 s .ingenEndring id, prøvInstansUnderDok12 t90 s d id with
  | true, true => .uendretGyldig
  | true, false => .blirUgyldig
  | false, true => .blirGyldig
  | false, false => .forblirUgyldig

/-- Antall av de 15 lovinstansene som får en gitt effekt av Dokument 12-forslag `d`. -/
def antallDok12LovEffekt (t90 : Dommerbegrep) (s : Sammensetning)
    (d : Dokument12Id) (eff : ForslagEffekt) : Nat :=
  (alleLovInstanser.filter fun id => vurderDok12LovEffekt t90 s d id == eff).length

/-! ## 3. Konsekvenskontroll mot konsistenskartet (`Konsistenskart.lean`) -/

/-- Klassifisering av rettslig grunnlag under Dokument 12:19 Alternativ 1 (ny § 113 b):
    - `ufravikeligRettighet`: uttrykkelig fredet i § 113 b («§§ 16 første punktum om
      religionsfrihet, 49 første ledd andre punktum om valg, 93 med unntak av
      tvangsarbeid, 95 andre ledd, 96 og 97 i spørsmål om straff»).
    - `fravikeligRettighet`: individuell rettighet som kan fravikes i inntil 30 dager
      om gangen ved 2/3-vedtak i krig/nødtilstand (her: § 95 første ledd, rimelig tid).
    - `strukturregelUtenfor113b`: statsrettslig organisasjons- eller kompetanseregel
      som ikke er en individuell rettighet og derfor ikke omfattes av § 113 b
      (herunder §§ 57 og 59 om mandatfordeling og sperregrense). -/
inductive Derogasjonsstatus113b where
  | ufravikeligRettighet
  | fravikeligRettighet
  | strukturregelUtenfor113b
  deriving DecidableEq, Repr

/-- Derogasjonsstatus under Dokument 12:19 Alternativ 1 for hver av de 14 situasjonene. -/
def derogasjonsstatus113b : Situasjon → Derogasjonsstatus113b
  | .s137_dommerfrist => .fravikeligRettighet
  | .s148_religion => .ufravikeligRettighet
  | _ => .strukturregelUtenfor113b

/-- Normsett for situasjon `s` under tolkningsprofil `p`, Dokument 12-forslag `d`
    og nødtilstandsmodus `m`. -/
def normsettUnderDok12 (m : NødtilstandModus) (p : Tolkningsprofil)
    (d : Dokument12Id) (s : Situasjon) : List (Norm String Sakshandling) :=
  match d, s with
  | .dok12_34_statKirke, .s148_religion =>
    -- § 4 oppheves: bekjennelsesplikten forsvinner, mens § 16 religionsfrihet består.
    [ lagNorm "p16_religionsfrihet" "§ 16" .vern "Monarken" (fun h => h == .primær) 0 ]
  | .dok12_13_republikk, .s148_religion =>
    -- § 4 oppheves i republikkforslaget.
    [ lagNorm "p16_religionsfrihet" "§ 16" .vern "Monarken" (fun h => h == .primær) 0 ]
  | .dok12_13_republikk, .s151_tronarvingSete =>
    -- § 35 oppheves sammen med monarkiet: ingen tronarving-tillatelse som sperres av § 12.
    []
  | .dok12_13_republikk, .s154_lydighet =>
    -- § 21 endres til utelukkende «lydighets- og troskapsplikt til konstitusjonen».
    [ lagNorm "p21_grunnlov" "§ 21" .forbud "Embetsmann" (fun h => h == .primær) 1 ]
  | .dok12_19_derogasjon113b, sit =>
    -- Ny § 113 b Alt. 1: bare situasjoner med `fravikeligRettighet` påvirkes under
    -- vedtatt 30-dagers nødderogasjon. Verken `ufravikeligRettighet` (§ 16 første
    -- punktum) eller `strukturregelUtenfor113b` (§§ 57 og 59) kan fravikes.
    match derogasjonsstatus113b sit, m with
    | .fravikeligRettighet, .vedtattDerogasjon30Dager =>
      [ lagNorm "p90_innstilling" "§ 90" .forbud "Kongen i statsråd" (fun h => h == .primær) ] ++
      (if p.dommer90 == .alle then
        [ lagNorm "p90_konstituert" "§ 90" .forbud "Kongen i statsråd" (fun h => h == .alternativ) ]
       else [])
    | _, _ => normsettFor p sit
  | _, _ =>
    normsettFor p s

/-- Evaluer én situasjon i konsistenskartet under Dokument 12-forslag `d`. -/
def evaluerDok12Situasjon (m : NødtilstandModus) (p : Tolkningsprofil)
    (d : Dokument12Id) (s : Situasjon) : NormativUtfall :=
  klassifiserNormsett (normsettUnderDok12 m p d s) alleSakshandlinger (oppgaveLøsbar p s)

/-- Klassifisering av hvordan Dokument 12-forslag `d` endrer en situasjon i
    konsistenskartet sammenlignet med gjeldende Grunnlov (`evaluerSituasjon p s`). -/
inductive KartEndring where
  /-- Samme normative utfall som under gjeldende Grunnlov. -/
  | uendret
  /-- En tidligere motstrid, hull eller tom regel blir konsistent (eller midlertidig
      fraveket ved vedtatt nødderogasjon etter § 113 b). -/
  | løst
  /-- En tidligere konsistent situasjon får en ny motstrid, hull eller tom regel. -/
  | nySpenning
  /-- Utfall endrer seg mellom to ikke-konsistente kategorier. -/
  | endretSpenning
  deriving DecidableEq, Repr

def vurderKartEndring (m : NødtilstandModus) (p : Tolkningsprofil)
    (d : Dokument12Id) (s : Situasjon) : KartEndring :=
  let før := evaluerSituasjon p s
  let etter := evaluerDok12Situasjon m p d s
  if før == etter then .uendret
  else if etter == .konsistent then .løst
  else if før == .konsistent then .nySpenning
  else .endretSpenning

/-- Teller hvor mange situasjoner som har utfall `u` under Dokument 12-forslag `d`. -/
def antallDok12Utfall (m : NødtilstandModus) (p : Tolkningsprofil)
    (d : Dokument12Id) (u : NormativUtfall) : Nat :=
  (alleSituasjoner.filter fun s => evaluerDok12Situasjon m p d s == u).length

/-- Teller hvor mange tidligere spenninger som løses (eller midlertidig fravikes) av `d`. -/
def antallLøst (m : NødtilstandModus) (p : Tolkningsprofil) (d : Dokument12Id) : Nat :=
  (alleSituasjoner.filter fun s => vurderKartEndring m p d s == .løst).length

/-- Teller hvor mange nye spenninger som skapes av Dokument 12-forslag `d`. -/
def antallNySpenning (m : NødtilstandModus) (p : Tolkningsprofil) (d : Dokument12Id) : Nat :=
  (alleSituasjoner.filter fun s => vurderKartEndring m p d s == .nySpenning).length

/-! ## 4. Hovedteoremer over lovlaget og alle 4 096 tolkningsprofiler -/

/-- De fire utfallskategoriene partisjonerer alltid alle 14 situasjonene for
    ethvert Dokument 12-forslag, enhver profil og begge nødtilstandsmodi. -/
theorem dok12_kartSumFjorten (m : NødtilstandModus) (p : Tolkningsprofil) (d : Dokument12Id) :
    antallDok12Utfall m p d .konsistent + antallDok12Utfall m p d .motstrid +
      antallDok12Utfall m p d .hull + antallDok12Utfall m p d .tomRegel = 14 := by
  have h : ∀ l : List Situasjon,
      (l.filter (fun s => evaluerDok12Situasjon m p d s == .konsistent)).length +
      (l.filter (fun s => evaluerDok12Situasjon m p d s == .motstrid)).length +
      (l.filter (fun s => evaluerDok12Situasjon m p d s == .hull)).length +
      (l.filter (fun s => evaluerDok12Situasjon m p d s == .tomRegel)).length = l.length := by
    intro l
    induction l with
    | nil => rfl
    | cons x xs ih =>
      have hbeq : ∀ a b : NormativUtfall, (a == b) = decide (a = b) := fun _ _ => rfl
      cases hx : evaluerDok12Situasjon m p d x <;>
        simp [List.filter, hx, hbeq] at ih ⊢ <;>
        omega
  simpa [antallDok12Utfall, antallSituasjoner] using h alleSituasjoner

/-- Globalt hovedfunn: Intet av de ti reelle Dokument 12-forslagene fra 2023–2024
    løser funn 145 (§§ 57 og 59) — under noen av de 4 096 tolkningsprofilene,
    heller ikke ved vedtatt derogasjon etter Dokument 12:19 (fordi §§ 57 og 59
    er strukturregler utenfor rettighetsderogasjonen i § 113 b). -/
theorem ingenDok12LøserFunn145 (m : NødtilstandModus) (p : Tolkningsprofil) (d : Dokument12Id) :
    evaluerDok12Situasjon m p d .s145_utjevning = .motstrid := by
  cases d <;> rfl

/-- Enhver kombinasjon av reelt Dokument 12-forslag og tolkningsprofil beholder
    minst én motstrid i konsistenskartet (funn 145). -/
theorem minstÉnMotstridAlleDok12 (m : NødtilstandModus) (p : Tolkningsprofil) (d : Dokument12Id) :
    1 ≤ antallDok12Utfall m p d .motstrid := by
  unfold antallDok12Utfall alleSituasjoner
  simp [ingenDok12LøserFunn145 m p d]

/-- Intet av de ti reelle Dokument 12-forslagene innfører noen ny motstrid, hull
    eller tom regel blant de 14 dokumenterte situasjonene i konsistenskartet. -/
theorem ingenDok12SkaperNySpenning (m : NødtilstandModus) (p : Tolkningsprofil)
    (d : Dokument12Id) (s : Situasjon) :
    vurderKartEndring m p d s ≠ .nySpenning := by
  have hSame : evaluerDok12Situasjon m p d s = evaluerSituasjon p s →
      vurderKartEndring m p d s ≠ .nySpenning := by
    intro h
    simp [vurderKartEndring, h]
  have hKons : evaluerDok12Situasjon m p d s = .konsistent →
      vurderKartEndring m p d s ≠ .nySpenning := by
    intro h
    unfold vurderKartEndring
    rw [h]
    cases evaluerSituasjon p s <;> decide
  cases d with
  | dok12_34_statKirke =>
    cases s with
    | s148_religion => exact hKons rfl
    | _ => exact hSame rfl
  | dok12_13_republikk =>
    cases s with
    | s148_religion => exact hKons rfl
    | s151_tronarvingSete => exact hKons rfl
    | s154_lydighet => exact hKons rfl
    | _ => exact hSame rfl
  | dok12_19_derogasjon113b =>
    cases s with
    | s137_dommerfrist =>
      cases m with
      | normal => exact hSame rfl
      | vedtattDerogasjon30Dager =>
        apply hKons
        cases h90 : p.dommer90 <;>
          simp [evaluerDok12Situasjon, normsettUnderDok12, derogasjonsstatus113b, oppgaveLøsbar, h90,
            klassifiserNormsett, harLovligValg, harTomRegel, erLovlig, bryterNorm,
            erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]
    | _ => exact hSame rfl
  | _ => exact hSame rfl

/-- I normalsituasjon (uten vedtatt § 113 b-nødderogasjon) løser intet av de ti
    reelle Dokument 12-forslagene funn 137 (§§ 90 og 95). -/
theorem ingenDok12LøserFunn137Normal (p : Tolkningsprofil) (d : Dokument12Id) :
    evaluerDok12Situasjon .normal p d .s137_dommerfrist = evaluerSituasjon p .s137_dommerfrist := by
  cases d <;> rfl

/-! ### Enkeltbevis per Dokument 12-forslag -/

/-- Dokument 12:35 (16 års stemmerettsalder) samsvarer eksakt med `senkStemmerettTil16`
    i `Lovlag.lean`: rokker ved gjeldende valglov og åpner for 16-års valglov. -/
theorem dok12_35_samsvarerMedLovlag (t90 : Dommerbegrep) (s : Sammensetning) (id : LovInstansId) :
    vurderDok12LovEffekt t90 s .dok12_35_stemmerett16 id =
      vurderForslagEffekt t90 s .senkStemmerettTil16 id := rfl

theorem dok12_35_rokkerValgloven (t90 : Dommerbegrep) (s : Sammensetning) :
    vurderDok12LovEffekt t90 s .dok12_35_stemmerett16 .valgGjeldende = .blirUgyldig ∧
    vurderDok12LovEffekt t90 s .dok12_35_stemmerett16 .valgAlder16 = .blirGyldig :=
  stemmerett16RokkerValgloven t90 s

/-- Dokument 12:27 (5 % sperregrense) rokker ved gjeldende valglov (4 %) og åpner
    for `valglovFemProsent` (som selv bryter dagens § 59). -/
theorem dok12_27_rokkerValgloven (t90 : Dommerbegrep) (s : Sammensetning) :
    vurderDok12LovEffekt t90 s .dok12_27_sperregrense5 .valgGjeldende = .blirUgyldig ∧
    prøvValglov valglovFemProsent = false ∧
    prøvValglovUnderDok12 .dok12_27_sperregrense5 valglovFemProsent = true := by
  cases t90 <;> cases s <;> decide

/-- Aritmetisk monotonitet og skarpe grenser for 5 % mot 4 % sperregrense (Dok. 12:27):
    - Enhver stemmeandel som klarer 5 % (`20 * s ≥ t`) klarer også dagens 4 % (`25 * s ≥ t`).
    - Under 5 % klarer 20 like store partier grensen (`20 * 1 ≥ 20`), mens 21 faller under
      (`20 * 1 < 21`) — enda 21–25 like store partier klarer dagens 4 % (`25 * 1 ≥ 25`) og
      først 26 like store partier faller under 4 % (`25 * 1 < 26`). -/
theorem dok12_27_skjerper145Grense :
    (∀ stemmer totalt : Nat, 20 * stemmer ≥ totalt → 25 * stemmer ≥ totalt) ∧
    (20 * 1 ≥ 20) ∧ (20 * 1 < 21) ∧ (25 * 1 ≥ 21) ∧ (25 * 1 ≥ 25) ∧ (25 * 1 < 26) := by
  refine ⟨fun s t h => by omega, by decide, by decide, by decide, by decide, by decide⟩

/-- Dokument 12:39 (stor «K» i Kongen i nynorsk § 90) er en ren språklig endring
    uten virkning på lovlaget eller konsistenskartet. -/
theorem dok12_39_renSpråkEndring (t90 : Dommerbegrep) (s : Sammensetning)
    (m : NødtilstandModus) (p : Tolkningsprofil) (sit : Situasjon) :
    prøvInstansUnderDok12 t90 s .dok12_39_nynorsk90 .domstolGjeldende =
      prøvInstansUnder t90 s .ingenEndring .domstolGjeldende ∧
    evaluerDok12Situasjon m p .dok12_39_nynorsk90 sit = evaluerSituasjon p sit := by
  exact ⟨rfl, rfl⟩

/-- Dokument 12:41 (Høyesteretts initiativrett i § 89): under forutsetningen om at
    prosesslovgivningen må gi hjemmel for abstrakt prøving (`harAbstraktPrøvingshjemmel`),
    krever gjeldende domstollov tilpasning under `faste`-lesningen, uten at noen av
    de 14 situasjonene i konsistenskartet endres. -/
theorem dok12_41_rokkerDomstolloven (s : Sammensetning)
    (m : NødtilstandModus) (p : Tolkningsprofil) (sit : Situasjon) :
    vurderDok12LovEffekt .faste s .dok12_41_initiativ89 .domstolGjeldende = .blirUgyldig ∧
    evaluerDok12Situasjon m p .dok12_41_initiativ89 sit = evaluerSituasjon p sit := by
  refine ⟨?_, rfl⟩
  cases s <;> decide

/-- Dokument 12:17 (rådgivende folkeavstemning med vedtakssperre i § 76): under
    forutsetningen om at forretningsordenen må innarbeide sperren
    (`harFolkeavstemningSperre`), krever dagens forretningsorden tilpasning, uten at
    noen av de 14 situasjonene i konsistenskartet endres. -/
theorem dok12_17_rokkerForretningsorden (t90 : Dommerbegrep) (s : Sammensetning)
    (m : NødtilstandModus) (p : Tolkningsprofil) (sit : Situasjon) :
    vurderDok12LovEffekt t90 s .dok12_17_folkeavstemning76 .ordenGjeldende = .blirUgyldig ∧
    evaluerDok12Situasjon m p .dok12_17_folkeavstemning76 sit = evaluerSituasjon p sit := by
  refine ⟨?_, rfl⟩
  cases t90 <;> cases s <;> decide

/-- Dokument 12:19 Alternativ 1 (ny § 113 b derogasjon):
    - I normalsituasjon løses ingen motstrid.
    - Under vedtatt derogasjon (inntil 30 dager om gangen) kan § 95 første ledd
      (`fravikeligRettighet`, funn 137) midlertidig fravikes, mens både § 16 første
      punktum (`ufravikeligRettighet`, funn 148 under `likVern`) og §§ 57 og 59
      (`strukturregelUtenfor113b`, funn 145) forblir upåvirket motstrid. -/
theorem dok12_19_derogasjonSkiller95Fra16Og145 (p : Tolkningsprofil)
    (h90 : p.dommer90 = .alle) (hRel : p.religion = .likVern) :
    derogasjonsstatus113b .s137_dommerfrist = .fravikeligRettighet ∧
    derogasjonsstatus113b .s148_religion = .ufravikeligRettighet ∧
    derogasjonsstatus113b .s145_utjevning = .strukturregelUtenfor113b ∧
    evaluerDok12Situasjon .normal p .dok12_19_derogasjon113b .s137_dommerfrist = .motstrid ∧
    evaluerDok12Situasjon .vedtattDerogasjon30Dager p .dok12_19_derogasjon113b .s137_dommerfrist = .konsistent ∧
    vurderKartEndring .vedtattDerogasjon30Dager p .dok12_19_derogasjon113b .s137_dommerfrist = .løst ∧
    evaluerDok12Situasjon .vedtattDerogasjon30Dager p .dok12_19_derogasjon113b .s145_utjevning = .motstrid ∧
    evaluerDok12Situasjon .vedtattDerogasjon30Dager p .dok12_19_derogasjon113b .s148_religion = .motstrid := by
  simp [derogasjonsstatus113b, evaluerDok12Situasjon, vurderKartEndring, evaluerSituasjon,
    normsettUnderDok12, normsettFor, oppgaveLøsbar, h90, hRel, klassifiserNormsett,
    anvendForrang, harLovligValg, harTomRegel, erLovlig, bryterNorm, erAdgang,
    harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Dokument 12:15 (tverrpolitisk § 121-prosedyre med frist 2. storting for både
    fremsettelse og avgjørelse): Under samme forutsetninger som i `Valgkrav.lean`
    (strengt ordnet rekke `v1 < f2 < v2`, umiddelbar virkning, selv under en
    hypotetisk oppheving av valgkravet, og uten å modellere 4.-stortings-tilrådingen)
    finnes ingen to-vedtaksplan innenfor `{1, 2}` i samme valgperiode.
    Samtidig beholder forslaget uendret 2/3-regel og løser ikke `s1_selvendring`. -/
theorem dok12_15_stengerToVedtakISammePeriode :
    ¬∃ v1 f2 v2 : Nat,
      1 ≤ v1 ∧ v1 ≤ 2 ∧ 1 ≤ f2 ∧ f2 ≤ 2 ∧ 1 ≤ v2 ∧ v2 ≤ 2 ∧ v1 < f2 ∧ f2 < v2 := by
  rintro ⟨v1, f2, v2, h1, h2, h3, h4, h5, h6, h7, h8⟩
  omega

theorem dok12_15_bevarerSelvendring (m : NødtilstandModus) (p : Tolkningsprofil) :
    evaluerDok12Situasjon m p .dok12_15_prosedyre121 .s1_selvendring =
      evaluerSituasjon p .s1_selvendring := rfl

/-- Dokument 12:34 (oppheving av § 4) gjør funn 148 (`s148_religion`) konsistent under
    samtlige 4 096 tolkningsprofiler, og løser motstriden nøyaktig når `p.religion = .likVern`. -/
theorem dok12_34_løser148 (m : NødtilstandModus) (p : Tolkningsprofil) :
    evaluerDok12Situasjon m p .dok12_34_statKirke .s148_religion = .konsistent ∧
    (vurderKartEndring m p .dok12_34_statKirke .s148_religion = .løst ↔ p.religion = .likVern) := by
  cases h : p.religion <;>
    simp [evaluerDok12Situasjon, vurderKartEndring, evaluerSituasjon, normsettUnderDok12,
      normsettFor, oppgaveLøsbar, h, klassifiserNormsett, anvendForrang, harLovligValg,
      harTomRegel, erLovlig, bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Under `strengOrdlyd` reduserer Dokument 12:34 antall motstrider fra 6 til 5. -/
theorem dok12_34_strengOrdlyd :
    antallDok12Utfall .normal strengOrdlyd .dok12_34_statKirke .motstrid = 5 ∧
    antallLøst .normal strengOrdlyd .dok12_34_statKirke = 1 := by
  decide

/-- Dokument 12:13 (republikk: opphever §§ 4 og 35 og fjerner «og kongen» fra § 21)
    gjør alle tre monarkispenningene (funn 148, 151 og 154) konsistente under samtlige
    4 096 profiler, og registrerer eksakt hvilke profiler som får hver spenning løst.
    Både funn 145 (§§ 57, 59) og funn 137 (§§ 90, 95) forblir uendret (under
    forutsetning av at de redaksjonelle endringene i §§ 86, 90 og 121 ikke endrer dem). -/
theorem dok12_13_løserTreFunn (m : NødtilstandModus) (p : Tolkningsprofil) :
    evaluerDok12Situasjon m p .dok12_13_republikk .s148_religion = .konsistent ∧
    (vurderKartEndring m p .dok12_13_republikk .s148_religion = .løst ↔ p.religion = .likVern) ∧
    evaluerDok12Situasjon m p .dok12_13_republikk .s151_tronarvingSete = .konsistent ∧
    (vurderKartEndring m p .dok12_13_republikk .s151_tronarvingSete = .løst ↔
      p.sete12 = .alleSeter ∧ p.forrang35 = .ingen) ∧
    evaluerDok12Situasjon m p .dok12_13_republikk .s154_lydighet = .konsistent ∧
    (vurderKartEndring m p .dok12_13_republikk .s154_lydighet = .løst ↔ p.lydighet21 = .sideordnet) ∧
    evaluerDok12Situasjon m p .dok12_13_republikk .s145_utjevning = .motstrid ∧
    evaluerDok12Situasjon m p .dok12_13_republikk .s137_dommerfrist =
      evaluerSituasjon p .s137_dommerfrist := by
  refine ⟨rfl, ?_, rfl, ?_, rfl, ?_, rfl, rfl⟩
  · cases h : p.religion <;>
      simp [vurderKartEndring, evaluerDok12Situasjon, evaluerSituasjon, normsettUnderDok12,
        normsettFor, oppgaveLøsbar, h, klassifiserNormsett, anvendForrang, harLovligValg,
        harTomRegel, erLovlig, bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]
  · cases h1 : p.sete12 <;> cases h2 : p.forrang35 <;>
      simp [vurderKartEndring, evaluerDok12Situasjon, evaluerSituasjon, normsettUnderDok12,
        normsettFor, oppgaveLøsbar, h1, h2, klassifiserNormsett, harLovligValg,
        harTomRegel, erLovlig, bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]
  · cases h : p.lydighet21 <;>
      simp [vurderKartEndring, evaluerDok12Situasjon, evaluerSituasjon, normsettUnderDok12,
        normsettFor, oppgaveLøsbar, h, klassifiserNormsett, anvendForrang, harLovligValg,
        harTomRegel, erLovlig, bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Under `strengOrdlyd` reduserer Dokument 12:13 antall motstrider fra 6 til 4 og
    tomme regler fra 2 til 1 (3 spenninger løst totalt). -/
theorem dok12_13_strengOrdlyd :
    antallDok12Utfall .normal strengOrdlyd .dok12_13_republikk .motstrid = 4 ∧
    antallDok12Utfall .normal strengOrdlyd .dok12_13_republikk .hull = 5 ∧
    antallDok12Utfall .normal strengOrdlyd .dok12_13_republikk .tomRegel = 1 ∧
    antallDok12Utfall .normal strengOrdlyd .dok12_13_republikk .konsistent = 4 ∧
    antallLøst .normal strengOrdlyd .dok12_13_republikk = 3 := by
  decide

/-- Dokument 12:16 (§ 41 nytt annet punktum, enstemmig vedtatt 3. november 2026)
    er allerede innarbeidet i 2026-grunnlinjen: rokker ingen lovinstans og endrer
    ingen situasjon i konsistenskartet. -/
theorem dok12_16_alleredeGjeldende (t90 : Dommerbegrep) (s : Sammensetning)
    (m : NødtilstandModus) (p : Tolkningsprofil) (id : LovInstansId) (sit : Situasjon) :
    prøvInstansUnderDok12 t90 s .dok12_16_regent41 id =
      prøvInstansUnder t90 s .ingenEndring id ∧
    evaluerDok12Situasjon m p .dok12_16_regent41 sit = evaluerSituasjon p sit ∧
    statusFor .dok12_16_regent41 = .vedtatt :=
  ⟨rfl, rfl, rfl⟩

end Grunnloven.Dokument12
