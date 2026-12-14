import Grunnloven.Konsistenskart

/-!
# Tester og orakel for normativt rammeverk og konsistenskart (milepæl 4)

- Aksiomkontroll på kjernebevisene i `Normer`, `Tolkningsprofiler` og `Konsistenskart`.
- Kjørbart orakel (`lake env lean --run tester/Konsistenskart.lean`) som skriver
  ut alle 4 096 tolkningsprofiler og alle 14 situasjonsutfall (57 344 vurderinger)
  for fullstendig sammenligning mot `nettside/profilregler.js`.
-/

open Grunnloven.Normer Grunnloven.Tolkningsprofiler Grunnloven.Konsistenskart

#print axioms Grunnloven.Normer.adgangEndrerIkkeLovlighet
#print axioms Grunnloven.Normer.pliktOgForbudGirMotstrid
#print axioms Grunnloven.Normer.toDisjunktePlikterGirMotstrid
#print axioms Grunnloven.Normer.pliktOgVernGirMotstrid
#print axioms Grunnloven.Normer.unnlatelseLøserUtenPlikt
#print axioms Grunnloven.Normer.særregelLøserKonflikt
#print axioms Grunnloven.Konsistenskart.bro_s145_utjevning
#print axioms Grunnloven.Konsistenskart.evaluerUtjevningForValg_eq
#print axioms Grunnloven.Konsistenskart.partiKvalifisert_utenfor
#print axioms Grunnloven.Konsistenskart.startAktive_tom
#print axioms Grunnloven.Konsistenskart.normsettUtjevningForValg_eq_s145
#print axioms Grunnloven.Konsistenskart.bro_s145_komplettValgoppgjør_iff
#print axioms Grunnloven.Konsistenskart.bro_s145_valgoppgjør
#print axioms Grunnloven.Konsistenskart.bro_s137_dommerfrist
#print axioms Grunnloven.Konsistenskart.bro_s148_religion
#print axioms Grunnloven.Konsistenskart.bro_s149_riksrettsmedlem
#print axioms Grunnloven.Konsistenskart.bro_s154_lydighet
#print axioms Grunnloven.Konsistenskart.bro_s155_lukkedeDører
#print axioms Grunnloven.Konsistenskart.pliktSkillerMotstridFraTomRegel
#print axioms Grunnloven.Konsistenskart.bro_s151_tronarvingSete
#print axioms Grunnloven.Konsistenskart.bro_s140_justitiarius
#print axioms Grunnloven.Konsistenskart.bro_s143_inhabilDommer
#print axioms Grunnloven.Konsistenskart.bro_s146_riksrettsUtnevnelse
#print axioms Grunnloven.Konsistenskart.bro_s147_oktoberValgting
#print axioms Grunnloven.Konsistenskart.bro_s156_foreldelseFratreden
#print axioms Grunnloven.Konsistenskart.bro_s1_selvendring
#print axioms Grunnloven.Konsistenskart.ingenProfilUtenMotstrid
#print axioms Grunnloven.Konsistenskart.nærliggendeErMinimal
#print axioms Grunnloven.Konsistenskart.kartSumFjorten

#guard antallUtfall nærliggende .motstrid == 1
#guard antallUtfall strengOrdlyd .motstrid == 6
#guard antallUtfall strengOrdlyd .hull == 5
#guard antallUtfall strengOrdlyd .tomRegel == 2
#guard antallUtfall rettighetsforrang .motstrid == 3
#guard antallUtfall strengRiksrett .hull == 4
#guard antallUtfall åpenEndring .hull == 1
#guard tilBitstreng nærliggende == "000000000000"
#guard tilBitstreng strengOrdlyd == "111111111110"

def utfallKode : NormativUtfall → String
  | .konsistent => "K"
  | .motstrid => "M"
  | .hull => "H"
  | .tomRegel => "T"

def main : IO Unit := do
  for maske in List.range 4096 do
    let p := fraMaske maske
    let koder := String.join (alleSituasjoner.map fun s => utfallKode (evaluerSituasjon p s))
    let m := antallUtfall p .motstrid
    let h := antallUtfall p .hull
    let t := antallUtfall p .tomRegel
    let k := antallUtfall p .konsistent
    IO.println s!"{maske}|{tilBitstreng p}|{koder}|{m},{h},{t},{k}"
