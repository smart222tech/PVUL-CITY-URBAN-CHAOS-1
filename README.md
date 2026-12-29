# PVUL CITY — Urban Chaos

**Developer:** PVUL · **Credit:** Vibe-coded by PVUL  
**Engine:** Godot 4.3 · **Target:** Android landscape

## Current Development — Stage 18.2 (APK build verified)

The current source baseline is `PVUL_City_Stage17.zip`. GitHub Actions extracts that archive into a unique temporary workspace, then applies the tracked Stage 18.1 and Stage 18.2 overlays.

Stage 18.1 adds:
- Delayed ambient-traffic respawn after vehicles are destroyed.
- A positional 3D police siren that is audible only near active patrol vehicles and attenuates with distance.
- Dark chassis/underbody geometry for generated fleet vehicles and the sedan, addressing hollow undersides when vehicles flip.
- Android version metadata 0.18.1 / version code 18.

Stage 18.2 adds two SFXMint CC0-1.0 offline vehicle sounds: a real door open/close recording and a positional gravel-impact layer. Existing vehicle engine loops, weapon audio, impact sounds and police siren are preserved. The eight Stage 18.1 owner-supplied reference files remain reference material. See the [visual asset catalog](stage18_1_overlay/ASSET_CATALOG.md), [Stage 18.2 audio catalog](stage18_2_overlay/ASSET_CATALOG.md) and [complete asset rights register](stage18_2_overlay/ASSET_LICENSES.md). The multi-view sheets are packaged as source material, not treated as finished runtime models or animation frames.

**Validation status:** Godot 4.3 import, Stage 18.1 runtime smoke test, Stage 18.2 audio import smoke test and Android debug APK export passed in [GitHub Actions run #52561972358](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52561972358). [Download the Stage 18.2 APK artifact](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52561972358/artifacts/18161237597). The previous Stage 18.1 build verified all eight reference files inside the APK (seven JPGs imported as Godot textures and one raw GIF); that APK was 64,068,117 bytes, SHA-256 `a5add02af41cf4bcc285eb89b4e1c4dccb176db38b95aa597e09c8d82223c313` ([Stage 18.1 artifact](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52560479718/artifacts/18159674108)). Physical-device testing and AAB export are still pending.

## Build 001 features

- Procedurally drawn urban grid with 16 building blocks, roads, sidewalks and collision boundaries.
- Player walking with acceleration, keyboard controls and on-screen Android directional controls.
- Smooth camera follow and camera bounds.
- Ten drivable vehicles with distinct colors, names and top speeds.
- Vehicle enter/exit interaction, arcade acceleration, braking, steering and collision response.
- Twenty-six autonomous pedestrians with simple wandering and obstacle response.
- Downtown telephone booth mission: accept the Street Errand, reach the marked package, collect a $1,500 reward.
- HUD with money, health, armor, current vehicle, wanted indicator and mission status.
- Pause control and Android landscape layout.

## Requirements

- Godot **4.3 or newer** (4.x recommended).
- Android export templates matching the installed Godot version for local Android export.
- JDK 17 and Android SDK for Android export.

## Run locally

1. Install Godot 4.x.
2. Import `project.godot`.
3. Press **F6/F5** or run the project.
4. Desktop: WASD / arrow keys to move and drive; E to interact; Esc to pause.
5. Mobile: use the on-screen controls. Tap **ENTER / ACTION** near a car or the downtown phone booth.

## Android export

The project includes `export_presets.cfg` and a GitHub Actions workflow. Configure Godot Android export templates and Android SDK/JDK for local Android export. CI produces a debug APK only after import, runtime diagnostics and export all pass. AAB export is not yet part of the current Stage 18.1 workflow.

## Known Build 001 limitations

This is the first playable foundation, not a finished GTA-scale game. Police pursuit, combat, full faction reputation, full mission chains, save slots, detailed vehicle damage, traffic lane AI, audio, detailed assets and additional districts are planned for later builds. Pedestrian AI is intentionally lightweight. Some world elements are procedural vector art rather than final production assets.

## Controls

| Action | Desktop | Touch |
|---|---|---|
| Move | WASD / arrows | Direction pad |
| Enter / exit vehicle | E | ENTER / ACTION |
| Accept phone mission | E near phone | ENTER / ACTION |
| Drive | WASD / arrows | GAS / BRAKE / TURN |
| Pause | Esc | II |

## Project structure

```text
pvul_city/
├── .github/workflows/android.yml
├── assets/
├── scenes/main.tscn
├── scripts/player.gd
├── scripts/vehicle.gd
├── scripts/pedestrian.gd
├── scripts/world.gd
├── tests/smoke_test.gd
├── project.godot
├── export_presets.cfg
├── README.md
├── CHANGELOG.md
├── ROADMAP.md
├── DEVELOPMENT_STATUS.md
└── BUILD_REPORT.md
```

## Historical milestones

### Stage 13 — Audio Integration
Stage 13 added bundled intro music, weapon audio, vehicle engine loops, impact sounds and a drivable bus. The original Stage 13 CI build is retained in [GitHub Actions](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52362155280).

### Stage 14 — Visual & Physics Polish
Stage 14 added articulated procedural characters, filmic lighting, particle collision feedback, layered explosions and tank ram-through behavior. The original Stage 14 CI build is retained in [GitHub Actions](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52366814429).
