# Agent instructions

HOTSO is the active project. Read its STATUS.md, PROJECT_BRIEF.md and README.md. Leave the separate Bellwick FM project intact. Prompt 3 is complete. Read ARCHITECTURE.md before changing buildings. Wait for explicit permission before Prompt 4.

## Model and animation direction

Build the 3D models in-house. Use Mixamo for new character motion only. Download FBX without skin and retarget to our rig. Do not substitute third-party models, mirror packs or newly authored motion when a clip is missing. Keep unmodified downloads out of Git, archives and Drive. Mixamo is deferred at the user's request. Keep using the existing clips until the user resumes Mixamo work. Check STATUS.md for the local FBX test and remaining validation.

## Material direction for all future assets

Use the user's revised visual target for every generated texture and material. Avoid smooth, uniformly colored surfaces. Aim for the detail visible at street and conversation distances in the public Schedule I references in README.md, using original artwork. Select real-world scale and orientation, a broad value pattern, a construction detail such as a joint or a seam, and fine material-specific relief and roughness. Apply wear where contact, traffic or weather would cause it. Keep faces readable, lettering clean and distant surfaces stable. Use the shared material IDs and source masks documented in README.md. Inspect actual daylight, interior, wet and night captures before handing off. Keep generator scripts with their outputs.

Read PROJECT_BRIEF.md and STATUS.md before making changes. Work in the local Godot project directory. Keep source code, scenes, assets and documentation together. Use Godot 4 and GDScript. Run available checks and inspect the running project after changes. Update STATUS.md with completed work, checks, limitations and next steps.

The Google Drive folder is the handoff location. If it is mounted locally, work in its synchronized project directory. Otherwise download the latest project to a local directory, make changes there, and upload changed files to the same Drive folder with their directory structure preserved. Verify uploads. Avoid concurrent edits and never upload secrets, caches, .git or engine binaries. Use Git for version history where available.
