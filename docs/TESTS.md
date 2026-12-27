# ARK 07 validation

Run `bash tools/check.sh` in the repo root. This regenerates the root place. Keep Studio edits separate. See [the recorded run](test-output.txt) and [the binary checksum](place.sha256).

The Linux checks use Rojo, Lune and Luau. They compare script sources and embedded mesh bytes, reconstruct portraits, evaluate rule transactions, simulate server and client signals and step the clock. The 300-second run is accelerated. Route tests step positions through bulkhead openings without physics. Blender previews are separate geometry renders. [Bushfox](blender-tests.txt), [Sporeling](sporeling-tests.txt) and [Golem](golem-tests.txt) have separate Blender reimport records. The [three new forest rigs](wild-tests.txt) were reimported with ten motion clips each. The tests cover the perches, ability selections, increased dash radius, one-time pushback and capped mother protection.

The collapse check uses the transforms, tags, sectors and opacity of 1,200 parts from the binary. It steps shared door damage, streaming in the middle of a wave, the warning and rebuild phases, complete restoration and reduced motion. Nine simulated screen sizes cover 320 × 568 through 1920 × 1080. The layout tests measure bounds and text state. Font rendering, engine physics, network traffic and device performance require Studio or a running experience.

FFmpeg decoded 32 Ogg files and the three MP4 review reels. The mixer test injects local test IDs outside the place and stubs Sound objects. It checks loop alignment, transitions, muting and reuse of the sound pool. It cannot confirm Roblox asset access or audible timing on a device.

## Nests and inventory

A deterministic server simulation chooses the last eligible nest first. It checks size replication, a second shell after cooldown, permanent burnout during the round, the opening token, and fresh nests on reopening. Separate rule tests cover multiple concurrent heat clocks and deadlines, cooling, avoiding claimed nests, size bounds, locked pets, upgrade retention and migration of both fractional balances.

The client simulation opens the top-left backpack, switches to a portrait canvas, uses the upgrade action, closes with B, selects the egg filter and uses a bonus egg. It checks dual and empty sighting alerts, the fire countdown, a lost nest, canopy rest transforms and motor restoration for both private exercises. The collapse test advances across skipped waves to check each of the new impact cues.

## Exercise and garden checks

The server simulation checks that a second player at the owner’s treadmill cannot start it. It covers continuous training, early stop, death, disconnect, partial XP on rejoin and a rescue across the mother’s death. The client fixture cycles through all six slot assignments and checks that only the assigned markers gain kits and prompts. It checks all six atlas rectangles and the fallback when image allocation fails. The client tests cover motor and constraint discovery, arm and leg motion, a missed hold event, a second player and pose restoration. The pasture test samples all 18 paths over 100 seconds at 30 Hz, checking distance to the fence, center spacing, speed, continuity and reduced motion. The place reader checks for invisible resident anchors and verifies the old platforms, flower and travel controls are absent.

## Market and interface

The automated checks exercise all 53 moving components on the conveyor and reactor, the gym equipment, fire effects, the tracking buttons and the sale page. They cover distance checks, wallet capacity, depleted items, invalid item types, permanent gear and one-unit payouts. The Golem controller test exercises its forest perch, following and Bloom. The menu layout reserves a message area above the controls.

To recreate [the HUD](HUD.png) and [the map tab](Menu.png) after a build, run `bash tools/ui-preview.sh` with Lune, ImageMagick and Inkscape on PATH.

These previews draw the GUI properties of a simulated profile over a Blender environment view. They approximate fonts, light and anchor layout. They do not measure device performance.

## Still required in Studio

- In a two-client test, check visibility at both gates, start with one E press, interrupt by touch and inspect foot contact on R6 and R15. Check that the other player sees neither the equipment nor its prompts.
- Open Play and check Output, training, simultaneous strikes, collision, EVAC range, all seven habitats, late entry, Firefly Dash, two clients and the six-plot limit.
- Observe warnings at 256s and 276s. Verify the 286s recall and 300s reopening, falling roof, glazing, debris, sirens, rebuilding, restored gates and new encounters. Check streamed sectors with two clients in different biomes and enable Reduced motion.
- Verify keyboard, mobile controls, portrait and landscape layouts, controller focus, search, scroll, in-world damage feedback, bag usage and the lap timer.
- Compare skinned meshes and fallback portraits across devices. Inspect frame cost and asset loading in MicroProfiler. Test actual DataStore locks after reconnect on a private server. Studio memory resets between sessions.
- Test uploaded audio under the correct Roblox owner. Confirm the timing and volume on hardware.

These checks have not been performed in Studio or on physical devices in this cloud session.
