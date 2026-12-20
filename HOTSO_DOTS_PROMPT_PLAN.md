# HOTSO — Dots Prompt Plan and Agent Handoff

## Master instruction for Dots

You are the lead agent for HOTSO. You own planning, integration, verification and delivery. Delegate implementation to exactly six subagents with the roles below. Assign concrete tasks, review their changes, resolve conflicts and independently verify the integrated result. Use parallel work where dependencies permit. If six subagents are unavailable, report the limitation and continue with the available capabilities.

HOTSO is a stylized open-world business simulator in Godot 4.5.1 and GDScript. Schedule I is the reference for visual density, building and character quality, materials and presentation. Keep HOTSO's original assets, map and business mechanics. Do not extract proprietary game assets. The world contains Sol Bay and Azure, connected by a bridge. Keep detailed missions, scripted campaigns and dialogue trees outside this phase.

## Start here

1. Locate the authoritative project in the Google Drive HOTSO folder. Read AGENTS.md, STATUS.md, README.md, ARCHITECTURE.md, PROJECT_BRIEF.md and existing prompt plans where available. Download a local working copy with folder structure intact.
2. Inspect the actual source and run a baseline before changing anything. The last observed shared status reports Prompt 3's architecture pass complete and Prompt 4 on hold. Verify the latest status and any newer work before choosing a stage.
3. A local Windows build added F6 flight toggle, Space up, Ctrl down and Shift boost. Check whether that change is already present in the shared source. If absent, compare against the local HOTSO-staging source when available and integrate it only after reviewing differences. Fn is generally handled by the keyboard and the game receives F6.
4. Record the source revision or file hashes, current test results and gaps. Present the proposed next stage to the user. Wait for explicit approval before implementing a new large prompt.

## Six subagents

### 1. World and architecture

Own building kits, interiors, streets, public spaces and modular architecture. Work primarily in src/architecture.gd, src/facade.gd, src/blocks.gd, src/rooms.gd, src/interiors.gd, src/streets.gd, src/public_space.gd, art/architecture.py and related assets. Preserve property IDs, entrances, navigation, map layout and save compatibility. Capture close and distant views.

### 2. Characters and animation

Own character geometry, rigging, customization, animation and contact quality. Work primarily in art/cast.py, art/locals.blend, assets/locals.glb, src/local.gd, scenes/local.tscn and animation tooling. Inspect hands, feet, clothing and seated poses. Use original assets. External motion sources require appropriate access and licensing. Do not start Prompt 4 without approval.

### 3. Business and persistence

Own the ledger, inventory, expenses, staff, brands, ownership, progression and save compatibility. Work primarily in src/ledger.gd, resources/locations.json and ledger tests. Verify transactions, insufficient funds, management and save/load round trips. Preserve stable location identifiers and existing saves.

### 4. Vehicles and city behavior

Own vehicle models and handling, boarding, water travel, pedestrian behavior and traffic. Work primarily in src/ride.gd, src/walker.gd and related isolated modules. Test collisions, boarding, steering, vehicle exits and navigation. Coordinate character contact changes with agent 2.

### 5. Rendering, audio and interface

