# ARK 07 design and implementation

## What the player sees

The sanctuary faces a single illuminated gate. A mint path, amber chevrons and the Save an Egg marquee establish the direction of travel. Players can work together to break the lock, sprint to a nest, slow the flames or return through EVAC. Each successful rescue adds the named species or a bond. Other players keep their collections. [The previous map](../backups/Firefly-2.2.rbxl) is preserved for comparison.

| Biome | Landmark | Gate HP | Collection |
| --- | --- | ---: | --- |
| Emerald Forest | Pond, flowering canopy, waterfall and firefly course | 12 | 6 |
| Crystal Caverns | Violet columns and crystal vault | 45 | 6 |
| Forgotten Jungle | Hanging vines and the sun shrine | 98 | 6 |
| Frozen Kingdom | Ice sails and a frozen pipe organ | 180 | 2 |
| Inferno Valley | Fire, basalt stacks and a hot core | 300 | 2 |
| Sky Islands | Floating gardens and a gold corona | 480 | 3 including Zenith Seraph |
| The Void | Suspended shards and a dark core | 720 | 3 including Eclipse Lynx |

The first three biomes have Moon and Sun seals. The forest keeps its nest positions stable for onboarding and the Bushfox course. The others rotate species among available nests each round. The Fuse hybrid is a separate journal entry. The final four biomes have smaller rosters and share more of the architecture. Emerald Forest has the most bespoke modeling and exploration.

## Time and authority

| Module | Responsibility |
| --- | --- |
| tools/World and tools/Embed | Construct anchored geometry and persistent interaction nodes, then insert compact skin payloads into ReplicatedStorage. Ordinary decorations stream with distance. |
| shared/Catalog | Stable species IDs, department membership, tuning, schedule and derived stats. Append new species without reordering saved IDs. |
| server/Facility | One epoch per server. Health, sequential bulkheads, weighted weather, species placement and mutations come from the server. |
| server/Main | Validates commands, movement and prompt range. Manages plots, cooldowns, chase state, income, autosaves and rescue transfers. |
| server/Rules and Expedition | Non-yielding transactions, item stacks, collection, upgrade costs, pursuit, grace, dash and movement budget. |
| server/Firefly, Titan and Exchange | Course records, cooperative rewards and mutually confirmed temporary DNA samples. |
| server/Session and Profiles | Version checks, owner token, expiry, snapshot and retry logic for DataStore updates. |
| client/Collapse and AudioMix | Local movement of tagged parts, smoke, shutter cracks, hit numbers, warning lights and server-time audio alignment. |
| client/Main, Widgets and Collections | HUD, prompts, local body poses, inventory, study, market, fusion and navigation. |
| client/Scenery, Route, Portrait, Skin and Companions | Sector-aware compass, creature behavior, plot crests, pod effects, illustrations, shared meshes and per-instance bones. |

The default clock runs 286 seconds of access, seven seconds of collapse and seven seconds of reconstruction. Warnings begin with 30 and 10 seconds remaining. The values live in Catalog.round. Server timestamps drive the HUD and structural waves. At zero, players in the biomes are recalled. Incomplete rescues, seals, temporary combos and gate progress expire. The server resets encounters and restores the gates on the next cycle. Each client derives movement from the original part transform, sector and current time. Reduced motion keeps the building still and uses opacity cues. A separate UTC pollen event lasts 90 of every 300 seconds and rewards contributors once per window.

The client sends a command and an optional argument through Action. Only the owner receives full profile snapshots through Update. Requests share a budget of four per second with eight initial tokens. The server checks motion about ten times per second. It limits displacement and checks interaction distance, server depth, time, ownership and cooldowns. Avatar physics still runs on clients. This protects the shared progression rules without validating every point of the physical path.

## Nest state

Each server publishes its opening number and two sighting flags together in the Sightings attribute. Bit 0 represents Divine and bit 1 represents Eternal. The client can recover the opening announcement on a late join. The live board checks the current state of each rare nest.

A pickup captures the shell size, variant and fire bonus on that player's run. A new egg can grow before the runner returns. Unclaimed nests in open biomes become eligible for an ember after 60 seconds. A dash protects the current egg. A lost nest stays inactive until reset. Deadlines are checked on both claim and cooling. The server stops starting fires with 28 seconds or less left.

