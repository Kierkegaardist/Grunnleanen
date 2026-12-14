#!/usr/bin/env python3
"""Overvåker om Lovdata har endret Grunnloven (bokmål) mot lagret inventar.

Henter https://lovdata.no/dokument/NL/lov/1814-05-17 (eller leser en lokal
HTML-fil med --fil for frakoblet testing), normaliserer og regner ut SHA-256
for hele dokumentet, hver paragraf og hvert punktum, og sammenligner med
kilder/grunnloven_inventar.json.

Ingen lovtekst fra Lovdata lagres, skrives ut eller logges: bare metadata,
paragraf-ID-er, punktumnøkler og SHA-256-kontrollsummer.

Avslutningskoder:
    0  Ingen endring i grunnlovstekst, struktur eller Lovdata-versjon
       (ren HTML-omslagsendring meldes, men feiler bare med --streng-html).
    1  Endring påvist i metadata, struktur, paragraf- eller punktumhash
       (eller i rå HTML-hash når --streng-html er satt).
    2  Teknisk feil (nettverksfeil, manglende fil, ugyldig JSON eller HTML).

Kun Python-standardbiblioteket (3.9+).
"""
import argparse
import importlib.util
import json
import os
import sys
import time
import urllib.error
import urllib.request

HER = os.path.dirname(os.path.abspath(__file__))
STANDARD_URL = "https://lovdata.no/dokument/NL/lov/1814-05-17"
STANDARD_INVENTAR = os.path.join(HER, "grunnloven_inventar.json")
BRUKERAGENT = "Grunnleanen-Lovdata-Overvaakning/1.0 (+https://github.com/Kierkegaardist/Grunnleanen)"

# Metadatafelt i kilde som regnes som reelle versjons- eller dokumentendringer.
METADATAFELT = (
    "sist_endret",
    "rettet",
    "versjonsmerknad",
    "dato",
    "tittel",
    "korttittel",
    "eli",
    "departement",
)

# Felt på paragrafnivå som overvåkes for endring.
PARAGRAFFELT = (
    ("status", "status"),
    ("kapittel", "kapittel"),
    ("ledd", "antall ledd"),
    ("listepunkter", "antall listepunkter"),
    ("fotnoter", "antall fotnoter"),
    ("tekst_sha256", "tekst_sha256"),
    ("opphevet_merknad", "opphevelsesmerknad"),
    ("innhold_flyttet_til", "flyttemerknad"),
)


def last_inventarmodul():
    """Laster kilder/lag_grunnlovsinventar.py selv under `python -I`."""
    sti = os.path.join(HER, "lag_grunnlovsinventar.py")
    spec = importlib.util.spec_from_file_location("lag_grunnlovsinventar", sti)
    if spec is None or spec.loader is None:
        raise RuntimeError("Kunne ikke laste %s" % sti)
    modul = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(modul)
    return modul


def hent_html_fra_nett(url, timeout=30, forsok=2):
    """Henter rå HTML-bytes fra Lovdata over HTTPS med enkel nyforsøk ved forbigående feil."""
    if not url.startswith("https://"):
        raise ValueError("Bare https://-adresser tillates for --url (fikk %r)." % url)
    siste_feil = None
    for nr in range(1, forsok + 1):
        req = urllib.request.Request(
            url,
            headers={
                "User-Agent": BRUKERAGENT,
                "Accept": "text/html,application/xhtml+xml;q=0.9,*/*;q=0.8",
                "Accept-Language": "nb-NO,nb;q=0.9,no;q=0.8",
            },
        )
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                status = getattr(resp, "status", 200)
                if status != 200:
                    raise RuntimeError("Uventet HTTP-status %s fra %s" % (status, url))
                return resp.read()
        except (urllib.error.HTTPError, urllib.error.URLError, TimeoutError, OSError) as feil:
            siste_feil = feil
            # Ikke prøv på nytt ved 4xx-feil (unntatt 429).
            if isinstance(feil, urllib.error.HTTPError) and 400 <= feil.code < 500 and feil.code != 429:
                break
            if nr < forsok:
                time.sleep(2)
    raise RuntimeError("Klarte ikke å hente %s: %s" % (url, siste_feil))


