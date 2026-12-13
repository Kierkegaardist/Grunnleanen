import Grunnloven.Oppmote

open Grunnloven Grunnloven.Oppmøte
open Grunnloven.Selvendring (start etter)

-- Samme sak med 57 ja etter hver av de to mulige senkingene.
theorem oppmøteMed57Ja (t : Nat) :
    let sak := { Selvendring.neste.sak with tilStede := t }
    (Selvendring.krav (etter start Selvendring.senking).regel sak ↔ t = 113) ∧
    (krav (etter start senking).regel sak ↔ t = 85) := by
  simp [Selvendring.krav, krav, etter, senking, Selvendring.senking, Selvendring.neste,
    tidskrav, innenFrist, Selvendring.stemmekrav, oppmøtekrav, oppmøtegrense,
    medlemstall, flertall]
  omega

example :
    let flertallSenket := Selvendring.krav (etter start Selvendring.senking).regel
    let oppmøteSenket := krav (etter start senking).regel
    ¬ flertallSenket neste.sak ∧ oppmøteSenket neste.sak ∧
    flertallSenket Selvendring.neste.sak ∧ ¬ oppmøteSenket Selvendring.neste.sak := by
  exact ⟨mt (oppmøteMed57Ja 85).1.mp (by decide), (oppmøteMed57Ja 85).2.mpr rfl,
    (oppmøteMed57Ja 113).1.mpr rfl, mt (oppmøteMed57Ja 113).2.mp (by decide)⟩

-- Hvert forsøk beholder det kravet som det andre senker.
theorem kravIBeggeForsøk (s : Endringssak) :
    (Selvendring.krav (etter start Selvendring.senking).regel s ∧
      krav (etter start senking).regel s) ↔ s.modellkrav := by
  constructor
  · rintro ⟨⟨tid, ⟨ja, antall, oppmøte, _⟩, øvrige⟩, ⟨_, ⟨_, _, _, stemmer⟩, _⟩⟩
    exact ⟨tid, ⟨ja, antall, oppmøte, stemmer⟩, øvrige⟩
  · rintro ⟨tid, ⟨ja, antall, oppmøte, stemmer⟩, øvrige⟩
    refine ⟨⟨tid, ⟨ja, antall, oppmøte, ?_⟩, øvrige⟩,
      ⟨tid, ⟨ja, antall, ?_, stemmer⟩, øvrige⟩⟩
    · change decide (2 * s.ja > s.tilStede) = true
      simp only [flertall, decide_eq_true_eq] at stemmer ⊢
      omega
    · change decide (2 * s.tilStede > 169) = true
      rw [decide_eq_true_eq]
      have := (oppmøtegrense _).mp oppmøte
      omega

example :
    let f := Selvendring.krav (etter start Selvendring.senking).regel
    let o := krav (etter start senking).regel
    let sak := { Selvendring.neste.sak with ja := 76 }
    let færre := { sak with ja := 75 }
    let forTidlig := { sak with vedtak := ⟨2, 3⟩ }
    (f færre ∧ ¬ o færre) ∧ (f sak ∧ o sak) ∧ (¬ f forTidlig ∧ ¬ o forTidlig) := by
  simp [Selvendring.krav, krav, etter, senking, Selvendring.senking, Selvendring.neste,
    tidskrav, innenFrist, Selvendring.stemmekrav, oppmøtekrav, oppmøtegrense,
    medlemstall, flertall]

-- Selv enstemmighet ved 112 fremmøtte er for lite til å senke kravet.
example :
    ¬ tillatt .åpen start { senking with sak.tilStede := 112, sak.ja := 112 } ∧
    ¬ tillatt .åpen start { senking with sak.ja := 75 } ∧
    tillatt .åpen start senking ∧
    ¬ tillatt .streng start { senking with sak.ja := 113 } ∧
    tillatt .streng start { senking with nyRegel := none } := by
  simp [tillatt, krav, start, senking, Selvendring.senking, Selvendring.senere,
    tidskrav, innenFrist, medlemstall, oppmøtekrav, oppmøtegrense, flertall]

-- Etter senkingen må både oppmøtet og flertallet være tilstrekkelig.
example :
    let før := etter start senking
    ¬ tillatt .åpen før { neste with sak.tilStede := 84, sak.ja := 84 } ∧
    ¬ tillatt .åpen før { neste with sak.ja := 56 } ∧
    tillatt .åpen før neste ∧
    ¬ tillatt .åpen før { neste with sak.forslag := ⟨2, 1⟩ } ∧
    ¬ tillatt .åpen før { neste with sak.vedtak := ⟨2, 3⟩ } ∧
    ¬ tillatt .åpen før { neste with sak.forslagKunngjortVedTrykken := False } ∧
    ¬ tillatt .åpen før { neste with sak.forenligMedPrinsippene := False } ∧
    ¬ tillatt .åpen før { neste with sak.bevarerGrunnlovensÅnd := False } := by
  simp [tillatt, etter, senking, neste, Selvendring.senking, Selvendring.neste,
    Selvendring.senere, etterSenking, tidskrav, innenFrist, flertall]
