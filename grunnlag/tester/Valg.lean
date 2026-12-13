import Grunnloven
open Grunnloven.Valg

-- § 54. Fristen for ordinært valg er uavhengig av fristen for avslutning.
#guard ordinærtValg 2021 2025 9
#guard !ordinærtValg 2021 2025 10
#guard !ordinærtValg 2021 2024 9
#guard kanEndreValgting (.stortinget 113) (.forlengelse 1) true true true true
#guard !kanEndreValgting (.stortinget 112) (.forlengelse 1) true true true true
#guard !kanEndreValgting (.stortinget 113) (.forlengelse 2) true true true true

-- Utsettelse når Stortinget kan eller ikke kan samles.
#guard kanEndreValgting (.stortinget 113) (.utsettelse 7) true true true true
#guard kanEndreValgting (.stortinget 113) (.utsettelse 8) true true true true
#guard !kanEndreValgting (.stortinget 113) (.utsettelse 8) true true true false
#guard kanEndreValgting (.kongenIStatsråd false) (.utsettelse 7) true true true true
#guard !kanEndreValgting (.kongenIStatsråd false) (.utsettelse 8) true true true true
#guard !kanEndreValgting (.kongenIStatsråd true) (.utsettelse 7) true true true true
#guard !kanEndreValgting (.kongenIStatsråd true) (.utsettelse 8) true true true true
#guard !kanEndreValgting (.kongenIStatsråd true) (.forlengelse 1) true true true true

-- Omvalg. Endre først bare om velgerne faktisk ble hindret.
#guard !kanVedtaOmvalg 113 true false true
#guard kanVedtaOmvalg 113 true true true
#guard !kanVedtaOmvalg 112 true true true
#guard !kanVedtaOmvalg 113 true true false

section
open Grunnloven.Storting
#guard omgjøringsforbud true true
#guard !omgjøringsforbud true false
#guard !omgjøringsforbud false true
#guard !valgbar (stemmerett true 2007 2025 true false) .ingen
#guard valgbar (stemmerett true 2007 2025 true true) .statsråd
#guard !utenMøteforbud .statsråd
#guard !pliktTilÅFøresOpp true
#guard pliktTilÅFøresOpp false
#guard !pliktTilÅMotta ⟨0⟩
#guard pliktTilÅMotta ⟨1⟩ && !pliktTilMelding ⟨1⟩
#guard pliktTilMelding ⟨2⟩
#guard klageinstans true true == some .høyesterett
#guard (klageinstans false true).isNone
#guard (klageinstans true false).isNone
#guard !feriereiseDekkes .representant 13
#guard feriereiseDekkes .representant 14
#guard feriereiseDekkes (.vararepresentant true) 14
#guard !feriereiseDekkes (.vararepresentant false) 15

-- § 66. Prøv begge ytringsstedene for hver kombinasjon av reise/opphold og unntak.
private def prøvVern (reiseEllerOpphold grepet forventetHeftelsesvern : Bool) : Bool :=
  [true, false].all fun iForsamlingen =>
    (vernMotHeftelse reiseEllerOpphold grepet, ansvarsvernUtenfor iForsamlingen) ==
      (forventetHeftelsesvern, if iForsamlingen then .vernet else .uavklart)

#guard prøvVern true false true
#guard prøvVern true true false
#guard prøvVern false false false
#guard prøvVern false true false

-- § 67. Alle listene er like lange. Bare rekkefølgen kan endres fritt.
example : rettSammensatt [1, 2] [2, 1] := by unfold rettSammensatt; decide
example : [1, 3].length = [1, 2].length ∧ ¬rettSammensatt [1, 2] [1, 3] := by
  unfold rettSammensatt
  decide
example : ¬rettSammensatt [1, 2] [1, 1] := by unfold rettSammensatt; decide
example : ¬rettSammensatt [1, 1] [1, 1] := by unfold rettSammensatt; decide

-- § 68. Møtested og kunngjøringsplikt i samme rekkefølge som i spørsmål 24.
private def stedOgPlikt (omstendigheter valg : Bool) : Sted × Bool :=
  let sted := møtested omstendigheter valg
  (sted, måBekjentgjøres sted)

