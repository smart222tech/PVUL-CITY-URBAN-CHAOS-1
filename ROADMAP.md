# Roadmap

## Build 001 — City Foundation (current)
- [x] Playable character and camera
- [x] Procedural city block and collision
- [x] Ten drivable vehicles
- [x] Touch controls and HUD
- [x] Basic pedestrians
- [x] First mission loop and reward
- [ ] Verified Android APK (requires Godot export environment)

## Build 002 — Vehicle & Traffic
- [ ] Vehicle handling profiles, damage states and repair
- [ ] Road graph, lane following and traffic lights
- [ ] Improved pedestrian navigation and crowd avoidance

## Build 003 — Police & Wanted
- [ ] Wanted heat and detection
- [ ] Police patrol, pursuit, search and roadblocks
- [ ] Arrest and respawn loop

## Build 004 — Combat & Pickups
- [ ] Weapons, aiming, ammunition and damage
- [ ] Health, armor and pickup system

## Build 005 — Gangs & Missions
- [ ] Three original factions and territories
- [ ] Independent faction reputation
- [ ] Mission framework, phone missions and objective chains

## Build 006 — World & Progression
- [ ] Additional districts
- [ ] Full map, garages, shops and side activities
- [ ] Save/load and progression

## Build 007 — Polish
- [ ] Audio and original radio stations
- [ ] Improved assets, lighting and weather
- [ ] Localization: English, German, Russian, Ukrainian
- [ ] Performance profiling and device QA


## Stage 13 — Completed
- [x] Start-screen music bundled and connected to the existing intro sequence.
- [x] Weapon audio routing for pistol/shotgun and automatic fire.
- [x] Vehicle engine loops for car, bus, motorcycle and tank.
- [x] Impact sound routing for collisions and explosion events.
- [x] Android APK exported and verified in CI.


## Stage 14 — Completed
- [x] Articulated player and pedestrian models with procedural walk-cycle animation.
- [x] Improved lighting, filmic tonemapping, subtle glow and distance fog.
- [x] Particle collision feedback and layered explosions with smoke and flying debris.
- [x] Tank ram-through behavior, vehicle destruction and armour immunity.
- [x] Start-screen music stops at gameplay transition.
- [x] Godot import, parse, headless runtime and Android APK export verified.


## Stage 14.2 — Completed
- [x] Fixed the pedestrian model type-inference startup failure.
- [x] Added strict CI parse/load/runtime failure checks.
- [x] Android APK export and artifact upload verified.


## Stage 15 — Completed
- [x] Added a deterministic 18-second NS/EW traffic-light cycle.
- [x] Added green, yellow and red signal states.
- [x] Added red/amber stop-line behavior for road traffic.
- [x] Added live NS/EW signal status to the HUD.
- [ ] Verified Android APK (requires Stage 15 CI export).
