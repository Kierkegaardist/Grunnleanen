// Felles navigasjon for de lokale sidene.
(() => {
  const side = document.body.dataset.side;
  const erEn = side === "en" || side === "explore";
  const ukFlagg = '<svg class="flagg-ikon" viewBox="0 0 60 36" width="21" height="14" aria-hidden="true"><rect width="60" height="36" fill="#012169"/><path d="M0 0L60 36M60 0L0 36" stroke="#fff" stroke-width="7.2"/><path d="M0 0L60 36M60 0L0 36" stroke="#c8102e" stroke-width="3.2"/><path d="M30 0V36M0 18H60" stroke="#fff" stroke-width="11"/><path d="M30 0V36M0 18H60" stroke="#c8102e" stroke-width="6.4"/></svg>';
  const noFlagg = '<svg class="flagg-ikon" viewBox="0 0 22 16" width="19" height="14" aria-hidden="true"><rect width="22" height="16" fill="#ba0c2f"/><path d="M8 0V16M0 8H22" stroke="#fff" stroke-width="4"/><path d="M8 0V16M0 8H22" stroke="#00205b" stroke-width="2"/></svg>';
  const sider = erEn
    ? {
      explore: "Guide", oversikt: "Grunnloven", funn: "Funn", artikkel: "Artikkel", votering: "Votering", selvendring: "Selvendring",
      lovgang: "Lovgang", statsrad: "Statsråd", arv: "Arvefølge",
      valg: "Valg", rettigheter: "Rettigheter", sak: "Saksnotat", tilstand: "Tilstandsmaskin", profiler: "Profiler", lovlag: "Lovlag", bevis: "Bevisviser", en: "EN"
    }
    : {
      enkelt: "Enkelt", oversikt: "Grunnloven", funn: "Funn", artikkel: "Artikkel", votering: "Votering", selvendring: "Selvendring",
      lovgang: "Lovgang", statsrad: "Statsråd", arv: "Arvefølge",
      valg: "Valg", rettigheter: "Rettigheter", sak: "Saksnotat", tilstand: "Tilstandsmaskin", profiler: "Profiler", lovlag: "Lovlag", bevis: "Bevisviser", en: "EN"
    };
  const topp = document.createElement("div");
  topp.className = "topp";
  const mobilSprak = erEn
    ? `<a class="mobil-flagg" lang="nb" hreflang="nb" title="Norsk utgave" aria-label="Norsk utgave">${noFlagg}<span>NO</span></a>`
    : `<a class="mobil-flagg" lang="en" hreflang="en" title="English version" aria-label="English version">${ukFlagg}<span>EN</span></a>`;
  topp.innerHTML = `<div class="menyrad">
    <a class="merkevare" href="index.html"><img src="logo.svg" width="36" height="36" alt="">Grunnleanen</a>
    <div class="mobil-handlinger">${mobilSprak}<button aria-controls="meny" aria-expanded="false">${erEn ? "Menu" : "Meny"} <svg width="20" height="16" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M1 2H19 M1 8H19 M1 14H19"/></svg></button></div>
    <nav id="meny" aria-label="${erEn ? "Main navigation" : "Hovedmeny"}"></nav></div>`;
  const merkeLenke = topp.querySelector(".merkevare");
  merkeLenke.href = erEn ? "en.html" : "index.html";
  const mobilLenke = topp.querySelector(".mobil-flagg");
  mobilLenke.href = erEn ? (side === "explore" ? "enkelt.html" : "index.html") : (side === "enkelt" ? "explore.html" : "en.html");
  if (side === "index") merkeLenke.setAttribute("aria-current", "page");
  const meny = topp.querySelector("nav");
  for (const [id, tekst] of Object.entries(sider)) {
    const a = document.createElement("a");
    a.href = id + ".html";
    if (id === "en") {
      a.className = "sprak-lenke";
      a.innerHTML = `${ukFlagg}<span>EN</span>`;
      a.lang = "en";
      a.hreflang = "en";
      a.title = "English version";
      a.setAttribute("aria-label", "English version");
    } else {
      a.textContent = tekst;
      if (erEn && id !== "explore") {
        a.lang = "nb";
        a.hreflang = "nb";
      }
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
