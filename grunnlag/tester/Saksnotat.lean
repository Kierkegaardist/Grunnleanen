import Lean.Data.Json
import Grunnloven.Saksnotat

/-!
# Lean-orakel for saksnotatet (milepæl 11)

Uten `--run` kontrolleres `#guard`-linjene under.

Med `lake env lean --run tester/Saksnotat.lean <referanse.json> <sak.json>...`
leses lagrede saksfiler slik `nettside/saksregler.js` skrev dem. For hver fil
skrives én linje:

    <vurdering>|<plikt>,<utfall> med sak|<plikt>,<utfall> uten sak|<forskjeller>

`tester/kontroller.cjs` sammenligner linjene med JavaScript etter lagring og
gjenåpning.
-/

open Lean
open Grunnloven.Rettigheter
open Grunnloven.Saksnotat

def svarFra : String → Svar
  | "ja" => .ja
  | "nei" => .nei
  | _ => .ukjent

def svarTekst : Svar → String
  | .ja => "ja"
  | .nei => "nei"
  | .ukjent => "ukjent"

def utfallTekst (p : Bool × Svar) : String :=
  s!"{if p.1 then "ja" else "nei"},{svarTekst p.2}"

-- Eksempelsaken (nei) og den ukjente varianten (ukjent), med og uten søksmål.
#guard utfallTekst (vurderSak true ⟨(), .nei⟩) == "ja,ja"
#guard utfallTekst (vurderSak false ⟨(), .nei⟩) == "nei,ja"
#guard utfallTekst (vurderSak true ⟨(), .ukjent⟩) == "ja,ukjent"
#guard utfallTekst (vurderSak false ⟨(), .ukjent⟩) == "nei,ukjent"

-- Ett endret premiss gir nøyaktig én forskjell.
private def ref : String → Option String
  | "element" => some "utovelse" | "varsel" => some "varslet" | _ => none
private def variant : String → Option String
  | "element" => some "utovelse" | "varsel" => some "plutselig" | _ => none
#guard forskjeller ["element", "varsel"] ref ref == []
#guard forskjeller ["element", "varsel"] ref variant == ["varsel"]
#guard forskjeller ["element", "varsel"] ref (fun _ => none) == ["element", "varsel"]

/-- Verdien til et moment. «ukjent» og manglende verdi blir `none`. -/
def momentverdi (sak : Json) (m : String) : Option String :=
  match ((sak.getObjValD "momenter").getObjValD m).getObjValD "verdi" |>.getStr? with
  | .ok "ukjent" => none
  | .ok v => some v
  | .error _ => none

def lesJson (sti : String) : IO Json := do
  match Json.parse (← IO.FS.readFile sti) with
  | .ok j => pure j
  | .error e => throw (IO.userError s!"{sti}: {e}")

def main (args : List String) : IO UInt32 := do
  let refSti :: saker := args
    | IO.eprintln "Bruk: <referanse.json> <sak.json>..."; return 1
  let refJson ← lesJson refSti
  let some (.arr rekke) := (refJson.getObjValD "momenter") |> some
    | IO.eprintln "referansen mangler momenter"; return 1
  let momenter := rekke.toList.filterMap fun j => (j.getObjValD "id").getStr?.toOption
  let refVerdi (m : String) : Option String :=
    rekke.toList.findSome? fun j =>
      if (j.getObjValD "id").getStr?.toOption == some m
      then (j.getObjValD "referanse").getStr?.toOption else none
  for sti in saker do
    let sak ← lesJson sti
    let vurdering := svarFra ((sak.getObjValD "vurdering").getStr?.toOption.getD "ukjent")
    let s : Sak Json := ⟨sak, vurdering⟩
    let ulike := forskjeller momenter refVerdi (momentverdi sak)
    IO.println s!"{svarTekst vurdering}|{utfallTekst (vurderSak true s)}|{utfallTekst (vurderSak false s)}|{",".intercalate ulike}"
  return 0
