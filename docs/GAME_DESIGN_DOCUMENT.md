# ECLIPSE: THE LAST REALITY — Game Design Document (v0.1)

## Vision

An original open-world anime action RPG for Android. Year 9999, reality has fractured, dimensions
are bleeding into each other, and the protagonist is the anomaly that can bend the fracture.
Third-person combat, exploration, bosses, character progression, Reality Shift abilities,
cinematic story, two endings (RESTORE / SHATTER).

Benchmarks: exploration depth of ambitious creature-adventure games, environmental freedom of
premium open worlds, anime combat readability. **No copied characters, maps, missions or assets.**

## Art direction

- Palette: Void Indigo `#0B1024`, Deep Slate `#1B2436`, Rift Cyan `#5FF2F2`, Ember Amber `#F2A35F`,
  Bone White `#EAF0F7`, Blood Crimson `#8E2B34`.
- One glowing cyan fracture against cold shadow, one warm amber key. Haze for depth.
- Silhouette rule: readable at 200 px; one asymmetric feature, one glowing focus point.
- Material language: metal 0.85–1.0 metallic / 0.25–0.45 roughness; stone 0.75–0.95 roughness;
  cloth sheen 0.25–0.4; water 0.02–0.08 roughness; skin with subsurface.

## Cast

- **Sera Vai** — protagonist, the anomaly. Silver undercut, fractured-glass eye, indigo coat,
  blade of half-solid light. Her abilities visibly crack her own outline.
- **The Hollow King** — antagonist. Obsidian mask with one crack, robes dissolving into void,
  orbiting shard crown, inverted eclipse halo. Fights by rewriting the arena.
- **Rift Hound** — field enemy. Obsidian carapace, cyan seams, six ember eyes, hunts in threes.

## World

| Region | Identity |
| --- | --- |
| 1 The Lost Kingdom | ruined castles, dead forests, broken bridges |
| 2 The Crimson Wilds | volcanic terrain, ancient creatures, caves |
| 3 The Celestial Empire | floating architecture, temples, high mountains |
| 4 The Frozen Abyss | snow peaks, frozen lakes, ice caves |
| 5 The Void Frontier | corrupted reality, altered physics, supernatural enemies |

## Combat

Light/heavy chains, dodge with i-frames, parry, lock-on, weapon switching, stagger, boss mechanics.
Every attack must have real hit detection and state management; an animation alone is not combat.

## Reality Shift

1. Time Fracture — local time manipulation.
2. Void Step — supernatural repositioning (first slice already in the build as the dash).
3. Echo Vision — reveal hidden objects, enemies, secrets.
4. Gravity Break — launch or suspend targets.
5. Reality Rewind — reverse selected environmental/combat states.

Each needs animation, cost, cooldown, upgrade path and a real gameplay purpose.

## UI

Main menu (continue, new game, character, inventory, skill tree, world map, quest journal,
settings), in-game HUD (health, energy, XP, minimap, quest tracker, boss bar, ability cooldowns),
mobile controller (see `docs/` visual pack for measured layout).

## Non-negotiables

No cube characters, no fake PBR, no empty world, no fake abilities, no untested feature marked
complete, no invented benchmark numbers.
