# PROJECT STATUS — ECLIPSE

Updated: 2 January 2027 (Day 2)
Build: **v0.4.0, build 5 "True North"** · package `com.syedabba.eclipse` · arm64-v8a
APK: https://github.com/SYEDABBA/eclipse/releases/download/apk-latest/eclipse.apk
Repo: https://github.com/SYEDABBA/eclipse

## Build 5 (2 Jan 2027) adds — from the first device test

Syed installed build 3/4 and reported the hero "goes the wrong way" when the stick is pushed forward.
Diagnosis: the movement maths was already correct (stick up produced a wish vector equal to the camera
forward, verified numerically), but the CC0 mannequin is authored facing +Z while Godot's forward is
-Z, so the hero ran away from the camera while facing it. It reads exactly as inverted controls.

- Fixed by rotating the hero body 180° at load, with the reason recorded in code.
- Added `--selftest`: drives the player forward, measures the displacement against the camera basis,
  checks the hero's facing, and unit-checks all four stick axes. It now prints
  `PASS: forward moves away from camera, hero faces that way, all four stick axes map to the camera basis`.
- CI now runs that self-test and fails the build if it does not pass, so this cannot regress silently.
- Verified: local PASS, CI step green, APK manifest reads versionName 0.4.0.

## Build 4 (2 Jan 2027) adds

- Trees now collide for the player: trunk proxies are created on the player layer alongside the
  camera proxies, rebuilt every 6 m, and skipped within 1.4 m of the player so a body never appears
  around them. Walking into the forest now stops at a trunk instead of passing through it.
- Camera floor: the spring arm result is clamped to a 1.35 m minimum with a 0.45 m shoulder offset,
  so dense trees no longer produce extreme close-ups of the hero's back.
- Verified locally: same 40-frame forward walk now travels 18 m instead of 30 m (blocked by trunks),
  and the hero stays framed.

## Build 3 (2 Jan 2027) adds

- The capsule proxy is gone. The player is now a rigged humanoid: the CC0 Quaternius Universal
  Animation Library mannequin (43 clips, CC0 1.0, licence file in the asset folder), restyled into
  the ECLIPSE palette (indigo cloth, dark steel joints with a cyan emissive trim).
- Locomotion state machine (`player/hero_visual.gd`): Idle / Walk / Jog / Sprint by speed, Jump on
  take-off, Land on touchdown, Roll on dash, Hit reaction available. Clips are blended, loops marked
  as looping.
- QA walk mode (`--walk=N`) so a build can be driven forward for screenshot evidence without a human.
- Verified locally: headless run clean, the rig imports, the state machine plays (idle after walking,
  30 m travelled in the capture), materials render.

## Build 2 (1 Jan 2027) adds

- Camera collision proxies: trees are MultiMeshes and cannot collide, so cheap cylinder blockers are
  rebuilt around the player every 6 m on a camera-only layer. The third-person camera now pulls in
  instead of passing through a trunk or canopy. Verified in a software-rendered run.
- Performance overlay: frame time (ms), 1% low frame time, static memory (MB), draw calls and object
  count, all from real engine values, so a device test produces numbers instead of impressions.
- Version identity in the APK manifest: versionName `0.2.0`, package `com.syedabba.eclipse` (read back
  from the shipped APK, not from the source).

## Verified in this build

- Cloud APK build (GitHub Actions, Godot 4.3, ubuntu-22.04) completes green and publishes the release asset.
- APK is signed (`META-INF/ECLIPSE.SF/.RSA`), contains `lib/arm64-v8a/libgodot_android.so`.
- Project imports headless with no script errors; the runtime boots and prints its build identity.
- World generates at load: 160 m procedural terrain with `HeightMapShape3D` collision, two-tier canopy MultiMeshes with per-instance colour, rocks, rift-shard landmark with an OmniLight.
- Third-person controller: camera-relative movement, sprint, jump, dash with cooldown, spring-arm camera with collision.
- Touch controller: fixed left stick, right-half camera drag, JUMP and VOID STEP buttons, multi-touch by touch index.
- Graphics presets LOW/MEDIUM/HIGH/ULTRA change 3D scaling, shadows and glow; the choice persists in `user://eclipse_settings.cfg`.
- Screenshots captured from the running build (`--shot=` QA mode) — see `docs/` deck and release notes.

## NOT verified

- Nothing has been run on a physical Android device yet. Every performance number must come from Syed's phone before it is reported.
- No audio, no combat, no enemies, no quests, no save/load of world state.
- The hero is a capsule proxy. Character art is not produced.

## Known limitations

- The CI signing key is committed in `ci/` (debug-grade, sideload builds only). Rotate before any store publishing.
- Renderer is Godot's `mobile` (Vulkan). If a device driver fails, the fallback is `gl_compatibility` — not yet tested.
- Two leftover files (`world_builder_old.gd`, `player_controller_old.gd`) from a rename; delete them and rebuild.
- FPS shown in build screenshots (7–8) is software rendering on a build box, not a device measurement.

## Next

See `NEXT_TASKS.md`.
