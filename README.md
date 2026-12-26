# Steal a Creature! · Bloomwake

Version 2.2 med Mossy Bushfox för privat test i Roblox Studio. Spelet har engelska menyer. Öppna **StealACreature.rbxl** med **File → Open from File** och tryck **Play**. Du behöver inga tillägg, API-nycklar eller externa modell-ID:n för att börja testa. Platsfilen är byggd och återinläst i Lune. Den har ännu inte provkörts i Studio.

## Nytt i Emerald Forest

![Mossy Bushfox i Blender](assets/bushfox/previews/hero.png)

- [Öppna platsfilen](StealACreature.rbxl) · [Blender, FBX, GLB, animationer och import](assets/bushfox/README.md) · [Film](assets/bushfox/previews/Bushfox.mp4)
- **3D i Play**. Modellens speldata finns i platsfilen. Klienten skapar ett delat EditableMesh. Kontrollera **Experience Settings → Security → Allow Mesh / Image APIs** om du bara ser pixelporträtt. Funktionen är avstängd som standard i publicerade upplevelser och beror på Roblox behörigheter och ledigt grafikminne. Det går att spela med porträtten.
- Prova **Journal → Mossy Bushfox → Open 3D study** för att vrida räven och välja bland tio rörelser. 3D-versionen visas även vid start, vid lyan i Emerald Forest och när räven är utrustad. Alla övriga arter använder fortfarande fältporträtt.
- Ta ägget i bo 2, kläck det och välj **Equip**. Samla tre ljus i ordning. Börja vid stenporten bakom lyan, fortsätt till den glödande svampringen och sök sedan bakom vattenfallet. Belöningen är 40 nektar, +1 band och en sekund kortare väntetid för spurt när räven är utrustad.

![Stenporten och den förenklade spelfiguren i Blender](docs/Grove.png)

![Blenderöversikt av geometrin i platsfilen](docs/Archipelago.png)

## Firefly Dash

Efter de tre ljusen kan du springa mot ditt eget rekord. Välj **Journal → Map → Track Firefly Dash** med Mossy Bushfox utrustad. Starta vid lyan och invänta **GO**. Följ eldflugorna genom Roots, Moonwell och Mist och tillbaka till räven. Spring inom fem studs från varje ljus. Passagerna registreras automatiskt.

Du har 30 sekunder. Guld kräver högst 7,0 sekunder och silver högst 9,5. Övriga genomförda lopp ger brons. Din bästa tid syns på kartan. Använd **End run** eller **B** på handkontroll för att avbryta. Med **Reduced motion** står eldflugorna stilla längs rutten.

## Nytt i vägvisningen

Kompassen leder via broarna även när du byter ö. När någon redan har tagit ägget räknar kompassen ner tills det kommer tillbaka. Öppna **Journal → Map** för att spåra Bushfox-boet eller utrusta räven och fortsätta ljusspåret från senaste fyndet.

## Första rundan

1. Följ de mintgröna pilarna förbi den gyllene blomman. Gå över bron till Emerald Forest. Ta första ägget med **E**, **X** på handkontroll eller genom att trycka på uppmaningen. Arten står på boet.
2. Vänd hem. Du får ett litet försprång innan väktaren börjar jaga dig. Använd **Shift**, **R2** eller **Dash** för att spurta. Bron är den säkra vägen. Hoppa mellan stenarna vid sidan för att ladda om spurten vid den gula kristallen. En annan spelare utan ägg kan spurta intill dig för att distrahera väktaren.
3. Ägget kläcks automatiskt när du kommer in i fristaden, inom 50 studs från mitten. Om väktaren hinner ikapp förlorar du bara ägget du bär. Varje bo fylls på efter 12 sekunder.
4. Öppna **Journal** med **J**, **Y** eller knappen. Bläddra mellan områdena, spåra en ny art, välj följeslagare och utveckla dina fynd. Alla arter ger nektar var tionde sekund. Den utrustade följeslagaren ger också en förmåga.
5. Två olika arter ger tillgång till äggen i Crystal Caverns och fem öppnar Forgotten Jungle. Alla kan besöka öarna. För det sjätte boet på varje ö behöver du först aktivera **Moon** och sedan **Sun**. Sigillen gäller för ditt nuvarande besök på servern.
6. Återvänd till fristaden för **Market**, utveckling och **DNA Lab**. Två vuxna föräldrar, Mossy Bushfox och Opal Bat, plus 60 nektar ger Aurora Jackalope. Föräldrarna stannar hos dig. **Map → Track plot** leder till din tomt.

