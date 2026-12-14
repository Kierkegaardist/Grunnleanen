import Lean
import Grunnloven.Kjerne
import Grunnloven.KjerneBro

/-!
# Lean-orakel for kjernen

Kjøres med `lake env lean --run tester/Kjerne.lean` og leser linjer fra stdin:

- `TILSTAND|CLASSIFY` skriver `C|<klasse>`.
- `TILSTAND|<handling>` skriver `NONE` når `utførSteg` gir `none`, ellers
  `OK|<ny TILSTAND>`.

`TILSTAND` er 42 kommaseparerte felt i denne rekkefølgen:
`dag,periode,stortingNr,år,mnd,datoDag,myndig,utenlands,iFelt,syk,nærmesteKan,
nærmesteMyndig,barnErNeste,barnKan,barnMyndig,edAvlagt,innkaltStorting,dagerSidenDød,
ordinære,statsministre,møtt,lovligForfall,statsministerTilStede,mistillit,avskjedSøkt,
fratrådt,valg,samlet,sesjonAvsluttet,tilStede,grunnlovPeriode,lov,hrAntall,ledigeDommere,
innstillingKlar,aktivSak,riksrettAnlagt,riksrettBlantFem,riksrettStreng,
krigEllerKrigsfare,provisorisk17Aktiv,beredskap3Aktiv`.

Under elaboreringen prøves også broteoremene i `Grunnloven.KjerneBro`: de skal være
fri for `sorry` og egne aksiomer, og klassifiseringen skal samsvare med dem.
-/

open Grunnloven.Kjerne

/-! ## Aksiomkontroll av broteoremene -/

open Lean in
run_cmd do
  let env ← getEnv
  let some indeks := env.getModuleIdx? `Grunnloven.KjerneBro
    | throwError "Grunnloven.KjerneBro er ikke importert"
  let mut antall : Nat := 0
  for (navn, info) in env.constants do
    unless env.getModuleIdxFor? navn == some indeks do continue
    if let .axiomInfo _ := info then
      throwError "Eget aksiom i KjerneBro: {navn}"
    if info.isTheorem || info.isDefinition then
      for a in ← collectAxioms navn do
        unless [`propext, `Classical.choice, `Quot.sound].contains a do
          throwError "{navn} avhenger av {a}"
      if info.isTheorem then
        antall := antall + 1
  unless 30 ≤ antall do
    throwError "For få broteoremer i KjerneBro: {antall}"

namespace KjerneOrakel

/-! ## Koding -/

def kodBool (b : Bool) : String := if b then "1" else "0"

def kodValgfri : Option Nat → String
  | none => "-"
  | some n => toString n

def kodMistillit : MistillitStatus → String
  | .ingen => "ingen"
  | .egen => "egen"
  | .samlet => "samlet"

def kodValg : ValgStatus → String
  | .førValg => "førValg"
  | .stemmerAvgitt k => s!"stemmerAvgitt:{k}"
  | .oppgjort m => s!"oppgjort:{m}"
  | .konstituert => "konstituert"

def kodLov : LovStatus → String
  | .ingenSak => "ingenSak"
  | .foreslått b => s!"foreslått:{kodBool b}"
  | .førsteVedtak d => s!"førsteVedtak:{d}"
  | .forelagt b => s!"forelagt:{kodBool b}"
  | .returnert b => s!"returnert:{kodBool b}"
  | .lovMedSanksjon => "lovMedSanksjon"
  | .lovUtenSanksjon79 => "lovUtenSanksjon79"
  | .forkastet => "forkastet"

def kodSak : SakStatus → String
  | .ingenSak => "ingenSak"
  | .pågående f => s!"pågående:{f}"
  | .avgjortITide => "avgjortITide"

