# DEVELOPMENT LOG

## Day 0 — 31 December 2026

- Read the full 39-day spec. Audit of prior work: `SYEDABBA/slide-runner` (Godot 4.3 + GitHub
  Actions APK pipeline, mobile touch controls) reused as the pipeline pattern; `SYEDABBA/dharti-ke-yoddha`
  (earlier Godot 3D attempt) reviewed as reference only. Neither repo modified.
- Created `SYEDABBA/eclipse` (public). Clean Godot 4.3 project: mobile renderer, one scene file,
  runtime bootstrap, world builder, player controller, HUD, touch controller.
- Wired the Android APK cloud build: Godot 4.3 + export templates, Android SDK build-tools,
  committed CI keystore, headless import, script smoke test, release export, APK content
  verification, `apk-latest` release publishing.
- Build 1 green: signed 23.1 MB APK published.
- Added a QA screenshot mode (`--shot=path`, `--at=x,z`, `--look=x,z`) so every build can produce
  visual evidence without a human holding the phone. Captured the first real screenshots.
- Produced the visual target pack (protagonist, antagonist, enemy, region, material study,
  controller spec, main menu design) as a 12-page PDF.
- Fixed during the session: MultiMesh `use_colors` ordering, duplicate file names from the web
  upload flow, missing `game_root.gd` in the first upload.

### Known issues opened
- Leftover `*_old.gd` files to delete.
- Hero is a capsule proxy.
- Camera can end up inside canopy geometry away from the spawn clearing (spring arm only collides
  with the terrain body, trees have no collision).
