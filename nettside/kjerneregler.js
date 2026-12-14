/* Grunnlovskjernen: en nøyaktig speiling av Grunnloven/Kjerne.lean.
   Hver funksjon her svarer til definisjonen med samme navn i Lean.
   Tilstander er rene dataobjekter. utførSteg endrer aldri tilstanden den får,
   men returnerer en ny dyp kopi (eller null når handlingen er ulovlig). */
(function () {
  "use strict";

  /* ---------- Hjelpere for Nat, Bool og kopiering ---------- */

  function erNat(n) { return typeof n === "number" && Number.isInteger(n) && n >= 0; }
  function nat(n, navn) {
    if (!erNat(n)) throw new TypeError(navn + " må være et naturlig tall, fikk " + n);
    return n;
  }
  function bool(b, navn) {
    if (typeof b !== "boolean") throw new TypeError(navn + " må være true eller false, fikk " + b);
    return b;
  }
  /** Lean-subtraksjon på Nat: stopper på 0. */
  function minusNat(a, b) { return Math.max(0, a - b); }
  function kopi(x) { return JSON.parse(JSON.stringify(x)); }

  /* ---------- Konstruktører for sumtyper ---------- */

  var Valg = {
    førValg: function () { return { type: "førValg" }; },
    stemmerAvgitt: function (k) { return { type: "stemmerAvgitt", kvalifisertePartier: nat(k, "kvalifisertePartier") }; },
    oppgjort: function (m) { return { type: "oppgjort", mandater: nat(m, "mandater") }; },
    konstituert: function () { return { type: "konstituert" }; }
  };
  var Lov = {
    ingenSak: function () { return { type: "ingenSak" }; },
    foreslått: function (f) { return { type: "foreslått", forslagsrett: bool(f, "forslagsrett") }; },
    førsteVedtak: function (d) { return { type: "førsteVedtak", dagerMellom: nat(d, "dagerMellom") }; },
    forelagt: function (u) { return { type: "forelagt", unntak79: bool(u, "unntak79") }; },
    returnert: function (u) { return { type: "returnert", unntak79: bool(u, "unntak79") }; },
    lovMedSanksjon: function () { return { type: "lovMedSanksjon" }; },
    lovUtenSanksjon79: function () { return { type: "lovUtenSanksjon79" }; },
    forkastet: function () { return { type: "forkastet" }; }
  };
  var Sak = {
    ingenSak: function () { return { type: "ingenSak" }; },
    pågående: function (f) { return { type: "pågående", frist: nat(f, "frist") }; },
    avgjortITide: function () { return { type: "avgjortITide" }; }
  };

  /* ---------- 3. Tid og valgperioder ---------- */

  /** § 121 første ledd: 1., 2. eller 3. storting. */
  function innenGrunnlovsfrist(v) { return 1 <= v.storting && v.storting <= 3; }

  /** 1.→2.→3.→4. storting, og fra 4. til 1. i neste periode. */
  function nesteStorting(v) {
    return v.storting < 4
      ? { periode: v.periode, storting: v.storting + 1 }
      : { periode: v.periode + 1, storting: 1 };
  }

  /* ---------- 5. Kongen ---------- */

  /** §§ 40 og 41: hvem som utøver regjeringsmakten nå. */
  function aktivUtøver(k) {
    if (!k.myndig) return "statsrådet";
    if (!(k.syk || (k.utenlands && !k.iFelt))) return "kongen";
    if (k.nærmesteMyndig && k.nærmesteKan) return "nærmesteArving";
    if (k.barnErNeste && k.barnMyndig && k.barnKan) return "arvingensBarn";
    return "statsrådet";
  }

  /** §§ 9 og 44: Kongen eller en arveberettiget regent plikter å avlegge ed. */
  function kreverEd(k) { return aktivUtøver(k) !== "statsrådet" && !k.edAvlagt; }

  /* ---------- 5. Statsrådet ---------- */

  /** § 12: minst åtte ordinære medlemmer, nøyaktig én statsminister. */
  function gyldigStørrelse(r) { return 8 <= r.ordinære && r.statsministre === 1; }

  /** § 27: over halvparten må være til stede. */
  function beslutningsdyktig(r) { return r.ordinære < 2 * r.møtt && r.møtt <= r.ordinære; }

  /** § 29: minste antall som må konstitueres. Nat-subtraksjon. */
  function manglerTilBeslutning(r) { return minusNat(Math.floor(r.ordinære / 2) + 1, r.møtt); }

  function rammetAvMistillit(r) { return r.mistillit !== "ingen"; }

  /** Ikke sperret av §§ 12, 15 eller 27. */
  function fungerende(r) {
    return gyldigStørrelse(r) && beslutningsdyktig(r) && !r.fratrådt && !rammetAvMistillit(r);
  }

  /* ---------- 5. Stortinget, lovgangen og domstolene ---------- */

  function erKonstituert(st) { return st.valg.type === "konstituert" && st.samlet; }

  function erLov(l) { return l.type === "lovMedSanksjon" || l.type === "lovUtenSanksjon79"; }

  function erAvsluttet(l) { return erLov(l) || l.type === "forkastet"; }

  /** § 88: justitiarius og 4–21 andre medlemmer (5–22). */
  function gyldigHøyesterett(d) { return 5 <= d.høyesterettAntall && d.høyesterettAntall <= 22; }

  /** § 95: klokken kan ikke passere fristen for en uavgjort sak. */
  function kanGåTilNesteDag(s) {
    var sak = s.domstol.aktivSak;
    return sak.type === "pågående" ? s.tid.dag < sak.frist : true;
  }

  /** §§ 73 og 121: minst 113 av 169 til stede, minst 2/3 ja. */
  function grunnlovsTallkrav(tilStede, ja) {
    return 113 <= tilStede && tilStede <= 169 && ja <= tilStede && 2 * tilStede <= 3 * ja;
  }

  /* ---------- Standardtilstand ---------- */

  function standardTilstand() {
    return {
      tid: { dag: 0, valgperiode: { periode: 1, storting: 1 }, dato: { år: 2026, måned: 10, dag: 1 } },
      konge: {
        myndig: true, utenlands: false, iFelt: false, syk: false,
        nærmesteKan: true, nærmesteMyndig: true,
        barnErNeste: true, barnKan: true, barnMyndig: true,
        edAvlagt: true, innkaltStorting: true, dagerSidenDød: 0
      },
      regjering: {
        ordinære: 10, statsministre: 1, møtt: 10, lovligForfall: true,
        statsministerTilStede: true, mistillit: "ingen", avskjedSøkt: false, fratrådt: false
      },
      storting: {
        valg: Valg.konstituert(), samlet: true, sesjonAvsluttet: false,
        tilStede: 169, grunnlovsforslagPeriode: null
      },
      lov: Lov.ingenSak(),
      domstol: {
        høyesterettAntall: 20, ledigeDommere: 1, innstillingKlar: null,
        aktivSak: Sak.ingenSak(), riksrettAnlagt: false,
        riksrettTiltaltBlantFem: false, riksrettStreng: true
      },
      // § 17 og beredskapsloven § 3 (Kjerne.KriseTilstand).
      krise: { krigEllerKrigsfare: false, provisorisk17Aktiv: false, beredskap3Aktiv: false }
    };
  }

  /* ---------- Handlinger ---------- */

  /** Parametrene til hver handling, i samme rekkefølge som i Lean. */
  var PARAMETRE = {
    avholdValg: [["kvalifisertePartier", "nat"]],
    gjennomførValgoppgjør: [],
    konstituerStortinget: [],
    konstituerStatsråder: [["tillegg", "nat"]],
    vedtaMistillit: [["samlet", "bool"]],
    søkAvskjed: [],
    innvilgAvskjed: [],
    utnevnNyttStatsråd: [["antall", "nat"]],
    fremLovforslag: [["forslagsrett", "bool"]],
    vedtaLovFørsteGang: [["dagerMellom", "nat"]],
    foreleggLov: [["unntak79", "bool"]],
    sanksjonerLov: [["kontrasignertRiktig", "bool"], ["nødvendigForretning", "bool"]],
    returnerLov: [],
    avsluttSesjon: [],
    reisRettssak: [["frist", "nat"]],
    utnevnDommer: [],
    avgjørSak: [],
    anleggRiksrett: [["iKretsen", "bool"], ["innenForeldelse", "bool"]],
    avsluttRiksrett: [],
    avleggEd: [],
    innkallStortingetVedDød: [["avHøyesterett", "bool"]],
    fremGrunnlovsforslag: [],
    vedtaGrunnlovsendring: [["tilStede", "nat"], ["ja", "nat"], ["eksterneVilkår", "bool"]],
    utstedProvisorisk17: [["innenfor17", "bool"], ["striderMotLov", "bool"], ["striderMotGrunnlov", "bool"]],
    utstedBeredskapsforskrift3: [["striderMotGrunnlov", "bool"]],
    opphevKrisetiltak: [],
    gåTilNesteDag: [],
    gåTilNesteStorting: []
  };

  /** Lag en handling: handling("sanksjonerLov", true, false). */
  function handling(type) {
    var spek = PARAMETRE[type];
    if (!spek) throw new TypeError("Ukjent handling: " + type);
    if (arguments.length - 1 !== spek.length) throw new TypeError(type + " tar " + spek.length + " argumenter");
    var h = { type: type };
    for (var i = 0; i < spek.length; i++) {
      var v = arguments[i + 1];
      h[spek[i][0]] = spek[i][1] === "nat" ? nat(v, spek[i][0]) : bool(v, spek[i][0]);
    }
    return h;
  }

  function sjekkHandling(h) {
    var spek = h && PARAMETRE[h.type];
    if (!spek) throw new TypeError("Ukjent handling: " + (h && h.type));
    spek.forEach(function (p) { p[1] === "nat" ? nat(h[p[0]], p[0]) : bool(h[p[0]], p[0]); });
  }

  /** Hvilket statsorgan som utfører handlingen (Handling.organ). */
  function organ(h) {
    switch (h.type) {
      case "konstituerStatsråder": case "innvilgAvskjed": case "utnevnNyttStatsråd":
      case "sanksjonerLov": case "returnerLov": case "utnevnDommer": case "avleggEd":
      case "utstedProvisorisk17": case "utstedBeredskapsforskrift3":
        return "kongen";
      case "søkAvskjed": return "statsrådet";
      case "reisRettssak": case "avgjørSak": return "høyesterett";
      case "avsluttRiksrett": return "riksretten";
      case "innkallStortingetVedDød": return h.avHøyesterett ? "høyesterett" : "statsrådet";
      default: return "stortinget";
    }
  }

  /* ---------- Den globale overgangsfunksjonen ---------- */

  /** Kjerne.utførSteg: ny tilstand når h er grunnlovsmessig i s, ellers null. */
  function utførSteg(s, h) {
    sjekkHandling(h);
    var n = kopi(s);
    var st = s.storting, r = s.regjering, d = s.domstol, k = s.konge, kr = s.krise;

    switch (h.type) {
      case "avholdValg":
        if (st.valg.type !== "førValg") return null;
        n.storting.valg = Valg.stemmerAvgitt(h.kvalifisertePartier);
        n.storting.samlet = false;
        return n;

      case "gjennomførValgoppgjør":
        // §§ 57 og 59: krever minst ett parti som kvalifiserer til utjevning (funn 145).
        if (st.valg.type !== "stemmerAvgitt" || !(0 < st.valg.kvalifisertePartier)) return null;
        n.storting.valg = Valg.oppgjort(169);
        return n;

      case "konstituerStortinget":
        // §§ 57, 67 og 68.
        if (!(st.valg.type === "oppgjort" && st.valg.mandater === 169)) return null;
        n.storting.valg = Valg.konstituert();
        n.storting.samlet = true;
        n.storting.sesjonAvsluttet = false;
        n.storting.tilStede = 169;
        // § 17: en provisorisk anordning gjelder bare til neste storting.
        n.krise.provisorisk17Aktiv = false;
        return n;

      case "konstituerStatsråder":
        // §§ 12, 27 og 29.
        if (!(gyldigStørrelse(r) && r.lovligForfall && 0 < h.tillegg &&
              r.møtt + h.tillegg <= r.ordinære && !r.fratrådt)) return null;
        n.regjering.møtt = r.møtt + h.tillegg;
        return n;

      case "vedtaMistillit":
        // § 15 første ledd.
        if (!(erKonstituert(st) && !st.sesjonAvsluttet && !r.fratrådt && r.mistillit === "ingen")) return null;
        n.regjering.mistillit = h.samlet ? "samlet" : "egen";
        n.regjering.avskjedSøkt = false;
        return n;

      case "søkAvskjed":
        if (!(rammetAvMistillit(r) && !r.avskjedSøkt && !r.fratrådt)) return null;
        n.regjering.avskjedSøkt = true;
        return n;

      case "innvilgAvskjed":
        if (!(rammetAvMistillit(r) && r.avskjedSøkt && !r.fratrådt)) return null;
        n.regjering.fratrådt = true;
        return n;

      case "utnevnNyttStatsråd":
        // § 12.
        if (!(r.fratrådt && 8 <= h.antall)) return null;
        n.regjering = {
          ordinære: h.antall, statsministre: 1, møtt: h.antall, lovligForfall: true,
          statsministerTilStede: true, mistillit: "ingen", avskjedSøkt: false, fratrådt: false
        };
        return n;

      case "fremLovforslag":
        // § 76 første ledd. Resultatet er alltid foreslått(true), som i Lean.
        if (!(erKonstituert(st) && !st.sesjonAvsluttet && s.lov.type === "ingenSak" && h.forslagsrett)) return null;
        n.lov = Lov.foreslått(true);
        return n;

      case "vedtaLovFørsteGang":
        // § 76 andre ledd.
        if (!(erKonstituert(st) && !st.sesjonAvsluttet &&
              s.lov.type === "foreslått" && s.lov.forslagsrett === true && 3 <= h.dagerMellom)) return null;
        n.lov = Lov.førsteVedtak(h.dagerMellom);
        return n;

      case "foreleggLov":
        // §§ 76–77.
        if (s.lov.type !== "førsteVedtak") return null;
        if (!(erKonstituert(st) && !st.sesjonAvsluttet && 3 <= s.lov.dagerMellom)) return null;
        n.lov = Lov.forelagt(h.unntak79);
        return n;

      case "sanksjonerLov":
        // §§ 78, 12, 15, 27 og 31.
        if (s.lov.type !== "forelagt") return null;
        if (!(!st.sesjonAvsluttet && gyldigStørrelse(r) && beslutningsdyktig(r) && !r.fratrådt &&
              (!rammetAvMistillit(r) || h.nødvendigForretning) && h.kontrasignertRiktig)) return null;
        n.lov = Lov.lovMedSanksjon();
        return n;

      case "returnerLov":
        // § 78.
        if (s.lov.type !== "forelagt" || st.sesjonAvsluttet) return null;
        n.lov = Lov.returnert(s.lov.unntak79);
        return n;

      case "avsluttSesjon":
        // §§ 79 og 80.
        if (!(erKonstituert(st) && !st.sesjonAvsluttet)) return null;
        n.storting.sesjonAvsluttet = true;
        if (s.lov.type === "forelagt" || s.lov.type === "returnert") {
          n.lov = s.lov.unntak79 ? Lov.lovUtenSanksjon79() : Lov.forkastet();
        }
        return n;

      case "reisRettssak":
        // § 95.
        if (d.aktivSak.type === "pågående") return null;
        if (!(s.tid.dag <= h.frist)) return null;
        n.domstol.aktivSak = Sak.pågående(h.frist);
        return n;

      case "utnevnDommer":
        // § 90 første ledd.
        if (d.innstillingKlar === null || !(d.innstillingKlar <= s.tid.dag)) return null;
        n.domstol.ledigeDommere = d.ledigeDommere + 1;
        return n;

      case "avgjørSak":
        // §§ 90 og 95 (funn 137).
        if (d.aktivSak.type !== "pågående") return null;
        if (!(0 < d.ledigeDommere && s.tid.dag <= d.aktivSak.frist)) return null;
        n.domstol.aktivSak = Sak.avgjortITide();
        return n;

      case "anleggRiksrett":
        // §§ 86, 88 og 95.
        if (!(erKonstituert(st) && !d.riksrettAnlagt && h.iKretsen && h.innenForeldelse &&
              gyldigHøyesterett(d) && (!d.riksrettStreng || !d.riksrettTiltaltBlantFem))) return null;
        n.domstol.riksrettAnlagt = true;
        return n;

      case "avsluttRiksrett":
        if (!d.riksrettAnlagt) return null;
        n.domstol.riksrettAnlagt = false;
        return n;

      case "avleggEd":
        // §§ 9 og 44.
        if (!kreverEd(k)) return null;
        n.konge.edAvlagt = true;
        return n;

      case "innkallStortingetVedDød":
        // §§ 39 og 46.
        if (!(!k.myndig && !k.innkaltStorting && (!h.avHøyesterett || 28 <= k.dagerSidenDød))) return null;
        n.konge.innkaltStorting = true;
        n.storting.samlet = true;
        return n;

      case "fremGrunnlovsforslag":
        // § 121 første ledd.
        if (!(erKonstituert(st) && !st.sesjonAvsluttet &&
              innenGrunnlovsfrist(s.tid.valgperiode) && st.grunnlovsforslagPeriode === null)) return null;
        n.storting.grunnlovsforslagPeriode = s.tid.valgperiode.periode;
        return n;

      case "vedtaGrunnlovsendring":
        // §§ 73 og 121.
        if (st.grunnlovsforslagPeriode === null) return null;
        if (!(erKonstituert(st) && !st.sesjonAvsluttet &&
              innenGrunnlovsfrist(s.tid.valgperiode) &&
              s.tid.valgperiode.periode === st.grunnlovsforslagPeriode + 1 &&
              grunnlovsTallkrav(h.tilStede, h.ja) && h.eksterneVilkår)) return null;
        n.storting.grunnlovsforslagPeriode = null;
        return n;

      case "utstedProvisorisk17":
        // § 17: Stortinget ikke samlet, fungerende statsråd, innenfor området, aldri mot lov eller Grunnloven.
        if (!(!st.samlet && fungerende(r) && !kr.provisorisk17Aktiv &&
              h.innenfor17 && !h.striderMotLov && !h.striderMotGrunnlov)) return null;
        n.krise.provisorisk17Aktiv = true;
        return n;

      case "utstedBeredskapsforskrift3":
        // Beredskapsloven § 3: krig eller krigsfare, fungerende statsråd, aldri mot Grunnloven.
        if (!(kr.krigEllerKrigsfare && fungerende(r) && !kr.beredskap3Aktiv && !h.striderMotGrunnlov)) return null;
        n.krise.beredskap3Aktiv = true;
        return n;

      case "opphevKrisetiltak":
        // Beredskapsloven § 3 andre ledd (Stortingets opphevelsesrett) og oppheving av § 17-anordning.
        if (!(erKonstituert(st) && !st.sesjonAvsluttet && (kr.provisorisk17Aktiv || kr.beredskap3Aktiv))) return null;
        n.krise.provisorisk17Aktiv = false;
        n.krise.beredskap3Aktiv = false;
        return n;

      case "gåTilNesteDag":
        // § 95.
        if (!kanGåTilNesteDag(s)) return null;
        n.tid.dag = s.tid.dag + 1;
        if (!k.myndig && !k.innkaltStorting) n.konge.dagerSidenDød = k.dagerSidenDød + 1;
        return n;

      case "gåTilNesteStorting":
        if (!(st.valg.type === "konstituert" && st.sesjonAvsluttet)) return null;
        n.tid.valgperiode = nesteStorting(s.tid.valgperiode);
        n.storting.samlet = true;
        n.storting.sesjonAvsluttet = false;
        if (erAvsluttet(s.lov)) n.lov = Lov.ingenSak();
        // § 17: provisoriske anordninger faller bort; beredskapsforskrifter står til de oppheves.
        n.krise.provisorisk17Aktiv = false;
        return n;
    }
    throw new TypeError("Ukjent handling: " + h.type);
  }

  function kanUtføre(s, h) { return utførSteg(s, h) !== null; }

  /** Kjerne.utførSti: brett utførSteg over en liste handlinger. */
  function utførSti(s, hs) {
    var nå = kopi(s);
    for (var i = 0; i < hs.length; i++) {
      nå = utførSteg(nå, hs[i]);
      if (nå === null) return null;
    }
    return nå;
  }

  /* ---------- Klassifisering ---------- */

  function klassifiserTilstand(s) {
    var sak = s.domstol.aktivSak;
    if (s.storting.valg.type === "stemmerAvgitt" && s.storting.valg.kvalifisertePartier === 0) return "vranglåsValg145";
    if (sak.type === "pågående" && sak.frist < s.tid.dag) return "vranglåsFristBrutt";
    if (sak.type === "pågående" && s.domstol.ledigeDommere === 0 &&
        (s.domstol.innstillingKlar === null || sak.frist < s.domstol.innstillingKlar)) return "vranglåsDommer137";
    if (!fungerende(s.regjering) || kreverEd(s.konge) ||
        (!s.konge.myndig && !s.konge.innkaltStorting) || !erKonstituert(s.storting)) return "løsbarSperre";
    return "livlig";
  }

  /* ---------- Sperregrunner (for grensesnittet) ----------
     Lister hvert vilkår i utførSteg som ikke er oppfylt, i samme rekkefølge som i Lean.
     Tom liste betyr nøyaktig at utførSteg(s, h) !== null (prøves i kontrollen). */

  function sperregrunner(s, h) {
    sjekkHandling(h);
    var g = [];
    var st = s.storting, r = s.regjering, d = s.domstol, k = s.konge, kr = s.krise;
    function krav(ok, tekst) { if (!ok) g.push(tekst); }
    var konst = function () { krav(erKonstituert(st), "Stortinget er ikke lovlig konstituert og samlet (§§ 67, 68)."); };
    var åpen = function () { krav(!st.sesjonAvsluttet, "Sesjonen er avsluttet (§§ 79, 80)."); };

    switch (h.type) {
      case "avholdValg":
        krav(st.valg.type === "førValg", "Valget er allerede holdt i denne perioden (§ 54)."); break;
      case "gjennomførValgoppgjør":
        if (st.valg.type !== "stemmerAvgitt") g.push("Ingen avgitte stemmer venter på oppgjør (§ 59).");
        else krav(0 < st.valg.kvalifisertePartier,
          "Intet parti kvalifiserer til utjevningsmandat, så 169 mandater kan ikke fordeles (§§ 57, 59, funn 145).");
        break;
      case "konstituerStortinget":
        krav(st.valg.type === "oppgjort" && st.valg.mandater === 169,
          "Konstituering krever et fullført valgoppgjør med 169 mandater (§§ 57, 67, 68)."); break;
      case "konstituerStatsråder":
        krav(gyldigStørrelse(r), "Statsrådet har ikke gyldig størrelse (§ 12).");
        krav(r.lovligForfall, "Fraværet er ikke lovlig forfall (§ 29).");
        krav(0 < h.tillegg, "Det må konstitueres minst én (§ 29).");
        krav(r.møtt + h.tillegg <= r.ordinære, "Alle plasser er allerede besatt (§ 29).");
        krav(!r.fratrådt, "Statsrådet har fratrådt (§ 15)."); break;
      case "vedtaMistillit":
        konst(); åpen();
        krav(!r.fratrådt, "Statsrådet har fratrådt (§ 15).");
        krav(r.mistillit === "ingen", "Det er allerede vedtatt mistillit (§ 15)."); break;
      case "søkAvskjed":
        krav(rammetAvMistillit(r), "Ingen mistillit er vedtatt (§ 15).");
        krav(!r.avskjedSøkt, "Avskjed er allerede søkt (§ 15).");
        krav(!r.fratrådt, "Statsrådet har fratrådt (§ 15)."); break;
      case "innvilgAvskjed":
        krav(rammetAvMistillit(r), "Ingen mistillit er vedtatt (§ 15).");
        krav(r.avskjedSøkt, "Ingen har søkt avskjed ennå (§ 15).");
        krav(!r.fratrådt, "Statsrådet har allerede fratrådt (§ 15)."); break;
      case "utnevnNyttStatsråd":
        krav(r.fratrådt, "Det sittende statsrådet har ikke fratrådt (§§ 12, 15).");
        krav(8 <= h.antall, "Et statsråd må ha minst åtte medlemmer (§ 12)."); break;
      case "fremLovforslag":
        konst(); åpen();
        krav(s.lov.type === "ingenSak", "Det verserer allerede en lovsak (§ 76).");
        krav(h.forslagsrett, "Forslagsstilleren mangler forslagsrett (§ 76)."); break;
      case "vedtaLovFørsteGang":
        konst(); åpen();
        krav(s.lov.type === "foreslått" && s.lov.forslagsrett === true, "Det finnes ikke noe lovforslag å behandle (§ 76).");
        krav(3 <= h.dagerMellom, "Det må gå minst tre dager mellom behandlingene (§ 76)."); break;
      case "foreleggLov":
        if (s.lov.type !== "førsteVedtak") { g.push("Ingen vedtatt lovbeslutning venter på å bli forelagt Kongen (§ 77)."); break; }
        konst(); åpen();
        krav(3 <= s.lov.dagerMellom, "Det gikk færre enn tre dager mellom behandlingene (§ 76)."); break;
      case "sanksjonerLov":
        if (s.lov.type !== "forelagt") { g.push("Ingen lovbeslutning er forelagt Kongen (§ 78)."); break; }
        åpen();
        krav(gyldigStørrelse(r), "Statsrådet har færre enn åtte medlemmer eller ikke én statsminister (§ 12).");
        krav(beslutningsdyktig(r), "Statsrådet er ikke beslutningsdyktig: høyst halvparten er til stede (§ 27).");
        krav(!r.fratrådt, "Statsrådet har fratrådt, og ingen kan kontrasignere (§§ 15, 31).");
        krav(!rammetAvMistillit(r) || h.nødvendigForretning,
          "Statsrådet er rammet av mistillit og kan bare utføre nødvendige forretninger (§ 15).");
        krav(h.kontrasignertRiktig, "Beslutningen er ikke riktig kontrasignert (§ 31)."); break;
      case "returnerLov":
        krav(s.lov.type === "forelagt", "Ingen lovbeslutning er forelagt Kongen (§ 78).");
        åpen(); break;
      case "avsluttSesjon":
        konst(); åpen(); break;
      case "reisRettssak":
        krav(d.aktivSak.type !== "pågående", "En sak verserer allerede (§ 95).");
        krav(s.tid.dag <= h.frist, "Fristen er allerede passert (§ 95)."); break;
      case "utnevnDommer":
        if (d.innstillingKlar === null) g.push("Ingen innstilling foreligger, og fast utnevnelse krever innstilling (§ 90).");
        else krav(d.innstillingKlar <= s.tid.dag, "Innstillingen foreligger først dag " + d.innstillingKlar + " (§ 90).");
        break;
      case "avgjørSak":
        if (d.aktivSak.type !== "pågående") { g.push("Ingen sak verserer (§ 95)."); break; }
        krav(0 < d.ledigeDommere, "Ingen utnevnt dommer er ledig til å avgjøre saken (§ 90).");
        krav(s.tid.dag <= d.aktivSak.frist, "Fristen for rimelig tid er passert (§ 95)."); break;
      case "anleggRiksrett":
        konst();
        krav(!d.riksrettAnlagt, "En riksrettssak er allerede anlagt (§ 86).");
        krav(h.iKretsen, "Tiltalte er ikke i kretsen som kan stilles for Riksretten (§ 86).");
        krav(h.innenForeldelse, "Saken er foreldet (§ 86).");
        krav(gyldigHøyesterett(d), "Høyesterett har ikke lovlig sammensetning (§ 88).");
        krav(!d.riksrettStreng || !d.riksrettTiltaltBlantFem,
          "Tiltalte sitter selv blant de fem høyesterettsdommerne i Riksretten (§ 86)."); break;
      case "avsluttRiksrett":
        krav(d.riksrettAnlagt, "Ingen riksrettssak er anlagt (§ 86)."); break;
      case "avleggEd":
        krav(kreverEd(k), aktivUtøver(k) === "statsrådet"
          ? "Statsrådet styrer, og ingen konge eller regent skal avlegge ed (§§ 9, 44)."
          : "Eden er allerede avlagt (§§ 9, 44)."); break;
      case "innkallStortingetVedDød":
        krav(!k.myndig, "Kongen er myndig, så § 39 får ikke anvendelse.");
        krav(!k.innkaltStorting, "Stortinget er allerede innkalt (§§ 39, 46).");
        krav(!h.avHøyesterett || 28 <= k.dagerSidenDød,
          "Høyesterett kan først innkalle etter fire uker (§ 46); det har gått " + k.dagerSidenDød + " dager."); break;
      case "fremGrunnlovsforslag":
        konst(); åpen();
        krav(innenGrunnlovsfrist(s.tid.valgperiode), "Forslag må fremmes på 1., 2. eller 3. storting (§ 121).");
        krav(st.grunnlovsforslagPeriode === null, "Et grunnlovsforslag er allerede fremmet (§ 121)."); break;
      case "vedtaGrunnlovsendring":
        if (st.grunnlovsforslagPeriode === null) { g.push("Intet grunnlovsforslag er fremmet (§ 121)."); break; }
        konst(); åpen();
        krav(innenGrunnlovsfrist(s.tid.valgperiode), "Vedtak må treffes på 1., 2. eller 3. storting (§ 121).");
        krav(s.tid.valgperiode.periode === st.grunnlovsforslagPeriode + 1,
          "Vedtak må treffes i valgperioden etter at forslaget ble fremmet (§ 121).");
        krav(grunnlovsTallkrav(h.tilStede, h.ja), "Tallkravet er ikke oppfylt: minst 113 til stede og 2/3 ja (§§ 73, 121).");
        krav(h.eksterneVilkår, "Andre vilkår i § 121 er ikke oppfylt."); break;
      case "utstedProvisorisk17":
        krav(!st.samlet, "Stortinget er samlet; i fast konstitusjonell praksis gis provisoriske anordninger bare når Stortinget ikke er samlet (§ 17).");
        krav(fungerende(r), "Statsrådet fungerer ikke og kan ikke gi anordninger (§§ 12, 15, 27).");
        krav(!kr.provisorisk17Aktiv, "En provisorisk anordning er allerede i kraft (§ 17).");
        krav(h.innenfor17, "Anordningen ligger utenfor handel, toll, næringsveier og offentlig regulering (§ 17).");
        krav(!h.striderMotLov, "En provisorisk anordning kan ikke stride mot gjeldende lov (§ 17).");
        krav(!h.striderMotGrunnlov, "En provisorisk anordning kan ikke stride mot Grunnloven (§ 17)."); break;
      case "utstedBeredskapsforskrift3":
        krav(kr.krigEllerKrigsfare, "Det foreligger verken krig, krigsfare eller truet selvstendighet (beredskapsloven § 3).");
        krav(fungerende(r), "Statsrådet fungerer ikke og kan ikke gi forskrifter (§§ 12, 15, 27).");
        krav(!kr.beredskap3Aktiv, "En beredskapsforskrift er allerede i kraft (beredskapsloven § 3).");
        krav(!h.striderMotGrunnlov, "En beredskapsforskrift kan fravike vanlig lov, men aldri Grunnloven."); break;
      case "opphevKrisetiltak":
        konst(); åpen();
        krav(kr.provisorisk17Aktiv || kr.beredskap3Aktiv,
          "Ingen provisorisk anordning eller beredskapsforskrift er i kraft (§ 17, beredskapsloven § 3)."); break;
      case "gåTilNesteDag":
        krav(kanGåTilNesteDag(s), "Klokken kan ikke passere fristen for en uavgjort sak (§ 95)."); break;
      case "gåTilNesteStorting":
        krav(st.valg.type === "konstituert", "Stortinget er ikke konstituert (§ 68).");
        krav(st.sesjonAvsluttet, "Sesjonen må avsluttes før neste storting (§ 80)."); break;
    }
    return g;
  }

  /* ---------- Koding for direkte sammenligning med Lean ---------- */

  function b(x) { return x ? "1" : "0"; }
  function valgfri(x) { return x === null ? "-" : String(x); }

  function kodeValg(v) {
    switch (v.type) {
      case "stemmerAvgitt": return "stemmerAvgitt:" + v.kvalifisertePartier;
      case "oppgjort": return "oppgjort:" + v.mandater;
      default: return v.type;
    }
  }
  function kodeLov(l) {
    switch (l.type) {
      case "foreslått": return "foreslått:" + b(l.forslagsrett);
      case "førsteVedtak": return "førsteVedtak:" + l.dagerMellom;
      case "forelagt": case "returnert": return l.type + ":" + b(l.unntak79);
      default: return l.type;
    }
  }
  function kodeSak(x) { return x.type === "pågående" ? "pågående:" + x.frist : x.type; }

  /** 42 kommaseparerte felt, samme rekkefølge som tester/Kjerne.lean. */
  function kodeTilstand(s) {
    var t = s.tid, k = s.konge, r = s.regjering, st = s.storting, d = s.domstol, kr = s.krise;
    return [
      t.dag, t.valgperiode.periode, t.valgperiode.storting, t.dato.år, t.dato.måned, t.dato.dag,
      b(k.myndig), b(k.utenlands), b(k.iFelt), b(k.syk), b(k.nærmesteKan), b(k.nærmesteMyndig),
      b(k.barnErNeste), b(k.barnKan), b(k.barnMyndig), b(k.edAvlagt), b(k.innkaltStorting), k.dagerSidenDød,
      r.ordinære, r.statsministre, r.møtt, b(r.lovligForfall), b(r.statsministerTilStede),
      r.mistillit, b(r.avskjedSøkt), b(r.fratrådt),
      kodeValg(st.valg), b(st.samlet), b(st.sesjonAvsluttet), st.tilStede, valgfri(st.grunnlovsforslagPeriode),
      kodeLov(s.lov),
      d.høyesterettAntall, d.ledigeDommere, valgfri(d.innstillingKlar), kodeSak(d.aktivSak),
      b(d.riksrettAnlagt), b(d.riksrettTiltaltBlantFem), b(d.riksrettStreng),
      b(kr.krigEllerKrigsfare), b(kr.provisorisk17Aktiv), b(kr.beredskap3Aktiv)
    ].join(",");
  }

  /** Handlingsnavn fulgt av parametrene, skilt med «:». Bool som 0/1. */
  function kodeHandling(h) {
    sjekkHandling(h);
    return [h.type].concat(PARAMETRE[h.type].map(function (p) {
      return p[1] === "bool" ? b(h[p[0]]) : String(h[p[0]]);
    })).join(":");
  }

  /* ---------- Kuraterte scenarioer ---------- */

  function med(endre) { var s = standardTilstand(); endre(s); return s; }

  var SCENARIOER = [
    {
      id: "lovgang",
      navn: "Vanlig lovgang til sanksjon",
      paragrafer: "§§ 76–78",
      beskrivelse: "Stortinget er konstituert, statsrådet fungerer, og et lovforslag er klart til første behandling. Følg saken helt frem til Kongens sanksjon.",
      tilstand: med(function (s) { s.lov = Lov.foreslått(true); })
    },
    {
      id: "mistillit",
      navn: "Mistillit sperrer lovsanksjon (§§ 15, 78)",
      paragrafer: "§§ 12, 15, 31, 78",
      beskrivelse: "En lovbeslutning er forelagt Kongen, men Stortinget har vedtatt mistillit mot hele statsrådet. Vanlig sanksjon er sperret til et nytt statsråd er på plass: søk avskjed, innvilg den, utnevn et nytt råd og sanksjoner.",
      tilstand: med(function (s) { s.lov = Lov.forelagt(false); s.regjering.mistillit = "samlet"; })
    },
    {
      id: "underbemannet",
      navn: "Underbemannet statsråd (§§ 27, 29, 78)",
      paragrafer: "§§ 27, 29, 78",
      beskrivelse: "Lovbeslutningen er forelagt Kongen, men bare 5 av 10 medlemmer er til stede, alle borte med lovlig forfall. Statsrådet er ikke beslutningsdyktig før én til er konstituert.",
      tilstand: med(function (s) { s.lov = Lov.forelagt(false); s.regjering.møtt = 5; })
    },
    {
      id: "funn145",
      navn: "Funn 145: Vranglås i valgoppgjøret (§§ 57, 59)",
      paragrafer: "§§ 57, 59",
      beskrivelse: "Stemmene er avgitt, men intet parti kvalifiserer til utjevningsmandat. Valgoppgjøret kan ikke fordele 169 mandater, og Stortinget kan aldri konstitueres. Funn 145 oppstår i vanlig fredstid; krigsfare er slått på her bare for å la deg prøve at verken provisorisk anordning (§ 17) eller beredskapsforskrift (beredskapsloven § 3) fører ut av vranglåsen i modellen.",
      funn: "145",
      tilstand: med(function (s) {
        s.storting.valg = Valg.stemmerAvgitt(0); s.storting.samlet = false;
        s.krise.krigEllerKrigsfare = true;
      })
    },
    {
      id: "funn137",
      navn: "Funn 137: Vranglås i domstolene (§§ 90, 95)",
      paragrafer: "§§ 90, 95",
      beskrivelse: "Det er dag 30, og saken må avgjøres senest i dag. Ingen dommer er ledig, og ingen innstilling foreligger. Å utnevne uten innstilling bryter § 90, å vente bryter § 95.",
      funn: "137",
      tilstand: med(function (s) {
        s.tid.dag = 30; s.domstol.aktivSak = Sak.pågående(30);
        s.domstol.ledigeDommere = 0; s.domstol.innstillingKlar = null;
      })
    },
    {
      id: "innstilling",
      navn: "Innstilling i tide løser sak (§§ 90, 95)",
      paragrafer: "§§ 90, 95",
      beskrivelse: "Dag 3. Saken har frist dag 5, og ingen dommer er ledig, men innstillingen foreligger dag 4. Gå én dag frem, utnevn dommeren og avgjør saken i tide.",
      tilstand: med(function (s) {
        s.tid.dag = 3; s.domstol.aktivSak = Sak.pågående(5);
        s.domstol.ledigeDommere = 0; s.domstol.innstillingKlar = 4;
      })
    },
    {
      id: "umyndig",
      navn: "Umyndig konge og regentskap (§§ 39, 40, 46)",
      paragrafer: "§§ 39, 40, 41, 46",
      beskrivelse: "Kongen er død, og tronfølgeren er umyndig. Statsrådet styrer, og Stortinget er ikke samlet. Statsrådet kan innkalle Stortinget straks; gjør det ikke det, kan Høyesterett innkalle etter fire uker.",
      tilstand: med(function (s) {
        s.konge.myndig = false; s.konge.innkaltStorting = false; s.konge.dagerSidenDød = 0;
        s.storting.samlet = false;
      })
    },
    {
      id: "valg",
      navn: "Fra valg til konstituert Storting (§§ 54, 57, 59, 68)",
      paragrafer: "§§ 54, 57, 59, 67, 68",
      beskrivelse: "En ny valgperiode begynner, og Stortinget er ikke samlet. Hold valget, fordel 169 mandater og konstituer Stortinget. Velger du valget der intet parti kvalifiserer, havner du i vranglåsen fra funn 145.",
      tilstand: med(function (s) { s.storting.valg = Valg.førValg(); s.storting.samlet = false; })
    }
  ];

  var KLASSER = ["livlig", "løsbarSperre", "vranglåsValg145", "vranglåsDommer137", "vranglåsFristBrutt"];

  var api = {
    standardTilstand: standardTilstand,
    Valg: Valg, Lov: Lov, Sak: Sak,
    aktivUtøver: aktivUtøver, kreverEd: kreverEd,
    gyldigStørrelse: gyldigStørrelse, beslutningsdyktig: beslutningsdyktig,
    manglerTilBeslutning: manglerTilBeslutning, rammetAvMistillit: rammetAvMistillit, fungerende: fungerende,
    erKonstituert: erKonstituert, erLov: erLov, erAvsluttet: erAvsluttet, gyldigHøyesterett: gyldigHøyesterett,
    kanGåTilNesteDag: kanGåTilNesteDag, innenGrunnlovsfrist: innenGrunnlovsfrist, nesteStorting: nesteStorting,
    grunnlovsTallkrav: grunnlovsTallkrav,
    PARAMETRE: PARAMETRE, handling: handling, organ: organ,
    utførSteg: utførSteg, kanUtføre: kanUtføre, utførSti: utførSti,
    klassifiserTilstand: klassifiserTilstand, KLASSER: KLASSER,
    sperregrunner: sperregrunner,
    kodeTilstand: kodeTilstand, kodeHandling: kodeHandling,
    SCENARIOER: SCENARIOER
  };

  if (typeof module !== "undefined" && module.exports) module.exports = api;
  if (typeof window !== "undefined") window.GrunnleanenKjerne = api;
})();