A pet’s stage and mutation determine the base yield, multiplied by its saved size divided by 100. Habitat scales the collection and Bloom adds its flat bonus. The display bank uses the individual pet yield. Each balance tracks a separate remainder in hundredths and only credits whole nectar. Missing size in an older save defaults to 100%.

## Player movement and gardens

Workout reads Motor6D and AnimationConstraint joints on every new exercise. The local prompt starts anticipation, and accepted actions stamp the player and equipment with server time. Other players animate the named avatar from that timestamp. PreSimulation applies the pose after the animator. PreAnimation restores the previous transform. Reduced motion, a changed character or a completed exercise retires the pose. See [Roblox joint migration](https://create.roblox.com/docs/reference/engine/classes/AnimationConstraint).

Pasture evaluates curved routes from server time, plot number and spot. Three residents share a trail at staggered phases. Each follows the tangent and switches between idle, walking and running. The low-memory portrait and the skinned mesh share a path and ground reference. The server stores resident IDs, with one invisible anchor per spot. The plot chest collects the existing bank.

## Sanctuary services

Each painted plot has an open path entrance, cross fencing and two gate lanterns. The client sways nearby tagged tree crowns and suspends the effect with reduced motion. The market has two striped counters and a fusion reactor. The amber walkway is separate from the training court. Each counter uses a local proximity prompt, and the server checks both the root and its sampled position for each sale. Prices come from Catalog. The permanent band, eggs, pets and saved bonds are excluded. The sell page closes on leaving the stall. The permanent bonus from each speed training station is capped at 20 ranks. Run speed rises by 0.30 studs per second per rank. Punch intervals decrease from 0.40 to 0.20 seconds.

The conveyor and reactor use 53 lightweight local parts. The client animates from stored rest positions near the market, suppresses movement in reduced motion and uses a server time attribute to signal a successful fusion. The display eggs never award a creature. The two recipe parents and hybrid retain their existing save IDs.

## Progression and storage

- A new species gives 15 nectar. A duplicate gives six and a bond. Depth and streak add bonuses. The advancing fire accelerates during a 35-second chase. A teammate can slow it once. Shell adds a grace period. A successful EVAC requires the matching biome.
- Every ten seconds the collection yields income scaled by stage, biome, mutation, size and Habitat. Bloom adds a flat bonus. Displayed creatures also fill a separate bank. The plot previews the equipped pet when the first slot is empty. Use **Place** to earn display income.
- Evolution costs 25 and 80 nectar before discounts. Two moon dust reduce a purchase by ten. Ascension normally requires a second bond. Bond three unlocks a rose aura. A lock blocks evolution and variant replacement. One record per species stores its highest variant index and largest size. Creatures cannot be sold or deleted.
- Filling a department earns a plot crest. Crests derive from the journal, so older saves inherit them. Finding three lights with Bushfox equipped unlocks the Firefly Dash course and a faster dash cooldown. Only the best lap time persists.
- Studio keeps session memory. Published servers use Bloomwake_v1, keyed by u plus UserId, with a 150-second ownership lease. Autosaves run about every 45 seconds. Profile snapshots include separate copies of pets, bag and slots. Unknown schemas and other owners block loading. A failed write retries, then schedules another attempt. Expiry ends the session. A crash can lose progress since the last confirmed write.
- DNA sample searches expire after 120 seconds and offers after 60 seconds. Both players confirm the same token. The two bond updates are applied together in memory and saved independently. A server crash can persist one side first. Original creatures stay with their owners.

## Art pipeline

Use the supplied creature concepts as shape and color guides. The forest combines warm cream, chartreuse and deep green with occasional cyan light. Read the eyes and face at follower size first. Use contrasting contours and large anatomical features to distinguish species. The fox carries a layered leaf tail and the frog has a mushroom crown. Bark Golem combines a split trunk, heavy slate hands and a pair of swaying shoots.

The [Bushfox](../assets/bushfox/README.md), [Sporeling](../assets/sporeling/README.md) and [Golem](../assets/golem/README.md) pages describe their editable sources, interchange exports, maps and clips. Each client can share a single EditableMesh per species across local displays. Each instance has its own joints and pose. Distance culling and portrait fallback bound the work. Runtime colors simplify the baked Blender surfaces. The 26 other species use illustrations. The [audio library](../assets/audio/README.md) needs authorized Roblox IDs for deployment.

Before expanding the roster, use the [Studio test plan](TESTS.md) to check six-player load, replication, navigation, touch targets, mesh support, character animation and persistence. Distribution of rarity and progression cost still needs real playtest data.
