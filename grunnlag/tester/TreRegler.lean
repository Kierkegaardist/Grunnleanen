import Grunnloven.TreRegler

open Grunnloven Grunnloven.TreRegler
open Grunnloven.Selvendring (senere stemmekrav)
open Grunnloven.Samspill (krav opprinnelige beggeSenket)
open Grunnloven.Valgkrav (frist)

example :
    let p := senking (some .ogsåSammePeriode)
    ¬ tillatt .streng start p ∧
    ¬ tillatt .åpen start { p with sak.ja := 75 } ∧
    ¬ tillatt .åpen start { p with sak.tilStede := 85, sak.ja := 43 } ∧
    ¬ tillatt .åpen start { p with sak.forslag := ⟨1, 1⟩, sak.vedtak := ⟨1, 2⟩ } := by
  simp [førsteVedtak, Endringssak.modellkrav, senking, etter, Valgkrav.lemping,
    tidskrav, innenFrist, tallkrav, medlemstall, oppmøtegrense, flertall]

example :
    let a := etter start (senking (some .ogsåSammePeriode))
    let b := etter start (senking none)
    let q := ordinær ⟨2, 3⟩
    ¬ tillatt .streng b q ∧ ¬ tillatt .åpen b q ∧
    ¬ tillatt .åpen a (ordinær ⟨2, 2⟩) ∧ ¬ tillatt .åpen a (ordinær ⟨2, 4⟩) ∧
    ¬ tillatt .åpen a { q with sak.forslag := ⟨2, 1⟩ } ∧
    ¬ tillatt .åpen a { q with sak.ja := 42 } ∧
    ¬ tillatt .åpen a { q with sak.tilStede := 84 } ∧
    ¬ tillatt .åpen a { q with sak.tilStede := 86 } ∧
    ¬ tillatt .åpen a { q with sak.forslagKunngjortVedTrykken := False } ∧
    ¬ tillatt .åpen a { q with sak.forenligMedPrinsippene := False } ∧
    ¬ tillatt .åpen a { q with sak.bevarerGrunnlovensÅnd := False } := by
  simp [tillatt, krav, frist, senere, start, etter, senking, ordinær, Valgkrav.lemping,
    beggeSenket, tidskrav, innenFrist, medlemstall, Oppmøte.oppmøtekrav, stemmekrav]

-- Tredje vedtak gjeninnfører alle krav med 43 ja. I fjerde sak kreves igjen 76.
example :
    let p := senking (some .ogsåSammePeriode)
    let q := ordinær ⟨2, 3⟩
    let r := { ordinær ⟨3, 2⟩ with
      sak.forslag := ⟨3, 1⟩
      nyeTall := some opprinnelige
      nyttValgkrav := some .nestePeriode }
    let s := { ordinær ⟨4, 1⟩ with sak.forslag := ⟨3, 3⟩, sak.tilStede := 113, sak.ja := 76 }
    rekke .åpen start [p, q, r, s] ∧
    ¬ rekke .åpen start [p, q, r, { s with sak.ja := 75 }] ∧
    ¬ rekke .åpen start [p, q, { r with sak.forslagKunngjortVedTrykken := False }, s] ∧
    ¬ rekke .åpen start [p, q, { r with sak.forslag := ⟨2, 3⟩ }, s] := by
  simp [rekke, tillatt, krav, frist, senere, start, etter, senking, ordinær, Valgkrav.lemping,
    opprinnelige, beggeSenket, tidskrav, innenFrist, medlemstall, Oppmøte.oppmøtekrav,
    oppmøtegrense, stemmekrav, flertall]

#print axioms heleRekken
#print axioms periodegrense
#print axioms skarpeGrenser
#print axioms førsteVedtak
#print axioms minst43
#print axioms sammePeriode
#print axioms tidligst
#print axioms medVern
#print axioms beggeGrenser
