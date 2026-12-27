# Save an Egg · ARK 07

[Roblox place](SaveAnEgg.rbxl) · [Studio on macOS](docs/STUDIO.md) · [Backup before the rebuild](backups/Firefly-2.2.rbxl) · [Blender set](assets/ARK07.blend) · [Mossy Bushfox](assets/bushfox/README.md) · [Sporeling Frog](assets/sporeling/README.md) · [Bark Golem](assets/golem/README.md) · [Audio setup](assets/audio/README.md)

![Market Walk with a simulated HUD](docs/HUD.png)

This development build replaces the archipelago with a single research complex. Open **SaveAnEgg.rbxl** in Roblox Studio and choose **Play**. The build was read back in Lune with simulated players. It still needs hands-on playtesting in Studio. The images are offline Blender views. The HUD and menu previews use simulated client state. Text and lighting may differ in Studio.

## Backpack and Index

Press **B** or use the yellow bag in the top left. **All** combines pets, bonus eggs, training bands, permanent upgrades and supplies. **Pals**, **Eggs**, **Gear** and **Loot** filter the grid. Pick a pet to see its size, stage and potential production. **Place** and **Recall** control your garden. **Manage** has sorting, search, locks, favorites and equipment. The bag and Index stack on narrow portrait screens.

![Backpack with a sample collection](docs/Backpack.png)

[Mobile layout](docs/BagMobile.png) · [Index](docs/Index.png) · [Painted plots](docs/Paddocks.png) · [Collapse sound preview](docs/Collapse-preview.mp3)

## Market Walk

Follow **Bag → Map** to your plot. Each player sees one private treadmill and punching bag outside their own gate. The west side of the avenue has a lotus fountain and the market sits on the east. Follow the center line to Gate 01.

- **Shop** opens upgrades. Use **Find Sell** or **Find Fuse** to follow the compass to a station.
- **Sell** buys one supply at a time at the red canopy. Amber earns 3 nectar, power plums 6, moon dust 5 and access chips 12. Pets, equipment and eggs stay in your collection.
- **Fuse** combines the DNA of an adult Mossy Bushfox and an adult Opal Bat for 60 nectar. The Aurora Jackalope unlocks once. Both parents stay. The conveyor carries display samples. The reactor flashes on a successful fusion.
- **Index** shows silhouettes until you rescue the species. Finish a biome and tap the green bar to claim its one-time bonus of 60 nectar per biome number. The **Map** tab tracks gates, your plot and both machines. It also opens Trade and Fuse.

[Map tab](docs/Menu.png) · [Market](docs/Market.png) · [Fuse machine](docs/Fuse.png) · [Private training](docs/Training.png) · [Entrance](docs/Entrance.png)

## First rescue

1. Tap **E** once at your treadmill for speed or at the punching bag for strength and punch cadence. Press a key, click, touch, move the controller stick or tap **Stop** to end the session. Both skills have 50 ranks. The first takes five seconds. Without bands, full training takes about 108 minutes per skill. Hold the door prompt for up to eight seconds to keep striking. Use **E**, controller **X**, or touch. Damage is shared.
2. Hold **E · Save** at an egg in Emerald Forest. Carry it on your back and outrun the fire. Dash with **Shift**, **R2** or the on-screen button. Escape via the cyan EVAC pad or sprint back to the sanctuary. A teammate can slow the fire by dashing alongside. Saved pets stay safe.
3. Your first pet automatically moves into your garden. Only placed residents produce nectar. The wallet receives earnings automatically in two-second installments, carrying fractions forward. Upgrade Habitat for a higher rate and room for up to three residents. Equip a pet for its ability independently of placement.
4. Open **Bag** to use or craft supplies. Each rescue gives amber. Three amber craft one of three training bands. A combo of two rescues gives a bonus egg and every third rescue gives a power plum. Moon dust from biome 2 onward automatically discounts evolution. Access chips from biome 3 onward damage a nearby gate.
5. Use **Bag → Map** to track a gate or biome and follow the compass on foot. Crystal Caverns and Forgotten Jungle require two and five discoveries for egg pickup. For the last nest in each of the first three biomes, attune Moon then Sun during the same round.
6. Find and equip **Mossy Bushfox** in the forest. Follow the three lights to unlock Firefly Dash at the den. Trading swaps temporary DNA samples with both players’ consent. Neither creature leaves its owner.

Complete a habitat’s entire collection to add its colored crest to the front of your plot. Collect all seven for the **ARK Keeper** title. Watch the rescue board for sightings. Special pods move with the rare nests, opening as you approach.

## Every five minutes

One server clock controls seven bulkheads, all encounters and the warning stages. At 4m16s the station issues a warning. At 4m36s it turns critical. At 4m46s the server recalls players inside, cancels incomplete rescues and closes access. The collapse and reconstruction each take seven seconds. At 5m00s the next round restores doors, rolls encounters and clears session seals and rescue streaks. Permanent progress stays.

Ordinary rounds have a 52% chance. Each of six special conditions has an 8% chance. Every regular nest is available, with a 6% chance of mutation in a standard round and 30% in a special round. At opening, a banner lists **Eternal · Eclipse Lynx** in The Void (20% chance) and **Divine · Zenith Seraph** in Sky Islands (8% chance) whenever they appear. Tap a sighting to set the compass. Both can appear together. The draw is free.

