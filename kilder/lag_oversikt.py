#!/usr/bin/env python3
"""Lager nettside/data.js for oversiktssiden (oversikt.html) fra grunnloven_inventar.json.

Bare struktur og metadata tas med: kapitler, paragraf-ID-er, status, antall ledd og
listepunkter, eventuelle opphevelsesmerknader og dekningen per ledd og punktum
(status, kort beskrivelse og Lean-navn eller henvisning). Ingen lovtekst.

Bruk:
    python -I lag_oversikt.py            # skriv nettside/data.js på nytt
    python -I lag_oversikt.py --sjekk    # sammenlign med lagret data.js (feilkode 1 ved avvik)

Kun standardbiblioteket.
"""
import argparse
import json
import os
import re
import sys

HER = os.path.dirname(os.path.abspath(__file__))
ROT = os.path.dirname(HER)
INVENTAR = os.path.join(HER, "grunnloven_inventar.json")
UT = os.path.join(HER, "..", "nettside", "data.js")

# Paragrafer som har en delvis modell i Lean. Ingen av dem er bevist i sin helhet.
# Beskrivelse, eventuell simulator, Lean-modul, valgt definisjon og eventuelt bevis.
MODELLER = {
    "1": ("Et fritt, selvstendig, udelelig og uavhendelig rike med innskrenket og arvelig monarki.", "", "Riket", "statsformkrav", "manglendeKjennetegn"),
    "2": ("Demokrati, rettsstat og menneskerettigheter som sikringsformål. Verdigrunnlaget er ikke vurdert.", "", "Riket", "formålOppfylt", "sisteFormålAvgjør"),
    "3": ("Andre punktum. Lik behandling ved alle tre ervervsgrunnlag sikrer ikke i seg selv samme rettigheter og plikter som kongen.", "", "Riket", "likStilling", "sammeUtelatelse"),
    "4": ("Bekjennelse til den evangelisk-lutherske religion ved hvert tidspunkt som monark.", "", "Riket", "bekjennelsesplikt", "ettAvvikNok"),
    "5": ("Vern mot å lastes eller anklages personlig og et eget krav om at rådet bærer ansvaret.", "", "Riket", "ansvarsdeling", "vernAleneIkkeNok"),
    "11": ("Bosted, utenlandsopphold og særskilt samtykke til annen krone eller regjering.", "", "Riket", "kongekrav", "samtykkerErUavhengige"),
    "32": ("Navn og underskrift på beslutninger i kongens fravær.", "", "Riket", "utferdiget", "beggeFormkrav"),
    "34": ("Myndigheten til å bestemme arveberettigedes titler.", "", "Riket", "tittelkrav", ""),
    "35": ("Tronarvingens sete i statsrådet fra 18 år uten stemme eller ansvar.", "", "Riket", "rådssete", "seteUtenStemmeEllerAnsvar"),
    "114": ("Statsborgerskap, språk, tilknytning og unntaksgrupper for embeter.", "", "Riket", "embetskrav", "oppholdSomEnesteTilknytning"),
    "115": ("Samtykkekrav og forbud mot å overføre grunnlovsendrende myndighet.", "", "Riket", "tallkrav115", "minsteAntallJa115"),
    "116": ("Bruk av eiendom til gagn for den milde stiftelsen som eier den.", "", "Riket", "stiftelsesbruk", "annenStiftelseIkkeNok"),
    "117": ("Første punktum. Vern mot opphevelse av hver av rettene til odel og åsete.", "", "Riket", "vern", "énOpphevelseNok"),
    "118": ("Forbud mot nye grevskaper, baronier, stamhus og fideikommisser. Ren videreføring faller utenfor.", "", "Riket", "forbudtNyopprettelse", "bareSenereOpprettelse"),
    "119": ("Lik behandling ved ulik fødsel eller formue. Også en regel uten forsvarsplikt består likhetsprøven.", "", "Riket", "likPlikt", "likhetUtenPlikt"),
    "120": ("Både flaggets form og farger må fastsettes ved lov.", "", "Riket", "flaggkrav", "bareFargerIkkeNok"),
    "120 a": ("Norges Bank er angitt som landets sentralbank. Oppgavene er ikke modellert.", "", "Riket", "sentralbank", ""),
    "49": ("Frie og hemmelige valg.", "", "Valg", "gjennomført", ""),
    "50": ("Statsborgerskap, alder i valgåret og vilkår ved bosted i utlandet.", "valg.html", "Valg", "stemmerett", "fyllerAtten"),
    "51": ("Er både manntallsføring og innføring av stemmeberettigede regulert ved lov?", "", "Valg", "manntallsregler", "beggeEmnerKreves"),
    "54": ("Fireårsrytme, septemberfrist og vilkår for forlengelse, utsettelse og omvalg.", "", "Valg", "kanEndreValgting", "fareAleneErIkkeNokTilOmvalg"),
    "55": ("Etterlevelse av manntallsreglene og øvrige lovbestemte fremgangsmåter oppgis hver for seg.", "", "Valg", "gjennomført", "øvrigeReglerAvgjørNårRestenErOppfylt"),
    "56": ("Antall valgdistrikter.", "", "Valg", "distrikter", "direkteTotalt"),
    "58": ("Gjennomføring særskilt for hver kommune.", "", "Valg", "gjennomført", ""),
    "59": ("Direktemandater, sperregrense, omregning og 19 utjevningsmandater i hele valgoppgjøret.", "valg.html#panel-landsvalg", "Valgoppgjor", "GyldigValgoppgjør", "komplettValgoppgjørMulig"),
    "61": ("Stemmerett som nødvendig valgbarhetsvilkår.", "", "Storting", "valgbar", "utenStemmerett"),
    "62": ("Skillet mellom å stille til valg og å møte som representant.", "", "Storting", "utenMøteforbud", "statsrådKanVelgesMenIkkeMøte"),
    "63": ("Reservasjon, mottak av valg og melding ved valg i flere distrikter.", "", "Storting", "pliktTilMelding", "meldingForutsetterValg"),
    "64": ("Fullmakter, klage til Høyesterett og verv før og etter godkjent omvalg.", "", "Storting", "sitterIVervet", "vervVedOmvalg"),
    "65": ("Feriereise for representanter og innkalte vararepresentanter ved minst 14 dagers ferie.", "", "Storting", "feriereiseDekkes", "ferieForVara"),
    "66": ("Vern mot personlig heftelse og mot ansvar utenfor forsamlingene for meninger ytret der.", "", "Storting", "ansvarsvernUtenfor", "unntaketGjelderBareHeftelse"),
    "67": ("Samme personer uten duplikater ved konstituering.", "", "Storting", "rettSammensatt", "sammePersonerUtenDuplikater"),
    "68": ("Møtested og plikt til å kunngjøre unntak.", "", "Storting", "møtested", "kunngjøringsplikt"),
    "69": ("Kongens adgang til å sammenkalle Stortinget.", "", "Storting", "kanSammenkalle", "vilkårForSammenkalling"),
    "71": ("Ordinær fireårsperiode og virkningen av et godkjent omvalg for den enkelte.", "", "Storting", "iValgperioden", "tapVedOmvalg"),
    "72": ("Riksvalgstyrets sammensetning, funksjonstid og fratreden.", "", "Storting", "gyldigSammensetning", "gyldigGirTreDommere"),
    "74": ("Statsråders deltakelse og forbud mot forhandling i kongens nærvær.", "", "Storting", "statsrådKanDelta", "lukketKreverSamtykke"),
    "75": ("Tidsgrense for skattevedtak og særregler om apanasje og kontroll.", "", "Storting", "innenSkattefrist", "skattUtløper"),
    "82": ("Regjeringens opplysningsplikt og statsrådsmedlemmers uriktige eller villedende opplysninger.", "", "Storting", "bruddPåOpplysningsplikt", "bruddVedOpplysning"),
    "83": ("Betenkning fra Høyesterett om juridiske spørsmål.", "", "Storting", "kanInnhenteBetenkning", ""),
    "84": ("Oppmøte og flertall for unntak fra åpne dører eller trykt kunngjøring.", "", "Storting", "vedtattUnntak", "likeStemmerGirIkkeUnntak"),
    "85": ("Etterlevelse av ordre med formål å forstyrre Stortingets frihet og sikkerhet.", "", "Storting", "forræderi", "beggeFormålKreves"),
    "86": ("Riksrettens saker, sammensetning og minste foreldelsesfrist.", "", "Domstoler", "riksrettssak", "bareStortingetAnlegger"),
    "87": ("Alle tre domstolstyper behandler begge sakstyper. Ingen fordeling av enkeltsaker.", "", "Domstoler", "behandler", ""),
    "88": ("Høyesteretts størrelse, alderskrav og endelige dommer.", "", "Domstoler", "gyldigStørrelse", "størrelsesspenn"),
    "89": ("Prøvingsplikt og prøvingsgrunnlag i konkrete saker.", "", "Domstoler", "pliktTilPrøving", "ingenAbstraktPrøving"),
    "90": ("Dommerutnevnelse og vern før fylte 70 år.", "", "Domstoler", "grunnlovenForbyrAvsetting", "vernTil70"),
    "91": ("Plikt til å sikre uavhengig administrasjon ved de tre domstolstypene.", "", "Domstoler", "uavhengigAdministrasjon", "omfatterOgsåTingrettene"),
    "6": ("Linjer, fødselsrekkefølge og overgangsreglene for 1971 og 1990. Slektskretsen omfatter siste monarks etterkommere, søsken og søsknenes etterkommere.", "arv.html", "Arv", "søsken", "likestilt"),
    "7": ("Når ingen har arverett, heller ikke en ufødt, kan kongen foreslå en etterfølger for Stortinget. I modellen kan Stortinget bestemme valget ved avslag.", "", "Arv", "kanForeslå", "ufødtHindrerForslag"),
    "8": ("Kongen skal erklære seg myndig offentlig så snart han når den lovbestemte alderen. Modellen bruker 18 år.", "", "Arv", "myndig", "erklæringsplikt"),
    "9": ("Ved myndig tiltredelse avlegger kongen straks ed for Stortinget. Er det ikke samlet, nedlegges eden skriftlig i statsrådet og gjentas høytidelig på første storting.", "", "Arv", "kongeed", "måGjentaEden"),
    "12": ("Ordinære medlemmer, ekstraordinær tilkalling og familieforbud ved samtidig sete. Simulatoren prøver bare antallet ordinære medlemmer.", "statsrad.html", "Statsraad", "sammensetning", "stortingsmedlemUtelukket"),
    "13": ("Statsrådets styre under kongens reiser: avgjørelse ved stemmegivning, der statsministeren eller første tilstedeværende har to stemmer ved stemmelikhet.", "", "Fullmakter", "vedtatt", "dobbeltstemme"),
    "14": ("Utenfor statsrådet kan statssekretæren handle på vegne av sitt statsrådsmedlem så langt medlemmet bestemmer.", "", "Fullmakter", "innenFullmakt", "bareEgetMedlem"),
    "15": ("Plikter etter mistillitsvedtak: avskjedssøknad, at kongen må innvilge den, og bare nødvendige forretninger fra vedtak til fratreden for den som er rammet.", "statsrad.html", "Statsraad", "måSøke", "plikterVedMistillit"),
    "16": ("Forsøk med pengestøtte til tros- og livssynssamfunn. Alle får støtte og like medlemstall gir like beløp.", "", "Fullmakter", "støttePåLikLinje", "utenStøtte"),
    "17": ("Kongen kan gi og oppheve anordninger på bestemte områder. De gjelder høyst til neste storting og må respektere Grunnloven og lover gitt etter §§ 76–79.", "", "Fullmakter", "anordning", "utløpt"),
    "18": ("Kongen lar i alminnelighet innkreve skatter og avgifter som Stortinget pålegger.", "", "Fullmakter", "innkrevingsplikt", "pliktOppfylt"),
    "19": ("Statens eiendommer og regalier skal brukes slik Stortinget har bestemt og samfunnet er best tjent med.", "", "Fullmakter", "forsvarligForvaltning", "bedreAlternativ"),
    "20": ("Benådning bare etter dom, domfeltes valg, og grensen i riksrettssaker uten Stortingets samtykke.", "", "Fullmakter", "benådning", "riksrettKreverSamtykke"),
    "21": ("Kongens utnevnelse etter høring i samme sak. Egen prøve av forbudet mot at kongelige prinser bekler sivile embeter.", "", "Fullmakter", "utnevnelse", "kreverRettHøring"),
    "22": ("Avskjed uten dom ved nådd lovgrense eller etter høring i samme sak for særgruppen. Egne prøver av suspensjon, forflytning og åremål.", "", "Fullmakter", "avskjedUtenDom", "vernFørAldersgrensen"),
    "23": ("Ordener, offentlig kunngjøring, rang og tittel ved avskjed i nåde og forbud mot særfordeler.", "", "Fullmakter", "orden", "tildelingUtenKunngjøring"),
    "24": ("Kongen velger og avskjediger sin hoffstat og sine hoffbetjenter etter eget omdømme.", "", "Fullmakter", "hoffmyndighet", "grenseForHoffmyndighet"),
    "25": ("Tredje til femte ledd. Alliert adgang fritar ikke fra samtykkekrav ved endret størrelse eller utsending som vesentlig svekker forsvaret.", "", "Fullmakter", "kreverSamtykke25", "alliertAdgang"),
    "26": ("Andre ledd. Er samtykkekravet for binding oppfylt for en folkerettslig avtale?", "", "Fullmakter", "avtalekrav", "samtykkeMangler"),
    "27": ("Personlig møteplikt og beslutningsdyktighet vurderes hver for seg. Over halvparten må være til stede.", "statsrad.html", "Statsraad", "beslutningsdyktig", "akkuratHalvparten"),
    "28": ("Foredrag av innstillinger om embetsutnevnelser og andre viktige saker. Kongen kan unnta egentlige militære kommandosaker.", "", "Fullmakter", "foredrag", "unntakFraForedrag"),
    "29": ("Hvor mange som må konstitueres når lovlig forfall gjør statsrådet ikke beslutningsdyktig.", "statsrad.html", "Statsraad", "mangler", "minsteTillegg"),
    "30": ("Egen protokoll for hemmeligholdte diplomatiske saker og kommandosaker. Kraftige motforestillinger og protokollføring av egen mening ved opplevd rettsstrid.", "", "Fullmakter", "protestpliktOppfylt", "muntligAleneUtilstrekkelig"),
    "31": ("Kontrasignatur ved Kongens utferdigelse: den som foredro saken i kommandosaker, ellers statsministeren eller første tilstedeværende.", "statsrad.html", "Statsraad", "kontrasignert", "entydigRolle"),
    "36": ("For arveberettigede prinser og prinsesser krever ekteskap kongens tillatelse. Annen krone eller regjering krever kongens samtykke og minst to tredjedeler av stemmene i Stortinget. Brudd rammer også etterkommerne.", "arv.html#panel-taper", "Arv", "tapILinjen", "tapGårIArv"),
    "37": ("Kongelige prinser og prinsesser står personlig til ansvar bare for kongen eller den han forordner til dommer.", "", "Arv", "rettDommer", ""),
    "39": ("Dør kongen mens tronfølgeren er umyndig, skal statsrådet straks innkalle Stortinget.", "", "Arv", "straksinnkalling", "innkallingsvilkår"),
    "40": ("Statsrådet bestyrer riket etter Grunnloven til Stortinget er samlet og har anordnet regjeringen under mindreårigheten.", "", "Arv", "underMindreårighet", "formynderstyre"),
    "41": ("Ved fravær fra riket utenom felt eller sykdom som hindrer styret prøves først den nærmest arveberettigede, deretter dennes barn hvis det står som nummer to. Begge må hver for seg være myndige og kunne styre. Ellers overtar statsrådet.", "arv.html#panel-regent", "Arv", "regent", "barnetsVilkår"),
    "43": ("Stortinget velger formyndere som bestyrer regjeringen for en umyndig konge.", "", "Arv", "rettValgorgan", "bareStortinget"),
    "44": ("Eden for prinsen eller prinsessen som forestår regjeringen etter § 41: skriftlig for Stortinget eller i statsrådet, og bare én gang per person.", "arv.html#panel-regent", "Arv", "regented", "edsplikt"),
    "45": ("Formynderne avlegger regnskap overfor kongen og Stortinget så snart statsstyrelsen opphører.", "", "Arv", "regnskapspliktOppfylt", "beggeMottakere"),
    "46": ("Uteblir straksinnkallingen etter § 39, skal Høyesterett sørge for innkalling så snart fire uker er gått. Modellen forutsetter at innkalling fortsatt mangler.", "", "Arv", "høyesterett", "fireUker"),
    "47": ("Stortinget bør fastsette bestyrelsen av den umyndige konges oppdragelse hvis begge foreldrene er døde og ingen av dem har gitt skriftlig bestemmelse om dette.", "", "Arv", "børOrdneOppdragelse", "vilkårForOppdragelse"),
    "48": ("Er kongestammen utdødd og ingen tronfølger utkåret, velger Stortinget ny konge eller dronning. Statsrådet styrer i mellomtiden etter § 40.", "", "Arv", "nyvalg", "mellomstyreVedNyvalg"),
    "57": ("169 representanter fordelt på 19 valgdistrikter etter innbyggere, areal og minst fire mandater per distrikt.", "valg.html#panel-landsvalg", "Valgoppgjor", "fordelDistrikter", "fordelDistrikter_krav"),
    "73": ("Oppmøte ved ordinære møter og grunnlovsforslag.", "votering.html", "Grunnlovsendring", "vedtaksført", "oppmøtegrense"),
    "76": ("Forslagsrett, tre dagers mellomrom og ny behandling etter merknader.", "lovgang.html", "Lovgang", "forelegg", "vilkårForForeleggelse"),
    "77": ("Når en lovbeslutning sendes til kongen for sanksjon.", "lovgang.html", "Lovgang", "forelegg", "vilkårForForeleggelse"),
    "78": ("Underskrift, retur og forbud mot ny foreleggelse i samme sesjon.", "lovgang.html", "Lovgang", "steg", "returBinder"),
    "79": ("Når et uendret lovvedtak blir lov uten kongelig sanksjon.", "lovgang.html", "Lovgang", "unntak", "utenSanksjon"),
    "80": ("Virkningen av manglende svar ved endelig sesjonsslutt.", "lovgang.html", "Lovgang", "steg", "avsluttetSak"),
    "81": ("Hvilke lover som krever kongelig utferdigelsesform.", "lovgang.html", "Lovgang", "kreverKongeligForm", "formkrav"),
    "92": ("Respekt og sikring av rettigheter etter Grunnloven og bindende menneskerettighetstraktater.", "", "Rettigheter", "myndighetsplikt", "respektAleneIkkeNok"),
    "93": ("Forbud mot dødsdom, tortur, umenneskelig og nedverdigende behandling, slaveri og tvangsarbeid. Statens verneplikt.", "", "Rettigheter", "vern93", "forbudUavhengigAvTiltak"),
    "94": ("Lovgrunnlag, fremgangsmåte, nødvendighet, forholdsmessighet og domstolskontroll ved frihetsberøvelse.", "rettigheter.html#frihet", "Rettigheter", "frihet", "utenHjemmel"),
    "95": ("Rettferdig rettergang og alternative grunner til å lukke et rettsmøte.", "rettigheter.html#lukking", "Rettigheter", "lukking", "lukkingTrengerGrunn"),
    "96": ("Lov før dom, dom før straff og uskyldspresumsjonen.", "", "Rettigheter", "straffekrav", "straffKreverHjemmel"),
    "97": ("Følgen av forbudt tilbakevirkning for anvendelse av en lov. Den rettslige klassifiseringen er inndata.", "rettigheter.html#tilbakevirkning", "Rettigheter", "tilbakevirkning", "tilbakevirkningHindrerAnvendelse"),
    "98": ("Andre ledd. Forskjellsbehandling av mennesker må være både saklig og forholdsmessig.", "", "Rettigheter", "likebehandling", "saklighetIkkeNok"),
    "100": ("Nødvendige vilkår for å begrense frimodige ytringer. Fire ja avgjør ikke om forhåndssensur er tillatt.", "rettigheter.html#ytring", "Rettigheter", "ytring", "ytringAleneIkkeNok"),
    "101": ("Foreningsfrihet og retten til å møtes i fredelige forsamlinger og demonstrasjoner.", "", "Vern", "omfattetForening", "foreningUavhengigAvMøtet"),
    "102": ("Privatliv, familieliv, hjem og kommunikasjon. Husransakelse og plikten til å verne personlig integritet.", "", "Vern", "husransakelseTillatt", "åpentVedKrimineltTilfelle"),
    "104": ("Retten til å bli hørt, vekten av barnets mening og barnets beste som grunnleggende hensyn.", "", "Vern", "vurder104", "hørtErIkkeNok"),
    "105": ("Full erstatning fra statskassen når statens tarv krever avståelse til offentlig bruk.", "", "Vern", "oppfylt105", "fullErstatningOppfyller"),
    "106": ("Bevegelsesfrihet, bosted, utreise og norske statsborgeres rett til innreise.", "", "Vern", "nektInnreiseTillatt", "statsborgerAlltidInn"),
    "108": ("Tilrettelegging for samisk språk, kultur og samfunnsliv.", "", "Vern", "dekker108", "språkAleneIkkeNok"),
    "109": ("Utdannelse og opptak. Et eget bostedskrav kan gi ulik adgang selv ved like poeng.", "", "Vern", "likeKvalifisert", "likePoengUlikAdgang"),
    "110": ("Tilrettelegging for arbeid eller næring kan gå sammen med rett til offentlig støtte.", "", "Vern", "rettTilStøtte", "ingenJobbgaranti"),
    "112": ("Miljøinformasjon, ressursforvaltning og hensynet til fremtidige generasjoner.", "", "Vern", "vurder112", "utenEtterslektenBrudd"),
    "113": ("Lovgrunnlag for myndighetenes inngrep overfor den enkelte, prøvd ved frihetsberøvelse og ytringsbegrensninger.", "rettigheter.html#frihet", "Rettigheter", "lovgrunnlag", "utenHjemmel"),
    "121": ("Grunnlovsendring og frister. Kan et vedtak senke flertallskravet for neste sak?", "selvendring.html", "Selvendring", "tillatt", "åpenStart"),
}
STATUSKODE = {"gjeldende": "g", "opphevet": "o", "tom": "t"}
PUNKTUMKODE = {"modellert": "m", "lov": "l", "standard": "s"}
PUNKTUMTALL = ("punktum_totalt", "punktum_modellert", "punktum_lov", "punktum_standard")


