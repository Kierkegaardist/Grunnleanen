import Grunnloven.Lovlag
import Grunnloven.Historikk

/-!
# Tester og orakel for lovlaget og historiske grunnlovssnitt (milepæl 5)

- Aksiomkontroll på kjernebevisene i `Grunnloven.Lovlag` og `Grunnloven.Historikk`.
- Regresjonskontroller (`#guard`) for alle fem lovgrensesnitt, alle sju
  grunnlovsforslag og alle seks historiske snitt.
- Kjørbart orakel (`lake env lean --run tester/Lovlag.lean`) for full
  kryssjekk mot `nettside/lovlagregler.js`:
  - 480 kombinasjoner av lesning × grunnlovsforslag × lovinstans
  - 264 parametriske grensetester over de fem lovgrensesnittene
  - 30 detaljerte snitt × hovedprofil-rader (300 celler)
  - 4 096 profiler over alle 6 snitt (24 576 snitt-profil-evalueringer)
-/

open Grunnloven.Lovlag Grunnloven.Historikk Grunnloven.Tolkningsprofiler
open Grunnloven.Domstoler Grunnloven.Fullmakter Grunnloven.Prins

#print axioms Grunnloven.Lovlag.prøvValglov_iff
#print axioms Grunnloven.Lovlag.valgloven2023_gyldig
#print axioms Grunnloven.Lovlag.reserveregelBryterGrunnloven
#print axioms Grunnloven.Lovlag.gyldigValglovLøserIkke145
-- Strukturell prøving av lovfestede oppgjørsregler mot §§ 57 og 59.
#print axioms Grunnloven.Lovlag.reserveregelUtenSperre_bryter_59
#print axioms Grunnloven.Lovlag.uregistrertUtjevning_bryter_59
#print axioms Grunnloven.Lovlag.ikkeAlleDistrikterUtjevning_bryter_59
#print axioms Grunnloven.Lovlag.underSperreUtjevning_bryter_59
#print axioms Grunnloven.Lovlag.omgjørUtjevningTilDirekte_bryter_59
#print axioms Grunnloven.Lovlag.omgjørUtjevningTilDirekte169_bryter_59
#print axioms Grunnloven.Lovlag.ingenGrunnlovsmessigOppgjørsregelLøser145
#print axioms Grunnloven.Lovlag.valgloven2023Oppgjørsregel_oppfyller_59
#print axioms Grunnloven.Lovlag.valgloven2023Oppgjørsregel_lykkes_iff
#print axioms Grunnloven.Lovlag.valgloven2023Oppgjørsregel_ingen
#print axioms Grunnloven.Lovlag.reserveOppgjørUtenSperre_bryter_59
#print axioms Grunnloven.Lovlag.oppgjørsregelFor_oppfyller_59_iff
#print axioms Grunnloven.Lovlag.reserveregelBryterGrunnloven_strukturelt
#print axioms Grunnloven.Lovlag.gyldigValglovGirIkkeOppgjør145
#print axioms Grunnloven.Lovlag.prøvDomstollov_iff
#print axioms Grunnloven.Lovlag.domstolloven_gyldig_faste
#print axioms Grunnloven.Lovlag.domstolloven_strider_alle
#print axioms Grunnloven.Lovlag.domstollov_verner_under_70
#print axioms Grunnloven.Lovlag.prøvForretningsorden_iff
#print axioms Grunnloven.Lovlag.forretningsorden_sikrer_oppmøte
#print axioms Grunnloven.Lovlag.prøvRiksrettslov_iff
#print axioms Grunnloven.Lovlag.riksrettslov_streng_gir_hull143
#print axioms Grunnloven.Lovlag.prøvMenneskerettslov_iff
#print axioms Grunnloven.Lovlag.menneskerettslov_oppfyller_92
#print axioms Grunnloven.Lovlag.stemmerett16RokkerValgloven
#print axioms Grunnloven.Lovlag.reserveregelForslagÅpner59
#print axioms Grunnloven.Lovlag.innstillingAlleRokkerDomstolloven
#print axioms Grunnloven.Lovlag.hevAlder75RokkerDomstolloven
#print axioms Grunnloven.Lovlag.femDagerRokkerForretningsorden
#print axioms Grunnloven.Lovlag.stedfortrederForslagRedderRiksrettslov
#print axioms Grunnloven.Lovlag.emkForslagRokkerUtenEMK
#print axioms Grunnloven.Historikk.funn145_oppsto_i_1990
#print axioms Grunnloven.Historikk.funn137_oppsto_etter_2014
#print axioms Grunnloven.Historikk.funn148_oppsto_mellom_1905_og_1990
#print axioms Grunnloven.Historikk.riksrettSpenninger_oppsto_etter_1990
#print axioms Grunnloven.Historikk.selvendring_og_lydighet_fra_1814
#print axioms Grunnloven.Historikk.arvefølge_endret_i_1990
#print axioms Grunnloven.Historikk.prøvingsplikt89_kodifisert_etter_2014
#print axioms Grunnloven.Historikk.snitt2026_samsvarer_med_konsistenskart
#print axioms Grunnloven.Historikk.motstridsutvikling_nærliggende
#print axioms Grunnloven.Historikk.motstridsutvikling_streng

