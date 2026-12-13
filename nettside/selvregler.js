// Første sak foreslår senking. Andre sak forutsetter at den første ble vedtatt.
function vurderEndring(streng, senk, t, j, [fp, fs, vp, vs], trykt, prinsipper, ånd) {
  const oppmøte = 3 * t >= 2 * 169;
  const minsteJa = senk ? Math.ceil(2 * t / 3) : Math.floor(t / 2) + 1;
  const flertall = t > 0 && j >= minsteJa;
  const frist = fs >= 1 && fs <= 3 && vs >= 1 && vs <= 3 && vp === fp + 1;
  const senere = senk || fp > 2 || (fp === 2 && fs > 1);
  const vern = !(streng && senk);
  const tillatt = j <= t && t <= 169 && oppmøte && flertall && frist && senere &&
    trykt && prinsipper && ånd && vern;
  return { oppmøte, minsteJa, flertall, frist, senere, vern, tillatt };
}

if (typeof module !== "undefined") module.exports = { vurderEndring };
