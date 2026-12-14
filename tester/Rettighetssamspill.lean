import Lean
import Grunnloven.Rettighetssamspill

/-!
# Lean-orakel og aksiomkontroll for samspill mellom menneskerettigheter (milepæl 8)

Kjøres uten `--run` for elaborerings-, `#guard`- og aksiomkontroll av
`Grunnloven.Rettighetssamspill`.

Kjøres med `lake env lean --run tester/Rettighetssamspill.lean` og leser linjer fra stdin:
- `Y|<tiltak>,<barnevern>,<8 Svar>` → `Y|<status100>,<status95>,<statusEMK>,<samlet>`
- `M|<sakReist>,<stortingsbeh>,<standard>,<7 Svar>` → `M|<plikt89>,<disp>,<kunnskap>,<tiltak>,<emk8>,<samlet>`
- `T|<berørerBarn>,<10 Svar>` → `T|<s93>,<s94>,<s104>,<s102>,<emk>,<samlet>`
- `R|<sakReist>,<avståelse>,<forskjellsbeh>,<5 Svar>` → `R|<plikt89>,<s113>,<s97>,<s105>,<s98>,<emk>,<samlet>`
-/

open Grunnloven.Rettigheter
open Grunnloven.Rettighetssamspill

/-! ## Aksiomkontroll -/

open Lean in
run_cmd do
  let env ← getEnv
  let some indeks := env.getModuleIdx? `Grunnloven.Rettighetssamspill
    | throwError "Grunnloven.Rettighetssamspill er ikke importert"
  let mut antall : Nat := 0
  for (navn, info) in env.constants do
    unless env.getModuleIdxFor? navn == some indeks do continue
    if let .axiomInfo _ := info then
      throwError "Eget aksiom i Rettighetssamspill: {navn}"
    if info.isTheorem || info.isDefinition then
      for a in ← collectAxioms navn do
        unless [`propext, `Classical.choice, `Quot.sound].contains a do
          throwError "{navn} avhenger av {a}"
      if info.isTheorem then
        antall := antall + 1
  unless 15 ≤ antall do
    throwError "For få teoremer i Rettighetssamspill: {antall}"

namespace SamspillOrakel

def kodBool (b : Bool) : String := if b then "1" else "0"

def lesBool : String → Except String Bool
  | "0" => .ok false
  | "1" => .ok true
  | t => .error s!"ugyldig bool: «{t}»"

def kodSvar : Svar → String
  | .ja => "ja"
  | .nei => "nei"
  | .ukjent => "ukjent"

def lesSvar : String → Except String Svar
  | "ja" => .ok .ja
  | "nei" => .ok .nei
  | "ukjent" => .ok .ukjent
  | t => .error s!"ugyldig svar: «{t}»"

def lesMedieTiltak : String → Except String MedieTiltak
  | "lukkingRettsmøte" => .ok .lukkingRettsmøte
  | "referatforbud" => .ok .referatforbud
  | "forhåndssensur" => .ok .forhåndssensur
  | t => .error s!"ugyldig MedieTiltak: «{t}»"

def lesStandard : String → Except String Prøvingsstandard
  | "grovTilsidesettelse" => .ok .grovTilsidesettelse
  | "vanligForholdsmessighet" => .ok .vanligForholdsmessighet
  | t => .error s!"ugyldig Prøvingsstandard: «{t}»"

def kodUtfall : KonfliktUtfall → String
  | .tillattInnenVilkår => "tillattInnenVilkår"
  | .avveiningÅpen => "avveiningÅpen"
  | .sperretGrunnlov => "sperretGrunnlov"
  | .sperretEMK => "sperretEMK"
  | .sperretBegge => "sperretBegge"

