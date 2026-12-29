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
- Mesh scan: PASS; 2,098 MeshInstance3D nodes and particle meshes checked for null/zero-surface data.
- 90-frame headless runtime: PASS.
- 3D siren initialization: PASS.
- Audio/resource shutdown: PASS after stopping audio players, clearing stream references and waiting for deferred deletion.
- Dummy-renderer diagnostics: repeated `ERROR: Parameter "m" is null.` from Godot 4.3 `mesh_get_surface_count`; the explicit mesh-integrity scan passes. These specific diagnostics are surfaced as a warning; other script errors and resource leaks fail CI.
- First APK export attempt: FAIL because the workflow did not restore the Android export templates and editor signing settings preinstalled in the CI image.
- Corrective change: workflow now copies those templates and settings into the workflow user's HOME before import/export.
- Corrected Android APK export: PENDING latest GitHub Actions run.
- Physical-device install/runtime: NOT RUN.
- AAB export: NOT RUN.

## Release gate
Do not mark Stage 18.1 complete, merge PR #8, or distribute an APK until the corrected CI run passes, a non-empty APK artifact is uploaded and the artifact is checked. Physical-device testing remains separate.
