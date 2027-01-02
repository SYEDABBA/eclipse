# DEVELOPMENT LOG

## Day 2 — 2 January 2027

- Hero asset sourced: Quaternius Universal Animation Library (CC0 1.0), 43 clips on a universal
  humanoid rig, 7.6 MB GLB. Licence text is stored next to the asset. Downloaded from a public
  mirror after the official site's download button turned out to be an itch.io popup flow; licence
  verified from the pack's own License.txt (CC0 1.0) and the CC0 link on quaternius.com.
- Replaced the capsule proxy with the rigged body and built the locomotion state machine:
  Idle / Walk / Jog / Sprint by horizontal speed, Jump_Start on take-off, Jump_Land on touchdown,
  Roll on dash, Hit_Chest wired for later damage.
- Restyled the mannequin into the approved palette; joints carry a faint cyan emission so the
  silhouette reads in dusk light.
- Added `--walk=N` QA driving so animation state can be captured in screenshots.
- Build 3 "First Body" shipped (v0.3.0). Verified: headless run clean, hero imports and animates,
  APK builds and publishes.
- Still open: trees have no collision for the player (bug #7), so walking into the forest lets the
  camera collapse against the hero; evidence captures inside dense forest are unusable.
- Still no device test.

## Day 1 — 1 January 2027

- Visual target pack approved by Syed at 09:41 IST. Art direction is now the reference for all art work.
- Build 2 "Watchtower" shipped: camera collision proxies around nearby trees (camera-only layer 8,
  cylinder blockers rebuilt every 6 m of player travel), performance overlay (frame time, 1% low,
  memory, draw calls, objects), version bumped to 0.2.0 in both the build id and the export preset.
- Verified: headless run clean, software-rendered run produces screenshots with the overlay live,
  APK manifest reads back versionName 0.2.0, package com.syedabba.eclipse, signed.
- Found while testing: a player placed *inside* a tree cluster still gets a blocked camera, because
  the player has no tree collision at all. Logged as bug #7; fix is to put the same proxies on the
  player-collision layer on Day 2.
- Still no physical device test. All frame numbers in screenshots come from software OpenGL on a
  build box and are not device measurements.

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
