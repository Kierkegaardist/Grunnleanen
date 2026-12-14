import Grunnloven.Normer
import Grunnloven.Tolkningsprofiler
import Grunnloven.Valgoppgjor
import Grunnloven.Dommervalg

/-!
# Konsistenskart over tolkningsprofiler (milepæl 4)

Kobler det førsteordens normative rammeverket (`Grunnloven.Normer`) og
`Tolkningsprofil` (`Grunnloven.Tolkningsprofiler`) til 14 dokumenterte
situasjoner fra `MOTSTRID.md` og `TOLKNINGER.md`.

For hver situasjon uttrykkes de virkende grunnlovsreglene som eksplisitte
normer av typene `plikt`, `forbud`, `tillatelse`, `kompetanse` og `vern`.
Konsistenskartet beregner for enhver av de 4 096 tolkningsprofilene hvilke
situasjoner som gir `motstrid`, `hull`, `tomRegel` eller `konsistent`, og
broteoremer beviser samsvar med hovedteoremene i de eksisterende modulene.

Kartet avgjør ikke hvilken profil som er gjeldende rett.
-/

namespace Grunnloven.Konsistenskart

open Grunnloven.Normer Grunnloven.Tolkningsprofiler
open Grunnloven.Riket Grunnloven.Fullmakter Grunnloven.Storting
open Grunnloven.Prins Grunnloven.Selvendring Grunnloven.Valgoppgjor

/-- De 14 dokumenterte situasjonene i konsistenskartet. -/
inductive Situasjon where
  | s145_utjevning
  | s137_dommerfrist
  | s148_religion
  | s149_riksrettsmedlem
  | s154_lydighet
  | s155_lukkedeDører
  | s155_lukkingUtenPlikt
  | s151_tronarvingSete
  | s140_justitiarius
  | s143_inhabilDommer
  | s146_riksrettsUtnevnelse
  | s147_oktoberValgting
  | s156_foreldelseFratreden
  | s1_selvendring
  deriving DecidableEq, Repr

/-- Alle 14 situasjonene i fast visningsrekkefølge. -/
def alleSituasjoner : List Situasjon :=
  [ .s145_utjevning
  , .s137_dommerfrist
  , .s148_religion
  , .s149_riksrettsmedlem
  , .s154_lydighet
  , .s155_lukkedeDører
  , .s155_lukkingUtenPlikt
  , .s151_tronarvingSete
  , .s140_justitiarius
  , .s143_inhabilDommer
  , .s146_riksrettsUtnevnelse
  , .s147_oktoberValgting
  , .s156_foreldelseFratreden
  , .s1_selvendring ]

theorem antallSituasjoner : alleSituasjoner.length = 14 := rfl

/-- Standardisert fire-valgs handlingsrom for normsettene i kartet:
    - `primær`: den pålagte eller tiltenkte hovedhandlingen (f.eks. bekjenne, adlyde, lukke dører, ta sete)
    - `alternativ`: et annet aktivt handlingsvalg (f.eks. tre ut av Riksretten, konstituere dommer, senke krav)
    - `unnlat`: å la være å handle (nekte, vente, avstå fra å bruke en rett/kompetanse)
    - `ulovligVei`: et valg som bryter grunnregelen direkte (f.eks. nekte stortingsvalg etter § 63, utnevne uten innstilling) -/
inductive Sakshandling where
  | primær
  | alternativ
  | unnlat
  | ulovligVei
  deriving DecidableEq, Repr

def alleSakshandlinger : List Sakshandling :=
  [.primær, .alternativ, .unnlat, .ulovligVei]

/-- Hjelpekonstruktør for en navngitt førsteordens norm. -/
def lagNorm (id par : String) (nt : Normtype) (aktør : String)
    (gjelder : Sakshandling → Bool) (rang : Nat := 0) : Norm String Sakshandling :=
  ⟨id, par, nt, aktør, gjelder, rang⟩

