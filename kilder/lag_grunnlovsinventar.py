#!/usr/bin/env python3
"""Lager en kompakt inventarliste over Grunnloven (bokmål) fra en lagret Lovdata-side.

Bare struktur og metadata skrives ut: kapitler, paragraf-ID-er, ledd- og
listepunkttall, opphevelser og en SHA-256 per paragraf. Lovteksten selv
videreformidles ikke.

Bruk:
    python -I lag_grunnlovsinventar.py KILDE.html [--ut grunnloven_inventar.json]
    python -I lag_grunnlovsinventar.py KILDE.html --sjekk   # sammenlign med lagret fil

Kun standardbiblioteket.
"""
import argparse
import hashlib
import html
import json
import os
import re
import sys
from datetime import datetime, timezone

SKJEMAVERSJON = 1
STANDARD_UT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "grunnloven_inventar.json")

RE_KAPITTEL = re.compile(
    r'<div data-level="(\d+)" data-id="(KAPITTEL_[^"]+)"[^>]*class="morTag_b kapittel"[^>]*>\s*<h2[^>]*>(.*?)</h2>',
    re.S,
)
RE_PARAGRAF = re.compile(r'<div data-id="(PARAGRAF_[^"]+)" class="morTag_pz paragraf"[^>]*>', re.S)
RE_PARAGRAFVERDI = re.compile(r'<span class=" paragrafValue ">(.*?)</span>', re.S)
RE_FOTNOTE = re.compile(r'<table class="textList fotnote avsnitt liste".*?</table>', re.S)
RE_DEL = re.compile(r'<a class="share-paragraf".*', re.S)
RE_LEDD = re.compile(r'<p data-uid="\d+" class="morTag_a avsnitt">(.*?)</p>', re.S)
RE_OPPHEVET = re.compile(r'<p data-uid="\d+" class="morTag_am[^"]*">(.*?)</p>', re.S)
RE_LISTEPUNKT = re.compile(r'<table data-level="(\d+)" class="morTag_n[^"]*listeItem')
RE_INDEKS = re.compile(r'data-target="(KAPITTEL_\d+)"[^>]*>([^<]*?)\(§§ ([\dA-Za-z ]+?) - ([\dA-Za-z ]+?)\)</a>')
RE_TAGG = re.compile(r"<[^>]+>")
RE_FLYTTET = re.compile(r"(?:står nå i|flyttet til) (§ \d+(?: [a-z])?)\b")


def ren_tekst(fragment):
    """Fjerner tagger, dekoder entiteter og normaliserer mellomrom."""
    return re.sub(r"\s+", " ", html.unescape(RE_TAGG.sub("", fragment))).strip()


def metafelt(kilde, felt):
    m = re.search(r'id="metaField_%s">(.*?)</td>' % felt, kilde, re.S)
    return ren_tekst(m.group(1)) if m else None


def sorteringsnokkel(paragraf_id):
    m = re.fullmatch(r"(\d+)(?: ([a-z]))?", paragraf_id)
    return (int(m.group(1)), m.group(2) or "")


