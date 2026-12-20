# HOTSO collaboration

## Working agreement

Read PROJECT_BRIEF.md, STATUS.md, AGENTS.md and HOTSO_DOTS_PROMPT_PLAN.md before editing. Stop after each major prompt and wait for the owner's explicit permission to continue.

Use Godot 4.5.1 and GDScript. Create a branch per task, commit focused changes, and open a pull request for review. Coordinate ownership of scenes, geometry, shaders and shared data before parallel edits. Keep stable IDs and save compatibility. Record work, checks, limitations and next steps in STATUS.md.

## Checks

Run Godot with a fresh test user-data directory.

    godot --headless --import
    godot --headless -s res://tests/ledger_test.gd
    godot --headless --fixed-fps 60 -- --test
    godot --headless -s res://tests/lookdev_map_gate.gd

Inspect the actual Forward+ renderer for visual changes. Headless checks cannot verify the rendered appearance. P02 integration notes are in docs/visual-p02. Geometry changes require reviewing legacy layout masks, glass topology and shore settings.

Keep engine binaries, generated caches, exports, credentials and licensed Mixamo FBX files out of Git. GitHub is the collaboration source for this repository. Coordinate any Drive handoff after review to avoid overwriting parallel work.
## Initial verification

Windows Godot 4.5.1 clean import, ledger test, full headless gameplay route and lookdev map gate passed. The lookdev gate reported 364 checks and no failures. The project also launched in Forward+ on Intel Arc graphics and the initial scene was visually inspected. This was a startup inspection, not a complete visual or performance review. P02 was applied to the Drive baseline after verifying all ten target and payload hashes.