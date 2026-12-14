#!/usr/bin/env python3
"""Bygg frakoblet kildeviser-data (nettside/lean-kilder.js og nettside/bevis-indeks.js)
fra kilder/lean_indeks.json og Lean-kildefilene i Grunnloven/*.lean.

Bruk:
    python -I kilder/lag_kildeviser.py --oppdater   # kjør tester/Dekning.lean og oppdater JSON + JS
    python -I kilder/lag_kildeviser.py              # bygg JS-filer fra kilder/lean_indeks.json
    python -I kilder/lag_kildeviser.py --sjekk      # kontroller at JSON og JS stemmer med kildefilene

Kun Python-standardbiblioteket (3.9+).
"""
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
from pathlib import Path

ROT = Path(__file__).resolve().parents[1]
INDEKS_JSON = ROT / "kilder" / "lean_indeks.json"
KILDER_JS = ROT / "nettside" / "lean-kilder.js"
BEVIS_INDEKS_JS = ROT / "nettside" / "bevis-indeks.js"
TOOLCHAIN = ROT / "lean-toolchain"

STANDARD_AKSIOMER = ["propext", "Classical.choice", "Quot.sound"]

# Interne / autogenererte Lean-hjelpenavn som ikke er brukerdefinerte deklarasjoner.
IGNORER_DELER = {
    "rec", "recOn", "casesOn", "noConfusion", "noConfusionType", "ctorIdx",
    "toCtorIdx", "elim", "below", "ibelow", "brecOn", "binductionOn",
    "ndrec", "ndrecOn", "inj", "injEq", "sizeOf_spec", "mk",
}


def les_versjon() -> str:
    if TOOLCHAIN.exists():
        t = TOOLCHAIN.read_text(encoding="utf-8").strip()
        m = re.search(r"v?(\d+\.\d+\.\d+)", t)
        if m:
            return m.group(1)
    return "4.36.0"


def modul_til_sti(modul: str) -> str:
    return modul.replace(".", "/") + ".lean"


def sha256_tekst(tekst: str) -> str:
    return hashlib.sha256(tekst.encode("utf-8")).hexdigest()


def les_lean_tekst(sti: Path) -> str:
    # Normaliser linjeskift til LF slik at linjenumre og kontrollsummer er plattformuavhengige.
    return sti.read_text(encoding="utf-8").replace("\r\n", "\n").replace("\r", "\n")


def er_intern_dekl(navn: str, linjetekst: str) -> bool:
    deler = navn.split(".")
    siste = deler[-1]
    if siste in IGNORER_DELER:
        return True
    if any(
        d.startswith("_") or d.startswith("match_") or d.startswith("proof_")
        or d.startswith("eq_") or d.endswith("_eq_1") or d.endswith("_eq_2")
        or d.endswith("_eq_3") or d.endswith("_eq_def") or d.endswith("_sunfold")
        or d.endswith("_unary")
        for d in deler
    ):
        return True
    if re.match(r"^inst[A-Z]", siste):
        return True
    # Utelukk feltprojeksjoner som bare står som «felt : Type» inne i en structure,
    # med mindre linjen starter en egen toppdeklarasjon.
    if not re.match(
        r"^\s*(?:@\[.*?\]\s*)*(?:(?:private|protected|noncomputable|partial|unsafe|scoped|local)\s+)*"
        r"(?:theorem|lemma|def|abbrev|structure|inductive|class|opaque|axiom)\b",
        linjetekst,
    ):
        return True
    return False


def trekk_ut_tittel(tekst: str, modul: str) -> str:
    m = re.search(r"/-[!]\s*#\s+([^\n]+)", tekst)
    if m:
        return m.group(1).strip()
    return modul.split(".")[-1]


def trekk_ut_dok(linjer: list[str], start: int, linje: int) -> str:
    if start >= linje or start < 1 or linje > len(linjer):
        return ""
    utdrag = "\n".join(linjer[start - 1 : linje - 1])
    m = re.search(r"/--(.*?)-/", utdrag, flags=re.S)
    if not m:
        return ""
    renset = [rad.strip() for rad in m.group(1).strip().splitlines()]
    return " ".join(r for r in renset if r)