def les_inventar(sti):
    with open(sti, "rb") as f:
        raadata = f.read()
    kilde = raadata.decode("utf-8")

    tittel = re.search(r'<td class="metaTitleText"><h1>(.*?)</h1>', kilde, re.S)
    kropp_start = kilde.find('<div id="documentBody">')
    if kropp_start < 0:
        raise SystemExit("Fant ikke documentBody i kilden.")
    kropp = kilde[kropp_start:]
    innledning = [ren_tekst(t) for t in re.findall(r'<p data-uid="\d+" class="morTag_z center avsnitt">(.*?)</p>', kropp, re.S)]

    # Kapitler og paragrafer i dokumentrekkefølge.
    hendelser = [(m.start(), "kapittel", m) for m in RE_KAPITTEL.finditer(kropp)]
    hendelser += [(m.start(), "paragraf", m) for m in RE_PARAGRAF.finditer(kropp)]
    hendelser.sort(key=lambda h: h[0])

    kapitler, paragrafer = [], []
    gjeldende_kapittel = None
    for nr, (pos, art, m) in enumerate(hendelser):
        if art == "kapittel":
            overskrift = ren_tekst(m.group(3))
            bokstav, _, navn = overskrift.partition(". ")
            gjeldende_kapittel = {
                "id": m.group(2),
                "bokstav": bokstav,
                "tittel": navn,
                "paragrafer": [],
            }
            kapitler.append(gjeldende_kapittel)
            continue

        slutt = hendelser[nr + 1][0] if nr + 1 < len(hendelser) else len(kropp)
        blokk = kropp[m.end():slutt]
        verdi = RE_PARAGRAFVERDI.search(blokk)
        pid = ren_tekst(verdi.group(1)).removeprefix("§").strip().rstrip(".")
        innhold = RE_DEL.sub("", RE_FOTNOTE.sub("", blokk[verdi.end():]))
        fotnoter = [ren_tekst(t) for t in RE_FOTNOTE.findall(blokk)]

        ledd = [ren_tekst(t) for t in RE_LEDD.findall(innhold)]
        listepunkter = len(RE_LISTEPUNKT.findall(innhold))
        opphevet_merknad = [ren_tekst(t) for t in RE_OPPHEVET.findall(innhold)]
        normalisert = ren_tekst(innhold)

        # gjeldende = har ledd; opphevet = bare opphevelsesmerknad;
        # tom = verken tekst eller merknad (innholdet er flyttet, jf. fotnoten).
        status = "gjeldende" if ledd else ("opphevet" if opphevet_merknad else "tom")
        flyttet = RE_FLYTTET.search(" ".join(opphevet_merknad + fotnoter)) if status != "gjeldende" else None
        paragraf = {
            "id": pid,
            "anker": m.group(1),
            "kapittel": gjeldende_kapittel["bokstav"] if gjeldende_kapittel else None,
            "status": status,
            "ledd": len(ledd),
            "listepunkter": listepunkter,
            "fotnoter": len(fotnoter),
            "tekst_sha256": hashlib.sha256(normalisert.encode("utf-8")).hexdigest(),
        }
        if opphevet_merknad:
            # Kort hjemmelsmerknad, ikke lovtekst, f.eks. «(Opphevet ved vedtak 18 nov 1905.)»
            paragraf["opphevet_merknad"] = " ".join(opphevet_merknad)
        if flyttet:
            paragraf["innhold_flyttet_til"] = flyttet.group(1)
        paragrafer.append(paragraf)
        if gjeldende_kapittel:
            gjeldende_kapittel["paragrafer"].append(pid)

    indeks = {m.group(1): (m.group(3).strip(), m.group(4).strip()) for m in RE_INDEKS.finditer(kilde)}
    for k in kapitler:
        k["antall"] = len(k["paragrafer"])
        k["fra"], k["til"] = k["paragrafer"][0], k["paragrafer"][-1]
        k["indeks_fra_til"] = list(indeks.get(k["id"], (None, None)))

    hentet = datetime.fromtimestamp(os.path.getmtime(sti), tz=timezone.utc)
    kildemeta = {
        "utgiver": "Lovdata",
        "url": "https://lovdata.no/dokument/NL/lov/1814-05-17",
        "eli": metafelt(kilde, "europeanLegalIdentifier"),
        "tittel": ren_tekst(tittel.group(1)) if tittel else None,
        "korttittel": metafelt(kilde, "korttittel"),
        "maalform": "bokmål",
        "dato": metafelt(kilde, "dato"),
        "departement": metafelt(kilde, "departement"),
        "sist_endret": metafelt(kilde, "endret"),
        "rettet": metafelt(kilde, "rettet"),
        "versjonsmerknad": innledning,
        "filnavn": os.path.basename(sti),
        "bytes": len(raadata),
        "sha256": hashlib.sha256(raadata).hexdigest(),
        "hentet_utc": hentet.strftime("%Y-%m-%dT%H:%M:%SZ"),
    }

    opphevede = [p["id"] for p in paragrafer if p["status"] == "opphevet"]
    tomme = [p["id"] for p in paragrafer if p["status"] == "tom"]
    return {
        "skjemaversjon": SKJEMAVERSJON,
        "kilde": kildemeta,
        "sammendrag": {
            "kapitler": len(kapitler),
            "paragrafer": len(paragrafer),
            "gjeldende_paragrafer": len(paragrafer) - len(opphevede) - len(tomme),
            "opphevede_paragrafer": len(opphevede),
            "tomme_paragrafer": len(tomme),
            "ledd_totalt": sum(p["ledd"] for p in paragrafer),
            "listepunkter_totalt": sum(p["listepunkter"] for p in paragrafer),
            "bokstavparagrafer": [p["id"] for p in paragrafer if not p["id"].isdigit()],
            "opphevede": opphevede,
            "tomme": tomme,
        },
        "kapitler": kapitler,
        "paragrafer": paragrafer,
    }


