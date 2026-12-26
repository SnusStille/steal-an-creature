# Sporeling Frog · Emerald Forest 01

[Motion reel with the original Plaza theme](previews/Sporeling.mp4) · [Front](previews/front.png) · [Profile](previews/side.png) · [Rear](previews/back.png) · [Expression](previews/face.png) · [Game mesh at the pond](../../docs/Pond.png)

![Sporeling Frog in Blender](previews/hero.png)

The fourth supplied concept guided the wide stance, mint toes, ringed eyes and luminous shelf of mushrooms. The shoulders and folded hind legs follow separate profiles. The chin has a continuous mouth seam. The crown and side caps have their own joints. The teal gills emit light in the Blender material.

| File | Contents |
| --- | --- |
| [SporelingFrog.blend](SporelingFrog.blend) | Editable source with the Dew armature, 25 joints, 10 actions, packed maps, lights and review camera |
| [SporelingFrog.glb](SporelingFrog.glb) | 18,836 triangles, UV material, skin and all ten actions |
| [SporelingFrog.fbx](SporelingFrog.fbx) | Full bind mesh and rig |
| [SporelingFrog_Roblox.fbx](SporelingFrog_Roblox.fbx) | Reduced skin, 9,234 triangles on reimport to Blender |
| [BaseColor](SporelingFrog_BaseColor.png) and [Roughness](SporelingFrog_Roughness.png) | Baked 2,048 × 2,048 color and roughness maps |
| [Clips](clips) | Ten separate skeleton-only FBX animations |
| [Sporeling.bfx](Sporeling.bfx) | Compact game asset with 5,276 vertices, 9,240 surviving triangles, vertex colors, up to two bone influences and 15 motion samples per second |

## In the place

Use **Play → Menu → Journal → Sporeling Frog → Open 3D study**. Turn the model and cycle through the clips. Enable **Allow Mesh / Image APIs** if eligible. The illustrated portrait covers unsupported clients or memory limits. The client creates the live skin at runtime. Find the frog next to the first nest and equip it to try Shell against a guardian. It can also sit on a plot.

## Manual import for a separate Studio review

1. Keep the two PNG files next to the Roblox FBX. From **Import 3D**, load the reduced FBX as a rigged, non-avatar model. Inspect orientation, scale and the Dew bone hierarchy. Keep a single non-colliding display mesh. The shipped code handles follower collision with an inexpensive box approximation and disables physical interaction.
2. Check the material. If maps are missing, import them with the experience owner and assign **SurfaceAppearance → ColorMap** and **RoughnessMap**. The gill emission uses a Blender vertex attribute. It needs a separate treatment for native SurfaceAppearance.
3. In Animation Editor, select the imported rig and import the individual files from clips. Idle, Walk, Run, Sleep and Follow are loops. Excited, Shell, Capture, Hatch and Evolve are reactions. Check feet, eye closure and root alignment. No assets or animation IDs have been published.
4. The shipped place builds its own vertex-colored edition from the embedded data. A separately imported Studio rig requires its own mapping to replace that runtime model.

## Rebuild

Save any manual work separately. The following commands overwrite the generated files. Use Blender 4.3.2 with Pillow and NumPy available to its Python runtime. The shared geometry and export scripts live in art/geometry.py and art/bushfox.

```sh
BAKE=1 RIG=1 EXPORT=1 DELIVER=1 SAMPLES=40 RES=1060 VIEWS="hero front side back face" \
  blender -b -t 4 --python-exit-code 1 -P art/sporeling/model.py
blender -b --python-exit-code 1 -P art/sporeling/check.py
bash art/sporeling/reel.sh
bash tools/check.sh
```

[Export checks](../../docs/sporeling-tests.txt) used Blender reimports. Final Roblox rendering, skinning, scale and mobile cost need a Studio session.
