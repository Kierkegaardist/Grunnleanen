import Grunnloven
open Grunnloven.Arv

example : søsken 1970 false 1971 true = [1] := by decide
example : søsken 1971 false 1973 true = [1, 0] := by decide
example : søsken 1989 false 1989 true = [1, 0] := by decide
example : gren 1989 false 0 ++ gren 2020 false 0 < gren 1990 true 1 := by decide
example : gren 1989 true 1 ++ gren 2020 false 0 < gren 1988 false 0 := by decide
example : arverett 1971 false false true true false .etterkommerAvSøsken = true := by decide
example : arverett 1971 false false true true false .utenfor = false := by decide
example : søsken 1989 false 1990 true = [0, 1] := by decide
example : søsken 1970 false 1971 false = [1] := by decide
example : arverett 1970 true false true true false .etterkommer = false := by decide
#guard !straksinnkalling false 17
#guard !straksinnkalling true 18
#guard straksinnkalling true 17
#guard !høyesterett true 17 .uteblitt 3
#guard høyesterett true 17 .uteblitt 4
#guard høyesterett true 17 .uteblitt 5
#guard !høyesterett true 18 .uteblitt 4
#guard !høyesterett false 17 .uteblitt 4
#guard !bruddPåStrakskrav true 17 .straks
#guard bruddPåStrakskrav true 17 .forsinket
#guard !høyesterett true 17 .forsinket 4
#guard !høyesterett true 17 .straks 4
#guard underMindreårighet 17 false false .ikkeForetatt = some .statsrådet
#guard underMindreårighet 17 true false .avStortinget = some .statsrådet
#guard underMindreårighet 17 true true .ikkeForetatt = none
#guard underMindreårighet 17 true true .avAndre = none
#guard underMindreårighet 17 true true .avStortinget = some .stortingsvalgteFormyndere
#guard underMindreårighet 18 true true .avStortinget = some .myndigMonark
#guard nyvalg true false false = some .statsrådet
example : nyvalg true true false = none := by decide
#guard kanForeslå []
#guard !kanForeslå [false, true]
#guard !kanVelge [] .mangler
#guard !kanVelge [] .uavgjort
#guard !kanVelge [] .bifalt
#guard kanVelge [false] .avvist
#guard !kanVelge [true] .avvist
#guard !måErklære 17 false
#guard måErklære 18 false
#guard måErklære 19 false
#guard !måErklære 18 true
example : kongeed 17 true false = .ingen := by decide
example : kongeed 18 false true = .ingen := by decide
example : kongeed 18 true true = .forStortinget := by decide
example : kongeed 18 true false = .skriftligIStatsrådetOgGjentaPåFørsteStorting := by decide
private def iFelt : Situasjon := ⟨true, true, false, true, true, true, 50, 18⟩
example : regent iFelt = .kongen := by decide
example : regent { iFelt with iFelt := false } = .nærmeste := by decide
example : regent { iFelt with iFelt := false, syk := true } = .nærmeste := by decide
example : regent { iFelt with syk := true } = .nærmeste := by decide
example : regent { iFelt with syk := true, nærmestKan := false } = .barnet := by decide
example : regent { iFelt with syk := true, nærmestKan := false, barnKan := false } =
    .statsrådet := by decide
private def hindret : Situasjon := { iFelt with iFelt := false, nærmestKan := false }
example : regent hindret = .barnet := by decide
example : regent { hindret with barnAlder := 17 } = .statsrådet := by decide
example : regent { hindret with barnErNeste := false } = .statsrådet := by decide
example : regent { hindret with barnKan := false } = .statsrådet := by decide

-- § 44, spørsmål 16. Forelderen har avlagt eden i alle fire tilfeller.
private def edVedBytte (forelderKan barnEd samlet : Bool) : Ed :=
  let utøver := regent { iFelt with syk := true, nærmestKan := forelderKan }
  regented utøver (if utøver == .barnet then barnEd else true) samlet

