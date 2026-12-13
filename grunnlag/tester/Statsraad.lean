import Grunnloven
open Grunnloven.Statsråd

-- §§ 15, 27 og 30. Søknaden er levert, men medlemmet sitter fortsatt.
example : størrelse 8 ∧ måSøke .egen ∧ måInnvilge .egen true ∧
    beslutningsdyktig 8 7 ∧ ¬møtepliktOppfylt 8 7 false ∧
    forenligEtterMistillit true true .bareUtsettelse :=
  ⟨rfl, rfl, rfl, rfl, by decide, (enesteRådsvalg ..).mpr ⟨rfl, rfl, rfl⟩⟩

example (nødvendig nok : Bool) :
    (∃ valg, forenligEtterMistillit nødvendig nok valg) ↔ nødvendig ∧ nok := by
  simp [enesteRådsvalg]

section
open Grunnloven.Fullmakter

-- § 34. Kongen kan fastsette bestemmelser uten å gi noen tittel.
example : tittelhandlinger none none ∧ tittelhandlinger (some true) none ∧
    ¬tittelhandlinger (some false) none ∧
    ¬tittelhandlinger (some true) (some false) ∧
    tittelhandlinger (some true) (some true) := by
  simp [regelOgTildeling]

private def hørtOmSju : Embetssak → Bool
  | .utnevnelse 7 => true
  | _ => false

-- § 21. Samme høring, ulike kandidater og embeter.
#guard utnevntMedTiltredelsesvalg hørtOmSju 7 true true false
#guard !utnevntMedTiltredelsesvalg hørtOmSju 7 true true true
#guard utnevntMedTiltredelsesvalg hørtOmSju 7 false true true
#guard utnevntMedTiltredelsesvalg hørtOmSju 7 true false true
#guard !utnevntMedTiltredelsesvalg hørtOmSju 8 true true false

-- §§ 21, 23 og 34. Alle tre valg for prinsen, også med militært embete.
example (v : Option Bool) :
    (tittelOgTiltredelse hørtOmSju 7 true true v ↔ v = none) ∧
    (tittelOgTiltredelse hørtOmSju 7 false true v ↔ v = none ∨ v = some true) ∧
    (tittelOgTiltredelse hørtOmSju 8 false true v ↔ v = none) := by
  simp [muligeTitler, hørtOmSju]

private def betenkning (medlem bud : Bool) : Embetssak → Bool
  | .avskjed 1 => medlem
  | .avskjed 2 => bud
  | _ => false

-- §§ 15 og 22. Høring bare om budet hjelper ikke medlemmet.
example : ∀ vid søkt hørt : Bool,
    måInnvilge .samlet søkt = søkt ∧
    avskjedNå søkt vid (betenkning hørt true) = (hørt || (søkt && !vid)) := by decide

-- §§ 15, 22, 27 og 29. Før høring, ved høring og etter høring.
example : størrelse 10 ∧ måInnvilge .samlet true ∧
    ¬avskjedNå true true (betenkning false false) ∧
    måKonstituere 10 5 true = some 1 ∧ høringsvei 5 true true false .supplere ∧
    avskjedNå true true (betenkning true false) := by decide

example : ∀ v n s : Bool,
    høringsvei 5 v n s .straks = (n && !v) ∧
    høringsvei 5 v n s .supplere = n ∧ høringsvei 5 v n s .vente = s ∧
    høringsvei 6 v n s .straks = n ∧
    ¬høringsvei 6 v n s .supplere ∧ høringsvei 6 v n s .vente = s := by decide

-- §§ 14, 15 og 22. Kongen må høre rådet om hver av de to sakene ved vid lesning.
example : ∀ m b f t n : Bool,
    avskjedNå true true (betenkning m b) = m ∧
    (særskiltAvskjed (betenkning m b) f t n ↔ b ∧ ¬f ∧ (n ∨ ¬t)) := by
  intro m b f t n
  cases m <;> cases b <;> cases f <;> cases t <;> cases n <;>
    simp [avskjedNå, avskjedUtenDom, betenkning, særskiltAvskjed, leveringsvalg,
      innberetningEtterMistillit, driftTillatt, måSøke]

