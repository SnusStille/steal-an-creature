# Bark Golem · Emerald Forest 03

![Bark Golem in the studio](previews/hero.png)

The third forest model uses the project's Bark Golem concept. Its split bark, flower, crown shoots, slate knuckles, leaf layers and inset heart are modeled in three dimensions. The materials use a painted vertex palette and a generated UV atlas. The light green eyes and heart use an emission attribute in Blender. In-game brightness depends on local lighting.

[Front](previews/front.png) · [Side](previews/side.png) · [Back](previews/back.png) · [Face](previews/face.png) · [Motion reel](previews/Golem.mp4) · [Forest perch](../../docs/Grove.png)

## In the place

Open **SaveAnEgg.rbxl** and use **Index → Bark Golem → Open 3D study**. Look for its stump garden beside nest 3 in Emerald Forest. Save its egg, reach safety and equip the golem from the paw button. Its Bloom ability adds nectar every ten seconds. An idle companion raises its arms when the pulse arrives. Reduced motion keeps the follower in its resting pose.

The root place already embeds [Golem.bfx](Golem.bfx). The local controller shares the geometry between actors and creates per-instance poses. The skin has 5,192 vertices, 9,300 nondegenerate triangles, 25 bones and at most two influences per vertex. A portrait takes over if EditableMesh is unavailable. The 3D pipeline requires Roblox eligibility and **Experience Settings → Security → Allow Mesh / Image APIs**. See [the Blender reimport checks](../../docs/golem-tests.txt).

## Editing and manual import

1. Edit [BarkGolem.blend](BarkGolem.blend) in Blender 4.3.2. The Heartwood armature and 13,482-triangle mesh share a scene with studio lighting and a floor. Select an Action in the Dope Sheet. [GLB](BarkGolem.glb) includes the ten actions. [Full geometry FBX](BarkGolem.fbx) contains the bind pose.
2. For a separate Studio import, choose **Import 3D** and select [BarkGolem_Roblox.fbx](BarkGolem_Roblox.fbx). Keep the skeleton. Check forward orientation, boot height and scale before confirming. The follower's bind height is about 4.7 studs at unit scale.
3. Add a SurfaceAppearance to the skinned mesh and assign the uploaded [base color](BarkGolem_BaseColor.png) and [roughness](BarkGolem_Roughness.png) to their corresponding maps. Both are 2,048 × 2,048. Use nonmetallic shading. Disable collisions on the mesh. Use a simple invisible root collider if you make a separate NPC.
4. For manually managed animation assets, use an AnimationController and Animator. Import the [individual FBX clips](clips/) in the Animation Editor against that rig. Idle, Walk, Follow, Run and Sleep loop. Bloom, Excited, Hatch, Evolve and Capture play once. A separately imported Studio rig needs its own animation IDs. The embedded rig plays local pose samples.

No assets have been uploaded to Roblox. Import and device tests in Studio remain open.

## Rebuild

Run from the repository root with Blender, NumPy, Pillow and FFmpeg available.

```sh
BAKE=1 RIG=1 EXPORT=1 DELIVER=1 SAMPLES=18 RES=1000 VIEWS="hero front side back face" \
  blender -b -t 4 --python-exit-code 1 -P art/golem/model.py
blender -b -t 4 --python-exit-code 1 -P art/golem/check.py
bash art/golem/reel.sh
bash tools/check.sh
```

The Python source regenerates the asset directory. Save artistic edits to a separate file before rebuilding.
