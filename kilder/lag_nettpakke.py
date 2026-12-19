"""Bygg en lokal nettutgave fra en Git-revisjon, uten å publisere."""
import io
import re
import subprocess
from pathlib import Path
from urllib.parse import unquote
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

rot = Path(__file__).resolve().parents[1]
revisjon = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=rot, text=True).strip()
mål = rot / ".lake" / ("grunnleanen-" + revisjon[:12] + ".zip")
mål.parent.mkdir(exist_ok=True)
utvalg = [
    "nettside", "Grunnloven", "Grunnloven.lean", "tester/*.lean", "tester/nettside.cjs",
    "kilder/LESMEG.md", "kilder/grunnloven_inventar.json", "kilder/historiske_snitt.json",
    "kilder/valgdata_2009_2025.json", "kilder/dokument12_2025_2029.json", "kilder/lean_indeks.json",
    "kilder/rettspraksis", "saker",
    "README.md", "FUNN.md", "GJENNOMGANG.md", "TOLKNINGER.md", "RETTSKILDER.md", "MOTSTRID.md",
    "LICENSE", "CC-BY-4.0.txt",
]
arkiv = subprocess.check_output(
    ["git", "-c", "core.autocrlf=false", "archive", "--format=zip", revisjon, *utvalg], cwd=rot
)
with ZipFile(io.BytesIO(arkiv)) as kilde, ZipFile(mål, "w") as ut:
    for navn in sorted(kilde.namelist()):
        if navn.endswith("/"):
            continue
        data = kilde.read(navn)
        if navn.startswith("nettside/"):
            sti = navn[len("nettside/"):]
            if sti.endswith((".html", ".js")) and sti not in ("lean-kilder.js", "bevis-indeks.js"):
                data = data.replace(b"../", b"grunnlag/")
        else:
            sti = "grunnlag/" + navn
            if navn == "README.md":
                data = re.sub(rb"## Fortsett arbeidet\n.*?(?=\n## )", b"", data, flags=re.S)
        ut.writestr(ZipInfo(sti), data, compress_type=ZIP_DEFLATED)
    ut.writestr(ZipInfo(".nojekyll"), b"")
    # GitHub Pages leser domenet fra CNAME. Uten filen mister siden domenet ved neste publisering.
    ut.writestr(ZipInfo("CNAME"), b"grunnleanen.no")
    ut.writestr(ZipInfo("versjon.txt"), (revisjon + "\n").encode())
with ZipFile(mål) as pakke:
    for navn in pakke.namelist():
        if "/" in navn or not navn.endswith((".html", ".js", ".css")):
            continue
        tekst = pakke.read(navn).decode().replace(r'\"', '"')
        for sti in re.findall(r'(?:href="|src="|url\(|"(?=grunnlag/))([^"#?)\s]+)', tekst):
            if not sti.startswith("https:") and unquote(sti) not in pakke.namelist():
                raise ValueError(f"{navn} viser til en fil som mangler: {sti}")
print(mål)
