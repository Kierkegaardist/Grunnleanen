import Grunnloven

open Grunnloven
open Grunnloven.Riket

-- Spørsmål 67. Alle fremmøtte stemmer ja eller nei.
example : ¬ tallkrav 112 84 ∧ ¬ tallkrav115 112 84 := by unfold tallkrav; decide
example : ¬ tallkrav 112 85 ∧ ¬ tallkrav115 112 85 := by unfold tallkrav; decide
example : tallkrav 113 84 ∧ ¬ tallkrav115 113 84 := by unfold tallkrav; decide
example : tallkrav 113 85 ∧ tallkrav115 113 85 := by unfold tallkrav; decide

def main : IO Unit := do
  for t in [:medlemstall + 1] do
    for j in [:t + 1] do
      IO.println s!"{t},{j},{vedtaksført t},{flertall t j}"
