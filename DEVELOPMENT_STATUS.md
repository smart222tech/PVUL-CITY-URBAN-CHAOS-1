# Development Status

- Project: PVUL CITY — Urban Chaos
- Current stage: Stage 18.2
- Source baseline: `PVUL_City_Stage17.zip`
- Engine: Godot 4.3 / GDScript
- Target: Android landscape
- Working branch: `stage-18-asset-structure`
- Pull request: [#8 — Stage 18.1](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/pull/8)
- Status: Stage 18.2 APK built and verified in GitHub Actions; physical-device test and existing asset rights review pending.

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
- [x] Stage 18.1 smoke test passed: traffic respawn, 2,096 mesh instances scanned, 3D siren initialized, 90-frame runtime and orderly audio/resource shutdown.
- [x] All eight source asset files verified in the extracted project.
- [x] Corrected Android export templates and signing settings restored in CI.
- [x] Android debug APK exported and uploaded.
- [x] APK post-export verification passed: seven JPGs imported as Godot textures and one GIF packaged raw.
- APK size: 64,068,117 bytes.
- SHA-256: `a5add02af41cf4bcc285eb89b4e1c4dccb176db38b95aa597e09c8d82223c313`.
- [ ] Physical-device install and runtime test.
- [ ] AAB export.

The successful smoke test scanned 2,096 MeshInstance3D nodes and particle meshes. Godot 4.3's dummy headless renderer still emits repeated `ERROR: Parameter "m" is null.` diagnostics from `mesh_get_surface_count`; these specific renderer diagnostics are surfaced as a warning after the independent integrity scan passes. Other script errors and resource leaks fail CI.

Successful CI build: [run #52560479718](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52560479718). Artifact: [pvul-city-stage18.1-apk](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52560479718/artifacts/18159674108).

## Next stage
Stage 18.2 is planned for six wanted levels, escalating police response, APC/heavy units, tactical police dismount/shooting, player evasion, and distinct capture/death/respawn states. Stage 18.3 handles conversion of the visual reference sheets into individual models, sprites and building assets.


## Stage 18.2 implemented
- Replaced the placeholder vehicle-door tick with an offline SFXMint CC0-1.0 door recording.
- Added a positional gravel sound layer to vehicle impact events.
- Preserved the existing engine loops, weapon audio, impact sounds, intro music and Stage 18.1 proximity police siren.
- CI downloads and validates the MP3s before Godot import; a dedicated smoke test confirms both streams load.
- Android version 0.18.2 / version code 19.

## Stage 18.2 validation
- [x] CC0 asset download and MP3 type checks.
- [x] Godot 4.3 import.
- [x] Stage 18.1 runtime smoke test.
- [x] Stage 18.2 audio import smoke test.
- [x] Android debug APK export.
- [x] GitHub Actions artifact uploaded: [run #52561972358](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52561972358).
- [ ] Physical Android device install and runtime test.
- [ ] AAB export.
- [ ] Verify rights for existing Stage 17 MP3s and owner-supplied visual references.