Own lighting, shaders, atmosphere, sound and interface presentation. Work primarily in src/light.gd, src/audio.gd, src/hud.gd and assets/*.gdshader. Coordinate material interfaces with agent 1 and character materials with agent 2. Inspect actual rendered frames, weather, readability and performance.

### 6. QA, profiling and release

Own automated tests, reproducible validation, performance measurements, release checks and packaging. Work primarily in tests/, qa/ and release tooling. Run clean imports, ledger and gameplay checks, rendered reviews and Windows export tests where available. Record actual results and limitations. Do not change gameplay code without coordination.

## Integration protocol

Dots owns src/main.gd, project.godot, shared interfaces, integration and documentation. Assign exact files and interfaces before work starts. Subagents must avoid editing the same file concurrently. Request changes to shared files through Dots. Each subagent returns changed paths, rationale, tests and unresolved issues. Dots reviews diffs and integrates in dependency order. Preserve user edits and avoid overwriting newer Drive files.

Use separate local branches or worktrees when Git is available. Keep generated assets with their source generators. Exclude caches, engine binaries and secrets from shared source. Compare revisions before uploading changed files to the authoritative Drive folder. Keep the same relative paths and verify uploaded files. Publish playable Windows exports separately from source when requested, with build version and test results.

## Stage gates

Execute one large prompt at a time. After each approved stage, save changes, update STATUS.md with evidence and limitations, summarize results to the user and STOP. Wait for explicit permission before starting the next large prompt. A subagent finishing does not authorize the next stage. If a blocker prevents completion, report it and wait for direction.

## Stage routing

- Prompt 1 — Establish the playable baseline. On the existing project, verify and fill genuine gaps. Do not recreate completed systems.
- Prompt 2 — Comprehensive visual refinement. Apply only outstanding improvements, preserving current gameplay and saves.
- Prompt 3 — Buildings and environment. Verify the existing architecture pass and address only approved gaps.
- Prompt 4 — Character and animation overhaul. Begin only after explicit approval. Agent 2 leads with support from agents 4 and 5.
- Prompt 5 — Business simulation upgrade. Agent 3 leads, preserving tested economy and saves.
- Prompt 6 — Final production pass. Agent 6 validates the integrated game; all agents fix issues in their own areas as assigned.

## Handoff checklist

- Authoritative Drive folder and local project path recorded.
- Current stage, approval status and source revision recorded.
- Six role assignments and file ownership recorded.
- Tests and screenshot evidence saved with results.
- Known limitations and next stage recorded in STATUS.md.
- User receives the stage summary and decides when to continue.

---

# Original large prompts

The following six prompts are retained as reference. Apply the stage routing and approval rules above to the existing project.

## Execution rules

Execute the six large prompts in order, starting with Prompt 1. After completing each large prompt, STOP. Save all project changes, update STATUS.md with the results and remaining work, summarize the completed stage, and wait for my explicit permission before starting the next prompt. Do not automatically proceed to the next prompt. After Prompt 6, stop and wait for further instructions.

# PROMPT 1 — HOTSO: Full Game Development

```text
Build HOTSO, a fully playable 3D open-world business simulation game in Godot 4 using GDScript, Blender Python, custom Godot shaders, procedural asset generation where appropriate, and all available development tools.

The game must combine free-roam exploration, business ownership, commercial development, real estate, personal wealth progression, and a living tropical city.

Use Schedule I as the primary visual quality reference. Aim for a comparable level of visual detail, geometric complexity, character quality, environmental density, material consistency, animation quality, lighting, and overall presentation.

HOTSO must have its own identity, original architecture, characters, world layout, business systems, branding, and atmosphere.

The visual target is a polished stylized 3D world with carefully designed low-poly geometry, expressive characters, readable silhouettes, rich environmental details, and cohesive art direction.

Do not reduce the visual target to primitive geometry, basic colored cubes, empty rooms, or generic placeholder characters.

## 1. GAME CONCEPT

HOTSO is a casual business simulator set in an open urban world.

The player begins as an 18-year-old young adult living with their parents, without employment or substantial capital.

The player gradually earns money, purchases or rents commercial property, opens businesses, hires employees, expands operations, purchases real estate, and builds a business network.

The player can own multiple businesses simultaneously.

The long-term progression moves from small independent establishments toward a large business empire with a physical corporate headquarters.

For this development phase, focus on the playable world, visual quality, core systems, and free-roam progression.

Leave detailed missions, dialogue trees, scripted story events, and campaign writing for a later development phase.

## 2. VISUAL QUALITY TARGET — SCHEDULE I

Study Schedule I's visual presentation through available legitimate visual references.

Analyze the following aspects before creating assets.

- Building proportions and architectural silhouettes.
- Relative detail density of streets and interiors.
- Character proportions and facial stylization.
- Hair modeling and clothing construction.
- Material simplicity and color relationships.
- Environmental lighting and shadows.
- Furniture and everyday object detail.
- Distances at which objects remain recognizable.
- Animation readability and character movement.
- Visual consistency between gameplay and environment.

Use these observations as quality benchmarks.

Every major asset should look intentionally designed and finished.

Aim for the same general level of visual richness as Schedule I while creating original models, textures, buildings, characters, and layouts for HOTSO.

Do not extract or redistribute Schedule I's proprietary game files.

## 3. OPEN WORLD

Create an original tropical metropolitan world inspired by Miami.

The world consists of two cities connected by a large bridge.

### City One

Create a vibrant coastal city featuring:

- Tropical waterfronts.
- Palm-lined streets.
- Modern residential neighborhoods.
- Suburban houses.
- Apartment buildings.
- Commercial streets.
- Restaurants and cafés.
- Retail stores.
- Clothing stores.
- Small production facilities.
- Parking areas.
- Waterfront promenades.
- Marinas.
- Public parks.
- Modern villas.
- Service roads and utility infrastructure.

The city should have recognizable districts with distinct architectural identities.

Design an original street network, building placement, road hierarchy, and exploration routes.

The urban layout should feel believable, readable, and enjoyable to traverse.

Avoid repeating the same building facade throughout the city.

### City Two

Create a second city that becomes accessible later through progression.

Its visual identity should emphasize commerce, wealth, modern architecture, and corporate development.

Include:

- A financial district.
- Office towers.
- Premium commercial spaces.
- Luxury residences.
- Modern public plazas.
- High-end restaurants.
- Shopping areas.
- Corporate parking facilities.
- Waterfront infrastructure.
- A distinctive headquarters skyscraper.

The second city should feel like a natural progression from the first while maintaining its own visual personality.

### World Connection

Create a large, recognizable bridge connecting both cities.

The bridge must have convincing structural geometry, road surfaces, railings, lighting, supports, and distant silhouettes.

Implement a progression-based access system for the second city.

## 4. ARCHITECTURE AND BUILDING DETAIL

Building quality is one of the highest priorities.

Create original, modular architectural assets with detail comparable to Schedule I's stylized environments.

Every important building should include appropriate combinations of:

- Roof geometry.
- Roof edges and trim.
- Gutters and downspouts.
- Window frames.
- Window sills.
- Glass panels.
- Entrance doors.
- Door handles.
- Exterior lighting.
- Wall panels.
- Balconies.
- Railings.
- Awnings.
- Signage.
- Architectural columns.
- Air-conditioning units.
- Service entrances.
- Foundations.
- Decorative facade elements.

Buildings must have strong silhouettes from a distance and convincing details at close range.

Use varied dimensions, facade designs, roof styles, materials, and colors.

Create modular construction systems that support architectural variation.

Ensure doors, windows, floors, ceilings, and stairs align correctly.

Playable interiors must have believable room proportions and usable circulation space.

Avoid empty rectangular rooms.

## 5. INTERIORS AND FURNITURE

Build furnished interiors for important locations.

Create original assets for:

- Sofas.
- Chairs.
- Tables.
- Beds.
- Wardrobes.
- Shelves.
- Counters.
- Kitchen appliances.
- Cash registers.
- Clothing racks.
- Display stands.
- Restaurant seating.
- Office desks.
- Computers.
- Lamps.
- Wall decorations.
- Storage furniture.
- Bathroom fixtures.
- Retail displays.

Model objects with enough geometry to remain recognizable at normal gameplay distance.

Use coherent proportions, distinct materials, and carefully designed silhouettes.

Interiors should feel occupied and functional.

Add small environmental details that establish each location's purpose.

Use warm interior lighting and appropriate shadowing.

## 6. CHARACTERS

Create original stylized 3D characters with visual quality comparable to Schedule I.

Character quality is a major production priority.

Create a fully customizable player character and a reusable NPC character system.

### Character Geometry

Develop:

- Coherent stylized body proportions.
- Recognizable facial structures.
- Sculpted noses, lips, ears, eyebrows, and eyes.
- Carefully modeled hairstyles.
- Properly shaped hands and fingers.
- Clothing with believable folds and volume.
- Shoes with distinct soles and materials.
- Accessories that fit the character's body.

Avoid primitive sphere heads, cylindrical limbs, floating clothing, and mannequin-like proportions.

Keep facial features expressive and visually readable.

Create several body and face variations using a consistent art style.

### Character Customization

Support:

- Player name.
- Facial appearance.
- Skin tone.
- Hairstyle.
- Hair color.
- Clothing.
- Footwear.
- Accessories.

Make customization visible on the actual in-game character.

### Rigging and Animation

Use properly weighted skeletal rigs.

Create or generate animations for:

- Idle.
- Walking.
- Running.
- Turning.
- Sitting.
- Standing up.
- Basic object interaction.
- Entering and exiting vehicles.
- Carrying small objects.

Use animation blending and state transitions.

Improve foot placement, body balance, head movement, and natural motion.

Prevent visible clipping and broken joint deformation.

NPCs should share reusable animation systems while retaining visual variety.

## 7. BUSINESS SYSTEMS

Implement the foundational business simulation.

Support three primary business categories.

### Retail

Allow the player to operate stores selling products.

Implement:

- Commercial premises.
- Product inventory.
- Shelves and displays.
- Purchasing stock.
- Selling products.
- Revenue tracking.
- Operating expenses.
- Business upgrades.

### Food Service

Allow the player to operate cafés and restaurants.

Implement:

- Food-service premises.
- Equipment.
- Tables and seating.
- Product or ingredient inventory.
- Customer visits.
- Sales.
- Operating costs.
- Business upgrades.

### Clothing Production and Retail

Allow the player to develop a clothing brand.

Implement:

- Production premises.
- Basic manufacturing resources.
- Clothing inventory.
- Retail sales.
- Brand customization.
- Business expansion.

Keep the simulation understandable and accessible.

Each business must have an identifiable physical location in the world.

## 8. BUSINESS OWNERSHIP AND EXPANSION

Implement:

- Buying commercial property.
- Renting commercial property.
- Opening businesses.
- Upgrading business premises.
- Expanding product selection.
- Opening branches.
- Owning multiple businesses.
- Creating a shared brand.
- Shared brand reputation.
- Custom business names.
- Logo and color customization.
- Purchasing existing businesses when progression allows.

Build reusable data structures for business definitions, locations, ownership, finances, and upgrades.

Keep business simulation independent from individual scene rendering where practical.

Owned businesses should continue to update while the player explores other locations.

## 9. EMPLOYEES AND MANAGEMENT

Implement simplified employee management.

The player can:

- Hire employees.
- Dismiss employees.
- Assign employees to businesses.
- Appoint managers.

Managers enable businesses to operate autonomously according to the core simulation.

Track wages and business operating costs.

Avoid excessive micromanagement.

Create clear interfaces showing staffing, ownership, revenue, expenses, and profitability.

## 10. REAL ESTATE AND PERSONAL WEALTH

Create purchasable residential properties.

Include:

- Starter apartments.
- Comfortable houses.
- Modern homes.
- Luxury penthouses.
- Waterfront villas.

Support furniture and interior decoration purchases.

Allow the player to acquire:

- Clothing.
- Accessories.
- Cars.
- Motorcycles.
- Boats.
- Yachts.
- Watches and status items.

Personal expenses may include housing, vehicle maintenance, and leisure.

Property and possessions should provide visible evidence of the player's financial progression.

Implement persistent ownership and inventory data.

## 11. CORPORATE HEADQUARTERS

Create a distinctive headquarters skyscraper in the second city.

The building must physically exist within the world.

Provide accessible spaces including:

- Reception.
- Owner's office.
- Meeting room.
- Business management area.

Add an interactive map showing owned businesses.

Allow headquarters upgrades through changes to furniture, materials, and interior decoration.

The headquarters should visually represent the player's transition toward large-scale business ownership.

## 12. VEHICLES AND TRAVEL

Create original stylized vehicles consistent with the game's art direction.

Support foundational systems for:

- Cars.
- Motorcycles.
- Boats.
- Yachts.

Prioritize convincing silhouettes and recognizable details.

Include appropriate:

- Body panels.
- Windows.
- Wheels.
- Lights.
- Mirrors.
- Seats.
- Doors.
- Boat decks and railings.

Implement basic vehicle entry, exit, driving, and water travel.

Keep traffic calm and readable.

Avoid unnecessary traffic congestion.

Ensure roads, parking areas, bridges, and marina access support vehicle movement.

## 13. LIVING CITY

Populate the world with ordinary city residents.

Implement reusable NPC behaviors for:

- Walking.
- Navigation.
- Waiting.
- Sitting.
- Visiting businesses.
- Simple interactions with the environment.

Occur with occasional lightweight ambient situations.

Create environmental variety through:

- Pedestrian activity.
- Moving vehicles.
- Animated foliage.
- Waterfront motion.
- Street lighting.
- Distant city activity.

Maintain stable navigation and avoid NPCs walking through geometry.

## 14. LIGHTING AND WEATHER

Implement a complete day and night cycle.

HOTSO takes place in a predominantly sunny summer environment.

Support:

- Morning.
- Midday.
- Sunset.
- Night.
- Cloudy weather.
- Rain.

Use directional lighting, ambient illumination, shadows, sky settings, and atmospheric depth to create a polished stylized presentation.

Nighttime should feature:

- Illuminated windows.
- Streetlights.
- Shop signs.
- Vehicle lights.
- Waterfront lighting.

Rain should affect the environment through visible particles, surface appearance, and ambient audio where appropriate.

Avoid excessive post-processing.

Preserve clear colors, readable silhouettes, and the distinctive stylized look.

## 15. TECHNICAL FOUNDATION

Use:

- Godot 4.
- GDScript.
- Godot 3D rendering.
- Blender Python when useful.
- Editable source meshes.
- Reusable scenes.
- Resources for data definitions.
- Custom shaders where beneficial.
- Navigation meshes.
- Collision shapes.
- AnimationTree and appropriate animation systems.
- Spatial audio.
- Save and load systems.

Organize the project into clear directories for scenes, scripts, assets, shaders, resources, tools, and tests.

Use original assets and keep asset-generation scripts in the project.

Implement save data for player progress, businesses, property, vehicles, and unlocks.

## 16. QUALITY AND VALIDATION

Continuously run the actual Godot project.

Inspect screenshots from gameplay viewpoints.

Review buildings from multiple distances.

Inspect characters in close-up and during movement.

Test interiors, collisions, navigation, business transactions, ownership, and save/load behavior.

Profile performance and address obvious bottlenecks.

Use mesh instancing, visibility ranges, reusable materials, and appropriate scene organization.

Prioritize a polished, coherent visual result.

Do not leave the final project filled with placeholder assets.

When the complete world is too large for one implementation pass, build a polished playable vertical slice and extend the established systems systematically.

Keep the project runnable throughout development.

Document completed work and remaining tasks in STATUS.md.

All source files, scenes, assets, generation scripts, and documentation must be preserved in the project folder.
```

# PROMPT 2 — HOTSO: AAA Visual Refinement

```text
Perform an uncompromising visual and technical refinement of the existing HOTSO Godot project.

The target is a polished stylized open-world business simulator with visual quality comparable to Schedule I.

Preserve existing working systems, original map design, business ownership, save data, and gameplay foundations.

Elevate architecture, characters, materials, animation, environmental detail, lighting, vehicles, interiors, and presentation.

Inspect the actual running game before deciding what to rebuild.

## 1. VISUAL AUDIT

Launch the existing Godot project.

Capture and inspect representative views of:

- Residential streets.
- Commercial districts.
- Business interiors.
- Player character.
- NPCs.
- Vehicles.
- Waterfront areas.
- Bridge.
- Corporate headquarters.
- Daytime and nighttime environments.

Compare the visual language with legitimate Schedule I reference images.

Identify weak silhouettes, empty spaces, repetitive assets, inconsistent proportions, poor materials, and obvious placeholders.

Create a prioritized improvement plan based on the actual project.

Implement improvements directly.

## 2. ARCHITECTURAL REBUILD

Rework buildings that fall below the visual target.

Improve:

- Architectural proportions.
- Roof structures.
- Facade composition.
- Doors and windows.
- Window recesses.
- Balconies.
- Railings.
- Exterior fixtures.
- Storefronts.
- Signage.
- Entrance lighting.
- Foundations.
- Decorative elements.

Introduce tasteful variation in building age, style, color, scale, and function.

Make each commercial building recognizable through its facade and branding.

Ensure geometry remains convincing from gameplay distance.

Remove obvious primitive construction where it harms the final appearance.

## 3. INTERIOR QUALITY

Upgrade all accessible interiors.

Improve furniture geometry, room composition, ceiling details, floor materials, lighting, and object placement.

Make shops visually communicate what they sell.

Give restaurants distinct seating arrangements and service areas.

Give clothing businesses believable displays and production equipment.

Make residential properties reflect their price and quality.

Add purposeful small props such as books, plants, cups, lamps, decorations, shelving, and personal belongings.

Maintain sufficient clearance for player movement.

## 4. CHARACTER PRODUCTION QUALITY

Rebuild weak character assets.

Use Schedule I's general level of stylized character detail as the benchmark.

Improve:

- Facial topology.
- Eyes and eyebrows.
- Hair silhouettes.
- Ears and noses.
- Hands and fingers.
- Body proportions.
- Clothing volume.
- Clothing seams.
- Footwear.
- Accessories.
- Skin and fabric materials.

Refine skeletal weights and joint deformation.

Improve transitions between idle, walking, running, turning, sitting, and interactions.

Inspect the character from normal gameplay distance and close up.

Fix clipping, floating accessories, rigid limbs, and unnatural motion.

Create coherent visual variation across NPCs.

## 5. MATERIALS AND SHADERS

Improve the material system across the game.

Create consistent stylized materials for:

- Painted walls.
- Concrete.
- Asphalt.
- Roof surfaces.
- Glass.
- Metal.
- Wood.
- Fabric.
- Skin.
- Hair.
- Water.
- Vegetation.

Use controlled roughness, subtle color variation, and carefully designed surface details.

Avoid excessive texture noise.

Preserve clean, readable forms and coherent colors.

Use custom Godot shaders where they meaningfully improve water, foliage, wet surfaces, or material variation.

## 6. LIGHTING AND ATMOSPHERE

Refine the complete rendering configuration.

Tune:

- Sun direction and intensity.
- Ambient light.
- Shadow quality.
- Sky colors.
- Exposure.
- Atmospheric distance.
- Interior lighting.
- Nighttime illumination.
- Rain appearance.
- Water reflections.

Create attractive tropical mornings, bright afternoons, warm sunsets, and readable nights.

Make the city feel like a permanent summer destination.

Use environmental lighting to emphasize architectural landmarks.

Keep lighting consistent between interiors and exteriors.

## 7. CITY DETAIL

Increase environmental richness.

Add original:

- Palm trees.
- Tropical plants.
- Benches.
- Trash bins.
- Streetlights.
- Traffic signs.
- Road markings.
- Utility fixtures.
- Fences.
- Planters.
- Outdoor seating.
- Parking meters where appropriate.
- Waterfront railings.
- Marina equipment.

Place objects according to the function of each district.

Avoid obvious repetition.

Ensure all additions respect collision, navigation, and vehicle access.

## 8. VEHICLES

Refine vehicle silhouettes and geometry.

Improve windows, wheels, headlights, mirrors, body panels, interiors, and materials.

Give cars, motorcycles, boats, and yachts distinct visual identities.

Test entering, exiting, movement, steering, and collisions.

## 9. BUSINESS PRESENTATION

Make business ownership visually satisfying.

Improve storefront branding, interior displays, signage, furniture, equipment, and upgrade appearances.

Ensure business expansion produces visible changes in the world.

Make the headquarters a recognizable architectural landmark.

Improve the business management interface with clear typography, consistent spacing, and readable financial information.

## 10. PERFORMANCE AND RELIABILITY

Profile the actual project.

Investigate:

- Frame-time spikes.
- Draw calls.
- Excessive node counts.
- Shadow costs.
- Physics overhead.
- Navigation costs.
- Memory use.
- Scene loading times.

Optimize repeated meshes, materials, and static geometry.

Use visibility ranges and appropriate level-of-detail strategies.

Keep visual improvements compatible with smooth gameplay.

## 11. FINAL VALIDATION

Run the project after major changes.

Inspect updated screenshots.

Verify:

1. Buildings look finished from close and distant viewpoints.
2. Interiors are furnished and navigable.
3. Characters have coherent proportions and natural animations.
4. The city maintains a consistent visual identity.
5. Weather and lighting work throughout the day.
6. Vehicles behave correctly.
7. Business ownership and finances remain functional.
8. Save and load preserve progression.
9. No new errors or broken references are introduced.
10. The project remains playable.

Continue refining the weakest areas until the visual presentation is cohesive.

Save all changes in the project directory.

Update STATUS.md with implemented changes, actual test results, limitations, and remaining work.
```

# PROMPT 3 — HOTSO: Buildings and Environment Overhaul

```text
Perform a dedicated architectural and environmental production pass on HOTSO.

Use Schedule I as the benchmark for stylized urban detail, architectural readability, environmental density, and visual consistency.

Inspect the existing Godot world and identify buildings that appear unfinished, repetitive, overly simple, or poorly proportioned.

Create original modular architectural assets using Blender Python and Godot scenes.

Develop a coherent architectural vocabulary for:

- Starter homes.
- Suburban houses.
- Apartments.
- Modern villas.
- Retail shops.
- Cafés.
- Restaurants.
- Clothing stores.
- Workshops.
- Commercial offices.
- Luxury residences.
- Corporate skyscrapers.

Build detailed roofs, entrances, windows, facade panels, trim, balconies, railings, lighting fixtures, signs, and service elements.

Make buildings visually readable at multiple distances.

Design furnished interiors with believable room dimensions, functional layouts, and coherent material palettes.

Add tropical landscaping, street furniture, waterfront infrastructure, parking areas, road markings, and district-specific landmarks.

Create architectural variation through modular components and intentional design choices.

Preserve the original city layout and existing gameplay functionality.

Inspect actual Godot screenshots after each major improvement.

Correct clipping, floating objects, incorrect scale, broken collisions, and visual repetition.

Optimize repeated assets through reusable scenes and mesh instancing.

Keep editable source assets and generation scripts alongside the game project.

Continue until important locations feel like finished environments with visual richness comparable to Schedule I.
```

# PROMPT 4 — HOTSO: Character and Animation Overhaul

```text
Perform a comprehensive character production pass on HOTSO.

Target the distinctive stylized 3D character quality associated with Schedule I while maintaining original HOTSO character designs.

Inspect the existing player and NPC models in Godot.

Rebuild weak character geometry using Blender Python or other available modeling tools.

Create carefully designed:

- Heads and facial features.
- Eyes and eyebrows.
- Noses, lips, and ears.
- Hairstyles.
- Hands and fingers.
- Bodies and limbs.
- Clothing.
- Shoes.
- Accessories.

Ensure believable stylized proportions and recognizable silhouettes.

Build a reusable character customization system supporting faces, skin tones, hairstyles, clothing, footwear, and accessories.

Create distinct NPC appearances using compatible modular assets.

Rig characters with proper skeletal weighting.

Develop smooth animations for idle, walking, running, turning, sitting, standing, interactions, and vehicle entry and exit.

Improve animation blending, foot placement, body balance, and head movement.

Prevent clothing intersections and broken joint deformation.

Inspect characters during actual gameplay.

Test close-up views, normal movement, transitions, and interactions.

Keep character rendering efficient enough for multiple NPCs in the city.

Preserve source models, rigs, animation resources, and generation scripts.

Update the project documentation with character customization and animation workflows.
```

# PROMPT 5 — HOTSO: Business Simulation Upgrade

```text
Upgrade HOTSO's core business simulation into a cohesive, playable open-world management system.

Inspect the current project before implementing changes.

Preserve existing player progress, working business systems, and original world design.

Develop reusable systems for retail, food service, and clothing production and sales.

Implement commercial property purchase and rental, business opening, stock purchasing, sales, expenses, wages, upgrades, and profitability tracking.

Allow the player to own multiple businesses and establish branches under a shared brand.

Support custom business names, logos, colors, and shared reputation.

Implement simplified hiring, dismissal, and manager assignment.

Managers should enable autonomous business operation.

Ensure the simulation remains understandable and responsive.

Connect business ownership to physical buildings and interiors.

Make upgrades visibly change business premises where appropriate.

Create clear interfaces for finances, inventory, staffing, ownership, and expansion.

Support personal property, vehicle ownership, and headquarters progression.

Persist all important data through save and load.

Test business calculations, purchases, expenses, ownership changes, and reload behavior.

Avoid detailed missions and scripted campaign content during this phase.

Prioritize reliable systems, accessible interfaces, and satisfying visual progression.

Document implemented features and verified results in STATUS.md.
```

# PROMPT 6 — HOTSO: Final Production Pass

```text
Perform a comprehensive production-quality pass on the complete HOTSO Godot project.

The goal is a polished, cohesive, playable stylized open-world business simulator.

Use Schedule I as the visual quality benchmark for buildings, characters, interiors, environmental detail, and overall presentation.

Launch the actual project and audit the complete player experience.

Inspect:

- World navigation.
- Character appearance.
- Movement and animation.
- Building quality.
- Interior decoration.
- Vehicle handling.
- NPC behavior.
- Business ownership.
- Financial simulation.
- Property purchases.
- Headquarters access.
- Day and night lighting.
- Weather.
- Audio.
- User interfaces.
- Save and load.
- Performance.

Identify the weakest areas and implement targeted improvements.

Remove placeholder visuals.

Fix broken references, script errors, collision problems, animation clipping, navigation failures, and inconsistent UI behavior.

Refine lighting, materials, architecture, and environmental composition.

Profile performance and optimize rendering, physics, and simulation where needed.

Test the project after each significant change.

Verify that the game opens and runs successfully in Godot.

Preserve all editable source assets and asset-generation tools.

Update README.md with setup instructions and controls.

Update STATUS.md with completed work, test results, known limitations, and remaining tasks.

Keep all project files organized and ready for continuation by another Codex session.

Do not claim that a feature has been tested unless it was actually tested.
```

