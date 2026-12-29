# Build Report

## Stage 18.1 — 2026-12-29

### 1. Version
- App version: 0.18.1
- Android version code: 18
- Source baseline: `PVUL_City_Stage17.zip`

### 2. Implemented
- Delayed ambient traffic respawn after destroyed vehicles.
- Proximity-based positional 3D police siren.
- Dark underbody/chassis geometry for generated fleet and sedan models.
- Eight owner-provided visual references copied into the Godot project overlay.
- Asset catalog and rights register.

### 3. Validation
- Godot import: PASS.
- Stage 18.1 smoke test: PASS.
- Traffic respawn test: PASS.
- Mesh integrity scan: 2,098 MeshInstance3D nodes checked; particle meshes checked for null/zero surfaces.
- 90-frame headless runtime: PASS.
- 3D siren initialization: PASS.
- Audio/resource shutdown: PASS after stopping streams, clearing player references and waiting for deferred deletion.
- Android APK export: PENDING. First attempt failed because the updated workflow omitted the Godot CI image's preinstalled Android export templates and editor signing settings. The workflow has been corrected to restore both before export.
- Physical device test: NOT RUN.
- AAB export: NOT RUN.

### 4. Known diagnostics
Godot 4.3 headless dummy rendering emits repeated `ERROR: Parameter "m" is null.` from `mesh_get_surface_count`. The test independently scans all generated meshes and particles. These specific dummy-renderer diagnostics are treated as warnings only after the integrity scan passes. Other script errors and resource leaks remain fatal.

### 5. Asset integration status
All eight owner-provided references are copied into `stage18_1_overlay/assets/` and are copied into the extracted Godot project by CI. The Android preset exports all resources. The references are packaged source material; they are not yet individually cropped into production textures, models or animation frames. See `stage18_1_overlay/ASSET_CATALOG.md`.

Rights/licensing are not verified. Do not publish the source sheets in a public release until redistribution rights are confirmed.

### 6. Artifacts
No successful Stage 18.1 APK artifact is claimed yet. The corrected GitHub Actions run must pass and the artifact must be checked before release.

### 7. Next stage
Stage 18.2: six wanted levels, escalating police response, APC/heavy units, tactical police dismount and shooting, player evasion, and distinct capture/death/respawn states. Stage 18.3: convert the reference sheets into game-ready assets.