#guard alleLovInstanser.length == 15
#guard alleGrunnlovsforslag.length == 8
#guard alleSnitt.length == 6
#guard alleHistoriskeTemaer.length == 10
#guard vurderForslagEffekt .faste .lovKanErstatte .senkStemmerettTil16 .valgGjeldende == .blirUgyldig
#guard vurderForslagEffekt .faste .lovKanErstatte .tillatReserveregel59 .valgReserveregel == .blirGyldig
#guard vurderForslagEffekt .faste .lovKanErstatte .innstillingAlleDommere90 .domstolGjeldende == .blirUgyldig
#guard vurderForslagEffekt .faste .streng .stedfortrederRiksrett86 .riksrettGjeldende == .blirGyldig
#guard vurderHistorisk .s1905 strengOrdlyd .h145_utjevning == .ikkeRelevant
#guard vurderHistorisk .s1990 strengOrdlyd .h145_utjevning == .motstrid
#guard vurderHistorisk .s2014 strengOrdlyd .h137_dommerfrist == .konsistent
#guard vurderHistorisk .s2026 strengOrdlyd .h137_dommerfrist == .motstrid

def effektKode : ForslagEffekt → String
  | .uendretGyldig => "UG"
  | .blirUgyldig => "BU"
  | .blirGyldig => "BG"
  | .forblirUgyldig => "FU"

def historiskKode : HistoriskUtfall → String
  | .ikkeRelevant => "-"
  | .konsistent => "K"
  | .hull => "H"
  | .tomRegel => "T"
  | .motstrid => "M"

def t90Kode : Dommerbegrep → String
  | .faste => "faste"
  | .alle => "alle"

def samKode : Sammensetning → String
  | .lovKanErstatte => "lov"
  | .streng => "streng"

def forslagKode : Grunnlovsforslag → String
  | .ingenEndring => "ingenEndring"
  | .senkStemmerettTil16 => "senkStemmerettTil16"
  | .tillatReserveregel59 => "tillatReserveregel59"
  | .innstillingAlleDommere90 => "innstillingAlleDommere90"
  | .hevDommerAldersgrense75 => "hevDommerAldersgrense75"
  | .femDagerLovbehandling76 => "femDagerLovbehandling76"
  | .stedfortrederRiksrett86 => "stedfortrederRiksrett86"
  | .grunnlovsfestEMK92 => "grunnlovsfestEMK92"

def instansKode : LovInstansId → String
  | .valgGjeldende => "valgGjeldende"
  | .valgReserveregel => "valgReserveregel"
  | .valgAlder16 => "valgAlder16"
  | .domstolGjeldende => "domstolGjeldende"
  | .domstolStrengInnstilling => "domstolStrengInnstilling"
  | .domstolAlder67 => "domstolAlder67"
  | .ordenGjeldende => "ordenGjeldende"
  | .ordenHurtiglov => "ordenHurtiglov"
  | .ordenLavtOppmøte => "ordenLavtOppmøte"
  | .riksrettGjeldende => "riksrettGjeldende"
  | .riksrettUtenStedfortreder => "riksrettUtenStedfortreder"
  | .riksrettKortForeldelse => "riksrettKortForeldelse"
  | .mrGjeldende => "mrGjeldende"
  | .mrUtenSikring => "mrUtenSikring"
  | .mrUtenEMK => "mrUtenEMK"

def snittKode : Snitt → String
  | .s1814 => "s1814"
  | .s1884 => "s1884"
  | .s1905 => "s1905"
  | .s1990 => "s1990"
  | .s2014 => "s2014"
  | .s2026 => "s2026"

def boolStr (b : Bool) : String := if b then "1" else "0"

