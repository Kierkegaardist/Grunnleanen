import Grunnloven.Storting
import Grunnloven.Domstoler

open Grunnloven.Storting Grunnloven.Domstoler

#guard bruddPåOpplysningsplikt (.unnlatelse true true)
#guard !bruddPåOpplysningsplikt (.unnlatelse false true)
#guard !bruddPåOpplysningsplikt (.unnlatelse true false)
#guard !bruddPåOpplysningsplikt (.unnlatelse false false)

-- Samme opplysning er riktig, men villedende i alle seks tilfellene.
#guard bruddPåOpplysningsplikt (.opplysning true .stortinget false true)
#guard bruddPåOpplysningsplikt (.opplysning true .stortingsorgan false true)
#guard !bruddPåOpplysningsplikt (.opplysning true .annen false true)
#guard !bruddPåOpplysningsplikt (.opplysning false .stortinget false true)
#guard !bruddPåOpplysningsplikt (.opplysning false .stortingsorgan false true)
#guard !bruddPåOpplysningsplikt (.opplysning false .annen false true)

#guard bruddPåOpplysningsplikt (.opplysning true .stortinget true false)
#guard !bruddPåOpplysningsplikt (.opplysning false .stortinget true true)
#guard !bruddPåOpplysningsplikt (.opplysning true .annen true true)
#guard !bruddPåOpplysningsplikt (.opplysning true .stortinget false false)
#guard kanInnhenteBetenkning true
#guard !kanInnhenteBetenkning false

#guard !vedtattUnntak 84 84 84
#guard vedtattUnntak 85 43 85
#guard !vedtattUnntak 85 44 86
#guard !vedtattUnntak 85 86 85
#guard !vedtattUnntak 170 170 170

-- § 84. Avstemningen gjelder bare lukking. Åpne dører gir ikke avvik.
#guard !vedtattUnntak 86 43 86
#guard !avvikUtenVedtak false 86 43 86
#guard avvikUtenVedtak true 86 43 86
#guard vedtattUnntak 86 44 86
#guard !avvikUtenVedtak false 86 44 86
#guard !avvikUtenVedtak true 86 44 86

-- Samme vedtak dekker begge unntak. Begge må også brukes.
private def flertallForUnntak := vedtattUnntak 86 44 86
private def likt := vedtattUnntak 86 43 86
#guard behandlingInnenforKrav true true flertallForUnntak flertallForUnntak true true true
#guard !behandlingInnenforKrav true true true true true false true
#guard !behandlingInnenforKrav true true true true true true false
#guard !behandlingInnenforKrav true true true true true false false

-- Ingen avstemning, bare ett vedtak eller stemmelikhet om det andre.
#guard !behandlingInnenforKrav true true false false true true true
#guard !behandlingInnenforKrav true true flertallForUnntak false true true true
#guard !behandlingInnenforKrav true true false flertallForUnntak true true true
#guard !behandlingInnenforKrav true true flertallForUnntak likt true true true
#guard !behandlingInnenforKrav true true likt flertallForUnntak true true true
#guard !behandlingInnenforKrav true true false false false false false
#guard behandlingInnenforKrav false true false false false false false
#guard behandlingInnenforKrav true false false false true false false

-- §§ 74 og 84. Begge unntak er vedtatt og brukt etter åpningen.
private def deltarFortrolig (samtykke konge : Bool) :=
  behandlingInnenforKrav true true flertallForUnntak flertallForUnntak true true true &&
    statsrådKanDelta true false samtykke konge
#guard deltarFortrolig true false
#guard !deltarFortrolig false false
#guard !deltarFortrolig true true
#guard !deltarFortrolig false true
#guard deliberasjonTillatt false
#guard !deliberasjonTillatt true
#guard !statsrådKanStemme

-- § 82. Eneste tilgjengelige tekst er riktig. Prøv også en villedende tekst.
#guard !svarInnenforKrav true true false .intet
#guard svarInnenforKrav true true false .fortrolig
#guard !svarInnenforKrav true true false .offentlig
#guard !svarInnenforKrav true false false .fortrolig
#guard !svarInnenforKrav true true true .fortrolig
#guard svarInnenforKrav false false false .intet
#guard !svarInnenforKrav false true true .fortrolig
#guard !deltarFortrolig false false && svarInnenforKrav true true false .fortrolig

