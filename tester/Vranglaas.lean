import Grunnloven.Vranglaas

open Grunnloven.Kjerne
open Grunnloven.Vranglås

/-! # Tester for systematisk vranglåssøk (milepæl 2, del 2) -/

-- Funn 145: intet parti kvalifiserer til utjevning (§§ 57, 59).
private def valg145Tilstand : Tilstand :=
  { standardTilstand with
    storting := { standardTilstand.storting with valg := .stemmerAvgitt 0, samlet := false } }

-- Samme valg, men to partier kvalifiserer.
private def valgToPartier : Tilstand :=
  { standardTilstand with
    storting := { standardTilstand.storting with valg := .stemmerAvgitt 2, samlet := false } }

-- Funn 137: ingen ledig dommer, innstilling først dag 15, frist dag 10 (§§ 90, 95).
private def dommer137Tilstand : Tilstand :=
  { standardTilstand with
    domstol := { standardTilstand.domstol with
      ledigeDommere := 0, innstillingKlar := some 15, aktivSak := .pågående 10 } }

-- Fristen (dag 5) er allerede passert på dag 7 (§ 95).
private def fristBruttTilstand : Tilstand :=
  { standardTilstand with
    tid := { standardTilstand.tid with dag := 7 }
    domstol := { standardTilstand.domstol with aktivSak := .pågående 5 } }

-- Mistillit mot statsrådet og en forelagt lov (§§ 15, 31, 78).
private def mistillitTilstand : Tilstand :=
  { standardTilstand with
    regjering := { standardTilstand.regjering with mistillit := .egen }
    lov := .forelagt false }

-- Underbemannet, men gyldig statsråd med lovlig forfall (§§ 27, 29, 78).
private def underbemannetTilstand : Tilstand :=
  { standardTilstand with
    regjering := { standardTilstand.regjering with møtt := 4 }
    lov := .forelagt false }

-- Innstilling dag 5 og frist dag 10 uten ledig dommer: løses ved å vente og utnevne.
private def ventOgUtnevnTilstand : Tilstand :=
  { standardTilstand with
    domstol := { standardTilstand.domstol with
      ledigeDommere := 0, innstillingKlar := some 5, aktivSak := .pågående 10 } }

-- Streng riksrett der tiltalte sitter blant de fem (§§ 86, 95).
private def riksrettStrengTilstand : Tilstand :=
  { standardTilstand with
    domstol := { standardTilstand.domstol with riksrettTiltaltBlantFem := true } }

/-! ## Klassifisering -/

#guard klassifiserTilstand valg145Tilstand == .vranglåsValg145
#guard klassifiserTilstand dommer137Tilstand == .vranglåsDommer137
#guard klassifiserTilstand fristBruttTilstand == .vranglåsFristBrutt
#guard klassifiserTilstand mistillitTilstand == .løsbarSperre
#guard klassifiserTilstand underbemannetTilstand == .løsbarSperre
#guard klassifiserTilstand valgToPartier == .løsbarSperre
#guard klassifiserTilstand standardTilstand == .livlig
#guard klassifiserTilstand ventOgUtnevnTilstand == .livlig
#guard klassifiserTilstand riksrettStrengTilstand == .livlig
#guard klassifiserTilstand totalVranglåsTilstand == .vranglåsValg145

/-! ## Sunnhet på konkrete tilstander -/

example : VranglåsFor (fun s' => s'.storting.erKonstituert = true) valg145Tilstand :=
  klassifiser_valg145_gir_vranglås (by decide)

example : VranglåsFor (fun s' => s'.storting.valg = .oppgjort 169) valg145Tilstand :=
  (vranglåsValg145 rfl).2

example : KanNå valgToPartier (fun s' => s'.storting.erKonstituert = true) :=
  (valgKanFullføres_iff (k := 2) rfl).mpr (by decide)

example : VranglåsFor (fun s' => s'.domstol.aktivSak = .avgjortITide) dommer137Tilstand :=
  klassifiser_dommer137_gir_vranglås (by decide)

example : VranglåsFor (fun s' => s'.domstol.aktivSak = .avgjortITide) fristBruttTilstand :=
  klassifiser_fristBrutt_gir_vranglås (by decide)

example : KanNå ventOgUtnevnTilstand (fun s' => s'.domstol.aktivSak = .avgjortITide) :=
  (klassifiser_livlig_har_handling (by decide)).2.2 10 rfl

example : KanNå ventOgUtnevnTilstand (fun s' => s'.domstol.aktivSak = .avgjortITide) :=
  (sakKanAvgjøresITide_iff (frist := 10) rfl (by decide)).mpr (Or.inr ⟨5, rfl, by decide⟩)

-- Dag 5 til 10 med innstilling dag 5: vent, utnevn og avgjør i tide.
#guard (utførSti ventOgUtnevnTilstand
  ([.gåTilNesteDag, .gåTilNesteDag, .gåTilNesteDag, .gåTilNesteDag, .gåTilNesteDag,
    .utnevnDommer, .avgjørSak])).map (·.domstol.aktivSak) == some .avgjortITide
-- Fristdagen for funn 137: klokke, utnevnelse og avgjørelse er alle sperret.
#guard !kanUtføre { dommer137Tilstand with tid := { dommer137Tilstand.tid with dag := 10 } } .gåTilNesteDag
#guard !kanUtføre { dommer137Tilstand with tid := { dommer137Tilstand.tid with dag := 10 } } .utnevnDommer
#guard !kanUtføre { dommer137Tilstand with tid := { dommer137Tilstand.tid with dag := 10 } } .avgjørSak

