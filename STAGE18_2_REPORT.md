# PVUL CITY — Stage 18.2 Report

## Scope
- Add two curated SFXMint CC0-1.0 audio assets.
- Replace the placeholder vehicle door sound with a real open/close recording.
- Add a positional gravel layer to vehicle impact events.
- Preserve all Stage 17 and Stage 18.1 gameplay and existing audio.

## Implemented
- Offline door sound: `car-door-opening-and-closing-01.mp3`.
- Positional collision texture: `car-on-gravel-01.mp3`.
- CI downloads both files before Godot import and checks that they are valid MP3s.
- Added an audio import smoke test.
- Android version 0.18.2 / version code 19.

## Validation
- Godot 4.3 import: PASS.
- Stage 18.1 runtime smoke test: PASS.
- Stage 18.2 audio smoke test: PASS.
- Android debug APK export: PASS.
- Physical-device install/runtime: NOT RUN.
- AAB export: NOT RUN.

## Artifact
- GitHub Actions run: https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52561972358
- Artifact: https://github.com/smart222tech/PVUL-CITY-URBAN-CHAOS-1/actions/runs/52561972358/artifacts/18161237597
- Artifact ZIP size: 63,671,547 bytes.

## Rights and release gates
The two new SFXMint samples come from a dataset declaring CC0-1.0. The source and redistribution rights of existing Stage 17 MP3 files without explicit license records and the eight owner-supplied Stage 18.1 visual references remain unverified. Keep the public-release rights gate in force. Physical-device testing and AAB export are still pending.
