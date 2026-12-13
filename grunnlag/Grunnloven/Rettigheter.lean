import Grunnloven.Domstoler

namespace Grunnloven.Rettigheter

/-- § 92. Den aktuelle rettigheten må være forankret i Grunnloven eller
    en menneskerettighetstraktat som er bindende for Norge. -/
def myndighetsplikt (grunnlov bindendeTraktat respektert sikret : Prop) : Prop :=
  (grunnlov ∨ bindendeTraktat) → respektert ∧ sikret

theorem respektAleneIkkeNok (g t : Prop) (h : g ∨ t) :
    ¬myndighetsplikt g t True False := fun plikt => (plikt h).2

/-- § 93. Umenneskelig og nedverdigende omfatter også straff.
    Dødsdom prøves særskilt fra andre inngrep i retten til liv. -/
inductive Handling where
  | dødsdom | tortur | umenneskelig | nedverdigende | slaveri | tvangsarbeid
  deriving DecidableEq

def vern93 (forekommer motarbeidet : Handling → Prop)
    (livRespektert livBeskyttet : Prop) : Prop :=
  (∀ h, ¬forekommer h) ∧ livRespektert ∧ livBeskyttet ∧
    ∀ h, h ≠ .dødsdom → motarbeidet h

theorem forbudUavhengigAvTiltak (f m : Handling → Prop) (r b : Prop)
    (h : Handling) (skjedd : f h) : ¬vern93 f m r b := fun v => v.1 h skjedd

theorem beskyttelseErIkkeRespekt :
    ¬vern93 (fun _ => False) (fun _ => True) False True := fun v => v.2.1

theorem vernKreverTiltak (f m : Handling → Prop) (r b : Prop)
    (v : vern93 f m r b) : b ∧ m .tortur :=
  ⟨v.2.2.1, v.2.2.2 .tortur (by decide)⟩

/-- Et svar uttrykker en opplysning eller en vurdering som brukeren gir. -/
inductive Svar where
  | ja | nei | ukjent
  deriving Repr, DecidableEq

open Svar

def begge : Svar → Svar → Svar
  | .nei, _ | _, .nei => .nei
  | .ja, .ja => .ja
  | _, _ => .ukjent

def enten : Svar → Svar → Svar
  | .ja, _ | _, .ja => .ja
  | .nei, .nei => .nei
  | _, _ => .ukjent

def motsatt : Svar → Svar
  | .ja => .nei
  | .nei => .ja
  | .ukjent => .ukjent

inductive Felt where
  | hjemmel | fremgang | nødvendig | forholdsmessig | prøving
  | uavhengig | upartisk | rimeligTid | rettferdig | privatliv | allment
  | klar | tungtveiende | forsvarlig | tilbakevirkning
  deriving DecidableEq, Repr

inductive Krav where
  | felt (navn : Felt)
  | og (a b : Krav)
  | eller (a b : Krav)
  | ikke (a : Krav)

open Krav

abbrev Opplysninger := Felt → Svar

def prøv (s : Opplysninger) : Krav → Svar
  | .felt f => s f
  | .og a b => begge (prøv s a) (prøv s b)
  | .eller a b => enten (prøv s a) (prøv s b)
  | .ikke a => motsatt (prøv s a)

/-- Presisering kan fylle hull, men kan ikke endre et gitt ja eller nei. -/
def presiserer (a b : Svar) : Prop := a = ukjent ∨ a = b

theorem stabil (a b : Opplysninger) (h : ∀ f, presiserer (a f) (b f)) (k : Krav) :
    presiserer (prøv a k) (prøv b k) := by
  induction k with
  | felt f => exact h f
  | ikke x ih =>
    simp only [prøv]
    rcases ih with e | e <;> simp [e, presiserer, motsatt]
  | og x y hx hy =>
    simp only [prøv]
    unfold presiserer at *
    grind [begge, cases Svar]
  | eller x y hx hy =>
    simp only [prøv]
    unfold presiserer at *
    grind [enten, cases Svar]

theorem avgjortBestår (a b : Opplysninger) (k : Krav)
    (h : ∀ f, presiserer (a f) (b f)) (avgjort : prøv a k ≠ ukjent) :
    prøv b k = prøv a k := ((stabil a b h k).resolve_left avgjort).symm

/-- § 113. Bare for inngrep fra myndighetene overfor den enkelte. -/
def lovgrunnlag : Krav := felt .hjemmel

/-- § 113. Anvendelsesområdet må være avklart. Utenfor det gir vi ingen
    vurdering. Innenfor det kan selve lovgrunnlaget fortsatt være ukjent. -/
