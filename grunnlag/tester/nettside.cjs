// Valgfri kontroll med playwright-core og lokalt installert Edge.
const { chromium } = require("playwright-core");
const { strictEqual, deepStrictEqual } = require("node:assert");
const { readdirSync } = require("node:fs");
const { pathToFileURL } = require("node:url");
const { join } = require("node:path");

async function kontroller() {
  const nettleser = await chromium.launch({ channel: "msedge" });
  try {
    const side = await nettleser.newPage({ offline: true, acceptDownloads: true });
    const feil = [];
    side.on("pageerror", e => feil.push(e.message));
    side.on("requestfailed", r => {
      if (r.failure()?.errorText === "net::ERR_ABORTED" && r.url().endsWith("/logo.svg")) return;
      feil.push(r.url());
    });
    const mappe = process.env.NETTSIDE || "nettside";
    const åpne = fil => side.goto(pathToFileURL(join(mappe, fil)).href, { waitUntil: "networkidle" });
    for (const bredde of [360, 1251, 1280]) {
      await side.setViewportSize({ width: bredde, height: 900 });
      for (const fil of readdirSync(mappe).filter(f => f.endsWith(".html"))) {
        await åpne(fil);
        await side.evaluate(() => document.fonts.ready.then(() => true));
        strictEqual(await side.locator("#meny a").count(), 17);
        strictEqual(await side.locator('.menyrad [aria-current="page"]').getAttribute("href"), fil);
        if (bredde === 360) {
          const knapp = side.getByRole("button", { name: /^(Meny|Menu)$/ });
          await knapp.click();
          strictEqual(await side.locator("#meny").isVisible(), true);
          await side.keyboard.press("Escape");
          strictEqual(await side.locator("#meny").isVisible(), false);
        }
        const over = await side.evaluate(() => document.documentElement.scrollWidth - innerWidth);
        if (over > 0) feil.push(`${fil} går ${over} px utenfor ved ${bredde} px`);
        const menyOver = await side.evaluate(() => {
          const r = document.querySelector(".menyrad");
          return r ? Math.ceil(r.scrollWidth - r.clientWidth) : 0;
        });
        if (menyOver > 0) feil.push(`${fil} har menyrad som går ${menyOver} px utenfor ved ${bredde} px`);
        if (process.env.BILDER) await side.screenshot({ path: join(process.env.BILDER, bredde + fil + ".png") });
      }
    }
    await åpne("index.html");
    await side.locator('a[href="funn.html#145"]').click();
    await side.locator('details[id="145"][open]').waitFor();
    strictEqual(await side.locator("#liste details").count(), 158);
    await side.locator('details[id="145"] a[href="#137"]').click();
    await side.locator('details[id="137"][open]').waitFor();
    await side.locator("#sok").fill("145");
    strictEqual(await side.locator("details:visible").count(), 1);
    await side.locator("#sok").fill("rimeligTidMulig");
    strictEqual(await side.locator('details[id="137"]').isVisible(), true);
    await side.getByRole("button", { name: "Nullstill" }).click();
    strictEqual(await side.locator("details:visible").count(), 158);
    await åpne("votering.html");
    strictEqual(await side.locator("#seter circle").count(), 169);
    await side.locator("details.bevisspor > summary").click();
    strictEqual((await side.locator("details.bevisspor").textContent()).includes("Grunnloven.minsteAntallJa"), true);
    await side.getByRole("button", { name: "Én stemme for lite" }).click();
    strictEqual(await side.locator("#dom-flertall").textContent(), "Ikke oppnådd");
    strictEqual((await side.locator("details.bevisspor").textContent()).includes("Grunnloven.stemmegrense"), true);
    await side.locator("#tilstede-tall").fill("0");
    strictEqual(await side.locator("#ja").isDisabled(), true);
    await side.getByRole("button", { name: "Fullt hus" }).click();
    strictEqual(await side.locator("#ja").isEnabled(), true);
    strictEqual(await side.locator("#tf-borte").textContent(), "0");
    await åpne("statsrad.html");
    const møte = () => side.locator("article").filter({ hasText: /§ 27|§ 29 andre/ }).locator(".dom").allTextContents();
    await side.getByRole("button", { name: "Halvparten borte (§ 29)" }).click();
    deepStrictEqual(await møte(), ["Alle har oppfylt møteplikten", "Kan ikke fatte beslutninger", "Må konstituere 1"]);
    await side.locator("#lovlig").uncheck();
    deepStrictEqual(await møte(), ["Brudd på møteplikten", "Kan ikke fatte beslutninger", "Uavklart"]);
    await side.locator("#møtt").fill("6");
    deepStrictEqual(await møte(), ["Brudd på møteplikten", "Over halvparten er til stede", "Ingen ekstra plasser trengs"]);
    await side.locator("#lovlig").check();
    deepStrictEqual(await møte(), ["Alle har oppfylt møteplikten", "Over halvparten er til stede", "Ingen ekstra plasser trengs"]);
    const plikter = () => side.locator("article").filter({ hasText: "§ 15" }).locator(".dom").allTextContents();
    await side.getByRole("button", { name: "Mistillit, ikke søkt" }).click();
    const nødvendig = side.locator("#nødvendig");
    const fri = "Ikke hindret av § 15 i modellen";
    deepStrictEqual(await plikter(), ["Må søke avskjed", "Ingen plikt", fri]);
    await nødvendig.uncheck();
    deepStrictEqual(await plikter(), ["Må søke avskjed", "Ingen plikt", "Kan ikke utføres"]);
    await side.locator("#søkt").check();
    deepStrictEqual(await plikter(), ["Plikt oppfylt", "Kongen må innvilge", "Kan ikke utføres"]);
    await nødvendig.check();
    deepStrictEqual(await plikter(), ["Plikt oppfylt", "Kongen må innvilge", fri]);
    await side.locator("#fratrådt").check();
    strictEqual((await plikter())[2], "Utenfor modellen");
    await nødvendig.uncheck();
    strictEqual((await plikter())[2], "Utenfor modellen");
    await side.getByRole("button", { name: "Hele rådet felt, ny sak" }).click();
    deepStrictEqual(await plikter(), ["Plikt oppfylt", "Kongen må innvilge", "Kan ikke utføres"]);
    await side.getByRole("button", { name: "Mistillit mot en annen", exact: true }).click();
    deepStrictEqual(await plikter(), ["Ingen plikt", "Ingen plikt", fri]);
    const signatur = side.locator("article").filter({ hasText: "§ 31" });
    await side.getByRole("button", { name: "Statsministeren borte" }).click();
    strictEqual(await signatur.locator(".dom").textContent(), "Riktig kontrasignert");
    await side.locator("#kommando").check();
    strictEqual(await signatur.locator(".dom").textContent(), "Ikke gyldig kontrasignert");
    await side.locator('[value="foredragende"]').check();
    strictEqual(await signatur.locator(".dom").textContent(), "Riktig kontrasignert");
    await side.locator("#statsminister").check();
    strictEqual(await signatur.locator(".dom").textContent(), "Riktig kontrasignert");
    await side.locator("#kommando").uncheck();
    strictEqual(await signatur.locator(".dom").textContent(), "Ikke gyldig kontrasignert");
    await side.locator('[name="signert"][value="statsminister"]').check();
    strictEqual(await signatur.locator(".dom").textContent(), "Riktig kontrasignert");
    await åpne("valg.html");
    const runder = async (vinnere, grunner) => {
      deepStrictEqual(await side.locator(".runder tbody td:first-of-type").allTextContents(), vinnere);
      deepStrictEqual(await side.locator(".runder .grunn").allTextContents(), grunner);
    };
    const størst = "Største kvotient", likt = "Likt i alt, antatt lodd";
    const fjord = "Fjordlista", lyng = "Lyngpartiet";
    for (const lodd of ["fram", "bak"]) {
      const velg = async eksempel => {
        await side.getByRole("button", { name: eksempel }).click();
        await side.locator(`input[name=lodd][value=${lodd}]`).check();
      };
      await velg("Lik kvotient: 15 mot 7");
      await runder([fjord, fjord, lyng], [størst, "Lik kvotient, flest stemmer", størst]);
      await velg("Likt stemmetall");
      const [først, andre] = lodd === "fram" ? [fjord, lyng] : [lyng, fjord];
      const vinnere = [først, andre, "Måkelista", først, andre];
      const grunner = [likt, størst, størst, likt, størst];
      const fire = lodd === "fram" ? [2, 1, 1, 0] : [1, 2, 1, 0];
      for (const [n, seter] of [[3, [1, 1, 1, 0]], [4, fire], [5, [2, 2, 1, 0]]]) {
        await side.locator("#antall").fill(String(n));
        await runder(vinnere.slice(0, n), grunner.slice(0, n));
        deepStrictEqual(await side.locator(".soyle .tall b").allTextContents(), seter.map(String));
      }
    }

    // Hele valget: 169 mandater i 19 valgdistrikter (inkl. offisielle 2009–2025 og sperregrense-glider)
    await side.locator('#eks-landsvalg button').nth(0).waitFor();
    strictEqual(await side.locator('#eks-landsvalg button').count(), 10);
    strictEqual((await side.locator('#lands-status').textContent()).includes("169 mandater fordelt"), true);
    strictEqual((await side.locator('#lands-status').textContent()).includes("offisielle 2025-oppgjør"), true);
    strictEqual(await side.locator('#lands-distrikter tbody tr').count(), 19);
    await side.locator('#lands-status details.bevisspor > summary').click();
    strictEqual((await side.locator('#lands-status details.bevisspor').textContent()).includes("stortingsvalg2025_oppgjørMulig"), true);
    // Sperregrense-glider på 2025: 3 % (Venstre inn), 5 % (MDG og KrF ut) og direkte glider-input (4,1 %)
    await side.locator('#lands-sperre-knapper button[data-sperre="30"]').click();
    strictEqual(await side.locator('#lands-sperre-diff').isVisible(), true);
    strictEqual((await side.locator('#lands-sperre-diff').textContent()).includes("Venstre"), true);
    strictEqual((await side.locator('#lands-status').textContent()).includes("offisielle 2025-oppgjør"), false);
    strictEqual((await side.locator('#lands-status').textContent()).includes("Kontrafaktisk"), true);
    strictEqual(await side.locator('.lands-endret').isVisible(), true);
    strictEqual((await side.locator('#lands-status details.bevisspor').textContent()).includes("komplettValgoppgjørMuligMedSperre"), true);
    await side.locator('#lands-sperre-knapper button[data-sperre="50"]').click();
    strictEqual((await side.locator('#lands-sperre-diff').textContent()).includes("Kristelig Folkeparti"), true);
    strictEqual((await side.locator('#lands-sperre-diff').textContent()).includes("Miljøpartiet De Grønne"), true);
    await side.locator('#lands-sperre-glider').evaluate(el => {
      el.value = "41";
      el.dispatchEvent(new Event("input", { bubbles: true }));
    });
    strictEqual((await side.locator('#lands-sperre-verdi').textContent()).includes("4,1"), true);
    strictEqual((await side.locator('#lands-status').textContent()).includes("Kontrafaktisk"), true);
    await side.locator('#lands-sperre-knapper button[data-sperre="40"]').click();
    strictEqual(await side.locator('#lands-sperre-diff').isVisible(), false);
    strictEqual((await side.locator('#lands-status').textContent()).includes("offisielle 2025-oppgjør"), true);

    await side.getByRole("button", { name: "Stortingsvalget 2021 (offisielt)" }).click();
    strictEqual((await side.locator('#lands-status').textContent()).includes("offisielle 2021-oppgjør"), true);
    strictEqual((await side.locator('#lands-mandater').textContent()).includes("Pasientfokus"), true);
    strictEqual((await side.locator('#lands-status details.bevisspor').textContent()).includes("stortingsvalg2021_oppgjørMulig"), true);

    await side.getByRole("button", { name: "Stortingsvalget 2017 (offisielt)" }).click();
    strictEqual((await side.locator('#lands-status').textContent()).includes("offisielle 2017-oppgjør"), true);
    strictEqual((await side.locator('#lands-status details.bevisspor').textContent()).includes("stortingsvalg2017_oppgjørMulig"), true);
    await side.locator('#lands-sperre-knapper button[data-sperre="50"]').click();
    strictEqual((await side.locator('#lands-sperre-diff').textContent()).includes("Venstre"), true);
    strictEqual((await side.locator('#lands-sperre-diff').textContent()).includes("Kristelig Folkeparti"), true);

    await side.getByRole("button", { name: "Stortingsvalget 2013 (offisielt)" }).click();
    strictEqual((await side.locator('#lands-status').textContent()).includes("offisielle 2013-oppgjør"), true);
    strictEqual((await side.locator('#lands-status details.bevisspor').textContent()).includes("stortingsvalg2013_oppgjørMulig"), true);
    await side.locator('#lands-sperre-knapper button[data-sperre="50"]').click();
    strictEqual((await side.locator('#lands-sperre-diff').textContent()).includes("Sosialistisk Venstreparti"), true);

    await side.getByRole("button", { name: "Stortingsvalget 2009 (offisielt)" }).click();
    strictEqual((await side.locator('#lands-status').textContent()).includes("offisielle 2009-oppgjør"), true);
    strictEqual((await side.locator('#lands-status details.bevisspor').textContent()).includes("stortingsvalg2009_oppgjørMulig"), true);
    await side.locator('#lands-sperre-knapper button[data-sperre="30"]').click();
    strictEqual((await side.locator('#lands-sperre-diff').textContent()).includes("Venstre"), true);

    await side.getByRole("button", { name: "Omregning etter § 11-7 (overrepresentert parti)" }).click();
    strictEqual((await side.locator('#lands-status').textContent()).includes("169 mandater fordelt"), true);
    strictEqual((await side.locator('#lands-omregning').textContent()).includes("Kystpartiet"), true);

    await side.getByRole("button", { name: "Funn 145: 26 like store partier" }).click();
    strictEqual(await side.locator('#lands-status .kort.ikke').isVisible(), true);
    strictEqual(await side.locator('#lands-status a[href="funn.html#145"]').first().isVisible(), true);
    strictEqual((await side.locator('#lands-status details.bevisspor').textContent()).includes("ingenKvalifisererHeleValget"), true);
    await side.locator('#lands-sperre-knapper button[data-sperre="30"]').click();
    strictEqual(await side.locator('#lands-status .kort.ok').isVisible(), true);
    strictEqual((await side.locator('#lands-status').textContent()).includes("169 mandater fordelt"), true);

    await side.getByRole("button", { name: "Funn 145: Stort parti mangler ett distrikt" }).click();
    strictEqual(await side.locator('#lands-status .kort.ikke').isVisible(), true);
    await side.locator('#lands-kontroller input[data-parti="0"][data-felt="alle"]').check();
    strictEqual(await side.locator('#lands-status .kort.ok').isVisible(), true);
    strictEqual((await side.locator('#lands-status').textContent()).includes("169 mandater fordelt"), true);

    await side.getByRole("button", { name: "Ett parti på nøyaktig 4 %" }).click();
    strictEqual(await side.locator('#lands-status .kort.ok').isVisible(), true);
    strictEqual((await side.locator('#lands-mandater').textContent()).includes("Tindelaget"), true);
    await side.locator('#lands-sperre-knapper button[data-sperre="50"]').click();
    strictEqual(await side.locator('#lands-status .kort.ikke').isVisible(), true);
    await side.getByRole("button", { name: "Konstruert valg (9 partier)" }).click();

    await åpne("arv.html");
    const svar = () => side.locator("#ut-sosken .dom").allTextContents();
    await side.getByRole("button", { name: "Søster 1989, bror 1990" }).click();
    deepStrictEqual(await svar(), ["Eldste først", "Fødselsrekkefølgen avgjør."]);
    await side.locator("#yngstÅr").fill("1989");
    deepStrictEqual(await svar(), ["Yngste først", "Begge er født før 1990. Broren går foran søsteren."]);
    await side.locator("#eldstÅr").fill("1970");
    await side.locator("#yngstÅr").fill("1971");
    deepStrictEqual(await svar(), ["Yngste alene arver", "Før 1971 tar vi bare med sønner i mannslinjen."]);
    const tap = () => side.locator("#ut-taper .dom").allTextContents();
    const tapt = ["Arveretten er tapt", "Taper også retten"];
    const utenTap = ["Mister ikke retten ved disse handlingene", "Rammes ikke av disse handlingene"];
    await side.getByRole("button", { name: "Akkurat to tredjedeler" }).click();
    deepStrictEqual(await tap(), utenTap);
    await side.locator("#ja").fill("75");
    deepStrictEqual(await tap(), tapt);
    await side.locator("#ja").fill("76");
    deepStrictEqual(await tap(), utenTap);
    await side.locator("#giftUtenLov").check();
    deepStrictEqual(await tap(), tapt);
    await side.locator("#giftUtenLov").uncheck();
    await side.locator("#ja").fill("115");
    deepStrictEqual(await tap(), []);
    await side.locator("#kongensSamtykke").uncheck();
    deepStrictEqual(await tap(), tapt);
    await side.locator("#ja").fill("114");
    deepStrictEqual(await tap(), tapt);
    await side.locator("#kongensSamtykke").check();
    deepStrictEqual(await tap(), utenTap);
    await side.locator("#giftUtenLov").check();
    deepStrictEqual(await tap(), tapt);
    await side.locator("#annenKrone").uncheck();
    deepStrictEqual(await tap(), tapt);
    const regent = () => side.locator("#ut-regent .dom").allTextContents();
    await side.getByRole("button", { name: "Kongen i felt" }).click();
    deepStrictEqual(await regent(), ["Kongen selv", "Ingen ed etter § 44"]);
    await side.locator("#iFelt").uncheck();
    const nærmeste = ["Den nærmest arveberettigede", "Skriftlig ed for Stortinget"];
    deepStrictEqual(await regent(), nærmeste);
    await side.locator("#syk").check();
    deepStrictEqual(await regent(), nærmeste);
    await side.locator("#iFelt").check();
    deepStrictEqual(await regent(), nærmeste);
    await side.locator("#førsteEd").check();
    deepStrictEqual(await regent(), ["Den nærmest arveberettigede", "Eden skal ikke gjentas"]);
    await side.locator("#alder").fill("50");
    await side.locator("#barnAlder").fill("18");
    deepStrictEqual(await regent(), ["Den nærmest arveberettigede", "Eden skal ikke gjentas"]);
    await side.locator("#nærmestKan").uncheck();
    const barnet = "Barnet til den nærmest arveberettigede";
    deepStrictEqual(await regent(), [barnet, "Skriftlig ed for Stortinget"]);
    await side.locator("#samlet").uncheck();
    deepStrictEqual(await regent(), [barnet, "Skriftlig ed i statsrådet"]);
    strictEqual(await side.locator("#ut-regent").getByText(/sendes til neste storting/).count(), 1);
    await side.locator("#barnEd").check();
    deepStrictEqual(await regent(), [barnet, "Eden skal ikke gjentas"]);
    await side.locator("#barnKan").uncheck();
    deepStrictEqual(await regent(), ["Statsrådet", "Ingen ed etter § 44"]);
    await åpne("oversikt.html");
    const antall = () => side.locator(".par:visible").count();
    strictEqual(await antall(), 122);
    const tellingTekst = await side.locator("#telling").innerText();
    strictEqual(tellingTekst.includes("Punktum"), true);
    strictEqual(tellingTekst.includes("Modellert"), true);
    strictEqual(tellingTekst.includes("Til lov"), true);
    strictEqual(tellingTekst.includes("Åpen standard"), true);
    await side.locator('[value="pkt-m"]').check();
    const bareMod = await antall();
    strictEqual(bareMod > 0 && bareMod < 110, true);
    await side.locator('[value="pkt-l"]').check();
    const medLov = await antall();
    strictEqual(medLov > 0 && medLov < 110, true);
    await side.locator('[value="pkt-s"]').check();
    const medStd = await antall();
    strictEqual(medStd > 0 && medStd < 110, true);
    await side.locator('[value="alle"]').check();
    strictEqual(await antall(), 122);
    await side.locator("#p-75 .par-punktum > summary").click();
    strictEqual(await side.locator("#p-75 .pkt").count(), 12);
    strictEqual((await side.locator("#p-75-1-11").textContent()).includes("Delegert til lov"), true);
    await side.locator("#p-121 .par-punktum > summary").click();
    strictEqual((await side.locator("#p-121 .par-punktum").textContent()).includes("Åpen rettslig standard"), true);
    await side.locator('[value="bevis"]').check();
    strictEqual(await antall(), await side.locator(".par-kode span:nth-of-type(2)").count());
    await side.locator("#sok").fill("åpenStart");
    strictEqual(await antall(), 1);
    strictEqual(await side.locator(".par:visible h3").innerText(), "§ 121");
    await side.locator('[value="interaktiv"]').check();
    await side.locator(".par:visible a[href='selvendring.html']").click();
    const dom = () => side.locator(".dom").allTextContents();
    deepStrictEqual(await dom(), ["Begge vedtatt", "Senking avvist"]);
    await side.locator("#forsøk").click();
    deepStrictEqual(await dom(), ["Senking avvist", "Senking avvist"]);
    await side.locator('[type="reset"]').click();
    await side.locator("#tid").selectOption("1");
    deepStrictEqual(await dom(), ["Bare senking", "Senking avvist"]);
    for (const tema of ["frihet", "lukking", "ytring", "tilbakevirkning"]) {
      await åpne("oversikt.html");
      await side.locator(`a[href="rettigheter.html#${tema}"]`).first().click();
      await side.locator(`#tema-${tema}[aria-selected="true"]`).waitFor();
      if (tema === "frihet") {
        await side.getByRole("button", { name: "Pågrepet, alt på plass" }).click();
        const oppfylt = "De valgte vilkårene er oppfylt";
        const ett = "Ett vilkår er ikke oppfylt";
        for (const [hjemmel, utfall] of [
          ["ja", [oppfylt, ett, "Uavklart"]],
          ["nei", [ett, "Vilkår er ikke oppfylt", ett]]
        ]) {
          await side.locator(`[name="f-hjemmel"][value="${hjemmel}"]`).check();
          for (const [i, svar] of ["ja", "nei", "ukjent"].entries()) {
            await side.locator(`[name="f-prøving"][value="${svar}"]`).check();
            strictEqual(await side.locator(".dom").textContent(), utfall[i]);
          }
        }
      }
      if (tema === "lukking") {
        await side.getByRole("button", { name: "Barnefordeling" }).click();
        const velg = (felt, svar) =>
          side.locator(`label:has(input[name="f-${felt}"][value="${svar}"])`).click();
        const ja = "De valgte vilkårene er oppfylt";
        const nei = "Ett vilkår er ikke oppfylt";
        for (const [privatliv, upartisk, utfall] of [
          ["ja", "ja", [ja, ja, ja]],
          ["nei", "ja", [ja, "Vilkår er ikke oppfylt", "Uavklart"]],
          ["ukjent", "ja", [ja, "Uavklart", "Uavklart"]],
          ["ja", "nei", [nei, nei, nei]]
        ]) {
          await velg("privatliv", privatliv);
          await velg("upartisk", upartisk);
          for (const [i, svar] of ["ja", "nei", "ukjent"].entries()) {
            await velg("allment", svar);
            strictEqual(await side.locator(".dom").textContent(), utfall[i]);
          }
        }
      }
      if (tema === "ytring") {
        await side.getByRole("button", { name: "Forhåndssensur av en avis" }).click();
        const resultat = side.locator(".dom");
        strictEqual(await resultat.textContent(), "De valgte vilkårene er oppfylt");
        strictEqual((await side.locator("#eks-tekst").textContent()).includes("fjerde ledd"), true);
        await side.locator('[name="f-hjemmel"][value="ukjent"]').check();
        strictEqual(await resultat.textContent(), "Uavklart");
        await side.locator('[name="f-klar"][value="nei"]').check();
        strictEqual(await resultat.textContent(), "Ett vilkår er ikke oppfylt");
      }
    }
    // Milepæl 8: Samspill mellom menneskerettigheter og EMK (#panel-samspill)
    await åpne("rettigheter.html");
    strictEqual(await side.locator("#samspill-faner button").count(), 4);
    strictEqual(await side.locator("#samspill-utfall .samspill-kort").getAttribute("data-utfall"), "avveiningÅpen");
    await side.locator("#samspill-eksempler").getByRole("button", { name: "Lukket rettsmøte i foreldretvist" }).click();
    strictEqual(await side.locator("#samspill-utfall .samspill-kort").getAttribute("data-utfall"), "tillattInnenVilkår");
    await side.locator("#samspill-eksempler").getByRole("button", { name: "Forhåndskontroll før trykking" }).click();
    strictEqual(await side.locator("#samspill-utfall .samspill-kort").getAttribute("data-utfall"), "sperretGrunnlov");
    await side.locator('#samspill-faner button[data-konflikt="miljøPrøving"]').click();
    await side.locator("#samspill-eksempler").getByRole("button", { name: "Klimasøksmål, høy terskel" }).click();
    strictEqual(await side.locator("#samspill-utfall .samspill-kort").getAttribute("data-utfall"), "tillattInnenVilkår");
    await side.locator("#samspill-eksempler").getByRole("button", { name: "Samme sak, vanlig prøving" }).click();
    strictEqual(await side.locator("#samspill-utfall .samspill-kort").getAttribute("data-utfall"), "sperretGrunnlov");
    await side.locator("#samspill-eksempler").getByRole("button", { name: "Helsefare uten vern (EMK art. 8)" }).click();
    strictEqual(await side.locator("#samspill-utfall .samspill-kort").getAttribute("data-utfall"), "sperretEMK");
    await side.locator('#samspill-faner button[data-konflikt="tvangBarn"]').click();
    await side.locator("#samspill-eksempler").getByRole("button", { name: "Langvarig isolasjon i fengsel" }).click();
    strictEqual(await side.locator("#samspill-utfall .samspill-kort").getAttribute("data-utfall"), "sperretBegge");
    await side.locator('#samspill-faner button[data-konflikt="reguleringEiendom"]').click();
    await side.locator("#panel-samspill details.bevisspor > summary").click();
    strictEqual((await side.locator("#panel-samspill details.bevisspor").textContent()).includes("reguleringTilbakevirkningOgErstatning"), true);
    await åpne("tilstand.html");
    strictEqual(await side.locator("#scenarioer button").count(), 8);
    await side.getByRole("button", { name: "Mistillit sperrer lovsanksjon (§§ 15, 78)" }).click();
    strictEqual((await side.locator("#tilstand-status").textContent()).includes("Løsbar sperre"), true);
    await side.getByRole("button", { name: /Statsrådet søker avskjed/ }).click();
    await side.getByRole("button", { name: /Kongen innvilger avskjeden/ }).click();
    await side.getByRole("button", { name: /Utnevn nytt statsråd med ti medlemmer/ }).click();
    await side.getByRole("button", { name: /Kongen sanksjonerer loven i statsråd/ }).click();
    strictEqual((await side.locator("#tilstand-status").textContent()).includes("Livlig"), true);
    strictEqual((await side.locator("#organer").textContent()).includes("Lov med sanksjon"), true);
    await side.locator("#angre").click();
    strictEqual((await side.locator("#organer").textContent()).includes("Forelagt Kongen"), true);
    await side.locator("#nullstill").click();
    strictEqual((await side.locator("#tilstand-status").textContent()).includes("Løsbar sperre"), true);
    await side.getByRole("button", { name: "Funn 145: Vranglås i valgoppgjøret (§§ 57, 59)" }).click();
    strictEqual((await side.locator("#tilstand-status").textContent()).includes("Vranglås"), true);
    strictEqual(await side.locator('#tilstand-status a[href="funn.html#145"]').first().isVisible(), true);
    await side.getByRole("button", { name: "Funn 137: Vranglås i domstolene (§§ 90, 95)" }).click();
    strictEqual((await side.locator("#tilstand-status").textContent()).includes("Vranglås"), true);
    strictEqual(await side.locator('#tilstand-status a[href="funn.html#137"]').first().isVisible(), true);
    await side.locator("#tilstand-status details.bevisspor > summary").click();
    strictEqual((await side.locator("#tilstand-status details.bevisspor").textContent()).includes("vranglåsDommer137"), true);
    await side.getByRole("button", { name: "Innstilling i tide løser sak (§§ 90, 95)" }).click();
    await side.getByRole("button", { name: /Gå til neste dag/ }).click();
    await side.getByRole("button", { name: /Utnevn dommer etter innstilling/ }).click();
    await side.getByRole("button", { name: /Avgjør saken/ }).click();
    strictEqual((await side.locator("#organer").textContent()).includes("Avgjort i tide"), true);
    // Milepæl 8: Parlamentarisme, budsjettlås og krisefullmakter (#panel-parl-krise)
    strictEqual(await side.locator("#parl-scenarioer button").count(), 5);
    strictEqual(await side.locator("#parl-status [data-klasse]").getAttribute("data-klasse"), "budsjettlås");
    await side.locator("#parl-handlinger button[data-n='forlik']").click();
    strictEqual(await side.locator("#parl-status [data-klasse]").getAttribute("data-klasse"), "mindretallsstyre");
    await side.locator("#parl-angre").click();
    strictEqual(await side.locator("#parl-status [data-klasse]").getAttribute("data-klasse"), "budsjettlås");
    await side.locator("#parl-status details.bevisspor > summary").click();
    strictEqual((await side.locator("#parl-status details.bevisspor").textContent()).includes("budsjettlås_løsbar_generell"), true);
    strictEqual(await side.locator("#krise-eksempler button").count(), 7);
    strictEqual(await side.locator("#krise-utfall [data-utfall]").getAttribute("data-utfall"), "gyldig");
    await side.locator("#krise-eksempler button[data-id='nødrettOver93']").click();
    strictEqual(await side.locator("#krise-utfall [data-utfall]").getAttribute("data-utfall"), "ugyldigGrunnlov");
    await side.locator("#krise-utfall details.bevisspor > summary").click();
    strictEqual((await side.locator("#krise-utfall details.bevisspor").textContent()).includes("krisefullmakter_løser_ikke_kjerneVranglås145"), true);
    strictEqual(await side.locator("#krise-lover [data-lov]").count(), 3);
    await åpne("profiler.html");
    strictEqual(await side.locator("#forhandsvalg button").count(), 5);
    strictEqual(await side.locator("#akser .akse").count(), 12);
    strictEqual(await side.locator("#kart-liste .sit-kort").count(), 14);
    deepStrictEqual(await side.locator("#profil-telling dd").allTextContents(), ["1", "0", "0", "13"]);
    await side.getByRole("button", { name: "Streng ordlyd", exact: true }).click();
    deepStrictEqual(await side.locator("#profil-telling dd").allTextContents(), ["6", "5", "2", "1"]);
    await side.getByRole("button", { name: "Rettighetsforrang", exact: true }).click();
    deepStrictEqual(await side.locator("#profil-telling dd").allTextContents(), ["3", "0", "1", "10"]);
    await side.getByRole("button", { name: "Åpen selvendring (§ 121)", exact: true }).click();
    deepStrictEqual(await side.locator("#profil-telling dd").allTextContents(), ["1", "1", "0", "12"]);
    await side.locator('input[name="akse-religion"][value="likVern"]').check();
    deepStrictEqual(await side.locator("#profil-telling dd").allTextContents(), ["2", "1", "0", "11"]);
    await side.locator('#kart-filter button[data-filter="motstrid"]').click();
    strictEqual(await side.locator("#kart-liste .sit-kort").count(), 2);
    await åpne("lovlag.html");
    strictEqual(await side.locator("#lag-faner button").count(), 5);
    strictEqual(await side.locator("#forslag-knapper button").count(), 8);
    strictEqual(await side.locator("#instans-liste .instans-kort").count(), 15);
    strictEqual(await side.locator("#snitt-knapper button").count(), 6);
    strictEqual(await side.locator("#historikk-tabell tbody tr").count(), 10);
    strictEqual(await side.locator("#lag-dom.ok").isVisible(), true);
    await side.locator('#instans-forhandsvalg button[data-instans="valgReserveregel"]').click();
    strictEqual(await side.locator("#lag-dom.feil").isVisible(), true);
    await side.locator('#lag-faner button[data-lag="domstol"]').click();
    strictEqual(await side.locator("#lag-dom.ok").isVisible(), true);
    await side.locator('input[name="lesning-t90"][value="alle"]').check();
    strictEqual(await side.locator("#lag-dom.feil").isVisible(), true);
    await side.locator('input[name="lesning-t90"][value="faste"]').check();
    await side.locator('#forslag-knapper button[data-forslag="senkStemmerettTil16"]').click();
    deepStrictEqual(await side.locator("#effekt-telling dd").allTextContents(), ["1", "1", "7", "6"]);
    await side.locator('#forslag-knapper button[data-forslag="tillatReserveregel59"]').click();
    deepStrictEqual(await side.locator("#effekt-telling dd").allTextContents(), ["0", "1", "8", "6"]);
    await side.locator('#snitt-knapper button[data-snitt="s1814"]').click();
    strictEqual((await side.locator("#snitt-detalj h3").textContent()).includes("1814"), true);
    deepStrictEqual(await side.locator("#historikk-tabell tfoot td.celle").allTextContents(), ["1", "1", "1", "3", "4", "5"]);
    await side.locator('#hist-profil-knapper button[data-hprofil="nærliggende"]').click();
    deepStrictEqual(await side.locator("#historikk-tabell tfoot td.celle").allTextContents(), ["0", "0", "0", "1", "1", "1"]);
    // Dokument 12-laboratorium (milepæl 7)
    strictEqual(await side.locator("#dok12-knapper button").count(), 10);
    strictEqual(await side.locator("#dok12-matrise tbody tr").count(), 10);
    strictEqual((await side.locator('#dok12-detalj a[href*="stortinget.no"]').first().getAttribute("href")).includes("stortinget.no"), true);
    deepStrictEqual(await side.locator("#dok12-lov-telling dd").allTextContents(), ["1", "1", "5", "8"]);
    await side.locator('#dok12-knapper button[data-dok12="dok12_34_statKirke"]').click();
    deepStrictEqual(await side.locator("#dok12-kart-telling dd").allTextContents(), ["5", "1", "5", "2"]);
    await side.locator('#dok12-knapper button[data-dok12="dok12_13_republikk"]').click();
    deepStrictEqual(await side.locator("#dok12-kart-telling dd").allTextContents(), ["4", "3", "5", "1"]);
    await side.locator('#dok12-knapper button[data-dok12="dok12_19_derogasjon113b"]').click();
    deepStrictEqual(await side.locator("#dok12-kart-telling dd").allTextContents(), ["6", "0", "5", "2"]);
    await side.locator("#dok12-derogasjon").check();
    deepStrictEqual(await side.locator("#dok12-kart-telling dd").allTextContents(), ["5", "1", "5", "2"]);
    await side.locator("#dok12-derogasjon").uncheck();
    await side.locator('#dok12-profil-knapper button[data-dok12-profil="nærliggende"]').click();
    deepStrictEqual(await side.locator("#dok12-kart-telling dd").allTextContents(), ["1", "0", "0", "0"]);
    await side.locator('#dok12-filter button[data-dok12-filter="forkastet"]').click();
    strictEqual(await side.locator("#dok12-knapper button").count(), 3);
    await side.locator('#dok12-filter button[data-dok12-filter="alle"]').click();
    strictEqual(await side.locator("#dok12-knapper button").count(), 10);
    await side.locator("#panel-dok12 details.bevisspor > summary").click();
    strictEqual((await side.locator("#panel-dok12 details.bevisspor").textContent()).includes("ingenDok12LøserFunn145"), true);
    strictEqual(await side.locator("details.bevisspor").count(), 4);

    // Milepæl 9: Direkte lenke fra bevisspor.js til eksakt linje i frakoblet Lean-bevisviser (bevis.html)
    const sporLenke = side.locator('#panel-dok12 details.bevisspor a[href^="bevis.html"]').first();
    strictEqual((await sporLenke.getAttribute("href")).includes("ingenDok12L"), true);
    await sporLenke.click();
    await side.locator('#bevis-kort[data-modus="dekl"]').waitFor();
    strictEqual((await side.locator('#bevis-kort-navn').textContent()).includes("ingenDok12LøserFunn145"), true);
    strictEqual(await side.locator('#bevis-kode .bevis-linje.er-maal').count(), 1);
    strictEqual(await side.locator('#bevis-kort .bevis-aks.ok').count() >= 2, true);
    strictEqual(await side.locator('#bevis-kode .tok-kw').count() > 0, true);
    // Søk etter teorem på tvers av alle 41 Lean-filer og hopp til eksakt linje
    await side.locator("#bevis-sok").fill("komplettValgoppgjørMuligMedSperre");
    await side.locator('.bevis-treff-knapp[data-navn="Grunnloven.Valgoppgjor.komplettValgoppgjørMuligMedSperre"]').click();
    strictEqual((await side.locator("#bevis-kort-navn").textContent()).includes("komplettValgoppgjørMuligMedSperre"), true);
    strictEqual((await side.locator("#bevis-fil-tittel").textContent()).includes("Valgoppgjor.lean"), true);
    strictEqual(await side.locator('#bevis-kode .bevis-linje.er-maal').count(), 1);
    await side.locator('#bevis-omriss-filter button[data-filter="t"]').click();
    strictEqual(await side.locator('#bevis-omriss .bevis-omriss-knapp').count() > 0, true);
    const brytFør = await side.locator("#bevis-kode.bryt").count();
    await side.locator("#bevis-bryt").click();
    strictEqual(await side.locator("#bevis-kode.bryt").count(), brytFør === 0 ? 1 : 0);
    // Milepæl 10: Engelsk innføringsside (en.html) – språkattributter, nøkkellenker, guide-knapp og direkte hopp til bevisviser
    await åpne("en.html");
    strictEqual(await side.locator("html").getAttribute("lang"), "en");
    strictEqual((await side.locator(".fot").textContent()).includes("Source code on GitHub"), true);
    strictEqual(await side.locator('a.sprak-lenke svg.flagg-ikon').count(), 1);
    strictEqual(await side.locator('.en-guide-knapp[href="explore.html"]').isVisible(), true);
    strictEqual(await side.locator('a[href="valg.html#panel-landsvalg"]').count() >= 1, true);
    strictEqual(await side.locator('a[href="profiler.html"]').count() >= 1, true);
    strictEqual(await side.locator('a[href="tilstand.html"]').count() >= 1, true);
    strictEqual(await side.locator('a[href="lovlag.html"]').count() >= 1, true);
    strictEqual(await side.locator('a[href="oversikt.html"]').count() >= 1, true);
    strictEqual(await side.locator('a[href="funn.html"]').count() >= 1, true);
    const enBevisLenke = side.locator('a[href^="bevis.html?symbol="]').first();
    strictEqual(await enBevisLenke.isVisible(), true);
    await enBevisLenke.click();
    await side.locator('#bevis-kort[data-modus="dekl"]').waitFor();
    strictEqual(await side.locator('#bevis-kode .bevis-linje.er-maal').count(), 1);
    // Oversiktsartikkel (artikkel.html) – innhold, tabell og direkte hopp til bevisviser
    await åpne("artikkel.html");
    await side.waitForLoadState("networkidle");
    strictEqual(await side.locator("html").getAttribute("lang"), "nb");
    strictEqual(await side.locator(".art-tabell tbody tr").count(), 3);
    const artBevisLenke = side.locator('a[href^="bevis.html?symbol="]').first();
    strictEqual(await artBevisLenke.isVisible(), true);
    await artBevisLenke.click();
    await side.locator('#bevis-kort[data-modus="dekl"]').waitFor();
    await side.waitForLoadState("networkidle");
    await side.locator('#bevis-kode .bevis-linje.er-maal').count();
    strictEqual(await side.locator('#bevis-kode .bevis-linje.er-maal').count(), 1);

    // Tilgjengelighet og klasseromsside (enkelt.html)
    await åpne("enkelt.html");
    strictEqual(await side.locator("#e-sal-seter circle").count(), 169);
    strictEqual(await side.locator("#e-valg-sal circle").count(), 169);
    strictEqual(await side.locator("#e-fylke-kart button").count(), 19);
    strictEqual(await side.locator("#e-bord-svg circle").count(), 10);
    // Storskjerm / presentasjonsmodus
    await side.locator("#storskjerm-knapp").click();
    strictEqual(await side.locator("body.storskjerm").count(), 1);
    strictEqual(await side.locator("#pres-linje").isVisible(), true);
    strictEqual(await side.evaluate(() => document.documentElement.scrollWidth - innerWidth), 0);
    await side.locator("#pres-neste").click();
    strictEqual(await side.locator("#sal-stasjon.pres-aktiv").count(), 1);
    await side.locator("#pres-avslutt").click();
    strictEqual(await side.locator("body.storskjerm").count(), 0);
    // Stasjon 1: Maktfordeling + stresstest
    await side.locator('.makt-svg [data-makt="veto"]').click();
    strictEqual((await side.locator("#makt-forklaring").textContent()).includes("utsette"), true);
    await side.locator('[data-fjern="domstolene"]').click();
    strictEqual((await side.locator("#makt-forklaring").textContent()).includes("domstolene"), true);
    await side.locator('[data-fjern="ingen"]').click();
    // Stasjon 2: Stortingssalen – klikkbare seter, modus og utfordring
    await side.locator("#modus-vanlig").click();
    strictEqual((await side.locator("#e-sal-dom").textContent()).includes("vanlige loven"), true);
    await side.locator('[data-sal-eks="nesten"]').click();
    strictEqual((await side.locator("#e-sal-dom").textContent()).includes("én eneste stemme"), true);
    await side.locator('[data-sal-eks="minst"]').click();
    strictEqual((await side.locator("#e-sal-utfordring").textContent()).includes("Utfordring løst"), true);
    await side.locator('[data-pensel="borte"]').click();
    await side.locator("#e-sal-seter circle").first().click();
    strictEqual(await side.locator("#e-tilstede-tall").textContent(), "112 av 169");
    // Stasjon 3: Lovgang – dagteller og § 79
    await side.locator('[data-lov-sak="sparkesykkel"]').click();
    strictEqual((await side.locator("#lov-sak-navn").textContent()).includes("elsparkesykkel"), true);
    await side.locator('[data-lov-eks="fort"]').click();
    strictEqual((await side.locator("#e-lov-dom").textContent()).includes("3 dager"), true);
    await side.locator('[data-lov-eks="to-valg"]').click();
    strictEqual((await side.locator("#e-lov-dom").textContent()).includes("SELV OM Kongen sier nei"), true);
    // Stasjon 4: Valg, 19 fylker, partiboost og funn #145
    await side.locator('[data-sperre="30"]').click();
    strictEqual((await side.locator("#e-valg-dom").textContent()).includes("Venstre"), true);
    await side.locator('[data-fylke="18"]').click();
    strictEqual((await side.locator("#e-fylke-detalj").textContent()).includes("Finnmark"), true);
    await side.locator('[data-valg="motstrid-26"]').click();
    strictEqual((await side.locator("#e-valg-dom").textContent()).includes("19 plasser blir stående tomme"), true);
    await side.locator('[data-sperre="30"]').click();
    strictEqual((await side.locator("#e-valg-dom").textContent()).includes("alle 169 plassene er fordelt"), true);
    // Stasjon 5: Arvefølge, § 36, statsrådsbord og mistillit
    await side.locator('[data-arv-eks="1969"]').click();
    strictEqual((await side.locator("#e-sosken-forklaring").textContent()).includes("Før 1971"), true);
    await side.locator("#arv-gift-uten").check();
    strictEqual((await side.locator("#e-sosken-forklaring").textContent()).includes("§ 36"), true);
    await side.locator("#arv-gift-uten").uncheck();
    await side.locator("#e-bord-minus").click();
    strictEqual(await side.locator("#e-bord-tall").textContent(), "5 av 10");
    strictEqual((await side.locator("#e-mistillit-svar").textContent()).includes("mangler 1"), true);
    await side.locator("#mis-nodvendig").check();
    strictEqual((await side.locator("#e-mistillit-svar").textContent()).includes("helt nødvendig"), true);
    // Stasjon 6: Rettigheter
    await side.locator('[data-rett="ytring"]').click();
    strictEqual((await side.locator("#e-rett-dom").textContent()).includes("FORBUDT"), true);
    // Stasjon 7: Seks utfordringer
    await side.locator(".quiz-valg button").first().click();
    strictEqual((await side.locator("#e-quiz-poeng").textContent()).includes("1 riktige av 1"), true);
    await side.locator("#quiz-modus-alle").click();
    strictEqual(await side.locator("#e-quiz-grid .quiz-kort").count(), 6);
    await side.locator("#e-quiz-nullstill").click();
    strictEqual(await side.locator("#e-quiz-poeng").textContent(), "0 av 6 besvart");

    // Engelsk interaktiv guide (explore.html) og britisk flagg-knapp på norsk side
    await åpne("index.html");
    strictEqual(await side.locator('#meny a.sprak-lenke[href="en.html"] svg.flagg-ikon').count(), 1);
    await åpne("explore.html");
    strictEqual(await side.locator("html").getAttribute("lang"), "en");
    strictEqual(await side.locator("#e-sal-seter circle").count(), 169);
    strictEqual(await side.locator("#e-valg-sal circle").count(), 169);
    strictEqual(await side.locator("#e-fylke-kart button").count(), 19);
    strictEqual(await side.locator("#e-bord-svg circle").count(), 10);
    await side.locator("#storskjerm-knapp").click();
    strictEqual(await side.locator("body.storskjerm").count(), 1);
    strictEqual(await side.evaluate(() => document.documentElement.scrollWidth - innerWidth), 0);
    await side.locator("#pres-avslutt").click();
    await side.locator('[data-sal-eks="minst"]').click();
    strictEqual((await side.locator("#e-sal-utfordring").textContent()).includes("Challenge solved"), true);
    await side.locator('[data-valg="motstrid-26"]').click();
    strictEqual((await side.locator("#e-valg-dom").textContent()).includes("Constitutional deadlock"), true);
    await side.locator(".quiz-valg button").first().click();
    strictEqual((await side.locator("#e-quiz-poeng").textContent()).includes("1 correct of 1"), true);

    // Milepæl 11: saksnotat om § 97. Ny sak, variant, lagring, gjenåpning og frakoblet notat.
    {
      const { mkdtempSync, rmSync, readFileSync } = require("node:fs");
      const { tmpdir } = require("node:os");
      const nedlast = mkdtempSync(join(tmpdir(), "grunnleanen-sak-"));
      try {
        await åpne("sak.html");
        const nå = () => side.locator("#seks-utfall tr.naa td").allTextContents();
        strictEqual(await side.locator("#tittel").inputValue(), "Pensjonist A: endret regulering av løpende pensjon");
        deepStrictEqual(await nå(), ["Nei", "Nei", "Nei", "Ja"]);
        strictEqual(await side.locator("#seks-utfall tr").count(), 7);
        strictEqual((await side.locator("#avvik").textContent()).startsWith("Alle momentene er like"), true);
        strictEqual(await side.locator("#moment-element .argument").count(), 2);
        strictEqual(await side.locator('#moment-element a[href="#avsnitt-76"]').count() >= 1, true);
        strictEqual(await side.locator("#avsnitt-66").count(), 1);
        await side.locator("#utfall details.bevisspor > summary").click();
        strictEqual((await side.locator("#utfall details.bevisspor").textContent()).includes("faktaBrukesIkke"), true);

        await side.getByRole("button", { name: "Ukjent variant" }).click();
        strictEqual((await side.locator("#avvik").textContent()).startsWith("1 av 7"), true);
        strictEqual(await side.locator("#moment-varsel.avvik").count(), 1);
        strictEqual(await side.locator("#moment-avvik, .moment.avvik").count(), 1);
        strictEqual((await side.locator("#merker-varsel").textContent()).includes("Endret fra eksempelsaken"), true);
        strictEqual(await side.locator("#arg-for-varsel").getAttribute("data-stotte"), "støttet");
        deepStrictEqual(await nå(), ["Ukjent", "Nei", "Nei", "Ukjent"]);

        await side.locator('input[name="lagring"][value="nettleser"]').check();
        await side.reload({ waitUntil: "networkidle" });
        strictEqual(await side.locator("#tittel").inputValue(), "Pensjonist A, variant: endringen kom uten forvarsel");
        strictEqual((await side.locator("#melding").textContent()).includes("hentet fra denne nettleseren"), true);
        await side.locator("label.s-ja").click();
        await side.locator("#sak-reist").check();
        deepStrictEqual(await nå(), ["Ja", "Ja", "Ja", "Nei"]);

        const [fil] = await Promise.all([side.waitForEvent("download"), side.locator("#last-ned").click()]);
        const saksfil = join(nedlast, "sak.json");
        await fil.saveAs(saksfil);
        await side.getByRole("button", { name: "Ny sak" }).click();
        strictEqual(await side.locator("#tittel").inputValue(), "Ny sak");
        strictEqual((await side.locator("#avvik").textContent()).startsWith("7 av 7"), true);
        deepStrictEqual(await nå(), ["Ukjent", "Nei", "Nei", "Ukjent"]);
        await side.locator("#aapne-fil").setInputFiles(saksfil);
        await side.locator("#melding", { hasText: "er åpnet" }).waitFor();
        strictEqual(await side.locator("#tittel").inputValue(), "Pensjonist A, variant: endringen kom uten forvarsel");
        deepStrictEqual(await nå(), ["Ja", "Ja", "Ja", "Nei"]);
        strictEqual(JSON.parse(readFileSync(saksfil, "utf8")).vurdering, "ja");

        const [notat] = await Promise.all([side.waitForEvent("download"), side.locator("#eksporter").click()]);
        const notatfil = join(nedlast, "saksnotat.html");
        await notat.saveAs(notatfil);
        await side.locator('input[name="lagring"][value="ingen"]').check();
        strictEqual(await side.evaluate(() => localStorage.getItem("grunnleanen.sak.v1")), null);
        await side.goto(pathToFileURL(notatfil).href, { waitUntil: "networkidle" });
        strictEqual(await side.locator("h1").textContent(), "Pensjonist A, variant: endringen kom uten forvarsel");
        strictEqual(await side.locator("script, link").count(), 0);
        strictEqual(await side.locator("#belegg-b2").count(), 1);
        strictEqual(await side.locator("#avsnitt-98").count(), 1);
        strictEqual((await side.textContent("body")).includes("Grunnloven.Saksnotat.faktaBrukesIkke"), true);
        await side.locator('a[href="#belegg-b2"]').first().click();
        strictEqual(await side.evaluate(() => location.hash), "#belegg-b2");
      } finally {
        rmSync(nedlast, { recursive: true, force: true });
      }
    }

    deepStrictEqual(feil, []);
    console.log("Nettsidene virker frakoblet ved 360, 1251 og 1280 piksler. Søk, filter, bevisviser, selvendring, engelsk side, artikkel, enkelt.html, explore.html og saksnotatet er prøvd.");
  } finally {
    await nettleser.close();
  }
}
kontroller().catch(e => { console.error(e); process.exitCode = 1; });
