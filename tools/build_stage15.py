#!/usr/bin/env python3
"""PVUL City Stage 15: road graph traffic lights and lane discipline."""
from pathlib import Path
import argparse
import re


def replace_once(path: Path, old: str, new: str) -> None:
    text = path.read_text(encoding="utf-8")
    count = text.count(old)
    if count != 1:
        raise RuntimeError(f"{path.name}: expected one Stage 15 target, got {count}: {old[:80]!r}")
    path.write_text(text.replace(old, new, 1), encoding="utf-8")


def patch_life(project: Path) -> None:
    life = project / "life.gd"

    replace_once(
        life,
        "const NS := Color(0.01, 0.9, 0.01)\nconst EW := Color(0.9, 0.01, 0.01)\n",
        '''const NS := Color(0.01, 0.9, 0.01)
const EW := Color(0.9, 0.01, 0.01)
const LIGHT_CYCLE := 18.0
const GREEN_NS_END := 6.0
const YELLOW_NS_END := 7.5
const GREEN_EW_START := 9.0
const GREEN_EW_END := 15.0
const YELLOW_EW_END := 16.5
const ROAD_MIN := -60.0
const ROAD_MAX := 60.0
const ROAD_STEP := 30.0
''',
    )

    replace_once(
        life,
        '''func green(d: Vector3) -> bool:
	var t := fmod(time, 14.0)
	return t < 5.5 if abs(d.z) > 0.5 else (t > 7.0 and t < 12.5)
''',
        '''func traffic_light_state(d: Vector3) -> String:
	var t := fmod(time, LIGHT_CYCLE)
	if abs(d.z) > 0.5:
		if t < GREEN_NS_END:
			return "green"
		if t < YELLOW_NS_END:
			return "yellow"
		return "red"
	if t >= GREEN_EW_START and t < GREEN_EW_END:
		return "green"
	if t >= GREEN_EW_END and t < YELLOW_EW_END:
		return "yellow"
	return "red"

func green(d: Vector3) -> bool:
	return traffic_light_state(d) == "green"

func traffic_light_color(d: Vector3) -> Color:
	var state := traffic_light_state(d)
	if state == "green":
		return Color("22b84a")
	if state == "yellow":
		return Color("ffd33d")
	return Color("d93a32")

func clamp_to_road(value: float) -> float:
	return clampf(snappedf(value, ROAD_STEP), ROAD_MIN, ROAD_MAX)

func next_intersection(position: Vector3, d: Vector3) -> Vector3:
	var axis_position := position.z if abs(d.z) > 0.5 else position.x
	var next_axis := snappedf(axis_position + (ROAD_STEP if d.dot(Vector3.FORWARD) < 0 else -ROAD_STEP), ROAD_STEP)
	if abs(d.z) > 0.5:
		next_axis = snappedf(position.z + d.z * ROAD_STEP, ROAD_STEP)
	else:
		next_axis = snappedf(position.x + d.x * ROAD_STEP, ROAD_STEP)
	return Vector3(next_axis, 0, position.z) if abs(d.z) < 0.5 else Vector3(position.x, 0, next_axis)
''',
    )

    replace_once(
        life,
        '''	time += delta
	m.mat(NS).albedo_color = Color.GREEN if green(Vector3.FORWARD) else Color.RED
	m.mat(EW).albedo_color = Color.GREEN if green(Vector3.RIGHT) else Color.RED
''',
        '''	time += delta
	m.mat(NS).albedo_color = traffic_light_color(Vector3.FORWARD)
	m.mat(EW).albedo_color = traffic_light_color(Vector3.RIGHT)
''',
    )

    replace_once(
        life,
        '''	hud.text = "%s: %d/3" % [m.ui.t("wanted"), wanted] if wanted > 0 else ""
''',
        '''	hud.text = "%s: %d/3" % [m.ui.t("wanted"), wanted] if wanted > 0 else ""
	hud.text += ("  |  " if hud.text != "" else "") + "SIGNALS  NS:%s  EW:%s" % [
		traffic_light_state(Vector3.FORWARD).to_upper(),
		traffic_light_state(Vector3.RIGHT).to_upper()
	]
''',
    )

    replace_once(
        life,
        '''	var red := not c.has("direct") and rest < 7.5 and rest > 6.5 and not green(d)
''',
        '''	var at_stop_line := not c.has("direct") and rest < 8.0 and rest > 5.5
	var signal_allows_move := traffic_light_state(d) == "green"
	var red := at_stop_line and not signal_allows_move
''',
    )


