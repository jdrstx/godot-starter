#!/usr/bin/env bash
# The headless tests: imports the project, then runs every GdUnit4 suite under tests/ with `godot --headless`.
# The exit status is the verdict. Arguments are passed to GdUnit4, such as `-a res://tests/sample_2d_test.gd` to run
# one suite. GODOT names the engine, `godot` unless set. Reports are written under reports/.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
godot=$(command -v "${GODOT:-godot}") || { echo "test: no Godot at '${GODOT:-godot}'; set GODOT" >&2; exit 2; }
cd "$root"

# Godot imports what it finds under the project, and reports are not part of the game.
mkdir -p reports
touch reports/.gdignore

"$godot" --headless --path . --import > /dev/null 2>&1 || true

# The scene runner's simulated input works headless (Input's actions, not the window's events), so GdUnit4's refusal
# of headless mode is switched off.
[ $# -gt 0 ] || set -- -a res://tests
exec env GODOT_BIN="$godot" sh addons/gdUnit4/runtest.sh --headless --ignoreHeadlessMode -rd res://reports "$@"