example : edVedBytte true false true = .ingen := by decide
example : edVedBytte false false true = .skriftligForStortinget := by decide
example : edVedBytte false false false = .skriftligIStatsrådetOgSendTilNesteStorting := by decide
example : edVedBytte false true false = .ingen := by decide

section
open Grunnloven.Riket

example : tittelkrav True True := id
example : ¬tittelkrav True False := fun h => h trivial
example : tittelkrav False False := id
#guard !rettTilSete 17
#guard rettTilSete 18
#guard rådssete 18 false false
#guard !rådssete 18 true false
#guard !rådssete 19 false true
end

#guard !taper false true true 76 114
#guard taper false true true 75 114
#guard taper true true true 76 114
#guard taper false true false 114 114
#guard taper true true true 114 114
#guard !taper false false false 0 0
-- Forelderen og det andre barnet rammes ikke av det første barnets brudd.
example :
    let forelder := [taper false true true 76 114]
    let første := taper true false false 0 0 :: forelder
    tapILinjen forelder = false ∧ tapILinjen første = true ∧
      tapILinjen (false :: første) = true ∧ tapILinjen (false :: forelder) = false := by
  decide

-- Med 75 ja rammes også barnets barn. Et søsken følger den felles linjen.
example :
    let brudd := taper false true true 75 114
    tapILinjen [false, brudd, false] = true ∧
      tapILinjen [false, false] = false ∧ tapILinjen [false, true] = true := by
  decide

#guard rettDommer true false
#guard rettDommer false true
#guard rettDommer true true
#guard !rettDommer false false

def main : IO Unit := do
  let valg := [false, true]
  let år := [1969, 1970, 1971, 1972, 1989, 1990, 1991, 2026]
  for a in år do
    for b in år do
      if a ≤ b then
        for m in valg do
          for n in valg do
            IO.println (reprStr (søsken a m b n))
  for g in valg do
    for k in valg do
      for s in valg do
        for stemmer in [1:170] do
          for ja in [:stemmer + 1] do
            IO.println (taper g k s ja stemmer)
  for u in valg do
    for f in valg do
      for s in valg do
        for n in valg do
          for b in valg do
            for k in valg do
              for a in [17, 18, 19] do
                for d in [17, 18, 19] do
                  IO.println ((reprStr (regent ⟨u, f, s, n, b, k, a, d⟩)).splitOn ".").getLast!
  for u in [Utøver.kongen, .nærmeste, .barnet, .statsrådet] do
    for avlagt in valg do
      for samlet in valg do
        IO.println ((reprStr (regented u avlagt samlet)).splitOn ".").getLast!

#guard nyvalg false false false = none
#guard nyvalg true false true = none
#guard regnskapspliktOppfylt false .mangler .mangler
#guard regnskapspliktOppfylt true .iTide .iTide
#guard !regnskapspliktOppfylt true .mangler .iTide
#guard !regnskapspliktOppfylt true .iTide .mangler
#guard !regnskapspliktOppfylt true .sent .iTide
#guard !regnskapspliktOppfylt true .iTide .sent
#guard børOrdneOppdragelse 17 true false false
#guard !børOrdneOppdragelse 18 true false false
#guard !børOrdneOppdragelse 17 false false false
#guard !børOrdneOppdragelse 17 true true false
#guard !børOrdneOppdragelse 17 true false true

namespace PrøvePrins
open Grunnloven.Prins Grunnloven.Storting

def hørt : Grunnloven.Fullmakter.Embetssak → Bool
  | .utnevnelse 7 => true
  | _ => false

#guard muligForløp hørt 7 false .førTiltredelse && !kanInnkalles (rolle .førTiltredelse)
#guard muligForløp hørt 7 false .iEmbetet && kanInnkalles (rolle .iEmbetet)
#guard muligForløp hørt 7 false .etterFratreden && !kanInnkalles (rolle .etterFratreden)
#guard !muligForløp hørt 8 false .iEmbetet
#guard muligForløp hørt 7 true .førTiltredelse
#guard !muligForløp hørt 7 true .iEmbetet
#guard !muligForløp hørt 7 true .etterFratreden