def vurder113 (myndighet inngrep overforDenEnkelte : Bool) (s : Opplysninger) : Option Svar :=
  if myndighet && inngrep && overforDenEnkelte then some (prøv s lovgrunnlag) else none

theorem virkeområde113 (m i e : Bool) (s : Opplysninger) :
    vurder113 m i e s = some (s .hjemmel) ↔ m = true ∧ i = true ∧ e = true := by
  cases m <;> cases i <;> cases e <;> simp [vurder113, prøv, lovgrunnlag]

/-- §§ 94 og 113. «prøving» er oppfylt fremstillingsplikt ved pågripelse,
    ellers adgang til domstolsprøving uten ugrunnet opphold. -/
def frihet : Krav := og lovgrunnlag (og (felt .fremgang) (og (felt .nødvendig)
  (og (felt .forholdsmessig) (felt .prøving))))

/-- § 95. De siste to feltene gjelder om lukking er nødvendig av angitt hensyn. -/
def lukking : Krav := og (felt .uavhengig) (og (felt .upartisk) (og (felt .rimeligTid)
  (og (felt .rettferdig) (eller (felt .privatliv) (felt .allment)))))

/-- § 97. Rettslig klassifisering av forbudt tilbakevirkning er inndata. -/
def tilbakevirkning : Krav := ikke (felt .tilbakevirkning)

/-- § 100 tredje ledd og § 113. Forsvarligheten vurderes ut fra de samme
    særlig tungtveiende hensynene. Andre ledd i § 100 prøves ikke her. -/
def ytring : Krav := og lovgrunnlag (og (felt .klar) (og (felt .tungtveiende) (felt .forsvarlig)))

theorem frihetAvhengerAvPrøving (s : Opplysninger)
    (h : s .hjemmel = ja) (f : s .fremgang = ja)
    (n : s .nødvendig = ja) (p : s .forholdsmessig = ja) :
    prøv s frihet = s .prøving := by
  cases e : s .prøving <;> simp [frihet, lovgrunnlag, prøv, h, f, n, p, e, begge]

theorem lukkingAvhengerAvGrunn (s : Opplysninger)
    (u : s .uavhengig = ja) (p : s .upartisk = ja)
    (t : s .rimeligTid = ja) (r : s .rettferdig = ja) :
    prøv s lukking = enten (s .privatliv) (s .allment) := by
  simp only [lukking, prøv, u, p, t, r]
  cases enten (s .privatliv) (s .allment) <;> rfl

theorem utenHjemmel (s : Opplysninger) (h : s .hjemmel = nei) :
    prøv s frihet = nei ∧ prøv s ytring = nei := by
  simp [frihet, ytring, lovgrunnlag, prøv, h, begge]

theorem lovgrunnlagAleneIkkeNok :
    ∃ s : Opplysninger, vurder113 true true true s = some ja ∧
      prøv s frihet = nei ∧ prøv s ytring = nei :=
  ⟨fun | .fremgang | .klar => nei | _ => ja, rfl, rfl, rfl⟩

theorem lukkingTrengerGrunn (s : Opplysninger)
    (p : s .privatliv = nei) (a : s .allment = nei) : prøv s lukking = nei := by
  have stopp (x : Svar) : begge x nei = nei := by cases x <;> rfl
  simp [lukking, prøv, p, a, enten, stopp]

theorem tilbakevirkningHindrerAnvendelse (s : Opplysninger) (lovstrid : Bool)
    (h : prøv s tilbakevirkning = nei) :
    Domstoler.kanAnvendes .lovbestemmelse (decide (s .tilbakevirkning = ja)) lovstrid = false := by
  simp only [tilbakevirkning, prøv] at h
  cases e : s .tilbakevirkning <;> simp_all [motsatt, Domstoler.kanAnvendes]

/-- §§ 89 og 97. Første verdi er prøvingsplikten, andre verdi sier om
    § 97 tillater den tenkte anvendelsen. Andre grunnlag for motstrid
    holdes utenfor. Er sak reist, forutsetter vi at anvendelsen er relevant. -/
def prøvingVedTilbakevirkning (sakReist : Bool) (s : Opplysninger) : Bool × Svar :=
  let utfall := match s .tilbakevirkning with
    | ukjent => ukjent
    | svar =>
      if Domstoler.kanAnvendes .lovbestemmelse (decide (svar = ja)) false
      then ja else nei
  (Domstoler.pliktTilPrøving sakReist, utfall)