/-- Alle 42 felt i fast rekkefølge. -/
def kodTilstand (s : Tilstand) : String :=
  let k := s.konge
  let r := s.regjering
  let st := s.storting
  let d := s.domstol
  let kr := s.krise
  String.intercalate "," [
    toString s.tid.dag, toString s.tid.valgperiode.periode,
    toString s.tid.valgperiode.storting, toString s.tid.dato.år,
    toString s.tid.dato.måned, toString s.tid.dato.dag,
    kodBool k.myndig, kodBool k.utenlands, kodBool k.iFelt, kodBool k.syk,
    kodBool k.nærmesteKan, kodBool k.nærmesteMyndig, kodBool k.barnErNeste,
    kodBool k.barnKan, kodBool k.barnMyndig, kodBool k.edAvlagt,
    kodBool k.innkaltStorting, toString k.dagerSidenDød,
    toString r.ordinære, toString r.statsministre, toString r.møtt,
    kodBool r.lovligForfall, kodBool r.statsministerTilStede, kodMistillit r.mistillit,
    kodBool r.avskjedSøkt, kodBool r.fratrådt,
    kodValg st.valg, kodBool st.samlet, kodBool st.sesjonAvsluttet, toString st.tilStede,
    kodValgfri st.grunnlovsforslagPeriode,
    kodLov s.lov,
    toString d.høyesterettAntall, toString d.ledigeDommere, kodValgfri d.innstillingKlar,
    kodSak d.aktivSak, kodBool d.riksrettAnlagt, kodBool d.riksrettTiltaltBlantFem,
    kodBool d.riksrettStreng,
    kodBool kr.krigEllerKrigsfare, kodBool kr.provisorisk17Aktiv, kodBool kr.beredskap3Aktiv]

def kodHandling : Handling → String
  | .avholdValg k => s!"avholdValg:{k}"
  | .gjennomførValgoppgjør => "gjennomførValgoppgjør"
  | .konstituerStortinget => "konstituerStortinget"
  | .konstituerStatsråder t => s!"konstituerStatsråder:{t}"
  | .vedtaMistillit b => s!"vedtaMistillit:{kodBool b}"
  | .søkAvskjed => "søkAvskjed"
  | .innvilgAvskjed => "innvilgAvskjed"
  | .utnevnNyttStatsråd n => s!"utnevnNyttStatsråd:{n}"
  | .fremLovforslag b => s!"fremLovforslag:{kodBool b}"
  | .vedtaLovFørsteGang d => s!"vedtaLovFørsteGang:{d}"
  | .foreleggLov b => s!"foreleggLov:{kodBool b}"
  | .sanksjonerLov a b => s!"sanksjonerLov:{kodBool a}:{kodBool b}"
  | .returnerLov => "returnerLov"
  | .avsluttSesjon => "avsluttSesjon"
  | .reisRettssak f => s!"reisRettssak:{f}"
  | .utnevnDommer => "utnevnDommer"
  | .avgjørSak => "avgjørSak"
  | .anleggRiksrett a b => s!"anleggRiksrett:{kodBool a}:{kodBool b}"
  | .avsluttRiksrett => "avsluttRiksrett"
  | .avleggEd => "avleggEd"
  | .innkallStortingetVedDød b => s!"innkallStortingetVedDød:{kodBool b}"
  | .fremGrunnlovsforslag => "fremGrunnlovsforslag"
  | .vedtaGrunnlovsendring t j e => s!"vedtaGrunnlovsendring:{t}:{j}:{kodBool e}"
  | .utstedProvisorisk17 i l g => s!"utstedProvisorisk17:{kodBool i}:{kodBool l}:{kodBool g}"
  | .utstedBeredskapsforskrift3 g => s!"utstedBeredskapsforskrift3:{kodBool g}"
  | .opphevKrisetiltak => "opphevKrisetiltak"
  | .gåTilNesteDag => "gåTilNesteDag"
  | .gåTilNesteStorting => "gåTilNesteStorting"

/-! ## Lesing -/

def lesNat (t : String) : Except String Nat :=
  match t.toNat? with
  | some n => .ok n
  | none => .error s!"ugyldig tall: «{t}»"

def lesBool : String → Except String Bool
  | "0" => .ok false
  | "1" => .ok true
  | t => .error s!"ugyldig sannhetsverdi: «{t}»"

def lesValgfri (t : String) : Except String (Option Nat) :=
  if t == "-" then .ok none else some <$> lesNat t

def lesMistillit : String → Except String MistillitStatus
  | "ingen" => .ok .ingen
  | "egen" => .ok .egen
  | "samlet" => .ok .samlet
  | t => .error s!"ugyldig mistillit: «{t}»"

def lesValg (t : String) : Except String ValgStatus :=
  match t.splitOn ":" with
  | ["førValg"] => .ok .førValg
  | ["stemmerAvgitt", k] => .stemmerAvgitt <$> lesNat k
  | ["oppgjort", m] => .oppgjort <$> lesNat m
  | ["konstituert"] => .ok .konstituert
  | _ => .error s!"ugyldig valgstatus: «{t}»"

