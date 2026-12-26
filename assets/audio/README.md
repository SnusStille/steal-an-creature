# ARK 07 audio

These 32 original Ogg Vorbis files are source assets. Nothing has been uploaded to Roblox. The place defaults to engine effect references and silent music. Music requires an owner-authorized asset ID for each track.

## Connect the sounds in Studio

1. Import the Ogg files through the Creator Dashboard or Studio Asset Manager under the owner of the experience. Check moderation and experience permissions. The easiest first test is a single track, **Plaza**.
2. In Studio open **ReplicatedStorage → Bloom → Audio**. Set a table entry for each uploaded file with its case-sensitive stem as the key and numeric Roblox audio ID as the value. For example, replace the empty table with `return { Plaza = YOUR_PLAZA_ID, Train = YOUR_TRAIN_ID }` and substitute the actual numbers. Leave out unmapped keys. In a source build, edit [Audio.luau](../../src/shared/Audio.luau) and rebuild. Keep any Studio edits in a separate save.
3. In Play, start at spawn, walk into the first biome and wait for the warning and recovery. Test **Options → Music** and **Options → Effects** separately. If Studio reports permission errors, check the audio grants for the experience owner.

| Files | Use |
| --- | --- |
| [Plaza](Plaza.ogg), [Explore](Explore.ogg), [Danger](Danger.ogg), [Restore](Restore.ogg) | Four 16-second stereo loops at 120 BPM. The local mixer aligns playheads to server time. It crossfades through the last 30 seconds, ducks the score at impact and brings in Restore during reconstruction. |
| Train, Punch, Impact, Crack, Break | Punch training, wind-up and gate hit states |
| Plate, Tread | Successful weight and sprint exercises |
| Ignite, Steam | Nest fire and cooling |
| Buckling, GlassFall, GroundHit | Two seconds before collapse, wave 3 and wave 7 |
| Discover, Rescue, Rare, Evolve, Place, Collect, Upgrade | Egg pickup, hatch, evolution, displays and economy |
| Open, Close, Tap | Menu feedback |
| Alarm, Fire, Collapse, Debris, Explosion, Rebuild | Synchronized warning, spatial fire, failure and recovery |

[AudioMix.luau](../../src/client/AudioMix.luau) reuses up to 12 effect handles. Spatial sources use the relevant part as their parent. All sounds were synthesized in [score.py](../../art/audio/score.py) and [foley.py](../../art/audio/foley.py) from oscillators, envelopes and filtered noise. Regenerate with `python3 art/audio/score.py` and `python3 art/audio/foley.py` from the repository root with NumPy, SciPy and FFmpeg with libvorbis installed. This replaces files in this directory.

[Listen to a 12-second offline mix](../../docs/Collapse-preview.mp3) of selected effects from structural strain through reconstruction. In Roblox the spatial mix depends on player distance and the configured IDs.