def lean_fil(modul):
    return "../Grunnloven/%s.lean" % modul


def henvisning_rel(henvisning):
    return "../" + henvisning


def punktumrad(pkt):
    """Kompakt punktum: [nr, bokstav, kode, beskrivelse, ...].

    m: [Lean-fil, definisjon, teorem]
    l: [lovgrunnlag, henvisning] og eventuelt [Lean-fil, definisjon, teorem]
    s: [premiss, Lean-fil, henvisning]
    """
    kode = PUNKTUMKODE[pkt["status"]]
    rad = [pkt["nr"], pkt.get("bokstav", ""), kode, pkt["beskrivelse"]]
    if kode == "m":
        rad += [lean_fil(pkt["modul"]), pkt["definisjon"], pkt["teorem"]]
    elif kode == "l":
        rad += [pkt["lov_grunnlag"], henvisning_rel(pkt["henvisning"])]
        if pkt.get("definisjon") or pkt.get("teorem"):
            rad += [lean_fil(pkt["modul"]) if pkt.get("modul") else "", pkt.get("definisjon", ""), pkt.get("teorem", "")]
    else:
        rad += [pkt["premiss"], lean_fil(pkt["modul"]), henvisning_rel(pkt["henvisning"])]
    return rad


def overskriftsankre(sti):
    """Ankrene GitHub lager for overskriftene i en Markdown-fil."""
    ankre, sett, i_kode = set(), {}, False
    with open(sti, encoding="utf-8") as f:
        for linje in f:
            if linje.lstrip().startswith("```"):
                i_kode = not i_kode
                continue
            m = None if i_kode else re.match(r"#{1,6}\s+(.*?)\s*#*\s*$", linje)
            if not m:
                continue
            anker = re.sub(r"[^\w\- ]", "", m.group(1).strip().lower()).replace(" ", "-")
            n = sett.get(anker, 0)
            sett[anker] = n + 1
            ankre.add(anker if n == 0 else "%s-%d" % (anker, n))
    return ankre


