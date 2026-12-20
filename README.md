# HOTSO — Sol Bay and Azure

Open this directory's project.godot in Godot 4.5.1 Standard, allow the GLB and sounds to import and press F5. Use a local copy with write access. The entry scene is scenes/hotso.tscn. Buildings and streets are generated at runtime. If you downloaded the entire shared handoff, select the project inside HOTSO. The parent project is Bellwick FM.

## Your first $200

You are 18, unemployed, starting at your parents’ house with $35. Follow the yellow compass to Pier Cargo, press E at the door, and take the parcel to Mango. Press E to deliver and earn $165. Press E again, lease for $110, order ten items for $30 and open. Step indoors, close the menu and watch the cash balance change. Press E to check the ledger. You can always collect another parcel at Pier Cargo.

Trading advances every six seconds of play. Menus pause the clock. Each trading interval represents half an hour. Stock is sold while you are inside or a manager is assigned. Open leased shops pay $2 per interval and each employee costs $2. Active sales incur $1 overhead and managers cost an extra $3. Managers reorder in lots of ten and process fabric. They need enough cash for fees and supplies. Net results count cash expenses including stock bought, hiring and upgrades. Lease deposits and real estate purchases come directly out of your wallet. Closing a location suspends trading and fees.

Start another business and reach 20 reputation to open the bridge. Apparel stores require buying fabric and sewing it before manual sales. In Azure you can acquire a trading branch. Buy Azure Hall to manage your locations directly from B. Resting at home advances the business clock to 08:00. A manager can continue trading during that time.

## Business desk (Prompt 5)

Press **B** for the company network. Use **W/S** or the arrow keys and **Enter** for actions, **Tab/Shift+Tab** for the report tabs, and **Page Up/Page Down** for long action lists. Clickable action rows, tabs and page buttons are also available. Each branch has a read-only report and a map marker before you own Azure Hall. After buying headquarters, the same branch row opens remote management. New branches must still be acquired at their physical sites. Use the Property and Vehicles directory to locate houses, Motor Pool, West Marina and headquarters.

- **Retail:** buy stock and sell it as-is. **Clothing:** buy fabric and sew it into finished inventory before it can be sold. **Café:** serve standard stock or choose **Prep up to 5 servings** for $2 each. Prepared servings sell first for $6 extra each. A café manager starts preparing specials automatically after your first successful prep. Closing a business pauses trading and fees.
- **Brand:** give each branch its own name; all branches share the company name, emblem, color and reputation. Choose a preset logo or enter 1–3 Latin letters/digits to make an original initials badge. Clear the field to return to the preset. The same mark appears in the business desk, at owned storefronts and at Azure Hall. The entrance plaque shows status and tier, and goods and tools inside react to stock and upgrades.
- **Finance:** operating profit is sales minus operating costs (including inventory and upgrades). A separate line subtracts recorded premises purchases, leases and takeovers. Transactions performed before this update are not assigned an invented expense category or acquisition price. History shows recorded activity within the last seven game days. It doesn't simulate offline time while the game is closed.
- **Ownership:** homes, vehicles and HQ progression retain their original locations and rules. HQ level 1 unlocks remote branch actions. Levels 2 and 3 add décor, not extra business powers.

The save remains `user://hotso-1.json`, version 1. Prompt 5 fields are optional and existing stores retain their original balances, stock and ownership. A newer save may include information older builds do not understand; keep a backup before returning to an earlier build.

## Controls

| Input | Action |
| --- | --- |
| WASD, mouse, Shift, Space | Move, look, run, jump |
| E | Interact, deliver, open premises, sit, stand, enter or leave a vehicle |
| M | Select a map pin or directory row to track it |
| B | Company name, emblem, color, branch results and tracking |
| C | Wardrobe, face, shoes and player name |
| A / D | Cycle the selected wardrobe item |
| W / S, Enter, mouse | Select and confirm in menus. Type after choosing a name, Enter to save |
| V, wheel, F11, H | Camera, zoom, fullscreen, help |
| Esc | Close a menu or pause. Save and return home or quit from pause |

Buy or recall vehicles at Motor Pool. The car and bike are outside the garage. Watercraft are on opposite sides of the West Marina pier. WASD drives. Leaving a watercraft returns it and the player to the marina. Vehicles return to their assigned bays when loading. Progress saves to user://hotso-1.json after transactions, at trading intervals, when leaving a menu and on normal quit. A saved game starts at your selected home. Tests bypass your game save.

## Source and reproduction