#guard stedOgPlikt false false == (.hovedstaden, false)
#guard stedOgPlikt false true  == (.hovedstaden, false)
#guard stedOgPlikt true  false == (.hovedstaden, false)
#guard stedOgPlikt true  true  == (.annenBy, true)

-- § 69. Er Stortinget samlet, og finner Kongen sammenkalling nødvendig?
#guard !kanSammenkalle false false
#guard kanSammenkalle false true
#guard !kanSammenkalle true false
#guard !kanSammenkalle true true

#guard !iValgperioden 1 0
#guard iValgperioden 1 4
#guard !iValgperioden 1 5

-- §§ 54, 64 og 71. Omvalg i år 2 endrer ikke når perioden slutter.
private def prøvOmvalg (g : Omvalgsgrunnlag) : Bool :=
  vervIPeriodenVedOmvalg 1 2 g .venter &&
  vervIPeriodenVedOmvalg 1 2 g (.endeligGodkjent true) &&
  !vervIPeriodenVedOmvalg 1 2 g (.endeligGodkjent false) &&
  vervIPeriodenVedOmvalg 1 4 g (.endeligGodkjent true) &&
  !vervIPeriodenVedOmvalg 1 5 g (.endeligGodkjent true)

#guard prøvOmvalg .omvalgsvedtak
#guard prøvOmvalg (.ugyldighet .stortinget)
#guard prøvOmvalg (.ugyldighet .høyesterett)
#guard prøvOmvalg (.ugyldighet .riksvalgstyret)

-- § 72. Skiftet mellom styrene i spørsmål 26.
#guard startår 2025 == 2027
#guard startår 2029 == 2031
#guard fungerer 2025 2030 && !fungerer 2029 2030
#guard !fungerer 2025 2031 && fungerer 2029 2031

example : fungerer 2029 2031 = true :=
  sammenhengendeFunksjon 2025 2030 (by decide) rfl

-- §§ 72–73. Medlemskrav, verv og kandidatur.
#guard gyldigSammensetning eksempelstyre
#guard !gyldigSammensetning { eksempelstyre with dommere := 4 }
#guard !gyldigSammensetning { eksempelstyre with varaForDommere := 2 }
#guard !kanOppnevnes [.annet, .vara .fylkesting]
#guard !kanOppnevnes [.politiskRådgiverPåStortinget]
#guard kanOppnevnes [.annet]
#guard !blirSittende true (.til .storting)
#guard !blirSittende true (.til .fylkesting)
#guard !blirSittende true (.til .kommunestyre)
#guard blirSittende true .annetValg
#guard blirSittende true .ingen
#guard !blirSittende false .ingen
#guard Grunnloven.ordinærtOppmøte 85
#guard !Grunnloven.vedtaksført 112
#guard Grunnloven.vedtaksført 113
#guard !Grunnloven.ordinærtOppmøte 170

private def brudd : Grunnlag := ⟨false, false, true, false⟩
#guard !gyldigLøsning brudd 84 56 84
#guard !gyldigLøsning brudd 84 84 84
#guard gyldigLøsning brudd 85 56 84
#guard !gyldigLøsning brudd 85 56 85
#guard gyldigLøsning brudd 85 57 85

-- Når alle fremmøtte stemmer, kreves minst 57 ja uansett oppmøte.
example (møtt ja : Nat) (h : gyldigLøsning brudd møtt ja møtt = true) : 57 ≤ ja := by
  have hm := (løsningKreverOppmøte _ _ _ _ h).1
  simp [gyldigLøsning, brudd, toTredjedeler] at h
  omega

#guard !gyldigLøsning brudd 85 86 86
#guard !gyldigLøsning brudd 85 86 85
#guard !gyldigLøsning brudd 85 0 0
#guard !gyldigLøsning ⟨true, false, false, false⟩ 85 85 85
#guard gyldigLøsning ⟨true, true, false, false⟩ 85 43 85
#guard !gyldigLøsning ⟨true, true, false, false⟩ 86 43 86
#guard gyldigLøsning { brudd with berSelv := true } 85 43 85
#guard !gyldigLøsning ⟨false, false, false, true⟩ 85 43 85

