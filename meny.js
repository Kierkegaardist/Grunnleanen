// Felles navigasjon for de lokale sidene.
(() => {
  const sider = {
    oversikt: "Grunnloven", funn: "Funn", votering: "Votering", selvendring: "Selvendring",
    lovgang: "Lovgang", statsrad: "Statsråd", arv: "Arvefølge",
    valg: "Valg", rettigheter: "Rettigheter"
  };
  const topp = document.createElement("div");
  topp.className = "topp";
  topp.innerHTML = `<div class="menyrad">
    <a class="merkevare" href="index.html"><img src="flagg.svg" width="36" height="26" alt="">Grunnleanen</a>
    <button aria-controls="meny" aria-expanded="false">Meny <svg width="20" height="16" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M1 2H19 M1 8H19 M1 14H19"/></svg></button>
    <nav id="meny" aria-label="Hovedmeny"></nav></div>`;
  if (document.body.dataset.side === "index") topp.querySelector(".merkevare").setAttribute("aria-current", "page");
  const meny = topp.querySelector("nav");
  for (const [id, tekst] of Object.entries(sider)) {
    const a = document.createElement("a");
    a.href = id + ".html";
    a.textContent = tekst;
    if (document.body.dataset.side === id) a.setAttribute("aria-current", "page");
    meny.append(a);
  }
  const knapp = topp.querySelector("button");
  knapp.onclick = () => knapp.setAttribute("aria-expanded", knapp.getAttribute("aria-expanded") !== "true");
  topp.addEventListener("keydown", e => {
    if (e.key === "Escape" && knapp.getAttribute("aria-expanded") === "true") {
      knapp.setAttribute("aria-expanded", "false");
      knapp.focus();
    }
  });
  document.body.prepend(topp);

  const foto = ["votering", "lovgang", "valg", "statsrad"].includes(document.body.dataset.side);
  document.querySelector(".hode").classList.toggle("storting", foto);
  const kreditering = document.createElement("div");
  kreditering.innerHTML = foto
    ? 'Foto: <a href="https://commons.wikimedia.org/wiki/File:Norwegian_Parliament_-_Oslo.jpg">Norwegian Parliament – Oslo</a> av Guy Delsaut, <a href="https://creativecommons.org/licenses/by-sa/4.0/">CC BY-SA 4.0</a> (utsnitt).'
    : 'Maleri: <a href="https://commons.wikimedia.org/wiki/File:Eidsvoll_riksraad_1814.jpeg">Eidsvold 1814</a> av Oscar Wergeland (falt i det fri).';
  document.querySelector(".fot").append(kreditering);
})();
