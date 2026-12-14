import Lean
import Grunnloven

/-!
# Dekningstest

Første del skriver én linje per deklarasjon i `Grunnloven.*` til standard ut
(`modul⇥navn⇥bevis|def⇥brukte navn`), som `tester/kontroller.cjs` leser, og
avviser egne aksiomer og aksiomer utover `propext`, `Classical.choice` og
`Quot.sound`.

Andre del er porten for milepæl 3. Den leser `kilder/grunnloven_inventar.json`
(eller filen i miljøvariabelen `GRUNNLEANEN_INVENTAR`) og krever at hvert
punktum i hver gjeldende paragraf har en gyldig dekningsstatus:

* `modellert`: definisjonen og teoremet finnes i en `Grunnloven.*`-modul, og
  teoremets utsagn viser til definisjonen, direkte eller gjennom definisjoner
  i `Grunnloven.*`.
* `lov`: lovgrunnlag og henvisning er oppgitt. Eventuelle Lean-navn må finnes.
* `standard`: den typede premissen finnes i en `Grunnloven.*`-modul.

Til slutt skrives linjen `punktumdekning⇥totalt⇥modellert⇥lov⇥standard`.
-/

open Lean in
run_cmd do
  let env ← getEnv
  for (navn, info) in env.constants do
    let some indeks := env.getModuleIdxFor? navn | continue
    let modul := env.header.moduleNames[indeks.toNat]!
    unless (`Grunnloven).isPrefixOf modul do continue
    if let .axiomInfo _ := info then
      throwError "Eget aksiom: {navn}"
    if info.isTheorem || info.isDefinition then
      let aksiomer ← collectAxioms navn
      for a in aksiomer do
        unless [`propext, `Classical.choice, `Quot.sound].contains a do
          throwError "{navn} avhenger av {a}"
      if (`Grunnloven).isPrefixOf navn then
        let uttrykk := if info.isTheorem then info.type else info.value?.getD info.type
        let brukt := uttrykk.getUsedConstants.filter fun n => env.getModuleIdxFor? n == some indeks
        let navnListe := String.intercalate "," (brukt.toList.map toString)
        IO.println s!"{modul}\t{navn}\t{if info.isTheorem then "bevis" else "def"}\t{navnListe}"
        if let some r ← findDeclarationRanges? navn then
          let slag := if info.isTheorem then "t" else "d"
          let axStr := String.intercalate "," (aksiomer.toList.map toString)
          IO.println s!"dekl\t{modul}\t{navn}\t{slag}\t{r.range.pos.line}\t{r.selectionRange.pos.line}\t{r.range.endPos.line}\t{axStr}"
    else if info.isInductive && (`Grunnloven).isPrefixOf navn then
      if let some r ← findDeclarationRanges? navn then
        let slag :=
          if isClass env navn then "c"
          else if isStructure env navn then "s"
          else "i"
        IO.println s!"dekl\t{modul}\t{navn}\t{slag}\t{r.range.pos.line}\t{r.selectionRange.pos.line}\t{r.range.endPos.line}\t"

namespace Dekning
open Lean

/-- Gjør `"Grunnloven.Riket.statsformkrav"` om til et navn ved å dele på punktum.
Hver del blir en tekstkomponent, så æ, ø og å beholdes uendret. -/
def tilNavn (s : String) : Name :=
  (s.splitOn ".").foldl (fun n del => Name.mkStr n del) Name.anonymous

/-- Modulen et navn er deklarert i, hvis det finnes i miljøet. -/
def modulFor (env : Environment) (n : Name) : Option Name := do
  let i ← env.getModuleIdxFor? n
  env.header.moduleNames[i.toNat]?

