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
- Mesh integrity scan: 2,096 MeshInstance3D nodes checked; particle meshes checked for null/zero surfaces.
- 90-frame headless runtime: PASS.
- 3D siren initialization: PASS.
- Audio/resource shutdown: PASS after stopping all SceneTree audio players, clearing stream references and allowing playback handles to release.
- Android APK export: PASS in GitHub Actions run #52560479718.
- APK content verification: PASS; seven JPGs imported as Godot textures and the GIF included as a raw file.
- Physical device test: NOT RUN.
- AAB export: NOT RUN.

### 4. Known diagnostics
Godot 4.3 headless dummy rendering emits repeated `ERROR: Parameter "m" is null.` from `mesh_get_surface_count`. The test independently scans all generated meshes and particles. These specific dummy-renderer diagnostics are treated as warnings only after the integrity scan passes. Other script errors and resource leaks remain fatal.

### 5. Asset integration status
All eight owner-provided references are copied into `stage18_1_overlay/assets/` and are copied into the extracted Godot project by CI. Seven JPGs are imported as Godot textures and the GIF is included as a raw source file. They are not yet individually cropped into production models or animation frames. APK post-export verification passed for all eight files. See `stage18_1_overlay/ASSET_CATALOG.md`.

Rights/licensing are not verified. Do not publish the source sheets in a public release until redistribution rights are confirmed.

### 6. Artifacts
- CI run: https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52560479718
- Artifact ZIP: 63,534,019 bytes.
- APK: 64,068,117 bytes.
- SHA-256: `a5add02af41cf4bcc285eb89b4e1c4dccb176db38b95aa597e09c8d82223c313`.
- [Download APK artifact](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52560479718/artifacts/18159674108).
- Physical-device install/runtime test remains outstanding.

### 7. Next stage
Stage 18.2: six wanted levels, escalating police response, APC/heavy units, tactical police dismount and shooting, player evasion, and distinct capture/death/respawn states. Stage 18.3: convert the reference sheets into game-ready assets.


## Stage 18.2 — 2026-12-29

### 1. Version
- App version: 0.18.2
- Android version code: 19
- Source baseline: `PVUL_City_Stage17.zip` + Stage 18.1 and Stage 18.2 overlays

### 2. Implemented
- Replaced the procedural door tick with the SFXMint CC0 door open/close sample.
- Added a positional gravel sound layer to vehicle impact events.
- Preserved the existing engine loops, weapon sounds, cinematic impact, intro music and proximity police siren.
- Added `stage18_2_overlay/ASSET_CATALOG.md` and an expanded rights register.

### 3. Validation
- CC0 sample downloads and MP3 type checks: PASS.
- Godot 4.3 import: PASS.
- Stage 18.1 runtime smoke test: PASS.
- Stage 18.2 audio import smoke test: PASS.
- Android debug APK export: PASS.
- GitHub Actions run: [#52561972358](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52561972358).
- Artifact: [pvul-city-stage18.2-apk](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52561972358/artifacts/18161237597).
- Physical device test: NOT RUN.
- AAB export: NOT RUN.

### 4. Rights status
The two new SFXMint samples are from a dataset declaring CC0-1.0. Existing Stage 17 audio files without explicit source/license records and the eight owner-supplied Stage 18.1 visual references remain subject to rights verification. See `stage18_2_overlay/ASSET_LICENSES.md`.