TOLKNINGER = os.path.join(ROT, "TOLKNINGER.md")
ANKRE = overskriftsankre(TOLKNINGER) if os.path.isfile(TOLKNINGER) else set()


def lag_data(inv):
    k = inv["kilde"]
    data = {
        "kilde": {
            "tittel": k["tittel"], "url": k["url"], "eli": k["eli"],
            "sistEndret": k["sist_endret"], "hentet": k["hentet_utc"][:10],
            "merknad": " ".join(k.get("versjonsmerknad", [])),
        },
        "sammendrag": {n: inv["sammendrag"][n] for n in (
            "kapitler", "paragrafer", "gjeldende_paragrafer", "opphevede_paragrafer",
            "tomme_paragrafer", "ledd_totalt", "listepunkter_totalt") + PUNKTUMTALL},
        "kapitler": [[kap["bokstav"], kap["tittel"], kap["id"]] for kap in inv["kapitler"]],
        # [id, kapittel, status, ledd, listepunkter, anker-suffiks, merknad, flyttet til]
        "paragrafer": [],
        "modeller": {pid: [tekst, side, f"../Grunnloven/{modul}.lean", regel, bevis]
                     for pid, (tekst, side, modul, regel, bevis) in MODELLER.items()},
        # pid -> ledd -> punktum, se punktumrad.
        "punktum": {p["id"]: [[punktumrad(pkt) for pkt in ledd["punktum"]] for ledd in p["ledd_liste"]]
                    for p in inv["paragrafer"] if p["status"] == "gjeldende"},
    }
    for p in inv["paragrafer"]:
        rad = [p["id"], p["kapittel"], STATUSKODE[p["status"]], p["ledd"], p["listepunkter"],
               p["anker"].replace("PARAGRAF_", "")]
        if p.get("opphevet_merknad") or p.get("innhold_flyttet_til"):
            rad += [p.get("opphevet_merknad", ""), p.get("innhold_flyttet_til", "")]
        data["paragrafer"].append(rad)
    return data