-- §§ 15 og 23. Samme mistillit og levert søknad, ulike stillinger.
example : ∀ n : Bool, innvilgelsesplikt .statsrådsmedlem .samlet true ∧
    ¬innvilgelsesplikt .statsrådsmedlem .samlet false ∧
    ¬innvilgelsesplikt .statssekretær .samlet true ∧
    ¬innvilgelsesplikt .annenEmbetsmann .samlet true ∧
    ¬beholderRangOgTittel .statsrådsmedlem n ∧
    ¬beholderRangOgTittel .statssekretær n ∧
    beholderRangOgTittel .annenEmbetsmann n = n := by decide

private def toSaker (sekretær kontor : Bool) : Embetssak → Bool
  | .avskjed 2 => sekretær
  | .avskjed 3 => kontor
  | _ => false

example : ∀ s k n : Bool,
    (ulikTittelrett (toSaker s k) 69 (some 70) (some 70) n ↔ n ∧ s ∧ k) ∧
    (ulikTittelrett (toSaker s k) 70 (some 70) (some 70) n ↔ n) ∧
    (ulikTittelrett (toSaker s k) 70 none (some 70) n ↔ n ∧ s) := by
  intro s k n
  simp [nårUlikTittelrett, toSaker, Option.any]

example : tittelvalg .annenEmbetsmann true none ∧
    ¬tittelvalg .annenEmbetsmann true (some false) ∧
    tittelvalg .annenEmbetsmann true (some true) ∧
    ¬tittelvalg .annenEmbetsmann false (some true) ∧
    ¬tittelvalg .statssekretær true none := by decide

-- §§ 13, 27 og 29. Tell hver møtende én gang, også ved dobbeltstemme.
private def avstemning (første : Bool) (resten : List Bool) (s : Option Bool) :=
  let alle := første :: resten
  if beslutningsdyktig 10 alle.length then
    vedtatt (alle.count true) (alle.count false) s første
  else none

#guard vedtatt 3 2 none false == some true
#guard avstemning false [true,true,false,true] none == none
#guard måKonstituere 10 5 true == some 1

-- A stemmer ja, B nei. Bare A og B bytter plass. Med statsministeren
-- til stede er det en av de fire øvrige som har den rollen.
private def beggeRekkefølger (fire : List Bool) (s : Option Bool) :=
  (avstemning true (false :: fire) s, avstemning false (true :: fire) s)

example : ∀ s : Option Bool,
    beggeRekkefølger [true,false,true,false] s =
      (some (s.getD true), some (s.getD false)) ∧
    beggeRekkefølger [true,false,true,true] s = (some true, some true) := by
  intro s
  cases s with
  | none => decide
  | some b => cases b <;> decide

-- § 13. Statsministerens plass står tom også ved fullt oppmøte ellers.
#guard utfallPåReise 10 3 3 true == .avgjort true
#guard utfallPåReise 10 3 3 false == .avgjort false
#guard utfallPåReise 10 3 2 true == .utsatt
#guard utfallPåReise 10 6 0 false == .uforenlig
#guard utfallPåReise 10 9 0 true == .avgjort true
#guard utfallPåReise 10 10 0 true == .uforenlig
#guard [utfallPåReise 10 3 3 true, utfallPåReise 10 3 3 false,
        utfallPåReise 10 3 2 true, utfallPåReise 10 6 0 false].map innberetningsplikt ==
    [some true, some true, some false, none]

-- §§ 13 og 32. Uten og med innberetning for hvert dokumentvalg.
#guard [none, some (false,false), some (false,true), some (true,false),
        some (true,true)].map (fun d => (fulgtOpp d false, fulgtOpp d true)) ==
    [(false,false), (false,false), (false,false), (false,false), (false,true)]

-- §§ 13 og 15. Avgjørelsen kommer før mistilliten og søknaden.
example : utfallPåReise 10 3 3 true = .avgjort true ∧ måSøke .samlet ∧
    måInnvilge .samlet true ∧ driftTillatt .samlet false false = some false := by decide