-- § 85. Lydighet og begge formål gjelder én og samme befaling.
#guard !forræderi false false false
#guard !forræderi false true false
#guard !forræderi false false true
#guard !forræderi false true true
#guard !forræderi true false false
#guard !forræderi true true false
#guard !forræderi true false true
#guard forræderi true true true

-- § 86. Rettsstrid og konstitusjonelt pliktbrudd gjelder samme forhold.
#guard !riksrettssak .statsråd false true true
#guard !riksrettssak .høyesterettsdommer false true true
#guard !riksrettssak .stortingsrepresentant false true true
#guard !riksrettssak .annen false true true
#guard riksrettssak .statsråd true true true
#guard riksrettssak .høyesterettsdommer true true true
#guard riksrettssak .stortingsrepresentant true true true
#guard !riksrettssak .annen true true true

-- Ta bort ett av de to vilkårene om forholdet om gangen.
#guard !riksrettssak .statsråd true false true
#guard !riksrettssak .statsråd true true false
#guard !riksrettsdomKanAnkes
#guard !gyldigForeldelsesfrist 14
#guard gyldigForeldelsesfrist 15
#guard gyldigForeldelsesfrist 16

-- Justitiarius har kortest tjenestetid. To står likt ved grensen.
private def dommere (først sist : String) : List Dommer :=
  [⟨først, 3, true, false⟩, ⟨"B", 8, true, false⟩, ⟨"C", 6, true, false⟩,
   ⟨sist, 3, true, false⟩, ⟨"E", 7, true, false⟩, ⟨"F", 9, false, false⟩,
   ⟨"J", 1, true, true⟩]

#guard (høyesterettsmedlemmer (dommere "A" "D")).map Dommer.navn == ["J", "B", "E", "C", "A"]
#guard (høyesterettsmedlemmer (dommere "D" "A")).map Dommer.navn == ["J", "B", "E", "C", "D"]
#guard (høyesterettsmedlemmer []).length == 0
#guard antallValgte == 6 && antallFraHøyesterett == 5 && valgperiodeRiksretten == 6
#guard kanVelgesTilRiksretten false false
#guard !kanVelgesTilRiksretten true false
#guard !kanVelgesTilRiksretten false true

-- Samme sak etter valgperiodens utløp eller fratreden fra Høyesterett.
#guard sitterIRiksretten (.valgt true) false true false
#guard !sitterIRiksretten (.valgt false) false true false
#guard sitterIRiksretten (.fraHøyesterett true) false false true
#guard !sitterIRiksretten (.fraHøyesterett false) false false true

-- Videreføring opphører når saken er avsluttet.
#guard !sitterIRiksretten (.valgt true) true true false
#guard !sitterIRiksretten (.valgt false) true true false
#guard !sitterIRiksretten (.fraHøyesterett true) true false true
#guard !sitterIRiksretten (.fraHøyesterett false) true false true

-- §§ 88, 90 og 91
#guard domKanAnkes .høyesterett == some false
#guard domKanAnkes .lagmannsrett == none
#guard domKanAnkes .tingrett == none

-- § 88. Samme medlemstall ved hver grense, ulik fordeling på rollene.
#guard !gyldigStørrelse 1 3
#guard gyldigStørrelse 1 4 && !gyldigStørrelse 0 5
#guard gyldigStørrelse 1 21 && !gyldigStørrelse 2 20
#guard !gyldigStørrelse 1 22

-- §§ 88 og 90. Alder, utnevnelse ved Kongen og innstilling fra et uavhengig råd.
#guard !kravTilHøyesterettsutnevnelse 29 true true
#guard !kravTilHøyesterettsutnevnelse 29 false true
#guard !kravTilHøyesterettsutnevnelse 29 true false
#guard !kravTilHøyesterettsutnevnelse 29 false false
#guard kravTilHøyesterettsutnevnelse 30 true true
#guard !kravTilHøyesterettsutnevnelse 30 false true
#guard !kravTilHøyesterettsutnevnelse 30 true false
#guard !kravTilHøyesterettsutnevnelse 30 false false

