# PVUL CITY — Urban Chaos

**Build 001 — Playable City Foundation**  
Developer: PVUL · Credit: Vibe-coded by PVUL

An original top-down urban sandbox prototype built with Godot 4 and GDScript. It takes inspiration from the broad genre conventions of classic top-down open-world driving games while using original procedural visuals, names and gameplay content.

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

The project includes `export_presets.cfg` and a GitHub Actions workflow. Configure Godot Android export templates and Android SDK/JDK in the workflow environment. The workflow produces an APK artifact when the export preset and templates are available. AAB export is included as a separate optional job step and requires release signing configuration.

## Known Build 001 limitations

This is the first playable foundation, not a finished GTA-scale game. Police pursuit, combat, full faction reputation, full mission chains, save slots, audio, detailed vehicle damage, traffic lane AI, and additional districts are planned for later builds. Pedestrian AI is intentionally lightweight. Some world elements are procedural vector art rather than final production assets.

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


## Current Release — Stage 13: Audio Integration

Stage 13 is the current verified Android build. It adds the bundled PVUL City intro track, separate automatic-fire clips, local engine audio for car/bus/motorcycle/tank, impact audio for collisions and explosion events, and a drivable bus. All audio is packaged locally in the APK; runtime streaming is not required.

Android APK and source archive: [GitHub Actions Stage 13 build](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52362155280).


## Current Release — Stage 14: Visual & Physics Polish

Stage 14 builds on the verified Stage 13 audio release. It adds articulated procedural player/pedestrian models with walk-cycle animation, filmic lighting with subtle glow and distance fog, particle-based collision sparks, layered vehicle explosions with smoke and flying debris, and tank armour/ram-through behavior with a widened test gate. The intro music now stops when the start-screen overlay closes.

Android APK and source artifacts: [GitHub Actions Stage 14 build](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52366814429).


## Stage 15: Traffic Lights & Road Control

Stage 15 adds an 18-second synchronized north/south and east/west traffic-light cycle to the living-city road grid. Green, yellow and red states are visible on intersection signals, and ambient traffic stops at approach lines for red or amber phases. The HUD shows the live NS/EW signal status.

The Stage 15 build pipeline patches the Stage 12 source baseline, reapplies Stage 13 audio and Stage 14 visual fixes, runs a source regression test, and exports the Android APK with app version `0.15.0` and Android version code `17`.