example (f n nå senere : Bool) :
    innberetningEtterMistillit f n nå senere ↔
      (if nå then (!f || n) else senere) = true := by
  cases f <;> cases n <;> cases nå <;> cases senere <;>
    simp [innberetningEtterMistillit, driftTillatt, måSøke,
      show innberetningsplikt (utfallPåReise 10 3 3 true) = some true from rfl]

private def sekretær (bud : Bool) : Tilknytning Nat Sekretæroppgave :=
  ⟨1, fun h => h ≠ .levere ∨ bud⟩

-- Også stemmegivning står uttrykkelig i oppdraget.
example : (sekretær false).tillater .stemme ∧
    innenFullmakt (sekretær false) 1 .forberede True ∧
    ¬ innenFullmakt (sekretær false) 1 .stemme False := by
  simp [sekretær, innenFullmakt]

#guard [false, true].map (fun f => (utfallPåReise 10 3 2 f, utfallPåReise 10 3 3 f)) ==
    [(.utsatt, .avgjort false), (.utsatt, .avgjort true)]

-- Bytt oppdragsgiver, oppgave, underskrift og mottak uavhengig av hverandre.
example (egen bud signert levert : Bool) :
    (innenFullmakt (sekretær bud) (if egen then 1 else 2) .levere True ∧
      fulgtOpp (some (true, signert)) levert) ↔
      (egen && bud && signert && levert) = true := by
  cases egen <;> cases bud <;> cases signert <;> cases levert <;>
    simp [innenFullmakt, sekretær, fulgtOpp, formVedForfall, Grunnloven.Riket.utferdiget,
      show innberetningsplikt (utfallPåReise 10 3 3 true) = some true from rfl]

-- Alle tre valg i hver av de 32 situasjonene, også når ingen kan levere senere.
example (f n g t s : Bool) :
    (leveringsvalg f n g t s .selv ↔ (!f || n) = true) ∧
    (leveringsvalg f n g t s .bud ↔ (g && (!t || !f || n)) = true) ∧
    (leveringsvalg f n g t s .vente ↔ s) := by
  cases f <;> cases n <;> cases g <;> cases t <;> cases s <;>
    simp [leveringsvalg, innberetningEtterMistillit, driftTillatt, måSøke,
      show innberetningsplikt (utfallPåReise 10 3 3 true) = some true from rfl]


-- §§ 31–32. Prøv også å la være å kontrasignere eller utferdige.
private def formprøver (s : Signatur) :=
  [none, some (false,false), some (true,false), some (false,true), some (true,true)].map
    (formVedForfall true s)

#guard formprøver .første == [false,false,false,false,true]
#guard formprøver .ingen == [false,false,false,false,true]
#guard formVedForfall false .første none
#guard !formVedForfall false .ingen (some (true,true))

-- § 29. Et oppdrag gir ikke en ekstra person, og omvendt.
example : måKonstituere 10 6 true = some 0 ∧ måKonstituere 10 5 true = some 1 ∧
    klarTilBehandling 10 6 0 true ∧ ¬klarTilBehandling 10 6 0 false ∧
    ¬klarTilBehandling 10 5 0 true ∧ ¬klarTilBehandling 10 5 0 false ∧
    klarTilBehandling 10 5 1 true ∧ ¬klarTilBehandling 10 5 1 false := by decide

-- Innstillingen er ja. Den som foredrar, vil si nei.
example : klarTilBehandling 10 6 0 true ∧
    rådVedForedrag false (some false) true ∧
    ¬rådVedForedrag false (some false) false ∧
    ¬rådVedForedrag false (some true) true ∧ ¬rådVedForedrag false none false ∧
    rådVedForedrag true (some true) true := by decide

-- Prøv begge personer og ingen underskrift, uavhengig av protesten.
example (først : Bool) :
    kontrasignert false false (signaturVedForfall først .denSomForedro) = først ∧
    kontrasignert false false (signaturVedForfall først .annetMedlem) = !først ∧
    ¬kontrasignert false false (signaturVedForfall først .ingen) := by
  cases først <;> decide

example : protestpliktOppfylt true true true ∧
    kontrasignert false false (signaturVedForfall true .denSomForedro) ∧
    ¬protestpliktOppfylt true true false ∧ ¬protestpliktOppfylt true false false := by decide