-- § 74. For lukkede dører gir bare én av åtte kombinasjoner adgang til debatten.
example : ∀ åpnet tillatelse kongen : Bool,
    statsrådKanDelta åpnet false tillatelse kongen = true ↔
      åpnet = true ∧ tillatelse = true ∧ kongen = false := by decide

#guard statsrådKanDelta true true false false
#guard !statsrådKanDelta true true true true
#guard !statsrådKanStemme

-- § 75. Tidsgrense og kontroll.
#guard !innenSkattefrist 2025 2024
#guard innenSkattefrist 2025 2025
#guard innenSkattefrist 2025 2026
#guard !innenSkattefrist 2025 2027
#guard !innenSkattefrist 2025 2028

-- Uttrykkelig fornyelse i 2026 har sin egen frist.
#guard !innenSkattefrist 2026 2025
#guard innenSkattefrist 2026 2026
#guard innenSkattefrist 2026 2027
#guard !innenSkattefrist 2026 2028

#guard !gyldigApanasje true

-- § 75 bokstav h. Samme statssak, fire personkategorier.
#guard !kanInnkalles .kongen
#guard !kanInnkalles .øvrigKongefamilie
#guard kanInnkalles .prinsEllerPrinsesseMedEmbete
#guard kanInnkalles .annen

#guard regnskapIRettTid 6
#guard !regnskapIRettTid 7
#guard !kanVæreOmbud true
end

-- §§ 56–59. Begge eksemplene fra flereFordelingerMulige, i fast distriktsrekkefølge.
private def fordelingA := 8 :: 8 :: List.replicate 17 9
private def fordelingB := 7 :: 9 :: List.replicate 17 9

example : (fordelingA.map (· - 1)).sum = 150 :=
  direkteTotalt fordelingA (by unfold distriktskrav; decide)
example : (fordelingB.map (· - 1)).sum = 150 :=
  direkteTotalt fordelingB (by unfold distriktskrav; decide)

#guard fordelingA.map (· - 1) == 7 :: 7 :: List.replicate 17 8
#guard fordelingB.map (· - 1) == 6 :: 8 :: List.replicate 17 8

-- Et underskudd hjelper bare partier som oppfyller tredje ledd.
#guard kanFåUtjevning true true 400 10000 6 7
#guard !kanFåUtjevning true true 399 10000 6 7
#guard !kanFåUtjevning true true 400 10000 8 7

def distrikt (tall : List Nat) (baklengs : Bool) : Distrikt :=
  ⟨fun i => tall[i]?.getD 0, if baklengs then 3 else 0,
    if baklengs then [2,1,0] else [1,2,3]⟩

-- § 59. Tindelaget har indeks 3 og får det siste direktemandatet.
private def tindelaget := distrikt [45000, 32000, 19400, 3600] false
#guard (fordel tindelaget 19).count 3 == 0
#guard (fordel tindelaget 20).count 3 == 1

-- De to landsresultatene i simulatoren prøves uavhengig av distriktet.
#guard !kvalifisert true true 119999 3000000
#guard kvalifisert true true 120000 3000000

-- Etter første mandat er 15/3 lik 7/1,4. Flest stemmer går foran loddet.
#guard (fordel (distrikt [15,7,0,0] false) 3).reverse == [0,0,1]
#guard (fordel (distrikt [15,7,0,0] true) 3).reverse == [0,0,1]

-- I simulatorens «Likt stemmetall» avgjør loddet første og fjerde mandat.
private def liktStemmetall (baklengs : Bool) (n : Nat) :=
  (fordel (distrikt [1000,1000,500,0] baklengs) n).reverse

#guard liktStemmetall false 3 == [0,1,2]
#guard liktStemmetall false 4 == [0,1,2,0]
#guard liktStemmetall false 5 == [0,1,2,0,1]
#guard liktStemmetall true 3 == [1,0,2]
#guard liktStemmetall true 4 == [1,0,2,1]
#guard liktStemmetall true 5 == [1,0,2,1,0]
#guard fordel (distrikt [10,10,10,10] true) 4 == [0,1,2,3]
example : kvalifisert true true 399 10000 = false := by decide
example : kvalifisert true true 400 10000 = true := by decide

