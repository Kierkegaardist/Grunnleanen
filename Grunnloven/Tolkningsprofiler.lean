import Grunnloven.Riket
import Grunnloven.Fullmakter
import Grunnloven.Storting
import Grunnloven.Dommerkrav
import Grunnloven.Riksrettsvern
import Grunnloven.Selvendring

/-!
# Tolkningsprofiler (milepæl 4)

Samler de 12 tolkningsvalgene fra `TOLKNINGER.md` og `MOTSTRID.md` i én
eksplisitt `Tolkningsprofil`-struktur som gjenbruker de eksisterende typene i
Lean-modellen.

Hver profil er et sett lesningsvalg. Modellen avgjør ikke hvilken profil som er
gjeldende rett — den viser nøyaktig hva som følger av hver kombinasjon.
-/

namespace Grunnloven.Tolkningsprofiler

open Grunnloven.Riket Grunnloven.Fullmakter Grunnloven.Storting
open Grunnloven.Prins Grunnloven.Selvendring

/-- En fullstendig tolkningsprofil over 12 dokumenterte tolkningsakser i
    Grunnleanen (2^12 = 4 096 mulige profiler). -/
structure Tolkningsprofil where
  /-- §§ 4 og 16 (funn 148): går § 4 foran som særregel, eller gjelder § 16 fullt for monarken? -/
  religion : Religionslesning
  /-- § 12 tredje ledd (funn 151): omfatter «sete i statsrådet» bare rådet eller også kongen/tronarvingen? -/
  sete12 : Setebegrep
  /-- §§ 12 og 35 (funn 151): går tronarvingens rett i § 35 foran forbudet i § 12 tredje ledd? -/
  forrang35 : Seteforrang
  /-- § 21 (funn 154): går lydighet mot konstitusjonen først, eller er pliktene sideordnet? -/
  lydighet21 : Lydighet
  /-- §§ 84 og 100 (funn 155): går § 84 foran § 100 sjette ledd for lukkede dører? -/
  offentlighet84 : Offentlighetsforrang
  /-- §§ 86 og 90 (funn 139 og 146): gjelder «dommere» i § 90 bare faste eller også konstituerte/riksrettsvalgte? -/
  dommer90 : Dommerbegrep
  /-- § 86 tredje ledd (funn 140 og 143): kan lov gi stedfortreder for høyesterettsdommer i Riksretten? -/
  riksrettSammensetning : Sammensetning
  /-- § 86 første ledd (funn 142 og 156): bestemmes tiltalekretsen ved handlingen eller ved anlegget? -/
  riksrettKrets : Krets
  /-- § 86 tredje ledd (funn 149): gjelder forbudet mot stortingsmedlemmer bare ved valget eller vedvarende? -/
  riksrettUtelukkelse : Utelukkelse
  /-- § 86 fjerde ledd (funn 149): gjelder regelen bare utløpt periode eller stenger den for å tre ut? -/
  riksrettFjerdeledd : Fjerdeledd
  /-- § 71 (funn 147): er valgperioden en felles fireårsperiode eller fire år fra den enkeltes tiltredelse? -/
  periode71 : Periodelesning
  /-- § 121 (funn 1): er to tredjedelskravet vernet mot selvendring (`streng`) eller kan det senkes (`åpen`)? -/
  selvendring121 : Tolkning
  deriving DecidableEq

/-- Nærliggende lesning: særregler går foran generelle regler, faste dommere i § 90,
    lov kan erstatte inhabil høyesterettsdommer i Riksretten, og § 121 verner seg selv. -/
def nærliggende : Tolkningsprofil where
  religion := .særregel
  sete12 := .rådet
  forrang35 := .særregel
  lydighet21 := .konstitusjonenFørst
  offentlighet84 := .særregel84
  dommer90 := .faste
  riksrettSammensetning := .lovKanErstatte
  riksrettKrets := .vedHandlingen
  riksrettUtelukkelse := .vedValget
  riksrettFjerdeledd := .varighet
  periode71 := .felles
  selvendring121 := .streng