def hash_og_fjern_tekst(inv, inv_mod):
    """Erstatter all midlertidig punktumtekst med SHA-256 slik at ingen lovtekst beholdes."""
    for p in inv["paragrafer"]:
        for ledd in p.get("ledd_liste", []):
            for pkt in ledd.get("punktum", []):
                tekst = pkt.pop("tekst", None)
                if tekst is not None:
                    pkt["tekst_sha256"] = inv_mod.sha(tekst)
    return inv


def punktum_kart(paragraf, inv_mod):
    """Bygger oppslagskart {paragraf:ledd:punktum -> (tekst_sha256, bokstav)}."""
    kart = {}
    for ledd in paragraf.get("ledd_liste", []):
        for pkt in ledd.get("punktum", []):
            nokkel = inv_mod.punktumnokkel(paragraf["id"], ledd["nr"], pkt["nr"])
            kart[nokkel] = (pkt.get("tekst_sha256"), pkt.get("bokstav"))
    return kart


def sorter_paragraf_ider(ider, inv_mod):
    def nokkel(pid):
        try:
            return (0, inv_mod.sorteringsnokkel(pid))
        except Exception:
            return (1, pid)
    return sorted(ider, key=nokkel)


def sorter_punktum_nokler(nokler, inv_mod):
    def nokkel(k):
        deler = k.split(":")
        if len(deler) == 3 and deler[1].isdigit() and deler[2].isdigit():
            try:
                return (0, inv_mod.sorteringsnokkel(deler[0]), int(deler[1]), int(deler[2]))
            except Exception:
                pass
        return (1, k)
    return sorted(nokler, key=nokkel)


def sammenlign(lagret, fersk, inv_mod, streng_html=False, kildemerke=None):
    """Sammenligner lagret inventar med nyhentet/nylest Lovdata-struktur uten lovtekst."""
    k_lagret = lagret.get("kilde", {})
    k_fersk = fersk.get("kilde", {})
    html_sha256_lik = k_lagret.get("sha256") == k_fersk.get("sha256")

    metadata_endringer = []
    for felt in METADATAFELT:
        gammel = k_lagret.get(felt)
        ny = k_fersk.get(felt)
        if gammel != ny:
            metadata_endringer.append({"felt": felt, "lagret": gammel, "ny": ny})

    kap_lagret = {k["id"]: k for k in lagret.get("kapitler", [])}
    kap_fersk = {k["id"]: k for k in fersk.get("kapitler", [])}
    kapittel_endringer = []
    for kid in sorted(set(kap_lagret) | set(kap_fersk)):
        a, b = kap_lagret.get(kid), kap_fersk.get(kid)
        if a is None:
            kapittel_endringer.append({"id": kid, "art": "lagt_til", "bokstav": b.get("bokstav")})
        elif b is None:
            kapittel_endringer.append({"id": kid, "art": "fjernet", "bokstav": a.get("bokstav")})
        else:
            felter = [f for f in ("bokstav", "tittel", "paragrafer") if a.get(f) != b.get(f)]
            if felter:
                kapittel_endringer.append({"id": kid, "art": "endret", "bokstav": b.get("bokstav"), "felt": felter})

    p_lagret = {p["id"]: p for p in lagret.get("paragrafer", [])}
    p_fersk = {p["id"]: p for p in fersk.get("paragrafer", [])}

    lagt_til = sorter_paragraf_ider(set(p_fersk) - set(p_lagret), inv_mod)
    fjernet = sorter_paragraf_ider(set(p_lagret) - set(p_fersk), inv_mod)

    endrede = []
    for pid in sorter_paragraf_ider(set(p_lagret) & set(p_fersk), inv_mod):
        a, b = p_lagret[pid], p_fersk[pid]
        grunner = []
        for felt, etikett in PARAGRAFFELT:
            if a.get(felt) != b.get(felt):
                grunner.append(etikett)
        ka = punktum_kart(a, inv_mod)
        kb = punktum_kart(b, inv_mod)
        pkt_lagt_til = sorter_punktum_nokler(set(kb) - set(ka), inv_mod)
        pkt_fjernet = sorter_punktum_nokler(set(ka) - set(kb), inv_mod)
        pkt_endret = sorter_punktum_nokler([k for k in (set(ka) & set(kb)) if ka[k] != kb[k]], inv_mod)
        if (pkt_lagt_til or pkt_fjernet or pkt_endret) and "punktum" not in grunner:
            grunner.append("punktum")
        if grunner:
            endrede.append({
                "id": pid,
                "anker": b.get("anker") or a.get("anker"),
                "kapittel": b.get("kapittel"),
                "grunner": grunner,
                "lagret_sha256": a.get("tekst_sha256"),
                "ny_sha256": b.get("tekst_sha256"),
                "endrede_punktum": pkt_endret,
                "lagt_til_punktum": pkt_lagt_til,
                "fjernet_punktum": pkt_fjernet,
            })

    innhold_endret = bool(metadata_endringer or kapittel_endringer or lagt_til or fjernet or endrede)
    endret = innhold_endret or (streng_html and not html_sha256_lik)

    return {
        "endret": endret,
        "innhold_endret": innhold_endret,
        "html_sha256_lik": html_sha256_lik,
        "streng_html": streng_html,
        "kilde": {
            "kilde": kildemerke or k_lagret.get("url") or STANDARD_URL,
            "lagret_sist_endret": k_lagret.get("sist_endret"),
            "ny_sist_endret": k_fersk.get("sist_endret"),
            "lagret_sha256": k_lagret.get("sha256"),
            "ny_sha256": k_fersk.get("sha256"),
            "lagret_paragrafer": len(p_lagret),
            "ny_paragrafer": len(p_fersk),
            "sjekket_utc": k_fersk.get("hentet_utc"),
        },
        "metadata_endringer": metadata_endringer,
        "kapittel_endringer": kapittel_endringer,
        "lagt_til_paragrafer": lagt_til,
        "fjernet_paragrafer": fjernet,
        "endrede_paragrafer": endrede,
    }