def kontroller(inv):
    """Fullstendighetskontroller. Returnerer liste med feil (tom = alt i orden)."""
    feil = []
    p = inv["paragrafer"]
    ids = [x["id"] for x in p]
    if len(set(ids)) != len(ids):
        feil.append("duplikate paragraf-ID-er")
    if ids != sorted(ids, key=sorteringsnokkel):
        feil.append("paragrafene står ikke i stigende rekkefølge")
    tall = sorted({sorteringsnokkel(i)[0] for i in ids})
    mangler = sorted(set(range(1, tall[-1] + 1)) - set(tall))
    if mangler:
        feil.append("manglende paragrafnummer: %s" % mangler)
    if "120 a" not in ids:
        feil.append("§ 120 a mangler")
    for x in p:
        if x["kapittel"] is None:
            feil.append("§ %s står utenfor kapittel" % x["id"])
        if x["status"] != "gjeldende" and (x["ledd"] or x["listepunkter"]):
            feil.append("§ %s har status %s men har innhold" % (x["id"], x["status"]))
        if x["status"] == "tom" and "innhold_flyttet_til" not in x:
            feil.append("§ %s er tom uten kjent flytting" % x["id"])
    for k in inv["kapitler"]:
        if [k["fra"], k["til"]] != k["indeks_fra_til"]:
            feil.append("kapittel %s: %s–%s stemmer ikke med Lovdatas oversikt %s" % (k["bokstav"], k["fra"], k["til"], k["indeks_fra_til"]))
    if sum(k["antall"] for k in inv["kapitler"]) != len(p):
        feil.append("kapitlenes paragrafantall summerer ikke til totalen")
    return feil


def skriv(inv, sti):
    with open(sti, "w", encoding="utf-8", newline="\n") as f:
        json.dump(inv, f, ensure_ascii=False, indent=1)
        f.write("\n")


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("kilde", help="lagret HTML fra lovdata.no/dokument/NL/lov/1814-05-17")
    ap.add_argument("--ut", default=STANDARD_UT, help="JSON-fil som skrives (standard: %(default)s)")
    ap.add_argument("--sjekk", action="store_true", help="skriv ikke; feil hvis --ut avviker fra ny generering (hentet_utc ignoreres)")
    a = ap.parse_args()

    inv = les_inventar(a.kilde)
    feil = kontroller(inv)
    for f in feil:
        print("FEIL:", f, file=sys.stderr)

    s = inv["sammendrag"]
    print("%d kapitler, %d paragrafer (%d gjeldende, %d opphevet, %d tomme), %d ledd, %d listepunkter; sha256 %s"
          % (s["kapitler"], s["paragrafer"], s["gjeldende_paragrafer"], s["opphevede_paragrafer"], s["tomme_paragrafer"],
             s["ledd_totalt"], s["listepunkter_totalt"], inv["kilde"]["sha256"][:16]))

    if a.sjekk:
        with open(a.ut, encoding="utf-8") as f:
            lagret = json.load(f)
        for d in (lagret, inv):
            d["kilde"].pop("hentet_utc", None)
        if lagret != inv:
            print("AVVIK: %s samsvarer ikke med kilden." % a.ut, file=sys.stderr)
            return 1
        print("OK: %s samsvarer med kilden." % a.ut)
    elif not feil:
        skriv(inv, a.ut)
        print("Skrev", a.ut)
    return 1 if feil else 0


if __name__ == "__main__":
    sys.exit(main())