def main : IO Unit := do
  -- 1. Alle 480 kombinasjoner av lesning × grunnlovsforslag × lovinstans
  for t90 in [Dommerbegrep.faste, .alle] do
    for s in [Sammensetning.lovKanErstatte, .streng] do
      for f in alleGrunnlovsforslag do
        for id in alleLovInstanser do
          let ok := prøvInstansUnder t90 s f id
          let eff := vurderForslagEffekt t90 s f id
          IO.println s!"L|{t90Kode t90}|{samKode s}|{forslagKode f}|{instansKode id}|{boolStr ok}|{effektKode eff}"

  -- 2. Parametriske grensetester for hvert av de fem lovgrensesnittene
  -- 2a. Valglov (72 tilfeller)
  for alder in [16, 18, 20] do
    for sperre in [0, 4, 5] do
      for alleD in [false, true] do
        for res in [false, true] do
          for mandater in [165, 169] do
            let L : Valglov := {
              navn := "", stemmerettsalder := alder, manntallVedLov := true,
              fremgangsmåteVedLov := true, harUtenlandsregler := true,
              totaltAntallMandater := mandater, antallValgdistrikter := 19,
              utjevningsmandater := 19, sperregrenseProsent := sperre,
              kreverAlleDistrikter := alleD, reserveregelUtjevningUtenSperre := res
            }
            IO.println s!"V|{alder},{sperre},{boolStr alleD},{boolStr res},{mandater}|{boolStr (prøvValglov L)}"

  -- 2b. Domstollov (72 tilfeller)
  for t90 in [Dommerbegrep.faste, .alle] do
    for maksHR in [20, 22, 23] do
      for konst in [false, true] do
        for alder in [none, some 69, some 70] do
          for forflytt in [false, true] do
            let L : Domstollov := {
              navn := "", høyesterettSisteInstans := true, maksHøyesterettsdommere := maksHR,
              prøvingsrettBevart := true, innstillingFaste := true,
              innstillingKonstituerte := konst, aldersgrense := alder,
              forflytningMotVilje := forflytt
            }
            let aStr := match alder with | none => "-" | some a => toString a
            IO.println s!"D|{t90Kode t90},{maksHR},{boolStr konst},{aStr},{boolStr forflytt}|{boolStr (prøvDomstollov t90 L)}"

  -- 2c. Forretningsorden (72 tilfeller)
  for vOpp in [84, 85, 170] do
    for gOpp in [112, 113, 170] do
      for dager in [2, 3] do
        for toG in [false, true] do
          for åpne in [false, true] do
            let F : Forretningsorden := {
              navn := "", minsteOppmøteVanlig := vOpp, minsteOppmøteGrunnlov := gOpp,
              statsrådMøterett := true, toGangersLovbehandling := toG,
              dagerMellomBehandlinger := dager, åpneMøterHovedregel := åpne
            }
            IO.println s!"F|{vOpp},{gOpp},{dager},{boolStr toG},{boolStr åpne}|{boolStr (prøvForretningsorden F)}"

  -- 2d. Riksrettslov (32 tilfeller)
  for s in [Sammensetning.lovKanErstatte, .streng] do
    for frist in [10, 14, 15, 20] do
      for anke in [false, true] do
        for stedf in [false, true] do
          let R : Riksrettslov := {
            navn := "", valgteMedlemmer := 6, høyesterettsMedlemmer := 5,
            foreldelsesfristÅr := frist, kanAnkes := anke,
            harStedfortrederHøyesterett := stedf
          }
          IO.println s!"R|{samKode s},{frist},{boolStr anke},{boolStr stedf}|{boolStr (prøvRiksrettslov s R)}"

  -- 2e. Menneskerettslov (16 tilfeller)
  for emk in [false, true] do
    for forr in [false, true] do
      for resp in [false, true] do
        for sikr in [false, true] do
          let M : Menneskerettslov := {
            navn := "", inkorporertEMK := emk, inkorporertSP := emk,
            forrangForanVanligLov := forr, respektererRettigheter := resp,
            sikrerRettigheter := sikr, svekkerGrunnlovsvern := false
          }
          IO.println s!"M|{boolStr emk},{boolStr forr},{boolStr resp},{boolStr sikr}|{boolStr (prøvMenneskerettslov M)}"

  -- 3. Alle 30 kombinasjoner av snitt × 5 hovedprofiler (300 temaceller)
  let profiler : List (String × Tolkningsprofil) :=
    [ ("nærliggende", nærliggende)
    , ("strengOrdlyd", strengOrdlyd)
    , ("rettighetsforrang", rettighetsforrang)
    , ("strengRiksrett", strengRiksrett)
    , ("åpenEndring", åpenEndring) ]
  for (pNavn, p) in profiler do
    for sn in alleSnitt do
      let koder := String.join (alleHistoriskeTemaer.map fun t => historiskKode (vurderHistorisk sn p t))
      let m := antallMotstridISnitt sn p
      IO.println s!"H|{pNavn}|{snittKode sn}|{koder}|{m}"

  -- 4. Alle 4 096 tolkningsprofiler over samtlige 6 historiske snitt (24 576 snitt-profil-vurderinger)
  for maske in List.range 4096 do
    let p := fraMaske maske
    let tellinger := String.intercalate "," (alleSnitt.map fun sn => toString (antallMotstridISnitt sn p))
    IO.println s!"T|{maske}|{tellinger}"
