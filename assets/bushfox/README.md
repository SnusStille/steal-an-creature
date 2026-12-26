# Mossy Bushfox · Emerald Forest 02

![Mossy Bushfox i Blender](previews/hero.png)

Denna figur bygger på den sjätte referensbilden i projektbriefen. Den bärande silhuetten är den stora välvda svansen med flera lager blad, triangulära öron och de mörka tassarna. Irisen har en limegrön ytterkant och en mörk, varm kontur. Kinder och bröst är ljusare så att uttrycket går att läsa mot skogen. Konturerna är avsiktligt facetterade. Alla geometrier och texturer har skapats för projektet.

## Välj fil

| Fil | Användning |
| --- | --- |
| [MossyBushfox.blend](MossyBushfox.blend) | Redigerbar Blender 4.3-scen med 25 ben, tio Actions, UV-karta, packade bilder, belysning och kamera. |
| [MossyBushfox.glb](MossyBushfox.glb) | Full modell, material, skelett och alla tio animationer i en fil. |
| [MossyBushfox.fbx](MossyBushfox.fbx) | Full modell med bindpose och skelett, 14 698 trianglar. |
| [MossyBushfox_Roblox.fbx](MossyBushfox_Roblox.fbx) | Lättare skinnad version för manuell 3D-import. Cirka 7 600 trianglar. |
| [BaseColor](MossyBushfox_BaseColor.png) och [Roughness](MossyBushfox_Roughness.png) | UV-bakade färg- och grovlekskartor, 2 048 × 2 048. Använd sRGB för färg och Non-Color för grovlek. Inga metalliska material. |
| [clips](clips) | Separata FBX-rörelser för samma rigg, utan dubbletter av själva meshen. |
| [Bushfox.bfx](Bushfox.bfx) | Projektets kompakta speldata. Byggverktyget lägger in hela filen i platsen. |
| [Rörelsestudie](previews/Bushfox.mp4) | Tyst Blender-film som visar ett urval av rörelserna. |
| [Fram](previews/front.png) · [Sida](previews/side.png) · [Bak](previews/back.png) · [Ansikte](previews/face.png) | Referensvyer från Blender. |

## Prova i den levererade platsen

1. Öppna StealACreature.rbxl. För publicerade upplevelser kräver Roblox tillåtelse för EditableMesh. Kontrollera **Experience Settings → Security → Allow Mesh / Image APIs** eller **Creator Dashboard → Configure → Settings → Enable Mesh / Image APIs** och läs villkoren innan du aktiverar funktionen. Din behörighet styr vilka alternativ du ser.
2. Starta **Play** med en spelarklient. Modellen skapas lokalt vid körning. Det kan ta en kort stund efter anslutning. När du endast tittar i redigeringsläget syns miljön och podium.
3. Räven står på ett lågt podium vid start. Prova **Journal → Mossy Bushfox → Open 3D study** för att vrida modellen och växla klipp. Stäng av Reduced motion om du vill spela upp klippen.
4. Välj **Track nest** vid start eller spåra arten från journalen. Följ bron till Emerald Forest och ta ägget till vänster. Efter kläckning, välj **Equip** om du redan har en följeslagare. Följ ljusen i ordning. De ligger vid stenporten, bland svamparna och bakom vattenfallet.
5. Vid nekad åtkomst eller för lite klientminne används 2D-porträtten. Kontrollera varningar om Bushfox i **Output**. Spelets regler fungerar även när renderingen inte är tillgänglig.

## Importera FBX separat i Studio

Den medföljande platsen behöver inga publicerade modell-ID:n. För egen granskning i Studio kan du använda följande arbetsgång i en separat testplats.

1. Behåll FBX och båda PNG-filerna i samma mapp. Välj **Import 3D** och öppna MossyBushfox_Roblox.fbx. Behåll skelettet som ett eget icke-humanoidt riggat objekt. Stäng av automatisk avataranpassning om den erbjuds. Granska skala, riktning och benhierarki innan import.
2. Kontrollera materialkopplingen. Om texturkartorna inte följer med, importera dem under spelets ägare och tilldela ColorMap respektive RoughnessMap i SurfaceAppearance. För en följeslagare kan kollisionskontroll stängas av. Kontrollera att vila, tassar och svans följer med när du flyttar riggen.
3. Välj den importerade riggen i **Animation Editor**. Importera ett FBX-klipp från clips. Idle, Walk, Run, Follow och Sleep kan loopas. Excited, Fleet, Capture, Hatch och Evolve är korta reaktioner. Kontrollera markkontakt och rot i förhandsvisningen. Publicering till Roblox kräver rätt ägare och behörigheter.
4. Den manuellt importerade riggen ersätter inte automatiskt den inbyggda. För en publicerad MeshPart-variant behövs en separat koppling mellan dess resurs-ID, benorientering och klientens rörelsehantering. Undvik att lägga en extra aktiv figur ovanpå den inbyggda.

## Teknisk beskrivning

- Kroppsytor, ansiktsplan, överlappande pälstussar, öron, ögonskikt och bladrader har egna kontrollprofiler i art/bushfox/model.py. Ett ytavståndstest placerar mossan på kroppen. Detta är en procedurbyggd figur med redigerbar mesh.
- bake.py lägger ut UV-remsor och bakar gradienter, bladnerver, mossstruktur och glans. rig.py beräknar vikter, andning, ögonlock, öron, svans och tvåledade benrörelser. Blender arbetar vid 30 bilder/s med nycklar varannan bild.
- export.py reducerar geometri med extra vikt på ögon och nos. BFX2 använder kvantiserade positioner, färg per hörn, upp till två ben per hörn och lokala rörelsedata för 25 ben. Spelet använder 4 477 hörn och 7 580 trianglar efter borttagning av bortfallna trianglar. En delad EditableMesh kopplas till lokala MeshParts med egna ben. Kollisionsformen är en låda och figurerna är icke-kolliderande. Avståndsgränser styr när en figur visas.
- Den inbyggda färgversionen har enklare skuggning än Blender-materialet. Utveckling påverkar storlek, rörelse och förmåga. Detta är en modell med flera stadier, inte tre separata anatomiska modeller.
- Aktuella API-villkor finns i [Roblox dokumentation för EditableMesh](https://create.roblox.com/docs/reference/engine/classes/EditableMesh). Verifiera särskilt dynamisk skinning, skalning av Bone och återgivning i ViewportFrame i målversionen av Studio.

## Återskapa materialet

Kör från projektroten med Blender 4.3.2, NumPy och Pillow tillgängliga i Blenders Python. Ändra källkoden eller spara en separat kopia av manuella Blender-ändringar först. Genereringen skriver över filerna med samma namn.

```bash
BAKE=1 RIG=1 EXPORT=1 DELIVER=1 SAMPLES=40 RES=1260 VIEWS="hero front side back face" \
  blender -b -t 4 --python-exit-code 1 -P art/bushfox/model.py
blender -b --python-exit-code 1 -P art/bushfox/check.py
bash art/bushfox/reel.sh
bash tools/check.sh
```

Filmen kräver FFmpeg med libx264. Efter ändring av Blender-scenen för hand behöver även BFX2 uppdateras från de ändrade källprofilerna. BFX2 genereras från modellbyggaren och dess rörelsefunktioner, inte från valfria Blender-filer.
