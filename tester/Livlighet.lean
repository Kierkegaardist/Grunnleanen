import Grunnloven.Livlighet

/-!
# Tester for livlighet på tvers av paragrafer

Konkrete `utførSti`-spor og eksempler som bruker teoremene i `Grunnloven.Livlighet`
på bestemte tilstander, pluss sperrene som viser at stiene ikke er trivielle.
-/

open Grunnloven.Kjerne
open Grunnloven.Livlighet

/-- Den vanlige lovgangen fra ingen sak til sanksjon. -/
private def helLovgang : List Handling :=
  [.fremLovforslag true, .vedtaLovFørsteGang 3, .foreleggLov false, .sanksjonerLov true false]

/-! ## 1. Valg til konstituert Storting (§§ 54, 57, 59, 67, 68) -/

private def førValgTilstand : Tilstand :=
  { standardTilstand with
    storting := { standardTilstand.storting with valg := .førValg, samlet := false } }

#guard (utførSti førValgTilstand
    [.avholdValg 3, .gjennomførValgoppgjør, .konstituerStortinget]).map
      (·.storting.erKonstituert) == some true

#guard utførSti førValgTilstand (stortingsSti førValgTilstand) ==
  some (konstituertStorting førValgTilstand)

-- Funn 145: uten ett parti som kvalifiserer til utjevning stopper oppgjøret.
#guard utførSti førValgTilstand [.avholdValg 0, .gjennomførValgoppgjør] == none

example : Sti førValgTilstand [.avholdValg 3, .gjennomførValgoppgjør, .konstituerStortinget]
    (konstituertStorting førValgTilstand) :=
  sti_fraFørValg 3 (by decide) rfl

example : KanNå førValgTilstand (fun s => s.storting.erKonstituert = true) :=
  livlighetValgTilStorting _ (Or.inl rfl)

-- Etter avsluttet sesjon samles Stortinget igjen ved neste storting.
private def avsluttetTilstand : Tilstand :=
  { standardTilstand with
    storting := { standardTilstand.storting with samlet := false, sesjonAvsluttet := true } }

#guard (utførSti avsluttetTilstand (stortingsSti avsluttetTilstand)).map
  (·.storting.erKonstituert) == some true

-- Kanttilfelle: konstituert, ikke samlet, åpen sesjon og myndig konge. Ingen handling
-- samler Stortinget igjen, så `StortingGjenopprettbar` utelukker denne tilstanden.
private def spredtTilstand : Tilstand :=
  { standardTilstand with storting := { standardTilstand.storting with samlet := false } }

#guard utførSti spredtTilstand [.gåTilNesteStorting] == none
#guard utførSti spredtTilstand [.avsluttSesjon] == none
#guard utførSti spredtTilstand [.innkallStortingetVedDød false] == none

/-! ## 2. Mistillit → avskjed → ny regjering → sanksjon (§§ 15, 12, 76–78, 31) -/

private def mistillitTilstand : Tilstand :=
  { standardTilstand with
    regjering := { standardTilstand.regjering with mistillit := .samlet } }

#guard (utførSti standardTilstand
    ([.vedtaMistillit true, .søkAvskjed, .innvilgAvskjed, .utnevnNyttStatsråd 8] ++
      helLovgang)).map (·.lov) == some LovStatus.lovMedSanksjon

-- Direkte sanksjon under mistillit er sperret når den ikke er nødvendig forretning.
#guard utførSti standardTilstand (.vedtaMistillit true :: helLovgang) == none

-- Som nødvendig forretning (§ 15 og § 31) går den likevel gjennom.
#guard (utførSti mistillitTilstand
    [.fremLovforslag true, .vedtaLovFørsteGang 3, .foreleggLov false,
      .sanksjonerLov true true]).map (·.lov) == some LovStatus.lovMedSanksjon

#guard regjeringsSti mistillitTilstand.regjering ==
  [.søkAvskjed, .innvilgAvskjed, .utnevnNyttStatsråd 8]

#guard utførSti mistillitTilstand
    (regjeringsSti mistillitTilstand.regjering ++ lovsti mistillitTilstand.lov) ==
  some { mistillitTilstand with regjering := nyttStatsråd 8, lov := .lovMedSanksjon }

example : KanNå mistillitTilstand
    (fun s => s.lov = .lovMedSanksjon ∧ s.regjering.fungerende = true) :=
  livlighetLovTilSanksjon _ rfl rfl (Or.inl rfl) (Or.inr (Or.inr (Or.inl rfl)))

example : KanNå mistillitTilstand (fun s => s.regjering.fungerende = true) :=
  livlighetRegjeringEtterMistillit _ (Or.inl rfl)

/-! ## 3. Underbemannet statsråd → konstituering → sanksjon (§§ 12, 27, 29, 76–78) -/

private def underbemannet : Tilstand :=
  { standardTilstand with regjering := { standardTilstand.regjering with møtt := 3 } }

#guard underbemannet.regjering.manglerTilBeslutning == 3
#guard regjeringsSti underbemannet.regjering == [.konstituerStatsråder 3]