/-- Eksplisitte førsteordens normsett for hver av de 14 situasjonene under profil `p`. -/
def normsettFor (p : Tolkningsprofil) : Situasjon → List (Norm String Sakshandling)
  | .s145_utjevning =>
    -- Funn 145 (§§ 57, 59): plikt til 169 mandater og 19 utjevningsmandater møter
    -- forbud mot å tildele utjevningsmandat når intet parti oppfyller 4 %- og listekravet.
    [ lagNorm "p57_169" "§ 57" .plikt "Riksvalgstyret" (fun h => h == .primær)
    , lagNorm "p59_sperre" "§ 59" .forbud "Riksvalgstyret" (fun h => h == .primær) ]
  | .s137_dommerfrist =>
    -- Funn 137 & 139 (§§ 90, 95): vern om avgjørelse innen rimelig tid (krever avgjørelse ved
    -- primær=utnevn uten innstilling eller alternativ=konstituert med lovvern), mens § 90
    -- forbyr utnevnelse uten innstilling — og under `alle` rammer forbudet også konstituert.
    let base :=
      [ lagNorm "p95_frist" "§ 95" .plikt "Domstolene" (fun h => h == .primær || h == .alternativ)
      , lagNorm "p90_innstilling" "§ 90" .forbud "Kongen i statsråd" (fun h => h == .primær)
      , lagNorm "p90_konstituert" "§ 90" .forbud "Kongen i statsråd" (fun h => h == .alternativ) ]
    anvendForrang "p90_faste" "p90_konstituert" (p.dommer90 == .faste)
      (lagNorm "p90_faste" "§ 90" .tillatelse "Lovgiver" (fun h => h == .alternativ) 1 :: base)
  | .s148_religion =>
    -- Funn 148 (§§ 4, 6, 16): § 4 pålegger monarken bekjennelse (`primær`),
    -- mens § 16 verner mot påtvungen bekjennelse uten egen overbevisning.
    let base :=
      [ lagNorm "p4_bekjennelse" "§ 4" .plikt "Monarken" (fun h => h == .primær) 1
      , lagNorm "p16_religionsfrihet" "§ 16" .vern "Monarken" (fun h => h == .primær) 0 ]
    anvendForrang "p4_bekjennelse" "p16_religionsfrihet" (p.religion == .særregel) base
  | .s149_riksrettsmedlem =>
    -- Funn 149 (§§ 63, 86): § 63 pålegger å motta stortingsvalget (`primær` = sitte begge steder,
    -- `alternativ` = tre ut av Riksretten). `vedvarende` forbyr `primær`; `fastSete` forbyr `alternativ`.
    let base :=
      [ lagNorm "p63_motta" "§ 63" .plikt "Valgt medlem" (fun h => h == .primær || h == .alternativ)
      , lagNorm "p86_tredje" "§ 86" .forbud "Valgt medlem" (fun h => h == .primær)
      , lagNorm "p86_fjerde" "§ 86" .forbud "Valgt medlem" (fun h => h == .alternativ) ]
    let etterTredje :=
      if p.riksrettUtelukkelse == .vedValget then base.filter (·.id != "p86_tredje") else base
    if p.riksrettFjerdeledd == .varighet then etterTredje.filter (·.id != "p86_fjerde") else etterTredje
  | .s154_lydighet =>
    -- Funn 154 (§§ 21, 30, 31): § 21 forbyr å adlyde grunnlovsstridig befaling (`primær`) og
    -- pålegger lydighet mot formgyldig befaling fra kongen (`primær`) under `sideordnet`.
    let base :=
      [ lagNorm "p21_grunnlov" "§ 21" .forbud "Embetsmann" (fun h => h == .primær) 1
      , lagNorm "p21_konge" "§ 21" .plikt "Embetsmann" (fun h => h == .primær) 0 ]
    anvendForrang "p21_grunnlov" "p21_konge" (p.lydighet21 == .konstitusjonenFørst) base
  | .s155_lukkedeDører =>
    -- Funn 155 (§§ 84, 100) med ytre plikt til å drøfte nå og skjerme innholdet:
    -- krever lukkede dører (`primær`), mens § 100 femte ledd forbyr lukking uten lov under `lovkrav100`.
    let base :=
      [ lagNorm "p84_lukking" "§ 84" .kompetanse "Stortinget" (fun h => h == .primær) 1
      , lagNorm "ytre_plikt" "§ 84" .plikt "Stortinget" (fun h => h == .primær) 0
      , lagNorm "p100_lovkrav" "§ 100" .vern "Allmennheten" (fun h => h == .primær) 0 ]
    anvendForrang "p84_lukking" "p100_lovkrav" (p.offentlighet84 == .særregel84) base
  | .s155_lukkingUtenPlikt =>
    -- Funn 155 (§§ 84, 100) uten ytre drøftingsplikt: Stortinget kan la være (`unnlat`),
    -- så ingen motstrid oppstår, men kompetansen i § 84 blir en tom regel under `lovkrav100`.
    let base :=
      [ lagNorm "p84_lukking" "§ 84" .kompetanse "Stortinget" (fun h => h == .primær) 1
      , lagNorm "p100_lovkrav" "§ 100" .vern "Allmennheten" (fun h => h == .primær) 0 ]
    anvendForrang "p84_lukking" "p100_lovkrav" (p.offentlighet84 == .særregel84) base
  | .s151_tronarvingSete =>
    -- Funn 151 (§§ 12, 35): § 35 gir tronarvingen en tillatelse (`primær`), ikke en plikt.
    -- Under `alleSeter` og uten særregel forbyr § 12 tredje ledd at barnet tar sete med kongen -> tom regel.
    let aktivtForbud := p.sete12 == .alleSeter && p.forrang35 == .ingen
    let base :=
      [ lagNorm "p35_sete" "§ 35" .tillatelse "Tronarvingen" (fun h => h == .primær) 1
      , lagNorm "p12_familie" "§ 12" .forbud "Statsrådet" (fun h => h == .primær) 0 ]
    if aktivtForbud then base else base.filter (·.id != "p12_familie")
  | .s140_justitiarius =>
    -- Funn 140 & 142 (§ 86): Stortinget har tiltalekompetanse (ikke plikt -> å la være er lovlig).
    -- Under `streng` sammensetning hindrer § 95 at justitiarius dømmer i egen sak uten stedfortreder -> hull.
    [ lagNorm "p86_tiltale" "§ 86" .kompetanse "Stortinget" (fun h => h == .primær)
    , lagNorm "p95_egenSak" "§ 95" .vern "Tiltalte" (fun h => h == .ulovligVei) ]
  | .s143_inhabilDommer =>
    -- Funn 143 (§§ 86, 95): Ett inhabilt høyesterettsmedlem i Riksretten har ingen grunnlovsfestet
    -- stedfortreder under `streng` sammensetning -> hull.
    [ lagNorm "p86_domstol" "§ 86" .kompetanse "Riksretten" (fun h => h == .primær)
    , lagNorm "p95_habilitet" "§ 95" .vern "Partene" (fun h => h == .ulovligVei) ]
  | .s146_riksrettsUtnevnelse =>
    -- Funn 146 (§§ 86, 90): Under `alle` kan Kongen la være å utnevne Stortingets valgte dommere
    -- uten å bryte noen plikt -> institusjonelt hull for Riksretten.
    [ lagNorm "p86_valg" "§ 86" .kompetanse "Stortinget" (fun h => h == .primær)
    , lagNorm "p90_utnevnelse" "§ 90" .kompetanse "Kongen i statsråd" (fun h => h == .alternativ) ]
  | .s147_oktoberValgting =>
    -- Funn 147 (§§ 54, 68, 71): Når utsatt valgting slutter i oktober og § 71 leses som
    -- individuell fireårsperiode (`hver`), kan neste storting ikke tre sammen første hverdag i oktober -> hull.
    [ lagNorm "p54_utsettelse" "§ 54" .kompetanse "Stortinget" (fun h => h == .primær)
    , lagNorm "p68_oktober" "§ 68" .tillatelse "Stortinget" (fun h => h == .alternativ) ]
  | .s156_foreldelseFratreden =>
    -- Funn 156 (§ 86): Når kretsen bestemmes ved anlegget (`vedAnlegg`), stenger fratreden
    -- for tiltale selv innenfor 15-årsfristen -> hull.
    [ lagNorm "p86_foreldelse" "§ 86" .kompetanse "Stortinget" (fun h => h == .primær)
    , lagNorm "p86_frist15" "§ 86" .vern "Riksrettsansvar" (fun h => h == .ulovligVei) ]
  | .s1_selvendring =>
    -- Funn 1 (§ 121): Under `åpen` tolkning gir § 121 kompetanse til å senke eget flertallskrav
    -- i to steg slik at 57 ja av 113 blir nok -> vern-hull mot selvendring.
    [ lagNorm "p121_endring" "§ 121" .kompetanse "Stortinget" (fun h => h == .primær)
    , lagNorm "p121_vern" "§ 121" .vern "Grunnlovens endringsregel" (fun h => h == .ulovligVei) ]

