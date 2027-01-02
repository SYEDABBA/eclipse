# BUG TRACKER

| ID | Severity | Area | Description | Status |
| --- | --- | --- | --- | --- |
| #1 | high | art | Hero is a rigged CC0 mannequin, not the sculpted Sera Vai | partly closed in build 3 (rig + animations in), sculpt open |
| #2 | medium | camera | Spring arm collides with terrain only; camera enters canopy MultiMeshes away from spawn | fixed in build 2 (camera proxies), partial |
| #3 | low | repo | `world_builder_old.gd`, `player_controller_old.gd` leftovers from renames | open |
| #4 | low | tooling | Web upload flow creates `name (2).ext` duplicates when re-uploading a changed file | workaround: rename in the editor |
| #5 | medium | perf | No device measurement yet; all FPS numbers so far are software-rendered | blocked on phone test |
| #6 | low | ui | HUD hint line overlaps the touch button area on very short screens | open |
| #7 | high | physics | Trees have no collision for the player; walking into a trunk puts the camera inside geometry even with proxies | fixed in build 4 (trunk proxies on layer 1, skipped within 1.4 m of the player) |
| #8 | low | camera | If the player is spawned inside a tree cluster, the spring arm collapses to near zero | open |
| #9 | medium | camera | Near trees the spring arm pulls all the way in, producing close-up frames | fixed in build 4 (camera z clamped to 1.35 m minimum, 0.45 m shoulder offset) |
| #10 | low | world | No world boundary: walking past the 160 m terrain edge drops the player into the void | open |
| #11 | critical | controls | Reported on device: hero appears to move backwards when the stick is pushed forward | fixed in build 5 (hero mesh flipped to Godot -Z forward) + CI self-test |

Fixed: MultiMesh `use_colors` set after `instance_count` (engine error, no instance colours);
`StandardMaterial3D.specular` is not a Godot 4 property (warning, removed); missing `game_root.gd`
in the first upload (build failed at parse).
