# Kilder: Grunnloven (bokmål)

Kompakt inventarliste over Grunnlovens struktur, laget fra Lovdatas gratisversjon
(<https://lovdata.no/dokument/NL/lov/1814-05-17>). Lovteksten selv ligger ikke her,
bare struktur, antall og kontrollsummer.

## Filer

- `lag_grunnlovsinventar.py`: genereringsskript, kun Python-standardbiblioteket (3.9+).
- `sjekk_lovdata.py`: lite overvåkningsskript (kun Python-standardbiblioteket) som sammenligner Lovdatas versjon av `lov/1814-05-17` (eller en lokal HTML-fil med `--fil`) med kontrollsummene per paragraf og punktum i `grunnloven_inventar.json` uten å lagre eller skrive ut lovtekst. Kjøres ukentlig i `.github/workflows/lovdata-overvaakning.yml`.
- `punktum_dekning.json`: kuratert dekningsstatus per ledd og punktum (nøkkel `<paragraf>:<ledd>:<punktum>`), uten lovtekst.
- `grunnloven_inventar.json`: samlet inventar (skjemaversjon 2) med struktur, kontrollsummer og punktumdekning.

## Bruk

```
python -I kilder/lag_grunnlovsinventar.py kilder/grunnloven_lovdata.html           # skriv inventaret på nytt
python -I kilder/lag_grunnlovsinventar.py kilder/grunnloven_lovdata.html --sjekk   # kontroller mot lagret JSON
python -I kilder/sjekk_lovdata.py                                                  # sjekk Lovdata mot lagret inventar
python -I kilder/sjekk_lovdata.py --fil kilder/grunnloven_lovdata.html             # frakoblet sjekk mot lokal HTML
```

Skriptet nekter å skrive hvis en kontroll feiler: hull i nummereringen, duplikater,
feil rekkefølge, paragrafer utenfor kapittel, kapittelgrenser som avviker fra Lovdatas
kapitteloversikt, tomme paragrafer uten kjent flytting, manglende eller foreldreløse
punktumnøkler, ugyldig dekningsstatus eller beskrivelser som gjengir lovtekst ordrett.
`--sjekk` ignorerer `hentet_utc` (filens endringstid) og gir feilkode 1 ved avvik.

## Innhold i JSON

- `kilde`: Lovdata-metadata (dato, sist endret, rettet, ELI, versjonsmerknad
  «senest stortingsvedtak av …»), filstørrelse, `sha256` av HTML-filen og `hentet_utc`.
- `sammendrag`: totaler, bokstavparagrafer (`120 a`), opphevede og tomme paragrafer,
  samt `punktum_totalt`, `punktum_modellert`, `punktum_lov` og `punktum_standard`.
- `kapitler`: bokstav A–F, tittel, paragraf-ID-er, første og siste paragraf.
- `paragrafer`: én post per paragraf med
  - `id` («1» … «120 a» … «121») og `anker` (Lovdatas `PARAGRAF_…`)
  - `kapittel`
  - `status`: `gjeldende`, `opphevet` eller `tom` (ingen tekst, innholdet er flyttet)
  - `ledd`, `listepunkter` (bokstavpunkter som a., b., …) og `fotnoter`
  - `tekst_sha256`: hash av normalisert paragraftekst uten fotnoter, for å oppdage endringer
  - `ledd_liste` (for gjeldende paragrafer): hvert ledd med `nr`, `listepunkter` og `punktum`, der hvert punktum har `nr`, eventuell `bokstav`, egen `tekst_sha256`, kort `beskrivelse`, `status` (`modellert`, `lov` eller `standard`) samt Lean-navn (`modul`, `definisjon`, `teorem` eller typet `premiss`) eller `lov_grunnlag` og `henvisning`
  - eventuelt `opphevet_merknad` og `innhold_flyttet_til`

Ledd telles som Lovdatas avsnitt (`morTag_a`). Listepunkter regnes med i det leddet de
hører til, og telles ikke som egne ledd; i `ledd_liste` gir hvert listepunkt sitt eget punktum med feltet `bokstav`.

## Kilden per 11.12.2026

122 paragrafer i 6 kapitler: 110 gjeldende, 10 opphevet (§§ 10, 33, 38, 42, 52, 53, 60,
70, 99, 103) og 2 tomme (§ 107 → § 117, § 111 → § 120). 209 ledd, 19 listepunkter og
323 punktum (250 formelt modellert, 28 delegert til lov og 45 åpne rettslige standarder).
Sist endret ved FOR-2026-11-20-2435 (stortingsvedtak 3. november 2026).