-- Kongen har hørt rådet om utsettelse, men beslutter likevel.
example : forenligEtterMistillit true true .bareUtsettelse ∧
    ¬ muligProtest true true true false false ∧
    ¬ muligProtest true true true true false ∧
    ¬ muligProtest true true true false true ∧
    muligProtest true true true true true := by
  simp [enesteRådsvalg, enesteProtestvalg]

example : (¬ ∃ m k, muligProtest false true true m k) ∧
    (¬ ∃ m k, muligProtest true false true m k) ∧
    (¬ ∃ m k, muligProtest true true false m k) := by
  rw [kanProtestere, kanProtestere, kanProtestere]
  decide

-- Statsministeren var til stede. Hun ba om utsettelse og protesterte.
example (n : Bool) (øvrige : Prop) :
    forenligEtterMistillit true true .bareUtsettelse ∧
    etterProtest n .ingen ∧ ¬gyldig false true .ingen øvrige ∧
    etterProtest n .første ∧ ¬gyldig false true .første øvrige := by
  simp [enesteRådsvalg, etterProtest, enesteProtestvalg, gyldig, kontrasignert, rettSignatur]

example : ¬etterProtest false .statsminister ∧
    gyldig false true .statsminister True ∧
    etterProtest true .statsminister ∧
    ¬gyldig false true .statsminister False := by
  simp [etterProtest, enesteProtestvalg, driftTillatt, måSøke, gyldig, kontrasignert, rettSignatur]

example : etterProtest true .statsminister ∧ gyldig false true .statsminister True :=
  (gyldigEtterProtest ..).mpr ⟨rfl, rfl, trivial⟩

-- Søknaden er levert. Fagstatsråden møter, men saken kan vente.
example : måSøke .egen ∧ måInnvilge .egen true ∧ møtepliktOppfylt 8 8 false ∧
    driftTillatt .egen false false = some false ∧
    (∀ v, muligForedrag false false false false false v ↔ v = .etterfølgerSenere) :=
  ⟨rfl, rfl, rfl, rfl, by simp [egetFagEtterMistillit]⟩

-- Endre ett premiss om gangen.
example : ¬ ∃ v, muligForedrag false false false true false v := by
  exact (utenForedragsvalg ..).mpr (by decide)
example : muligForedrag false false false true true .selvNå := ⟨rfl, rfl⟩
example : muligForedrag false false true true false .konstituertNå := rfl
example (k u : Bool) : muligForedrag k u false true false .ingen ↔ k ∧ u :=
  unntakFraForedrag false true k u false rfl

#guard vedtatt 0 0 (some true) false == none
#guard vedtatt 0 6 (some true) false == none
#guard vedtatt 6 0 none false == none
#guard vedtatt 6 0 (some true) false == some true
#guard vedtatt 3 3 (some false) true == some false
#guard vedtatt 3 3 none true == some true
#guard vedtatt 3 4 (some true) false == some false
#guard vedtatt 4 3 none false == some true

-- Medlem 1 har bare gitt fullmakt til handling 7.
private def oppdrag : Tilknytning Nat Nat := ⟨1, fun h => h = 7⟩

example : innenFullmakt oppdrag 1 7 True ∧
    ¬ innenFullmakt oppdrag 2 7 True ∧
    ¬ innenFullmakt oppdrag 1 7 False ∧
    ¬ innenFullmakt oppdrag 1 8 True := by
  simp [innenFullmakt, oppdrag]

-- § 17. En anordning gitt mellom 12. og 13. sammentreden.
#guard anordning true false false false 12 12
#guard !anordning true false false true 12 12
#guard !anordning true false false false 12 13
#guard !anordning true false false false 12 14
#guard !kanGi false false false
#guard !kanGi true true false
#guard !kanGi true false true
#guard kanOppheve true true
#guard !kanOppheve true false
#guard !kanOppheve false true

-- § 18. Den gamle implikasjonen var sann også uten innkreving.
example : (True → False → False) ∧ (False → True → False) :=
  ⟨fun _ h => h, fun h _ => h⟩