/-- Om den institusjonelle oppgaven eller vernet i situasjonen lar seg gjennomføre under profil `p`. -/
def oppgaveLøsbar (p : Tolkningsprofil) : Situasjon → Bool
  | .s140_justitiarius => p.riksrettSammensetning == .lovKanErstatte
  | .s143_inhabilDommer => p.riksrettSammensetning == .lovKanErstatte
  | .s146_riksrettsUtnevnelse => p.dommer90 == .faste
  | .s147_oktoberValgting => p.periode71 == .felles
  | .s156_foreldelseFratreden => p.riksrettKrets == .vedHandlingen
  | .s1_selvendring => p.selvendring121 == .streng
  | _ => true

/-- Evaluer én situasjon under profil `p` gjennom det førsteordens normative rammeverket. -/
def evaluerSituasjon (p : Tolkningsprofil) (s : Situasjon) : NormativUtfall :=
  klassifiserNormsett (normsettFor p s) alleSakshandlinger (oppgaveLøsbar p s)

/-- Hele konsistenskartet for én tolkningsprofil. -/
def konsistenskart (p : Tolkningsprofil) : List (Situasjon × NormativUtfall) :=
  alleSituasjoner.map fun s => (s, evaluerSituasjon p s)

/-- Teller hvor mange situasjoner i kartet som får et bestemt utfall under profil `p`. -/
def antallUtfall (p : Tolkningsprofil) (u : NormativUtfall) : Nat :=
  (alleSituasjoner.filter fun s => evaluerSituasjon p s == u).length