-- §§ 57 og 59. 26 like store partier har 100 av 2600 stemmer, under 4 %.
-- Alle har liste i alle distrikter, men ingen kvalifiserer.
private def likeStore : List Landsparti :=
  List.replicate 26 ⟨true, true, 100, 6, 0⟩
#guard likeStore.all (!·.kvalifiserer 2600)
example (v : Utjevningsplass) (hv : v ∈ valgmuligheter likeStore) :
    ∃ r, bryter 2600 v r = true :=
  ingenKvalifiserer likeStore 2600 (by decide) v hv

-- Det største partiet har 40 %, men mangler liste i ett distrikt.
private def regionalt : List Landsparti :=
  ⟨true, false, 400, 70, 0⟩ :: List.replicate 16 ⟨true, true, 37, 5, 0⟩
#guard regionalt.all (!·.kvalifiserer 1000)
#guard (⟨true, true, 37, 5, 0⟩ : Landsparti).kvalifiserer 1000 == false

-- Med ett parti på nøyaktig 4 % og liste overalt får det alle 19.
private def ettParti : Landsparti := ⟨true, true, 40, 3, 22⟩
#guard ettParti.kvalifiserer 1000
#guard ettParti.kanFå 1000
#guard !(({ ettParti with stemmer := 39 } : Landsparti).kvalifiserer 1000)
example : beregningStemmer [ettParti] 1000 := fun _ => by decide
example : ∃ v, lovligPlass [ettParti] 1000 v :=
  (utjevningMulig [ettParti] 1000 (fun _ => by decide)).mpr ⟨ettParti, by simp, by decide⟩

-- Hvert valg bryter nøyaktig én regel når ingen kvalifiserer.
#guard bryter 1000 .ubesatt .antall57
#guard bryter 1000 (.somDirekte ettParti) .første59
#guard bryter 1000 (.utjevning { ettParti with stemmer := 39 }) .tredje59
#guard bryter 1000 (.utjevning { ettParti with landstall := 3 }) .fjerde59
#guard !bryter 1000 (.utjevning ettParti) .fjerde59

section
open Grunnloven.Storting
-- §§ 54, 68 og 71. Valgdag mandag 10. september 2029, utsatt 28 dager til
-- 8. oktober. Dag 0 er mandag 1. oktober 2029, og mandag 3. oktober 2033
-- er dag 1463. Om valgtinget er avsluttet innen én måned, oppgis separat.
#guard kanEndreValgting (.stortinget 113) (.utsettelse 28) true true true true
example : overgangOk .felles 1463 7 7 1463 false := by unfold overgangOk; decide
example : dagerUtenStorting 7 false = 7 := rfl
example : ¬overgangOk .felles 1463 7 7 1463 true := by unfold overgangOk; decide
example : ¬∃ t g, overgangOk .hver 1463 7 t 1463 g := by
  rw [valgtingIOktober]; decide
example : overgangOk .hver 1463 7 7 1470 false := by unfold overgangOk; decide
example : ¬overgangOk .hver 1463 7 7 1469 false := by unfold overgangOk; decide
example : overgangOk .hver 1463 0 0 1463 true := by unfold overgangOk; decide
end

def main : IO Unit := do
  let valg := [false, true]
  for norsk in valg do
    for år in [2006, 2007, 2008] do
      for ute in valg do
        for lov in valg do
          IO.println (stemmerett norsk år 2025 ute lov)
  for registrert in valg do
    for alle in valg do
      for t in [1:101] do
        for s in [:t + 1] do
          IO.println (kvalifisert registrert alle s t)
  let tall := [0, 1, 7, 15, 10000000]
  for a in tall do
    for b in tall do
      for c in tall do
        for d in tall do
          if a + b + c + d > 0 then
            for baklengs in valg do
              IO.println (String.join ((fordel (distrikt [a,b,c,d] baklengs) 30).reverse.map toString))
