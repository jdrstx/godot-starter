#!/usr/bin/env bash
# Exports the game with the presets in export_presets.cfg: `linux` to build/linux/, `web` to build/web/, or both when
# neither is named. Release exports only, which are the templates a desk carries. GODOT names the engine.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
godot=${GODOT:-godot}
cd "$root"
[ $# -gt 0 ] || set -- linux web

mkdir -p build
touch build/.gdignore
"$godot" --headless --path . --import > /dev/null 2>&1 || true
for target in "$@"; do
  case "$target" in
    linux) mkdir -p build/linux; "$godot" --headless --path . --export-release Linux build/linux/game.x86_64 ;;
    web) mkdir -p build/web; "$godot" --headless --path . --export-release Web build/web/index.html ;;
    *) echo "export: the targets are linux and web, not '$target'" >&2; exit 2 ;;
  esac
done
