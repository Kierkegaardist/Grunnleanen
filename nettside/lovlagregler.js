// Speiler Grunnloven/Lovlag.lean og Grunnloven/Historikk.lean (milepæl 5).
// Kryssjekket direkte mot tester/Lovlag.lean i tester/kontroller.cjs.
(function (root, factory) {
  if (typeof module === "object" && module.exports) {
    const ProfilRegler = require("./profilregler.js");
    module.exports = factory(ProfilRegler);
  } else {
    root.LovlagRegler = factory(root.ProfilRegler);
  }
}(typeof globalThis !== "undefined" ? globalThis : this, function (ProfilRegler) {
  "use strict";

  const MEDLEMSTALL = 169;
  const ANTALL_VALGTE = 6;
  const ANTALL_HR = 5;

  // --- 1. Fem lovgrensesnitt ---

  const LOVLAG = [
    {
      id: "valg",
      navn: "Valgloven",
      paragrafer: "§§ 50, 51, 55, 56, 57, 59",
      leanKlasse: "Grunnloven.Lovlag.Valglov",
      beskrivelse: "Regulerer stemmerett, manntall, valggjennomføring, 169 mandater i 19 distrikter og 19 utjevningsmandater med 4 %-sperre."
    },
    {
      id: "domstol",
      navn: "Domstolloven",
      paragrafer: "§§ 88, 89, 90, 91",
      leanKlasse: "Grunnloven.Lovlag.Domstollov",
      beskrivelse: "Regulerer Høyesterett som siste instans (maks 22 dommere), prøvingsretten, uavhengig innstillingsråd og stillingsvern til 70 år."
    },
    {
      id: "orden",
      navn: "Stortingets forretningsorden",
      paragrafer: "§§ 72–84",
      leanKlasse: "Grunnloven.Lovlag.Forretningsorden",
      beskrivelse: "Regulerer vedtaksført oppmøte (85 vanlig / 113 grunnlov), statsrådenes møterett, to gangers lovbehandling med minst 3 dagers mellomrom og åpne møter."
    },
    {
      id: "riksrett",
      navn: "Riksrettergangsloven",
      paragrafer: "§ 86",
      leanKlasse: "Grunnloven.Lovlag.Riksrettslov",
      beskrivelse: "Regulerer Riksrettens sammensetning (6 + 5), minst 15 års foreldelsesfrist, ankeforbud og eventuelle stedfortredere fra Høyesterett."
    },
    {
      id: "menneskerett",
      navn: "Menneskerettsloven",
      paragrafer: "§ 92",
      leanKlasse: "Grunnloven.Lovlag.Menneskerettslov",
      beskrivelse: "Regulerer inkorporering og forrang for sentrale menneskerettighetskonvensjoner (EMK, SP) samt statens plikt til både å respektere og sikre rettighetene."
    }
  ];

  // --- 2. Beregnbare kontroller (eksakt speil av prøv* i Lovlag.lean) ---

  function prøvValglov(L, opts) {
    const kravAlder = (opts && opts.kravAlder !== undefined) ? opts.kravAlder : 18;
    const reserveTillatt = Boolean(opts && opts.reserveTillatt);
    return (
      L.stemmerettsalder === kravAlder &&
      Boolean(L.manntallVedLov) &&
      Boolean(L.fremgangsmåteVedLov) &&
      L.totaltAntallMandater === 169 &&
      L.antallValgdistrikter === 19 &&
      L.utjevningsmandater === 19 &&
      L.sperregrenseProsent === 4 &&
      Boolean(L.kreverAlleDistrikter) &&
      (reserveTillatt || !L.reserveregelUtjevningUtenSperre)
    );
  }

  function prøvDomstollov(t90, L, opts) {
    const eff90 = (opts && opts.eff90) ? opts.eff90 : t90;
    const minAlder = (opts && opts.minAlder !== undefined) ? opts.minAlder : 70;
    const alderOk = L.aldersgrense === null || L.aldersgrense === undefined ? true : L.aldersgrense >= minAlder;
    return (
      Boolean(L.høyesterettSisteInstans) &&
      L.maksHøyesterettsdommere >= 1 &&
      L.maksHøyesterettsdommere <= 22 &&
      Boolean(L.prøvingsrettBevart) &&
      Boolean(L.innstillingFaste) &&
      (eff90 === "faste" ? true : Boolean(L.innstillingKonstituerte)) &&
      alderOk &&
      !L.forflytningMotVilje
    );
  }

  function prøvForretningsorden(F, opts) {
    const minDager = (opts && opts.minDager !== undefined) ? opts.minDager : 3;
    return (
      2 * F.minsteOppmøteVanlig > MEDLEMSTALL &&
      F.minsteOppmøteVanlig <= MEDLEMSTALL &&
      3 * F.minsteOppmøteGrunnlov >= 2 * MEDLEMSTALL &&
      F.minsteOppmøteGrunnlov <= MEDLEMSTALL &&
      Boolean(F.statsrådMøterett) &&
      Boolean(F.toGangersLovbehandling) &&
      F.dagerMellomBehandlinger >= minDager &&
      Boolean(F.åpneMøterHovedregel)
    );
  }

  function prøvRiksrettslov(s, R, opts) {
    const effS = (opts && opts.effS) ? opts.effS : s;
    return (
      R.valgteMedlemmer === ANTALL_VALGTE &&
      R.høyesterettsMedlemmer === ANTALL_HR &&
      R.foreldelsesfristÅr >= 15 &&
      !R.kanAnkes &&
      (effS === "lov" ? true : !R.harStedfortrederHøyesterett)
    );
  }

  function prøvMenneskerettslov(M, opts) {
    const kravEMK = Boolean(opts && opts.kravEMK);
    return (
      Boolean(M.respektererRettigheter) &&
      Boolean(M.sikrerRettigheter) &&
      !M.svekkerGrunnlovsvern &&
      (!kravEMK || (Boolean(M.inkorporertEMK) && Boolean(M.forrangForanVanligLov)))
    );
  }

  // Detaljert kravsjekk for visning i grensesnittet
  function kravDetaljer(lag, L, t90, s) {
    if (lag === "valg") {
      return [
        { par: "§ 50", krav: "Stemmerettsalder 18 år", ok: L.stemmerettsalder === 18 },
        { par: "§ 51", krav: "Manntallsregler ved lov", ok: Boolean(L.manntallVedLov) },
        { par: "§ 55", krav: "Valgets fremgangsmåte ved lov", ok: Boolean(L.fremgangsmåteVedLov) },
        { par: "§ 57", krav: "169 mandater fordelt på 19 valgdistrikter", ok: L.totaltAntallMandater === 169 && L.antallValgdistrikter === 19 },
        { par: "§ 59", krav: "19 utjevningsmandater, 4 % sperregrense og liste i alle distrikter", ok: L.utjevningsmandater === 19 && L.sperregrenseProsent === 4 && Boolean(L.kreverAlleDistrikter) },
        { par: "§ 59", krav: "Ingen reserveregel som setter 4 %-kravet til side (funn 145)", ok: !L.reserveregelUtjevningUtenSperre }
      ];
    }
    if (lag === "domstol") {
      const alderOk = L.aldersgrense === null || L.aldersgrense === undefined ? true : L.aldersgrense >= 70;
      return [
        { par: "§ 88", krav: "Høyesterett som siste instans og maks 22 dommere", ok: Boolean(L.høyesterettSisteInstans) && L.maksHøyesterettsdommere >= 1 && L.maksHøyesterettsdommere <= 22 },
        { par: "§ 89", krav: "Domstolenes prøvingsrett bevart", ok: Boolean(L.prøvingsrettBevart) },
        { par: "§ 90", krav: "Uavhengig innstillingsråd for faste dommere", ok: Boolean(L.innstillingFaste) },
        { par: "§ 90", krav: t90 === "alle" ? "Uavhengig innstilling også for konstituerte (streng lesning)" : "Konstituering tillatt under «bare faste»-lesningen", ok: t90 === "faste" || Boolean(L.innstillingKonstituerte) },
        { par: "§ 90", krav: "Aldersgrense minst 70 år (eller ingen øvre grense)", ok: alderOk },
        { par: "§ 90", krav: "Forbud mot forflytning mot dommerens vilje", ok: !L.forflytningMotVilje }
      ];
    }
    if (lag === "orden") {
      return [
        { par: "§ 73", krav: "Vanlig vedtaksført oppmøte minst 85 (og høyst 169)", ok: 2 * Fval(L.minsteOppmøteVanlig) > MEDLEMSTALL && Fval(L.minsteOppmøteVanlig) <= MEDLEMSTALL },
        { par: "§ 73", krav: "Grunnlovsoppmøte minst 113 (og høyst 169)", ok: 3 * Fval(L.minsteOppmøteGrunnlov) >= 2 * MEDLEMSTALL && Fval(L.minsteOppmøteGrunnlov) <= MEDLEMSTALL },
        { par: "§ 74", krav: "Statsrådenes møterett i Stortinget", ok: Boolean(L.statsrådMøterett) },
        { par: "§ 76", krav: "To gangers lovbehandling med minst 3 dager mellom", ok: Boolean(L.toGangersLovbehandling) && Fval(L.dagerMellomBehandlinger) >= 3 },
        { par: "§ 84", krav: "Åpne møter som hovedregel", ok: Boolean(L.åpneMøterHovedregel) }
      ];
    }
    if (lag === "riksrett") {
      return [
        { par: "§ 86", krav: "6 stortingsvalgte og 5 høyesterettsdommere", ok: L.valgteMedlemmer === 6 && L.høyesterettsMedlemmer === 5 },
        { par: "§ 86", krav: "Foreldelsesfrist minst 15 år", ok: L.foreldelsesfristÅr >= 15 },
        { par: "§ 86", krav: "Riksrettsdom kan ikke ankes", ok: !L.kanAnkes },
        { par: "§ 86", krav: s === "streng" ? "Ingen lovfestet HR-stedfortreder (streng sammensetning)" : "Lovfestet HR-stedfortreder tillatt under «lov kan erstatte»", ok: s === "lov" || !L.harStedfortrederHøyesterett }
      ];
    }
    return [
      { par: "§ 92", krav: "Myndighetene respekterer menneskerettighetene", ok: Boolean(L.respektererRettigheter) },
      { par: "§ 92", krav: "Effektive rettsmidler sikrer rettighetene", ok: Boolean(L.sikrerRettigheter) },
      { par: "§ 92", krav: "Svekker ikke Grunnlovens kapittel E", ok: !L.svekkerGrunnlovsvern }
    ];
  }

  function Fval(x) { return Number(x) || 0; }

  // --- 3. Alle 15 navngitte lovinstanser ---

  const LOV_INSTANSER = [
    {
      id: "valgGjeldende", lag: "valg", gjeldende: true,
      navn: "Valgloven (gjeldende 2023)",
      data: { stemmerettsalder: 18, manntallVedLov: true, fremgangsmåteVedLov: true, harUtenlandsregler: true, totaltAntallMandater: 169, antallValgdistrikter: 19, utjevningsmandater: 19, sperregrenseProsent: 4, kreverAlleDistrikter: true, reserveregelUtjevningUtenSperre: false }
    },
    {
      id: "valgReserveregel", lag: "valg", gjeldende: false,
      navn: "Valglov med reserveregel uten 4 % (hypotetisk)",
      data: { stemmerettsalder: 18, manntallVedLov: true, fremgangsmåteVedLov: true, harUtenlandsregler: true, totaltAntallMandater: 169, antallValgdistrikter: 19, utjevningsmandater: 19, sperregrenseProsent: 4, kreverAlleDistrikter: true, reserveregelUtjevningUtenSperre: true }
    },
    {
      id: "valgAlder16", lag: "valg", gjeldende: false,
      navn: "Valglov med 16-årsgrense (hypotetisk)",
      data: { stemmerettsalder: 16, manntallVedLov: true, fremgangsmåteVedLov: true, harUtenlandsregler: true, totaltAntallMandater: 169, antallValgdistrikter: 19, utjevningsmandater: 19, sperregrenseProsent: 4, kreverAlleDistrikter: true, reserveregelUtjevningUtenSperre: false }
    },
    {
      id: "domstolGjeldende", lag: "domstol", gjeldende: true,
      navn: "Domstolloven (gjeldende)",
      data: { høyesterettSisteInstans: true, maksHøyesterettsdommere: 20, prøvingsrettBevart: true, innstillingFaste: true, innstillingKonstituerte: false, aldersgrense: 70, forflytningMotVilje: false }
    },
    {
      id: "domstolStrengInnstilling", lag: "domstol", gjeldende: false,
      navn: "Domstollov med innstilling for alle konstituerte",
      data: { høyesterettSisteInstans: true, maksHøyesterettsdommere: 20, prøvingsrettBevart: true, innstillingFaste: true, innstillingKonstituerte: true, aldersgrense: 70, forflytningMotVilje: false }
    },
    {
      id: "domstolAlder67", lag: "domstol", gjeldende: false,
      navn: "Domstollov med aldersgrense 67 år (hypotetisk)",
      data: { høyesterettSisteInstans: true, maksHøyesterettsdommere: 20, prøvingsrettBevart: true, innstillingFaste: true, innstillingKonstituerte: true, aldersgrense: 67, forflytningMotVilje: false }
    },
    {
      id: "ordenGjeldende", lag: "orden", gjeldende: true,
      navn: "Stortingets forretningsorden (gjeldende)",
      data: { minsteOppmøteVanlig: 85, minsteOppmøteGrunnlov: 113, statsrådMøterett: true, toGangersLovbehandling: true, dagerMellomBehandlinger: 3, åpneMøterHovedregel: true }
    },
    {
      id: "ordenHurtiglov", lag: "orden", gjeldende: false,
      navn: "Forretningsorden med 2 dagers lovbehandling (hypotetisk)",
      data: { minsteOppmøteVanlig: 85, minsteOppmøteGrunnlov: 113, statsrådMøterett: true, toGangersLovbehandling: true, dagerMellomBehandlinger: 2, åpneMøterHovedregel: true }
    },
    {
      id: "ordenLavtOppmøte", lag: "orden", gjeldende: false,
      navn: "Forretningsorden med 84 fremmøtte (hypotetisk)",
      data: { minsteOppmøteVanlig: 84, minsteOppmøteGrunnlov: 113, statsrådMøterett: true, toGangersLovbehandling: true, dagerMellomBehandlinger: 3, åpneMøterHovedregel: true }
    },
    {
      id: "riksrettGjeldende", lag: "riksrett", gjeldende: true,
      navn: "Riksrettergangsloven (gjeldende)",
      data: { valgteMedlemmer: 6, høyesterettsMedlemmer: 5, foreldelsesfristÅr: 15, kanAnkes: false, harStedfortrederHøyesterett: true }
    },
    {
      id: "riksrettUtenStedfortreder", lag: "riksrett", gjeldende: false,
      navn: "Riksrettslov uten HR-stedfortreder (streng ordlyd)",
      data: { valgteMedlemmer: 6, høyesterettsMedlemmer: 5, foreldelsesfristÅr: 15, kanAnkes: false, harStedfortrederHøyesterett: false }
    },
    {
      id: "riksrettKortForeldelse", lag: "riksrett", gjeldende: false,
      navn: "Riksrettslov med 10 års foreldelse (hypotetisk)",
      data: { valgteMedlemmer: 6, høyesterettsMedlemmer: 5, foreldelsesfristÅr: 10, kanAnkes: false, harStedfortrederHøyesterett: false }
    },
    {
      id: "mrGjeldende", lag: "menneskerett", gjeldende: true,
      navn: "Menneskerettsloven (1999, gjeldende)",
      data: { inkorporertEMK: true, inkorporertSP: true, forrangForanVanligLov: true, respektererRettigheter: true, sikrerRettigheter: true, svekkerGrunnlovsvern: false }
    },
    {
      id: "mrUtenSikring", lag: "menneskerett", gjeldende: false,
      navn: "Menneskerettslov uten sikringsplikt (hypotetisk)",
      data: { inkorporertEMK: true, inkorporertSP: true, forrangForanVanligLov: false, respektererRettigheter: true, sikrerRettigheter: false, svekkerGrunnlovsvern: false }
    },
    {
      id: "mrUtenEMK", lag: "menneskerett", gjeldende: false,
      navn: "Menneskerettslov uten EMK-inkorporering (hypotetisk)",
      data: { inkorporertEMK: false, inkorporertSP: false, forrangForanVanligLov: false, respektererRettigheter: true, sikrerRettigheter: true, svekkerGrunnlovsvern: false }
    }
  ];

  const INSTANS_KART = Object.fromEntries(LOV_INSTANSER.map(x => [x.id, x]));

  const GRUNNLOVSFORSLAG = [
    { id: "ingenEndring", par: "Referanse", navn: "Gjeldende Grunnlov (ingen endring)", beskrivelse: "Prøver alle 15 lovinstansene mot dagens grunnlovskrav." },
    { id: "senkStemmerettTil16", par: "§ 50", navn: "Senk stemmerettsalderen til 16 år", beskrivelse: "Endrer kravet i § 50 fra 18 til 16 år. Rokker ved gjeldende valglov og åpner for 16-årsloven." },
    { id: "tillatReserveregel59", par: "§ 59", navn: "Tillat reserveregel for utjevning", beskrivelse: "Åpner for at valgloven kan fordele utjevningsmandater når intet parti når 4 % (løser funn 145)." },
    { id: "innstillingAlleDommere90", par: "§ 90", navn: "Innstilling også for alle konstituerte", beskrivelse: "Grunnlovsfester at uavhengig innstillingsråd gjelder også midlertidig konstituerte dommere." },
    { id: "hevDommerAldersgrense75", par: "§ 90", navn: "Hev dommernes aldersvern til 75 år", beskrivelse: "Hever vernet i § 90 fra 70 til 75 år. Rokker ved gjeldende domstollov med 70-årsgrense." },
    { id: "femDagerLovbehandling76", par: "§ 76", navn: "Øk ventetid i lovgangen til 5 dager", beskrivelse: "Øker kravet mellom første og andre lovbehandling fra 3 til 5 dager. Rokker ved gjeldende forretningsorden." },
    { id: "stedfortrederRiksrett86", par: "§ 86", navn: "Grunnlovsfest HR-stedfortreder i Riksretten", beskrivelse: "Gir uttrykkelig grunnlovshjemmel for stedfortrederordning fra Høyesterett (redder riksrettergangsloven under streng lesning)." },
    { id: "grunnlovsfestEMK92", par: "§ 92", navn: "Grunnlovsfest EMK-inkorporering med forrang", beskrivelse: "Knytter § 92 til inkorporert EMK med lovforrang. Bevarer gjeldende menneskerettslov, men rokker ved en lov uten EMK." }
  ];

  function prøvInstansUnder(t90, s, forslagId, instansId) {
    const inst = INSTANS_KART[instansId];
    const d = inst.data;
    if (inst.lag === "valg") {
      return prøvValglov(d, {
        kravAlder: forslagId === "senkStemmerettTil16" ? 16 : 18,
        reserveTillatt: forslagId === "tillatReserveregel59"
      });
    }
    if (inst.lag === "domstol") {
      return prøvDomstollov(t90, d, {
        eff90: forslagId === "innstillingAlleDommere90" ? "alle" : t90,
        minAlder: forslagId === "hevDommerAldersgrense75" ? 75 : 70
      });
    }
    if (inst.lag === "orden") {
      return prøvForretningsorden(d, {
        minDager: forslagId === "femDagerLovbehandling76" ? 5 : 3
      });
    }
    if (inst.lag === "riksrett") {
      return prøvRiksrettslov(s, d, {
        effS: forslagId === "stedfortrederRiksrett86" ? "lov" : s
      });
    }
    return prøvMenneskerettslov(d, {
      kravEMK: forslagId === "grunnlovsfestEMK92"
    });
  }

  function vurderForslagEffekt(t90, s, forslagId, instansId) {
    const før = prøvInstansUnder(t90, s, "ingenEndring", instansId);
    const etter = prøvInstansUnder(t90, s, forslagId, instansId);
    if (før && etter) return "UG";
    if (før && !etter) return "BU";
    if (!før && etter) return "BG";
    return "FU";
  }

  const EFFEKT_TEKST = {
    UG: { kort: "Uendret gyldig", klasse: "ug" },
    BU: { kort: "Rokket (blir ugyldig)", klasse: "bu" },
    BG: { kort: "Åpnet (blir gyldig)", klasse: "bg" },
    FU: { kort: "Forblir ugyldig", klasse: "fu" }
  };

  // --- 4. Historiske grunnlovssnitt (speiler Historikk.lean) ---

  const SNITT = [
    {
      id: "s1814", år: 1814, dato: "17. mai 1814", tittel: "Eidsvollsgrunnloven",
      unionMedSverige: false, representanter: 100, utjevningsmandater: 0, sperregrenseProsent: 0,
      kammerform: "Odelsting og Lagting", statsrådMøterett74: false, mistillit15: false,
      arveform: "mannslinje", arveTekst: "Ren mannslinje", stemmerettTekst: "Kvalifiserte menn",
      jødeparagrafAktiv: true, religionsfrihet: false, riksrett: "lagtingOgHR", riksrettTekst: "Lagtinget + Høyesterett",
      kapittelE: false, rimeligTid95: false, prøvingsrett89: false, dommerInnstilling90: false, endringsParagraf: 112,
      endringer: [
        "Opprinnelig tekst (75–100 representanter i § 59, kvalifisert stemmerett for menn i § 50).",
        "Odelsting og Lagting; Riksretten består av Lagtinget og Høyesterett.",
        "Statsrådene mangler møterett i Stortinget (§ 74); ren mannslinje (§ 6); jødeparagraf i § 2.",
        "§ 112 setter to tredjedels flertall og vern av Grunnlovens ånd og prinsipper."
      ]
    },
    {
      id: "s1884", år: 1884, dato: "1. juli 1884", tittel: "Statsrådssaken og parlamentarisme",
      unionMedSverige: true, representanter: 114, utjevningsmandater: 0, sperregrenseProsent: 0,
      kammerform: "Odelsting og Lagting", statsrådMøterett74: true, mistillit15: false,
      arveform: "mannslinje", arveTekst: "Ren mannslinje", stemmerettTekst: "Kvalifiserte menn",
      jødeparagrafAktiv: false, religionsfrihet: false, riksrett: "lagtingOgHR", riksrettTekst: "Lagtinget + Høyesterett",
      kapittelE: false, rimeligTid95: false, prøvingsrett89: false, dommerInnstilling90: false, endringsParagraf: 112,
      endringer: [
        "Jødeparagrafen i § 2 opphevet i 1851.",
        "Statsrådene får møterett i Stortinget (§ 74) 1. juli 1884 etter riksrettsdommen.",
        "Unionen med Sverige består; 114 representanter."
      ]
    },
    {
      id: "s1905", år: 1905, dato: "18. november 1905", tittel: "Unionsoppløsningen",
      unionMedSverige: false, representanter: 117, utjevningsmandater: 0, sperregrenseProsent: 0,
      kammerform: "Odelsting og Lagting", statsrådMøterett74: true, mistillit15: false,
      arveform: "mannslinje", arveTekst: "Ren mannslinje", stemmerettTekst: "Allmenn for menn (1898)",
      jødeparagrafAktiv: false, religionsfrihet: false, riksrett: "lagtingOgHR", riksrettTekst: "Lagtinget + Høyesterett",
      kapittelE: false, rimeligTid95: false, prøvingsrett89: false, dommerInnstilling90: false, endringsParagraf: 112,
      endringer: [
        "Unionen med Sverige oppløst (7. juni / 18. november 1905).",
        "Allmenn stemmerett for menn innført i 1898 (kvinner fikk allmenn stemmerett i 1913).",
        "117 representanter; fortsatt Odelsting/Lagting og ingen utjevningsmandater."
      ]
    },
    {
      id: "s1990", år: 1990, dato: "29. mai 1990", tittel: "Utjevning og kjønnsnøytral arv",
      unionMedSverige: false, representanter: 165, utjevningsmandater: 8, sperregrenseProsent: 4,
      kammerform: "Odelsting og Lagting", statsrådMøterett74: true, mistillit15: false,
      arveform: "kjønnsnøytral", arveTekst: "Kjønnsnøytral (1971/1990)", stemmerettTekst: "Allmenn fra 18 år",
      jødeparagrafAktiv: false, religionsfrihet: true, riksrett: "lagtingOgHR", riksrettTekst: "Lagtinget + Høyesterett",
      kapittelE: false, rimeligTid95: false, prøvingsrett89: false, dommerInnstilling90: false, endringsParagraf: 112,
      endringer: [
        "Religionsfrihet grunnlovsfestet i 1964 (spenningen i funn 148 mot § 4 oppstår under lik vern-lesning).",
        "10. mai 1988: 165 representanter (157 + 8 utjevningsmandater) og 4 % sperregrense — funn 145 oppstår.",
        "29. mai 1990: kjønnsnøytral arvefølge i § 6 med overgangsregler for 1971 og 1990."
      ]
    },
    {
      id: "s2014", år: 2014, dato: "13. mai 2014", tittel: "Jubileumsreformen (kapittel E)",
      unionMedSverige: false, representanter: 169, utjevningsmandater: 19, sperregrenseProsent: 4,
      kammerform: "Ettkammer-Storting", statsrådMøterett74: true, mistillit15: true,
      arveform: "kjønnsnøytral", arveTekst: "Kjønnsnøytral (1971/1990)", stemmerettTekst: "Allmenn fra 18 år",
      jødeparagrafAktiv: false, religionsfrihet: true, riksrett: "seksFem", riksrettTekst: "6 valgte + 5 fra Høyesterett",
      kapittelE: true, rimeligTid95: true, prøvingsrett89: false, dommerInnstilling90: false, endringsParagraf: 121,
      endringer: [
        "Valgreformen av 2003 (169 representanter: 150 + 19 utjevningsmandater).",
        "2007-reformene: § 15 mistillit, ettkammer-Storting (2009) og ny Riksrett (6 + 5) — funn 140, 143 og 149 oppstår.",
        "Mai 2014: nytt menneskerettighetskapittel E (§§ 92–113, inkl. § 95) og § 112 omnummerert til § 121.",
        "Ennå ingen grunnlovsfestet prøvingsrett (§ 89 kom i 2015) og intet innstillingsråd i § 90 (kom i 2024)."
      ]
    },
    {
      id: "s2026", år: 2026, dato: "3. november 2026", tittel: "Gjeldende Grunnlov",
      unionMedSverige: false, representanter: 169, utjevningsmandater: 19, sperregrenseProsent: 4,
      kammerform: "Ettkammer-Storting", statsrådMøterett74: true, mistillit15: true,
      arveform: "kjønnsnøytral", arveTekst: "Kjønnsnøytral (1971/1990)", stemmerettTekst: "Allmenn fra 18 år",
      jødeparagrafAktiv: false, religionsfrihet: true, riksrett: "seksFem", riksrettTekst: "6 valgte + 5 fra Høyesterett",
      kapittelE: true, rimeligTid95: true, prøvingsrett89: true, dommerInnstilling90: true, endringsParagraf: 121,
      endringer: [
        "1. juni 2015: domstolenes prøvingsrett kodifisert i § 89 (endret 14. mai 2020).",
        "21. mai 2024: domstolreformen i §§ 86–91 grunnlovsfester uavhengig innstillingsråd, maks 22 dommere i Høyesterett og 70-årsgrense — funn 137 oppstår.",
        "3. november 2026: grunnlovsvedtak om §§ 25, 26, 41 og 75 (kunngjort ved res. 20. november 2026 nr. 2434 og 2435).",
        "Samsvarer eksakt med det globale konsistenskartet for alle 4 096 tolkningsprofiler."
      ]
    }
  ];

  const SNITT_KART = Object.fromEntries(SNITT.map(s => [s.id, s]));

  const HISTORISKE_TEMAER = [
    { id: "h145_utjevning", par: "§§ 57, 59", funn: 145, navn: "Utjevningsmandater og 4 %-sperre", notat: "Oppsto med 1988-reformen (synlig fra 1990)." },
    { id: "h137_dommerfrist", par: "§§ 90, 95", funn: 137, navn: "Dommerinnstilling mot rimelig tid", notat: "Oppsto først etter 21. mai 2024 (synlig i 2026)." },
    { id: "h148_religion", par: "§§ 4, 16", funn: 148, navn: "Bekjennelsesplikt mot religionsfrihet", notat: "Oppsto etter religionsfriheten i 1964 (synlig fra 1990)." },
    { id: "h149_riksrettsmedlem", par: "§§ 63, 86", funn: 149, navn: "Riksrettsmedlem valgt til Stortinget", notat: "Oppsto etter 2007-reformen av Riksretten (synlig fra 2014)." },
    { id: "h140_justitiarius", par: "§ 86", funn: 140, navn: "Justitiarius tiltalt i Riksretten", notat: "Oppsto etter 2007-reformen (6 + 5 uten grunnlovsfestet vara)." },
    { id: "h143_inhabilDommer", par: "§ 86", funn: 143, navn: "Inhabil høyesterettsdommer i Riksretten", notat: "Oppsto etter 2007-reformen av Riksretten." },
    { id: "h154_lydighet", par: "§§ 21, 30, 31", funn: 154, navn: "Embetsmannens lydighetsplikt", notat: "Tilstede helt fra 1814 under sideordnet lesning." },
    { id: "h1_selvendring", par: "§ 112 / § 121", funn: 1, navn: "Selvendring av endringsparagrafen", notat: "Tilstede helt fra 1814 under åpen tolkning." },
    { id: "h_arvefølgeKvinne", par: "§ 6", funn: 11, navn: "Arverett for eldre søster", notat: "Sperret før 1990; kjønnsnøytral fra 29. mai 1990." },
    { id: "h_prøvingsplikt89", par: "§ 89", funn: 8, navn: "Grunnlovsfestet prøvingsplikt", notat: "Kodifisert i grunnlovsteksten 1. juni 2015 (aktiv i 2026)." }
  ];

  function fraKartKode(u) {
    if (u === "motstrid") return "M";
    if (u === "hull") return "H";
    if (u === "tomRegel") return "T";
    return "K";
  }

  function vurderHistorisk(snittId, profil, temaId) {
    const r = SNITT_KART[snittId];
    if (temaId === "h145_utjevning") {
      if (r.utjevningsmandater === 0 || r.sperregrenseProsent === 0) return "-";
      return fraKartKode(ProfilRegler.evaluerSituasjon(profil, "s145_utjevning"));
    }
    if (temaId === "h137_dommerfrist") {
      if (!r.rimeligTid95 && !r.dommerInnstilling90) return "-";
      if (!r.dommerInnstilling90) return "K";
      return fraKartKode(ProfilRegler.evaluerSituasjon(profil, "s137_dommerfrist"));
    }
    if (temaId === "h148_religion") {
      if (!r.religionsfrihet) return "K";
      return fraKartKode(ProfilRegler.evaluerSituasjon(profil, "s148_religion"));
    }
    if (temaId === "h149_riksrettsmedlem") {
      return r.riksrett === "lagtingOgHR" ? "-" : fraKartKode(ProfilRegler.evaluerSituasjon(profil, "s149_riksrettsmedlem"));
    }
    if (temaId === "h140_justitiarius") {
      return r.riksrett === "lagtingOgHR" ? "-" : fraKartKode(ProfilRegler.evaluerSituasjon(profil, "s140_justitiarius"));
    }
    if (temaId === "h143_inhabilDommer") {
      return r.riksrett === "lagtingOgHR" ? "-" : fraKartKode(ProfilRegler.evaluerSituasjon(profil, "s143_inhabilDommer"));
    }
    if (temaId === "h154_lydighet") {
      return fraKartKode(ProfilRegler.evaluerSituasjon(profil, "s154_lydighet"));
    }
    if (temaId === "h1_selvendring") {
      return fraKartKode(ProfilRegler.evaluerSituasjon(profil, "s1_selvendring"));
    }
    if (temaId === "h_arvefølgeKvinne") {
      return r.arveform === "mannslinje" ? "T" : "K";
    }
    return r.prøvingsrett89 ? "K" : "-";
  }

  function evaluerSnitt(snittId, profil) {
    const koder = HISTORISKE_TEMAER.map(t => vurderHistorisk(snittId, profil, t.id));
    const motstrid = koder.filter(k => k === "M").length;
    return { koder: koder.join(""), liste: koder, motstrid };
  }

  const HISTORISK_KODE_TEKST = {
    "-": { kort: "Ikke i teksten", klasse: "ir" },
    K: { kort: "Konsistent", klasse: "konsistent" },
    H: { kort: "Hull", klasse: "hull" },
    T: { kort: "Sperret / tom regel", klasse: "tomRegel" },
    M: { kort: "Motstrid", klasse: "motstrid" }
  };

  return {
    LOVLAG,
    LOV_INSTANSER,
    INSTANS_KART,
    GRUNNLOVSFORSLAG,
    EFFEKT_TEKST,
    SNITT,
    SNITT_KART,
    HISTORISKE_TEMAER,
    HISTORISK_KODE_TEKST,
    prøvValglov,
    prøvDomstollov,
    prøvForretningsorden,
    prøvRiksrettslov,
    prøvMenneskerettslov,
    kravDetaljer,
    prøvInstansUnder,
    vurderForslagEffekt,
    vurderHistorisk,
    evaluerSnitt
  };
}));
