# ASSET MANIFEST

## In the build today

| Asset | Source | Licence | Notes |
| --- | --- | --- | --- |
| Terrain mesh + collision | generated at runtime by `world/world_builder.gd` | project-owned | 160 m grid, 1 m cells, FastNoiseLite |
| Tree trunks / canopies | Godot `CylinderMesh` primitives, MultiMesh instanced | project-owned | two canopy tiers, per-instance colour |
| Rocks | Godot `SphereMesh` primitive, MultiMesh | project-owned | 380 instances max |
| Rift-shard landmark | Godot `BoxMesh` + emissive material | project-owned | with OmniLight |
| Sky / fog | Godot `ProceduralSkyMaterial` + `Environment` | project-owned | no HDRI yet |
| Icon | hand-authored SVG | project-owned | eclipse glyph |
| Protagonist proxy | Godot `CapsuleMesh` | project-owned | placeholder, replaces Day 4–7 |

No third-party asset is shipped yet, so no third-party licence obligation exists yet.

## Planned acquisition (rules)

1. CC0 only: Kenney, Quaternius, Poly Pizza, Sketchfab CC0 filter. Licence recorded here per asset.
2. No paid asset, no subscription, no asset that requires a PC-only tool to import.
3. Where CC0 quality is not enough, the asset is authored procedurally or by hand — a placeholder is
   never shipped in a release build as final art.
4. Every imported model gets: scale check, LOD plan, texture compression check (ETC2/ASTC), and a
   performance note in this file.
