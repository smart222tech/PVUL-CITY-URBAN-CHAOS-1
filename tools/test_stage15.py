#!/usr/bin/env python3
"""Small source-level regression test for the Stage 15 traffic patch."""
from pathlib import Path
import argparse
import subprocess
import tempfile
import zipfile


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--archive", type=Path, default=Path("PVUL_City_Stage12.zip"))
    args = parser.parse_args()

    with tempfile.TemporaryDirectory(prefix="pvul-stage15-test-") as temp:
        project = Path(temp)
        with zipfile.ZipFile(args.archive) as archive:
            archive.extractall(project)

        subprocess.run(
            ["python3", "tools/build_stage14.py", "--project", str(project)],
            check=True,
        )
        subprocess.run(
            ["python3", "tools/build_stage15.py", "--project", str(project)],
            check=True,
        )

        life = (project / "life.gd").read_text(encoding="utf-8")
        project_file = (project / "project.godot").read_text(encoding="utf-8")
        preset = (project / "export_presets.cfg").read_text(encoding="utf-8")

        required = [
            "LIGHT_CYCLE := 18.0",
            'traffic_light_state(d: Vector3) -> String',
            'return "yellow"',
            'traffic_light_state(d) == "green"',
            'SIGNALS  NS:%s  EW:%s',
        ]
        missing = [marker for marker in required if marker not in life]
        if missing:
            raise SystemExit(f"Stage 15 patch missing markers: {missing}")
        if 'config/version="0.15.0"' not in project_file:
            raise SystemExit("Stage 15 project version was not applied")
        if 'run/main_scene="res://main.tscn"' not in project_file:
            raise SystemExit("Stage 15 main scene path was not repaired")
        if "version/code=17" not in preset:
            raise SystemExit("Stage 15 Android version code was not applied")
        if 'name="Android AAB"' not in preset:
            raise SystemExit("Stage 15 AAB export preset was not applied")
        if "gradle_build/use_gradle_build=true" not in preset:
            raise SystemExit("Stage 15 AAB Gradle build was not enabled")

    print("Stage 15 traffic patch test passed")


if __name__ == "__main__":
    main()
