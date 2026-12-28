# Development Status

- Project: PVUL CITY — Urban Chaos
- Current build: 001
- Engine: Godot 4.x / GDScript
- Target: Android landscape
- Status: Source project created; runtime and Android export require validation in Godot 4.x environment.

## Implemented
Player movement, camera, procedural city, collision, ten drivable cars, touch buttons, pedestrian wandering, one collectible delivery mission, HUD and pause.

## Not yet implemented
Police AI, combat, gang systems, persistent save slots, audio, advanced traffic, full mission chains and multiple districts.

## Validation
Static project structure and required files checked. Godot executable is not installed in the current build environment, so engine import, runtime playtest and APK export have not been verified here.


## Current Build — Stage 13 (0.13.0)
Status: implemented and Android APK export verified.

- Shared audio assets are copied into the Godot project and bundled locally.
- Godot headless import, editor parse check and short runtime smoke test passed.
- Android debug APK export passed.
- A drivable bus was added to exercise the bus engine track.

Build artifacts: https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52362155280


## Current Build — Stage 14 (0.14.0)
Status: implemented and Android APK export verified in GitHub Actions.

- Intro music stops when the title overlay closes.
- Player and pedestrians use articulated procedural humanoid models and walk cycles.
- Filmic lighting, restrained glow and distance fog are enabled.
- Impacts use particle sparks; vehicle destruction uses a fireball, smoke, sparks and flying debris.
- Tank ram destroys nearby vehicles and the tank is immune to vehicle damage.
- Godot headless import, editor parse, runtime smoke test and Android export passed.

Build: https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52366814429


## Current Build — Stage 14.2 (0.14.2)
Status: startup hotfix implemented and Android APK export verified.

- Explicit `Node3D` pedestrian model type prevents startup type-inference failure.
- CI rejects GDScript parse, load and runtime startup errors.
- Build run: https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52388565989


## Current Build — Stage 15 (0.15.0 / Android code 17)
Status: implementation complete; pending CI and artifact validation.

- 18-second synchronized NS/EW traffic-light cycle.
- Green, yellow and red signals with stop-line behavior.
- Live signal-state HUD readout.
- Source regression test for metadata and signal patch markers.
- Android APK verification remains dependent on successful Stage 15 CI export.
