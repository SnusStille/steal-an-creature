# Testprotokoll · Bloomwake

**Status** Alla kontroller i bash tools/check.sh gick igenom i Linux. [Körlogg](test-output.txt) och [platsfilens SHA-256](place.sha256) avser den levererade versionen. Ingen provkörning i Studios spelmotor, på mobil eller i en publicerad Roblox-server har gjorts. Förhandsbilderna är separata Blender-renderingar av byggd geometri. Material, skuggor och ljus är approximationer. De visar inte spelets gränssnitt.

## Körda kontroller

| Kontroll | Resultat och omfattning |
| --- | --- |
| Bygge och återinläsning | Versionslåsta verktyg laddades ned och verifierades. Källmaterialets fyra kontrollsummor stämde. Luau-kompilering och Rojo/Lune-bygge lyckades. Binär platsfil med 2 070 delar, en spawn, 32 promptar, två RemoteEvents och 17 inbäddade skript. Samtliga skript matchade källan. |
| Blender och utbyte | [Kontrollogg](blender-tests.txt). Återöppnad .blend, båda FBX-modellerna, GLB och tio individuella FBX-klipp. 25 ben, UV, vikter och texturer har kontrollerats. Blender-vyer granskades från fyra håll och i närbild. |
| Inbyggd mesh | Platsens data jämfördes byte för byte med Bushfox.bfx. Lune läste 4 477 hörn, 7 580 användbara trianglar och 25 ben. Alla tio klipp samplades på Bone-instanser. EditableMesh-anrop och ytvisning simulerades. |
| Firefly Dash | Inbäddad server och klient med simulerade positioner och signaler. Startavstånd, avbrott, nedräkning, spurt, fyra passager, rekord vid återanslutning och förnyat försök kontrollerades. Regeltest för tjuvstart, fel ordning, timeout, medaljer, orimliga tider och långsammare omspel. |
| Kompass | 324 kombinationer av bon, 18 vägar hem med ägg och 36 vägar till och från tomter har följts i steg om högst 1,7 studs mot öarnas radier och broarnas bredd. Detta är ett geometriskt test utan Roblox-fysik. Nedkylningen på servern och kartans val av följeslagare har också kontrollerats. |
| Ljusspår | Två simulerade spelare. Bo 2, återkomst, utrustning, försök på för stort avstånd, tre ljus, skydd mot dubbla belöningar och återanslutning. Profiler utan det nya fältet kontrollerades. |
| Porträtt | 22 mönster återskapades exakt ur rektanglar. Fältguiden granskades visuellt. |
| Spelregler | 13 testgrupper. Startprofil, upplåsning, blockering av dubbla försök, felaktiga kommandon, ekonomi, utveckling, hybrid, rörelse, spurt, refill, assistans, väktare, sköld, gemensamt mål och sessionslås. Alla 18 simulerade brovägar från bon i platsfilen nådde kläckning, inklusive kontroller av sigill. Ingen kollisionssimulering. |
| Server | Det inbäddade huvudskriptet kördes med två simulerade spelare, manuell klocka, positioner och ersättningar för Roblox-tjänster. Skilda tomter, samtidig äggjakt, köp, inkomst, avvisad förflyttning, återanslutning och serveravslut fungerade. |
| Klient | Det inbäddade lokala skriptet kördes med simulerade händelser och gränssnittsobjekt. Start, jakt, kläckning, fyra journalsidor, utrustning, utveckling, marknad, fusion, karta, bytesbekräftelse, inställningar och full samling genomfördes. Detta mäter inte hur UI ser ut eller reagerar på en fysisk enhet. |
| Sparfel | En simulerad DataStore gav läsfel, förlorat svar, befintligt lås, skrivfel och okänd profilversion. Kontrollerna bekräftade att data bevarades, omförsök gjordes och en gammal skribent avvisades. |
| Bytessäkerhet | Separata test av två godkännanden, förfalskade och gamla matchnummer, avbrott, utgången match och upprepade bekräftelser. Bara ett lyckat byte delade ut bonus. |
| Prestanda | 100 000 beräkningar av isolerad jaktlogik i Lune tidsmättes på byggmaskinen, se körloggen. Tiden gäller bara testloopen. Bildfrekvens, Roblox-fysik, GUI, dataöverföring och strömning ingick inte. |

Klienttestet kör även 3D-styrningen med simulerade MeshParts, karaktärshastigheter och underlag. Alla tio rörelselägen, avståndsgränser och återgång till porträtt kontrollerades. Det återstår att bekräfta att Roblox renderar den dynamiska skinningen på riktiga enheter.

## Kontroller före publicering

- [ ] **Bushfox**. Starta Play med API-stöd. Kontrollera modellen vid start, i journalen, i lyan, på tomten och som följeslagare. Jämför alla tio klipp, ringa in glidande tassar, prova Reduced motion och växla utrustning under förflyttning. Kontrollera också porträtt när API-åtkomst saknas.

- [ ] **Firefly Dash**. Kontrollera eldflugor och vändpunkter med två samtidiga löpare på olika sträckor. Jämför tid och medalj efter återanslutning i privat testmiljö. Prova Reduced motion, avbrott med handkontroll och fördröjd nätverkstrafik.
- [ ] **Studio Play**. Kontrollera Output, startkamera, att alla broar går att korsa, första ägget, att stå still tills väktaren fångar spelaren, död under jakt och automatisk kläckning. Testa också hoppvägarna, båda sigillen och guidning hem från sidobon.
- [ ] **Server & Clients**. Starta två klienter. Ta samma ägg samtidigt. Kontrollera att endast en kan bära det, att alla ser samma nedkylning och att lagkamratens spurt hjälper högst en gång. Öka till sex klienter och kontrollera tomter, strömning och inkomst.
- [ ] **Trade**. Låt båda upptäcka arterna 1 och 2 i motsatt ordning. Jämför erbjudandena. Avbryt efter ett godkännande, lämna området under ett nytt byte och genomför sedan ett byte. Kontrollera att varje part får precis ett band och behåller sina varelser.
- [ ] **Tillgänglighet**. Använd emulator och fysiska enheter. Kontrollera små mobilskärmar, säker skärmyta, hoppknapp, handkontrollfokus, ljudreferens och minskad rörelse. Verifiera att skyltar och kompass är tydliga i skymning.
- [ ] **Prestanda**. Mät med MicroProfiler och utvecklarkonsol vid sex spelare och samtidig jakt under pollenregn. Kontrollera CPU, minne, grafik, fysik och nätverk på en äldre telefon. Ett första mål är stabila 30 bilder/s på vald testenhet.
- [ ] **Privat publicerad miljö**. Prova första inloggning, återanslutning, autosparning, avstängning, fördröjda DataStore-anrop och anslutning till annan server. Följ upp eventuella förlorade framsteg. Håll testdata skilda från riktiga spelarprofiler.
