// Felles navigasjon for de lokale sidene.
(() => {
  const side = document.body.dataset.side;
  const erEn = side === "en";
  const sider = {
    enkelt: "Enkelt", oversikt: "Grunnloven", funn: "Funn", artikkel: "Artikkel", votering: "Votering", selvendring: "Selvendring",
    lovgang: "Lovgang", statsrad: "Statsråd", arv: "Arvefølge",
    valg: "Valg", rettigheter: "Rettigheter", tilstand: "Tilstandsmaskin", profiler: "Profiler", lovlag: "Lovlag", bevis: "Bevisviser", en: "EN"
  };
  const topp = document.createElement("div");
  topp.className = "topp";
  topp.innerHTML = `<div class="menyrad">
    <a class="merkevare" href="index.html"><img src="logo.svg" width="36" height="36" alt="">Grunnleanen</a>
    <button aria-controls="meny" aria-expanded="false">${erEn ? "Menu" : "Meny"} <svg width="20" height="16" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M1 2H19 M1 8H19 M1 14H19"/></svg></button>
    <nav id="meny" aria-label="${erEn ? "Main navigation" : "Hovedmeny"}"></nav></div>`;
  if (side === "index") topp.querySelector(".merkevare").setAttribute("aria-current", "page");
  const meny = topp.querySelector("nav");
  for (const [id, tekst] of Object.entries(sider)) {
    const a = document.createElement("a");
    a.href = id + ".html";
    a.textContent = tekst;
    if (id === "en") {
      a.className = "sprak-lenke";
      a.lang = "en";
      a.hreflang = "en";
      a.title = "English overview";
      a.setAttribute("aria-label", "English overview");
    } else if (erEn) {
      a.lang = "nb";
      a.hreflang = "nb";
    }
    if (side === id) a.setAttribute("aria-current", "page");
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

  const foto = ["votering", "lovgang", "valg", "statsrad"].includes(side);
  const hode = document.querySelector(".hode");
  hode.classList.toggle("storting", foto);
  const tittel = hode.querySelector("h1");
  if (tittel) {
    const flertall = ["votering", "selvendring", "lovgang", "valg", "statsrad"].includes(side);
    const merke = document.createElement("img");
    merke.className = "hode-merke";
    merke.alt = "";
    merke.src = (side === "index" || erEn) ? "logo.svg" : flertall ? "merke-flertall-lys.svg" : "merke-paragraf.svg";
    merke.width = side === "index" ? 76 : 52;
    merke.height = merke.width;
    const rad = document.createElement("div");
    rad.className = "hode-tittel";
    tittel.before(rad);
    rad.append(merke, tittel);
  }
  const kreditering = document.createElement("div");
  kreditering.innerHTML = erEn
    ? 'Painting: <a href="https://commons.wikimedia.org/wiki/File:Eidsvoll_riksraad_1814.jpeg">Eidsvold 1814</a> by Oscar Wergeland (public domain).'
    : foto
      ? 'Foto: <a href="https://commons.wikimedia.org/wiki/File:Norwegian_Parliament_-_Oslo.jpg">Norwegian Parliament – Oslo</a> av Guy Delsaut, <a href="https://creativecommons.org/licenses/by-sa/4.0/">CC BY-SA 4.0</a> (utsnitt).'
      : 'Maleri: <a href="https://commons.wikimedia.org/wiki/File:Eidsvoll_riksraad_1814.jpeg">Eidsvold 1814</a> av Oscar Wergeland (falt i det fri).';
  const fot = document.querySelector(".fot");
  const om = document.createElement("div");
  om.className = "fot-om";
  om.append(...fot.childNodes, kreditering);
  const signatur = document.createElement("div");
  signatur.className = "signatur";
  signatur.innerHTML = erEn
    ? `<p>Created by <a href="https://github.com/Kierkegaardist">Kierkegaardist</a><br>
    <a href="https://github.com/Kierkegaardist/Grunnleanen">Source code on GitHub</a></p>
    <a class="kofi" href="https://ko-fi.com/kierkegaardist"><svg width="22" height="18" viewBox="0 0 22 18" fill="none"
      stroke="currentColor" stroke-width="1.8" stroke-linejoin="round" aria-hidden="true"><path d="M2 5h13v6a5 5 0 0 1-5 5H7a5 5 0 0 1-5-5z"/>
      <path d="M15 7h2a2.5 2.5 0 0 1 0 5h-2.4M6 1.5v1.5M9.5 1v2M13 1.5V3"/></svg>Buy a coffee</a>`
    : `<p>Laget av <a href="https://github.com/Kierkegaardist">Kierkegaardist</a><br>
    <a href="https://github.com/Kierkegaardist/Grunnleanen">Kildekoden på GitHub</a></p>
    <a class="kofi" href="https://ko-fi.com/kierkegaardist"><svg width="22" height="18" viewBox="0 0 22 18" fill="none"
      stroke="currentColor" stroke-width="1.8" stroke-linejoin="round" aria-hidden="true"><path d="M2 5h13v6a5 5 0 0 1-5 5H7a5 5 0 0 1-5-5z"/>
      <path d="M15 7h2a2.5 2.5 0 0 1 0 5h-2.4M6 1.5v1.5M9.5 1v2M13 1.5V3"/></svg>Spander en kaffe</a>`;
  fot.append(om, signatur);
})();