/-- Streng ordlydslesning uten særregler: hver regel leses bokstavelig og sideordnet
    uten ulovfestet forrang, med fast sammensetning i § 86 og vidt dommerbegrep i § 90. -/
def strengOrdlyd : Tolkningsprofil where
  religion := .likVern
  sete12 := .alleSeter
  forrang35 := .ingen
  lydighet21 := .sideordnet
  offentlighet84 := .lovkrav100
  dommer90 := .alle
  riksrettSammensetning := .streng
  riksrettKrets := .vedAnlegg
  riksrettUtelukkelse := .vedvarende
  riksrettFjerdeledd := .fastSete
  periode71 := .hver
  selvendring121 := .streng

/-- Rettighetsforrang: som nærliggende, men uten særregel for § 4 foran § 16
    og uten særregel for § 84 foran § 100 sjette ledd. -/
def rettighetsforrang : Tolkningsprofil :=
  { nærliggende with religion := .likVern, offentlighet84 := .lovkrav100 }

/-- Streng Riksrett og vidt dommerbegrep: som nærliggende, men fast sammensetning i § 86,
    tiltalekrets ved anlegget og vidt dommerbegrep i § 90. -/
def strengRiksrett : Tolkningsprofil :=
  { nærliggende with
      dommer90 := .alle
      riksrettSammensetning := .streng
      riksrettKrets := .vedAnlegg }

/-- Åpen selvendring: som nærliggende, men § 121 tillater senking av eget flertallskrav. -/
def åpenEndring : Tolkningsprofil :=
  { nærliggende with selvendring121 := .åpen }

/-- Koder en tolkningsprofil som en 12-bits streng (`0` = nærliggende verdi, `1` = alternativ verdi). -/
def tilBitstreng (p : Tolkningsprofil) : String :=
  let b (x : Bool) : String := if x then "1" else "0"
  b (p.religion == .likVern) ++
  b (p.sete12 == .alleSeter) ++
  b (p.forrang35 == .ingen) ++
  b (p.lydighet21 == .sideordnet) ++
  b (p.offentlighet84 == .lovkrav100) ++
  b (p.dommer90 == .alle) ++
  b (p.riksrettSammensetning == .streng) ++
  b (p.riksrettKrets == .vedAnlegg) ++
  b (p.riksrettUtelukkelse == .vedvarende) ++
  b (p.riksrettFjerdeledd == .fastSete) ++
  b (p.periode71 == .hver) ++
  b (p.selvendring121 == .åpen)

/-- Konstruerer en tolkningsprofil fra en 12-bits heltallsmaske (`0 .. 4095`). -/
def fraMaske (maske : Nat) : Tolkningsprofil :=
  let bit (k : Nat) : Bool := (maske / (2 ^ k)) % 2 == 1
  { religion := if bit 0 then .likVern else .særregel
    sete12 := if bit 1 then .alleSeter else .rådet
    forrang35 := if bit 2 then .ingen else .særregel
    lydighet21 := if bit 3 then .sideordnet else .konstitusjonenFørst
    offentlighet84 := if bit 4 then .lovkrav100 else .særregel84
    dommer90 := if bit 5 then .alle else .faste
    riksrettSammensetning := if bit 6 then .streng else .lovKanErstatte
    riksrettKrets := if bit 7 then .vedAnlegg else .vedHandlingen
    riksrettUtelukkelse := if bit 8 then .vedvarende else .vedValget
    riksrettFjerdeledd := if bit 9 then .fastSete else .varighet
    periode71 := if bit 10 then .hver else .felles
    selvendring121 := if bit 11 then .åpen else .streng }

/-- Alle 4 096 mulige tolkningsprofiler i maskerekkefølge. -/
def alleProfiler : List Tolkningsprofil :=
  (List.range 4096).map fraMaske

theorem antallProfiler : alleProfiler.length = 4096 := by
  simp [alleProfiler]

theorem nærliggende_er_maske0 : fraMaske 0 = nærliggende := rfl

theorem strengOrdlyd_er_maske2047 : fraMaske 2047 = strengOrdlyd := rfl

end Grunnloven.Tolkningsprofiler
