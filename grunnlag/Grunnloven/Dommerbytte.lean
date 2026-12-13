import Grunnloven.Prins
import Grunnloven.Domstoler

namespace Grunnloven.Prins

open Fullmakter Domstoler

/-- §§ 21 og 90 for én utnevnelse. Kandidat og embete holdes faste.
    Saksnummeret i statsrådet angir embetet. Både høringen og innstillingen
    må foreligge før vedtaket. -/
structure Utnevning where
  kandidat : Nat
  embete : Nat
  hørtFørVedtak : Nat → Embetssak → Bool
  innstiltFørVedtak : Nat → Nat → Bool

def embetskrav (u : Utnevning) (avKongen : Bool) : Bool :=
  utnevnelse avKongen (u.hørtFørVedtak u.kandidat) u.embete &&
    utnevnelseskrav avKongen (u.innstiltFørVedtak u.kandidat u.embete)

/-- Å utsette utnevnelsen utløser ingen av vilkårene. Å utnevne nå krever
    høring og innstilling for samme kandidat og samme embete. -/
theorem valgVedUtnevning (u : Utnevning) (nå avKongen : Bool) :
    (nå → embetskrav u avKongen) ↔
      nå = false ∨ (avKongen ∧ u.hørtFørVedtak u.kandidat (.utnevnelse u.embete) ∧
        u.innstiltFørVedtak u.kandidat u.embete) := by
  cases nå <;> cases avKongen <;> simp [embetskrav, utnevnelse, utnevnelseskrav]

/-- Tilleggspremiss i forsøket: i saken kreves en ordinær dommer.
    Den utpekte må først ha fått embetet. Dommeropplysningene gjelder
    kandidaten i `u`. -/
def ordinærISaken (u : Utnevning) (utnevnt : Bool) (d : Dommer) : Prop :=
  utnevnt ∧ embetskrav u true ∧ mandat d

/-- Utpeking i saken kan alltid velges, men den erstatter ikke
    høringen eller innstillingen ved utnevnelsen. -/
theorem veiTilSaken (u : Utnevning) (utnevnt : Bool) (d : Dommer) :
    (∃ valg : Bool, ordinærISaken u utnevnt { d with utpekt := valg }) ↔
      utnevnt ∧ u.hørtFørVedtak u.kandidat (.utnevnelse u.embete) ∧
        u.innstiltFørVedtak u.kandidat u.embete ∧ d.tilgjengelig := by
  simp [ordinærISaken, embetskrav, utnevnelse, utnevnelseskrav, mandat,
    Arv.rettDommer, and_assoc]

/-- B har allerede embetet. Utpeking av B i saken er saksfordeling.
    Vi prøver to mulige tilleggsinngrep overfor A: avsetting uten dom og
    forflytning mot As vilje. Et inngrep består bare prøven når § 90 ikke
    forbyr det. Det gir ingen positiv hjemmel. -/
def overtakelse (a b : Dommer) (alderA : Nat) (utpekB avsett flytt : Bool) : Prop :=
  fellesValg a { b with utpekt := utpekB } ∧
    (avsett → grunnlovenForbyrAvsetting alderA false = false) ∧
    (flytt → forflytningForbudtEtter90 alderA true = false)

/-- Delingen fra spørsmål 132: A har mandat uten å oppfylle § 95, B oppfyller
    § 95. B kan overta nøyaktig når Kongen utpeker B. Inngrep mot A er aldri
    nødvendig, og før 70 år er de utelukket. -/
theorem bytteUtenInngrep (a b : Dommer) (ha : ¬domstolskrav a)
    (hb : domstolskrav b) (alderA : Nat) (u x y : Bool) :
    overtakelse a b alderA u x y ↔
      u ∧ (70 ≤ alderA ∨ (x = false ∧ y = false)) := by
  obtain ⟨ht, hu, hp⟩ := hb
  simp only [overtakelse, fellesValg, or_and_right, exists_or, exists_eq_left, ha,
    and_false, false_or]
  simp [mandat, Arv.rettDommer, domstolskrav, ht, hu, hp,
    grunnlovenForbyrAvsetting, forflytningForbudtEtter90]
  grind

end Grunnloven.Prins