/-! ## Broteoremer mot de eksisterende Lean-modulene -/

/-- Funn 145: Det profiluavhengige normsettet for §§ 57 og 59 (situasjonen der intet
    parti oppfyller § 59 tredje ledd) gir motstrid under ALLE 4 096 profiler.
    Normsettet er det samme for hver profil, så utfallet følger ved ren utregning.
    Den formelle broen til et faktisk `Landsvalg` og til
    `Valgoppgjor.ingenKvalifisererHeleValget` og `Valgoppgjor.komplettValgoppgjørMulig`
    står rett under: `bro_s145_komplettValgoppgjør_iff` og `bro_s145_valgoppgjør`. -/
theorem bro_s145_utjevning (p : Tolkningsprofil) :
    evaluerSituasjon p .s145_utjevning = .motstrid := rfl

/-- Normsett for §§ 57 og 59 parametrisert over et faktisk `Landsvalg`:
    § 59 tredje ledd forbyr utjevningsoppgjør nøyaktig når intet parti kvalifiserer
    (`(startAktive v).isEmpty = true`). -/
def normsettUtjevningForValg (v : Landsvalg) : List (Norm String Sakshandling) :=
  let base :=
    [ lagNorm "p57_169" "§ 57" .plikt "Riksvalgstyret" (fun h => h == .primær)
    , lagNorm "p59_sperre" "§ 59" .forbud "Riksvalgstyret" (fun h => h == .primær) ]
  if (startAktive v).isEmpty then base else base.filter (·.id != "p59_sperre")

/-- Evaluering av §§ 57 og 59 i normrammeverket for et konkret `Landsvalg`. -/
def evaluerUtjevningForValg (v : Landsvalg) : NormativUtfall :=
  klassifiserNormsett (normsettUtjevningForValg v) alleSakshandlinger true

/-- Utfallet for et konkret landsvalg avhenger bare av om noe parti står i
    startlisten etter § 59 tredje ledd: motstrid uten, konsistent med. -/
theorem evaluerUtjevningForValg_eq (v : Landsvalg) :
    evaluerUtjevningForValg v =
      if (startAktive v).isEmpty then .motstrid else .konsistent := by
  cases h : (startAktive v).isEmpty <;>
    simp only [evaluerUtjevningForValg, normsettUtjevningForValg, h,
      Bool.false_eq_true, ite_true, ite_false] <;> rfl

/-- Et parti utenfor partilisten oppfyller aldri § 59 tredje ledd
    (det er verken registrert eller stiller liste). -/
theorem partiKvalifisert_utenfor (v : Landsvalg) (i : Nat) (hi : v.partier.length ≤ i) :
    partiKvalifisert v i = false := by
  have hn : v.partier[i]? = none := List.getElem?_eq_none hi
  simp [partiKvalifisert, partiRegistrert, hn, Valg.kvalifisert]

/-- Når intet parti i partilisten kvalifiserer, er startlisten tom, også uten
    `GyldigLandsvalg` (indekser utenfor listen kvalifiserer aldri). -/
theorem startAktive_tom (v : Landsvalg)
    (hIngen : ∀ i, i < v.partier.length → partiKvalifisert v i = false) :
    (startAktive v).isEmpty = true := by
  rw [List.isEmpty_iff, startAktive, List.filter_eq_nil_iff]
  intro i _
  by_cases hi : i < v.partier.length
  · simp [hIngen i hi]
  · simp [partiKvalifisert_utenfor v i (Nat.le_of_not_lt hi)]

/-- Når intet parti i partilisten kvalifiserer, faller selve normsettet for det
    konkrete landsvalget identisk sammen med det profiluavhengige normsettet for
    `s145_utjevning` under enhver av de 4 096 tolkningsprofilene. -/
theorem normsettUtjevningForValg_eq_s145 (p : Tolkningsprofil) (v : Landsvalg)
    (hIngen : ∀ i, i < v.partier.length → partiKvalifisert v i = false) :
    normsettUtjevningForValg v = normsettFor p .s145_utjevning := by
  simp [normsettUtjevningForValg, normsettFor, startAktive_tom v hIngen]