example : ErSperret { dommer137Tilstand with tid := { dommer137Tilstand.tid with dag := 10 } }
      .gåTilNesteDag ∧
    ErSperret { dommer137Tilstand with tid := { dommer137Tilstand.tid with dag := 10 } }
      .utnevnDommer ∧
    ErSperret { dommer137Tilstand with tid := { dommer137Tilstand.tid with dag := 10 } }
      .avgjørSak :=
  (domstolHeltSperret_iff (frist := 10) rfl rfl).mpr ⟨rfl, by decide⟩

/-! ## Løsbare sperrer -/

example : LøsbarSperre mistillitTilstand (.sanksjonerLov true false)
    (fun s' => s'.lov = .lovMedSanksjon) :=
  løsbarSperreMistillitSanksjon (u := false) rfl rfl rfl rfl

#guard !kanUtføre mistillitTilstand (.sanksjonerLov true false)
#guard (utførSti mistillitTilstand
  [.søkAvskjed, .innvilgAvskjed, .utnevnNyttStatsråd 8, .sanksjonerLov true false]).map (·.lov)
    == some .lovMedSanksjon

example : LøsbarSperre underbemannetTilstand (.sanksjonerLov true false)
    (fun s' => s'.lov = .lovMedSanksjon) :=
  løsbarSperreUnderbemanningSanksjon (u := false) rfl rfl rfl rfl (by decide) rfl rfl rfl

#guard !kanUtføre underbemannetTilstand (.sanksjonerLov true false)
#guard (utførSti underbemannetTilstand [.konstituerStatsråder 6, .sanksjonerLov true false]).map
    (·.lov) == some .lovMedSanksjon

example : ErSperret riksrettStrengTilstand (.anleggRiksrett true true) ∧
    HarLovligHandling riksrettStrengTilstand :=
  riksrettStrengSperreIkkeVranglås rfl rfl (fun _ h => by cases h)

#guard !kanUtføre riksrettStrengTilstand (.anleggRiksrett true true)
#guard kanUtføre riksrettStrengTilstand .gåTilNesteDag

/-! ## Total vranglås -/

example : TotalVranglås totalVranglåsTilstand := totalVranglås_eksempel

-- Ett eksempel per konstruktør av `Handling` (25 stykker): ingen er lovlige.
private def alleHandlinger : List Handling :=
  [.avholdValg 3, .gjennomførValgoppgjør, .konstituerStortinget, .konstituerStatsråder 1,
   .vedtaMistillit true, .søkAvskjed, .innvilgAvskjed, .utnevnNyttStatsråd 8,
   .fremLovforslag true, .vedtaLovFørsteGang 3, .foreleggLov true, .sanksjonerLov true true,
   .returnerLov, .avsluttSesjon, .reisRettssak 40, .utnevnDommer, .avgjørSak,
   .anleggRiksrett true true, .avsluttRiksrett, .avleggEd, .innkallStortingetVedDød false,
   .fremGrunnlovsforslag, .vedtaGrunnlovsendring 169 169 true, .gåTilNesteDag,
   .gåTilNesteStorting]

#guard alleHandlinger.length == 25
#guard alleHandlinger.all fun h => !kanUtføre totalVranglåsTilstand h
-- Til sammenligning er standardtilstanden livlig.
#guard alleHandlinger.any fun h => kanUtføre standardTilstand h

/-! ## Systematisk søk over et rutenett av tilstander -/

-- 3 valgstatuser × 2 saker × 3 dager × 2 dommertall × 3 innstillinger = 108 tilstander.
private def rutenett : List Tilstand := Id.run do
  let mut ut : List Tilstand := []
  for valg in [ValgStatus.stemmerAvgitt 0, .stemmerAvgitt 2, .konstituert] do
    for sak in [SakStatus.ingenSak, .pågående 5] do
      for dag in [3, 5, 7] do
        for ledige in [0, 1] do
          for innstilling in [none, some 4, some 9] do
            ut := ut ++ [{ standardTilstand with
              tid := { standardTilstand.tid with dag := dag }
              storting := { standardTilstand.storting with valg := valg }
              domstol := { standardTilstand.domstol with
                ledigeDommere := ledige, innstillingKlar := innstilling, aktivSak := sak } }]
  return ut

#guard rutenett.length == 108
-- 36 med funn 145, 12 med brutt frist og 8 med funn 137.
#guard (finnVranglåsTilstander rutenett).length == 56
#guard ((finnVranglåsTilstander rutenett).filter (·.2 == .vranglåsValg145)).length == 36
#guard ((finnVranglåsTilstander rutenett).filter (·.2 == .vranglåsFristBrutt)).length == 12
#guard ((finnVranglåsTilstander rutenett).filter (·.2 == .vranglåsDommer137)).length == 8
#guard (finnVranglåsTilstander rutenett).all fun p =>
  erVranglåsKlasse p.2 && klassifiserTilstand p.1 == p.2
-- De øvrige 52 er livlige (konstituert) eller løsbart sperret (stemmer avgitt, to partier).
#guard (rutenett.filter fun s => klassifiserTilstand s == .livlig).length == 26
#guard (rutenett.filter fun s => klassifiserTilstand s == .løsbarSperre).length == 26

-- Sunnhet og fullstendighet brukt på søket.
example : ∀ p ∈ finnVranglåsTilstander rutenett, VranglåsFor (vranglåsMål p.2) p.1 :=
  fun _ hp => (finnVranglåsTilstander_sunn hp).2.2.2

example : (totalVranglåsTilstand, TilstandsKlasse.vranglåsValg145) ∈
    finnVranglåsTilstander [standardTilstand, totalVranglåsTilstand] := by
  rw [← totalVranglås_klasse]
  exact finnVranglåsTilstander_fullstendig (by simp) (by decide)
