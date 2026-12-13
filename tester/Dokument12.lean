import Grunnloven.Dokument12

/-!
# Tester og orakel for Dokument 12-laboratoriet (milepæl 7)

- Aksiomkontroll (`#print axioms`) på samtlige hovedteoremer i `Grunnloven.Dokument12`.
- Regresjonskontroller (`#guard`) over alle ti reelle Dokument 12-forslag fra 2023–2024.
- Kjørbart orakel (`lake env lean --run tester/Dokument12.lean`) for full kryssjekk
  mot `nettside/dok12regler.js`:
  - 10 metadata-rader (`M|...`) for kryssjekk av `sakIdFor` og `statusFor` mot JSON
  - 600 kombinasjoner av lesning × Dokument 12-forslag × lovinstans (`L|...`)
  - 100 detaljerte kombinasjoner av nødmodus × 5 hovedprofiler × 10 forslag (`K|...`, 1 400 celler)
  - 4 096 profiler × 2 nødmodi (8 192 rader) over alle 10 forslag (`P|...`, 81 920 kartvurderinger)
-/

open Grunnloven.Dokument12 Grunnloven.Lovlag Grunnloven.Konsistenskart
open Grunnloven.Normer Grunnloven.Tolkningsprofiler
open Grunnloven.Domstoler Grunnloven.Prins

#print axioms Grunnloven.Dokument12.dok12_kartSumFjorten
#print axioms Grunnloven.Dokument12.ingenDok12LøserFunn145
#print axioms Grunnloven.Dokument12.minstÉnMotstridAlleDok12
#print axioms Grunnloven.Dokument12.ingenDok12SkaperNySpenning
#print axioms Grunnloven.Dokument12.ingenDok12LøserFunn137Normal
#print axioms Grunnloven.Dokument12.dok12_35_samsvarerMedLovlag
#print axioms Grunnloven.Dokument12.dok12_35_rokkerValgloven
#print axioms Grunnloven.Dokument12.dok12_27_rokkerValgloven
#print axioms Grunnloven.Dokument12.dok12_27_skjerper145Grense
#print axioms Grunnloven.Dokument12.dok12_39_renSpråkEndring
#print axioms Grunnloven.Dokument12.dok12_41_rokkerDomstolloven
#print axioms Grunnloven.Dokument12.dok12_17_rokkerForretningsorden
#print axioms Grunnloven.Dokument12.dok12_19_derogasjonSkiller95Fra16Og145
#print axioms Grunnloven.Dokument12.dok12_15_stengerToVedtakISammePeriode
#print axioms Grunnloven.Dokument12.dok12_15_bevarerSelvendring
#print axioms Grunnloven.Dokument12.dok12_34_løser148
#print axioms Grunnloven.Dokument12.dok12_34_strengOrdlyd
#print axioms Grunnloven.Dokument12.dok12_13_løserTreFunn
#print axioms Grunnloven.Dokument12.dok12_13_strengOrdlyd
#print axioms Grunnloven.Dokument12.dok12_16_alleredeGjeldende

#guard alleDokument12.length == 10
#guard vurderDok12LovEffekt .faste .lovKanErstatte .dok12_35_stemmerett16 .valgGjeldende == .blirUgyldig
#guard vurderDok12LovEffekt .faste .lovKanErstatte .dok12_35_stemmerett16 .valgAlder16 == .blirGyldig
#guard vurderDok12LovEffekt .faste .lovKanErstatte .dok12_27_sperregrense5 .valgGjeldende == .blirUgyldig
#guard prøvValglovUnderDok12 .dok12_27_sperregrense5 valglovFemProsent == true
#guard vurderDok12LovEffekt .faste .lovKanErstatte .dok12_41_initiativ89 .domstolGjeldende == .blirUgyldig
#guard vurderDok12LovEffekt .faste .lovKanErstatte .dok12_17_folkeavstemning76 .ordenGjeldende == .blirUgyldig
#guard antallLøst .normal strengOrdlyd .dok12_34_statKirke == 1
#guard antallLøst .normal strengOrdlyd .dok12_13_republikk == 3
#guard antallLøst .normal strengOrdlyd .dok12_19_derogasjon113b == 0
#guard antallLøst .vedtattDerogasjon30Dager strengOrdlyd .dok12_19_derogasjon113b == 1
#guard antallDok12Utfall .vedtattDerogasjon30Dager strengOrdlyd .dok12_19_derogasjon113b .motstrid == 5