def formater_tekst(rapport):
    k = rapport["kilde"]
    linjer = []
    if rapport["innhold_endret"]:
        linjer.append("ENDRING PÅVIST hos Lovdata mot kilder/grunnloven_inventar.json.")
    elif not rapport["html_sha256_lik"] and rapport["streng_html"]:
        linjer.append("ENDRING PÅVIST (--streng-html): Rå HTML-SHA-256 avviker fra lagret inventar.")
    elif not rapport["html_sha256_lik"]:
        linjer.append("OK (merknad): Rå HTML-omslag er endret på Lovdata, men ingen endring i versjonsmetadata, paragrafer eller punktum.")
    else:
        linjer.append("OK: Ingen endring på Lovdata mot kilder/grunnloven_inventar.json.")

    linjer.append("  Lagret sist_endret: %s" % (k["lagret_sist_endret"] or "(ukjent)"))
    linjer.append("  Ny sist_endret:     %s" % (k["ny_sist_endret"] or "(ukjent)"))
    linjer.append("  Rå HTML SHA-256:    lagret=%s ny=%s (%s)" % (
        (k["lagret_sha256"] or "")[:16],
        (k["ny_sha256"] or "")[:16],
        "lik" if rapport["html_sha256_lik"] else "ulik",
    ))
    linjer.append("  Paragrafer:         lagret=%d ny=%d" % (k["lagret_paragrafer"], k["ny_paragrafer"]))

    if rapport["metadata_endringer"]:
        linjer.append("Endrede metadatafelt (%d):" % len(rapport["metadata_endringer"]))
        for m in rapport["metadata_endringer"]:
            linjer.append("  - %s: %r -> %r" % (m["felt"], m["lagret"], m["ny"]))

    if rapport["kapittel_endringer"]:
        linjer.append("Endrede kapitler (%d):" % len(rapport["kapittel_endringer"]))
        for kap in rapport["kapittel_endringer"]:
            ekstra = " (%s)" % ", ".join(kap["felt"]) if "felt" in kap else ""
            linjer.append("  - %s (%s): %s%s" % (kap["id"], kap.get("bokstav") or "?", kap["art"], ekstra))

    if rapport["lagt_til_paragrafer"]:
        linjer.append("Lagt til paragrafer (%d): %s" % (
            len(rapport["lagt_til_paragrafer"]),
            ", ".join("§ " + pid for pid in rapport["lagt_til_paragrafer"]),
        ))
    if rapport["fjernet_paragrafer"]:
        linjer.append("Fjernet paragrafer (%d): %s" % (
            len(rapport["fjernet_paragrafer"]),
            ", ".join("§ " + pid for pid in rapport["fjernet_paragrafer"]),
        ))
    if rapport["endrede_paragrafer"]:
        linjer.append("Endrede paragrafer (%d):" % len(rapport["endrede_paragrafer"]))
        for p in rapport["endrede_paragrafer"]:
            detaljer = []
            if p["endrede_punktum"]:
                detaljer.append("endret punktum: " + ", ".join(p["endrede_punktum"]))
            if p["lagt_til_punktum"]:
                detaljer.append("lagt til punktum: " + ", ".join(p["lagt_til_punktum"]))
            if p["fjernet_punktum"]:
                detaljer.append("fjernet punktum: " + ", ".join(p["fjernet_punktum"]))
            hale = (" [" + "; ".join(detaljer) + "]") if detaljer else ""
            linjer.append("  - § %s (%s)%s" % (p["id"], ", ".join(p["grunner"]), hale))
    return "\n".join(linjer)