A new egg rolls a different size at every opening and after a 12-second nest cooldown. Regular sizes span 75–185% and Giant spans 166–210%. A 147% pet earns 1.47 times the production of an equivalent 100% pet. Old plot banks transfer to the wallet once on load. Each species keeps its largest saved size unless locked. Check **Index** before a first rescue and **Bag** after returning.

Each broken gate starts a separate heat clock. Watch the thermometer and the mother above the nests. Rescue an egg all the way home before she dies at **100 °C** to earn a permanent **25% production bonus** for that unlocked species. Orphans still hatch and keep their regular earnings. Rescuing another egg never removes a blessing.

Embers spread to nearby nests every 28 seconds while the mother lives, then every 13 seconds. Tap an alert to navigate. Dash within 12 studs to cool a burning egg or save it for 10 extra nectar. A burning egg lasts 25 seconds, or 17 seconds if ignited after its mother died. Miss the deadline and the nest is lost until the next round.

![Winged mother in Emerald Forest](docs/Mother.png)

[Emerald Forest](docs/Wildwood.png) · [Crystal Caverns](docs/Crystal.png) · [Forgotten Jungle](docs/Jungle.png) · [Frozen Kingdom](docs/Ice.png) · [Inferno Valley](docs/Lava.png) · [Sky Islands](docs/Sky.png) · [The Void](docs/Void.png)

## Emerald Forest

![Six Emerald Forest card renders](docs/Emerald.jpg)

[Editable Blender portrait studies](assets/portraits/Forest.blend) · [All six transparent renders](assets/portraits)

All six forest creatures now have full meshes, animated rigs and ten clips each. **Index → 3D view** lets you rotate a rescued pet and preview its actions. The card atlas uses the same six game meshes. A pixel portrait is available when EditableImage is unavailable.

| Equipped pet | Rescue effect at stages 1 / 2 / 3 |
| --- | --- |
| [Flora Griffin](assets/griffin) | Gust increases dash extinguishing radius to 14 / 16 / 18 studs. |
| [Ancient Antler](assets/antler) | Extinguishing a nest adds 4 / 6 / 8 seconds to a living mother’s timer. The group can earn up to 16 extra seconds per biome per round. |
| [Emerald Stalker](assets/stalker) | Shell pushes the pursuing fire back 6 / 8 / 10 studs once per rescue. |

![Bark Golem at nest 3, offline Blender reconstruction](docs/Grove.png)

[Bark Golem model and import guide](assets/golem/README.md) · [Motion reel](assets/golem/previews/Golem.mp4)

![Sporeling Frog at the forest pond, offline Blender reconstruction](docs/Pond.png)

[Earlier Sporeling Frog reel](assets/sporeling/previews/Sporeling.mp4) · [Earlier Mossy Bushfox reel](assets/bushfox/previews/Bushfox.mp4) · [Overhead view of Emerald Forest](docs/Forest.png)

![The seven biomes with the roof removed](docs/Facility.png)
![Safe concourse](docs/Deck.png)
![Field guide](docs/FieldGuide.png)

## Testing

Check **Experience Settings → Security → Allow Mesh / Image APIs** for embedded 3D models. Roblox account eligibility and client memory apply. All six Emerald Forest pets load in Play. Field portraits cover the other 23 species and serve as the fallback for all six models. Studio uses session memory. Verify actual persistence with a separate private Roblox test experience. Set server capacity to **six** for the six plots. No Roblox publication has been performed.

The original music and effects are included as [32 Ogg files](assets/audio/README.md). Their owner-authorized IDs still need to be configured in ReplicatedStorage → Bloom → Audio. Unconfigured effects use engine cues and unconfigured music stays silent.

## Build from source

On Linux x86-64, use Python 3 and Bash from the repository root. The bootstrap script checks the downloaded tool hashes and installs into build/bin. On macOS, install Rojo 7.8.1, Lune 0.11.2 and Luau 0.751 on PATH and run the second command. Windows users can use WSL.

```sh
python3 tools/bootstrap.py
bash tools/check.sh
```

Rojo prepares the scripts. Lune adds the environment, interactions, camera and creature payloads. The build replaces the root place. Keep Studio edits in a separate save.

Generate geometry reviews with Blender 4.3.2 and the field guide with Python, Pillow and DejaVu Sans. Make sure Lune is on PATH.

```sh
lune run tools/dump
MAPS='Aerie Crown Shadowfen Mother Entrance Deck Facility Forest Pond Market Fuse Gym Grove Paddocks Wildwood Crystal Jungle Ice Lava Sky Void' MAP_SAMPLES=32 SAVE_WORLD=assets/ARK07.blend \
  blender -b -t 4 --python-exit-code 1 -P tools/overview.py
python3 tools/fieldguide.py
# Optional. Also requires ImageMagick and Inkscape.
bash tools/cards.sh
bash tools/check.sh
bash tools/ui-preview.sh
```

[Design and architecture](docs/DESIGN.md) · [Sources and licenses](docs/SOURCES.md) · [Tests and open checks](docs/TESTS.md) · [Place checksum](docs/place.sha256)
