# HOTSO P02 — supplemental verification after archive freeze

The authoritative cumulative archive remains HOTSO-Materials-Light-Patch-P02.zip
SHA256 825ed6ab5f7704803f450bc664114e1441fadd5b7dbe0bb707021040bc8a45c3.
Drive: https://drive.google.com/file/d/1y4PD15cSyIXUWWyWzE8GcEMrUe2oxYJg/view?usp=drivesdk

## Actual walk
The existing Godot native walking fixture progressed 100 movement ticks in both
exact P01 and P02. Each version generated 3/3 actual 1280×720 native screenshots;
horizontal distance 4.014345169 m each, exact shared midpoint/end body XYZ.
Initial vertical eye difference ~4.17 mm from pre-capture gravity time.
No warning/errors, no movement/geometry changes. Comparison:
https://drive.google.com/file/d/1mu_fC_IKvThIxZC-ZI5mB3AMzJlUsNr_/view?usp=drivesdk

## Combined optional variants (not installed)
In a separate disposable old-map P02 copy, apply together the three opt-ins
from the archive: wet-shadow, portable-pane (closed default), and material-ID
only assignments. Exactly 4 intended files differ from P02, 122 runtime
paths retained. Godot 4.5.1 clean import, 411/411 map, broad route and ledger
[], 169/169 wardrobe, 34/34 entry; physics/labels/zones/weather and 739
colliders exact except intentional tag counts −48 generic / +42 cloth /
+6 concrete. 3/3 real native 1280×720 captures: Sol rain, crossing rain,
Mango glass. Bridge rain edge width 3.590→4.353 px, interior-edge HP90
2.876→1.185, lit/shadow medians 83.370/55.877→83.298/55.053; no lost
contact in tested views. Sol rain asphalt median 68.442 unchanged, Mango
goods visible. These results do not automatically apply to the receiving
team's changed geometry. The default P02 manifest does not activate these
options; rebind/retest manually as needed.

## Drive compatibility
At 22:54 UTC all ten touched files already in the shared Drive folder
were byte-identical to their expected F2 base digests. Main STATUS.md and
core source were not overwritten. The separate current geometry branch,
if present on another computer, still needs its own check_apply dry-run.
