#!/usr/bin/env python3
"""Build PVUL City Stage 13 with locally bundled audio assets."""
from __future__ import annotations

import argparse
import re
import shutil
import zipfile
from pathlib import Path


def replace_once(path: Path, old: str, new: str) -> None:
            '\tengine.pitch_scale = (0.8 + s / 14.0) * (clamp(1.35 - m.profile(car)[0] * 0.12, 0.45, 1.35) if car else 1.0)\n',
    count = text.count(old)
    if count != 1:
        raise RuntimeError(f"{path}: expected one occurrence, found {count}: {old[:90]!r}")
    path.write_text(text.replace(old, new, 1), encoding="utf-8")


def copy_asset(asset_root: Path, project: Path, source: str, target: str) -> None:
    src = asset_root / source
    dst = project / target
    if not src.is_file():
        raise FileNotFoundError(f"Missing shared audio asset: {src}")
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dst)


def patch_fx(project: Path) -> None:
    fx = project / "fx.gd"
    replace_once(
        fx,
        "var gun: AudioStreamPlayer3D\n",
        "var gun: AudioStreamPlayer3D\n"
        "var auto_gun_a: AudioStreamPlayer3D\n"
        "var auto_gun_b: AudioStreamPlayer3D\n"
        "var impact: AudioStreamPlayer3D\n"
        "var vehicle_engines: Dictionary = {}\n",
    )
    old = (
        '\tgun = AudioStreamPlayer3D.new()\n'
        '\tgun.stream = load("res://assets/audio/weapons/impact_gunshot_08.mp3")\n'
        '\tgun.max_polyphony = 8\n'
        '\tgun.unit_size = 30.0\n'
        '\tm.add_child.call_deferred(gun)\n'
    )
    new = (
        '\tgun = make_3d_player("res://assets/audio/weapons/impact_gunshot_08.mp3", -7.0, 8)\n'
        '\tauto_gun_a = make_3d_player("res://assets/audio/weapons/automatic_01.mp3", -8.0, 12)\n'
        '\tauto_gun_b = make_3d_player("res://assets/audio/weapons/automatic_04.mp3", -8.0, 12)\n'
        '\timpact = make_3d_player("res://assets/audio/impacts/cinematic_impact_hit.mp3", -12.0, 6)\n'
        '\tvehicle_engines = {\n'
        '\t\t"car": make_loop("res://assets/audio/vehicles/car_engine.mp3", -13.0),\n'
        '\t\t"bus": make_loop("res://assets/audio/vehicles/bus_engine.mp3", -13.0),\n'
        '\t\t"motorcycle": make_loop("res://assets/audio/vehicles/motorcycle_engine.mp3", -12.0),\n'
        '\t\t"tank": make_loop("res://assets/audio/vehicles/tank_engine.mp3", -12.0)\n'
        '\t}\n'
    )
    replace_once(fx, old, new)
    helper = (
        'func make_3d_player(path: String, db: float, polyphony: int) -> AudioStreamPlayer3D:\n'
        '\tvar p := AudioStreamPlayer3D.new()\n'
        '\tp.stream = load(path)\n'
        '\tp.volume_db = db\n'
        '\tp.max_polyphony = polyphony\n'
        '\tp.unit_size = 30.0\n'
        '\tm.add_child.call_deferred(p)\n'
        '\treturn p\n'
        '\n'
        'func make_loop(path: String, db: float) -> AudioStreamPlayer:\n'
        '\tvar stream := load(path) as AudioStreamMP3\n'
        '\tif stream == null:\n'
        '\t\tpush_error("Unable to load vehicle engine stream: " + path)\n'
        '\tvar p := AudioStreamPlayer.new()\n'
        '\tif stream:\n'
        '\t\tstream.loop = true\n'
        '\t\tp.stream = stream\n'
        '\tp.volume_db = db\n'
        '\tadd_child(p)\n'
        '\treturn p\n'
        '\n'
    )
    replace_once(fx, "func sound(wave: Callable, length: float, loop: bool, db: float) -> AudioStreamPlayer:\n", helper +
                 "func sound(wave: Callable, length: float, loop: bool, db: float) -> AudioStreamPlayer:\n")
    replace_once(
        fx,
        'func play_gunshot(position: Vector3, pitch := 1.0):\n'
        '\tgun.position = position\n'
        '\tgun.pitch_scale = pitch\n'
        '\tgun.play()\n',
        'func play_gunshot(position: Vector3, pitch := 1.0, weapon: String = "pistol"):\n'
        '\tif weapon == "smg":\n'
        '\t\tvar player: AudioStreamPlayer3D = auto_gun_a if randf() < 0.5 else auto_gun_b\n'
        '\t\tplayer.position = position\n'
        '\t\tplayer.pitch_scale = pitch\n'
        '\t\tplayer.play()\n'
        '\telse:\n'
        '\t\tgun.position = position\n'
        '\t\tgun.pitch_scale = pitch\n'
        '\t\tgun.play()\n'
        '\n'
        'func play_impact(position: Vector3, pitch: float = 1.0):\n'
        '\timpact.position = position\n'
        '\timpact.pitch_scale = pitch\n'
        '\timpact.play()\n'
        '\tcrash.pitch_scale = pitch\n'
        '\tcrash.play()\n'
    )
    replace_once(
        fx,
        '\tloop(engine, car != null)\n'
        '\tloop(skid, braking)\n'
        '\tengine.pitch_scale = 0.8 + s / 14.0\n',
        '\tvar engine_kind := "car"\n'
        '\tif car:\n'
        '\t\tvar kind := str(car.get_meta("kind", "car"))\n'
        '\t\tif kind == "moto":\n'
        '\t\t\tengine_kind = "motorcycle"\n'
        '\t\telif kind == "tank":\n'
        '\t\t\tengine_kind = "tank"\n'
        '\t\telif kind == "bus":\n'
        '\t\t\tengine_kind = "bus"\n'
        '\t\telif kind == "heli":\n'
        '\t\t\tengine_kind = "synthetic"\n'
        '\tfor key in vehicle_engines:\n'
        '\t\tloop(vehicle_engines[key], car != null and key == engine_kind)\n'
        '\tloop(engine, car != null and engine_kind == "synthetic")\n'
        '\tloop(skid, braking)\n'
        '\tif car:\n'
        '\t\tvar selected_engine: AudioStreamPlayer = vehicle_engines.get(engine_kind, engine)\n'
        '\t\tselected_engine.pitch_scale = clampf(0.8 + s / 20.0, 0.8, 1.7)\n'
    )
    replace_once(fx, '\t\t\t\tcrash.play()\n\t\t\t\thit(o, 25.0)',
                 '\t\t\t\tplay_impact(tank.position, 0.95)\n\t\t\t\thit(o, 25.0)')
    replace_once(fx, '\t\t\tcrash.play()\n\t\t\thit(car, s)',
                 '\t\t\tplay_impact(car.position, clampf(0.9 + s / 80.0, 0.9, 1.2))\n\t\t\thit(car, s)')
    replace_once(fx, '\tcrash.play()\n\tfor list in [m.life.traffic, m.life.cops]:',
                 '\tplay_impact(v.position, 0.85)\n\tfor list in [m.life.traffic, m.life.cops]:')


