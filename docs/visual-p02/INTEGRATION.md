# HOTSO — visual commit for the parallel geometry team

Base: verified F2 whole-map lookdev after Prompt 5 or exact P01 material patch, Godot 4.5.1 Forward+. Cumulative P02 package.
The owner has divided responsibilities: geometry and planning belong to the
main agent; this bundle supplies textures/materials/lighting only.

- Do not replace the main project's source folder, scene, models, layout,
  physics, saves, or input handling with our testing copy.
- Check the current version with check_apply.py before touching source.
  Use the guarded installer only if all touched files are byte-identical to the
  one of the listed F2/P01 bases (or already identical to the candidate). No partial conflicting
  installation. Inspect materials.diff / manifest.json for manually merging
  selected visual changes into a newer geometry branch. On a Git checkout run
  git apply --check materials.diff first on F2, or git apply --check p01-to-p02.diff on P01. Do not use a force/overwrite option or
  install while the geometry team is saving files. The guarded installer checks
  the entire manifest before replacing anything.
- Preserve the established material ID and atlas channel contract. Do not use
  old coordinate assumptions blindly on deformed geometry: the previous F2
  road lane/bridge/place-specific decorative cues and shoreline tint referenced
  the original layout. Use the optional controls documented in the final
  validation notes, or update them against the new authoritative map.
- Re-run a clean Godot import, original gameplay and saving tests, and actual
  Forward+ day/night/rain review on the newly assembled map before promotion.
- Do not silently enable optional features that require new map metadata.
  They are integration recipes, not proof of geometry that we have not seen.

Visual assets are original; the published Schedule I screenshots are reference
only: https://store.steampowered.com/app/3164500/Schedule_I/.
No Prompt 6 or geometry overhaul is contained in this bundle.

## Geometry-compatible material controls (no automatic geometry changes)

- In assets/paint.gdshader, legacy_layout_details=true preserves the old
  Sol Bay/Azure layout accents. If the road/shore geometry changes radically,
  disable it on the relevant outer-world material until the geometry owner
  has rebuilt location-specific accent masks. Generic coating/roughness is
  independent of that switch.
- In assets/water.gdshader, shore_sol and shore_azure are Vector4
  (center_x, center_z, half_width, half_depth), defaulting to the original
  island rectangles (0,1,46,45) and (150,1,46,45). Set actual new extents
  after a layout change; for a nonrectangular island, shore_shelf_enabled=false
  removes the shape-dependent shallow tint rather than fabricating coastline.
  This does not change water mesh, motion, wake, depth or vehicle movement.
- Optional sheltered wetness remains a separate proposal from P01; this
  cumulative package does not enable it. It needs authoritative new room
  metadata and a fresh shader-hunk compatibility check against P02.
- Barrier wear samples in beam-local coordinates, so rotating the mesh no
  longer rotates the finish into the wrong plane. If changing the actual local
  mesh height, set beam_half_height (default .18 meters) to its new local
  half-height. Node rotation alone does not need that override.

## P02 glass topology and rain billboards
The P02 static building glass shader culls back faces so that a closed pane
contributes only one layer from each direction. The current map has 94 closed
box panes; this is valid and was tested looking both in and out. For a newly
authored single-sided plane or a non-closed pane, review winding and material
culling before applying: preserve a two-sided shader variant if necessary.
The new shader should not be assumed correct on uninspected new glazing.
P02 rain filtering expands only the *visual shader billboard* at subpixel
distance on an existing 21 mm wide streak; it does not touch the particle
emitter, count, lifetime, rain region, movement or scene geometry. If future
particle mesh width differs, update/verify its footprint calculation.

For a clean P01-to-P02 audit (separate from installing into a newer map):
```
python material_delta_gate.py PATH_TO_P01 PATH_TO_P02 --output delta.json --allow-closed-glass 650074fdd1a18aba8dcca6c590ad37e8f4cacdf1ce38cadd7e71f40755917a64 --allow-rain fab6a06b59e1bbba299296b16360fb53911a47df1d9f0df88da87b08f7ae3ead
```
The two narrow exceptions are fixed to those exact digests, not blanket
permission to change culling or vertex displacement. This forensic stage
gate will reject unrelated geometry differences; use the hash-aware installer
for compatible handoff to new map geometry, with manual review as described.

If the geometry owner requires a single shader for mixed pane topology,
see `optional/portable-pane/`. It is separate and disabled by default.
The optional closed-box mode was pixel-identical in a small real Vulkan
fixture; an explicitly open plane flag showed glass from both sides.
Do not set the open flag on closed boxes (double tint reappears).
Use separate materials for the two authored types and recheck on the
actual rebuilt map. No automatic placement or material binding is included.

Additional optional trials after freeze:
- `optional/wet-shadow/`: exact P02 light.gd-only variant for storm shadow
  penumbra. Use only after reviewing the three matched native controls
  and exact SHA before/after; default stays P02.
- `optional/material-assignments/`: manual source hunks for material IDs
  only; useful to the main geometry owner if their new scene retains
  these actual object roles. No automatic implementation, no layout change.
