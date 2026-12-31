# PROJECT STATUS — ECLIPSE

Updated: 31 December 2026 (Day 0, pre-window)
Build: **v0.1.0, build 1 "Threshold"** · package `com.syedabba.eclipse` · arm64-v8a · 23.1 MB
APK: https://github.com/SYEDABBA/eclipse/releases/download/apk-latest/eclipse.apk
Repo: https://github.com/SYEDABBA/eclipse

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
