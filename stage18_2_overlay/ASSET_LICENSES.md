# Stage 18.2 Asset Rights Register

## New Stage 18.2 audio assets

Source: [SFXMint CC0 Sound Effects dataset](https://huggingface.co/datasets/flreey/sfxmint-cc0-sound-effects).

The dataset card declares the sample library under **CC0-1.0**. The selected MP3s are downloaded during CI and bundled for offline playback. The dataset tags its sounds as AI-generated; this is recorded for content transparency.

- `car-door-opening-and-closing-01.mp3` — vehicle entry/exit.
- `car-on-gravel-01.mp3` — positional collision / rough-surface texture.

## Stage 17 assets carried forward

The Stage 17 archive's own `ASSET_LICENSES.md` explicitly records:
- `impact_gunshot_08.mp3` — SFXMint, CC0-1.0.
- `models/car_*.gltf` — KayKit City Builder Bits, CC0; see `models/LICENSE.txt`.
- `assets/cars/blue_sedan.png` and `assets/cars/fleet.png` — owner-supplied references; redistribution rights not verified.

The other MP3 files already present in Stage 17 (automatic weapon recordings, vehicle engine loops, cinematic impact and start-screen music) do not have complete source/license entries in that archive's register. Their redistribution rights must be verified before a public release; this change does not assume a license for them.

## Stage 18.1 owner-supplied visual references

The eight visual reference files listed in `stage18_1_overlay/ASSET_CATALOG.md` were supplied by the project owner. Their original source/licensor and redistribution terms were not provided. Keep them marked as unverified until ownership or redistribution rights are confirmed.

Do not claim unverified files are original PVUL artwork or royalty-free. The new CC0 audio additions do not clear the separate visual/audio rights gates for existing assets.
