# HOTSO — development status

## 2026-12-21 MSK · Whole-map visual lookdev (separate approved pass)

Completed the requested texture, lighting and atmosphere pass after Prompt 5, on a separate working copy of HOTSO Sol Bay/Azure. This is not Prompt 6. Art direction used TVGS's [published Schedule I screenshots](https://store.steampowered.com/app/3164500/Schedule_I/): separate interior work-light from warm practicals, group local detail, retain readable dark paths, and keep the sky, foreground and horizon distinct. All source assets remain original.

- Refined asphalt, sidewalk and world surface finishes, façade wear, roofs and glazing, garment/skin finishes and vehicle paint/rubber. Existing Azure plaza stone/brass lines remain; removed a second procedural grid on that one slab. No added geometry, rerouted approach or trim/rig edit. Same editable models and source texture atlas.
- Refined the day, sunset, night and rain lighting in both districts. Redirected six existing road lamps into local pools, adjusted the arcade/marina spill from existing sources, and separated interior work lighting from seating/ambient fill. Lime stools retain their original warm color; garage work surface and Loft kitchen read more clearly. Selected interior prints use room-specific pigments with their original layout; the Cove desk lamp was softened without dimming the opposite side of the room.
- Restrained the distant haze and marine horizon without raising the whole map's exposure. Storm water reads cooler, close wave detail and wakes are preserved, and oversized rain ribbons close to the eye were replaced by soft streaks that fade before the camera and disappear indoors.
- Economy, old saves, businesses, wardrobe slots, original movement and vehicle handling stayed intact. No Mixamo, no new mechanics or external art.

### Verification

Official Godot 4.5.1 clean Linux import, original full gameplay route and ledger passed. Independent exact final QA passed 411/411, matched all 26 pins and verified the 142.168 m crossing in 699 physics ticks without collision or stalling. All 739 original colliders, 16 site/door anchors and movement/saving code paths were protected. The visual review captured 42 matched 736×414 before/after views including all 16 premises, plus three matched camera poses during a 4.015 m real walk. The 34 management-entry, 94 portfolio, 118 legacy persistence, 169 wardrobe and 53 entrance practical checks also passed.

Native comparisons are Godot 4.5.1 Forward+ / software Vulkan on Linux. No Windows launch, real-GPU performance or exhaustive temporal shimmer verdict. Some paving still shows fine aliasing in oblique views. A known inherited jacket neckline intersection is a geometry issue and is outside this pass.

Evidence: [verification notes](qa/HOTSO-lookdev-night-validation.txt), [streets and crossing](qa/HOTSO-01-Streets.jpg), [interiors and marina](qa/HOTSO-02-Interiors-and-marina.jpg). Stop here; wait for explicit approval before Prompt 6.



## 2026-12-20 · Prompt 5 · Business simulation upgrade

Completed the approved business stage in a separate working copy of Sol Bay/Azure. The first parcel-to-Mango path, trading intervals, property IDs, crossing, physical doors, existing retail/clothing loops and vehicle handling are preserved. No campaign, new city areas, or Mixamo content added.

- The **B** business desk separates branch finances, item/fabric/serving stock, staff, upgrades, expansion and up to seven game days of recorded activity. Reports work without headquarters; acquiring Azure Hall unlocks remote branch transactions. The portfolio shows homes, the active home, four rides and HQ with destinations and prices. Homes, physical berths and HQ refits retain existing costs and effects.
- Café specials convert up to five standard servings at $2 per serving; prepared stock sells first at a $6 premium. The existing café loop works without change until preparation is used; managers can continue the new prep workflow after the first batch. Ledger reports separate staff, rent, supplies, upgrades and other costs; premises acquisition is recorded separately. Pre-update expense totals remain real but uncategorized. Prior purchase prices and daily history are not invented.
- Branch names remain distinct inside the shared brand and reputation. Players can select one of the original marks or make a custom 1–3-character initials logo and choose a brand color. The six business entrances now show ownership, trading status and tier. Existing worktops show category-specific stock, preparation, staff or upgrade changes without changing collisions.
- Save version 1 remains readable and optional fields are stored in it. No player save, editor cache, engine or export is included in the handoff.

### Verification