#guard innkrevingsplikt true true true == some true
#guard innkrevingsplikt true true false == some false
example (s : Bool) : innkrevingsplikt true false s = none ∧
    innkrevingsplikt false true s = none ∧ innkrevingsplikt false false s = none :=
  ⟨rfl, rfl, rfl⟩

-- § 19. Det beste alternativet utenfor rammen kan ikke velges.
example : forsvarligForvaltning [1] Int.ofNat 1 ∧
    ¬ forsvarligForvaltning [1] Int.ofNat 2 ∧
    ¬ forsvarligForvaltning [1, 2] Int.ofNat 1 := by
  simp [forsvarligForvaltning]

example : forsvarligForvaltning [1, 2] (fun _ => -3) 1 ∧
    forsvarligForvaltning [1, 2] (fun _ => -3) 2 := by
  simp [forsvarligForvaltning]

-- § 20. Samtykket dekker bare det første forslaget.
private def førsteForslag (n : Nåde) := n = .annen 1

example : benådning .annenStraff true true førsteForslag (.annen 1) ∧
    ¬ benådning .annenStraff true true førsteForslag (.annen 2) ∧
    ¬ mottattNåde .annenStraff true true førsteForslag (.annen 1) false ∧
    mottattNåde .annenStraff true true førsteForslag (.annen 1) true := by
  simp [mottattNåde, benådning, førsteForslag]

example : benådning .annenStraff true false førsteForslag (.annen 2) ∧
    ¬ benådning .ikkeAvsagt true false førsteForslag (.annen 1) ∧
    ¬ benådning .annenStraff false false førsteForslag (.annen 1) := by
  simp [benådning]

-- Ordlyden i § 20 isolert, også ved en hypotetisk dødsdom.
example : benådning .dødsstraff true true (fun _ => False) .bareDødsstraffen ∧
    ¬ benådning .annenStraff true true (fun _ => True) .bareDødsstraffen ∧
    ¬ benådning .dødsstraff true true (fun _ => False) (.annen 1) := by
  simp [benådning]

-- §§ 21–22. Samme nummer i to ulike saker gir ikke samme høring.
private def valg (s : Embetssak) := decide (s = .utnevnelse 1)
private def avgang (s : Embetssak) := decide (s = .avskjed 1)

#guard utnevnelse true valg 1
#guard !utnevnelse false valg 1
#guard !utnevnelse true valg 2
#guard !utnevnelse true avgang 1
#guard forbudMotÅBekle true true
#guard !forbudMotÅBekle false true
#guard !forbudMotÅBekle true false

-- 70 er en tenkt lovgrense.
#guard !avskjedUtenDom true valg 1 69 (some 70)
#guard !avskjedUtenDom true avgang 2 69 (some 70)
#guard avskjedUtenDom true avgang 1 69 (some 70)
#guard !avskjedUtenDom false avgang 1 69 (some 70)
#guard avskjedUtenDom false valg 1 70 (some 70)
#guard avskjedUtenDom true valg 1 71 (some 70)
#guard !avskjedUtenDom false avgang 1 71 none
#guard avskjedUtenDom true avgang 1 71 none

#guard suspensjonFulgtOpp false true true == some true
#guard suspensjonFulgtOpp false true false == some false
#guard suspensjonFulgtOpp false false true == some false
#guard suspensjonFulgtOpp true true true == none
#guard forflytningForbudtEtter22 false true
#guard !forflytningForbudtEtter22 false false
#guard !forflytningForbudtEtter22 true true
#guard åremål false true
#guard !åremål false false
example (h : Bool) : åremål true h = false := by simp [åremål]

-- Spørsmål 124. Ingen gave, bare orden, bare tittel, begge.
private def gaver (f e : Bool) :=
  [belønning false f false e, belønning true f false e,
   belønning false f true e, belønning true f true e]

#guard gaver true false == [true, true, false, false]
#guard gaver true true == [true, true, true, true]
#guard gaver false false == [true, false, false, false]
#guard gaver false true == [true, false, true, false]

-- Spørsmål 125. Først grunnlaget for hver orden, så det som gjenstår.
private def toOrdener (a b : Bool) (m : List (List Nat)) :=
  [orden true a, orden true b, kunngjøringGjenstår 1 (omtalt m),
   kunngjøringGjenstår 2 (omtalt m)]