def parse_dekning_utdata(utdata: str) -> dict:
    """Les `dekl\\t...`-linjer fra tester/Dekning.lean og bygg lean_indeks.json-struktur."""
    filer_map: dict[str, list[dict]] = {}
    for rad in utdata.splitlines():
        if not rad.startswith("dekl\t"):
            continue
        deler = rad.split("\t")
        if len(deler) < 8:
            continue
        _, modul, navn, slag, start_s, linje_s, slutt_s, ax_s = deler[:8]
        sti_rel = modul_til_sti(modul)
        sti_abs = ROT / sti_rel
        if not sti_abs.exists():
            continue
        ax = [a for a in ax_s.split(",") if a]
        for a in ax:
            if a not in STANDARD_AKSIOMER:
                raise ValueError(f"{navn} bruker ikke-standard aksiom: {a}")
        filer_map.setdefault(sti_rel, []).append({
            "modul": modul,
            "navn": navn,
            "slag": slag,
            "start": int(start_s),
            "linje": int(linje_s),
            "slutt": int(slutt_s),
            "aksiomer": [a for a in STANDARD_AKSIOMER if a in ax],
        })

    # Inkluder alle Grunnloven/*.lean og Grunnloven.lean i deterministisk rekkefølge.
    alle_stier = ["Grunnloven.lean"] + sorted(
        f"Grunnloven/{p.name}" for p in (ROT / "Grunnloven").glob("*.lean")
    )
    filer_ut = []
    for sti_rel in alle_stier:
        sti_abs = ROT / sti_rel
        tekst = les_lean_tekst(sti_abs)
        linjer = tekst.split("\n")
        modul = sti_rel[:-5].replace("/", ".")
        rå = filer_map.get(sti_rel, [])
        filtrert = []
        sett = set()
        for d in sorted(rå, key=lambda x: (x["linje"], x["start"], x["navn"])):
            if d["navn"] in sett:
                continue
            linjetekst = linjer[d["linje"] - 1] if 1 <= d["linje"] <= len(linjer) else ""
            if er_intern_dekl(d["navn"], linjetekst):
                continue
            sett.add(d["navn"])
            filtrert.append({
                "navn": d["navn"],
                "slag": d["slag"],
                "start": d["start"],
                "linje": d["linje"],
                "slutt": d["slutt"],
                "aksiomer": d["aksiomer"],
            })
        filer_ut.append({
            "sti": sti_rel,
            "modul": modul,
            "sha256": sha256_tekst(tekst),
            "linjer": len(linjer),
            "dekl": filtrert,
        })

    return {
        "skjemaversjon": 1,
        "versjon": les_versjon(),
        "generertFra": "tester/Dekning.lean",
        "filer": filer_ut,
    }


def kjør_dekning() -> str:
    env = os.environ.copy()
    elan = Path(env.get("ELAN_HOME") or (Path.home() / ".elan")) / "bin"
    if elan.exists():
        env["PATH"] = str(elan) + os.pathsep + env.get("PATH", "")
    res = subprocess.run(
        ["lake", "env", "lean", "tester/Dekning.lean"],
        cwd=ROT,
        env=env,
        capture_output=True,
        text=True,
        encoding="utf-8",
        check=True,
    )
    return res.stdout


def aksiom_maske(aksiomer: list[str]) -> int:
    m = 0
    for idx, a in enumerate(STANDARD_AKSIOMER):
        if a in aksiomer:
            m |= (1 << idx)
    return m


