# HOTSO architecture

## What changed after the audit

The comparison point is commit 334d69b. Street-level captures showed the same pitched-roof cottage at six price points. In Azure, a high-rise appeared to float over Sky Loft. Pearl repeated Lime Club's sunburst and Portico sold gifts from produce bins. Rear walls were blank at driver height, the waterfront had a sign with no terminal equipment, and Azure Square appeared empty from the bridge approach. Start with the building profile and the route to the door, then inspect the threshold, interior and back of the lot.

| Place | Street features | Interior and use |
| --- | --- | --- |
| Family home and Bayview | Starter porch with planted window boxes, taller Bayview with an upper loggia | Photo wall and shoe rack at home, breakfast table at Bayview |
| Cove Studio | Two rows of balconies, apartment mailboxes, low recessed entrance | Work corner and slatted sleeping nook |
| Casa Coral | Clay roof caps, three stucco arches, raised gable | Warm timber, open dining and a shower room |
| Marlin Villa | Setback glazing, timber sun screen, projecting roof, glass railing | Dining area, pendants, linen, framed prints and separate wet room |
| Sky Loft | Enclosed podium joining the tower above, vertical entrance trim | Stone floor, dark joinery, desk and lounge with a batten wall |
| Mango and Portico | Traditional awning and brick shop versus an upper arcade and timber canopy | Produce and groceries in Sol Bay, glazed display cases and ceramics in Azure |
| Lime Club and Pearl | Neon and chrome diner versus a scallop crest and curved fabric canopies | Booths and counter stools versus a round table, pendants and seafood menu |
| Reef Works and Kite | Spool signs, tailor's ruler, woven diamond and timber fins | Cutting, sewing, hanging rails and a fitting booth at Kite |
| Motor Pool, Pier Cargo and North Supply | Rollers, caution paint, roof lights, ventilators and canopies | Engine test bench, dispatch and stock lanes |
| Azure Hall and plaza | Vertical fins, stepped crown, split sail, shaded seats and planting beds | Reception, tower model, director office and network display |

## Reusable parts

All measurements are metres. Within a lot, local +Z faces the street. A door at the origin remains the single entrance. Lot IDs match resources/locations.json. Do not sort the array. Changes to entrance depth also affect the road approach, spawn point, visitors, camera and automated route.

- art/architecture.py produces art/architecture.blend and assets/architecture.glb. Its twelve mesh names are stable keys. The objects are laid out on an editing grid. Godot reads local mesh data, ignoring the catalogue positions.
- Archivolt spans one metre, with the spring line at local Y zero. Gable and Sawtooth have unit span, height and depth and extend toward negative Z. Hood starts above its origin and sweeps forward. Bullnose is centred and unit-sized. Louvers and Transom start at the sill. Spindle, Urn, Cowl, Rosette and Sail start at the base.
- scenes/loggia.tscn and scenes/sconce.tscn hold axis-aligned unit boxes. Edit their transforms and finish and material_id metadata. src/architecture.gd reads each template once. The shared kit batches components by mesh, cell and visibility class using MultiMesh. Reserve shape indices below 64. Decorative elements use shorter visibility distances. Glass batches are separate.
- src/blocks.gd builds the shells, storefront signs, roof assemblies and service elevations. src/facade.gd contains the porch, upper windows and related trim. src/interiors.gd extends src/rooms.gd and selects specialized layouts. src/public_space.gd extends src/streets.gd with the plaza, boardwalk, park and traffic markings. src/town.gd places the lots, towers, coast and district furniture.
- Collision proxies are separate from visual modules. Preserve a clear route into every lot. The tests sweep the actual player capsule along selected routes and check palm bases against enterable buildings. They do not prove clearance at every possible camera angle.

## Materials and validation

Use the same generated mask and material IDs as the rest of HOTSO. Apply jointed plaster, brick, timber, fabric, metallic trim, worn markings and varied glazing at their construction scale. Keep small labels clean. For moving shadows check both tiers in Esc. Repeat the README checks after editing. Inspect the same structure from nearby, across the street and on approach from the bridge. Captures under qa are Godot output. Screenshots can differ with render timing and machine load.
