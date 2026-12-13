const hent = id => document.getElementById(id);

function vis() {
  const a = hent("første").valueAsNumber;
  const b = hent("andre").valueAsNumber;
  const tid = [2, Number(hent("tid").value), 3, 1];
  hent("a").value = a;
  hent("b").value = b;
  for (const streng of [false, true]) {
    const kort = hent(streng ? "streng" : "åpen");
    const første = vurderEndring(streng, true, 113, a, [1,3,2,1], true, true, true);
    const andre = første.tillatt && vurderEndring(streng, false, 113, b, tid, true, true, true);
    kort.className = "kort " + (andre.tillatt ? "ok" : "ikke");
    kort.querySelector(".dom").textContent = !første.tillatt ? "Senking avvist" :
      andre.tillatt ? "Begge vedtatt" : "Bare senking";
    kort.querySelector(".beskjed").textContent = !første.vern ? "Vernet stanser senkingen uansett stemmetall." :
      !første.flertall ? "Senkingen trenger 76 ja. Den kan ikke bruke sin egen terskel." :
      !andre.senere ? "Neste forslag kommer på samme storting som senkingen." :
      !andre.frist ? "Fjerde storting er etter fristen." :
      andre.tillatt ? "Den nye regelen gir nok stemmer i sak 2." : "Sak 2 trenger minst 57 ja.";
    if (window.Bevisspor) {
      window.Bevisspor.oppdater(kort, streng ? "selvendring.streng" : "selvendring.aapen", {
        detalj: `Valgte stemmer: ${a} ja i sak 1 og ${b} ja i sak 2.`
      });
    }
  }
  hent("referanse").textContent = `Med opprinnelig flertallskrav er ${b} ja i sak 2 ${b >= 76 ? "nok" : "for lite"}.`;
}

hent("valg").addEventListener("input", vis);
hent("valg").addEventListener("reset", () => requestAnimationFrame(vis));
hent("forsøk").onclick = () => {
  hent("første").value = hent("andre").value = 57;
  vis();
};
vis();
