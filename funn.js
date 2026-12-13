(() => {
  const sok = document.querySelector("#sok");
  const liste = document.querySelector("#liste");
  const normaliser = tekst => tekst.toLocaleLowerCase("nb").replace(/\s+/g, " ").trim();
  const rader = FUNN.map(({id, tittel, svar}) => {
    const rad = document.createElement("details");
    rad.id = id;
    const navn = document.createElement("summary");
    navn.textContent = tittel;
    const innhold = document.createElement("div");
    // Bare ferdig generert innhold fra prosjektets FUNN.md.
    innhold.innerHTML = svar;
    rad.append(navn, innhold);
    liste.append(rad);
    return { rad, tekst: normaliser(tittel + " " + innhold.textContent) };
  });
  function filtrer() {
    const q = normaliser(sok.value);
    let antall = 0;
    for (const { rad, tekst } of rader) {
      const nummer = /^\d+$/.test(rad.id);
      rad.hidden = /^\d+$/.test(q) ? rad.id !== q : !tekst.includes(q);
      if (nummer && !rad.hidden) antall++;
    }
    document.querySelector("#treff").textContent = antall + " av " + (rader.length - 2) + " spørsmål";
  }
  function visMål() {
    const valgt = rader.find(({rad}) => "#" + rad.id === location.hash);
    if (!valgt) return;
    if (valgt.rad.hidden) sok.value = "";
    filtrer();
    valgt.rad.open = true;
    valgt.rad.querySelector("summary").focus();
    valgt.rad.scrollIntoView();
  }
  sok.oninput = filtrer;
  sok.form.onreset = () => { sok.value = ""; filtrer(); };
  sok.form.onsubmit = e => {
    e.preventDefault();
    const første = liste.querySelector("details:not([hidden])");
    if (første) { location.hash = første.id; visMål(); }
  };
  window.addEventListener("hashchange", visMål);
  filtrer();
  visMål();
})();