example : muligForløp hørt 7 false .iEmbetet ∧
    stortingsvalgISaken .iEmbetet true false ∧
    stortingsvalgISaken .iEmbetet false false ∧
    ¬stortingsvalgISaken .iEmbetet true true ∧
    ¬stortingsvalgISaken .iEmbetet false true := by
  simp only [møteUtenDom]
  decide

def a : Dommer := ⟨true, true, .ja, .nei⟩
def b : Dommer := ⟨true, false, .ja, .ja⟩

example : ¬fellesValg a b :=
  (deltOppfyllelse a b (.inl (by constructor <;> rfl))
    (.inr ⟨rfl, rfl, rfl⟩)).mpr (by simp [mandat, domstolskrav, rettDommer, a, b])

example : fellesValg a { b with utpekt := true } :=
  ⟨_, .inr rfl, ⟨rfl, rfl⟩, rfl, rfl, rfl⟩

example : ¬fellesValg a { b with utpekt := true, tilgjengelig := false } ∧
    ¬fellesValg { a with upartisk := .ja, uavhengig := .ukjent } b := by
  simp only [fellesValg, or_and_right, exists_or, exists_eq_left]
  simp [mandat, domstolskrav, rettDommer, a, b]

/-- Kandidat 2 til embete 7, hørt i sak 7. Bare innstillingen varierer. -/
def søknad (k e : Nat) : Utnevning :=
  ⟨2, 7, fun n sak => n == 2 && hørt sak, fun n s => n == k && s == e⟩

#guard embetskrav (søknad 2 7) true
#guard !embetskrav (søknad 2 7) false
#guard !embetskrav (søknad 1 7) true
#guard !embetskrav (søknad 2 8) true
#guard !embetskrav { søknad 2 7 with hørtFørVedtak := fun _ _ => false } true

example : (false = true → embetskrav (søknad 1 7) true) :=
  (valgVedUtnevning _ _ _).mpr (.inl rfl)

example : ¬(true = true → embetskrav (søknad 1 7) true) := fun h =>
  Bool.noConfusion (((valgVedUtnevning _ _ _).mp h).resolve_left Bool.noConfusion).2.2

example : ¬ordinærISaken (søknad 2 7) true b ∧
    ordinærISaken (søknad 2 7) true { b with utpekt := true } ∧
    ¬ordinærISaken (søknad 2 7) false { b with utpekt := true } := by
  simp [ordinærISaken, mandat, rettDommer, b]
  rfl

example : mandat { b with utpekt := true } ∧
    ¬∃ valg, ordinærISaken (søknad 1 7) true { b with utpekt := valg } :=
  ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion ((veiTilSaken _ _ b).mp h).2.2.1⟩

example : overtakelse a b 69 true false false ∧
    ¬overtakelse a b 69 false false false ∧
    ¬overtakelse a b 69 true false true ∧
    ¬overtakelse a b 69 true true false ∧
    overtakelse a b 70 true false true ∧
    overtakelse a b 70 true true false ∧
    ¬overtakelse a b 70 false true true := by
  have ha : ¬domstolskrav a := by simp [domstolskrav, a]
  have hb : domstolskrav b := ⟨rfl, rfl, rfl⟩
  simp only [bytteUtenInngrep a b ha hb]
  decide

#guard !Grunnloven.Domstoler.forflytningForbudtEtter90 69 false

example : ¬∃ avgjør, ankeforløp .må true false false avgjør := fun h => by
  simpa using (høyesterettISaken .må true false false).mp h