**Prompt 4 character source:** The in-house generator, editable blend and runtime GLB are updated together. The current files were regenerated and verified with Blender 4.3.2. Eight legacy wardrobe indices and the six existing clips are unchanged. The wardrobe labels and swatches do not change their saved values. No Mixamo source or downloaded FBX is part of this project revision.

For follow-up checks, run the persistence and wardrobe fixtures with a fresh isolated HOME/XDG profile. The character fixture also requires `P4_QA_DATA` to equal an absolute private `XDG_DATA_HOME`; pass `-- --p4-candidate` to enforce the final-stage thresholds. See [Prompt 4 test details](qa/HOTSO-P4-validation.txt).


- src/ledger.gd and resources/locations.json define transactions, pricing, stock, time, ownership, reputation and persistence. Location IDs equal the row index in the catalog and the building index in src/town.gd. Keep IDs stable for saved games.
- src/main.gd handles movement, menus, weather, the camera, customers and world state. src/hud.gd draws the HUD and map. src/ride.gd contains the vehicle models and driving rules.
- src/kit.gd batches repeated geometry in spatial cells. rooms, facade, blocks, streets and town build the districts in metres. Local +Z points out of an entrance. src/light.gd and assets/*.gdshader supply the sky, water, illumination, contact shadows and surfaces.
- The original character source is art/locals.blend. Use Blender 5.3 in this directory with `blender -b --factory-startup --python-exit-code 1 -P art/cast.py` to regenerate that file and assets/locals.glb. Back up hand edits first. The wardrobe uses the shared skeleton in scenes/local.tscn and src/local.gd. Rebuild ambience with `python art/ambience.py`.
- Art and QA have .gdignore markers. Keep these markers when copying. The Godot binary, .godot cache, .git directory and exports are local only.

## Test commands

Run in this directory with the Godot console executable on PATH.

```powershell
godot --headless --import
godot --headless -s res://tests/ledger_test.gd
godot --headless --fixed-fps 60 -- --test
godot --resolution 1152x648 --audio-driver Dummy -- --review
```

Review mode writes PNG captures to qa and samples a street view for 150 rendered frames. Use real-time results for performance. The route test uses controlled starts for each entrance, followed by the live movement and interaction code. See STATUS.md for scope.

## Reference study

The [public street view](https://files.bo3.gg/uploads/image/75886/image/webp-0fb0623e0961e7e836d6c3160d0278cf.webp) shows strong rooflines against sky, narrow storefronts, layered thresholds, a dominant elevated crossing, cool shadows, brickwork and grouped pavement details. The signs and road markings still read across the street. The [character close-up](https://img.game8.co/4138764/aafa4954ced12a6bff5bdf33b697d5a6.png/show) shows a broad brow, compact hair shape, clearly separated eyes and a simple garment silhouette. These informed scale, contrast and readability. Still images do not establish animation timing. HOTSO uses the team's Bellwick character rig, furnishings and street kit with original additions. No reference game assets are distributed.

## Whole-map lighting and materials review

Use the original Forward+ renderer in Godot 4.5.1. The night lookdev uses a different air profile for clear, cloudy and wet weather, with the nearest route kept clear. The farther water finish is Forward+ only. Six road lamps and existing waterfront and arcade fixtures were retuned without moving entrances or adding lights. The QA comparisons are real in-engine night/day/rain views on Linux software Vulkan, not Windows or GPU performance tests.

For visual QA, use a fresh disposable project copy, HOME and XDG_DATA_HOME. Set HOTSO_CAPTURE_DIR to an absolute empty output directory and run Godot in a real window with -s res://tests/lookdev_native_capture.gd for fixed review views. HOTSO_CAPTURES optionally selects comma-separated capture IDs. This fixture stages six trading branches and existing vehicles in memory and does not alter player progress. tests/lookdev_native_walk.gd takes three snapshots along a short in-engine walk. Compare coordinates and images against the prior project with the same viewport, renderer and time setting. Do not use dummy headless output as rendered evidence.

## Generating detailed materials

The original Sol Bay/Azure material pass retains the packed linear RGBA contract: R broad value, G pore variation, B aggregate, A inverse cracks. Matched software material samples are linked in STATUS.md. The fixture tests/texture_coverage.gd verifies shared bindings, mipmaps, palette routing, gate and vehicle materials, and unchanged geometry and controls. Use a fresh absolute XDG_DATA_HOME and set P4_QA_DATA to the same path; then run godot --headless -s res://tests/texture_coverage.gd -- --texture-candidate.


Use the same surface library for subsequent assets. Give materials their own scale, relief and wear pattern. Compare the [street](qa/street.png), [apparel shop](qa/cloth.png), [wardrobe](qa/look.png), [marina](qa/marina.png) and [rain](qa/rain.png) at gameplay distance.

Run `godot --headless -s res://tools/bake_surfaces.gd` and then `godot --headless --import` to rebuild the original seamless 512 × 512 surface_masks.png. Red carries low-frequency variation, green carries pitting, blue carries aggregate, and alpha stores an inverse crack mask. Keep mipmaps enabled and disable transparent-edge dilation for the packed data. Use linear sampling without sRGB conversion. The kit binds the map to the main, glass and door shaders.

The final numeric material parameter k of kit.put is packed into INSTANCE_CUSTOM.a. In kit.box the parameter comes after the collision flag. IDs 0–9 cover painted surfaces, concrete, foliage, brick, lamps, timber, roof courses, signs, illuminated glazing and plaster. Use 10 for fabric, 11 for metal, 12 for asphalt, 13 for tinted glazing, 14 for grass and 15 for worn paint markings. The kit also assigns common materials from its palette. Character UVs carry weave, stitching, folds and hair direction. Inspect surfaces in motion for aliasing before increasing small-scale contrast.

## Prompt 2 • Original models and Mixamo

The vehicle shells and palm fronds are original procedural meshes. The other new architecture and furniture use the same batched construction kit. Surface ID 16 handles enamel paint. The current Blender source keeps the same wardrobe indices, palette UV channel and bone names. Inspect [the visual audit](VISUAL_AUDIT.md) for baseline issues.

New character motion must come from [Mixamo](https://www.mixamo.com/). Use the default reference rig with FBX Binary, Without Skin, 30 fps, no key reduction and In Place for travel. Keep the FBX files in the local art/mixamo directory under the target names Idle.fbx, Walk.fbx, Run.fbx, Turn.fbx, Sit.fbx and Reach.fbx. Use a seated loop for Sit. The generator imports each present file through art/retarget.py and retains the existing motion for omitted clips. This path needs verification with real exports before release. Check ground contact, shoulders, sitting height, the carried package and every outfit after baking. Do not upload the raw downloads. Preserve the baked GLB and blend source when working without local motion files.

Esc opens the sun shadow setting. Click to cycle Full, Nearby and Off. This setting uses user://hotso-display.cfg independently of the progression file. In a vehicle the lower-left display shows speed in km/h and direction. Move with W or S, steer with A or D and use E to exit. The parcel is stowed while seated. B lets you cycle the four emblems and five brand colors. The same artwork appears on open branches and in Azure Hall.

Review mode also captures both diners, the HQ approach, home, motor pool, portrait and boat angles. It samples three 120-frame camera pans, one for each sun shadow preset. Inspect qa/review.txt for results. The standard route includes steering, collision against a wall and sea limits, and leaving the pier in each vessel.

Run the following extra checks from the project root.

```powershell
godot --resolution 1152x648 --audio-driver Dummy -- --review --contacts
godot --resolution 1152x648 --audio-driver Dummy -- --review --crossing
blender -b --factory-startup --python-exit-code 1 -P art/check_transfer.py
```

The first command records the six original poses, occupied vehicles and equipment. The second drives continuously across the open bridge. The Blender command copies the existing Walk action onto a temporary skeleton using matching joint names and exports that skeleton inside a temporary directory. It checks the FBX transfer on a known rig, writes no new game assets and requires no external downloads. A real Blender import of a Mixamo file still needs validation. Exporting unskinned animation with a posed reference can distort every frame. Use a straight-legged reference bind pose.

## Prompt 3 · Buildings and public spaces

Open [ARCHITECTURE.md](ARCHITECTURE.md) for module dimensions, art direction and placement rules. See [Casa Coral](qa/front8.png), [Cove](qa/front6.png), [Marlin](qa/front14.png), [Portico](qa/front12.png), [the plaza](qa/square.png), [the boardwalk](qa/pier.png) and [Azure at dusk](qa/evening.png). The same 16 entries and the same save IDs remain in use. Upper floors and service doors are scenery.

To edit the original Blender parts, change art/architecture.py and run the following from the project root. Back up manual edits before regenerating the blend file. No character rebuild or motion downloads are involved.

```powershell
blender -b --factory-startup --python-exit-code 1 -P art/architecture.py
godot --headless --import
godot --headless --fixed-fps 60 -- --test
godot --resolution 1152x648 --audio-driver Dummy -- --review --architecture
```

The last command captures 37 selected views in a paused world. Add --exterior or --interior to check one group. Use the ordinary --review mode for moving NPCs, rain and performance, then --review --crossing for the continuous driving sample. The automated tests skip your progress file.