def patch_money(project: Path) -> None:
    money = project / "money.gd"
    replace_once(
        money,
        'm.fx.play_gunshot(from, {"pistol": 1.1, "smg": 1.3, "shotgun": 0.8}[weapon])',
        'm.fx.play_gunshot(from, {"pistol": 1.1, "smg": 1.3, "shotgun": 0.8}[weapon], weapon)',
    )
    replace_once(
        money,
        '\tm.fx.crash.pitch_scale = 0.7\n\tm.fx.crash.play()',
        '\tm.fx.play_impact(at, 0.75)',
    )


def patch_extra(project: Path) -> None:
    extra = project / "extra.gd"
    replace_once(
        extra,
        '\tmake("tank", c + Vector3(2, 0, 3), 9.0)\n\tintro()',
        '\tmake("tank", c + Vector3(2, 0, 3), 9.0)\n'
        '\tmake("bus", Vector3(30, 0, -24), 14.0)\n'
        '\tintro()',
    )
    replace_once(
        extra,
        'var size := Vector3(3, 2, 4.4) if kind in ["tank", "heli"] else Vector3(0.8, 1.2, 2)',
        'var size := Vector3(3.0, 3.0, 8.0) if kind == "bus" else (Vector3(3, 2, 4.4) if kind in ["tank", "heli"] else Vector3(0.8, 1.2, 2))',
    )
    replace_once(
        extra,
        '\tif kind == "tank":',
        '\tif kind == "bus":\n'
        '\t\tvar yellow := Color("e3b341")\n'
        '\t\tm.box(v, Vector3(0, 1.45, 0), Vector3(2.8, 2.8, 7.6), yellow)\n'
        '\t\tm.box(v, Vector3(0, 2.05, -3.84), Vector3(2.4, 1.1, 0.08), Color("8ac5e8"))\n'
        '\t\tfor side in [-1, 1]:\n'
        '\t\t\tfor z in [-2.4, -0.8, 0.8, 2.4]:\n'
        '\t\t\t\tm.box(v, Vector3(side * 1.41, 2.0, z), Vector3(0.06, 0.95, 0.9), Color("8ac5e8"))\n'
        '\t\tfor x in [-1, 1]:\n'
        '\t\t\tfor z in [-2.5, 2.5]:\n'
        '\t\t\t\tm.box(v, Vector3(x * 1.45, 0.45, z), Vector3(0.2, 0.8, 1.0), dark)\n'
        '\telif kind == "tank":',
    )
    replace_once(
        extra,
        'func intro():\n\tvar layer := CanvasLayer.new()',
        'func intro():\n'
        '\tvar intro_music := AudioStreamPlayer.new()\n'
        '\tvar intro_track: AudioStream = load("res://assets/audio/music/start_screen_trap_beat.mp3")\n'
        '\tif intro_track:\n'
        '\t\tintro_music.stream = intro_track\n'
        '\t\tintro_music.volume_db = -11.0\n'
        '\t\tm.add_child(intro_music)\n'
        '\t\tintro_music.play()\n'
        '\tvar layer := CanvasLayer.new()',
    )