def iGrunnloven (env : Environment) (n : Name) : Bool :=
  match modulFor env n with
  | some m => (`Grunnloven).isPrefixOf m
  | none => false

/-- Navn som en konstant leder videre til i søket: verdien til definisjoner,
og typen konstruktører og projeksjoner tilhører. -/
def naboer (env : Environment) (n : Name) : Array Name := Id.run do
  let some info := env.find? n | return #[]
  let mut ut : Array Name := #[]
  if info.isDefinition then
    if let some v := info.value? then
      ut := ut ++ v.getUsedConstants
  if let .ctorInfo c := info then
    ut := ut.push c.induct
  if let some p := env.getProjectionFnInfo? n then
    if let some (.ctorInfo c) := env.find? p.ctorName then
      ut := ut.push c.induct
  return ut

/-- Viser teoremets utsagn til `mål`, direkte eller gjennom definisjoner i `Grunnloven.*`?
Bredde først med besøkt-mengde og en øvre grense på antall steg. -/
def viserTil (env : Environment) (teorem mål : Name) : Bool := Id.run do
  let some info := env.find? teorem | return false
  let mut kø : Array Name := info.type.getUsedConstants
  let mut besøkt : NameSet := {}
  let mut i := 0
  while i < kø.size && i < 200000 do
    let n := kø[i]!
    i := i + 1
    if n == mål then return true
    if besøkt.contains n then continue
    besøkt := besøkt.insert n
    if iGrunnloven env n then
      kø := kø ++ naboer env n
  return false

def felt (j : Json) (navn : String) : Option String :=
  match j.getObjValAs? String navn with
  | .ok s => if s.all Char.isWhitespace then none else some s
  | .error _ => none

def tall (j : Json) (navn : String) : Option Nat :=
  (j.getObjValAs? Nat navn).toOption

def liste (j : Json) (navn : String) : Array Json :=
  match j.getObjVal? navn >>= Json.getArr? with
  | .ok a => a
  | .error _ => #[]

/-- Kontrollerer at en definisjon finnes i `Grunnloven.*`. -/
def sjekkDefinisjon (env : Environment) (hvor tekst : String) : Array String := Id.run do
  let n := tilNavn tekst
  let some info := env.find? n | return #[s!"{hvor}: definisjonen {tekst} finnes ikke"]
  let mut feil := #[]
  unless info.isDefinition || info.isInductive || info.isCtor do
    feil := feil.push s!"{hvor}: {tekst} er ikke en definisjon, induktiv type eller konstruktør"
  unless iGrunnloven env n do
    feil := feil.push s!"{hvor}: {tekst} ligger ikke i en Grunnloven-modul"
  return feil

/-- Kontrollerer at et teorem finnes i `Grunnloven.*`. -/
def sjekkTeorem (env : Environment) (hvor tekst : String) : Array String := Id.run do
  let n := tilNavn tekst
  let some info := env.find? n | return #[s!"{hvor}: teoremet {tekst} finnes ikke"]
  let mut feil := #[]
  unless info.isTheorem do
    feil := feil.push s!"{hvor}: {tekst} er ikke et teorem"
  unless iGrunnloven env n do
    feil := feil.push s!"{hvor}: {tekst} ligger ikke i en Grunnloven-modul"
  return feil

/-- Kontrollerer definisjon og teorem, og at teoremet viser til definisjonen. -/
def sjekkModell (env : Environment) (hvor def_ thm : String) : Array String :=
  let feil := sjekkDefinisjon env hvor def_ ++ sjekkTeorem env hvor thm
  if feil.isEmpty && !viserTil env (tilNavn thm) (tilNavn def_) then
    feil.push s!"{hvor}: utsagnet i {thm} viser ikke til {def_}, verken direkte eller gjennom definisjoner i Grunnloven"
  else feil

/-- Kontrollerer ett punktum. Gir feil og status (hvis gyldig). -/
def sjekkPunktum (env : Environment) (hvor : String) (p : Json) : Array String × Option String := Id.run do
  let mut feil : Array String := #[]
  if (felt p "beskrivelse").isNone then
    feil := feil.push s!"{hvor}: mangler beskrivelse"
  let krev := fun (navn : String) (f : Array String) =>
    if (felt p navn).isNone then f.push s!"{hvor}: mangler {navn}" else f
  match felt p "status" with
  | some "modellert" =>
    feil := krev "modul" (krev "definisjon" (krev "teorem" feil))
    if let (some d, some t) := (felt p "definisjon", felt p "teorem") then
      feil := feil ++ sjekkModell env hvor d t
    return (feil, if feil.isEmpty then some "modellert" else none)
  | some "lov" =>
    feil := krev "lov_grunnlag" (krev "henvisning" feil)
    match felt p "definisjon", felt p "teorem" with
    | some d, some t => feil := feil ++ sjekkModell env hvor d t
    | some d, none => feil := feil ++ sjekkDefinisjon env hvor d
    | none, some t => feil := feil ++ sjekkTeorem env hvor t
    | none, none => pure ()
    return (feil, if feil.isEmpty then some "lov" else none)
  | some "standard" =>
    feil := krev "modul" (krev "premiss" (krev "henvisning" feil))
    if let some pr := felt p "premiss" then
      let n := tilNavn pr
      if (env.find? n).isNone then
        feil := feil.push s!"{hvor}: premissen {pr} finnes ikke"
      else if !iGrunnloven env n then
        feil := feil.push s!"{hvor}: premissen {pr} ligger ikke i en Grunnloven-modul"
    return (feil, if feil.isEmpty then some "standard" else none)
  | some annen => return (feil.push s!"{hvor}: ukjent status «{annen}»", none)
  | none => return (feil.push s!"{hvor}: mangler status", none)

end Dekning

open Lean Dekning in
run_cmd do
  let env ← getEnv
  let sti := (← IO.getEnv "GRUNNLEANEN_INVENTAR").getD "kilder/grunnloven_inventar.json"
  let inv ← match Json.parse (← IO.FS.readFile sti) with
    | .ok j => pure j
    | .error e => throwError "Kunne ikke lese {sti}: {e}"
  let mut feil : Array String := #[]
  let mut totalt := 0
  let mut antall : Std.HashMap String Nat := {}
  for par in liste inv "paragrafer" do
    unless felt par "status" == some "gjeldende" do continue
    let pid := (felt par "id").getD "?"
    let leddListe := liste par "ledd_liste"
    let ledd := (tall par "ledd").getD 0
    if leddListe.isEmpty then
      feil := feil.push s!"§ {pid}: mangler ledd_liste"
      continue
    if leddListe.size != ledd then
      feil := feil.push s!"§ {pid}: ledd_liste har {leddListe.size} ledd, forventet {ledd}"
    for l in leddListe do
      let lnr := (tall l "nr").getD 0
      let punktum := liste l "punktum"
      if punktum.isEmpty then
        feil := feil.push s!"§ {pid} {lnr}. ledd: ingen punktum"
      for p in punktum do
        totalt := totalt + 1
        let hvor := s!"{pid}:{lnr}:{(tall p "nr").getD 0}"
        let (f, status) := sjekkPunktum env hvor p
        feil := feil ++ f
        if let some st := status then
          antall := antall.insert st (antall.getD st 0 + 1)
  let s ← match inv.getObjVal? "sammendrag" with
    | .ok s => pure s
    | .error _ => throwError "{sti} mangler sammendrag"
  let m := antall.getD "modellert" 0
  let l := antall.getD "lov" 0
  let st := antall.getD "standard" 0
  for (navn, verdi) in [("punktum_totalt", totalt), ("punktum_modellert", m),
      ("punktum_lov", l), ("punktum_standard", st)] do
    if tall s navn != some verdi then
      let lagret := ((tall s navn).map toString).getD "mangler"
      feil := feil.push s!"sammendrag.{navn} er {lagret}, men {verdi} punktum er talt"
  if totalt == 0 then
    feil := feil.push "Fant ingen punktum. Er inventaret i skjemaversjon 2?"
  unless feil.isEmpty do
    let vist := feil.toList.take 60
    let rest := if feil.size > 60 then s!"\n… og {feil.size - 60} feil til" else ""
    throwError "Punktumdekningen feilet ({feil.size} feil):\n{String.intercalate "\n" vist}{rest}"
  IO.println s!"punktumdekning\t{totalt}\t{m}\t{l}\t{st}"