#guard [false, true].all fun a => [false, true].all fun b =>
  toOrdener a b [] == [a, b, true, true] &&
  toOrdener a b [[1]] == [a, b, false, true] &&
  toOrdener a b [[2]] == [a, b, true, false] &&
  toOrdener a b [[1], [1]] == [a, b, false, true] &&
  toOrdener a b [[1, 2]] == [a, b, false, false] &&
  toOrdener a b [[2], [1]] == [a, b, false, false]

-- Spørsmål 126. Ingen fordel, bare fortrinn, bare fritak, begge.
private def fordeler (h : Embetssak → Bool) :=
  [dekorertUtnevnt h 1 false false, dekorertUtnevnt h 1 true false,
   dekorertUtnevnt h 1 false true, dekorertUtnevnt h 1 true true]

#guard fordeler valg == [true, false, false, false]
#guard fordeler avgang == [false, false, false, false]
#guard !dekorertUtnevnt valg 2 false false
#guard orden true true
#guard !orden false true
#guard !orden true false
#guard kunngjøringGjenstår 2 (· == 1)
#guard !kunngjøringGjenstår 2 (· == 2)
#guard rangEllerTittelForbudt false
#guard !rangEllerTittelForbudt true
#guard ulovligOrdensfordel true false
#guard ulovligOrdensfordel false true
#guard !ulovligOrdensfordel false false
#guard beholderRangOgTittel .annenEmbetsmann true
#guard !beholderRangOgTittel .annenEmbetsmann false
#guard !beholderRangOgTittel .statsrådsmedlem true
#guard !beholderRangOgTittel .statssekretær true
#guard !beholderRangOgTittel .øvrig true
#guard arveprivilegiumForbudt true true
#guard !arveprivilegiumForbudt false true
#guard !arveprivilegiumForbudt true false

#guard hoffmyndighet true .hoffstat .tilsetting
#guard hoffmyndighet true .hoffbetjent .avskjed
#guard !hoffmyndighet false .hoffbetjent .avskjed
#guard !hoffmyndighet true .annen .tilsetting
#guard !hoffmyndighet true .hoffstat .annet

#guard kommandounntak true true true
#guard !kommandounntak false true true
#guard !kommandounntak true false true
#guard !kommandounntak true true false
#guard kreverSamtykke25 true false false false false
#guard kreverSamtykke25 false true true true true
#guard !kreverSamtykke25 false true false false false
#guard !kreverSamtykke25 false false true false false
#guard kreverSamtykke25 false false false true false
#guard !kreverSamtykke25 false false false true true
#guard manglerLovgrunnlag25 true false
#guard !manglerLovgrunnlag25 true true
#guard !manglerLovgrunnlag25 false false

#guard avtalekrav false false false false
#guard !avtalekrav true false false false
#guard !avtalekrav false true false false
#guard !avtalekrav false false true false
#guard avtalekrav true true true true

-- § 27. Begge retninger skiller møteplikten fra beslutningsdyktigheten.
#guard møtepliktOppfylt 10 5 true && !beslutningsdyktig 10 5
#guard !møtepliktOppfylt 10 6 false && beslutningsdyktig 10 6
#guard møtepliktOppfylt 10 10 false
#guard mangler 10 5 == 1
#guard måKonstituere 10 5 true == some 1
#guard måKonstituere 10 5 false == none
#guard måKonstituere 9 5 true == some 0

-- § 29. En av de seks fremmøtte kan måtte foredra for fagstatsråden.
example : måKonstituere 10 6 true = some 0 ∧
    foredrag false true false false true = .konstituert := by decide

example : foredrag true false false true false = .fagstatsråd := rfl
example : foredrag false true true false false = .fagstatsråd := rfl
example : foredrag false true true true true = .ikkePålagt := rfl
example : foredrag false false false false true = .ikkePålagt := rfl