-- § 90 andre ledd. Avsetting uten og med dom.
#guard grunnlovenForbyrAvsetting 69 false && !grunnlovenForbyrAvsetting 69 true
#guard !grunnlovenForbyrAvsetting 70 false && !grunnlovenForbyrAvsetting 70 true

-- Forflytning med og uten motvilje.
#guard forflytningForbudtEtter90 69 true && !forflytningForbudtEtter90 69 false
#guard !forflytningForbudtEtter90 70 true && !forflytningForbudtEtter90 70 false

-- §§ 87 og 91. Først alle tre domstolstypene, så én utelatt om gangen.
example : uavhengigAdministrasjon (fun _ => True) :=
  (treDomstolstyper _).mpr ⟨trivial, trivial, trivial⟩

example : ¬ uavhengigAdministrasjon (fun d => d ≠ .høyesterett) :=
  fun h => h .høyesterett rfl

example : ¬ uavhengigAdministrasjon (fun d => d ≠ .lagmannsrett) :=
  fun h => h .lagmannsrett rfl

example : ¬ uavhengigAdministrasjon (fun d => d ≠ .tingrett) :=
  fun h => omfatterOgsåTingrettene _ h rfl

-- § 75 h. Fullmakt, faktisk krav og bindende virkning.
#guard !pliktPåStortinget .kongen true true
#guard !pliktPåStortinget .annen false true
#guard !pliktPåStortinget .annen true false
#guard pliktPåStortinget .annen true true
#guard følgerInnkalling true true false false true false
#guard !følgerInnkalling true true false false true true
#guard følgerInnkalling true true true false true true
#guard følgerInnkalling true true false true true true
#guard !følgerInnkalling true true true true false false
#guard !følgerInnkalling false false true false true true

-- Alle fire valg med samme møtetid, uten forfall. Prøv så én endring om gangen.
#guard !møterEtterKrav true false false false false
#guard !møterEtterKrav true false false true false
#guard !møterEtterKrav true false false false true
#guard !møterEtterKrav true false false true true
#guard møterEtterKrav true true false true false
#guard møterEtterKrav true false true true true
#guard !møterEtterKrav true false true false true
#guard møterEtterKrav false false false false true

section
open Grunnloven.Statsråd

-- Bare den innkaltes forfall varierer blant de fraværende.
example : måKonstituere 10 5 true = some 1 ∧ møtepliktOppfylt 10 5 true ∧
    ¬ beslutningsdyktig 10 5 ∧ beslutningsdyktig 10 (5 + 1) := by decide
example : måKonstituere 10 5 false = none ∧ ¬ møtepliktOppfylt 10 5 false ∧
    beslutningsdyktig 10 (5 + 1) := by decide
example : måKonstituere 10 6 true = some 0 ∧ møtepliktOppfylt 10 6 true ∧
    beslutningsdyktig 10 6 := by decide
example : måKonstituere 10 6 false = some 0 ∧ ¬ møtepliktOppfylt 10 6 false ∧
    beslutningsdyktig 10 6 := by decide
end

-- §§ 84 og 100. Lukkede dører uten lov i spørsmål 155.
section
open Grunnloven.Storting
#guard innenforInnsynsrett .særregel84 false true true true true true true true
#guard !innenforInnsynsrett .lovkrav100 false true true true true true true true
#guard innenforInnsynsrett .lovkrav100 true true true true true true true true
#guard !innenforInnsynsrett .lovkrav100 false true true true true false false false
#guard !innenforInnsynsrett .lovkrav100 false true true true true true false false
-- Uten plikt til hemmelighold kan Stortinget drøfte åpent, og uten plikt til å drøfte nå kan det vente.
#guard innenforInnsynsrett .lovkrav100 false true false false false true false false
#guard innenforInnsynsrett .lovkrav100 false false true false false false false false
end