def update_docs(project: Path) -> None:
    updates = {
        "README.md": "\n\n## Stage 13 — Audio Integration\n\nStage 13 bundles local audio for the intro, pistol/SMG fire, vehicle engines, impacts and grenade/car destruction. A drivable bus has been added to demonstrate the bus engine track. All runtime audio is packaged in the Android build; no network streaming is used.\n",
        "CHANGELOG.md": "\n\n## Stage 13\n- Added intro trap-beat playback.\n- Added separate automatic-fire clips for the SMG and retained the existing gunshot clip for pistol/shotgun.\n- Added car, bus, motorcycle and tank engine loops.\n- Added cinematic impact audio to collisions and explosion events.\n- Added a drivable bus to the city.\n",
        "ROADMAP.md": "\n\n## Stage 13 — Audio Integration\n- [x] Local intro music and gameplay sound integration.\n- [x] Vehicle-specific engine loops for car, bus, motorcycle and tank.\n- [x] Weapon and impact sound routing.\n",
        "DEVELOPMENT_STATUS.md": "\n\n## Stage 13 status\nAudio integration implemented in the Stage 13 build pipeline. Android export and runtime smoke test are performed by the Stage 13 GitHub Actions workflow.\n",
        "BUILD_REPORT.md": "\n\n## Stage 13 build\nThe Stage 13 pipeline bundles audio locally, validates the Godot project headlessly, runs a short runtime smoke test, and exports an Android debug APK. Final CI result is recorded in the workflow run.\n",
    }
    for name, addition in updates.items():
        path = project / name
        if path.exists():
            text = path.read_text(encoding="utf-8")
            if "Stage 13" not in text:
                path.write_text(text.rstrip() + addition, encoding="utf-8")
    project_file = project / "project.godot"
    text = project_file.read_text(encoding="utf-8")
    if 'config/version=' in text:
        text = re.sub(r'config/version="[^"]*"', 'config/version="0.13.0"', text, count=1)
    else:
        text = text.replace('config/name="PVUL City"\n', 'config/name="PVUL City"\nconfig/version="0.13.0"\n', 1)
    project_file.write_text(text, encoding="utf-8")
    preset = project / "export_presets.cfg"
    if preset.exists():
        ptext = preset.read_text(encoding="utf-8")
        ptext = re.sub(r'version/code=\d+', 'version/code=13', ptext)
        ptext = re.sub(r'version/name="[^"]*"', 'version/name="0.13.0"', ptext)
        if "version/code=" not in ptext and "[preset.0.options]" in ptext:
            ptext = ptext.replace("[preset.0.options]", '[preset.0.options]\\nversion/code=13\\nversion/name="0.13.0"', 1)
        preset.write_text(ptext, encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", type=Path, required=True)
    parser.add_argument("--assets", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    project = args.project.resolve()
    assets = args.assets.resolve()

    mappings = [
        ("audio/manual/pvul-city/start-screen/gr0za-trap-beat-trap-beats-653791.mp3", "assets/audio/music/start_screen_trap_beat.mp3"),
        ("audio/manual/pvul-city/weapons/sfxmint-automatic-gunfire-01.mp3", "assets/audio/weapons/automatic_01.mp3"),
        ("audio/manual/pvul-city/weapons/sfxmint-automatic-gunfire-04.mp3", "assets/audio/weapons/automatic_04.mp3"),
        ("audio/manual/pvul-city/impacts/universfield-cinematic-impact-hit-352702.mp3", "assets/audio/impacts/cinematic_impact_hit.mp3"),
        ("audio/manual/pvul-city/vehicles/car/fixtheaudio-inside-car-driving-sounds-250809.mp3", "assets/audio/vehicles/car_engine.mp3"),
        ("audio/manual/pvul-city/vehicles/bus/freesound_community-bus-ride-24058.mp3", "assets/audio/vehicles/bus_engine.mp3"),
        ("audio/manual/pvul-city/vehicles/motorcycle/freesound_community-motorcycle-72813.mp3", "assets/audio/vehicles/motorcycle_engine.mp3"),
        ("audio/manual/pvul-city/vehicles/tank/freesound_community-driving-tank-engine-88503.mp3", "assets/audio/vehicles/tank_engine.mp3"),
    ]
    for source, target in mappings:
        copy_asset(assets, project, source, target)

    pistol = project / "assets/audio/weapons/impact_gunshot_08.mp3"
    if not pistol.is_file():
        raise FileNotFoundError("Stage 12 pistol gunshot asset is missing: impact_gunshot_08.mp3")

    patch_fx(project)
    patch_money(project)
    patch_extra(project)
    update_docs(project)

    for path in [
        project / "assets/audio/music/start_screen_trap_beat.mp3",
        project / "assets/audio/weapons/automatic_01.mp3",
        project / "assets/audio/weapons/automatic_04.mp3",
        project / "assets/audio/weapons/impact_gunshot_08.mp3",
        project / "assets/audio/impacts/cinematic_impact_hit.mp3",
        project / "assets/audio/vehicles/car_engine.mp3",
        project / "assets/audio/vehicles/bus_engine.mp3",
        project / "assets/audio/vehicles/motorcycle_engine.mp3",
        project / "assets/audio/vehicles/tank_engine.mp3",
    ]:
        if not path.is_file() or path.stat().st_size == 0:
            raise RuntimeError(f"Audio bundle validation failed: {path}")

    output = args.output.resolve()
    output.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_DEFLATED) as archive:
        for path in project.rglob("*"):
            if path.is_file() and ".godot" not in path.parts:
                archive.write(path, path.relative_to(project.parent))
    print(f"Stage 13 source archive created: {output} ({output.stat().st_size} bytes)")
    print("Bundled audio assets: " + ", ".join(str(p.relative_to(project)) for p in project.glob("assets/audio/**/*.mp3")))


if __name__ == "__main__":
    main()