-- § 30. Hemmelighold alene endrer ikke protokollvalget.
example : protokoll false false true = .vanlig := rfl
example : protokoll true false false = .vanlig := rfl
example : protokoll true false true = .egen := rfl
example : protokoll false true true = .egen := rfl
#guard protestpliktOppfylt false false false && !protestert false false
#guard !protestpliktOppfylt true false true
#guard !protestpliktOppfylt true true false
#guard protestpliktOppfylt true true true

-- § 30. Prøv alle tre utfall for medlemmets mening i hver sak.
private def innføringer (d k h : Bool) : List Bool :=
  [none, some .vanlig, some .egen].map (protestISakensProtokoll d k h true)

#guard innføringer true false true = [false, false, true]
#guard innføringer true false false = [false, true, false]
#guard innføringer false true true = [false, false, true]
#guard innføringer false true false = [false, true, false]
#guard innføringer false false true = [false, true, false]
#guard innføringer false false false = [false, true, false]
#guard !protestISakensProtokoll true false true false (some .egen)

-- Samme sak og protest som i første rad. Prøv begge mottakerne uavhengig.
#guard kanKreveProtokoll false .vanlig
#guard !kanKreveProtokoll false (protokoll true false true)
private def svarPåKrav (o k b s : Bool) : List Bool :=
  [(false, false), (true, false), (false, true), (true, true)].map
    fun (f, p) => protokollsvar o k b s f p

#guard svarPåKrav true true true false = [false, true, false, false]
#guard svarPåKrav true true true true = [false, false, false, false]
#guard svarPåKrav false true true true = [true, false, false, false]
#guard svarPåKrav true false true true = [true, false, false, false]
#guard svarPåKrav true true false true = [true, false, false, false]
#guard svarPåKrav true true false false = [true, true, false, false]

-- § 31. Bare i ordinære saker endrer statsministerens fravær rollen.
#guard kontrasignert false false .første
#guard !kontrasignert false false .statsminister
#guard !kontrasignert true false .første
#guard kontrasignert true false .foredragende
#guard kontrasignert true true .foredragende
#guard !kontrasignert false true .foredragende
#guard kontrasignert false true .statsminister
example : ¬ gyldig false false .første False := fun h => h.1

-- § 32. Regjeringen beslutter i Kongens fravær.
#guard Grunnloven.Riket.utferdiget true true
#guard !Grunnloven.Riket.utferdiget true false
#guard !Grunnloven.Riket.utferdiget false true
#guard !Grunnloven.Riket.utferdiget false false

#guard driftTillatt .ingen false false == some true
#guard driftTillatt .egen false false == some false
#guard driftTillatt .samlet true true == none
#guard måInnvilge .annen true == false
#guard måInnvilge .samlet false == false

private def ulikStøtte (a : Bool) : Nat := if a then 2 else 1

example : likeVilkår id (fun a _ => ulikStøtte a) ∧
    ¬ støttePåLikLinje (fun _ => 10) ulikStøtte :=
  ⟨egetGrunnlag _, fun h => by have := h.2 true false rfl; contradiction⟩

example : støttePåLikLinje (fun _ : Bool => 10) (fun _ => 1) :=
  ⟨fun _ => Nat.zero_lt_one, fun _ _ _ => rfl⟩

end

section
open Grunnloven.Riket

-- § 114. Bare opphold kan gi tilknytning etter bokstav a–d.
private def oppholdsprøve (stilling : Stilling) (år : Nat) :=
  [embetskrav stilling false false false false false år,
   embetskrav stilling false true  false false false år,
   embetskrav stilling true  false false false false år,
   embetskrav stilling true  true  false false false år]

#guard oppholdsprøve .ordinærtEmbete 9 == [false, false, false, false]
#guard oppholdsprøve .ordinærtEmbete 10 == [false, false, false, true]
#guard [Stilling.lærerVedUniversitetet, .lærerVedLærdSkole, .lege, .konsulPåFremmedSted].all
  fun stilling => [9, 10].all fun år => oppholdsprøve stilling år == [true, true, true, true]

-- § 116. A (true) eier eiendommen. B (false) er en annen mild stiftelse.
example (bruk gagnA gagnB : Bool) :
    stiftelsesbruk true (bruk = true) (fun s => (if s then gagnA else gagnB) = true) ↔
      bruk = false ∨ gagnA = true := by
  cases bruk <;> cases gagnA <;> cases gagnB <;> simp [stiftelsesbruk]

