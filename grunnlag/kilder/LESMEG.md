# Kilder: Grunnloven (bokmål)

Kompakt inventarliste over Grunnlovens struktur, laget fra Lovdatas gratisversjon
(<https://lovdata.no/dokument/NL/lov/1814-05-17>). Lovteksten selv ligger ikke her,
bare struktur, antall og kontrollsummer.

## Filer

- `lag_grunnlovsinventar.py`: genereringsskript, kun Python-standardbiblioteket (3.9+).
- `grunnloven_inventar.json`: resultatet.

## Bruk

```
python -I lag_grunnlovsinventar.py "%TEMP%\grunnloven_lovdata.html"           # skriv inventaret på nytt
python -I lag_grunnlovsinventar.py "%TEMP%\grunnloven_lovdata.html" --sjekk   # kontroller mot lagret JSON
```

Skriptet nekter å skrive hvis en kontroll feiler: hull i nummereringen, duplikater,
feil rekkefølge, paragrafer utenfor kapittel, kapittelgrenser som avviker fra Lovdatas
kapitteloversikt, eller tomme paragrafer uten kjent flytting. `--sjekk` ignorerer
`hentet_utc` (filens endringstid) og gir feilkode 1 ved avvik.

## Innhold i JSON

- `kilde`: Lovdata-metadata (dato, sist endret, rettet, ELI, versjonsmerknad
  «senest stortingsvedtak av …»), filstørrelse, `sha256` av HTML-filen og `hentet_utc`.
- `sammendrag`: totaler, bokstavparagrafer (`120 a`), opphevede og tomme paragrafer.
- `kapitler`: bokstav A–F, tittel, paragraf-ID-er, første og siste paragraf.
- `paragrafer`: én post per paragraf med
  - `id` («1» … «120 a» … «121») og `anker` (Lovdatas `PARAGRAF_…`)
  - `kapittel`
  - `status`: `gjeldende`, `opphevet` eller `tom` (ingen tekst, innholdet er flyttet)
  - `ledd`, `listepunkter` (bokstavpunkter som a., b., …) og `fotnoter`
  - `tekst_sha256`: hash av normalisert paragraftekst uten fotnoter, for å oppdage endringer
  - eventuelt `opphevet_merknad` og `innhold_flyttet_til`

Ledd telles som Lovdatas avsnitt (`morTag_a`). Listepunkter regnes med i det leddet de
hører til, og telles ikke som egne ledd.

## Kilden per 11.12.2026

122 paragrafer i 6 kapitler: 110 gjeldende, 10 opphevet (§§ 10, 33, 38, 42, 52, 53, 60,
70, 99, 103) og 2 tomme (§ 107 → § 117, § 111 → § 120). 209 ledd og 19 listepunkter.
Sist endret ved FOR-2026-11-20-2435 (stortingsvedtak 3. november 2026).
