# Build Report — Build 001

## 1. Build number
001

## 2. Implemented features
- Playable top-down character
- Smooth camera follow with world bounds
- Procedural city grid and building collision
- Ten drivable vehicles
- Arcade acceleration, braking and steering
- Vehicle enter/exit
- Twenty-six wandering pedestrians
- Telephone booth mission and package collection reward
- HUD, pause and touch controls

## 3. Created files
See README.md project structure.

## 4. Architecture
Small modular GDScript components: PlayerCharacter, VehicleCar, CityPedestrian and world controller. Content is created procedurally for the first build.

## 5. Test results
- File and project structure: checked.
- Godot parser/import: NOT RUN (Godot executable unavailable).
- Runtime gameplay: NOT RUN.
- Android APK/AAB export: NOT RUN.

## 6. Known issues
- Build 001 is a foundation, not a complete open-world game.
- Pedestrian navigation is basic wandering, not a city-wide pathfinding system.
- Mission completion currently uses proximity to the package marker.
- No persistence, combat, police or faction systems yet.

## 7. Build status
Source project packaged. APK/AAB not generated or claimed.

## 8. Next cycle
Build 002: vehicle tuning, road graph, lane-following traffic, traffic lights and improved pedestrian navigation.


## Stage 13 — 2026-12-28

- Source: `PVUL_City_Stage12.zip` plus the shared `PVUL-GAME-audio-ASSETS` repository.
- Version metadata: `0.13.0` / Android version code `13` where supported by the export preset.
- Audio: intro Trap Beat, automatic fire, existing gunshot, car/bus/motorcycle/tank engines, cinematic impact.
- Gameplay: added a drivable bus; impact sound is routed to collision, grenade blast and vehicle destruction events.
- Validation: asset-copy validation passed; Godot headless import passed; editor parse check passed; headless runtime smoke test passed; Android debug APK export passed.
- Artifact: `pvul-city-stage13-apk` (54,186,779 bytes), `pvul-city-stage13-source`.
- CI run: https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52362155280


## Stage 14 — 2026-12-28

- Version: 0.14.0 / Android version code 14.
- Audio behavior: start-screen music is stopped and freed when the intro overlay closes; Stage 13 gameplay audio is preserved.
- Characters: player and 40 pedestrians use articulated capsule/sphere humanoid meshes with procedural arm/leg gait animation.
- Rendering: filmic tonemapping, subtle glow, distance fog, improved lighting and material roughness.
- Impacts: collision sparks; vehicle destruction uses layered fireball, smoke, sparks and animated debris pieces.
- Tank: widened base exit, added a test vehicle in the lane, tank ram destroys vehicles and preserves tank health/momentum.
- Validation: Stage 13 audio baseline generation passed; Stage 14 patch script passed; Godot headless import passed; editor parse check passed; headless runtime smoke test passed; Android debug APK export passed.
- Artifact: `pvul-city-stage14-apk` (54,194,954 bytes); source artifact `pvul-city-stage14-source`.
- CI run: https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52366814429


## Stage 14.2 — 2026-12-28
- Version: 0.14.2 / Android version code 16.
- Root cause: generated `life.gd` inferred a pedestrian model type that Godot could not resolve.
- Fix: declared the generated pedestrian model explicitly as `Node3D`.
- Validation: strict CI import, editor parse, headless runtime and Android debug export passed.
- Artifact: `pvul-city-stage14-2-apk`; CI run https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52388565989


## Stage 15 — 2026-12-28
- Version: 0.15.0 / Android version code 17.
- Road control: deterministic 18-second NS/EW traffic-light cycle.
- Signal states: green, yellow and red, synchronized by a road-direction phase.
- Traffic behavior: ambient vehicles stop at intersection stop lines for red or amber signals.
- HUD: live NS/EW signal state appended to the wanted-status line.
- Validation: Stage 15 source regression test passed; Godot CI import, parse, runtime and APK export pending.
