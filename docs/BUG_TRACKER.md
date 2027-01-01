# BUG TRACKER

| ID | Severity | Area | Description | Status |
| --- | --- | --- | --- | --- |
| #1 | high | art | Hero is a capsule proxy, not the character | open — Day 4–7 |
| #2 | medium | camera | Spring arm collides with terrain only; camera enters canopy MultiMeshes away from spawn | fixed in build 2 (camera proxies), partial |
| #3 | low | repo | `world_builder_old.gd`, `player_controller_old.gd` leftovers from renames | open |
| #4 | low | tooling | Web upload flow creates `name (2).ext` duplicates when re-uploading a changed file | workaround: rename in the editor |
| #5 | medium | perf | No device measurement yet; all FPS numbers so far are software-rendered | blocked on phone test |
| #6 | low | ui | HUD hint line overlaps the touch button area on very short screens | open |
| #7 | high | physics | Trees have no collision for the player; walking into a trunk puts the camera inside geometry even with proxies | open — Day 2 |
| #8 | low | camera | If the player is spawned inside a tree cluster, the spring arm collapses to near zero | open |

Fixed: MultiMesh `use_colors` set after `instance_count` (engine error, no instance colours);
`StandardMaterial3D.specular` is not a Godot 4 property (warning, removed); missing `game_root.gd`
in the first upload (build failed at parse).
