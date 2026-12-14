import Lean
import Grunnloven.Krise
import Grunnloven.Parlamentarisme

/-!
# Lean-orakel og aksiomkontroll for krise, beredskap og parlamentarisme (milepæl 8)

Kjøres uten `--run` for elaborerings-, `#guard`- og aksiomkontroll av
`Grunnloven.Krise` og `Grunnloven.Parlamentarisme`.

Kjøres med `lake env lean --run tester/Krise.lean` og leser linjer fra stdin:
- `B|<krig>,<grl>,<medd>,<opph>,<tids>` → `B|<0|1>` (`prøvBeredskapslov`)
- `K|<nivå>,<tiltak>,<17 bools>` → `K|<utfall>` (`vurderKriseSak`)
- `PC|<16 felt for ParlTilstand>` → `PC|<klasse>` (`klassifiserParl`)
- `PS|<16 felt for ParlTilstand>|<handling>` → `NONE` eller `OK|<16 felt>` (`utførParlSteg`)
-/

open Grunnloven.Krise
open Grunnloven.Parlamentarisme

/-! ## Aksiomkontroll av Krise og Parlamentarisme -/

open Lean in
run_cmd do
  let env ← getEnv
  for modNavn in #[`Grunnloven.Krise, `Grunnloven.Parlamentarisme] do
    let some indeks := env.getModuleIdx? modNavn
      | throwError "{modNavn} er ikke importert"
    let mut antall : Nat := 0
    for (navn, info) in env.constants do
      unless env.getModuleIdxFor? navn == some indeks do continue
      if let .axiomInfo _ := info then
        throwError "Eget aksiom i {modNavn}: {navn}"
      if info.isTheorem || info.isDefinition then
        for a in ← collectAxioms navn do
          unless [`propext, `Classical.choice, `Quot.sound].contains a do
            throwError "{navn} avhenger av {a}"
        if info.isTheorem then
          antall := antall + 1
    unless 10 ≤ antall do
      throwError "For få teoremer i {modNavn}: {antall}"

namespace KriseOrakel

def kodBool (b : Bool) : String := if b then "1" else "0"

def lesBool : String → Except String Bool
  | "0" => .ok false
  | "1" => .ok true
  | t => .error s!"ugyldig bool: «{t}»"

def lesNat (t : String) : Except String Nat :=
  match t.toNat? with
  | some n => .ok n
  | none => .error s!"ugyldig tall: «{t}»"

def kodNivå : KriseNivå → String
  | .normal => "normal"
  | .ekstraordinærFredstid => "ekstraordinærFredstid"
  | .krigEllerKrigsfare => "krigEllerKrigsfare"
  | .stortingAvskåret => "stortingAvskåret"

def lesNivå : String → Except String KriseNivå
  | "normal" => .ok .normal
  | "ekstraordinærFredstid" => .ok .ekstraordinærFredstid
  | "krigEllerKrigsfare" => .ok .krigEllerKrigsfare
  | "stortingAvskåret" => .ok .stortingAvskåret
  | t => .error s!"ugyldig kriseNivå: «{t}»"

def lesTiltak : String → Except String Tiltakstype
  | "provisoriskAnordning" => .ok .provisoriskAnordning
  | "beredskapsforskrift" => .ok .beredskapsforskrift
  | "forsvarskommando" => .ok .forsvarskommando
  | "traktat" => .ok .traktat
  | "konstitusjonellNødrett" => .ok .konstitusjonellNødrett
  | t => .error s!"ugyldig tiltakstype: «{t}»"

def kodUtfall : KriseUtfall → String
  | .gyldig => "gyldig"
  | .gyldigKunSomNødrett => "gyldigKunSomNødrett"
  | .ugyldigForm => "ugyldigForm"
  | .ugyldigKompetanse => "ugyldigKompetanse"
  | .ugyldigGrunnlov => "ugyldigGrunnlov"
  | .opphevetEllerUtløpt => "opphevetEllerUtløpt"

def kodBudsjett : BudsjettStatus → String
  | .ikkeFremmet => "ikkeFremmet"
  | .fremlagt b => s!"fremlagt:{kodBool b}"
  | .forkastet => "forkastet"
  | .midlertidigFullmakt => "midlertidigFullmakt"
  | .vedtatt => "vedtatt"

def lesBudsjett (t : String) : Except String BudsjettStatus :=
  match t.splitOn ":" with
  | ["ikkeFremmet"] => .ok .ikkeFremmet
  | ["fremlagt", b] => .fremlagt <$> lesBool b
  | ["forkastet"] => .ok .forkastet
  | ["midlertidigFullmakt"] => .ok .midlertidigFullmakt
  | ["vedtatt"] => .ok .vedtatt
  | _ => .error s!"ugyldig budsjettstatus: «{t}»"

def kodKriseTiltak : KriseTiltakStatus → String
  | .ingen => "ingen"
  | .provisorisk17Aktiv => "provisorisk17Aktiv"
  | .beredskap3Aktiv => "beredskap3Aktiv"
  | .opphevetAvStortinget => "opphevetAvStortinget"

def lesKriseTiltak : String → Except String KriseTiltakStatus
  | "ingen" => .ok .ingen
  | "provisorisk17Aktiv" => .ok .provisorisk17Aktiv
  | "beredskap3Aktiv" => .ok .beredskap3Aktiv
  | "opphevetAvStortinget" => .ok .opphevetAvStortinget
  | t => .error s!"ugyldig krisetiltak: «{t}»"

def kodParlKlasse : ParlKlasse → String
  | .livlig => "livlig"
  | .mindretallsstyre => "mindretallsstyre"
  | .budsjettlås => "budsjettlås"
  | .regjeringskrise => "regjeringskrise"
  | .opplysningsbrudd82 => "opplysningsbrudd82"
  | .kriseBeredskap => "kriseBeredskap"

def kodParlTilstand (s : ParlTilstand) : String :=
  String.intercalate "," [
    toString s.år, toString s.skattevedtakÅr,
    toString s.regjeringsMandater, toString s.opposisjonAMandater, toString s.opposisjonBMandater,
    kodBool s.stortingSamlet, kodBool s.mistillit,
    kodBool s.kabinettspørsmålStilt, kodBool s.kabinettspørsmålTapt,
    kodBool s.avskjedSøkt, kodBool s.fratrådt,
    kodBudsjett s.budsjett, kodBool s.utbetaltIÅr, kodBool s.opplysningsbrudd82,
    kodNivå s.kriseNivå, kodKriseTiltak s.kriseTiltak]

def lesParlTilstand (t : String) : Except String ParlTilstand := do
  let a := (t.splitOn ",").toArray
  unless a.size == 16 do
    throw s!"ParlTilstand må ha 16 felt, fikk {a.size}"
  let n (i : Nat) := lesNat a[i]!
  let b (i : Nat) := lesBool a[i]!
  pure {
    år := ← n 0
    skattevedtakÅr := ← n 1
    regjeringsMandater := ← n 2
    opposisjonAMandater := ← n 3
    opposisjonBMandater := ← n 4
    stortingSamlet := ← b 5
    mistillit := ← b 6
    kabinettspørsmålStilt := ← b 7
    kabinettspørsmålTapt := ← b 8
    avskjedSøkt := ← b 9
    fratrådt := ← b 10
    budsjett := ← lesBudsjett a[11]!
    utbetaltIÅr := ← b 12
    opplysningsbrudd82 := ← b 13
    kriseNivå := ← lesNivå a[14]!
    kriseTiltak := ← lesKriseTiltak a[15]! }

def lesParlHandling (t : String) : Except String ParlHandling :=
  match t.splitOn ":" with
  | ["fremBudsjett", b] => .fremBudsjett <$> lesBool b
  | ["rettOpplysninger82"] => .ok .rettOpplysninger82
  | ["vedtaBudsjett", m] => .vedtaBudsjett <$> lesNat m
  | ["forkastBudsjett"] => .ok .forkastBudsjett
  | ["vedtaMidlertidigBevilgning", m] => .vedtaMidlertidigBevilgning <$> lesNat m
  | ["vedtaSkatter", m] => .vedtaSkatter <$> lesNat m
  | ["stillKabinettspørsmål"] => .ok .stillKabinettspørsmål
  | ["vedtaMistillit", m] => .vedtaMistillit <$> lesNat m
  | ["søkAvskjed"] => .ok .søkAvskjed
  | ["innvilgAvskjed"] => .ok .innvilgAvskjed
  | ["utnevnNyRegjering", m] => .utnevnNyRegjering <$> lesNat m
  | ["utbetalOrdinæreUtgifter"] => .ok .utbetalOrdinæreUtgifter
  | ["innkrevSkatter"] => .ok .innkrevSkatter
  | ["utstedProvisorisk17", b] => .utstedProvisorisk17 <$> lesBool b
  | ["utstedBeredskapsforskrift", b] => .utstedBeredskapsforskrift <$> lesBool b
  | ["opphevKriseTiltak"] => .ok .opphevKriseTiltak
  | ["samleStortinget"] => .ok .samleStortinget
  | ["gåTilNesteÅr"] => .ok .gåTilNesteÅr
  | _ => .error s!"ukjent ParlHandling: «{t}»"

def lesKriseSak (t : String) : Except String KriseSak := do
  let a := (t.splitOn ",").toArray
  unless a.size == 19 do
    throw s!"KriseSak må ha 19 felt, fikk {a.size}"
  let b (i : Nat) := lesBool a[i]!
  pure {
    nivå := ← lesNivå a[0]!
    tiltak := ← lesTiltak a[1]!
    stortingSamlet := ← b 2
    statsrådBeslutningsdyktig := ← b 3
    foredrattIStatsråd := ← b 4
    protokollOgProtestOk := ← b 5
    opplystStortinget82 := ← b 6
    innenfor17Område := ← b 7
    striderMotLov := ← b 8
    striderMotGrunnlov := ← b 9
    berørerUfravikelig93 := ← b 10
    harLovhjemmel113 := ← b 11
    stortingSamtykke := ← b 12
    meddeltStortinget := ← b 13
    opphevetEllerUtløpt := ← b 14
    militærMotInnbyggere := ← b 15
    ulovligKommandooverføring := ← b 16
    kreverStortingssamtykke := ← b 17
    nødrettVilkårOppfylt := ← b 18 }

def kjørLinje (linje : String) : Except String String := do
  match linje.splitOn "|" with
  | ["B", felt] =>
    let a := (felt.splitOn ",").toArray
    unless a.size == 5 do throw s!"B krever 5 felt, fikk {a.size}"
    let lov : Beredskapslov := {
      navn := "test"
      kravOmKrigEllerFare := ← lesBool a[0]!
      kanFravikeVanligLov := true
      kanFravikeGrunnlov := ← lesBool a[1]!
      straksMeddelelseTilStortinget := ← lesBool a[2]!
      stortingetsOpphevelsesrett := ← lesBool a[3]!
      tidsbegrenset := ← lesBool a[4]! }
    pure s!"B|{kodBool (prøvBeredskapslov lov)}"
  | ["K", felt] =>
    let s ← lesKriseSak felt
    pure s!"K|{kodUtfall (vurderKriseSak s)}"
  | ["PC", felt] =>
    let s ← lesParlTilstand felt
    pure s!"PC|{kodParlKlasse (klassifiserParl s)}"
  | ["PS", felt, hTekst] =>
    let s ← lesParlTilstand felt
    let h ← lesParlHandling hTekst
    match utførParlSteg s h with
    | none => pure "NONE"
    | some s' => pure s!"OK|{kodParlTilstand s'}"
  | _ => throw s!"ugyldig linje: «{linje}»"

def rens (s : String) : String :=
  String.ofList (s.toList.filter fun c => c != '\r' && c != ' ' && c != '\t' && c != '﻿')

-- Elaboreringskontroller
#guard (lesParlTilstand (kodParlTilstand tilstandBudsjettlås)).toOption == some tilstandBudsjettlås
#guard (lesParlTilstand (kodParlTilstand tilstandKriseBeredskap)).toOption == some tilstandKriseBeredskap
#guard klassifiserParl tilstandBudsjettlås == .budsjettlås
#guard klassifiserParl tilstandKabinettspørsmål == .mindretallsstyre
#guard klassifiserParl tilstandOpplysningsbrudd82 == .opplysningsbrudd82
#guard klassifiserParl tilstandSkatteutløp == .budsjettlås
#guard klassifiserParl tilstandKriseBeredskap == .kriseBeredskap
#guard prøvBeredskapslov beredskapsloven1950 == true
#guard prøvBeredskapslov beredskapslovMedGrunnlovsfravik == false
#guard prøvBeredskapslov beredskapslovUtenKontroll == false
#guard vurderKriseSak sakProvisoriskGyldig == .gyldig
#guard vurderKriseSak sakBeredskapLovfravik == .gyldig
#guard vurderKriseSak sakMilitærUtenLov == .ugyldigKompetanse
#guard vurderKriseSak sakTraktatUtenSamtykke == .ugyldigKompetanse
#guard vurderKriseSak sakNødrettAvskåret == .gyldigKunSomNødrett
#guard vurderKriseSak { sakNødrettAvskåret with berørerUfravikelig93 := true } == .ugyldigGrunnlov

-- Krisefullmaktene i den globale kjernen (§ 17 og beredskapsloven § 3).
#guard Grunnloven.Kjerne.kanUtføre krigsVranglås145
  (.utstedProvisorisk17 true false false)
#guard Grunnloven.Kjerne.kanUtføre krigsVranglås145 (.utstedBeredskapsforskrift3 false)
#guard Grunnloven.Kjerne.kanUtføre krigsVranglås137 (.utstedProvisorisk17 true false false)
#guard Grunnloven.Kjerne.kanUtføre krigsVranglås137 (.utstedBeredskapsforskrift3 false)
#guard !Grunnloven.Kjerne.kanUtføre krigsVranglås145 .opphevKrisetiltak

example : Grunnloven.Kjerne.VranglåsFor (fun s' => s'.storting.erKonstituert = true)
    krigsVranglås145 :=
  (krisefullmakter_løser_ikke_kjerneVranglås145 krigsVranglås145 rfl).1

example : Grunnloven.Kjerne.VranglåsFor (fun s' => s'.domstol.aktivSak = .avgjortITide)
    krigsVranglås137 :=
  (krisefullmakter_løser_ikke_kjerneVranglås137 krigsVranglås137 rfl rfl (Nat.le_refl 30)
    (fun _ h => by cases h)).1

-- Broen: en gyldig § 17-sak og en gyldig § 3-forskrift kan utføres i kjernen.
example : Grunnloven.Kjerne.lovligSteg krigsVranglås145
    (.utstedProvisorisk17 sakProvisoriskGyldig.innenfor17Område
      sakProvisoriskGyldig.striderMotLov sakProvisoriskGyldig.striderMotGrunnlov)
    { krigsVranglås145 with krise := { krigsVranglås145.krise with provisorisk17Aktiv := true } } :=
  kriseProvisorisk17_bro_kjerne _ _ rfl (by decide) rfl (by decide) rfl

example : Grunnloven.Kjerne.lovligSteg krigsVranglås145
    (.utstedBeredskapsforskrift3 sakBeredskapLovfravik.striderMotGrunnlov)
    { krigsVranglås145 with krise := { krigsVranglås145.krise with beredskap3Aktiv := true } } :=
  kriseBeredskap3_bro_kjerne _ _ rfl (by decide) rfl (by decide) rfl

end KriseOrakel

def main : IO Unit := do
  let innhold ← (← IO.getStdin).readToEnd
  for linje in innhold.splitOn "\n" do
    let l := KriseOrakel.rens linje
    if !l.isEmpty then
      match KriseOrakel.kjørLinje l with
      | .ok svar => IO.println svar
      | .error feil => throw (IO.userError s!"Ugyldig testlinje: {feil}")