def kjørLinje (linje : String) : Except String String := do
  match linje.splitOn "|" with
  | ["Y", felt] =>
    let a := (felt.splitOn ",").toArray
    unless a.size == 10 do throw s!"Y krever 10 felt, fikk {a.size}"
    let s : YtringPrivatlivSak := {
      tiltak := ← lesMedieTiltak a[0]!
      barnevernUnntak100 := ← lesBool a[1]!
      hjemmel113 := ← lesSvar a[2]!
      klar100 := ← lesSvar a[3]!
      tungtveiende100 := ← lesSvar a[4]!
      forsvarlig100 := ← lesSvar a[5]!
      domstolKrav95 := ← lesSvar a[6]!
      privatlivNødvendig := ← lesSvar a[7]!
      allmentNødvendig := ← lesSvar a[8]!
      emkForholdsmessig := ← lesSvar a[9]! }
    let r := vurderYtringPrivatliv s
    pure s!"Y|{kodSvar r.status100},{kodSvar r.status95},{kodSvar r.statusEMK},{kodUtfall r.samlet}"
  | ["M", felt] =>
    let a := (felt.splitOn ",").toArray
    unless a.size == 10 do throw s!"M krever 10 felt, fikk {a.size}"
    let s : MiljøPrøvingSak := {
      sakReist89 := ← lesBool a[0]!
      stortingsbehandlet := ← lesBool a[1]!
      standard := ← lesStandard a[2]!
      langsiktig112 := ← lesSvar a[3]!
      allsidig112 := ← lesSvar a[4]!
      etterslekt112 := ← lesSvar a[5]!
      kunnskapUtredet112 := ← lesSvar a[6]!
      ikkeGrovtTilsidesatt112 := ← lesSvar a[7]!
      tiltakTilstrekkelig112 := ← lesSvar a[8]!
      emkArt8Sikret := ← lesSvar a[9]! }
    let r := vurderMiljøPrøving s
    pure s!"M|{kodBool r.prøvingsplikt89},{kodSvar r.statusDisponering112},{kodSvar r.statusKunnskap112},{kodSvar r.statusTiltak112},{kodSvar r.statusEMK8},{kodUtfall r.samlet}"
  | ["T", felt] =>
    let a := (felt.splitOn ",").toArray
    unless a.size == 11 do throw s!"T krever 11 felt, fikk {a.size}"
    let s : TvangBarnFamilieSak := {
      berørerBarn := ← lesBool a[0]!
      brudd93Absolutt := ← lesSvar a[1]!
      hjemmel113 := ← lesSvar a[2]!
      fremgang94 := ← lesSvar a[3]!
      nødvendig94 := ← lesSvar a[4]!
      forholdsmessig94 := ← lesSvar a[5]!
      prøving94 := ← lesSvar a[6]!
      barnHørt104 := ← lesSvar a[7]!
      barnetsBeste104 := ← lesSvar a[8]!
      familieliv102 := ← lesSvar a[9]!
      emkSikret := ← lesSvar a[10]! }
    let r := vurderTvangBarnFamilie s
    pure s!"T|{kodSvar r.status93},{kodSvar r.status94},{kodSvar r.status104},{kodSvar r.status102},{kodSvar r.statusEMK},{kodUtfall r.samlet}"
  | ["R", felt] =>
    let a := (felt.splitOn ",").toArray
    unless a.size == 8 do throw s!"R krever 8 felt, fikk {a.size}"
    let s : ReguleringEiendomSak := {
      sakReist89 := ← lesBool a[0]!
      avståelse105 := ← lesBool a[1]!
      forskjellsbehandling98 := ← lesBool a[2]!
      hjemmel113 := ← lesSvar a[3]!
      forbudtTilbakevirkning97 := ← lesSvar a[4]!
      fullErstatning105 := ← lesSvar a[5]!
      sakligForholdsmessig98 := ← lesSvar a[6]!
      emkP1_1Forholdsmessig := ← lesSvar a[7]! }
    let r := vurderReguleringEiendom s
    pure s!"R|{kodBool r.prøvingsplikt89},{kodSvar r.status113},{kodSvar r.status97},{kodSvar r.status105},{kodSvar r.status98},{kodSvar r.statusEMK},{kodUtfall r.samlet}"
  | _ => throw s!"ugyldig linje: «{linje}»"

def rens (s : String) : String :=
  String.ofList (s.toList.filter fun c => c != '\r' && c != ' ' && c != '\t' && c != '﻿')

-- Elaboreringskontroller
#guard (kjørLinje "Y|forhåndssensur,0,ja,ja,ja,ja,ja,ja,ja,ja").toOption ==
  some "Y|nei,ja,ja,sperretGrunnlov"
#guard (kjørLinje "M|1,1,grovTilsidesettelse,ja,ja,ja,ja,ja,nei,ja").toOption ==
  some "M|1,ja,ja,ja,ja,tillattInnenVilkår"
#guard (kjørLinje "M|1,1,vanligForholdsmessighet,ja,ja,ja,ja,ja,nei,ja").toOption ==
  some "M|1,ja,ja,nei,ja,sperretGrunnlov"
#guard (kjørLinje "M|1,1,grovTilsidesettelse,ja,ja,ja,ja,ja,ja,nei").toOption ==
  some "M|1,ja,ja,ja,nei,sperretEMK"
#guard (kjørLinje "T|1,ja,ja,ja,ja,ja,ja,ja,ja,ja,ja").toOption ==
  some "T|nei,ja,ja,ja,nei,sperretBegge"
#guard (kjørLinje "R|1,1,0,ja,nei,nei,ja,ja").toOption ==
  some "R|1,ja,ja,nei,ja,ja,sperretGrunnlov"

end SamspillOrakel

def main : IO Unit := do
  let innhold ← (← IO.getStdin).readToEnd
  for linje in innhold.splitOn "\n" do
    let l := SamspillOrakel.rens linje
    if !l.isEmpty then
      match SamspillOrakel.kjørLinje l with
      | .ok svar => IO.println svar
      | .error feil => throw (IO.userError s!"Ugyldig testlinje: {feil}")