def kontroller(inv, data):
    feil = []
    s, ps = inv["sammendrag"], data["paragrafer"]
    if len(ps) != s["paragrafer"] or len(ps) != 122:
        feil.append("forventet 122 paragrafer, fant %d" % len(ps))
    if len(data["kapitler"]) != s["kapitler"]:
        feil.append("kapittelantall avviker")
    for kode, felt in (("g", "gjeldende_paragrafer"), ("o", "opphevede_paragrafer"), ("t", "tomme_paragrafer")):
        if sum(1 for r in ps if r[2] == kode) != s[felt]:
            feil.append("antall %s avviker" % felt)
    if sum(r[3] for r in ps) != s["ledd_totalt"]:
        feil.append("leddtotal avviker")
    ider = [r[0] for r in ps]
    if len(set(ider)) != len(ider):
        feil.append("dupliserte paragraf-ID-er")
    bokstaver = {b for b, _, _ in data["kapitler"]}
    if any(r[1] not in bokstaver for r in ps):
        feil.append("paragraf i ukjent kapittel")
    gjeldende = {r[0] for r in ps if r[2] == "g"}
    for pid in sorted(gjeldende - MODELLER.keys()):
        feil.append("mangler delmodell for gjeldende § %s" % pid)
    for pid in sorted(MODELLER.keys() - gjeldende):
        feil.append("modellert § %s er ikke gjeldende" % pid)

    # Ledd og punktum.
    pd = data["punktum"]
    if set(pd) != gjeldende:
        feil.append("punktumdekningen dekker ikke nøyaktig de gjeldende paragrafene")
    leddtall = {r[0]: r[3] for r in ps}
    telling = {k: 0 for k in PUNKTUMKODE.values()}
    for pid, ledd in pd.items():
        if len(ledd) != leddtall.get(pid):
            feil.append("§ %s: %d ledd i punktumdekningen, forventet %s" % (pid, len(ledd), leddtall.get(pid)))
        for lnr, punktum in enumerate(ledd, 1):
            if not punktum:
                feil.append("§ %s %d. ledd har ingen punktum" % (pid, lnr))
            for rad in punktum:
                telling[rad[2]] += 1
                hvor = "%s:%d:%d" % (pid, lnr, rad[0])
                if not rad[3].strip():
                    feil.append("%s: tom beskrivelse" % hvor)
                lenker = {"m": rad[4:5], "l": rad[5:7], "s": rad[5:7]}[rad[2]]
                navn = {"m": rad[5:7], "l": rad[7:9], "s": rad[4:5]}[rad[2]]
                if rad[2] == "l" and not rad[4].strip():
                    feil.append("%s: mangler lovgrunnlag" % hvor)
                for lenke in lenker:
                    if not lenke:
                        continue
                    fil, _, anker = lenke.partition("#")
                    if not fil.startswith("../") or not os.path.isfile(os.path.join(ROT, fil[3:])):
                        feil.append("%s: lenkemålet %s finnes ikke" % (hvor, fil))
                    if fil == "../TOLKNINGER.md":
                        if not anker.strip():
                            feil.append("%s: henvisningen til TOLKNINGER.md mangler anker" % hvor)
                        elif anker not in ANKRE:
                            feil.append("%s: TOLKNINGER.md har ingen overskrift med ankeret #%s" % (hvor, anker))
                for n in navn:
                    if n and not n.startswith("Grunnloven."):
                        feil.append("%s: Lean-navnet %s ligger utenfor Grunnloven" % (hvor, n))
    antall = sum(telling.values())
    for felt, verdi in zip(PUNKTUMTALL, (antall, telling["m"], telling["l"], telling["s"])):
        if s.get(felt) != verdi:
            feil.append("%s er %s i inventaret, men data.js har %d" % (felt, s.get(felt), verdi))
        if data["sammendrag"].get(felt) != verdi:
            feil.append("%s i data.js avviker fra punktumlisten" % felt)
    return feil