example : ankeforløp .kan true false false false ∧
    ankeforløp .må true true false false ∧
    ankeforløp .må true false true true ∧
    ¬ankeforløp .må true false true false ∧
    ¬ankeforløp .kan false false true true ∧
    ¬ankeforløp .kan true false false true := by
  simp [ankeforløp, rettDommer]

/-- Fristen er 30 dager. Bare dagen for høring og innstilling og
    tilgangen på en annen dommer varierer. -/
def plan (klar : Option Nat) (annen : Bool) : Tidsplan := ⟨30, klar, annen⟩

example : ¬∃ n u d, lovligTidsplan (plan (some 40) false) n u d := fun h => by
  simpa [plan] using (rimeligTidMulig _).mp h

example : ¬∃ n u d, lovligTidsplan (plan none false) n u d := fun h => by
  simpa [plan] using (rimeligTidMulig _).mp h

example : lovligTidsplan (plan (some 40) true) false 0 5 ∧
    lovligTidsplan (plan (some 20) false) true 20 25 ∧
    ¬lovligTidsplan (plan (some 20) false) true 15 25 ∧
    ¬lovligTidsplan (plan (some 20) false) true 20 10 ∧
    ¬lovligTidsplan (plan (some 20) false) true 20 31 := by
  refine ⟨⟨by simp, fun _ => rfl, by decide⟩, ⟨fun _ => ⟨⟨20, rfl, by decide⟩, by decide⟩,
    by simp, by decide⟩, ?_, ?_, ?_⟩ <;>
    simp [lovligTidsplan, plan]

example : forenlig ⟨false, true, false⟩ true ∧
    ¬forenlig ⟨false, true, true⟩ true ∧
    ¬forenlig ⟨false, false, false⟩ true ∧
    ¬forenlig ⟨false, true, false⟩ false ∧
    ¬forenlig ⟨true, true, false⟩ false := by
  simp [utpekingForenlig]

#guard sikretUavhengig ⟨false, true, false⟩ && !sikretUavhengig ⟨true, true, false⟩

/-- Samme frist som i `plan`. Den faste stillingen er klar først dag 40. -/
def konst (klar : Option Nat) (vern : Bool) : Konstitusjon := ⟨klar, vern⟩

example : konstitusjonOk .faste (konst none true) 30 30 ∧
    ¬konstitusjonOk .faste (konst none true) 30 31 ∧
    ¬konstitusjonOk .faste (konst (some 10) false) 30 20 ∧
    konstitusjonOk .alle (konst (some 10) false) 30 10 ∧
    ¬konstitusjonOk .alle (konst (some 10) false) 30 9 := by
  simp [konstitusjonOk, konst, sikretUavhengig, vernFor]

example : ¬∃ d, konstitusjonOk .alle (konst (some 40) true) 30 d := fun h => by
  simpa [konst] using (konstitusjonFyllerHullet _ _ _).mp h

example : ¬∃ d, konstitusjonOk .alle (konst none true) 30 d := fun h => by
  simpa [konst] using (konstitusjonFyllerHullet _ _ _).mp h

/-- Sju faste dommere. Justitiarius har kortest embetsalder. -/
def hr : List Grunnloven.Domstoler.Dommer :=
  [⟨"A", 20, true, false⟩, ⟨"B", 18, true, false⟩, ⟨"C", 15, true, false⟩,
   ⟨"D", 12, true, false⟩, ⟨"E", 9, true, false⟩, ⟨"F", 25, false, false⟩,
   ⟨"J", 1, true, true⟩]

#guard (Grunnloven.Domstoler.høyesterettsmedlemmer hr).map (·.navn) == ["J", "A", "B", "C", "D"]
#guard !(Grunnloven.Domstoler.høyesterettsmedlemmer hr).any (·.navn == "E")