def formater_markdown(rapport):
    k = rapport["kilde"]
    linjer = ["## Lovdata-overvåkning: Grunnloven (`lov/1814-05-17`)", ""]
    if rapport["innhold_endret"]:
        linjer.append("**Status:** Endring påvist mot `kilder/grunnloven_inventar.json`.")
    elif not rapport["html_sha256_lik"] and rapport["streng_html"]:
        linjer.append("**Status:** Rå HTML-kontrollsum avviker (`--streng-html`).")
    elif not rapport["html_sha256_lik"]:
        linjer.append("**Status:** Ingen endring i grunnlovstekst, struktur eller versjonsmetadata (bare rå HTML-omslag endret).")
    else:
        linjer.append("**Status:** Ingen endring påvist — kilden samsvarer med lagret inventar.")
    linjer.append("")
    linjer.append("| Felt | Lagret i inventaret | Siste kontroll |")
    linjer.append("| --- | --- | --- |")
    linjer.append("| Sist endret | `%s` | `%s` |" % (k["lagret_sist_endret"] or "–", k["ny_sist_endret"] or "–"))
    linjer.append("| Paragrafer | %d | %d |" % (k["lagret_paragrafer"], k["ny_paragrafer"]))
    linjer.append("| Rå HTML SHA-256 | `%s…` | `%s…` (%s) |" % (
        (k["lagret_sha256"] or "")[:16],
        (k["ny_sha256"] or "")[:16],
        "lik" if rapport["html_sha256_lik"] else "ulik",
    ))
    linjer.append("| Kontrollert (UTC) | – | `%s` |" % (k["sjekket_utc"] or "–"))
    linjer.append("")

    if rapport["metadata_endringer"]:
        linjer.append("### Endrede versjons- og metadatafelt")
        linjer.append("")
        for m in rapport["metadata_endringer"]:
            linjer.append("- `%s`: `%s` → `%s`" % (m["felt"], m["lagret"], m["ny"]))
        linjer.append("")

    if rapport["kapittel_endringer"]:
        linjer.append("### Endrede kapitler")
        linjer.append("")
        for kap in rapport["kapittel_endringer"]:
            ekstra = " (%s)" % ", ".join(kap["felt"]) if "felt" in kap else ""
            linjer.append("- `%s` (kapittel %s): %s%s" % (kap["id"], kap.get("bokstav") or "?", kap["art"], ekstra))
        linjer.append("")

    if rapport["lagt_til_paragrafer"]:
        linjer.append("### Lagt til paragrafer")
        linjer.append("")
        linjer.append(", ".join("`§ %s`" % pid for pid in rapport["lagt_til_paragrafer"]))
        linjer.append("")

    if rapport["fjernet_paragrafer"]:
        linjer.append("### Fjernet paragrafer")
        linjer.append("")
        linjer.append(", ".join("`§ %s`" % pid for pid in rapport["fjernet_paragrafer"]))
        linjer.append("")

    if rapport["endrede_paragrafer"]:
        linjer.append("### Endrede paragrafer og punktum")
        linjer.append("")
        linjer.append("| Paragraf | Årsak | Punktum |")
        linjer.append("| --- | --- | --- |")
        for p in rapport["endrede_paragrafer"]:
            pkt_deler = []
            if p["endrede_punktum"]:
                pkt_deler.append("endret: " + ", ".join("`" + x + "`" for x in p["endrede_punktum"]))
            if p["lagt_til_punktum"]:
                pkt_deler.append("lagt til: " + ", ".join("`" + x + "`" for x in p["lagt_til_punktum"]))
            if p["fjernet_punktum"]:
                pkt_deler.append("fjernet: " + ", ".join("`" + x + "`" for x in p["fjernet_punktum"]))
            linjer.append("| `§ %s` | %s | %s |" % (
                p["id"],
                ", ".join(p["grunner"]),
                "; ".join(pkt_deler) if pkt_deler else "–",
            ))
        linjer.append("")

    if rapport["endret"]:
        linjer.append("### Videre oppfølging")
        linjer.append("")
        linjer.append("Ingen lovtekst fra Lovdata lagres av denne arbeidsflyten. Oppdater inventaret lokalt ved å hente kilden til en midlertidig fil og kjøre:")
        linjer.append("")
        linjer.append("```powershell")
        linjer.append("python -I kilder/lag_grunnlovsinventar.py kilder/grunnloven_lovdata.html")
        linjer.append("python -I kilder/lag_oversikt.py")
        linjer.append("node tester/kontroller.cjs")
        linjer.append("```")
        linjer.append("")

    return "\n".join(linjer)