def lesLov (t : String) : Except String LovStatus :=
  match t.splitOn ":" with
  | ["ingenSak"] => .ok .ingenSak
  | ["foreslått", b] => .foreslått <$> lesBool b
  | ["førsteVedtak", d] => .førsteVedtak <$> lesNat d
  | ["forelagt", b] => .forelagt <$> lesBool b
  | ["returnert", b] => .returnert <$> lesBool b
  | ["lovMedSanksjon"] => .ok .lovMedSanksjon
  | ["lovUtenSanksjon79"] => .ok .lovUtenSanksjon79
  | ["forkastet"] => .ok .forkastet
  | _ => .error s!"ugyldig lovstatus: «{t}»"

def lesSak (t : String) : Except String SakStatus :=
  match t.splitOn ":" with
  | ["ingenSak"] => .ok .ingenSak
  | ["pågående", f] => .pågående <$> lesNat f
  | ["avgjortITide"] => .ok .avgjortITide
  | _ => .error s!"ugyldig saksstatus: «{t}»"

def lesTilstand (t : String) : Except String Tilstand := do
  let a := (t.splitOn ",").toArray
  unless a.size == 42 do
    throw s!"tilstanden må ha 42 felt, fikk {a.size}"
  let n (i : Nat) := lesNat a[i]!
  let b (i : Nat) := lesBool a[i]!
  pure {
    tid := {
      dag := ← n 0
      valgperiode := { periode := ← n 1, storting := ← n 2 }
      dato := { år := ← n 3, måned := ← n 4, dag := ← n 5 } }
    konge := {
      myndig := ← b 6
      utenlands := ← b 7
      iFelt := ← b 8
      syk := ← b 9
      nærmesteKan := ← b 10
      nærmesteMyndig := ← b 11
      barnErNeste := ← b 12
      barnKan := ← b 13
      barnMyndig := ← b 14
      edAvlagt := ← b 15
      innkaltStorting := ← b 16
      dagerSidenDød := ← n 17 }
    regjering := {
      ordinære := ← n 18
      statsministre := ← n 19
      møtt := ← n 20
      lovligForfall := ← b 21
      statsministerTilStede := ← b 22
      mistillit := ← lesMistillit a[23]!
      avskjedSøkt := ← b 24
      fratrådt := ← b 25 }
    storting := {
      valg := ← lesValg a[26]!
      samlet := ← b 27
      sesjonAvsluttet := ← b 28
      tilStede := ← n 29
      grunnlovsforslagPeriode := ← lesValgfri a[30]! }
    lov := ← lesLov a[31]!
    domstol := {
      høyesterettAntall := ← n 32
      ledigeDommere := ← n 33
      innstillingKlar := ← lesValgfri a[34]!
      aktivSak := ← lesSak a[35]!
      riksrettAnlagt := ← b 36
      riksrettTiltaltBlantFem := ← b 37
      riksrettStreng := ← b 38 }
    krise := {
      krigEllerKrigsfare := ← b 39
      provisorisk17Aktiv := ← b 40
      beredskap3Aktiv := ← b 41 } }

def lesHandling (t : String) : Except String Handling :=
  match t.splitOn ":" with
  | ["avholdValg", k] => .avholdValg <$> lesNat k
  | ["gjennomførValgoppgjør"] => .ok .gjennomførValgoppgjør
  | ["konstituerStortinget"] => .ok .konstituerStortinget
  | ["konstituerStatsråder", k] => .konstituerStatsråder <$> lesNat k
  | ["vedtaMistillit", b] => .vedtaMistillit <$> lesBool b
  | ["søkAvskjed"] => .ok .søkAvskjed
  | ["innvilgAvskjed"] => .ok .innvilgAvskjed
  | ["utnevnNyttStatsråd", k] => .utnevnNyttStatsråd <$> lesNat k
  | ["fremLovforslag", b] => .fremLovforslag <$> lesBool b
  | ["vedtaLovFørsteGang", d] => .vedtaLovFørsteGang <$> lesNat d
  | ["foreleggLov", b] => .foreleggLov <$> lesBool b
  | ["sanksjonerLov", a, b] => do pure (.sanksjonerLov (← lesBool a) (← lesBool b))
  | ["returnerLov"] => .ok .returnerLov
  | ["avsluttSesjon"] => .ok .avsluttSesjon
  | ["reisRettssak", f] => .reisRettssak <$> lesNat f
  | ["utnevnDommer"] => .ok .utnevnDommer
  | ["avgjørSak"] => .ok .avgjørSak
  | ["anleggRiksrett", a, b] => do pure (.anleggRiksrett (← lesBool a) (← lesBool b))
  | ["avsluttRiksrett"] => .ok .avsluttRiksrett
  | ["avleggEd"] => .ok .avleggEd
  | ["innkallStortingetVedDød", b] => .innkallStortingetVedDød <$> lesBool b
  | ["fremGrunnlovsforslag"] => .ok .fremGrunnlovsforslag
  | ["vedtaGrunnlovsendring", t, j, e] => do
    pure (.vedtaGrunnlovsendring (← lesNat t) (← lesNat j) (← lesBool e))
  | ["utstedProvisorisk17", i, l, g] => do
    pure (.utstedProvisorisk17 (← lesBool i) (← lesBool l) (← lesBool g))
  | ["utstedBeredskapsforskrift3", g] => .utstedBeredskapsforskrift3 <$> lesBool g
  | ["opphevKrisetiltak"] => .ok .opphevKrisetiltak
  | ["gåTilNesteDag"] => .ok .gåTilNesteDag
  | ["gåTilNesteStorting"] => .ok .gåTilNesteStorting
  | _ => .error s!"ukjent handling: «{t}»"