/-- For samme lovanvendelse endrer søksmålet bare plikten. Også et
    uavklart resultat fra rettighetsmodellen bevares. -/
theorem sammeVurdering (sakReist : Bool) (s : Opplysninger) :
    prøvingVedTilbakevirkning sakReist s = (sakReist, prøv s tilbakevirkning) := by
  unfold prøvingVedTilbakevirkning tilbakevirkning
  simp only [prøv]
  cases s .tilbakevirkning <;> rfl

theorem sperreUtenPrøvingsplikt :
    ∃ s : Opplysninger, prøv s tilbakevirkning = nei ∧
      prøvingVedTilbakevirkning false s = (false, nei) ∧
      prøvingVedTilbakevirkning true s = (true, nei) :=
  ⟨fun f => if f = .tilbakevirkning then ja else ukjent, rfl, rfl, rfl⟩

/-- § 96. Uskyldspresumsjon, hjemmel for dom og krav om dom før straff. -/
def straffekrav (dømt lovgrunnlag straffet skyldBevistEtterLoven ansettUskyldig : Prop) : Prop :=
  (dømt → lovgrunnlag) ∧ (straffet → dømt) ∧ (¬skyldBevistEtterLoven → ansettUskyldig)

theorem domErIkkeBevispremiss : ¬straffekrav True True False False False :=
  fun h => h.2.2 (fun e => e)

theorem straffKreverHjemmel (d l s b u : Prop) (h : straffekrav d l s b u) (straff : s) : l :=
  h.1 (h.2.1 straff)

/-- § 96 tredje ledd. Et unntak fra forbudet gir ikke selvstendig hjemmel. -/
def avståelseForbudt (fastEiendom samletFormue bruktTilStraffbarHandling utbytteFraStraffbarHandling : Bool) :=
  (fastEiendom || samletFormue) && !(bruktTilStraffbarHandling || utbytteFraStraffbarHandling)

theorem utenTilknytning (fast alt : Bool) (omfattet : fast ∨ alt) :
    avståelseForbudt fast alt false false := by
  simp [avståelseForbudt, omfattet]

/-- § 98 andre ledd. Om et menneske forskjellsbehandles, avgjøres utenfra.
    Ingen egen prøve av likhet for loven etter første ledd. -/
def likebehandling (forskjell saklig forholdsmessig : Prop) : Prop :=
  forskjell → saklig ∧ forholdsmessig

theorem saklighetIkkeNok : ¬likebehandling True True False := fun h => (h trivial).2

theorem utenForskjell (s p : Prop) : likebehandling False s p :=
  fun h => h.elim

/-- § 100 fjerde og femte ledd. Hver avgrensning gjelder sin egen type inngrep.
    Brevsensur vurderes her bare mot det særskilte stedsforbudet. -/
inductive Begrensning where
  | forebyggende (nødvendigBarnevernMotSkadeligeLevendeBilder : Bool)
  | brevsensur (iAnstalt : Bool)
  | innsyn (personvern annenTungtveiendeGrunn : Bool)

def særvilkår : Begrensning → Bool
  | .forebyggende nødvendig => nødvendig
  | .brevsensur iAnstalt => iAnstalt
  | .innsyn personvern annet => personvern || annet

/-- Bare særvilkåret og lovkravet. For innsyn spør vi om begrensningen
    er fastsatt i lov. Et ja avgjør ikke om inngrepet er lovlig. -/
def inngrepsvilkår (b : Begrensning) (hjemmel : Svar) : Svar :=
  if særvilkår b then hjemmel else nei

theorem hjemmelAleneIkkeNok :
    inngrepsvilkår (.brevsensur false) ja = nei ∧
    inngrepsvilkår (.forebyggende false) ja = nei ∧
    inngrepsvilkår (.innsyn false false) ja = nei := by decide

theorem særvilkårErIkkeHjemmel (b : Begrensning) : inngrepsvilkår b nei = nei := by
  simp [inngrepsvilkår]

theorem uavklartHjemmel (b : Begrensning) (h : særvilkår b = true) :
    inngrepsvilkår b ukjent = ukjent := by simp [inngrepsvilkår, h]

/-- Samme lovgrunnlag i begge prøver. Fire ja i skjemaet er forenlig
    med at et forebyggende tiltak faller utenfor unntaket i fjerde ledd. -/
theorem ytringAleneIkkeNok :
    ∃ s : Opplysninger, prøv s ytring = ja ∧
      inngrepsvilkår (.forebyggende false) (s .hjemmel) = nei :=
  ⟨fun _ => ja, rfl, rfl⟩

end Grunnloven.Rettigheter
