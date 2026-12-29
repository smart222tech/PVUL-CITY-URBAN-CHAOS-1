# Development Status

- Project: PVUL CITY — Urban Chaos
- Current stage: Stage 18.1
- Source baseline: `PVUL_City_Stage17.zip`
- Engine: Godot 4.3 / GDScript
- Target: Android landscape
- Working branch: `stage-18-asset-structure`
- Pull request: [#8 — Stage 18.1](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/pull/8)
- Status: source changes and smoke test implemented; corrected Android export validation pending.

## Stage 18.1 implemented
- Delayed ambient traffic respawn after vehicle destruction.
- Proximity-only positional 3D police siren.
- Dark underbody/chassis geometry for generated fleet and sedan models.
- Android version 0.18.1 / version code 18.
- Eight owner-provided reference assets copied into the Godot project overlay and documented in `stage18_1_overlay/ASSET_CATALOG.md`.
- Asset rights are not yet verified; public distribution requires a rights check.

## Validation
- [x] Stage17 archive extracted into a unique temporary workspace.
- [x] Godot 4.3 project import completed.
- [x] Stage 18.1 smoke test passed: traffic respawn, 2,098 mesh instances scanned, 3D siren initialized, 90-frame runtime and orderly audio/resource shutdown.
- [x] Identified and fixed the smoke-test audio resource leak.
- [x] Identified Android export configuration regression: workflow omitted preinstalled export templates and editor signing settings.
- [x] Restored CI image Godot export templates and editor settings in the workflow.
- [ ] Corrected Android debug APK export.
- [ ] APK artifact size and download verification.
- [ ] Physical-device install and runtime test.
- [ ] AAB export.

The repeated `ERROR: Parameter "m" is null.` messages originate from Godot 4.3's dummy headless renderer's `mesh_get_surface_count` path. The smoke test independently checks every MeshInstance3D and particle mesh for null/zero-surface data. These diagnostics are surfaced as a CI warning; other script errors, resource leaks and unexpected errors fail the job.

## Next stage
Stage 18.2 is planned for six wanted levels, escalating police response, APC/heavy units, tactical police dismount/shooting, player evasion, and distinct capture/death/respawn states. Stage 18.3 handles conversion of the visual reference sheets into individual models, sprites and building assets.
