# Changelog

## Stage 18.1 — 2026-12-29 (PR #8; Android APK build verified)
- Added delayed ambient traffic respawn after vehicle destruction, maintaining the target population.
- Added positional 3D police siren audio, active only while a patrol vehicle is nearby and attenuated by distance.
- Added dark underbody/chassis geometry to generated fleet and sedan models to close hollow undersides when flipped.
- Set Android version to 0.18.1 / version code 18.
- Added all eight owner-supplied visual references to the project overlay and asset catalog: vehicles, animated fleet reference, character/animal animation sheets, character turnarounds, service buildings and role references.
- Added an asset-rights register; licensing remains unverified and is a public-release gate.
- Fixed smoke-test shutdown to stop all SceneTree audio players, release MP3 playback and wait for deferred deletion.
- Restored the CI image's preinstalled Godot Android export templates and editor signing settings.
- Godot import, runtime smoke test, Android debug APK export and APK asset verification passed in [Actions run #52560479718](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52560479718).
- Verified all eight reference files inside the APK: seven JPGs imported as Godot textures and the GIF retained as a raw file.
- APK size: 64,068,117 bytes; SHA-256: `a5add02af41cf4bcc285eb89b4e1c4dccb176db38b95aa597e09c8d82223c313`.
- Artifact: [pvul-city-stage18.1-apk](https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52560479718/artifacts/18159674108). Physical-device testing and AAB export remain pending.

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
