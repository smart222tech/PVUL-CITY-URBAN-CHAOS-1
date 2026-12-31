# PVUL CITY — Urban Chaos: project context

Open-city Android game inspired by GTA 2, with its own PVUL identity (no third-party maps, music or
assets without a licence). Godot 4.3 + GDScript. Credit: "vibe-coded by PVUL".

Sources: owner's chat summary of 2026-12-31. Items marked [verified] were checked that day against
the repo at `687a75f`, Stage 17 and release `ci-build-140`. Everything else is from the summary.

## Working rules (from the owner)
- Talk to the owner in Russian. Code, comments, docs and commit messages in English.
- Work stage by stage; the owner tests every stage on a phone.
- Stage archives are named `PVUL_City_StageNN.zip`.
- If the owner must edit a file by hand, give the full file, not fragments.
- Do not restart from scratch or remove working mechanics. No temporary stubs in place of mechanics.
- Never claim an unverified build or test passed. Never invent APK/AAB links.
- Stage report: stage and build number; improvements; fixes; changed files; tests; build status;
  APK and AAB; what to check on the phone; next stage.
- Only one assistant should change the repo at a time.

## Where the code is [verified]
- The current game is inside `PVUL_City_Stage17.zip`. Loose `.gd` files in the repo root are old
  Build 001 code and are not built.
- CI (`.github/workflows/android.yml`) runs on push to `main`: takes the highest-numbered
  `PVUL_City_Stage*.zip`, overwrites its `export_presets.cfg` with the root one, exports debug APK
  and AAB, and publishes release `ci-build-<run>`. Presets must therefore be changed in the root file.
- Package is `com.pvul.cityurbanchaos`; the archive's own preset says `com.pvul.city`, so builds
  with the two ids install as separate apps.
- `tools/build_stage13.py` and `build_stage14.py` are old patch scripts, unused by CI.
- README, status and build-report docs lag behind (they stop at Stage 14 or earlier).

Stage 17 files: `main.gd` (city, player, input, camera, entering vehicles), `life.gd` (traffic,
pedestrians, police), `fx.gd` (audio, damage, explosions, flips), `money.gd` (money, missions,
weapons), `extra.gd` (two-wheelers, helicopter, tank, intro), `hud.gd` (minimap, route,
arrest/death), `ui.gd` (menus, EN/DE/RU), `car_model.gd` (sedan), `fleet_model.gd` +
`assets/cars/fleet.json` (other vehicles). The scene is built almost entirely from code.

## Stage history
- 1-3: city, driving, touch controls, pedestrians, traffic, day/night, police.
- 4-6: gas/brake, damage effects, bus, truck, rear camera, languages, icon.
- 7-9: money, missions, weapon shop, two-wheelers, helicopter, tank, minimap, 3 camera views,
  arrest/death, map-edge wall.
- 10-12: flips, shotgun, grenades with trajectory, vehicle mass and handling profiles.
- 13-14: bundled MP3 audio, humanoid models, lighting (made by another assistant).
- 15-17: louder engines, real collision sizes, breakable props, vehicles from the owner's sheets.

## Known issues
- Vehicle models: stretched fronts, crude tank, wheels do not turn.
- No real motorcycle mounting or jump-off animation; bus door is misplaced.
- Police never leave their cars or shoot. Wanted level is capped at 3 [verified].
- Small city; no rivers, bridges or weather; few settings.
- Tank, impacts and physics of recent stages are not confirmed on a phone.
- Rights to the owner's reference images must be confirmed before public release.
- NOT a bug [verified]: `fleet.json` is present in the `ci-build-140` APK despite the empty
  `include_filter`.
- Headless runs print `Parameter "m" is null` from Godot's dummy renderer
  (`mesh_get_surface_count`) thousands of times. No script errors were seen in Stage 17 [verified].

## Unfinished Stage 18
- Another chat's Stage 18 (sprite atlases, `actor.gd`, `world18.gd`, `sprite_data.gd`,
  `vehicle_data.gd`, new `fleet_model.gd`, buildings, fire engine, intro clip) exists only in that
  chat's temporary environment. It is not in this repo.
- PR #8 (open draft, branch `stage-18-asset-structure`) is separate work: traffic respawn, 3D siren,
  closed vehicle undersides, reference images, audio. Its workflow applies `stage18_1_overlay/` and
  `stage18_2_overlay/`; the workflow on `main` does not. Both sides changed the workflow, so do not
  merge blindly.

## Plan
1. Finish Stage 18: integrate assets, check screenshots, build APK and AAB.
2. World rework: endless traffic respawn; 6 wanted levels with APCs and enemy tanks; police on foot
   that shoot; distance-based sirens; bigger city; icons instead of Russian signs; safe respawn;
   varied arrest and death scenes; animations.
3. Motorcycle animations, bus door, graphics, rivers, bridges, weather, settings.

## Owner's feature wishes
- Camera: third person, first person and top view, on foot and in vehicles; map turns with the
  vehicle; closer camera that zooms out smoothly with speed; third person when armed.
- Vehicles: enter any vehicle from any side, button only when near, smooth door animation. Cars, bus,
  truck, helicopter, motorcycle, scooter, bicycle, tank at a military base, police, ambulance, taxi,
  fire engine, each with its own physics, weight and handling.
- Physics: nothing passes through anything; bounces, flips with a button to right the vehicle,
  damage, explosions, dust, skid marks, smoke; poles and traffic lights can be knocked down.
- Motorcycle: leg-over mount, engine start, jump off while moving, damage to its own parts.
- Pedestrians: thrown by impacts, scream, others flee.
- Police: no reaction to the very first shot; ram and shoot; arrest screen with slow camera
  approach; respawn at the station, or at the hospital after death.
- Weapons that behave differently; grenade range depends on hold time, with visible trajectory.
- Money: drops from people hit, limited ATM refilled by missions, missions, weapon shop.
- Navigation: minimap top left, zoom with speed, route drawn on the road.
- City: larger, varied buildings, shops, petrol stations, rivers, bridges, driveways, weather,
  visible wall at the map edge.
- Audio: engine louder than the rest; distinct engines and impacts.
- UI: EN (default), DE, RU; more settings, reachable from pause; prominent buttons; own icon and
  animated intro without the Godot logo.
- Critical: smoother, better graphics and animation.

## Links
- Repo: https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1
- PR #8: https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/pull/8
- Audio: https://github.com/smart222tech/PVUL-GAME-audio-ASSETS
- Gunshot (CC0 1.0): https://sfxmint.com/sounds/impact-gunshot-08
