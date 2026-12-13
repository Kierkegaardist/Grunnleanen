import Grunnloven

open Grunnloven.Lovgang

private def vanlig : Behandling := ⟨true, true, 3, false, 0, false⟩
private def endret : Behandling := ⟨true, true, 3, true, 3, true⟩
private def historikk : Historikk := ⟨true, 2, true, false, true⟩

example : forelegg { vanlig with førsteVedtak := false } = .ikkeAntatt := by decide
example : forelegg { vanlig with forslagsrett := false } = .stanset := by decide
example : forelegg vanlig = .venter := by decide
example : forelegg { endret with dager := 2 } = .forTidlig := by decide
example : forelegg { endret with dagerTilTredje := 2 } = .forTidlig := by decide
example : forelegg { endret with tredje := false } = .henlagt := by decide
example : forelegg endret = .venter := by decide
example : [Hendelse.retur, .nyForeleggelse, .underskrift].foldl (steg historikk) .venter =
    .returnert := by decide
example : vurder vanlig historikk .nei false = .returnert := by decide
example : vurder vanlig historikk .nei true = .lov79 := by decide
example : vurder vanlig historikk .avventer true = .lov79 := by decide
example : vurder vanlig historikk .ja true = .sanksjonert := by decide
example : [{ historikk with nesteValg := false }, { historikk with mellom := 1 },
    { historikk with uendret := false }, { historikk with avvik := true },
    { historikk with begjæring := false }].all (fun h =>
      vurder vanlig h .avventer true == .forkastet && vurder vanlig h .nei true == .forkastet) := by
  decide

/-- Alle kombinasjoner av boolske valg og begge sider av hver tallgrense. -/
def main : IO Unit := do
  let valg := [false, true]
  for rett in valg do
    for første in valg do
      for dager in [2, 3] do
        for merknader in valg do
          for ventetid in [2, 3] do
            for tredje in valg do
              let b : Behandling := ⟨rett, første, dager, merknader, ventetid, tredje⟩
              for neste in valg do
                for mellom in [1, 2] do
                  for lik in valg do
                    for avvik in valg do
                      for krav in valg do
                        let h : Historikk := ⟨neste, mellom, lik, avvik, krav⟩
                        for s in [Svar.ja, .nei, .avventer] do
                          for slutt in valg do
                            IO.println ((reprStr (vurder b h s slutt)).splitOn ".").getLast!