example : (¬∃ v e, v ≠ .ikkeAnlegg ∧ riksrettsforløp .streng true v e) ∧
    (∃ v e, v ≠ .ikkeAnlegg ∧ riksrettsforløp .streng false v e) ∧
    (∃ v e, v ≠ .ikkeAnlegg ∧ riksrettsforløp .lovKanErstatte true v e) ∧
    riksrettsforløp .streng true .ikkeAnlegg false ∧
    ¬riksrettsforløp .lovKanErstatte true .anleggMedErstatter true := by
  simp only [kanAnlegges]
  refine ⟨by simp, by simp, by simp, ikkeAnleggAlltid _ _, fun h => ?_⟩
  exact absurd (tiltaleErIkkeAnke _ _ _ _ h) (by decide)

example : prinsestraff .bareDomstol .utpekt true true ∧
    ¬prinsestraff .bareDomstol .kongen true true ∧
    prinsestraff .ogsåKongen .kongen true true ∧
    ¬prinsestraff .ogsåKongen .ingen true true ∧
    ¬prinsestraff .bareDomstol .utpekt false true ∧
    prinsestraff .bareDomstol .ingen false false := by
  simp only [straffEtterDom]
  refine ⟨by simp, by simp, by simp, by simp, by simp, ?_⟩
  simp [prinsestraff, Grunnloven.Rettigheter.straffekrav, erDom]

example : ¬(prinsestraff .ogsåKongen .kongen true true ∧
    (Avgjør.kongen = .kongen → sikretUavhengig ⟨true, true, false⟩)) := fun h =>
  Avgjør.noConfusion ((bareUtpektDommer _ _ _ _ _).mp h).2

example : kanStillesFor .streng .vedHandlingen .førAnlegg ∧
    ¬kanStillesFor .streng .vedHandlingen .etterAnlegg ∧
    ¬kanStillesFor .streng .vedHandlingen .aldri ∧
    ¬kanStillesFor .streng .vedAnlegg .førAnlegg ∧
    kanStillesFor .lovKanErstatte .vedAnlegg .etterAnlegg ∧
    ¬kanStillesFor .lovKanErstatte .vedAnlegg .førAnlegg := by
  simp only [fratredenOgAnsvar]
  decide

#guard !jSitter .førAnlegg && jSitter .etterAnlegg && jSitter .aldri

example : inhabilOk .lovKanErstatte .fraHøyesterett .erstattes ∧
    inhabilOk .lovKanErstatte .fraHøyesterett .trerUt ∧
    ¬inhabilOk .lovKanErstatte .valgt .sitter ∧
    ¬inhabilOk .streng .fraHøyesterett .erstattes := by
  refine ⟨⟨by simp, .inr rfl, fun _ => .inr rfl⟩, ⟨by simp, .inr rfl, by simp⟩,
    fun h => h.1 rfl, fun h => ?_⟩
  simpa using (inhabilLøsning _ _).mp ⟨_, h⟩

#guard antallEtter .trerUt == 10 && antallEtter .erstattes == 11

#guard avsettingForbudt 69 (some 60) && avsettingForbudt 72 none
#guard avsettingForbudt 72 (some 73) && !avsettingForbudt 72 (some 72)
#guard forflytningForbudt 75 true && !forflytningForbudt 75 false

example : overtakelse22 a b 72 none true false false false false ∧
    ¬overtakelse22 a b 72 none true true false false false ∧
    overtakelse22 a b 72 (some 70) true true false false false ∧
    ¬overtakelse22 a b 72 (some 70) true false true false false ∧
    ¬overtakelse22 a b 69 (some 60) true true false false false ∧
    ¬overtakelse22 a b 72 none true false false true false ∧
    overtakelse22 a b 72 none true false false true true := by
  have ha : ¬domstolskrav a := by simp [domstolskrav, a]
  have hb : domstolskrav b := ⟨rfl, rfl, rfl⟩
  simp only [bytteMed22 a b ha hb]
  decide

