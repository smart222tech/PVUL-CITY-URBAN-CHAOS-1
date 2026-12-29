# PVUL CITY — Stage 18 Asset Catalog

All eight owner-supplied visual references are copied into the Godot project by the Android workflow from this overlay. The original files in the repository root remain untouched.

| Original file | Project asset | Content | Current use |
|---|---|---|---|
| `1798540301344.jpg` | `assets/vehicles/references/vehicle-fleet-reference-sheet.jpg` | Multi-view sheet: military tank, sport motorcycle, bicycle, ambulance, taxi and fire truck. | Vehicle modeling reference; not used as a single runtime texture. |
| `1798540335868.gif` | `assets/vehicles/references/vehicle-fleet-animation-reference.gif` | Animated fleet reference sheet. | Raw GIF is confirmed inside the APK; must be frame-extracted before runtime animation use. |
| `1798544153661.jpg` | `assets/characters/animation-references/people-and-animals-animation-sheet.jpg` | Six-frame movement sequences for people, cats, dogs, birds and urban wildlife. | Animation reference; individual sprite frames are not yet extracted. |
| `1798544073340.jpg` | `assets/characters/references/people-and-animals-turnaround-sheet.jpg` | Front/side/back/top/bottom views of people and animals. | Character and creature modeling reference. |
| `1798543920273.jpg` | `assets/world/buildings/references/city-service-buildings-sheet.jpg` | Military barracks, motorcycle workshop, bicycle shop, paramedic station, taxi depot and fire station. | City-building reference. |
| `1798543841223.jpg` | `assets/characters/references/character-roles-sheet.jpg` | Military soldier, motorcyclist, cyclist, paramedic, taxi driver and firefighter. | NPC role/model reference. |
| `1798545590728.jpg` | `assets/characters/references/taxi-driver-turnaround-sheet.jpg` | Six-view taxi-driver character sheet. | Taxi-driver NPC reference. |
| `1798544397992.jpg` | `assets/characters/references/pvul-character-roles-sheet.jpg` | Character-role sheet with military, motorcycle, cycling, paramedic, taxi and firefighter roles. | NPC role/model reference. |

## Import rules

- Keep all source references unchanged.
- Do not assign a multi-view contact sheet as a full vehicle or character texture.
- Do not load GIF directly as a Godot animated texture. Extract and validate frames first.
- Crop individual views/sprites only in a dedicated asset-processing step; preserve source images.
- Validate scale, pivots, collision shapes, UVs, draw order and Android memory use before replacing existing game assets.

The current Stage 18.1 workflow copies this directory into the extracted Godot project. Post-export verification confirmed all eight assets in the APK: seven JPG sheets are imported as Godot `.ctex` textures and the GIF is packaged as a raw file. Their presence in the APK does not mean they are already rendered as in-game models or animations.
