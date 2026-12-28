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