-- §§ 86 og 90. De fire radene i spørsmål 146.
example : seteOk .faste ⟨true, false, false⟩ ∧ seteOk .alle ⟨true, true, true⟩ ∧
    ¬seteOk .alle ⟨true, true, false⟩ ∧ ¬seteOk .alle ⟨true, false, true⟩ ∧
    ¬seteOk .alle ⟨false, true, true⟩ ∧ ¬seteOk .faste ⟨false, true, true⟩ := by
  simp only [valgtSete]
  decide

-- Seks valgte, men ett mangler utnevnelse.
example : valgteOk .faste (List.replicate 6 ⟨true, false, false⟩) ∧
    ¬valgteOk .alle (⟨true, true, false⟩ :: List.replicate 5 ⟨true, true, true⟩) ∧
    valgteOk .alle (List.replicate 6 ⟨true, true, true⟩) := by
  refine ⟨⟨rfl, fun s hs => ?_⟩, énNektelseStanser true _, ⟨rfl, fun s hs => ?_⟩⟩ <;>
    simp at hs <;> subst hs <;> simp [seteOk]

end PrøvePrins
-- §§ 4, 6, 16 og 36. De fire veiene i spørsmål 148.
section
open Grunnloven.Riket
#guard bryterVei .likVern false .bekjenner .p16
#guard !bryterVei .særregel false .bekjenner .p16
#guard !bryterVei .likVern true .bekjenner .p16
#guard bryterVei .særregel false .utenBekjennelse .p4
#guard bryterVei .særregel false .taperFør .p36
#guard bryterVei .særregel false .bliUte .p4
example : ¬∃ v, lovligVei .likVern false v := by
  rw [(arvingensVei _ _).1]; decide
example : lovligVei .særregel false .bekjenner ∧ lovligVei .likVern true .bekjenner :=
  ⟨fun r => by cases r <;> rfl, fun r => by cases r <;> rfl⟩
end

-- §§ 63 og 86. De tre valgene i spørsmål 149.
section
open Grunnloven.Prins
#guard bryterMedlem .vedValget .varighet .nekterValget .p63
#guard !bryterMedlem .vedValget .fastSete .sitterBegge .p86tredje
#guard bryterMedlem .vedvarende .varighet .sitterBegge .p86tredje
#guard bryterMedlem .vedvarende .fastSete .trerUt .p86fjerde
example : ¬∃ v, lovligMedlemsvalg .vedvarende .fastSete v := by
  rw [(medlemsvalg _ _).1]; decide
example : lovligMedlemsvalg .vedValget .varighet .sitterBegge ∧
    lovligMedlemsvalg .vedValget .varighet .trerUt ∧
    lovligMedlemsvalg .vedValget .fastSete .sitterBegge ∧
    ¬lovligMedlemsvalg .vedValget .fastSete .trerUt ∧
    lovligMedlemsvalg .vedvarende .varighet .trerUt ∧
    ¬lovligMedlemsvalg .vedvarende .varighet .sitterBegge := by
  refine ⟨fun r => ?_, fun r => ?_, fun r => ?_, fun h => ?_, fun r => ?_, fun h => ?_⟩
  all_goals first | (cases r <;> rfl) | exact absurd (h .p86fjerde) (by decide) |
    exact absurd (h .p86tredje) (by decide)
example : inhabilOk .streng .valgt .erstattes := stedfortrederFyller _
end

-- §§ 62 og 63. Utnevnelse etter fristen i spørsmål 150.
section
open Grunnloven.Storting
#guard bryterListe .fremTilValget .tillatt .tiltrerOgStår .p62
#guard !bryterListe .vedGodkjenning .sperret .tiltrerOgStår .p62
#guard bryterListe .vedGodkjenning .sperret .tiltrerOgStrykes .p63
#guard !bryterListe .fremTilValget .tillatt .tiltrerOgStrykes .p63
example : ¬∃ v, v ≠ .venter ∧ lovligListevalg .fremTilValget .sperret v := by
  rw [(utnevntEtterFristen _ _).2]; decide