**Trade** byter ett kostnadsfritt DNA-prov från din senaste kläckning. Båda behöver känna till varandras arter, ha olika prov och vara i fristaden på samma server. Båda söker och granskar bytet. När båda bekräftat får var och en +1 i band med den mottagna arten. Nästa kläckning ersätter oanvända prov. De försvinner när du lämnar servern. Sparade varelser kan aldrig lämnas bort.

**Bloom Titan** återkommer var femte minut. Under 90 sekunder ska gruppen kläcka två ägg sammanlagt. Varje närvarande deltagare får 30 nektar en gång per omgång. Du kan också nå målet själv. Det finns inga köp för Robux, dagliga krav eller slumpade belöningar.

## Testa och publicera

- Använd **Test → Server & Clients** med två klienter. Följ [testprotokollet](docs/TESTS.md) och kontrollera Output. Studio använder minne, så en ny Studio-server börjar med ett tomt register.
- Spara en separat kopia av manuella Studio-ändringar. Byggskriptet skriver om platsfilen från källkoden.
- Använd **File → Publish to Roblox As…** och skapa en separat privat testupplevelse. Välj rätt ägare och sätt kapaciteten till **6 spelare** för platsen i Creator Dashboard. Större servrar får slut på tomter. Undvik att skriva över en befintlig upplevelse.
- Testa riktiga DataStores i en privat publicerad testupplevelse med Roblox-klienten. Aktivera inte Studio-åtkomst till produktionsdata. Kontrollera återanslutning, mobil, handkontroll, behörigheter och resurser innan offentlig publicering. Fyll i Roblox aktuella innehållsfrågor och välj publik först när testerna är godkända. Inget har publicerats här.

## Bygg från källkoden

På Linux x86-64 med Python 3 och Bash, kör från projektroten.

```sh
python3 tools/bootstrap.py
bash tools/check.sh
```

Installationen kontrollerar arkivens SHA-256 och lägger verktygen i build/bin. På Mac installerar du motsvarande versioner av [Rojo 7.8.1](https://github.com/rojo-rbx/rojo/releases/tag/v7.8.1), [Lune 0.11.2](https://github.com/lune-org/lune/releases/tag/v0.11.2) och [Luau 0.751](https://github.com/luau-lang/luau/releases/tag/0.751) i PATH. Kör därefter Bash-skriptet. På Windows kan du använda WSL. Rojo skapar en mellanfil med koden. Lune lägger till världen, ljuset och interaktionspunkterna i den slutliga binärfilen. Enbart rojo build ger en ofullständig karta.

För nya översikter efter bygget behövs Blender 4.3 och för porträttarket Python med Pillow samt DejaVu Sans. Kör med Lune i PATH.

```sh
lune run tools/dump
blender -b -t 4 --python-exit-code 1 -P tools/overview.py
python3 tools/fieldguide.py
```

## Material

- [Fältguide med 19 porträtt och tre väktare](docs/FieldGuide.png)
- [Emerald Forest i Blender](docs/Forest.png)
- [Arkitektur, designbeslut och nästa etapp](docs/DESIGN.md)
- [Källor och licenser](docs/SOURCES.md)
- [Testresultat och kvarstående kontroller](docs/TESTS.md)