def bygg_js_innhold(indeks: dict) -> tuple[str, str]:
    filer_js = []
    symboler_map = {}

    for f in indeks["filer"]:
        sti_rel = f["sti"]
        sti_abs = ROT / sti_rel
        if not sti_abs.exists():
            raise FileNotFoundError(f"Mangler Lean-fil: {sti_rel}")
        tekst = les_lean_tekst(sti_abs)
        faktisk_sha = sha256_tekst(tekst)
        if faktisk_sha != f["sha256"]:
            raise ValueError(
                f"{sti_rel} er endret siden kilder/lean_indeks.json ble laget "
                f"(forventet {f['sha256'][:12]}, fant {faktisk_sha[:12]}). "
                "Kjør `python -I kilder/lag_kildeviser.py --oppdater`."
            )
        linjer = tekst.split("\n")
        dekl_js = []
        ant_t = 0
        ant_d = 0
        for d in f["dekl"]:
            if d["slag"] == "t":
                ant_t += 1
            else:
                ant_d += 1
            kort = d["navn"].split(".")[-1]
            dok = trekk_ut_dok(linjer, d["start"], d["linje"])
            dekl_js.append({
                "navn": d["navn"],
                "kort": kort,
                "slag": d["slag"],
                "start": d["start"],
                "linje": d["linje"],
                "slutt": d["slutt"],
                "aksiomer": d["aksiomer"],
                "dok": dok,
            })
            symboler_map[d["navn"]] = [
                sti_rel,
                d["linje"],
                d["slutt"],
                d["slag"],
                aksiom_maske(d["aksiomer"]),
            ]

        filer_js.append({
            "sti": sti_rel,
            "modul": f["modul"],
            "tittel": trekk_ut_tittel(tekst, f["modul"]),
            "linjer": len(linjer),
            "antallTeoremer": ant_t,
            "antallDefinisjoner": ant_d,
            "kilde": tekst,
            "dekl": dekl_js,
        })

    kilder_obj = {
        "versjon": indeks["versjon"],
        "generertFra": indeks["generertFra"],
        "filer": filer_js,
    }
    bevis_indeks_obj = {
        "versjon": indeks["versjon"],
        "symboler": dict(sorted(symboler_map.items())),
    }

    kilder_js = (
        "/* Auto-generert av kilder/lag_kildeviser.py — ikke håndrediger.\n"
        "   Inneholder alle Lean-kildefiler i Grunnloven/ med linjenumre og aksiomstatus\n"
        "   verifisert av tester/Dekning.lean, slik at nettside/bevis.html virker helt frakoblet. */\n"
        "(function (rot) {\n"
        '  "use strict";\n'
        "  var LEAN_KILDER = " + json.dumps(kilder_obj, ensure_ascii=False, separators=(",", ":")) + ";\n"
        '  if (typeof module !== "undefined" && module.exports) module.exports = LEAN_KILDER;\n'
        "  if (rot) rot.LEAN_KILDER = LEAN_KILDER;\n"
        '})(typeof window !== "undefined" ? window : null);\n'
    )

    bevis_indeks_js = (
        "/* Auto-generert av kilder/lag_kildeviser.py — ikke håndrediger.\n"
        "   Kompakt oppslagstabell fra fullt Lean-navn til [fil, linje, sluttLinje, slag, aksiomMaske]\n"
        "   verifisert mot Lean 4 DeclarationRanges og collectAxioms i tester/Dekning.lean. */\n"
        "(function (rot) {\n"
        '  "use strict";\n'
        "  var BEVIS_INDEKS = " + json.dumps(bevis_indeks_obj, ensure_ascii=False, separators=(",", ":")) + ";\n"
        '  if (typeof module !== "undefined" && module.exports) module.exports = BEVIS_INDEKS;\n'
        "  if (rot) rot.BEVIS_INDEKS = BEVIS_INDEKS;\n"
        '})(typeof window !== "undefined" ? window : null);\n'
    )
    return kilder_js, bevis_indeks_js


def main() -> int:
    parser = argparse.ArgumentParser(description="Bygg eller kontroller frakoblet Lean-kildeviser.")
    parser.add_argument("--oppdater", action="store_true", help="Kjør tester/Dekning.lean og oppdater kilder/lean_indeks.json + JS-filer.")
    parser.add_argument("--sjekk", action="store_true", help="Kontroller at lean_indeks.json og JS-filene stemmer med kildefilene.")
    args = parser.parse_args()

    if args.oppdater:
        utdata = kjør_dekning()
        indeks = parse_dekning_utdata(utdata)
        INDEKS_JSON.write_text(json.dumps(indeks, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")
        kilder_js, bevis_indeks_js = bygg_js_innhold(indeks)
        KILDER_JS.write_text(kilder_js, encoding="utf-8", newline="\n")
        BEVIS_INDEKS_JS.write_text(bevis_indeks_js, encoding="utf-8", newline="\n")
        ant_dekl = sum(len(f["dekl"]) for f in indeks["filer"])
        print(f"Oppdaterte kildeviser: {len(indeks['filer'])} filer, {ant_dekl} deklarasjoner.")
        return 0

    if not INDEKS_JSON.exists():
        print(f"Mangler {INDEKS_JSON}. Kjør med --oppdater.", file=sys.stderr)
        return 1
    indeks = json.loads(INDEKS_JSON.read_text(encoding="utf-8"))
    kilder_js, bevis_indeks_js = bygg_js_innhold(indeks)

    if args.sjekk:
        feil = []
        for sti, forventet in [(KILDER_JS, kilder_js), (BEVIS_INDEKS_JS, bevis_indeks_js)]:
            if not sti.exists():
                feil.append(f"Mangler {sti.relative_to(ROT)}")
            else:
                faktisk = sti.read_text(encoding="utf-8").replace("\r\n", "\n")
                if faktisk != forventet:
                    feil.append(f"{sti.relative_to(ROT)} er utdatert — kjør `python -I kilder/lag_kildeviser.py --oppdater`")
        if feil:
            for e in feil:
                print(e, file=sys.stderr)
            return 1
        ant_dekl = sum(len(f["dekl"]) for f in indeks["filer"])
        print(f"Kildeviser kontrollert: {len(indeks['filer'])} filer og {ant_dekl} deklarasjoner stemmer.")
        return 0

    KILDER_JS.write_text(kilder_js, encoding="utf-8", newline="\n")
    BEVIS_INDEKS_JS.write_text(bevis_indeks_js, encoding="utf-8", newline="\n")
    print("Skrev nettside/lean-kilder.js og nettside/bevis-indeks.js.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
