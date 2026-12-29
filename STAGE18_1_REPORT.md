# PVUL CITY — Stage 18.1 Report

## Scope
- Restore ambient traffic population after vehicles are destroyed.
- Use positional 3D police siren audio only while an active patrol is nearby.
- Close generated vehicle underbodies so flipped cars do not expose a hollow interior.
- Package all eight owner-provided reference assets in the Godot project overlay.
- Keep existing Stage 17 gameplay and assets intact.

## Implemented
- Delayed ambient-traffic respawn with a target population of 14.
- Positional 3D police siren with inverse-distance attenuation and a 50 m maximum distance.
- Dark chassis geometry for generated fleet vehicles and the sedan.
- Android version 0.18.1 / version code 18.
- Asset catalog and rights register.
- CI copies the overlay into a unique extracted Stage 17 workspace and exports all resources.

## Asset inventory
See `stage18_1_overlay/ASSET_CATALOG.md` for the exact source-to-project mapping of all eight files. The sources include vehicle sheets/GIF, human and animal animation/turnaround sheets, service-building references and character-role references.

The files are packaged as reference material. Multi-view contact sheets are not misrepresented as finished runtime models or animations; cropping, frame extraction and model conversion are separate validation tasks. Redistribution rights are not yet verified.

## Validation
- Godot 4.3 import: PASS.
- Traffic respawn smoke test: PASS.
- Mesh scan: PASS; 2,096 MeshInstance3D nodes and particle meshes checked for null/zero-surface data.
- 90-frame headless runtime: PASS.
- 3D siren initialization: PASS.
- Audio/resource shutdown: PASS after stopping all SceneTree audio players, clearing stream references and waiting for playback handles to release.
- Dummy-renderer diagnostics: repeated `ERROR: Parameter "m" is null.` from Godot 4.3 `mesh_get_surface_count`; the explicit mesh-integrity scan passes. These specific diagnostics are surfaced as a warning; other script errors and resource leaks fail CI.
- Android debug APK export: PASS.
- APK content check: PASS; seven JPGs imported as Godot textures and the GIF included as a raw file.
- Physical-device install/runtime: NOT RUN.
- AAB export: NOT RUN.

## Artifact
- CI run: https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52560479718
- Artifact: https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52560479718/artifacts/18159674108
- APK size: 64,068,117 bytes.
- SHA-256: `a5add02af41cf4bcc285eb89b4e1c4dccb176db38b95aa597e09c8d82223c313`.

## Release gate
The CI APK is built and its eight reference assets are verified. Physical-device testing, AAB export and asset redistribution-rights verification remain outstanding. Keep PR #8 unmerged until the owner reviews the APK and the remaining release gates.
