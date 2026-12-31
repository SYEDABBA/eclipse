# ECLIPSE: The Last Reality

Original open-world anime action RPG. Android first, built with Godot 4.3.
Development window: **1 January 2027 - 8 February 2027** (39 days, Day 1 = 1 Jan, Day 39 = 8 Feb).

## Install the current build

Latest APK (rebuilt from `main` on every push):

```
https://github.com/SYEDABBA/eclipse/releases/download/apk-latest/eclipse.apk
```

Package: `com.syedabba.eclipse`. Install over the previous build; no uninstall needed.

## What is in the box right now

| Area | State |
| --- | --- |
| Cloud APK build (GitHub Actions) | working |
| Godot 4.3 project, mobile renderer | working |
| Runtime bootstrap, HUD, graphics presets | working |
| Touch controller (stick, look, jump, dash) | working |
| Procedural terrain + collision, vegetation, landmark, lighting rig | working |
| Combat, quests, story, Reality Shift abilities | not started |
| Hero character art | placeholder proxy body, art not produced yet |

Everything above marked "working" is code that runs. Nothing here claims to be a finished
AAA product: see `docs/PROJECT_STATUS.md` for the honest, current state and
`docs/GAME_DESIGN_DOCUMENT.md` for the target.

## Repository layout

```
game/                 Godot 4.3 project (the game)
  core/               bootstrap, build identity, global state
  world/              terrain, scatter, lighting
  player/             player controller and camera rig
  ui/                 HUD and on-screen controller
ci/                   CI signing key (debug-grade, sideloaded builds only)
docs/                 production documentation
.github/workflows/    Android APK cloud build
```

## Build

The APK is built in the cloud on every push to `main` that touches `game/**`.
No local Godot install is needed.

Release output: the `apk-latest` GitHub release, asset `eclipse.apk`.

## Licence

Code and generated content: Syed Abbas. Third-party assets, when added, are recorded in
`docs/ASSET_MANIFEST.md` with their licence.