-- Uten konstituering er statsrådet ikke beslutningsdyktig, og sanksjonen stopper.
#guard utførSti underbemannet helLovgang == none

-- To er for lite (5 av 10 er ikke over halvparten); tre er nok.
#guard utførSti underbemannet (.konstituerStatsråder 2 :: helLovgang) == none
#guard (utførSti underbemannet (.konstituerStatsråder 3 :: helLovgang)).map (·.lov) ==
  some LovStatus.lovMedSanksjon

example : KanNå underbemannet (fun s => s.regjering.fungerende = true ∧
    s.regjering = { underbemannet.regjering with møtt := s.regjering.møtt }) :=
  livlighetKonstituering _ rfl rfl (by decide) rfl rfl

example : KanNå underbemannet
    (fun s => s.lov = .lovMedSanksjon ∧ s.regjering.fungerende = true) :=
  livlighetLovTilSanksjon _ rfl rfl (Or.inl rfl) (Or.inr (Or.inr (Or.inr ⟨rfl, rfl, by decide⟩)))

-- §§ 79–80: en forelagt sak avsluttes ved sesjonsslutt uansett regjering.
private def forelagtUnntak : Tilstand :=
  { underbemannet with lov := .forelagt true }

#guard (utførSti forelagtUnntak [.avsluttSesjon]).map (·.lov) ==
  some LovStatus.lovUtenSanksjon79

example : KanNå forelagtUnntak (fun s => s.lov.erAvsluttet = true ∧
    (true = true → s.lov = .lovUtenSanksjon79) ∧ s.regjering = forelagtUnntak.regjering) :=
  livlighetLovTilAvslutning _ rfl rfl (Or.inl rfl)

/-! ## 4. Vent på innstilling → utnevn dommer → dom innen fristen (§§ 90, 95) -/

private def dommerTilstand : Tilstand :=
  { standardTilstand with
    domstol := { standardTilstand.domstol with
      ledigeDommere := 0, innstillingKlar := some 5, aktivSak := .pågående 10 } }

#guard nesteDager 3 == [.gåTilNesteDag, .gåTilNesteDag, .gåTilNesteDag]
#guard (utførSti dommerTilstand (nesteDager 4)).map (·.tid.dag) == some 4

-- Ingen dommer, og innstillingen er ikke klar ennå.
#guard utførSti dommerTilstand [.avgjørSak] == none
#guard utførSti dommerTilstand [.utnevnDommer] == none

-- Klokken kan ikke passere fristen (§ 95).
#guard utførSti dommerTilstand (nesteDager 11) == none

#guard domstolsSti dommerTilstand.domstol dommerTilstand.tid.dag ==
  nesteDager 5 ++ [.utnevnDommer, .avgjørSak]

#guard (utførSti dommerTilstand (nesteDager 5 ++ [.utnevnDommer, .avgjørSak])).map
  (fun s => (s.domstol.aktivSak, s.tid.dag)) == some (SakStatus.avgjortITide, 5)

example : Sti dommerTilstand (nesteDager 5) (etterDager dommerTilstand 5) ∧
    (etterDager dommerTilstand 5).tid.dag = dommerTilstand.tid.dag + 5 ∧
    (etterDager dommerTilstand 5).domstol = dommerTilstand.domstol :=
  sti_nesteDager rfl (by decide)

example : KanNå dommerTilstand (fun s => s.domstol.aktivSak = .avgjortITide) :=
  livlighetDomstol _ rfl (by decide) (Or.inr ⟨5, rfl, by decide⟩)

-- Funn 137: innstillingen kommer etter fristen, og saken kan ikke avgjøres i tide.
private def funn137 : Tilstand :=
  { dommerTilstand with
    domstol := { dommerTilstand.domstol with innstillingKlar := some 12 } }

#guard utførSti funn137 (nesteDager 12 ++ [.utnevnDommer, .avgjørSak]) == none
#guard utførSti funn137 (nesteDager 10 ++ [.utnevnDommer]) == none

/-! ## 5. Ed og innkalling ved tronledighet (§§ 9, 39, 41, 44, 46) -/

private def tronledig : Tilstand :=
  { standardTilstand with
    konge := { standardTilstand.konge with
      myndig := false, innkaltStorting := false, dagerSidenDød := 0 }
    storting := { standardTilstand.storting with samlet := false } }

#guard tronledig.konge.aktivUtøver == .statsrådet

#guard (utførSti tronledig [.innkallStortingetVedDød false]).map
  (fun s => (s.konge.innkaltStorting, s.storting.samlet)) == some (true, true)

-- Høyesterett kan først innkalle etter fire uker.
#guard utførSti tronledig [.innkallStortingetVedDød true] == none
#guard utførSti tronledig (nesteDager 27 ++ [.innkallStortingetVedDød true]) == none
#guard (utførSti tronledig (nesteDager 28 ++ [.innkallStortingetVedDød true])).map
  (fun s => (s.konge.innkaltStorting, s.storting.samlet, s.konge.dagerSidenDød)) ==
    some (true, true, 28)

