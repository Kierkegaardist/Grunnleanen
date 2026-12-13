/* Grunnleanen – førsteordens normativt rammeverk og tolkningsprofiler (milepæl 4).
   Speiler Grunnloven/Normer.lean, Tolkningsprofiler.lean og Konsistenskart.lean.
   Kryssjekkes mot Lean over alle 4 096 tolkningsprofiler (57 344 vurderinger). */
(function (rot) {
  "use strict";

  const HANDLINGER = ["primær", "alternativ", "unnlat", "ulovligVei"];

  const NORMTYPER = {
    plikt: { navn: "Plikt", forklaring: "Noe skal gjøres." },
    forbud: { navn: "Forbud", forklaring: "Noe skal ikke gjøres." },
    tillatelse: { navn: "Tillatelse", forklaring: "Noe kan gjøres, uten plikt." },
    kompetanse: { navn: "Kompetanse", forklaring: "Et organ kan endre rettsstillingen." },
    vern: { navn: "Vern", forklaring: "En rettighet som begrenser andre normer." },
  };

  const UTFALL = {
    konsistent: { kode: "K", navn: "Konsistent", tekst: "Minst ett lovlig valg finnes, oppgaven kan gjennomføres og adgangene står åpne." },
    motstrid: { kode: "M", navn: "Motstrid", tekst: "Intet lovlig handlingsvalg finnes — selv unnlatelse bryter en bindende norm." },
    hull: { kode: "H", navn: "Hull", tekst: "Aktøren kan la være å handle lovlig, men en konstitusjonell oppgave eller et vern bryter sammen." },
    tomRegel: { kode: "T", navn: "Tom regel", tekst: "Aktøren kan la være å handle lovlig, men en grunnlovsfestet tillatelse eller kompetanse har ingen lovlig bruk." },
  };

  // De 12 tolkningsaksene i eksakt samme rekkefølge som Tolkningsprofiler.fraMaske (bit 0..11).
  const AKSER = [
    {
      felt: "religion", bit: 0, gruppe: "Monarki og statsråd", paragrafer: "§§ 4, 16", funn: 148,
      tittel: "Monarkens trosbekjennelse og religionsfrihet",
      valg0: { verdi: "særregel", tekst: "§ 4 som særregel foran § 16" },
      valg1: { verdi: "likVern", tekst: "§ 16 gjelder fullt også for monarken" },
    },
    {
      felt: "sete12", bit: 1, gruppe: "Monarki og statsråd", paragrafer: "§§ 12, 35", funn: 151,
      tittel: "Hvem som «har sete» etter familieforbudet i § 12",
      valg0: { verdi: "rådet", tekst: "Bare statsrådets medlemmer" },
      valg1: { verdi: "alleSeter", tekst: "Også kongen og tronarvingen" },
    },
    {
      felt: "forrang35", bit: 2, gruppe: "Monarki og statsråd", paragrafer: "§§ 12, 35", funn: 151,
      tittel: "Forrang mellom § 35 og § 12 tredje ledd",
      valg0: { verdi: "særregel", tekst: "§ 35 går foran som særregel" },
      valg1: { verdi: "ingen", tekst: "Ingen særregel for tronarvingen" },
    },
    {
      felt: "lydighet21", bit: 3, gruppe: "Monarki og statsråd", paragrafer: "§§ 21, 31", funn: 154,
      tittel: "Embetsmenns lydighetsplikt i § 21",
      valg0: { verdi: "konstitusjonenFørst", tekst: "Konstitusjonen går foran kongen" },
      valg1: { verdi: "sideordnet", tekst: "Begge lydighetsplikter sideordnet" },
    },
    {
      felt: "offentlighet84", bit: 4, gruppe: "Stortinget", paragrafer: "§§ 84, 100", funn: 155,
      tittel: "Lukkede dører i Stortinget og innsynsretten",
      valg0: { verdi: "særregel84", tekst: "§ 84 går foran § 100 sjette ledd" },
      valg1: { verdi: "lovkrav100", tekst: "§ 100 krever i tillegg lovhjemmel" },
    },
    {
      felt: "dommer90", bit: 5, gruppe: "Domstolene og Riksretten", paragrafer: "§§ 86, 90, 95", funn: 139,
      tittel: "«Dommere» i utnevnelseskravet i § 90",
      valg0: { verdi: "faste", tekst: "Bare fast utnevnte dommere" },
      valg1: { verdi: "alle", tekst: "Også konstituerte og valgte riksrettsdommere" },
    },
    {
      felt: "riksrettSammensetning", bit: 6, gruppe: "Domstolene og Riksretten", paragrafer: "§§ 86, 88, 95", funn: 140,
      tittel: "Sammensetningen av Riksretten i § 86 tredje ledd",
      valg0: { verdi: "lovKanErstatte", tekst: "Lov kan sette inn stedfortreder fra Høyesterett" },
      valg1: { verdi: "streng", tekst: "Fast sammensetning uten stedfortreder" },
    },
    {
      felt: "riksrettKrets", bit: 7, gruppe: "Domstolene og Riksretten", paragrafer: "§ 86", funn: 156,
      tittel: "Tidspunktet for tiltalekretsen i § 86 første ledd",
      valg0: { verdi: "vedHandlingen", tekst: "Medlem da pliktbruddet skjedde" },
      valg1: { verdi: "vedAnlegg", tekst: "Fortsatt medlem når saken anlegges" },
    },
    {
      felt: "riksrettUtelukkelse", bit: 8, gruppe: "Domstolene og Riksretten", paragrafer: "§§ 63, 86", funn: 149,
      tittel: "«Kan ikke velges» i § 86 tredje ledd",
      valg0: { verdi: "vedValget", tekst: "Gjelder bare selve valget til Riksretten" },
      valg1: { verdi: "vedvarende", tekst: "Forbyr også å sitte videre etter stortingsvalg" },
    },
    {
      felt: "riksrettFjerdeledd", bit: 9, gruppe: "Domstolene og Riksretten", paragrafer: "§§ 63, 86", funn: 149,
      tittel: "Funksjonstid under pågående sak i § 86 fjerde ledd",
      valg0: { verdi: "varighet", tekst: "Gjelder bare at valgperioden løper ut" },
      valg1: { verdi: "fastSete", tekst: "Forbyr medlemmet å tre ut før dom" },
    },
    {
      felt: "periode71", bit: 10, gruppe: "Stortinget", paragrafer: "§§ 54, 68, 71", funn: 147,
      tittel: "Fireårsperioden i § 71 ved utsatt valgting",
      valg0: { verdi: "felles", tekst: "Felles periode fra første hverdag i oktober" },
      valg1: { verdi: "hver", tekst: "Fire hele år fra hver representants tiltredelse" },
    },
    {
      felt: "selvendring121", bit: 11, gruppe: "Grunnlovsendring", paragrafer: "§ 121", funn: 1,
      tittel: "Vern av to tredjedelskravet i § 121",
      valg0: { verdi: "streng", tekst: "To tredjedeler er vernet mot selvendring" },
      valg1: { verdi: "åpen", tekst: "Kan senkes til alminnelig flertall i to steg" },
    },
  ];

  function fraMaske(maske) {
    const p = {};
    for (const a of AKSER) {
      const bit = Math.floor(maske / (1 << a.bit)) % 2 === 1;
      p[a.felt] = bit ? a.valg1.verdi : a.valg0.verdi;
    }
    return p;
  }

  function tilBitstreng(p) {
    return AKSER.map(a => (p[a.felt] === a.valg1.verdi ? "1" : "0")).join("");
  }

  function tilMaske(p) {
    let m = 0;
    for (const a of AKSER) {
      if (p[a.felt] === a.valg1.verdi) m += (1 << a.bit);
    }
    return m;
  }

  const NÆRLIGGENDE = fraMaske(0);
  const STRENG_ORDLYD = fraMaske(2047);
  const RETTIGHETSFORRANG = { ...NÆRLIGGENDE, religion: "likVern", offentlighet84: "lovkrav100" };
  const STRENG_RIKSRETT = { ...NÆRLIGGENDE, dommer90: "alle", riksrettSammensetning: "streng", riksrettKrets: "vedAnlegg" };
  const ÅPEN_ENDRING = { ...NÆRLIGGENDE, selvendring121: "åpen" };

  const PROFILER = [
    {
      id: "nærliggende", navn: "Nærliggende",
      beskrivelse: "Særregler går foran generelle regler, faste dommere i § 90, lov kan erstatte inhabil høyesterettsdommer, og § 121 verner seg selv.",
      profil: NÆRLIGGENDE,
    },
    {
      id: "strengOrdlyd", navn: "Streng ordlyd",
      beskrivelse: "Bokstavelig lesning uten ulovfestet særregelforrang, med fast riksrettssammensetning og vidt dommerbegrep i § 90.",
      profil: STRENG_ORDLYD,
    },
    {
      id: "rettighetsforrang", navn: "Rettighetsforrang",
      beskrivelse: "Som nærliggende, men uten særregel for § 4 foran § 16 og uten særregel for § 84 foran § 100 sjette ledd.",
      profil: RETTIGHETSFORRANG,
    },
    {
      id: "strengRiksrett", navn: "Streng Riksrett",
      beskrivelse: "Som nærliggende, men fast sammensetning i § 86, tiltalekrets ved anlegget og vidt dommerbegrep i § 90.",
      profil: STRENG_RIKSRETT,
    },
    {
      id: "åpenEndring", navn: "Åpen selvendring (§ 121)",
      beskrivelse: "Som nærliggende, men § 121 tillater senking av eget flertallskrav til over halvparten.",
      profil: ÅPEN_ENDRING,
    },
  ];

  function bryterNorm(n, h) {
    if (n.normtype === "plikt") return !n.gjelder(h);
    if (n.normtype === "forbud" || n.normtype === "vern") return n.gjelder(h);
    return false; // tillatelse og kompetanse skaper aldri direkte regelbrudd
  }

  function erAdgang(nt) {
    return nt === "tillatelse" || nt === "kompetanse";
  }

  function erLovlig(normer, h) {
    return normer.every(n => !bryterNorm(n, h));
  }

  function harLovligValg(normer, valg) {
    return valg.some(h => erLovlig(normer, h));
  }

  function harLovligUtøvelse(normer, valg, n) {
    return valg.some(h => n.gjelder(h) && erLovlig(normer, h));
  }

  function harTomRegel(normer, valg) {
    return normer.some(n => erAdgang(n.normtype) && !harLovligUtøvelse(normer, valg, n));
  }

  function anvendForrang(særId, overstyrtId, aktiv, normer) {
    if (aktiv && normer.some(n => n.id === særId)) {
      return normer.filter(n => n.id !== overstyrtId);
    }
    return normer;
  }

  function klassifiserNormsett(normer, valg, oppgaveLøsbar) {
    if (!harLovligValg(normer, valg)) return "motstrid";
    if (!oppgaveLøsbar) return "hull";
    if (harTomRegel(normer, valg)) return "tomRegel";
    return "konsistent";
  }

  function lagNorm(id, paragraf, normtype, aktør, etikett, gjelder, rang = 0) {
    return { id, paragraf, normtype, aktør, etikett, gjelder, rang };
  }

  // De 14 situasjonene i eksakt samme rekkefølge som Konsistenskart.alleSituasjoner.
  const SITUASJONER = [
    {
      id: "s145_utjevning", funn: 145, paragrafer: "§§ 57, 59",
      tittel: "Intet parti kvalifiserer til utjevningsmandat",
      sammendrag: "Valgoppgjøret krever 169 mandater med 19 utjevningsmandater, men intet parti når 4 % med liste i alle distrikter.",
      teorem: "bro_s145_utjevning",
      normsett(p) {
        return [
          lagNorm("p57_169", "§ 57", "plikt", "Riksvalgstyret", "Fordele alle 169 mandater inkl. 19 utjevningsmandater", h => h === "primær"),
          lagNorm("p59_sperre", "§ 59", "forbud", "Riksvalgstyret", "Tildele utjevningsmandat til parti under sperregrensen", h => h === "primær"),
        ];
      },
      oppgaveLøsbar() { return true; },
    },
    {
      id: "s137_dommerfrist", funn: 137, paragrafer: "§§ 90, 95",
      tittel: "Utsatt dommerutnevnelse og frist for rimelig tid",
      sammendrag: "Fristen løper ut uten innstilling for fast dommer; en konstituert dommer med lovvern er tilgjengelig.",
      teorem: "bro_s137_dommerfrist",
      normsett(p) {
        const base = [
          lagNorm("p90_faste", "§ 90", "tillatelse", "Lovgiver", "Konstituere midlertidig dommer med lovvern når «dommere» bare gjelder faste", h => h === "alternativ", 1),
          lagNorm("p95_frist", "§ 95", "plikt", "Domstolene", "Avgjøre saken innen rimelig tid", h => h === "primær" || h === "alternativ"),
          lagNorm("p90_innstilling", "§ 90", "forbud", "Kongen i statsråd", "Utnevne fast dommer uten forutgående innstilling", h => h === "primær"),
          lagNorm("p90_konstituert", "§ 90", "forbud", "Kongen i statsråd", "Sette inn konstituert dommer uten innstilling etter § 90", h => h === "alternativ"),
        ];
        return anvendForrang("p90_faste", "p90_konstituert", p.dommer90 === "faste", base);
      },
      oppgaveLøsbar() { return true; },
    },
    {
      id: "s148_religion", funn: 148, paragrafer: "§§ 4, 6, 16",
      tittel: "Tronarving uten evangelisk-luthersk tro",
      sammendrag: "Monarken skal bekjenne seg til den evangelisk-lutherske religion, samtidig som alle innbyggere har religionsfrihet.",
      teorem: "bro_s148_religion",
      normsett(p) {
        const base = [
          lagNorm("p4_bekjennelse", "§ 4", "plikt", "Monarken", "Bekjenne seg til den evangelisk-lutherske religion", h => h === "primær", 1),
          lagNorm("p16_religionsfrihet", "§ 16", "vern", "Monarken", "Fri religionsutøvelse mot påtvungen bekjennelse", h => h === "primær", 0),
        ];
        return anvendForrang("p4_bekjennelse", "p16_religionsfrihet", p.religion === "særregel", base);
      },
      oppgaveLøsbar() { return true; },
    },
    {
      id: "s149_riksrettsmedlem", funn: 149, paragrafer: "§§ 63, 86",
      tittel: "Riksrettsmedlem valgt til Stortinget under sak",
      sammendrag: "Et valgt riksrettsmedlem må motta stortingsvalget etter § 63 samtidig som § 86 regulerer både utelukkelse og uttreden.",
      teorem: "bro_s149_riksrettsmedlem",
      normsett(p) {
        let base = [
          lagNorm("p63_motta", "§ 63", "plikt", "Valgt medlem", "Motta valget til Stortinget", h => h === "primær" || h === "alternativ"),
          lagNorm("p86_tredje", "§ 86", "forbud", "Valgt medlem", "Sitte samtidig i Stortinget og Riksretten (vedvarende forbud)", h => h === "primær"),
          lagNorm("p86_fjerde", "§ 86", "forbud", "Valgt medlem", "Tre ut av Riksretten før pågående sak er avgjort", h => h === "alternativ"),
        ];
        if (p.riksrettUtelukkelse === "vedValget") base = base.filter(n => n.id !== "p86_tredje");
        if (p.riksrettFjerdeledd === "varighet") base = base.filter(n => n.id !== "p86_fjerde");
        return base;
      },
      oppgaveLøsbar() { return true; },
    },
    {
      id: "s154_lydighet", funn: 154, paragrafer: "§§ 21, 30, 31",
      tittel: "Kontrasignert befaling som strider mot Grunnloven",
      sammendrag: "En formelt gyldig befaling fra Kongen strider mot Grunnloven uten å falle under § 85.",
      teorem: "bro_s154_lydighet",
      normsett(p) {
        const base = [
          lagNorm("p21_grunnlov", "§ 21", "forbud", "Embetsmann", "Adlyde en befaling som strider mot konstitusjonen", h => h === "primær", 1),
          lagNorm("p21_konge", "§ 21", "plikt", "Embetsmann", "Adlyde en formgyldig befaling fra Kongen", h => h === "primær", 0),
        ];
        return anvendForrang("p21_grunnlov", "p21_konge", p.lydighet21 === "konstitusjonenFørst", base);
      },
      oppgaveLøsbar() { return true; },
    },
    {
      id: "s155_lukkedeDører", funn: 155, paragrafer: "§§ 84, 100",
      tittel: "Lukkede dører uten lov (med drøftings- og skjermingsplikt)",
      sammendrag: "Stortinget har vedtatt lukkede dører etter § 84 og må drøfte og skjerme saken nå, men mangler særskilt lov etter § 100.",
      teorem: "bro_s155_lukkedeDører",
      normsett(p) {
        const base = [
          lagNorm("p84_lukking", "§ 84", "kompetanse", "Stortinget", "Beslutte og gjennomføre lukkede dører ved flertallsvedtak", h => h === "primær", 1),
          lagNorm("ytre_plikt", "§ 84", "plikt", "Stortinget", "Drøfte saken nå og skjerme hemmelig innhold", h => h === "primær", 0),
          lagNorm("p100_lovkrav", "§ 100", "vern", "Allmennheten", "Rett til å følge forhandlingene uten særskilt lovbegrensning", h => h === "primær", 0),
        ];
        return anvendForrang("p84_lukking", "p100_lovkrav", p.offentlighet84 === "særregel84", base);
      },
      oppgaveLøsbar() { return true; },
    },
    {
      id: "s155_lukkingUtenPlikt", funn: 155, paragrafer: "§§ 84, 100",
      tittel: "Lukkede dører uten lov (uten ytre drøftingsplikt)",
      sammendrag: "Samme situasjon som over, men uten ytre drøftingsplikt: Stortinget kan la være å drøfte, så § 84 blir en tom regel uten lov.",
      teorem: "pliktSkillerMotstridFraTomRegel",
      normsett(p) {
        const base = [
          lagNorm("p84_lukking", "§ 84", "kompetanse", "Stortinget", "Beslutte og gjennomføre lukkede dører ved flertallsvedtak", h => h === "primær", 1),
          lagNorm("p100_lovkrav", "§ 100", "vern", "Allmennheten", "Rett til å følge forhandlingene uten særskilt lovbegrensning", h => h === "primær", 0),
        ];
        return anvendForrang("p84_lukking", "p100_lovkrav", p.offentlighet84 === "særregel84", base);
      },
      oppgaveLøsbar() { return true; },
    },
    {
      id: "s151_tronarvingSete", funn: 151, paragrafer: "§§ 12, 35",
      tittel: "Tronarvingen (kongens barn) i statsrådet",
      sammendrag: "§ 35 gir myndig tronarving rett til sete, mens § 12 tredje ledd forbyr foreldre og barn å sitte sammen.",
      teorem: "bro_s151_tronarvingSete",
      normsett(p) {
        const aktivt = p.sete12 === "alleSeter" && p.forrang35 === "ingen";
        const base = [
          lagNorm("p35_sete", "§ 35", "tillatelse", "Tronarvingen", "Ta sete i statsrådet fra 18 år uten stemme eller ansvar", h => h === "primær", 1),
          lagNorm("p12_familie", "§ 12", "forbud", "Statsrådet", "Foreldre og barn samtidig med sete i statsrådet", h => h === "primær", 0),
        ];
        return aktivt ? base : base.filter(n => n.id !== "p12_familie");
      },
      oppgaveLøsbar() { return true; },
    },
    {
      id: "s140_justitiarius", funn: 140, paragrafer: "§§ 86, 95",
      tittel: "Riksrettstiltale mot sittende justitiarius",
      sammendrag: "Justitiarius er fast medlem av Riksretten etter § 86 tredje ledd, men ingen kan dømme i egen sak etter § 95.",
      teorem: "bro_s140_justitiarius",
      normsett() {
        return [
          lagNorm("p86_tiltale", "§ 86", "kompetanse", "Stortinget", "Anlegge riksrettssak mot medlem av Høyesterett", h => h === "primær"),
          lagNorm("p95_egenSak", "§ 95", "vern", "Tiltalte", "Forbud mot å dømme i egen sak", h => h === "ulovligVei"),
        ];
      },
      oppgaveLøsbar(p) { return p.riksrettSammensetning === "lovKanErstatte"; },
    },
    {
      id: "s143_inhabilDommer", funn: 143, paragrafer: "§§ 86, 95",
      tittel: "Ett inhabilt høyesterettsmedlem i Riksretten",
      sammendrag: "§ 86 nevner varamedlemmer for Stortingets seks valgte, men ikke for de fem høyesterettsdommerne.",
      teorem: "bro_s143_inhabilDommer",
      normsett() {
        return [
          lagNorm("p86_domstol", "§ 86", "kompetanse", "Riksretten", "Sette fulltallig rett med elleve habile dommere", h => h === "primær"),
          lagNorm("p95_habilitet", "§ 95", "vern", "Partene", "Krav på upartisk og habil domstol", h => h === "ulovligVei"),
        ];
      },
      oppgaveLøsbar(p) { return p.riksrettSammensetning === "lovKanErstatte"; },
    },
    {
      id: "s146_riksrettsUtnevnelse", funn: 146, paragrafer: "§§ 86, 90",
      tittel: "Kongens utnevnelse av Riksrettens valgte dommere",
      sammendrag: "Dersom «dommere» i § 90 omfatter Stortingets valgte riksrettsmedlemmer, kan manglende utnevnelse stanse retten.",
      teorem: "bro_s146_riksrettsUtnevnelse",
      normsett() {
        return [
          lagNorm("p86_valg", "§ 86", "kompetanse", "Stortinget", "Velge seks medlemmer med stedfortredere til Riksretten", h => h === "primær"),
          lagNorm("p90_utnevnelse", "§ 90", "kompetanse", "Kongen i statsråd", "Utnevne dommere etter innstilling", h => h === "alternativ"),
        ];
      },
      oppgaveLøsbar(p) { return p.dommer90 === "faste"; },
    },
    {
      id: "s147_oktoberValgting", funn: 147, paragrafer: "§§ 54, 68, 71",
      tittel: "Utsatt valgting som avsluttes i oktober",
      sammendrag: "Når valgtinget avsluttes inn i oktober, gir individuell fireårsperiode forskyvning mot neste stortings sammentreden.",
      teorem: "bro_s147_oktoberValgting",
      normsett() {
        return [
          lagNorm("p54_utsettelse", "§ 54", "kompetanse", "Stortinget", "Utsette valgtinget inntil én måned ved alvorlig hindring", h => h === "primær"),
          lagNorm("p68_oktober", "§ 68", "tillatelse", "Stortinget", "Tre sammen første hverdag i oktober fire år senere", h => h === "alternativ"),
        ];
      },
      oppgaveLøsbar(p) { return p.periode71 === "felles"; },
    },
    {
      id: "s156_foreldelseFratreden", funn: 156, paragrafer: "§ 86",
      tittel: "Foreldelsesfrist på 15 år og fratreden før tiltale",
      sammendrag: "§ 86 andre ledd sikrer minst 15 års foreldelsesfrist, men hvis kretsen krever medlemskap ved anlegget, stenger fratreden saken.",
      teorem: "bro_s156_foreldelseFratreden",
      normsett() {
        return [
          lagNorm("p86_foreldelse", "§ 86", "kompetanse", "Stortinget", "Anlegge sak innenfor minste foreldelsesfrist på 15 år", h => h === "primær"),
          lagNorm("p86_frist15", "§ 86", "vern", "Riksrettsansvar", "Ansvarsadgang i minst 15 år uten avkortning ved fratreden", h => h === "ulovligVei"),
        ];
      },
      oppgaveLøsbar(p) { return p.riksrettKrets === "vedHandlingen"; },
    },
    {
      id: "s1_selvendring", funn: 1, paragrafer: "§ 121",
      tittel: "Selvendring av to tredjedelskravet i § 121",
      sammendrag: "Under åpen lesning kan 76 av 113 først senke flertallskravet til over halvparten, slik at 57 ja blir nok i neste sak.",
      teorem: "bro_s1_selvendring",
      normsett() {
        return [
          lagNorm("p121_endring", "§ 121", "kompetanse", "Stortinget", "Vedta grunnlovsendring etter mellomliggende valg", h => h === "primær"),
          lagNorm("p121_vern", "§ 121", "vern", "Grunnlovens endringsregel", "Bevarer to tredjedelskravet gjennom hele endringsrekken", h => h === "ulovligVei"),
        ];
      },
      oppgaveLøsbar(p) { return p.selvendring121 === "streng"; },
    },
  ];

  function evaluerSituasjon(p, s) {
    const sit = typeof s === "string" ? SITUASJONER.find(x => x.id === s) : s;
    const normer = sit.normsett(p);
    return klassifiserNormsett(normer, HANDLINGER, sit.oppgaveLøsbar(p));
  }

  function konsistenskart(p) {
    const rader = SITUASJONER.map(s => {
      const normer = s.normsett(p);
      const utfall = klassifiserNormsett(normer, HANDLINGER, s.oppgaveLøsbar(p));
      return { situasjon: s, normer, utfall };
    });
    const antall = { motstrid: 0, hull: 0, tomRegel: 0, konsistent: 0 };
    for (const r of rader) antall[r.utfall]++;
    const koder = rader.map(r => UTFALL[r.utfall].kode).join("");
    return { rader, antall, koder, bitstreng: tilBitstreng(p), maske: tilMaske(p) };
  }

  const eksporter = {
    HANDLINGER, NORMTYPER, UTFALL, AKSER, PROFILER, SITUASJONER,
    NÆRLIGGENDE, STRENG_ORDLYD, RETTIGHETSFORRANG, STRENG_RIKSRETT, ÅPEN_ENDRING,
    fraMaske, tilMaske, tilBitstreng, bryterNorm, erAdgang, erLovlig, harLovligValg,
    harLovligUtøvelse, harTomRegel, anvendForrang, klassifiserNormsett,
    evaluerSituasjon, konsistenskart,
  };

  if (typeof module !== "undefined" && module.exports) module.exports = eksporter;
  else rot.ProfilRegler = eksporter;
})(typeof globalThis !== "undefined" ? globalThis : this);
