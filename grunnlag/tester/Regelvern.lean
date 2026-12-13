import Grunnloven.Regelvern

open Grunnloven Grunnloven.Regelvern

-- Selv enstemmighet kan ikke sette vernet til side i samme sak.
example :
    tillatt .fast start { oppheving with opphev := false } ∧
    ¬ tillatt .fast start { oppheving with sak.ja := 113 } ∧
    ¬ tillatt .opphevbart start { oppheving with sak.ja := 75 } ∧
    ¬ tillatt .opphevbart start { oppheving with sak.ja := 113, nyRegel := some .overHalvparten } ∧
    ¬ tillatt .opphevbart start { oppheving with opphev := false, nyRegel := some .overHalvparten } := by
  simp [tillatt, start, oppheving, Selvendring.tillatt, Selvendring.start,
    Selvendring.senking, Selvendring.krav, Selvendring.senere, Selvendring.stemmekrav,
    tidskrav, innenFrist, medlemstall, oppmøtegrense, flertall]

-- Oppheving endrer ikke stemmekravet. Senkingen må vente på neste valg.
example :
    let før := etter start oppheving
    tillatt .opphevbart før senking ∧
    ¬ tillatt .opphevbart før { senking with sak.ja := 75 } ∧
    ¬ tillatt .opphevbart før { senking with sak.forslag := ⟨2, 1⟩ } ∧
    ¬ tillatt .opphevbart før { senking with sak.vedtak := ⟨2, 3⟩ } := by
  simp [tillatt, start, etter, oppheving, senking, Selvendring.tillatt,
    Selvendring.start, Selvendring.etter, Selvendring.senking, Selvendring.neste,
    Selvendring.krav, Selvendring.senere, Selvendring.stemmekrav,
    tidskrav, innenFrist, medlemstall, oppmøtegrense, flertall]

example :
    let før := etter (etter start oppheving) senking
    tillatt .opphevbart før neste ∧
    ¬ tillatt .opphevbart før { neste with sak.ja := 56 } ∧
    ¬ tillatt .opphevbart før { neste with sak.tilStede := 114 } ∧
    ¬ tillatt .opphevbart før { neste with sak.tilStede := 112 } ∧
    ¬ tillatt .opphevbart før { neste with sak.forslagKunngjortVedTrykken := False } ∧
    ¬ tillatt .opphevbart før { neste with sak.forenligMedPrinsippene := False } ∧
    ¬ tillatt .opphevbart før { neste with sak.bevarerGrunnlovensÅnd := False } := by
  simp [tillatt, start, etter, oppheving, senking, neste, Selvendring.tillatt,
    Selvendring.start, Selvendring.etter, Selvendring.senking, Selvendring.neste,
    Selvendring.krav, Selvendring.senere, Selvendring.stemmekrav,
    tidskrav, innenFrist, medlemstall, oppmøtegrense]