example : lovligListevalg .fremTilValget .sperret .venter := (utnevntEtterFristen _ _).1
end

-- §§ 12, 30 og 35. Tronarvingen i spørsmål 151.
section
open Grunnloven.Riket
#guard !kanTaSete .alleSeter .ingen .barn && !kanTaSete .alleSeter .ingen .søsken
#guard kanTaSete .alleSeter .ingen .barnebarn && kanTaSete .alleSeter .ingen .annen
#guard kanTaSete .alleSeter .særregel .barn && kanTaSete .rådet .ingen .barn
example : rådssete 18 false false ∧ ¬rådssete 17 false false := by decide
end

-- §§ 64, 72, 88 og 95. Høyesterettsdommere i riksvalgstyret i spørsmål 152.
section
open Grunnloven.Storting
#guard dommerplasser == 6
#guard klagenKanAvgjøres 20 6 5 && klagenKanAvgjøres 20 6 11 && !klagenKanAvgjøres 20 6 15
#guard klagenKanAvgjøres 5 0 5 && !klagenKanAvgjøres 5 1 5 && !klagenKanAvgjøres 5 5 1
#guard klagenKanAvgjøres 8 3 5 && !klagenKanAvgjøres 8 4 5
end

-- §§ 66 og 86. Ansvar for Stortingets medlemmer i spørsmål 153.
section
open Grunnloven.Prins
#guard !kanTiltales .bareYtringer .vern66 .ytring && kanTiltales .bareYtringer .vern66 .stemme
#guard !kanTiltales .medStemmer .vern66 .stemme && kanTiltales .medStemmer .vern66 .annet
#guard kanTiltales .medStemmer .særregel86 .ytring
end

-- §§ 21, 31 og 85. Lydighet mot Kongens befalinger i spørsmål 154.
section
open Grunnloven.Fullmakter
#guard !påbudtÅAdlyde .konstitusjonenFørst ⟨true, true, false⟩ && påbudtÅAdlyde .sideordnet ⟨true, true, false⟩
#guard lydighetsbrudd .sideordnet ⟨true, true, false⟩ true && lydighetsbrudd .sideordnet ⟨true, true, false⟩ false
#guard !lydighetsbrudd .sideordnet ⟨true, true, true⟩ false && !lydighetsbrudd .sideordnet ⟨false, true, false⟩ false
#guard !lydighetsbrudd .konstitusjonenFørst ⟨true, false, false⟩ true && lydighetsbrudd .konstitusjonenFørst ⟨true, false, false⟩ false
#guard !lydighetsbrudd .sideordnet ⟨false, false, false⟩ true && !lydighetsbrudd .sideordnet ⟨false, false, false⟩ false
end

-- § 86. Foreldelsesfristen og kretsen i spørsmål 156.
section
open Grunnloven.Prins
-- Fratrer etter to år. Loven setter fristen til 15 år.
#guard adgangTilTiltale .vedHandlingen .handlingen (some 15) (some 2) 1 && adgangTilTiltale .vedAnlegg .handlingen (some 15) (some 2) 1
#guard adgangTilTiltale .vedHandlingen .handlingen (some 15) (some 2) 10 && !adgangTilTiltale .vedAnlegg .handlingen (some 15) (some 2) 10
#guard !adgangTilTiltale .vedHandlingen .handlingen (some 15) (some 2) 16 && !adgangTilTiltale .vedAnlegg .fratreden (some 15) (some 2) 16
#guard adgangTilTiltale .vedHandlingen .fratreden (some 15) (some 2) 16 && !adgangTilTiltale .vedHandlingen .fratreden (some 15) (some 2) 18
-- 14 år er for kort, og den som fortsatt er medlem, er alltid i kretsen.
#guard !innenforFrist .handlingen (some 14) none 15 && innenforFrist .fratreden (some 14) none 15
#guard adgangTilTiltale .vedAnlegg .handlingen none none 40
end