def dokKode : Dokument12Id → String
  | .dok12_35_stemmerett16 => "dok12_35_stemmerett16"
  | .dok12_27_sperregrense5 => "dok12_27_sperregrense5"
  | .dok12_39_nynorsk90 => "dok12_39_nynorsk90"
  | .dok12_41_initiativ89 => "dok12_41_initiativ89"
  | .dok12_17_folkeavstemning76 => "dok12_17_folkeavstemning76"
  | .dok12_19_derogasjon113b => "dok12_19_derogasjon113b"
  | .dok12_15_prosedyre121 => "dok12_15_prosedyre121"
  | .dok12_34_statKirke => "dok12_34_statKirke"
  | .dok12_13_republikk => "dok12_13_republikk"
  | .dok12_16_regent41 => "dok12_16_regent41"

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

def effektKode : ForslagEffekt → String
  | .uendretGyldig => "UG"
  | .blirUgyldig => "BU"
  | .blirGyldig => "BG"
  | .forblirUgyldig => "FU"

def utfallKode : NormativUtfall → String
  | .konsistent => "K"
  | .motstrid => "M"
  | .hull => "H"
  | .tomRegel => "T"

def endringKode : KartEndring → String
  | .uendret => "."
  | .løst => "L"
  | .nySpenning => "N"
  | .endretSpenning => "E"

def modusKode : NødtilstandModus → String
  | .normal => "normal"
  | .vedtattDerogasjon30Dager => "derogasjon"

def t90Kode : Dommerbegrep → String
  | .faste => "faste"
  | .alle => "alle"

def samKode : Sammensetning → String
  | .lovKanErstatte => "lov"
  | .streng => "streng"

def boolStr (b : Bool) : String := if b then "1" else "0"

def statusKode : Behandlingsstatus → String
  | .tilBehandling => "tilBehandling"
  | .forkastet => "forkastet"
  | .vedtatt => "vedtatt"

def main : IO Unit := do
  -- 0. Metadata for alle 10 forslag (sakId og behandlingsstatus)
  for d in alleDokument12 do
    IO.println s!"M|{dokKode d}|{sakIdFor d}|{statusKode (statusFor d)}"

  -- 1. Alle 600 kombinasjoner av lesning × Dokument 12-forslag × lovinstans
  for t90 in [Dommerbegrep.faste, .alle] do
    for s in [Sammensetning.lovKanErstatte, .streng] do
      for d in alleDokument12 do
        for id in alleLovInstanser do
          let ok := prøvInstansUnderDok12 t90 s d id
          let eff := vurderDok12LovEffekt t90 s d id
          IO.println s!"L|{t90Kode t90}|{samKode s}|{dokKode d}|{instansKode id}|{boolStr ok}|{effektKode eff}"

  -- 2. Alle 100 kombinasjoner av nødmodus × 5 hovedprofiler × 10 Dokument 12-forslag (1 400 celler)
  let profiler : List (String × Tolkningsprofil) :=
    [ ("nærliggende", nærliggende)
    , ("strengOrdlyd", strengOrdlyd)
    , ("rettighetsforrang", rettighetsforrang)
    , ("strengRiksrett", strengRiksrett)
    , ("åpenEndring", åpenEndring) ]
  for m in [NødtilstandModus.normal, .vedtattDerogasjon30Dager] do
    for (pNavn, p) in profiler do
      for d in alleDokument12 do
        let koder := String.join (alleSituasjoner.map fun sit => utfallKode (evaluerDok12Situasjon m p d sit))
        let endr := String.join (alleSituasjoner.map fun sit => endringKode (vurderKartEndring m p d sit))
        let aM := antallDok12Utfall m p d .motstrid
        let aH := antallDok12Utfall m p d .hull
        let aT := antallDok12Utfall m p d .tomRegel
        let aK := antallDok12Utfall m p d .konsistent
        let aL := antallLøst m p d
        IO.println s!"K|{modusKode m}|{pNavn}|{dokKode d}|{koder}|{endr}|{aM},{aH},{aT},{aK}|{aL}"

  -- 3. Alle 4 096 profiler × 2 nødmodi over alle 10 Dokument 12-forslag (81 920 kartvurderinger)
  for m in [NødtilstandModus.normal, .vedtattDerogasjon30Dager] do
    for maske in List.range 4096 do
      let p := fraMaske maske
      let løstListe := String.intercalate "," (alleDokument12.map fun d => toString (antallLøst m p d))
      let motListe := String.intercalate "," (alleDokument12.map fun d => toString (antallDok12Utfall m p d .motstrid))
      IO.println s!"P|{modusKode m}|{maske}|{løstListe}|{motListe}"
