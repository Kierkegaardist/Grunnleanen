import Grunnloven.Rettigheter

/-!
# Saksnotat om § 97 (milepæl 11)

En sak består av faktum og brukerens egen rettslige vurdering av om
anvendelsen er forbudt tilbakevirkning. Modellen bruker bare vurderingen.
Tidslinje, belegg, momenter og normvalg påvirker argumentene i notatet,
men aldri det formelle utfallet. Det er poenget med `faktaBrukesIkke`.

Utfallet hentes fra `Rettigheter.prøvingVedTilbakevirkning`, slik at
saksnotatet gjenbruker de samme bevisene for §§ 89 og 97 som
rettighetssimulatoren.
-/

namespace Grunnloven.Saksnotat

open Grunnloven.Rettigheter
open Svar

/-- Hvor sikker en opplysning i saken er. -/
inductive Status where
  | dokumentert | omstridt | ukjent
  deriving DecidableEq, Repr

/-- `F` er sakens faktum i den formen grensesnittet bruker. `vurdering` er
    brukerens svar på om anvendelsen er forbudt tilbakevirkning:
    ja = forbudt, nei = ikke forbudt, ukjent = ikke vurdert. -/
structure Sak (F : Type) where
  fakta : F
  vurdering : Svar

/-- Bare § 97-feltet fylles ut. Alle andre vilkår står som ukjent. -/
def opplysninger (v : Svar) : Opplysninger :=
  fun f => if f = .tilbakevirkning then v else ukjent

/-- §§ 89 og 97 for én sak. Første verdi er prøvingsplikten, andre verdi
    sier om § 97 tillater den tenkte anvendelsen. -/
def vurderSak {F : Type} (sakReist : Bool) (s : Sak F) : Bool × Svar :=
  prøvingVedTilbakevirkning sakReist (opplysninger s.vurdering)

theorem vurderSakForklart {F : Type} (sakReist : Bool) (s : Sak F) :
    vurderSak sakReist s = (sakReist, motsatt s.vurdering) := by
  unfold vurderSak
  rw [sammeVurdering]
  simp [prøv, tilbakevirkning, opplysninger]

/-- De seks kombinasjonene av vurdering og saksanlegg. -/
theorem seksUtfall {F : Type} (f : F) :
    vurderSak true ⟨f, ja⟩ = (true, nei) ∧ vurderSak false ⟨f, ja⟩ = (false, nei) ∧
    vurderSak true ⟨f, nei⟩ = (true, ja) ∧ vurderSak false ⟨f, nei⟩ = (false, ja) ∧
    vurderSak true ⟨f, ukjent⟩ = (true, ukjent) ∧
    vurderSak false ⟨f, ukjent⟩ = (false, ukjent) := by
  simp [vurderSakForklart, motsatt]

/-- To saker med samme vurdering får samme utfall, uansett faktum. -/
theorem faktaBrukesIkke {F G : Type} (a : Sak F) (b : Sak G)
    (h : a.vurdering = b.vurdering) (sakReist : Bool) :
    vurderSak sakReist a = vurderSak sakReist b := by
  simp [vurderSakForklart, h]

/-- Et søksmål endrer bare prøvingsplikten, ikke vurderingen etter § 97. -/
theorem søksmålEndrerIkkeVurderingen {F : Type} (s : Sak F) :
    (vurderSak true s).2 = (vurderSak false s).2 ∧
    (vurderSak true s).1 = true ∧ (vurderSak false s).1 = false := by
  simp [vurderSakForklart]

/-- Uten vurdering gir modellen ikke noe svar, selv om faktum er fullstendig. -/
theorem utenVurderingIntetSvar {F : Type} (f : F) (sakReist : Bool) :
    (vurderSak sakReist ⟨f, ukjent⟩).2 = ukjent := by
  simp [vurderSakForklart, motsatt]

/-- Når en ukjent vurdering senere gjøres, kan utfallet bare gå fra ukjent
    til et svar. Et gitt ja eller nei endres ikke av at faktum fylles ut. -/
theorem presiseringBevares {F G : Type} (a : Sak F) (b : Sak G)
    (h : presiserer a.vurdering b.vurdering) (sakReist : Bool) :
    presiserer (vurderSak sakReist a).2 (vurderSak sakReist b).2 := by
  rcases h with e | e <;> simp [vurderSakForklart, presiserer, e, motsatt]

/-! ## Forskjeller fra eksempelsaken -/

/-- Momentene sammenlignes ett for ett. Et moment der saken eller
    referansen er ukjent, kan ikke bekrefte likhet og regnes som forskjell. -/
def forskjeller {M V : Type} [DecidableEq V] (momenter : List M)
    (ref sak : M → Option V) : List M :=
  momenter.filter fun m => !(decide (sak m = ref m) && (ref m).isSome)

theorem iForskjeller {M V : Type} [DecidableEq V] (ms : List M)
    (ref sak : M → Option V) (m : M) :
    m ∈ forskjeller ms ref sak ↔ m ∈ ms ∧ (sak m ≠ ref m ∨ ref m = none) := by
  unfold forskjeller
  cases h : ref m <;> simp [List.mem_filter, h]

/-- Er hele referansen kjent og saken lik, er det ingen forskjeller. -/
theorem likSakIngenForskjell {M V : Type} [DecidableEq V] (ms : List M)
    (ref : M → Option V) (kjent : ∀ m ∈ ms, ref m ≠ none) :
    forskjeller ms ref ref = [] := by
  apply List.eq_nil_iff_forall_not_mem.mpr
  intro m hm
  rw [iForskjeller] at hm
  exact (hm.2.elim (fun h => h rfl) (kjent m hm.1))

/-- Er ett premiss endret og resten kjent og likt, peker sammenligningen ut
    nøyaktig det premisset. -/
theorem ettEndretPremiss {M V : Type} [DecidableEq V] (ms : List M)
    (ref sak : M → Option V) (m₀ : M)
    (kjent : ∀ m ∈ ms, ref m ≠ none) (ellersLik : ∀ m, m ≠ m₀ → sak m = ref m)
    (endret : sak m₀ ≠ ref m₀) (m : M) :
    m ∈ forskjeller ms ref sak ↔ m ∈ ms ∧ m = m₀ := by
  rw [iForskjeller]
  constructor
  · rintro ⟨hm, h⟩
    refine ⟨hm, Classical.byContradiction fun ne => ?_⟩
    rcases h with h | h
    · exact h (ellersLik m ne)
    · exact kjent m hm h
  · rintro ⟨hm, rfl⟩
    exact ⟨hm, Or.inl endret⟩

end Grunnloven.Saksnotat