def main():
    for strom in (sys.stdout, sys.stderr):
        if hasattr(strom, "reconfigure"):
            strom.reconfigure(encoding="utf-8")

    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--fil", help="lokal HTML-fil å kontrollere i stedet for å hente fra Lovdata (frakoblet modus)")
    ap.add_argument("--url", default=STANDARD_URL, help="Lovdata-adresse (standard: %(default)s)")
    ap.add_argument("--inventar", default=STANDARD_INVENTAR, help="lagret grunnlovsinventar (standard: %(default)s)")
    ap.add_argument("--timeout", type=int, default=30, help="tidsavbrudd i sekunder ved henting (standard: %(default)s)")
    ap.add_argument("--streng-html", action="store_true", help="feil også dersom bare rå HTML-SHA-256 avviker")
    ap.add_argument("--json", action="store_true", help="skriv strukturert JSON-rapport til stdout (uten lovtekst)")
    ap.add_argument("--oppsummering", help="skriv Markdown-oppsummering til angitt fil (f.eks. $GITHUB_STEP_SUMMARY)")
    a = ap.parse_args()

    try:
        inv_mod = last_inventarmodul()
        with open(a.inventar, encoding="utf-8") as f:
            lagret = json.load(f)
        if not isinstance(lagret, dict) or "paragrafer" not in lagret or "kilde" not in lagret:
            raise ValueError("Ugyldig struktur i %s" % a.inventar)

        if a.fil:
            with open(a.fil, "rb") as f:
                raadata = f.read()
            filnavn = os.path.basename(a.fil)
            kildemerke = "lokal fil: " + filnavn
        else:
            raadata = hent_html_fra_nett(a.url, timeout=a.timeout)
            filnavn = "grunnloven_lovdata.html"
            kildemerke = a.url

        fersk = inv_mod.les_inventar_fra_bytes(raadata, filnavn=filnavn)
        hash_og_fjern_tekst(fersk, inv_mod)
        if not fersk["paragrafer"] or not fersk["kapitler"]:
            raise RuntimeError("Kilden inneholdt ingen kapitler eller paragrafer — avbryter for å unngå falskt varsel.")

        rapport = sammenlign(lagret, fersk, inv_mod, streng_html=a.streng_html, kildemerke=kildemerke)

        if a.oppsummering:
            with open(a.oppsummering, "a", encoding="utf-8", newline="\n") as f:
                f.write(formater_markdown(rapport))
                f.write("\n")

        if a.json:
            print(json.dumps(rapport, ensure_ascii=False, indent=1))
        else:
            print(formater_tekst(rapport))
    except (SystemExit, Exception) as feil:
        print("FEIL ved Lovdata-kontroll:", feil, file=sys.stderr)
        if a.oppsummering:
            try:
                with open(a.oppsummering, "a", encoding="utf-8", newline="\n") as f:
                    f.write("## Lovdata-overvåkning: teknisk feil\n\n")
                    f.write("Kontrollen kunne ikke fullføres (avslutningskode 2): `%s`\n\n" % str(feil).replace("`", "'"))
            except OSError:
                pass
        return 2

    return 1 if rapport["endret"] else 0


if __name__ == "__main__":
    sys.exit(main())
