# Källor, avgränsningar och licensregister

## Förstudie

Nätverket nekade åtkomst till Roblox sök-API, spelsidor, videosökning på YouTube och publika sökmotorer. Jag kunde inte identifiera rätt version av Steal an Egg eller granska dess spelvideo. Sökning via GitHub gav främst inofficiella automatiseringsskript. De användes inte. Spelets faktiska karta, förstasession, djur, väktarbeteende, sannolikheter, uppgraderingar, fusion, multiplayer och evenemang är därför obekräftade. Inga påståenden om det spelets prestation eller spelarbeteende ligger till grund för balansvärdena.

Tillgängliga källor före implementationen var bland annat följande delar av Roblox offentliga dokumentation.

| Källa | Användning i projektet |
| --- | --- |
| [Core loops](https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/game-design/core-loops.md) | Skilj den löpande förflyttningen från den återkommande äggjakten och mer långsiktig artutveckling. |
| [Design for Roblox](https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/game-design/design-for-roblox.md) | Roblox använder Bee Swarm Simulator som genrestudie. Vi valde vägval och spurt som aktiv spelmekanik för att minska mängden upprepad klickning. |
| [Quest design](https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/game-design/introduction-to-quest-design.md) | Dokumentationens beskrivning av uppdragsrutor i Pet Simulator X inspirerade tanken på en synlig nästa uppgift. Vi visar ett aktuellt mål utan krav på daglig inloggning. |
| [Onboarding](https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/game-design/onboarding.md) | Ett lättillgängligt första bo, mål för upplåsning och senare DNA-recept. |
| [Balance virtual economies](https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/game-design/balance-virtual-economies.md) | Ställ inkomst mot kostnader för utveckling, utrustning och tomt. Balansen behöver fortfarande speltestas. |
| [Client/server boundary](https://github.com/Roblox/creator-docs/blob/main/content/en-us/scripting/security/client-server-boundary.md) | Kontrollera också ProximityPrompt på servern och begränsa anropsfrekvensen. |
| [Player data and purchasing](https://github.com/Roblox/creator-docs/blob/main/content/en-us/cloud-services/data-stores/player-data-purchasing.md) | Exklusiv session, återförsök och skydd mot gamla skrivningar. |

Vid senare tillgång till legitimt spelmaterial bör en jämförelse mäta tid till första belöning, vad spelare ser när en jakt börjar, vägar efter en förlust, samarbetsnytta och variation efter tio rundor. Bedöm om spelarna förstår riktningen utan muntliga instruktioner.

## Resurser

| Material | Ursprung och rättigheter | Användning |
| --- | --- | --- |
| Petal_1.gltf, Petal_1.bin och Flowers.png | Quaternius, Stylized Nature Megakit. [Källkatalog vid hämtad revision](https://github.com/tilakpatell/tilakverse-assets/tree/85064399bbdacc0e8cc50807179490314bc4ff1c/quaternius/stylized-nature-megakit/glTF), [medföljande licens](../assets/quaternius/License_Source.txt), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Bearbetning och kommersiell användning tillåts. | tools/Flower.luau läser enbart positioner och index ur den kontrollerade binärfilen. Tretton trianglar per kronblad översätts till färgade kilar. Fem kopior bildade fristadens tidigare blomma. Den är borttagen från den nuvarande kartan. Originalets texturatlas följer med källan och används inte i spelet. |
| Porträtt, övrig kartgeometri, gränssnitt, kod och översikter | Framtaget för detta projekt. Inga externa figurer, kartor eller varumärkeselement användes i spelet. | Luau, Roblox-delar och Blender-visualisering av platsgeometri. |
| Inbyggda Roblox-resurser | Roblox klientresurser inom Roblox plattformsvillkor. Ingen separat distributionslicens för externa projekt antas. | Gotham, rbxasset://textures/particles/sparkles_main.dds och rbxasset://sounds/electronicpingshort.wav. Referensernas funktion på målenheter återstår att bekräfta. |
| DejaVu Sans Bold | [DejaVu Fonts](https://dejavu-fonts.github.io/License.html). Typsnittsfilen distribueras inte här. | Rasteriserad text i FieldGuide.png, HUD.png och Menu.png. |

En undersökt Kenney-spegel hade en licensfil som uttryckligen gällde Castle Kit. Den användes inte som underlag för Nature Kit. Inga externa Roblox-modeller, pluginprogram eller skript importerades. Inga inköp gjordes. De enda inbäddade skripten kontrolleras mot projektets källfiler vid varje testbygge. Kontrollsummor för det nedladdade materialet finns i [assets.sha256](assets.sha256).


## Mossy Bushfox · version 2

De sex bilderna som delades i chatten användes som visuell vägledning. Den sjätte bilden styrde proportioner och färgval. Inga referensbilder distribueras i repot. Geometri, UV, materialkartor, ben, rörelser och renderingar skapades i projektet med Blender 4.3.2 och koden i art/bushfox. Inga externa basmodeller, animationer eller abonnemang användes för figuren. FFmpeg kodar den tysta granskningsfilmen.

Klientintegrationen bygger på [EditableMesh](https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/EditableMesh.yaml) och [AssetService](https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/AssetService.yaml) i Roblox dokumentation. Spelmodellen använder färger per hörn och egna lokala klipp. FBX och GLB levereras separat med UV-material för import och vidare bearbetning.

## ARK 07 and Sporeling Frog

The fourth supplied concept guided the frog. Its geometry, skin, UV maps, rig, motions and review renders were made for this project in Blender 4.3.2. The facility reconstruction uses the parts serialized in the place and the two embedded character meshes. The [audio source](../art/audio/score.py) synthesizes all 21 effects and four original loops. FFmpeg encodes the Ogg files and the Sporeling reel, which uses the Plaza track. No purchased libraries or external recordings were used. Engine sound references, particles and Fredoka One are used through Roblox.

The implementation references the public [EditableMesh](https://create.roblox.com/docs/reference/engine/classes/EditableMesh), [AssetService](https://create.roblox.com/docs/reference/engine/classes/AssetService) and [MeshPart](https://create.roblox.com/docs/reference/engine/classes/MeshPart) APIs. Studio permission requirements and device support remain deployment checks.