Godot 4.5.1 official Linux headless: clean import, original ledger, and original full gameplay route passed. The independent business fixture passed 355 checks across an untouched old-version seed, financial/transaction tests, a second-process reload, and gameplay input. An additional direct entry fixture passed 34 checks, the portfolio passed 94, and the new scene regression passed 253. The existing 118 legacy persistence, 169 wardrobe and 53 entrance-light checks also passed. Six open upgraded shops leave all 739 original collider shapes and 16 entrance transforms unchanged. The prior scene test remains frozen; the new regression inherits its geometry and lighting checks and uses Prompt 5 source pins plus separate exact checks for movement code.

See [Prompt 5 validation](qa/HOTSO-P5-validation.txt). No native gameplay raster, Windows runtime or external F6 branch verified. The shared project has no F6 implementation; existing shared movement code and vehicle scripts are unchanged. Stop here before Prompt 6 and wait for explicit approval.

## 2026-12-20 · Scene detail and lighting pass · Sol Bay and Azure

Completed a separate art-direction pass after the material update, without Mixamo or Prompt 5. Reviewed 22 public, official TVGS [Schedule I screenshots](https://store.steampowered.com/app/3164500/Schedule_I/): especially the isolated warm night pools at the arcade/motel (9 and 16), contrast beneath the crossing at dusk (11 and 14), purposeful street frontage (19), and practical indoor light (21). The reference is for hierarchy, depth and grouping, not copied assets.

- Reef Works, Pier Cargo and Portico received original structural details: deeper reveals and thresholds, mounted conduit, shutter guides and a purposeful service apron. KITE's closed rear wall gets a small original weatherproof box with a backed mounting. The Sol Bay crossing and Azure plaza approaches get flush grates, drainage and utility hatches rather than freestanding obstacles.
- The existing Mango, Pier Cargo and Portico entrance lights are now three shielded, directed warm pools. Each replaces a broad old lamp rather than adding a new light node. Lime Club and Pearl have distinct workbench detail; their current two interior lights are reassigned to work and seating. Dusk sun was lowered; night retains cool ambient separation, rain softens directional light, and blanket contrast/saturation grading was removed.

### Verification and limits

Official Godot 4.5.1 Linux headless passed clean import, full existing gameplay route, ledger and 118 persistence checks. Independent exact final clone passed 128 scene checks; 53 additional practical-light checks passed. All 739 old collision shapes, 16 site/door records, navigation and seats were unchanged. 22 real capsule paths still clear. Painted world components increased by 278 (less than 1%); 897 to 899 MultiMesh batches and 133 local lights unchanged. The sample does not measure native GPU performance. Launch/Windows, moving-camera shadow balance and final in-game pixels were not verified.

See [validation](qa/HOTSO-scene-validation.txt). No Mixamo imports, no new accessible doors or interactions, no changes to flight/main, save schema, economics or vehicles. No Prompt 5 work; wait for explicit approval.


## 2026-12-20 · Original materials pass · Sol Bay and Azure

Completed the requested material pass after Prompt 4. This is not Prompt 5. Used TVGS's published Schedule I screenshots as a visual reference, not an asset source: https://store.steampowered.com/app/3164500/Schedule_I/

- All 17 city material IDs use material-specific scale, finish and wear. Paint and plaster, concrete, asphalt, brick, boards, roofs, lawns, cloth, metal, glazing and readable signs and markings keep distinct profiles. The original packed RGBA mask is regenerated: adjacent-pixel variation in the pore and aggregate channels is approximately 84% and 80% lower. Nine mip levels, tiling and source byte reproducibility were verified. Moving doors use local surface coordinates.
- Character skin, hair, knit, twill, rubber and hardware have separate finishes. The 13 wardrobe slots, meshes and original clips are unchanged. Car, motorcycle, motorboat, yacht and shuttle use distinct enamel, rubber, upholstery, deck and lens materials. Signal controls and colors are unchanged. Exterior glass, water, wake, sky and contact shadows were refined. Bridge gate geometry and all movement and collisions were preserved.
- The two GLBs have no embedded image maps. Procedural vector brand graphics, UI labels, functional rain particles and the application icon were deliberately retained. No external or Mixamo assets were imported.

### Validation

Official Godot 4.5.1 Linux headless clean import, full existing gameplay route, ledger, 118 persistence and 169 wardrobe checks passed. Independent coverage passed 37,662 assertions (mostly individual UV2 samples), including all 17 city IDs and unchanged world/vehicle geometry and anchor/collision fingerprints. Main, project settings and ledger source bytes were not changed. The shared Drive source still has no Windows-local F6 flight implementation.

See [city materials](qa/HOTSO-materials-before-after.png), [characters](qa/HOTSO-materials-characters.png), [vehicles](qa/HOTSO-materials-vehicles.png) and [validation](qa/HOTSO-materials-validation.txt). The matched software probes are not in-game screenshots. Native Godot visual review and Windows performance in daylight, rain and night remain unverified.

Stop here. Do not begin Prompt 5 without explicit approval.


## 2026-12-20 · Prompt 4 · Character and animation overhaul

Completed the approved character pass on the existing Sol Bay/Azure project. No Prompt 5 work started.

- Rebuilt five original head profiles, fitted faces and noses to each profile, modeled the jacket's folded collar and added an original high-top silhouette for existing footwear choices. Preserved the 16 named joints, eight wardrobe indices, legacy fallback and all six existing animation clips.
- Matched gait cadence to speed and reduced switching around the walk/run threshold. Reshaped only the shoe sole's toe and heel. In sampled skinned geometry during Run, maximum ground penetration fell from 25.92 mm to 11.59 mm; no claim of zero clipping.
- Fitted ordinary and dedicated NPC bench slats to the existing Sit pose without moving anchors or changing collisions. Ash starts seated in the correct direction and stays seated when greeted. Standing NPCs still use the original Reach gesture and greeting text still appears.
- Wardrobe rows show names and material-matched color samples. Fine fabric, hair and stitch detail is filtered at distant projected frequencies; palette and game lighting are unchanged.

### Verification and limits

Fresh official Godot 4.5.1 Linux headless import: legacy ledger and the complete gameplay route passed, covering 16 entries and exits, the bridge and all four vehicles. Separate gates passed: 499 character checks (six clips, 48 phases each, 60 wardrobe combinations and sampled contacts), 169 wardrobe/readability checks covering 39 choices, and 118 persistence checks on seven synthetic legacy profiles. The prior strict 15 mm Run threshold now passes. Independent QA repeated the final character and bench tests. Original parcel grip distance stayed about 4.85 mm; a previously measured 29.6–31.4 mm vehicle-seat datum discrepancy remains outside this pass. No real user saves were read or changed.

See [before/after Blender comparison](qa/HOTSO-P4-character-comparison.png) and [validation record](qa/HOTSO-P4-validation.txt). The image is an offline model review, not a Godot or Windows screenshot. Current native GPU frames and Windows launch were not verified. No Mixamo content was imported. The Drive source still does not contain the local Windows F6 flight feature; main.gd and project.godot were left byte-identical. Merge only against the available local flight diff, never replace that Windows source with the Drive baseline.

Stop here and wait for explicit approval before Prompt 5.


## 2026-12-20 · Prompt 3 · Buildings and environment

Completed the architectural pass on the existing vertical slice. [Architecture notes](ARCHITECTURE.md) describe the audit, asset sources and individual lots. All 16 entrances, road and bridge connections, property IDs, progression rules and the existing save format remain in place. Mixamo is deferred. No character or motion assets were changed. Prompt 4 has not started.

- Authored twelve reusable Blender meshes, including the arch, roof profiles, canopy, rounded slabs, ventilation, planter, folded foliage and sculptural sail. Added editable Godot loggia and wall light scenes. The construction kit reads the catalogue once and batches repeated pieces by cell and material data.
- Retained the family cottage, added a second storey and balcony at Bayview, built the [Cove apartment frontage](qa/front6.png) and the [Casa Coral arcade](qa/front8.png), and gave [Marlin Villa](qa/front14.png) and [Sky Loft](qa/front15.png) different upper profiles. Replaced the disconnected base of the loft tower. Added premium floor plans with kitchens, [washrooms](qa/bath.png), slatted bedroom partitions, a [lounge](qa/lounge.png), a dining area or study and different finishes. Corrected bedside and furnishing clearances.
- [Pearl](qa/front11.png), [Portico](qa/front12.png) and [Kite](qa/front13.png) now have their own silhouettes. Added a gift and ceramics display, fitting booth, workshop details, service doors, mechanical equipment, new tower facades, rooftop features and an Azure Hall presentation model. Bound each shop sign to its own frontage so a duplicate interior label cannot receive a storefront rename.
- Added the [split sail at Azure Square](qa/square.png), a pergola, planting beds, cycle racks, [park pavilion](qa/park.png), [marina utilities](qa/pier.png), parking stops and road markings. Removed duplicate bridge header geometry, relocated palms that intersected lots and moved a bench whose exit intersected Cove's rear wall.

### Checks

Godot 4.5.1 clean import in an isolated folder, [ledger and save/load](qa/ledger.txt), and [gameplay route](qa/route.txt) passed. The test checks the actual player capsule on designated paths through the homes, washrooms, bedrooms, pier and plaza and at bench exits. It checks 109 palm bases against 16 accessible lots, plus all shop signs, 16 entry and exit pairs, the delivery, trading, gate, crossings, vehicles and wardrobe. The route uses controlled starts. [37 architectural views](qa/architecture.txt), [33 review views](qa/review.txt) and [13 pose and vehicle views](qa/contacts.txt) were rendered. Selected frames were inspected during construction, including [dusk](qa/evening.png), [rain](qa/rain.png), [Azure Hall](qa/hall.png) and [the rear lane](qa/rear.png).

The [continuous 142 m drive](qa/crossing.txt) completed without repositioning at 1152 × 648 on the GTX 1050. The 699-frame run measured 16.67 ms median, 16.91 ms p95, 17.22 ms peak and 552 maximum draw calls. The fixed street sample measured 16.66 ms median and 16.82 ms p95, with 579 draws, 2,675 nodes, 172.46 MiB static memory and 214.80 MiB video memory. The previous street sample had 533 draws and 2,409 nodes. This build costs more to draw. The short samples do not establish long-session performance.

### Remaining limits

Upper apartments, office floors, rooftop equipment and rear service doors are scenic. Sky Loft is still entered at ground level. Furniture, showers, displays and the plaza sculpture are visual props. The compact districts and simplified traffic remain. The checks cover sampled routes, so minor contacts or camera obstructions may still occur. Future character motion remains on hold. Wait for explicit approval before starting Prompt 4.

## 2026-12-20 · Prompt 2 follow-up · Mixamo deferred by request

Completed the current visual and technical work that can run independently of Mixamo. Prompt 3 has not started. The original character meshes, six clips and progression format are unchanged in this follow-up.

- All four vehicles now show the player using the existing seated pose. Raised the car roof, adjusted its seat backs, reshaped the bike grips and pegs, added twin-grip marine helms and lowered the yacht seats. Added rolling wheels with front steering, brake illumination, headlights, water wakes, an obstruction check on the chase camera and a speed and gear display. [Driving](qa/driving.png) · [Bike](qa/driver1.png) · [Launch](qa/driver2.png) · [Night lamps](qa/headlamps.png) · [Wake](qa/wake.png)
- The street shuttle has a visible driver and physical collision. It slows for nearby walkers and vehicles and restarts when the lane clears. It follows a fixed loop and may wait behind a parked car indefinitely. Pedestrians can still overlap other actors and vehicles.
- Rebuilt the watch and the delivery package using original details. The parcel has a grip, folded tape and shipping label. It is stowed while seated or driving. Added bench foot rails. Reach timing follows actual clip length. [Watch and parcel](qa/fit_Idle.png) · [Running](qa/fit_Run.png) · [Bench](qa/fit_Sit.png)
- The four original vector emblems now follow the brand and color in the [portfolio](qa/portfolio.png), the [shop sign](qa/plaque.png) and the Azure Hall meeting room. Fixed a sign placement issue caught in the first rendered check. Changed moving geometry batching and added persistent Full, Nearby and Off sun shadow settings under Esc. Full remains the default.

### Validation

Clean import in a separate folder and [ledger plus save round trip](qa/ledger.txt) and [gameplay tests](qa/route.txt) passed in Godot 4.5.1. The route now checks all six existing clips at 30 sample points, six wardrobe combinations, badge placement and logo changes, traffic stopping and resuming, seating with a parcel, wheels, occupied vehicles, sea wakes and shadow settings. The character checks measure ankle and hip ranges, not full mesh contact. The main route repositions between cases.

[33 review captures](qa/review.txt) and [13 additional views](qa/contacts.txt) passed. A [separate continuous road test](qa/crossing.txt) drove 142 m from Sol Bay into Azure with no resets between endpoints. On the GTX 1050 at 1152 × 648, the drive measured 16.67 ms median, 17.01 ms p95 and 19.31 ms peak over 698 frames. The street sample measured 16.68 ms median and 16.86 ms p95 with 533 draws. The pan ended at 551, 444 and 311 draws for Full, Nearby and Off. A single 435.78 ms frame occurred on Nearby. Its cause is unresolved. Other runs varied with load. These short samples cannot guarantee sustained performance.

### Deferred work

No Mixamo downloads, new character clips or external models. Blender 5.3 passed the temporary skeleton-only FBX round trip using HOTSO's own Walk. The test samples six bones at four frames. It identified a bind pose issue in unskinned exports. The importer now rejects obviously bent leg references and reports missing joints. Actual Mixamo orientation, scaling, shoulder motion and contact still require a real export. Seat and grip contacts remain approximate. The older scope notes below still apply where not superseded. Resume new character animation work only when the user returns to Mixamo. Wait for explicit approval before Prompt 3.

## 2026-12-20 · Prompt 2 visual pass · Mixamo sign-in pending

Reviewed the running build, recorded the [visual audit and priorities](VISUAL_AUDIT.md) and kept location IDs, saves and business rules intact. Prompt 3 is not started.

- Built the new details in-house. The Blender cast has new eye contours, irises, ear and nose detail, face variants, hair edges, longer fingers, revised elbow and knee weights, clothing seams, trouser pockets, a chest emblem, layered cuffs and sneaker trim. Updated transitions between the existing clips, matching the Walk and Run phase and resetting playback speed for Reach. Verified the fallback Blender export contains 14 meshes, one skin and six original clips.
- Built contoured vehicle shells, car seats and glazing, dashboard, lights, spokes, bike fenders and exhaust, cabin glazing, cockpit equipment, gunwales, yacht canopy and marine safety equipment. Fixed the invisible wall that previously stopped vessels just west of the pier. Both boats now have a test that requires clearing the pier before steering.
- Added Juliet balconies, scalloped canopies, studio signage, house fences and gardens, original folded palm fronds, a lit HQ crown and entrance fins, café terraces, parking meters, banners and crossing markings. Corrected the utility poles previously generated inside Azure buildings. Added a clearance check for the Sky Loft aisle.
- Updated all 16 accessible spaces by use. Pearl has its own menu and round table, both diners have pastry cases, and apparel studios have cutting and sewing stations and dress forms. Added galley and bedroom details, artwork, higher-end finishes, aisle labels, warehouse markings and boardroom lighting and table settings.
- Updated owned shop signs, brand plaques, visible tier upgrades and the trading panel. Sales, costs and net income are separate. Added enamel paint and skin variation, adjusted weather, aligned sunlight and sky, revised water reflection and distance falloff and improved night visibility.

### Checks and performance

[Ledger and save round trip](qa/ledger.txt) and [gameplay route](qa/route.txt) passed. Controlled tests cover 16 pairs of entries and exits, deliveries and shop opening, the bridge, map and wardrobe, plus boarding, steering, land collision, sea boundaries and exits for all four vehicle classes. The route repositions the player between cases. [31 rendered views](qa/review.txt) passed on Godot 4.5.1 Forward+ and a GTX 1050 at 1152 × 648. See [street](qa/street.png), [portrait](qa/portrait.png), [owner](qa/owner.png), [loft](qa/loft.png), [atelier](qa/atelier.png), [marina](qa/marina.png), [night](qa/night.png), [rain](qa/rain.png).

Batched glazing, reduced water tessellation and distant prop cost, culled fine character parts, shortened the shadow distance and suspended hidden customer animation. Final 150-frame sample measured 18.04 ms median, 32.46 ms p95, 523 draw calls and 2,396 nodes. Reported boot was 2.76 s, static memory 166.6 MiB, video memory 212.5 MiB, physics 8.34 ms and navigation 0.016 ms at the sample. The 120-frame pan measured 23.77 ms median and 50.50 ms p95 with shadows, versus 16.70 and 23.76 ms without. The earlier pan measured 21.24 and 31.04 ms with shadows. These short runs vary with machine load. Keep shadows on by default and profile turn spikes on a longer route.

### Remaining work before closing this stage

Mixamo requested Adobe sign-in at Download. No clips were obtained and no external model was imported. The playable build still uses the original motions. The optional Blender importer in art/retarget.py is prepared but unverified against real Mixamo FBX files. After sign-in, download only motion, retarget onto the in-house skeleton, inspect locomotion, footwear, hands, accessories, seating and interactions, rerun tests and refresh this handoff. Do not advance to Prompt 3 without fresh permission. The compact districts, scenic upper floors, non-interactive traffic, simplified passengers and staff, occasional overlaps and the other scope limits recorded below still apply.

## 2026-12-20 · Requested texture adjustment after Prompt 1

Added a repeatable Godot mask generator and mipmapped material data. The street now uses aggregate, tire wear, cracks, worn markings, slab joints and rain-dependent roughness. Brickwork has varied courses, recessed joints and chipped edges. Timber has board-specific fibers, knots and seams. Added separate finishes for painted surfaces, metal, windows, grass, upholstery and clothes, plus hair detail and overlapping water ripples. The future material direction is in AGENTS.md and the generation workflow is in README.md.

Reimported the project and reran the [ledger](qa/ledger.txt), [route](qa/route.txt) and [rendered checks](qa/review.txt). All passed. Compared the same street, café, character and pier viewpoints and inspected rain at night. The updated 1152 × 648 street sample on the GTX 1050 measured 15.52 ms median and 31.02 ms p95 for 150 frames, with 554 draw calls at the last sample. This is a short sample. Fine detail and repeating patterns still need longer motion checks. Geometry and the remaining production scope below are unchanged. Prompt 2 remains on hold.

## 2026-12-20 · Prompt 1 playable vertical slice

This standalone project uses the vertical-slice option in the final section of Prompt 1. The existing Bellwick FM project is preserved separately. Prompt 2 has not started.

### Implemented

- Two compact islands, 16 enterable locations, six business sites, five purchasable residences, a family home, a marina and a gated cable-stayed crossing. Sol Bay has storefronts, homes, a delivery depot and a garage. Azure has a shopping strip, plaza, tower skyline and Azure Hall with reception, management, director and meeting areas.
- First-person and follow cameras, an 18-year-old starting at the family home, wardrobe and name changes, delivery income, storefront leases and ownership, shop opening, purchasing, clothing assembly, sales, operating costs, upgrades, staff, managers, existing business takeovers, company identity, reputation, residential purchases and HQ management. A clickable map tracks destinations. Changes appear on business signs and in owned interiors.
- Driving and water travel, vehicle recall, pedestrian navigation and seating, visiting shoppers, automatic clock, night lamps, moving foliage, clouds, rain, wet surfaces, audio and persistent saves. Runtime models and Blender sources are together in this folder.

### Checks before the follow-up material work

Godot 4.5.1 Standard on Windows x64. Source import, ledger and headless gameplay checks passed. The ledger suite checked insufficient funds, delivery payout, trading costs, wages, remote management, restocking, clothing conversion, bridge unlock, real estate, vehicles, HQ and a repeated save and reload. The movement suite entered and left all 16 locations, completed a delivery, leased and opened a stocked shop, tested the closed and open crossing, boarded, moved and exited four vehicle types, and checked pedestrian motion, wardrobe and map selection. These are controlled tests with repositioning between cases.

Rendered the actual game with Vulkan Forward+ on a GeForce GTX 1050. Inspected street, map, wardrobe, interior, waterfront, bridge, business and weather views. Corrected the garage interaction priority, clipped HUD text, a misplaced palm group and a camera obstructed by porch trim. The warm 1152 × 648 street sample before material changes reported 15.48 ms median and 30.55 ms p95 over 150 frames, with 554 draw calls at the last sample. This short fixed-view sample does not measure a full playthrough.

### Scope still open

The districts are miniature samples of the planned cities. Upper floors remain scenic. Residences reuse furnished plans, including the ground-level representation of the loft. Additional apartment layouts, bathrooms, clothing and lifestyle items, and expanded HQ floors remain. The moving street car is decorative and traffic can pass through actors. Shoppers follow short scripted paths and sales use a clock rather than individual shopper transactions. Pedestrians may overlap. Staff are assigned as headcounts per shop. Brand emblems are typographic. Vehicle interiors, wheel and hand contacts, custom boarding animations, carrying poses and a full AnimationTree need further work. Water travel uses one marina and a return action. No story or campaign is included.

Further checks should include longer player sessions, continuous driving through both districts, full input and save recovery on other machines, audio balance and GPU profiling in motion. Do not advance to Prompt 2 without permission.

## Collaboration handoff · P02

The local collaboration copy was assembled from the mounted Drive project and the cumulative P02 visual patch. All ten target files matched accepted base hashes before application and all patch payload hashes were verified. See docs/visual-p02/INTEGRATION.md for geometry compatibility constraints. The separate F6 experiment is not included in this handoff. Local verification results are recorded in COLLABORATION.md.

Windows collaboration verification completed. See COLLABORATION.md for checks and limitations.
