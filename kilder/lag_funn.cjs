// Kjør fra prosjektroten. Bare ny generering trenger marked.
const { readFileSync, writeFileSync, existsSync } = require("node:fs");
const { createHash } = require("node:crypto");
const { strictEqual, ok } = require("node:assert");
const les = fil => readFileSync(fil, "utf8").replace(/\r\n/g, "\n");
const tekst = les("FUNN.md");
const fil = "nettside/funn-data.js";
const deler = tekst.split(/^## /m).slice(1);
const kontrollsum = createHash("sha256").update(tekst + les(__filename)).digest("hex");
const start = "// Generert fra FUNN.md av kilder/lag_funn.cjs · " + kontrollsum + "\nconst FUNN = ";
if (process.argv.includes("--sjekk")) {
  const lagret = les(fil);
  ok(lagret.startsWith(start), "Kjør node kilder/lag_funn.cjs på nytt");
  const funn = JSON.parse(lagret.slice(start.length).trim().slice(0, -1));
  strictEqual(funn.length, deler.length);
  for (const { svar } of funn) {
    for (const [, mål] of svar.matchAll(/href="([^"#]+)"?/g)) {
      if (!mål.startsWith("https://")) ok(existsSync("nettside/" + decodeURI(mål)), mål);
    }
  }
  console.log("Kontrollert " + (funn.length - 2) + " spørsmål og lokale lenker.");
} else {
  const { marked } = require("marked");
  const funn = deler.map((del, i) => {
    const [tittel, ...linjer] = del.trim().split("\n");
    const id = i === 0 ? "selvendring" : i === deler.length - 1 ? "kontroll" : String(i);
    if (/^\d+$/.test(id)) ok(tittel.startsWith(id + ". "), tittel);
    const svar = marked.parse(linjer.join("\n")).replace(/href="([^"]+)"/g, (_, mål) => {
      if (mål.startsWith("#")) mål = mål.replace(/^#(\d+)-.*/, "#$1");
      else if (mål.startsWith("nettside/")) mål = mål.slice(9);
      else if (!mål.startsWith("https://")) {
        ok(/^(Grunnloven\/|tester\/|kilder\/|[A-Z]+\.md)/.test(mål), mål);
        mål = "../" + mål;
      }
      return 'href="' + mål + '"';
    });
    return { id, tittel, svar };
  });
  writeFileSync(fil, start + JSON.stringify(funn, null, 2) + ";\n");
}