/-! ## Klassifisering (samme fem-delte prioritet som milepæl 2) -/

/-- Steg 4 og 5: løsbar sperre eller livlig tilstand. -/
def sperreEllerLivlig (s : Tilstand) : String :=
  if !s.regjering.fungerende || s.konge.kreverEd ||
      (!s.konge.myndig && !s.konge.innkaltStorting) || !s.storting.erKonstituert then
    "løsbarSperre"
  else "livlig"

/-- Mangler innstillingen, eller kommer den først etter fristen? -/
def innstillingForSen (s : Tilstand) (f : Nat) : Bool :=
  match s.domstol.innstillingKlar with
  | none => true
  | some r => decide (f < r)

def klassifiser (s : Tilstand) : String :=
  if s.storting.valg == .stemmerAvgitt 0 then "vranglåsValg145"
  else
    match s.domstol.aktivSak with
    | .pågående f =>
      if f < s.tid.dag then "vranglåsFristBrutt"
      else if s.domstol.ledigeDommere == 0 && innstillingForSen s f then "vranglåsDommer137"
      else sperreEllerLivlig s
    | _ => sperreEllerLivlig s

/-! ## Kontroller under elaboreringen -/

def alleHandlinger : List Handling := [
  .avholdValg 3, .gjennomførValgoppgjør, .konstituerStortinget, .konstituerStatsråder 2,
  .vedtaMistillit true, .vedtaMistillit false, .søkAvskjed, .innvilgAvskjed,
  .utnevnNyttStatsråd 9, .fremLovforslag true, .vedtaLovFørsteGang 3, .foreleggLov true,
  .sanksjonerLov true false, .returnerLov, .avsluttSesjon, .reisRettssak 10, .utnevnDommer,
  .avgjørSak, .anleggRiksrett true true, .avsluttRiksrett, .avleggEd,
  .innkallStortingetVedDød true, .fremGrunnlovsforslag, .vedtaGrunnlovsendring 169 113 true,
  .utstedProvisorisk17 true false false, .utstedBeredskapsforskrift3 false, .opphevKrisetiltak,
  .gåTilNesteDag, .gåTilNesteStorting]

-- Alle 28 konstruktører, med `vedtaMistillit` i begge varianter.
#guard alleHandlinger.length == 29

-- Koding og lesing er inverse.
#guard (lesTilstand (kodTilstand standardTilstand)).toOption == some standardTilstand
#guard (lesTilstand (kodTilstand { standardTilstand with
  krise := { krigEllerKrigsfare := true, provisorisk17Aktiv := false, beredskap3Aktiv := true } })).toOption
  == some { standardTilstand with
    krise := { krigEllerKrigsfare := true, provisorisk17Aktiv := false, beredskap3Aktiv := true } }
#guard alleHandlinger.all fun h => (lesHandling (kodHandling h)).toOption == some h

/-- Pågående sak med frist dag 10, ingen ledig dommer, innstilling klar dag 12. -/
def sak137 : Tilstand :=
  { standardTilstand with
    domstol := { standardTilstand.domstol with
      ledigeDommere := 0, innstillingKlar := some 12, aktivSak := .pågående 10 } }

/-- Samme sak, men innstillingen er klar dag 3. -/
def sakLøsbar : Tilstand :=
  { sak137 with domstol := { sak137.domstol with innstillingKlar := some 3 } }

#guard klassifiser standardTilstand == "livlig"
#guard klassifiser sak137 == "vranglåsDommer137"
#guard klassifiser sakLøsbar == "livlig"
#guard klassifiser { sak137 with tid := { sak137.tid with dag := 11 } } == "vranglåsFristBrutt"
#guard klassifiser { standardTilstand with
  storting := { standardTilstand.storting with valg := .stemmerAvgitt 0 } } == "vranglåsValg145"