def som_js(data):
    kropp = json.dumps(data, ensure_ascii=False, separators=(",", ":"))
    kropp = kropp.replace("],[", "],\n[")  # én rad per linje gir lesbare differ
    return ("/* Generert av kilder/lag_oversikt.py fra grunnloven_inventar.json. Ikke rediger for hånd.\n"
            "   Bare struktur og metadata, ingen lovtekst. */\n"
            "var GRUNNLOV_DATA = " + kropp + ";\n")


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--sjekk", action="store_true", help="sammenlign med lagret data.js uten å skrive")
    ap.add_argument("--inventar", default=INVENTAR, help="inventaret som leses (standard: %(default)s)")
    ap.add_argument("--ut", default=UT, help="data.js som skrives eller sjekkes (standard: %(default)s)")
    a = ap.parse_args()
    for strom in (sys.stdout, sys.stderr):
        strom.reconfigure(encoding="utf-8")
    with open(a.inventar, encoding="utf-8") as f:
        inv = json.load(f)
    if inv.get("skjemaversjon", 1) < 2 or "punktum_totalt" not in inv["sammendrag"]:
        print("Inventaret mangler ledd- og punktumdekning (skjemaversjon 2). Kjør lag_grunnlovsinventar.py først.", file=sys.stderr)
        return 1
    data = lag_data(inv)
    feil = kontroller(inv, data)
    for side in sorted({mål for rad in data["modeller"].values() for mål in rad[1:3] if mål}):
        if not os.path.isfile(os.path.join(os.path.dirname(UT), side.split("#")[0])):
            feil.append("Mangler lenkemål for modell: " + side)
    if feil:
        print("Kontroll feilet:\n  " + "\n  ".join(feil), file=sys.stderr)
        return 1
    tekst = som_js(data)
    if a.sjekk:
        try:
            with open(a.ut, encoding="utf-8") as f:
                lagret = f.read()
        except FileNotFoundError:
            print("data.js finnes ikke.", file=sys.stderr)
            return 1
        if lagret != tekst:
            print("data.js er utdatert. Kjør lag_oversikt.py på nytt.", file=sys.stderr)
            return 1
        print("data.js stemmer med inventaret (%d paragrafer, %d punktum)." % (len(data["paragrafer"]), data["sammendrag"]["punktum_totalt"]))
        return 0
    with open(a.ut, "w", encoding="utf-8", newline="\n") as f:
        f.write(tekst)
    print("Skrev %s (%d paragrafer, %d punktum, %d byte)." % (os.path.normpath(a.ut), len(data["paragrafer"]),
          data["sammendrag"]["punktum_totalt"], len(tekst.encode("utf-8"))))
    return 0


if __name__ == "__main__":
    sys.exit(main())