/-- Funn 145, formell bro: for ethvert gyldig landsvalg er normrammeverkets utfall for
    §§ 57 og 59 konsistent nøyaktig når et fullstendig og lovlig valgoppgjør finnes
    (`Valgoppgjor.komplettValgoppgjørMulig`), og motstrid nøyaktig når intet finnes.
    Når intet parti kvalifiserer, faller det konkrete utfallet sammen med det
    profiluavhengige kartutfallet `bro_s145_utjevning`, i samsvar med
    `Valgoppgjor.ingenKvalifisererHeleValget`. -/
theorem bro_s145_komplettValgoppgjør_iff (p : Tolkningsprofil) (v : Landsvalg)
    (h : GyldigLandsvalg v) :
    (evaluerUtjevningForValg v = .konsistent ↔ ∃ f, GyldigValgoppgjør v f) ∧
    (evaluerUtjevningForValg v = .motstrid ↔ ¬∃ f, GyldigValgoppgjør v f) ∧
    ((∀ i, i < v.partier.length → partiKvalifisert v i = false) →
      evaluerUtjevningForValg v = evaluerSituasjon p .s145_utjevning ∧
      evaluerSituasjon p .s145_utjevning = .motstrid ∧
      ¬∃ f, GyldigValgoppgjør v f) := by
  have hMulig := komplettValgoppgjørMulig v h
  have hStart := startIkkeTom h
  have hKons : evaluerUtjevningForValg v = .konsistent ↔ startAktive v ≠ [] := by
    rw [evaluerUtjevningForValg_eq]
    cases he : (startAktive v).isEmpty
    · simp only [Bool.false_eq_true, ite_false, true_iff]
      intro hnil
      simp [hnil] at he
    · simp only [ite_true, reduceCtorEq, false_iff, Classical.not_not]
      exact List.isEmpty_iff.mp he
  have hMot : evaluerUtjevningForValg v = .motstrid ↔ startAktive v = [] := by
    rw [evaluerUtjevningForValg_eq]
    cases he : (startAktive v).isEmpty
    · simp only [Bool.false_eq_true, ite_false, reduceCtorEq, false_iff]
      intro hnil
      simp [hnil] at he
    · simp only [ite_true, true_iff]
      exact List.isEmpty_iff.mp he
  refine ⟨?_, ?_, ?_⟩
  · rw [hKons, hMulig, hStart]
  · rw [hMot, hMulig, ← hStart, Classical.not_not]
  · intro hIngen
    have hTom : evaluerUtjevningForValg v = .motstrid := by
      rw [evaluerUtjevningForValg_eq, startAktive_tom v hIngen]
      rfl
    exact ⟨by rw [hTom, bro_s145_utjevning p], bro_s145_utjevning p,
      ingenKvalifisererHeleValget v hIngen⟩

/-- Funn 145, direkte korollar: når intet parti i et landsvalg oppfyller § 59 tredje
    ledd, gir både kartet (under enhver profil) og det konkrete normsettet motstrid,
    og intet fullstendig valgoppgjør finnes. Krever ikke `GyldigLandsvalg`, fordi
    indekser utenfor partilisten aldri kvalifiserer (`partiKvalifisert_utenfor`). -/
theorem bro_s145_valgoppgjør (p : Tolkningsprofil) (v : Landsvalg)
    (hIngen : ∀ i, i < v.partier.length → partiKvalifisert v i = false) :
    evaluerSituasjon p .s145_utjevning = .motstrid ∧
    evaluerUtjevningForValg v = .motstrid ∧
    ¬∃ f, GyldigValgoppgjør v f := by
  refine ⟨bro_s145_utjevning p, ?_, ingenKvalifisererHeleValget v hIngen⟩
  rw [evaluerUtjevningForValg_eq, startAktive_tom v hIngen]
  rfl

/-- Funn 137 og 139: Konstituert dommer med lovvern løser fristen nøyaktig når
    `p.dommer90 = .faste`, i samsvar med `Prins.konstitusjonFyllerHullet`. -/
