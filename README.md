# Godot starter

A small Godot 4.8 game that every Caseboard Godot project begins from: one 2D scene and one 3D scene, tests for both,
export presets for Linux and the web, and a check that what the game draws still matches the frames it was approved
with. Replace the samples with your game and keep the rest.

## Playing it

Open the folder in the Godot 4.8 editor (Project Manager, Import, choose `project.godot`) and press Play. The 2D scene
starts: the arrow keys move the blue square. Tab switches to the 3D scene and back.

An agent working on the game shares it as a link: it exports the game for the web and publishes it from its desk, and
the link opens and plays in a browser.

## What is in it

- `scenes/`: the two sample scenes and their scripts. The game uses the Forward+ renderer, and its web export
  Compatibility, which is what browsers run.
- `tests/`: tests written with [GdUnit4](https://github.com/godot-gdunit-labs/gdUnit4), which is included under
  `addons/gdUnit4` and also has a panel in the editor. `tools/test.sh` runs them from a terminal, given `godot` on the
  path or `GODOT=/path/to/godot`.
- `frames/`: the frame check. `tools/frames.sh` plays named scenes for a second, saves chosen frames, and compares
  them with approved ("golden") frames, kept separately for frames drawn on a graphics card and drawn in software,
  because the two differ slightly. It needs a display and Caseboard's `godot-run`.
- `export_presets.cfg`: Linux and Web. `tools/export.sh` builds both into `build/`.
- `.github/workflows/tests.yml`: runs the tests on every pull request.
- `AGENTS.md`: the commands and conventions, written for the agents that work on the game.
