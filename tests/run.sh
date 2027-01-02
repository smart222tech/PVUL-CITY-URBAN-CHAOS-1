#!/usr/bin/env bash
# Runs the game tests side by side: tests/run.sh <imported game folder> [test ...]
# Needs GODOT (path of the Godot 4.3 editor binary) and xvfb. The game folder itself is not changed.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
GAME="$(cd "$1" && pwd)"; shift
TESTS=("$@"); [ ${#TESTS[@]} -gt 0 ] || TESTS=(missions destruction saves interface start fire drive action water health salon dealer)
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT

one() {
  local t="$1" d="$WORK/$1" home="$WORK/home_$1"
  mkdir -p "$d" "$home"
  (cd "$GAME" && tar cf - --exclude=./build --exclude=./android .) | tar xf - -C "$d"
  cp "$HERE/base.gd" "$d/test_base.gd"; cp "$HERE/$t.gd" "$d/test_run.gd"
  if grep -q '^\[autoload\]' "$d/project.godot"; then echo "autoload section already exists"; return 1; fi
  printf '\n[autoload]\n\nTest="*res://test_run.gd"\n' >> "$d/project.godot"
  local RUN=("$GODOT" --headless)
  # the interface needs a real window: sizes and touch areas are wrong without one
  [ "$t" = interface ] && RUN=(xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720)
  [ "$t" = start ] && RUN=(xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720)
  local u="$home/godot/app_userdata/PVUL CITY"; mkdir -p "$u"
  # only the start test sees the questions of the first start; no frame limit, tests run as fast as they can
  [ "$t" = start ] || printf '[start]\ndone=true\n[play]\ncap=0\ncap_chosen=true\n' > "$u/cfg.ini"
  if [ "$t" = saves ]; then
    printf '[game]\nlang="de"\n[play]\nsize=1.2\ncam=1.3\nshake=false\ncap=30\n[start]\ndone=true\n' > "$u/cfg.ini"
    printf '[save]\npos=Vector3(20, 0, 12)\n' > "$u/save.ini"
    printf '[story]\ndone=3\n' > "$u/story.ini"
    printf '[m2]\ncash=555\nbank=0\nowned=["fist", "pistol"]\nbonus=""\nclip={"pistol": 5}\nreserve={"pistol": 9}\n' > "$u/money.ini"
  fi
  HOME="$home" XDG_DATA_HOME="$home" timeout 240 "${RUN[@]}" --path "$d" --fixed-fps 60 > "$WORK/$t.log" 2>&1
  grep -q '^END failed=0$' "$WORK/$t.log" && ! grep -qE 'SCRIPT ERROR|Parse Error|^FAIL' "$WORK/$t.log"
}

PIDS=(); for t in "${TESTS[@]}"; do one "$t" & PIDS+=($!); done
RESULT=0
for i in "${!TESTS[@]}"; do
  t="${TESTS[$i]}"
  if wait "${PIDS[$i]}"; then echo "== $t: ok ($(grep -c '^PASS' "$WORK/$t.log") checks)"
  else
    RESULT=1; echo "== $t: FAILED"; echo "::error::Game test '$t' failed"
    grep -E -A2 '^FAIL|SCRIPT ERROR|Parse Error|^END' "$WORK/$t.log" | head -40 || true
    grep -q '^END' "$WORK/$t.log" || { echo "-- did not finish, last lines:"; grep -v 'is null\|mesh_get_surface' "$WORK/$t.log" | tail -12; }
  fi
done
exit $RESULT
