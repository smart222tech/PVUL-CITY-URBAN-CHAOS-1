# PVUL CITY — Stage 18.2 CC0 Audio Catalog

Source dataset: [SFXMint CC0 Sound Effects](https://huggingface.co/datasets/flreey/sfxmint-cc0-sound-effects).

The dataset declares CC0-1.0. Selected MP3 samples are downloaded by GitHub Actions into the Godot project before import, then bundled for offline playback.

| Source file | Project path | Event |
|---|---|---|
| `car-door-opening-and-closing-01.mp3` | `assets/audio/vehicles/` | Player enters/exits a vehicle |
| `car-on-gravel-01.mp3` | `assets/audio/vehicles/` | 3D impact / rough vehicle collision texture |

The existing vehicle engine loops, weapon recordings, impact audio and positional police siren are preserved. The new files add two event layers rather than replacing the established audio system.
