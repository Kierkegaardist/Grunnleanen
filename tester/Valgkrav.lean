import Grunnloven.Valgkrav

open Grunnloven Grunnloven.Valgkrav

example :
    tillatt .åpen start lemping ∧
    ¬ tillatt .åpen start { lemping with sak.forslag := ⟨1, 1⟩, sak.vedtak := ⟨1, 2⟩ } ∧
    ¬ tillatt .streng start { lemping with sak.ja := 113 } ∧
    tillatt .streng start { lemping with nyRegel := none } := by
  simp [tillatt, krav, frist, start, lemping, Selvendring.senere, tidskrav,
    innenFrist, tallkrav, medlemstall, oppmøtegrense, flertall]

-- Prøv rekkefølgen både mellom sakene og innenfor den andre saken.
example :
    let før := etter start lemping
    tillatt .åpen før neste ∧
    ¬ tillatt .åpen før { neste with sak.forslag := ⟨2, 1⟩ } ∧
    ¬ tillatt .åpen før { neste with sak.vedtak := ⟨2, 2⟩ } ∧
    ¬ tillatt .åpen før { neste with sak.vedtak := ⟨2, 1⟩ } ∧
    ¬ tillatt .åpen før { neste with sak.vedtak := ⟨2, 4⟩ } ∧
    tillatt .åpen før { neste with sak.forslag := ⟨2, 3⟩, sak.vedtak := ⟨3, 3⟩ } ∧
    ¬ tillatt .åpen før { neste with sak.forslag := ⟨2, 4⟩, sak.vedtak := ⟨3, 1⟩ } ∧
    ¬ tillatt .åpen før { neste with sak.vedtak := ⟨4, 1⟩ } ∧
    ¬ tillatt .åpen før { neste with sak.ja := 75 } ∧
    ¬ tillatt .åpen før { neste with sak.tilStede := 112 } ∧
    ¬ tillatt .åpen før { neste with sak.forslagKunngjortVedTrykken := False } ∧
    ¬ tillatt .åpen før { neste with sak.forenligMedPrinsippene := False } ∧
    ¬ tillatt .åpen før { neste with sak.bevarerGrunnlovensÅnd := False } := by
  simp [tillatt, krav, frist, start, etter, lemping, neste, Selvendring.senere,
    tidskrav, innenFrist, tallkrav, medlemstall, oppmøtegrense, flertall]