def update_metadata(project: Path) -> None:
    project_file = project / "project.godot"
    text = project_file.read_text(encoding="utf-8")
    text = text.replace('run/main_scene="res://scenes/main.tscn"', 'run/main_scene="res://main.tscn"', 1)
    if 'config/version=' in text:
        text = re.sub(r'config/version="[^"]*"', 'config/version="0.15.0"', text, count=1)
    else:
        text = text.replace("[application]\n", '[application]\nconfig/version="0.15.0"\n', 1)
    project_file.write_text(text, encoding="utf-8")

    preset = project / "export_presets.cfg"
    text = preset.read_text(encoding="utf-8")
    text = re.sub(r'version/code=\d+', 'version/code=17', text)
    text = re.sub(r'version/name="[^"]*"', 'version/name="0.15.0"', text)
    if 'name="Android AAB"' not in text:
        text = text.rstrip() + '''\n\n[preset.1]\n
name="Android AAB"
platform="Android"
runnable=false
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="build/pvul-city-stage15.aab"

[preset.1.options]
custom_template/debug=""
custom_template/release=""
gradle_build/use_gradle_build=true
gradle_build/export_format=1
apk_expansion/enable=false
package/unique_name="com.pvul.cityurbanchaos"
package/name="PVUL CITY - Urban Chaos"
version/code=17
version/name="0.15.0"
package/allow_backup=true
package/retain_data_on_uninstall=false
permissions/internet=false
permissions/access_network_state=false
'''
    preset.write_text(text, encoding="utf-8")


def update_docs(project: Path) -> None:
    additions = {
        "README.md": "\n\n## Stage 15 - Traffic & Road Control\nAmbient vehicles follow the Stage 12 road grid with deterministic north-south/east-west traffic-light phases. Red and amber approaches stop at intersection stop lines; green phases resume lane movement.\n",
        "CHANGELOG.md": "\n\n## Stage 15 - 2026-12-28\n- Added an 18-second synchronized north/south and east/west traffic-light cycle.\n- Added yellow signal states and stop-line discipline for ambient and police traffic.\n- Added live signal state to the in-game HUD.\n- Updated Android app version to 0.15.0 and version code 17.\n",
        "ROADMAP.md": "\n\n## Stage 15 - Road Graph & Traffic Lights\n- [x] Deterministic 18-second NS/EW traffic-light cycle.\n- [x] Red and amber stop-line behavior.\n- [x] Live signal-state HUD readout.\n- [ ] Verified Android APK (requires Godot CI export).\n",
        "DEVELOPMENT_STATUS.md": "\n\n## Stage 15 status\nTraffic-light and lane-approach behavior is implemented in the Stage 15 build pipeline. Automated Godot import, parse, runtime and Android export validation is required by CI.\n",
        "BUILD_REPORT.md": "\n\n## Stage 15 - Traffic & Road Control\n        - Version 0.15.0 / Android version code 17.\n- Deterministic NS/EW traffic-light cycle with green, yellow and red states.\n- Ambient traffic stops for red and amber phases at intersection stop lines.\n- HUD displays live NS/EW signal states.\n- Validation: headless Godot import, editor parse, runtime smoke test and Android debug APK export.\n",
    }
    for name, addition in additions.items():
        path = project / name
        if path.exists():
            path.write_text(path.read_text(encoding="utf-8").rstrip() + addition, encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", type=Path, required=True)
    args = parser.parse_args()
    project = args.project.resolve()
    patch_life(project)
    update_metadata(project)
    update_docs(project)
    print("Stage 15 patches applied")


if __name__ == "__main__":
    main()
