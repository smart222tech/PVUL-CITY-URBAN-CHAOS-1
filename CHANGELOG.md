# Changelog

## Stage 18.1 — 2026-12-29 (PR #8; Android validation pending)
- Added delayed ambient traffic respawn after vehicle destruction, maintaining the target population.
- Added positional 3D police siren audio, active only while a patrol vehicle is nearby and attenuated by distance.
- Added dark underbody/chassis geometry to generated fleet and sedan models to close hollow undersides when flipped.
- Set Android version to 0.18.1 / version code 18.
- Added all eight owner-supplied visual references to the project overlay and asset catalog: vehicles, animated fleet reference, character/animal animation sheets, character turnarounds, service buildings and role references.
- Added an asset-rights register; licensing remains unverified and is a public-release gate.
- Fixed smoke-test shutdown to stop audio streams, free the test world and wait for deferred deletion. The Stage 18.1 runtime smoke test passed.
- Restored the CI image's preinstalled Godot Android export templates and editor signing settings after the first export attempt failed because those settings were not copied into the workflow user's HOME.
- No successful Stage 18.1 APK is claimed until the corrected CI run completes. No physical-device test is claimed.

## Stage 14 — 2026-12-28
- Replaced player and pedestrian block figures with articulated humanoid models and walk-cycle animation.
- Added filmic tonemapping, subtle glow, distance fog and improved material response.
- Replaced square impact flashes with sparks; vehicle destruction now uses a fireball, smoke, sparks and animated debris.
- Tank destroys nearby vehicles on contact, ignores their collision bodies and remains immune to vehicle damage.
- Widened the base exit and placed a vehicle in the tank test lane.
- Intro music stops when the start-screen overlay closes.
- Verified Android debug APK export with Godot 4.3.

## Stage 13 — 2026-12-28
- Added intro Trap Beat playback.
- Added separate automatic-fire clips; retained the existing gunshot asset for pistol/shotgun.
- Added car, bus, motorcycle and tank engine loops.
- Added impact audio for collisions, grenade blasts and vehicle destruction.
- Added a drivable bus for in-game audio testing.
- Verified Android debug APK export with Godot 4.3.

## Build 001 — 2026-12-27
- Created Godot 4 project foundation and main scene.
- Added procedural downtown city block layout and collision geometry.
- Added player movement, camera follow and mobile touch controls.
- Added ten drivable cars with arcade driving physics and enter/exit.
- Added wandering pedestrian NPCs.
- Added first telephone-booth mission and package delivery reward.
- Added HUD, pause control, project documentation and Android CI workflow.