-- § 117. Først vern av hver rett, så et tenkt felles vern.
private def vernVedOpphevelse (odel åsete : Bool) : Bool × Bool :=
  (vern odel åsete, !(odel && åsete))

#guard vernVedOpphevelse false false == (true, true)
#guard vernVedOpphevelse true  false == (false, true)
#guard vernVedOpphevelse false true  == (false, true)
#guard vernVedOpphevelse true  true  == (false, false)

-- § 118. Kolonnene følger tabellen i spørsmål 70.
private def forbudEtterHandling (form : Eiendomsform) : List Bool :=
  [Handling.opprettelseFørForbudet, .opprettelseEtterForbudet, .videreføring].map
    (forbudtNyopprettelse form)

#guard forbudEtterHandling .grevskap == [false, true, false]
#guard forbudEtterHandling .baroni == [false, true, false]
#guard forbudEtterHandling .stamhus == [false, true, false]
#guard forbudEtterHandling .fideikommiss == [false, true, false]
#guard forbudEtterHandling .annen == [false, false, false]

-- § 119. A og B har ulike øvrige vilkår. Fødsel og formue varierer fritt.
example : likPlikt (fun (_ _ : Bool) (_ : Nat) => False) ∧
    ¬ ∃ (_ _ : Bool) (_ : Nat), False := likhetUtenPlikt

example (plikt : Bool → Bool → Nat → Prop) (lik : likPlikt plikt)
    (én : plikt true false 0) : ∀ b y, plikt true b y :=
  pliktForSammeVilkår lik true ⟨false, 0, én⟩

-- Samme fødsel og formue som hos den pliktige i A gir ingen plikt i B.
example :
    let plikt := fun (gruppe : Bool) (_ : Bool) (_ : Nat) => gruppe = true
    likPlikt plikt ∧ plikt true false 0 ∧ ¬ plikt false false 0 :=
  ⟨fun _ _ _ _ _ => Iff.rfl, rfl, by decide⟩

example : ¬ likPlikt (fun (_ _ : Bool) (formue : Nat) => formue = 0) :=
  fun lik => absurd ((lik true false false 0 1).mp rfl) (by decide)

-- § 120. Først form, så farger.
example : ¬ flaggkrav False False := fun h => h.1
example : ¬ flaggkrav False True := bareFargerIkkeNok
example : ¬ flaggkrav True False := fun h => h.2
example : flaggkrav True True := ⟨trivial, trivial⟩

-- § 120 a. Hvem som utfører én bestemt oppgave, er bare angitt i testen.
private def bareNorgesBank (b : Bank) : Prop := b = .norgesBank
private def beggeBankene (_ : Bank) : Prop := True

example : sentralbank = .norgesBank ∧ bareNorgesBank sentralbank ∧
    ¬ bareNorgesBank .annen := ⟨rfl, rfl, by intro h; cases h⟩

example : sentralbank = .norgesBank ∧ beggeBankene sentralbank ∧
    beggeBankene .annen := ⟨rfl, trivial, trivial⟩

end

def main : IO Unit := do
  let valg := [false, true]
  for n in [1:41] do
    for m in [:n+1] do
      for lovlig in valg do
        let antall := ((måKonstituere n m lovlig).map toString).getD "null"
        IO.println s!"{størrelse n},{møtepliktOppfylt n m lovlig},{beslutningsdyktig n m},{antall}"
  for v in [Mistillit.ingen, .egen, .annen, .samlet] do
    for s in valg do
      for fratrådt in valg do
        for nødvendig in valg do
          let drift := ((driftTillatt v fratrådt nødvendig).map toString).getD "null"
          IO.println s!"{måSøke v},{måInnvilge v s},{drift}"
  for k in valg do
    for p in valg do
      for r in [Signatur.ingen, .statsminister, .første, .foredragende, .annen] do
        let rolle := ((reprStr (rettSignatur k p)).splitOn ".").getLast!
        IO.println s!"{rolle},{kontrasignert k p r}"
