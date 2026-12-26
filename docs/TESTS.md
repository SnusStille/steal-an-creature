# ARK 07 validation

Run `bash tools/check.sh` in the repo root. This regenerates the root place. Keep Studio edits separate. See [the recorded run](test-output.txt) and [the binary checksum](place.sha256).

The Linux checks use Rojo, Lune and Luau. They compare script sources and embedded mesh bytes, reconstruct portraits, evaluate rule transactions, simulate server and client signals and step the clock. The 314-second run is accelerated. Route tests step positions through bulkhead openings without physics. Blender previews are separate geometry renders. [Blender export checks](blender-tests.txt) cover Bushfox's rigs, clips and textures.

## Still required in Studio

- Open Play and check Output, training, simultaneous strikes, collision, EVAC range, all seven habitats, late entry, Firefly Dash, two clients and the six-plot limit.
- Observe warnings at 270s and 290s. Verify the 300s recall, falling roof, glazing, debris, sirens, rebuilding, restored gates and new encounters. Check streamed sectors with two clients in different labs and enable Reduced motion.
- Verify keyboard, mobile controls, portrait and landscape layouts, controller focus, search, scroll, in-world damage feedback, bag usage and the lap timer.
- Compare skinned meshes and fallback portraits across devices. Inspect frame cost and asset loading in MicroProfiler. Test actual DataStore locks after reconnect on a private server. Studio memory resets between sessions.
- Test uploaded audio under the correct Roblox owner. Confirm the timing and volume on hardware.

These checks have not been performed in Studio or on physical devices in this cloud session.
