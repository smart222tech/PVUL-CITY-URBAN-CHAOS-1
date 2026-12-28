# Changelog

## Build 001 — 2026-12-27
- Created Godot 4 project foundation and main scene.
- Added procedural downtown city block layout and collision geometry.
- Added player movement, camera follow and mobile touch controls.
- Added ten drivable cars with arcade driving physics and enter/exit.
- Added wandering pedestrian NPCs.
- Added first telephone-booth mission and package delivery reward.
- Added HUD, pause control, project documentation and Android CI workflow.


## Stage 13 — 2026-12-28
- Added intro Trap Beat playback.
- Added separate automatic-fire clips; retained the existing gunshot asset for pistol/shotgun.
- Added car, bus, motorcycle and tank engine loops.
- Added impact audio for collisions, grenade blasts and vehicle destruction.
- Added a drivable bus for in-game audio testing.
- Verified Android debug APK export with Godot 4.3.


## Stage 14 — 2026-12-28
- Replaced player and pedestrian block figures with articulated humanoid models and walk-cycle animation.
- Added filmic tonemapping, subtle glow, distance fog and improved material response.
- Replaced square impact flashes with sparks; vehicle destruction now uses a fireball, smoke, sparks and animated debris.
- Tank destroys nearby vehicles on contact, ignores their collision bodies and remains immune to vehicle damage.
- Widened the base exit and placed a vehicle in the tank test lane.
- Intro music stops when the start-screen overlay closes.
- Verified Android debug APK export with Godot 4.3.
