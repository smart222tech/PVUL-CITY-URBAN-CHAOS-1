# Build checks

- `signing.sh` loads the permanent signing key from the repository secret `PVUL_SIGNING_KEY` and checks the finished files against `signing_cert.sha256`. The key itself must never be committed. Losing it means that players have to uninstall the game to update.
- `check_log.sh` stops the build on script or resource errors, because Godot itself returns 0.
- Game tests: `GODOT=/path/to/godot ../tests/run.sh <imported game folder> [missions destruction saves interface]`
