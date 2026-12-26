# Steal a Creature! · ARK 07

[Roblox place](StealACreature.rbxl) · [Studio on macOS](docs/STUDIO.md) · [Backup before the rebuild](backups/Firefly-2.2.rbxl) · [Blender set](assets/ARK07.blend) · [Creature exports](assets/bushfox/README.md)

![ARK 07, Blender reconstruction](docs/Entrance.png)

This development build replaces the archipelago with a single research complex. Open **StealACreature.rbxl** in Roblox Studio and choose **Play**. The build was read back in Lune with simulated players. It still needs hands-on playtesting in Studio. The images here are offline Blender views without Studio effects or UI.

## First rescue

1. Train at the weights on the left. Each session adds permanent strength. Smash the first door with repeated interactions. Use **E**, controller **X**, or the touch prompt. Every player contributes to shared damage.
2. Take an egg in Emerald Forest. Dash with **Shift**, **R2** or the on-screen button. Escape via the cyan EVAC pad or sprint back to the sanctuary. A teammate can distract the pursuer by dashing alongside. A capture only costs the carried egg.
3. **Journal** indexes all species. **Pets** holds rescued companions. Equip a pet for its ability, lock it to prevent evolution and variant changes, or place it on your plot. Income ticks every ten seconds. Displayed creatures earn an extra bonus on the collection pad. Habitat opens additional slots.
4. **Bag** keeps non-creature items. Each rescue gives amber. Three amber craft one of three training bands. A combo of two rescues gives a bonus egg and every third rescue gives a power plum. Moon dust from lab 2 onward automatically discounts evolution. Access chips from lab 3 onward damage a nearby gate.
5. The transit pad on the left takes you to the deepest open lab. Crystal Caverns and Forgotten Jungle require two and five discoveries for egg pickup. For the last nest in each of the first three labs, attune Moon then Sun during the same round.
6. Find and equip **Mossy Bushfox** in the forest. Follow the three lights to unlock Firefly Dash at the den. Breed adult Bushfox and Opal Bat for 60 nectar in the DNA Lab. Trading swaps temporary DNA samples with both players’ consent. Neither creature leaves its owner.

## Every five minutes

One server clock controls seven bulkheads, all encounters and the warning stages. At 4m30s the station issues a warning. At 4m50s it turns critical. At 5m00s the server recalls players inside, cancels incomplete rescues and closes access. The collapse and reconstruction each take seven seconds. The next round restores doors, rolls encounters and clears session seals and rescue streaks. Permanent progress stays.

Ordinary rounds have a 52% chance. Each of six special conditions has an 8% chance. Every regular nest is available, with a 6% chance of mutation in a standard round and 30% in a special round. Eclipse Lynx appears in 20% of rounds and Zenith Seraph in 8%. Size ranges from 90 to 110 percent, or 145 percent for giants. The journal guarantees the shown species upon successful return. There is no paid roll.

![The seven labs with the roof removed](docs/Facility.png)
![Safe concourse](docs/Deck.png)
![Field guide](docs/FieldGuide.png)

## Testing

Check **Experience Settings → Security → Allow Mesh / Image APIs** for embedded 3D models. Roblox account eligibility and client memory apply. The model loads in Play and field portraits are the fallback. Other species use the illustrated field guide. Studio uses session memory. Verify actual persistence with a separate private Roblox test experience. Set server capacity to **six** for the six plots. No Roblox publication has been performed.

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

- [Fältguide med 29 porträtt och tre väktare](docs/FieldGuide.png)
- [Emerald Forest i Blender](docs/Forest.png)
- [Arkitektur, designbeslut och nästa etapp](docs/DESIGN.md)
- [Källor och licenser](docs/SOURCES.md)
- [Testresultat och kvarstående kontroller](docs/TESTS.md)