theorem bro_s137_dommerfrist (p : Tolkningsprofil) :
    (evaluerSituasjon p .s137_dommerfrist = .konsistent ↔
      ∃ dag, konstitusjonOk p.dommer90 ⟨none, true⟩ 30 dag) ∧
    (evaluerSituasjon p .s137_dommerfrist = .motstrid ↔ p.dommer90 = .alle) := by
  rw [konstitusjonFyllerHullet]
  cases h : p.dommer90 <;> simp [evaluerSituasjon, normsettFor, oppgaveLøsbar, h,
    klassifiserNormsett, anvendForrang, harLovligValg, harTomRegel, erLovlig,
    bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Funn 148: Arving uten evangelisk-luthersk tro gir motstrid nøyaktig når `Riket.arvingensVei`
    viser at ingen lovlig vei finnes (`p.religion = .likVern`). -/
theorem bro_s148_religion (p : Tolkningsprofil) :
    (evaluerSituasjon p .s148_religion = .konsistent ↔ ∃ v, lovligVei p.religion false v) ∧
    (evaluerSituasjon p .s148_religion = .motstrid ↔ p.religion = .likVern) := by
  rw [(arvingensVei p.religion false).1]
  cases h : p.religion <;> simp [evaluerSituasjon, normsettFor, oppgaveLøsbar, h,
    klassifiserNormsett, anvendForrang, harLovligValg, harTomRegel, erLovlig,
    bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Funn 149: Riksrettsmedlem valgt til Stortinget gir motstrid nøyaktig når `Prins.medlemsvalg`
    viser at intet lovlig valg finnes (`vedvarende` og `fastSete`). -/
theorem bro_s149_riksrettsmedlem (p : Tolkningsprofil) :
    (evaluerSituasjon p .s149_riksrettsmedlem = .konsistent ↔
      ∃ v, lovligMedlemsvalg p.riksrettUtelukkelse p.riksrettFjerdeledd v) ∧
    (evaluerSituasjon p .s149_riksrettsmedlem = .motstrid ↔
      p.riksrettUtelukkelse = .vedvarende ∧ p.riksrettFjerdeledd = .fastSete) := by
  rw [(medlemsvalg p.riksrettUtelukkelse p.riksrettFjerdeledd).1]
  cases hu : p.riksrettUtelukkelse <;> cases hf : p.riksrettFjerdeledd <;>
    simp [evaluerSituasjon, normsettFor, oppgaveLøsbar, hu, hf,
      klassifiserNormsett, harLovligValg, harTomRegel, erLovlig,
      bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Funn 154: Kontrasignert grunnlovsstridig befaling gir motstrid nøyaktig når
    `Fullmakter.lydighetsvalg` viser at intet lovlig valg finnes (`sideordnet`). -/
theorem bro_s154_lydighet (p : Tolkningsprofil) :
    (evaluerSituasjon p .s154_lydighet = .konsistent ↔
      ∃ a, lydighetsbrudd p.lydighet21 ⟨true, true, false⟩ a = false) ∧
    (evaluerSituasjon p .s154_lydighet = .motstrid ↔ p.lydighet21 = .sideordnet) := by
  rw [lydighetsvalg]
  cases h : p.lydighet21 <;> simp [evaluerSituasjon, normsettFor, oppgaveLøsbar, h,
    klassifiserNormsett, anvendForrang, harLovligValg, harTomRegel, erLovlig,
    bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Funn 155 (med ytre drøftings- og skjermingsplikt): Lukkede dører uten lov gir motstrid
    nøyaktig når `Storting.muligMedInnsynsrett` viser at intet lovlig valg finnes. -/
theorem bro_s155_lukkedeDører (p : Tolkningsprofil) :
    (evaluerSituasjon p .s155_lukkedeDører = .konsistent ↔
      ∃ nå l u, innenforInnsynsrett p.offentlighet84 false true true true true nå l u = true) ∧
    (evaluerSituasjon p .s155_lukkedeDører = .motstrid ↔ p.offentlighet84 = .lovkrav100) := by
  rw [muligMedInnsynsrett]
  cases h : p.offentlighet84 <;> simp [evaluerSituasjon, normsettFor, oppgaveLøsbar, h,
    klassifiserNormsett, anvendForrang, harLovligValg, harTomRegel, erLovlig,
    bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Funn 155 uten ytre plikt: Fjerner vi plikten, blir det samme lovkravet en `tomRegel`
    i stedet for `motstrid` — direkte illustrasjon av skillet mellom plikt og kompetanse. -/
theorem pliktSkillerMotstridFraTomRegel (p : Tolkningsprofil)
    (h : p.offentlighet84 = .lovkrav100) :
    evaluerSituasjon p .s155_lukkedeDører = .motstrid ∧
      evaluerSituasjon p .s155_lukkingUtenPlikt = .tomRegel := by
  simp [evaluerSituasjon, normsettFor, oppgaveLøsbar, h,
    klassifiserNormsett, anvendForrang, harLovligValg, harTomRegel, erLovlig,
    bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Funn 151: Tronarvingens rett etter § 35 blir en tom regel nøyaktig når
    `Riket.arvingensSete` viser at kongens barn ikke kan ta sete. -/
theorem bro_s151_tronarvingSete (p : Tolkningsprofil) :
    evaluerSituasjon p .s151_tronarvingSete = .tomRegel ↔
      kanTaSete p.sete12 p.forrang35 .barn = false := by
  rw [arvingensSete]
  cases hb : p.sete12 <;> cases hf : p.forrang35 <;>
    simp [evaluerSituasjon, normsettFor, oppgaveLøsbar, hb, hf,
      klassifiserNormsett, harLovligValg, harTomRegel, erLovlig,
      bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Funn 140: Tiltale mot justitiarius (uten fratreden) gir hull nøyaktig når
    `Prins.kanAnlegges` viser at sak ikke kan anlegges. -/
theorem bro_s140_justitiarius (p : Tolkningsprofil) :
    evaluerSituasjon p .s140_justitiarius = .konsistent ↔
      ∃ v e, v ≠ .ikkeAnlegg ∧ riksrettsforløp p.riksrettSammensetning true v e := by
  rw [kanAnlegges]
  cases h : p.riksrettSammensetning <;> simp [evaluerSituasjon, normsettFor, oppgaveLøsbar, h,
    klassifiserNormsett, harLovligValg, harTomRegel, erLovlig,
    bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Funn 143: Inhabil høyesterettsdommer i Riksretten gir hull nøyaktig når
    `Prins.inhabilLøsning` viser at ingen løsning finnes. -/
theorem bro_s143_inhabilDommer (p : Tolkningsprofil) :
    evaluerSituasjon p .s143_inhabilDommer = .konsistent ↔
      ∃ v, inhabilOk p.riksrettSammensetning .fraHøyesterett v := by
  rw [inhabilLøsning]
  cases h : p.riksrettSammensetning <;> simp [evaluerSituasjon, normsettFor, oppgaveLøsbar, h,
    klassifiserNormsett, harLovligValg, harTomRegel, erLovlig,
    bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Funn 146: Manglende utnevnelse av Riksrettens valgte medlemmer gir hull nøyaktig når
    `Prins.valgtSete` viser at setet ikke er gyldig uten kongelig utnevnelse. -/
theorem bro_s146_riksrettsUtnevnelse (p : Tolkningsprofil) :
    evaluerSituasjon p .s146_riksrettsUtnevnelse = .konsistent ↔
      seteOk p.dommer90 ⟨true, true, false⟩ := by
  rw [valgtSete]
  cases h : p.dommer90 <;> simp [evaluerSituasjon, normsettFor, oppgaveLøsbar, h,
    klassifiserNormsett, harLovligValg, harTomRegel, erLovlig,
    bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Funn 147: Valgting som slutter 5 dager inn i oktober gir hull mot § 68 nøyaktig når
    `Storting.valgtingIOktober` viser at ingen overgang holder første hverdag i oktober. -/
theorem bro_s147_oktoberValgting (p : Tolkningsprofil) :
    evaluerSituasjon p .s147_oktoberValgting = .konsistent ↔
      ∃ t g, overgangOk p.periode71 1460 5 t 1460 g := by
  rw [valgtingIOktober]
  cases h : p.periode71 <;> simp [evaluerSituasjon, normsettFor, oppgaveLøsbar, h,
    klassifiserNormsett, harLovligValg, harTomRegel, erLovlig,
    bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Funn 156: Fratreden før tiltale innenfor 15-årsfristen gir hull nøyaktig når
    `Prins.femtenÅrsadgang` viser at 15-årsadgangen ikke gjelder etter fratreden. -/
theorem bro_s156_foreldelseFratreden (p : Tolkningsprofil) :
    evaluerSituasjon p .s156_foreldelseFratreden = .konsistent ↔
      ∀ fratrer t, t ≤ 15 → adgangTilTiltale p.riksrettKrets .handlingen (some 15) fratrer t = true := by
  rw [femtenÅrsadgang p.riksrettKrets .handlingen (some 15) (by decide)]
  cases h : p.riksrettKrets <;> simp [evaluerSituasjon, normsettFor, oppgaveLøsbar, h,
    klassifiserNormsett, harLovligValg, harTomRegel, erLovlig,
    bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-- Funn 1 (§ 121): Vernet av to tredjedelskravet holder nøyaktig under `streng` tolkning,
    i samsvar med `Selvendring.strengtVern` og `Selvendring.åpentEksempel`. -/
theorem bro_s1_selvendring (p : Tolkningsprofil) :
    (evaluerSituasjon p .s1_selvendring = .konsistent ↔ p.selvendring121 = .streng) ∧
    (evaluerSituasjon p .s1_selvendring = .hull ↔ p.selvendring121 = .åpen) := by
  cases h : p.selvendring121 <;> simp [evaluerSituasjon, normsettFor, oppgaveLøsbar, h,
    klassifiserNormsett, harLovligValg, harTomRegel, erLovlig,
    bryterNorm, erAdgang, harLovligUtøvelse, lagNorm, alleSakshandlinger]

/-! ## Globale teoremer over hele profilrommet (alle 4 096 profiler) -/

/-- Ingen av de 4 096 tolkningsprofilene eliminerer all motstrid:
    funn 145 (§§ 57 og 59) er motstrid uansett hvordan de 12 tolkningene velges. -/
theorem ingenProfilUtenMotstrid (p : Tolkningsprofil) :
    ∃ s : Situasjon, evaluerSituasjon p s = .motstrid :=
  ⟨.s145_utjevning, bro_s145_utjevning p⟩

/-- Enhver tolkningsprofil har minst én motstrid i konsistenskartet. -/
theorem minstÉnMotstrid (p : Tolkningsprofil) :
    1 ≤ antallUtfall p .motstrid := by
  unfold antallUtfall alleSituasjoner
  simp [bro_s145_utjevning p]

/-- De fire utfallskategoriene partisjonerer alle 14 situasjonene for enhver profil. -/
theorem kartSumFjorten (p : Tolkningsprofil) :
    antallUtfall p .konsistent + antallUtfall p .motstrid +
      antallUtfall p .hull + antallUtfall p .tomRegel = 14 := by
  have h : ∀ l : List Situasjon,
      (l.filter (fun s => evaluerSituasjon p s == .konsistent)).length +
      (l.filter (fun s => evaluerSituasjon p s == .motstrid)).length +
      (l.filter (fun s => evaluerSituasjon p s == .hull)).length +
      (l.filter (fun s => evaluerSituasjon p s == .tomRegel)).length = l.length := by
    intro l
    induction l with
    | nil => rfl
    | cons x xs ih =>
      have hbeq : ∀ a b : NormativUtfall, (a == b) = decide (a = b) := fun _ _ => rfl
      cases hx : evaluerSituasjon p x <;>
        simp [List.filter, hx, hbeq] at ih ⊢ <;>
        omega
  simpa [antallUtfall, antallSituasjoner] using h alleSituasjoner

/-- Nærliggende profil gir nøyaktig 1 motstrid (funn 145), 0 hull, 0 tomme regler og 13 konsistente. -/
theorem nærliggendeProfil :
    antallUtfall nærliggende .motstrid = 1 ∧
    antallUtfall nærliggende .hull = 0 ∧
    antallUtfall nærliggende .tomRegel = 0 ∧
    antallUtfall nærliggende .konsistent = 13 := by
  decide

/-- Nærliggende profil oppnår det globale minimumet for antall motstrider over alle 4 096 profiler. -/
theorem nærliggendeErMinimal (p : Tolkningsprofil) :
    antallUtfall nærliggende .motstrid ≤ antallUtfall p .motstrid := by
  rw [nærliggendeProfil.1]
  exact minstÉnMotstrid p

/-- Streng ordlyd (med vernet § 121) gir 6 motstrider, 5 hull, 2 tomme regler og bare 1 konsistent. -/
theorem strengOrdlydProfil :
    antallUtfall strengOrdlyd .motstrid = 6 ∧
    antallUtfall strengOrdlyd .hull = 5 ∧
    antallUtfall strengOrdlyd .tomRegel = 2 ∧
    antallUtfall strengOrdlyd .konsistent = 1 := by
  decide

/-- Rettighetsforrang gir 3 motstrider, 0 hull, 1 tom regel og 10 konsistente. -/
theorem rettighetsforrangProfil :
    antallUtfall rettighetsforrang .motstrid = 3 ∧
    antallUtfall rettighetsforrang .hull = 0 ∧
    antallUtfall rettighetsforrang .tomRegel = 1 ∧
    antallUtfall rettighetsforrang .konsistent = 10 := by
  decide

/-- Streng Riksrett gir 2 motstrider, 4 hull, 0 tomme regler og 8 konsistente. -/
theorem strengRiksrettProfil :
    antallUtfall strengRiksrett .motstrid = 2 ∧
    antallUtfall strengRiksrett .hull = 4 ∧
    antallUtfall strengRiksrett .tomRegel = 0 ∧
    antallUtfall strengRiksrett .konsistent = 8 := by
  decide

/-- Åpen selvendring gir 1 motstrid, 1 hull (§ 121), 0 tomme regler og 12 konsistente. -/
theorem åpenEndringProfil :
    antallUtfall åpenEndring .motstrid = 1 ∧
    antallUtfall åpenEndring .hull = 1 ∧
    antallUtfall åpenEndring .tomRegel = 0 ∧
    antallUtfall åpenEndring .konsistent = 12 := by
  decide

end Grunnloven.Konsistenskart
