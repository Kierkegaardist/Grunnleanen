import Std

namespace Grunnloven.Lovgang

/-- §§ 76–77. Forslagsrett og første vedtak prøves hver for seg.
    Ved merknader gjelder tredje behandling den endrede teksten. -/
structure Behandling where
  forslagsrett : Bool
  førsteVedtak : Bool
  dager : Nat
  merknader : Bool
  dagerTilTredje : Nat
  tredje : Bool

/-- § 79. Første og siste vedtak sammenlignes etter avsluttet behandling.
    «nesteValg» forutsetter to vedtak etter påfølgende valg. -/
structure Historikk where
  nesteValg : Bool
  mellom : Nat
  uendret : Bool
  avvik : Bool
  begjæring : Bool

def unntak (h : Historikk) : Bool :=
  h.nesteValg && decide (2 ≤ h.mellom) && h.uendret && !h.avvik && h.begjæring

inductive Tilstand where
  | stanset | ikkeAntatt | forTidlig | henlagt | venter | returnert | sanksjonert | lov79 | forkastet
  deriving DecidableEq, Repr

open Tilstand

def forelegg (b : Behandling) : Tilstand :=
  if !b.forslagsrett then stanset
  else if !b.førsteVedtak then ikkeAntatt
  else if b.dager < 3 ∨ (b.merknader ∧ b.dagerTilTredje < 3) then forTidlig
  else if b.merknader && !b.tredje then henlagt
  else venter

inductive Hendelse where
  | underskrift | retur | avslutning | nyForeleggelse
  deriving DecidableEq

/-- §§ 78–80. Én lovbeslutning i samme sesjon. Avslutning er endelig,
    ikke en midlertidig innstilling av forhandlingene. -/
def steg (h : Historikk) (t : Tilstand) (e : Hendelse) : Tilstand :=
  match t, e with
  | venter, .underskrift => sanksjonert
  | venter, .retur => returnert
  | venter, .avslutning | returnert, .avslutning => if unntak h then lov79 else forkastet
  | _, _ => t

inductive Svar where
  | ja | nei | avventer
  deriving DecidableEq

def vurder (b : Behandling) (h : Historikk) (s : Svar) (avsluttet : Bool) : Tilstand :=
  let t := forelegg b
  let etterSvar := match s with
    | .ja => steg h t .underskrift
    | .nei => steg h t .retur
    | .avventer => t
  if avsluttet then steg h etterSvar .avslutning else etterSvar

def erLov (t : Tilstand) : Prop := t = sanksjonert ∨ t = lov79

/-- § 81. Krav til utferdigelse, ikke en ny betingelse for å bli lov. -/
def kreverKongeligForm (t : Tilstand) : Prop := erLov t ∧ t ≠ lov79

theorem formkrav (t : Tilstand) : kreverKongeligForm t ↔ t = sanksjonert := by
  cases t <;> simp [kreverKongeligForm, erLov]

theorem vilkårForForeleggelse (b : Behandling) :
    forelegg b = venter ↔ b.forslagsrett ∧ b.førsteVedtak ∧ 3 ≤ b.dager ∧
      (b.merknader → 3 ≤ b.dagerTilTredje ∧ b.tredje) := by
  unfold forelegg
  grind

theorem avslagVedFørsteBehandling (b : Behandling) (rett : b.forslagsrett)
    (avslag : b.førsteVedtak = false) : forelegg b = ikkeAntatt := by
  simp [forelegg, rett, avslag]

theorem ingenNyForeleggelse (h : Historikk) :
    steg h (steg h venter .retur) .nyForeleggelse = returnert := rfl

theorem returBinder (h : Historikk) (hendelser : List Hendelse)
    (åpenSesjon : Hendelse.avslutning ∉ hendelser) :
    hendelser.foldl (steg h) returnert = returnert := by
  induction hendelser with
  | nil => rfl
  | cons e es ih =>
    simp only [List.mem_cons, not_or] at åpenSesjon
    cases e <;> simp_all [steg]

theorem utenSanksjon (b : Behandling) (h : Historikk) (s : Svar) (slutt : Bool)
    (mangler : s ≠ .ja) :
    erLov (vurder b h s slutt) ↔ forelegg b = venter ∧ slutt ∧
      h.nesteValg ∧ 2 ≤ h.mellom ∧ h.uendret ∧ ¬h.avvik ∧ h.begjæring := by
  have mulige : forelegg b = stanset ∨ forelegg b = ikkeAntatt ∨
      forelegg b = forTidlig ∨ forelegg b = henlagt ∨ forelegg b = venter := by
    unfold forelegg
    grind
  rcases mulige with f | f | f | f | f <;> cases s <;> cases slutt <;>
    simp_all [vurder, steg, erLov, unntak, and_assoc] <;> grind

/-- § 80. Kongens standpunkt ved avslutning er et annet spørsmål enn lovstatus. -/
def regnesSomForkastetAvKongen (b : Behandling) (s : Svar) (slutt : Bool) : Prop :=
  forelegg b = venter ∧ slutt ∧ s ≠ .ja

theorem forkastetAvKongenMenLov (b : Behandling) (h : Historikk) (s : Svar)
    (avslag : regnesSomForkastetAvKongen b s true) :
    erLov (vurder b h s true) ↔ unntak h := by
  rw [utenSanksjon b h s true avslag.2.2]
  simp [avslag.1, unntak, and_assoc]

theorem ingenVarigBlokkering (b : Behandling) (h : Historikk) (s : Svar)
    (sendt : forelegg b = venter) (vilkår : unntak h) :
    erLov (vurder b h s true) := by
  cases s <;> simp [vurder, sendt, steg, vilkår, erLov]

theorem passivitetUtenUnntak (b : Behandling) (h : Historikk)
    (sendt : forelegg b = venter) (ordinær : unntak h = false) :
    vurder b h .avventer true = forkastet := by
  simp [vurder, sendt, steg, ordinær]

/-- Før sesjonsslutt kan Kongen utsette også en sak som oppfyller § 79.
    Etterpå er forsinkelsen avgjørende bare hvis et vilkår mangler. -/
theorem utsettendeVeto (b : Behandling) (h : Historikk)
    (sendt : forelegg b = venter) :
    vurder b h .ja false = sanksjonert ∧
    ¬ erLov (vurder b h .nei false) ∧
    (vurder b h .nei true = lov79 ↔ unntak h) ∧
    vurder b h .nei true = vurder b h .avventer true := by
  cases unntaket : unntak h <;> simp [vurder, sendt, steg, erLov, unntaket]

/-- Fra foreleggelse finnes det alltid et sluttutfall ved endelig avslutning.
    Modellen avgjør ikke om eller når en ny behandling finner sted. -/
theorem avsluttetSak (b : Behandling) (h : Historikk) (s : Svar)
    (sendt : forelegg b = venter) :
    erLov (vurder b h s true) ∨ vurder b h s true = forkastet := by
  cases s <;> cases unntaket : unntak h <;> simp [vurder, sendt, steg, erLov, unntaket]

end Grunnloven.Lovgang
