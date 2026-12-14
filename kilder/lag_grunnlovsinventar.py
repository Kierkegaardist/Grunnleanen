#!/usr/bin/env python3
"""Lager en kompakt inventarliste over Grunnloven (bokmål) fra en lagret Lovdata-side.

Bare struktur og metadata skrives ut: kapitler, paragraf-ID-er, ledd- og
listepunkttall, opphevelser og en SHA-256 per paragraf, ledd-punktum og
listepunkt. Lovteksten selv videreformidles ikke.

Hvert punktum i en gjeldende paragraf får dekningsfeltene sine fra
punktum_dekning.json (nøkkel «<paragraf>:<ledd>:<punktum>»): status
(modellert, lov eller standard), en kort beskrivelse og henvisninger til
Lean-navn eller TOLKNINGER.md.

Bruk:
    python -I lag_grunnlovsinventar.py KILDE.html [--ut grunnloven_inventar.json] [--dekning punktum_dekning.json]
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

SKJEMAVERSJON = 2
HER = os.path.dirname(os.path.abspath(__file__))
STANDARD_UT = os.path.join(HER, "grunnloven_inventar.json")
STANDARD_DEKNING = os.path.join(HER, "punktum_dekning.json")
ROT = os.path.dirname(HER)

# Dekningsstatuser per punktum, og feltene hver status krever.
STATUSER = ("modellert", "lov", "standard")
KRAV = {
    "modellert": ("modul", "definisjon", "teorem"),
    "lov": ("lov_grunnlag", "henvisning"),
    "standard": ("modul", "premiss", "henvisning"),
}
# Kjente felt i fast rekkefølge. Ukjente felt avvises, så skjemaet ikke glir.
DEKNINGSFELT = ("status", "beskrivelse", "modul", "definisjon", "teorem", "lov_grunnlag", "premiss", "henvisning")
# Så mange ord på rad fra lovteksten regnes som avskrift i en beskrivelse.
AVSKRIFT_ORD = 8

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
# Ledd og listepunkter i dokumentrekkefølge. Listepunkter hører til leddet foran.
RE_LEDD_ELLER_LISTE = re.compile(
    r'<p data-uid="\d+" class="morTag_a avsnitt">(?P<ledd>.*?)</p>'
    r'|<table data-level="\d+" class="morTag_n[^"]*listeItem[^>]*>(?P<liste>.*?)</table>',
    re.S,
)
RE_LISTENUMMER = re.compile(r'<td[^>]*listeitemNummer[^>]*>(.*?)</td>', re.S)
RE_INDEKS = re.compile(r'data-target="(KAPITTEL_\d+)"[^>]*>([^<]*?)\(§§ ([\dA-Za-z ]+?) - ([\dA-Za-z ]+?)\)</a>')
RE_TAGG = re.compile(r"<[^>]+>")
RE_FLYTTET = re.compile(r"(?:står nå i|flyttet til) (§ \d+(?: [a-z])?)\b")


def ren_tekst(fragment):
    """Fjerner tagger, dekoder entiteter og normaliserer mellomrom."""
    return re.sub(r"\s+", " ", html.unescape(RE_TAGG.sub("", fragment))).strip()


def sha(tekst):
    return hashlib.sha256(tekst.encode("utf-8")).hexdigest()


def del_punktum(tekst):
    """Deler et ledd i punktum.

    Skiller etter «.», «!» eller «?» (eventuelt fulgt av »), når det kommer et
    mellomrom og så stor bokstav eller «. Aldri inne i et sitat «…», slik at
    eden i § 9 forblir ett punktum.
    """
    deler, start, dybde, i, n = [], 0, 0, 0, len(tekst)
    while i < n:
        c = tekst[i]
        if c == "«":
            dybde += 1
        elif c == "»":
            dybde = max(0, dybde - 1)
        if c in ".!?":
            slutt = i + 1
            if slutt < n and tekst[slutt] == "»":
                slutt += 1
            # Et avsluttende » lukker sitatet før vi vurderer skillet.
            dybde_etter = max(0, dybde - (slutt - i - 1))
            if (dybde_etter == 0 and slutt + 1 < n and tekst[slutt] == " "
                    and (tekst[slutt + 1].isupper() or tekst[slutt + 1] == "«")):
                deler.append(tekst[start:slutt].strip())
                start = slutt + 1
                dybde = 0
                i = slutt + 1
                continue
        i += 1
    rest = tekst[start:].strip()
    if rest:
        deler.append(rest)
    return deler


def ledd_og_punktum(innhold):
    """Gir ledd med punktum. Et ledd med listepunkter får ett punktum per listepunkt."""
    ledd = []
    for m in RE_LEDD_ELLER_LISTE.finditer(innhold):
        if m.group("ledd") is not None:
            ledd.append({"tekst": ren_tekst(m.group("ledd")), "liste": []})
        elif ledd:
            nummer = RE_LISTENUMMER.search(m.group("liste"))
            bokstav = ren_tekst(nummer.group(1)).rstrip(".") if nummer else ""
            ledd[-1]["liste"].append((bokstav, ren_tekst(m.group("liste"))))
        else:
            raise SystemExit("Listepunkt uten ledd foran.")
    ut = []
    for nr, l in enumerate(ledd, 1):
        if l["liste"]:
            punktum = [{"nr": k, "bokstav": b, "tekst": l["tekst"] + " " + t}
                       for k, (b, t) in enumerate(l["liste"], 1)]
        else:
            punktum = [{"nr": k, "tekst": t} for k, t in enumerate(del_punktum(l["tekst"]), 1)]
        ut.append({"nr": nr, "listepunkter": len(l["liste"]), "punktum": punktum})
    return ut


def metafelt(kilde, felt):
    m = re.search(r'id="metaField_%s">(.*?)</td>' % felt, kilde, re.S)
    return ren_tekst(m.group(1)) if m else None


def sorteringsnokkel(paragraf_id):
    m = re.fullmatch(r"(\d+)(?: ([a-z]))?", paragraf_id)
    return (int(m.group(1)), m.group(2) or "")


def les_inventar_fra_bytes(raadata, filnavn="grunnloven_lovdata.html", hentet=None):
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
        if not verdi:
            raise SystemExit("Fant ikke paragrafValue i blokk for %s." % m.group(1))
        pid = ren_tekst(verdi.group(1)).removeprefix("§").strip().rstrip(".")
        innhold = RE_DEL.sub("", RE_FOTNOTE.sub("", blokk[verdi.end():]))
        fotnoter = [ren_tekst(t) for t in RE_FOTNOTE.findall(blokk)]

        ledd = [ren_tekst(t) for t in RE_LEDD.findall(innhold)]
        listepunkter = len(RE_LISTEPUNKT.findall(innhold))
        opphevet_merknad = [ren_tekst(t) for t in RE_OPPHEVET.findall(innhold)]
        normalisert = ren_tekst(innhold)
        leddliste = ledd_og_punktum(innhold) if ledd else []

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
        if status == "gjeldende":
            # Midlertidig med tekst; flett_dekning erstatter teksten med kontrollsum og dekning.
            paragraf["ledd_liste"] = leddliste
        paragrafer.append(paragraf)
        if gjeldende_kapittel:
            gjeldende_kapittel["paragrafer"].append(pid)

    indeks = {m.group(1): (m.group(3).strip(), m.group(4).strip()) for m in RE_INDEKS.finditer(kilde)}
    for k in kapitler:
        k["antall"] = len(k["paragrafer"])
        if k["paragrafer"]:
            k["fra"], k["til"] = k["paragrafer"][0], k["paragrafer"][-1]
        else:
            k["fra"], k["til"] = None, None
        k["indeks_fra_til"] = list(indeks.get(k["id"], (None, None)))

    if hentet is None:
        hentet = datetime.now(tz=timezone.utc)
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
        "filnavn": filnavn,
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


def les_inventar(sti):
    with open(sti, "rb") as f:
        raadata = f.read()
    hentet = datetime.fromtimestamp(os.path.getmtime(sti), tz=timezone.utc)
    return les_inventar_fra_bytes(raadata, filnavn=os.path.basename(sti), hentet=hentet)


def punktumnokkel(pid, ledd_nr, punktum_nr):
    return "%s:%d:%d" % (pid, ledd_nr, punktum_nr)


def les_dekning(sti):
    try:
        with open(sti, encoding="utf-8") as f:
            dekning = json.load(f)
    except FileNotFoundError:
        raise SystemExit("Fant ikke punktumdekningen %s. Den lages ved å slå sammen punktum_*.json." % sti)
    if not isinstance(dekning, dict):
        raise SystemExit("%s må være et JSON-objekt med nøkler «paragraf:ledd:punktum»." % sti)
    return dekning


def ordrekker(tekst, lengde):
    ord_ = re.findall(r"\w+", tekst.lower())
    return {" ".join(ord_[i:i + lengde]) for i in range(len(ord_) - lengde + 1)}


def kontroller_post(nokkel, post):
    """Kontrollerer én dekningspost. Returnerer liste med feil."""
    feil = []
    if not isinstance(post, dict):
        return ["%s: posten er ikke et objekt" % nokkel]
    ukjente = sorted(set(post) - set(DEKNINGSFELT))
    if ukjente:
        feil.append("%s: ukjente felt %s" % (nokkel, ", ".join(ukjente)))
    status = post.get("status")
    if status not in STATUSER:
        return feil + ["%s: ugyldig eller manglende status %r" % (nokkel, status)]
    for felt in ("beskrivelse",) + KRAV[status]:
        if not isinstance(post.get(felt), str) or not post[felt].strip():
            feil.append("%s: status %s krever ikke-tomt felt «%s»" % (nokkel, status, felt))
    for felt in DEKNINGSFELT[1:]:
        if felt in post and not isinstance(post[felt], str):
            feil.append("%s: feltet «%s» må være tekst" % (nokkel, felt))
    modul = post.get("modul")
    if isinstance(modul, str) and modul:
        if not re.fullmatch(r"\w+", modul):
            feil.append("%s: modulnavnet %r er ikke et filnavn under Grunnloven/" % (nokkel, modul))
        elif not os.path.isfile(os.path.join(ROT, "Grunnloven", modul + ".lean")):
            feil.append("%s: Grunnloven/%s.lean finnes ikke" % (nokkel, modul))
    for felt in ("definisjon", "teorem", "premiss"):
        navn = post.get(felt)
        if isinstance(navn, str) and navn and not navn.startswith("Grunnloven."):
            feil.append("%s: %s %r ligger ikke i Grunnloven-navnerommet" % (nokkel, felt, navn))
    henvisning = post.get("henvisning")
    if isinstance(henvisning, str) and henvisning:
        fil, _, anker = henvisning.partition("#")
        if fil != "TOLKNINGER.md" or not anker.strip():
            feil.append("%s: henvisningen %r må ha formen TOLKNINGER.md#anker" % (nokkel, henvisning))
    return feil


def flett_dekning(inv, dekning):
    """Fletter dekningen inn i hvert punktum og erstatter teksten med en kontrollsum.

    Returnerer liste med feil. Teksten brukes bare til å sjekke at ingen
    beskrivelse er avskrift av lovteksten, og skrives aldri ut.
    """
    feil, sett = [], set()
    telling = {st: 0 for st in STATUSER}
    for p in inv["paragrafer"]:
        for ledd in p.get("ledd_liste", []):
            for pkt in ledd["punktum"]:
                tekst = pkt.pop("tekst")
                pkt["tekst_sha256"] = sha(tekst)
                nokkel = punktumnokkel(p["id"], ledd["nr"], pkt["nr"])
                sett.add(nokkel)
                post = dekning.get(nokkel)
                if post is None:
                    feil.append("%s mangler i punktumdekningen" % nokkel)
                    continue
                postfeil = kontroller_post(nokkel, post)
                feil += postfeil
                if postfeil:
                    continue
                if ordrekker(post["beskrivelse"], AVSKRIFT_ORD) & ordrekker(tekst, AVSKRIFT_ORD):
                    feil.append("%s: beskrivelsen gjengir minst %d ord på rad fra lovteksten" % (nokkel, AVSKRIFT_ORD))
                for felt in DEKNINGSFELT:
                    if felt in post:
                        pkt[felt] = post[felt]
                telling[post["status"]] += 1
    for nokkel in sorted(set(dekning) - sett):
        feil.append("%s i punktumdekningen svarer ikke til noe punktum i kilden" % nokkel)
    gammel = inv["sammendrag"]
    ny = {}
    for k, v in gammel.items():
        ny[k] = v
        if k == "listepunkter_totalt":
            ny["punktum_totalt"] = len(sett)
            ny["punktum_modellert"] = telling["modellert"]
            ny["punktum_lov"] = telling["lov"]
            ny["punktum_standard"] = telling["standard"]
    inv["sammendrag"] = ny
    return feil


def kontroller(inv, dekning=None):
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

    # Ledd og punktum.
    s = inv["sammendrag"]
    telling = {st: 0 for st in STATUSER}
    nokler = []
    for x in p:
        liste = x.get("ledd_liste")
        if x["status"] != "gjeldende":
            if liste is not None:
                feil.append("§ %s har status %s men har ledd_liste" % (x["id"], x["status"]))
            continue
        if not liste or len(liste) != x["ledd"]:
            feil.append("§ %s: ledd_liste har %d ledd, forventet %d" % (x["id"], len(liste or []), x["ledd"]))
            continue
        if sum(l["listepunkter"] for l in liste) != x["listepunkter"]:
            feil.append("§ %s: listepunktene i leddene summerer ikke til %d" % (x["id"], x["listepunkter"]))
        for forventet, l in enumerate(liste, 1):
            if l["nr"] != forventet:
                feil.append("§ %s: leddnummer %s står på plass %d" % (x["id"], l["nr"], forventet))
            if not l["punktum"]:
                feil.append("§ %s %d. ledd har ingen punktum" % (x["id"], l["nr"]))
            if l["listepunkter"] and len(l["punktum"]) != l["listepunkter"]:
                feil.append("§ %s %d. ledd: ett punktum per listepunkt forventes" % (x["id"], l["nr"]))
            for k, pkt in enumerate(l["punktum"], 1):
                nokkel = punktumnokkel(x["id"], l["nr"], k)
                nokler.append(nokkel)
                if pkt["nr"] != k:
                    feil.append("%s: punktumnummer %s står på plass %d" % (nokkel, pkt["nr"], k))
                if bool(l["listepunkter"]) != ("bokstav" in pkt) or ("bokstav" in pkt and not re.fullmatch(r"[a-zæøå]", pkt["bokstav"])):
                    feil.append("%s: bokstav skal finnes nøyaktig for listepunkter" % nokkel)
                if not re.fullmatch(r"[0-9a-f]{64}", pkt.get("tekst_sha256", "")):
                    feil.append("%s: mangler tekst_sha256" % nokkel)
                postfeil = kontroller_post(nokkel, {f: pkt[f] for f in DEKNINGSFELT if f in pkt})
                feil += postfeil
                if not postfeil:
                    telling[pkt["status"]] += 1
    if len(set(nokler)) != len(nokler):
        feil.append("dupliserte punktumnøkler")
    if dekning is not None:
        for nokkel in sorted(set(dekning) - set(nokler)):
            feil.append("foreldreløs nøkkel %s i punktumdekningen" % nokkel)
        for nokkel in sorted(set(nokler) - set(dekning)):
            feil.append("punktum %s mangler i punktumdekningen" % nokkel)
    if s.get("punktum_totalt") != len(nokler):
        feil.append("punktum_totalt er %s, men kilden har %d punktum" % (s.get("punktum_totalt"), len(nokler)))
    for st in STATUSER:
        if s.get("punktum_" + st) != telling[st]:
            feil.append("punktum_%s er %s, men %d punktum har denne statusen" % (st, s.get("punktum_" + st), telling[st]))
    if sum(s.get("punktum_" + st, 0) for st in STATUSER) != s.get("punktum_totalt"):
        feil.append("statustallene summerer ikke til punktum_totalt")
    return feil


def skriv(inv, sti):
    with open(sti, "w", encoding="utf-8", newline="\n") as f:
        json.dump(inv, f, ensure_ascii=False, indent=1)
        f.write("\n")


def main():
    for strom in (sys.stdout, sys.stderr):
        strom.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("kilde", help="lagret HTML fra lovdata.no/dokument/NL/lov/1814-05-17")
    ap.add_argument("--ut", default=STANDARD_UT, help="JSON-fil som skrives (standard: %(default)s)")
    ap.add_argument("--dekning", default=STANDARD_DEKNING, help="punktumdekning som flettes inn (standard: %(default)s)")
    ap.add_argument("--sjekk", action="store_true", help="skriv ikke; feil hvis --ut avviker fra ny generering (hentet_utc ignoreres)")
    a = ap.parse_args()

    inv = les_inventar(a.kilde)
    dekning = les_dekning(a.dekning)
    feil = flett_dekning(inv, dekning)
    feil += kontroller(inv, dekning)
    for f in feil:
        print("FEIL:", f, file=sys.stderr)

    s = inv["sammendrag"]
    print("%d kapitler, %d paragrafer (%d gjeldende, %d opphevet, %d tomme), %d ledd, %d listepunkter; sha256 %s"
          % (s["kapitler"], s["paragrafer"], s["gjeldende_paragrafer"], s["opphevede_paragrafer"], s["tomme_paragrafer"],
             s["ledd_totalt"], s["listepunkter_totalt"], inv["kilde"]["sha256"][:16]))
    print("%d punktum: %d modellert, %d delegert til lov, %d åpen standard"
          % (s["punktum_totalt"], s["punktum_modellert"], s["punktum_lov"], s["punktum_standard"]))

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
