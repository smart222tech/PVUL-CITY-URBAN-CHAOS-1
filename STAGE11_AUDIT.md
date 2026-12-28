# Stage 11 Audit — PVUL City Urban Chaos

Audit date: 2026-12-28
Audited repository: `smart222tech/PVUL-CITY-URBAN-CHAOS-1`
Audit base: `main` at `ac00576a17860c38db2dd7e9f7e780aaacd1ad21`

## Scope and evidence

This audit is based on the repository tree, the checked-in documentation and scripts, the Android workflow, and the published Stage ZIP inventory. The Stage 11 ZIP is present in the repository (172,717 bytes). Its binary contents could not be inspected through the available GitHub text-file interface in this audit session. Therefore, no claim is made that the ZIP's internal project files, runtime behavior, or APK contents have been validated.

The repository's Android workflow selects the highest-numbered `PVUL_City_Stage*.zip`, unpacks it into `game/`, imports it with Godot headless, exports an Android debug APK, and uploads that APK as an Actions artifact. The latest inspected run was reported as successful and exposed a non-expired artifact named `pvul-apk` (47,930,711 bytes). A successful workflow proves that its commands completed; it does not by itself prove gameplay quality or device compatibility.

## Findings

1. **Source-of-truth mismatch:** the root-level `world.gd`, `player.gd`, `vehicle.gd`, `pedestrian.gd`, and `project.godot` describe an early Build 001 project. The build workflow instead compiles the newest Stage ZIP. Editing root scripts alone would not necessarily change the APK.
2. **Documentation drift:** root `README.md`, `CHANGELOG.md`, `ROADMAP.md`, `BUILD_REPORT.md`, and `DEVELOPMENT_STATUS.md` still primarily describe Build 001, although the repository contains Stage 04–11 archives and a separate Build 002 / Living City branch.
3. **Runtime evidence gap:** the checked-in Build 001 report explicitly says the Godot parser/import, runtime playtest, and Android export were not verified in that original report. The later workflow success is separate evidence and should not be retroactively represented as a manual gameplay QA pass.
4. **Architecture direction:** the checked-in project settings and scripts inspected at root are Godot 4 / GDScript and 2D (`Node2D`, `CharacterBody2D`). A 2D top-down city prototype is not a 3D open-world project. Do not migrate engines or rewrite the project based only on visual shortcomings.
5. **Build pipeline risk:** the workflow chooses an archive by filename sort. This is simple but makes the archive itself the actual build input. The exact selected archive and its source revision should be recorded in every build report.

## Preservation rules

- Do not overwrite or delete any existing Stage ZIP.
- Do not change the production `main` branch during this audit.
- Treat Stage 11 as the baseline until its archive contents are inspected.
- Any Stage 12 change must be additive, isolated, and documented.
- Do not claim a gameplay fix or runtime verification without inspecting and testing the actual Stage 11 project.

## Stage 12 gate

Before implementing the first gameplay improvement, obtain and inspect `PVUL_City_Stage11.zip`, identify its internal project root and scripts, compare them with the Stage 10 archive if needed, and run a Godot 4.3+ headless import/parser check. Then choose one small, measurable improvement that does not alter existing mission, movement, vehicle, or save behavior unless that specific subsystem is the approved target.

Suggested first candidate after inspection: a focused visual/readability improvement to the HUD (safe-area-aware layout, consistent typography, and non-overlapping labels), because it can be isolated from core gameplay. This is a proposal, not an implementation claim.

## Current status

- Repository structure and build workflow: inspected.
- Stage 11 archive: confirmed present; internal contents not yet inspected.
- Latest Actions artifact: confirmed present and non-expired; not downloaded or device-tested here.
- Godot runtime validation in this session: not performed.
- Production files changed: none.
- Next required input: access to the Stage 11 archive contents in an inspectable form.
