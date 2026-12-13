import Lean
import Grunnloven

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
      for a in ← collectAxioms navn do
        unless [`propext, `Classical.choice, `Quot.sound].contains a do
          throwError "{navn} avhenger av {a}"
      if (`Grunnloven).isPrefixOf navn then
        let uttrykk := if info.isTheorem then info.type else info.value?.getD info.type
        let brukt := uttrykk.getUsedConstants.filter fun n => env.getModuleIdxFor? n == some indeks
        let navnListe := String.intercalate "," (brukt.toList.map toString)
        IO.println s!"{modul}\t{navn}\t{if info.isTheorem then "bevis" else "def"}\t{navnListe}"
