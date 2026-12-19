/* Lager materialet til prøven med en uavhengig jurist (M11).
   Bruk: node saker/lag_proeve.cjs <mappe>
   Skriver to saksnotater. Varianten har ingen sammenligningskolonne, slik at
   juristen selv må finne det endrede premisset. */
const { mkdirSync, writeFileSync } = require("node:fs");
const { join } = require("node:path");
const data = require("../nettside/sakdata.js");
const regler = require("../nettside/saksregler.js");

const mappe = process.argv[2];
if (!mappe) { console.error("Bruk: node saker/lag_proeve.cjs <mappe>"); process.exit(1); }
mkdirSync(mappe, { recursive: true });
const dato = new Date().toISOString().slice(0, 10);
const nøytral = { ...JSON.parse(JSON.stringify(data.VARIANT)), tittel: "Pensjonist A, sak 2" };
nøytral.begrunnelse = "";
nøytral.åpneSpørsmål = data.EKSEMPEL.åpneSpørsmål.slice();
writeFileSync(join(mappe, "saksnotat-1.html"), regler.lagNotat({ ...data.EKSEMPEL, tittel: "Pensjonist A, sak 1" }, data, { dato }));
writeFileSync(join(mappe, "saksnotat-2.html"), regler.lagNotat(nøytral, data, { dato }));
console.log("Skrev saksnotat-1.html og saksnotat-2.html til " + mappe);