#guard klassifiser { standardTilstand with
  konge := { standardTilstand.konge with edAvlagt := false } } == "løsbarSperre"

-- Klassen vranglåsDommer137 er underbygget av broteoremet.
example : VranglåsFor (fun s' => s'.domstol.aktivSak = .avgjortITide) sak137 :=
  Grunnloven.KjerneBro.dommer137_vranglås sak137 rfl (by decide) rfl
    (.inr ⟨12, rfl, by decide⟩)

-- Løsbar sak: stien fra beviset for dommer137_sti kjøres konkret.
#guard (utførSti sakLøsbar [.gåTilNesteDag, .gåTilNesteDag, .gåTilNesteDag, .utnevnDommer,
  .avgjørSak]).map (·.domstol.aktivSak) == some .avgjortITide
example : KanNå sakLøsbar (fun s' => s'.domstol.aktivSak = .avgjortITide) :=
  (Grunnloven.KjerneBro.dommer137_sti sakLøsbar rfl (by decide)).mpr
    ((Grunnloven.KjerneBro.dommer137_samsvar _ _).mpr (.inr ⟨3, rfl, by decide⟩))

-- Funn 145: ingen kvalifiserte partier sperrer valgoppgjøret.
#guard !kanUtføre { standardTilstand with
  storting := { standardTilstand.storting with valg := .stemmerAvgitt 0 } } .gjennomførValgoppgjør

-- § 17: provisorisk anordning når Stortinget ikke er samlet; faller bort ved neste storting.
#guard (utførSti { standardTilstand with storting := { standardTilstand.storting with samlet := false } }
  [.utstedProvisorisk17 true false false]).map (·.krise.provisorisk17Aktiv) == some true
#guard (utførSti { standardTilstand with
    krise := { krigEllerKrigsfare := true, provisorisk17Aktiv := true, beredskap3Aktiv := true } }
  [.avsluttSesjon, .gåTilNesteStorting]).map (fun s => (s.krise.provisorisk17Aktiv, s.krise.beredskap3Aktiv))
  == some (false, true)

-- §§ 73 og 121: 76 ja-stemmer er nedre grense i den globale maskinen.
example : grunnlovsTallkrav 113 76 = true := Grunnloven.KjerneBro.korollar_minsteAntallJa.2.1
#guard !grunnlovsTallkrav 113 75

-- § 79: sesjonsslutt gjør en forelagt sak med unntak til lov uten sanksjon.
#guard (utførSteg { standardTilstand with lov := .forelagt true } .avsluttSesjon).map (·.lov) ==
  some .lovUtenSanksjon79
#guard Grunnloven.KjerneBro.tilLovTilstand .lovUtenSanksjon79 == .lov79

-- § 41: kjernen og Arv velger samme regent for kongen på reise utenfor felt.
#guard Grunnloven.KjerneBro.tilArvUtøver
    ({ standardTilstand.konge with utenlands := true }).aktivUtøver ==
  Grunnloven.Arv.regent (Grunnloven.KjerneBro.tilSituasjon
    { standardTilstand.konge with utenlands := true })

/-! ## Kjøring -/

def rens (s : String) : String :=
  String.ofList (s.toList.filter fun c => c != '\r' && c != ' ' && c != '\t' && c != '﻿')

def kjørLinje (linje : String) : Except String String := do
  match linje.splitOn "|" with
  | [tilstand, handling] =>
    let s ← lesTilstand tilstand
    if handling == "CLASSIFY" then
      pure s!"C|{klassifiser s}"
    else
      let h ← lesHandling handling
      match utførSteg s h with
      | none => pure "NONE"
      | some s' => pure s!"OK|{kodTilstand s'}"
  | _ => throw s!"linjen må ha formen TILSTAND|HANDLING: «{linje}»"

#guard (kjørLinje s!"{kodTilstand sak137}|CLASSIFY").toOption == some "C|vranglåsDommer137"
#guard (kjørLinje s!"{kodTilstand standardTilstand}|avgjørSak").toOption == some "NONE"

end KjerneOrakel

def main : IO Unit := do
  let innhold ← (← IO.getStdin).readToEnd
  for linje in innhold.splitOn "\n" do
    let l := KjerneOrakel.rens linje
    if !l.isEmpty then
      match KjerneOrakel.kjørLinje l with
      | .ok svar => IO.println svar
      | .error feil => throw (IO.userError s!"Ugyldig testlinje: {feil}")