example : Sti tronledig (nesteDager 28 ++ [.innkallStortingetVedDød true])
    (innkaltTilstand (etterDager tronledig 28)) :=
  innkallingAvHøyesterett tronledig rfl rfl (fun f hf => by cases hf)

-- Kryssparagraf-kanttilfelle: en § 95-frist på dag 5 sperrer klokken og dermed
-- Høyesteretts § 46-innkalling, helt til saken er avgjort.
private def tronledigMedSak : Tilstand :=
  { tronledig with
    domstol := { tronledig.domstol with ledigeDommere := 1, aktivSak := .pågående 5 } }

#guard utførSti tronledigMedSak (nesteDager 28 ++ [.innkallStortingetVedDød true]) == none
#guard (utførSti tronledigMedSak
    (.avgjørSak :: nesteDager 28 ++ [.innkallStortingetVedDød true])).map
      (·.konge.innkaltStorting) == some true

-- § 9 og § 44: en regent som ikke har avlagt ed, gjør det med ett steg.
private def utenEd : Tilstand :=
  { standardTilstand with konge := { standardTilstand.konge with edAvlagt := false } }

#guard utenEd.konge.kreverEd == true
#guard (utførSti utenEd [.avleggEd]).map (·.konge.kreverEd) == some false

example : utenEd.konge.aktivUtøver = .kongen ∨ utenEd.konge.aktivUtøver = .nærmesteArving ∨
    utenEd.konge.aktivUtøver = .arvingensBarn ∨ utenEd.konge.aktivUtøver = .statsrådet :=
  (alltidAktivUtøver utenEd).1

/-! ## 6. Grunnlovsendring over valgperioder (§§ 73, 121) -/

#guard grunnlovsSti 3 ==
  [.fremGrunnlovsforslag, .avsluttSesjon, .gåTilNesteStorting, .avsluttSesjon,
    .gåTilNesteStorting, .vedtaGrunnlovsendring 113 76 true]

#guard (utførSti standardTilstand (grunnlovsSti 1)).map
  (fun s => (s.storting.grunnlovsforslagPeriode, s.tid.valgperiode)) ==
    some (none, ({ periode := 2, storting := 1 } : Valgperiode))

-- Vedtak i samme periode er sperret.
#guard utførSti standardTilstand
  [.fremGrunnlovsforslag, .vedtaGrunnlovsendring 113 76 true] == none

-- 75 ja av 113 er under to tredjedeler.
#guard utførSti standardTilstand
  (.fremGrunnlovsforslag :: sesjonsskifter 4 ++ [.vedtaGrunnlovsendring 113 75 true]) == none

-- Forslag på 4. storting er for sent (§ 121 første ledd).
#guard utførSti standardTilstand
  (sesjonsskifter 3 ++ [.fremGrunnlovsforslag]) == none

example : ∃ s₁ s', Sti standardTilstand (.fremGrunnlovsforslag :: sesjonsskifter 4) s₁ ∧
    s₁.storting.grunnlovsforslagPeriode = some 1 ∧
    s₁.tid.valgperiode = ⟨1 + 1, 1⟩ ∧
    lovligSteg s₁ (.vedtaGrunnlovsendring 113 76 true) s' ∧
    Sti standardTilstand (grunnlovsSti 1) s' ∧
    s'.storting.grunnlovsforslagPeriode = none ∧ s'.storting.erKonstituert = true ∧
    s'.tid.valgperiode = ⟨1 + 1, 1⟩ :=
  livlighetGrunnlovsendring standardTilstand rfl rfl rfl (by decide) rfl

/-! ## 7. Samlet livlighet -/

private def rotete : Tilstand :=
  { standardTilstand with
    storting := { standardTilstand.storting with valg := .førValg, samlet := false }
    regjering := { standardTilstand.regjering with mistillit := .egen }
    domstol := { standardTilstand.domstol with
      ledigeDommere := 0, innstillingKlar := some 3, aktivSak := .pågående 7 } }

#guard (utførSti rotete (samletSti rotete)).map
  (fun s => (s.storting.erKonstituert, s.regjering.fungerende, s.domstol.aktivSak)) ==
    some (true, true, SakStatus.avgjortITide)

example : KanNå rotete SamletMål :=
  samletLivlighet rotete
    ⟨Or.inl rfl, Or.inr (Or.inr (Or.inl rfl)),
      fun f hf => by
        cases hf
        exact ⟨by decide, Or.inr ⟨3, rfl, by decide⟩⟩⟩

/-! ## Aksiomer -/

#print axioms livlighetValgTilStorting
#print axioms livlighetKonstituering
#print axioms livlighetRegjeringEtterMistillit
#print axioms livlighetFungerendeRegjering
#print axioms livlighetLovTilSanksjon
#print axioms livlighetLovTilAvslutning
#print axioms sti_nesteDager
#print axioms livlighetDomstol
#print axioms alltidAktivUtøver
#print axioms livlighetInnkallingVedDød
#print axioms livlighetGrunnlovsendring
#print axioms samletLivlighet
