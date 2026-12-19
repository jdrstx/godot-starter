# Notes for agents working on this game

This is a Godot 4.8 project, begun from Caseboard's Godot starter. The Godot plugin's working instructions say how any
Godot game is worked on in a desk; this file says what is particular to this one. Keep it true as the game grows:
when a command, a scene the frame check records or the release changes, change it here in the same pull request.

## Commands

| What | Command |
| --- | --- |
| Run the tests (headless; the exit status is the verdict) | `tools/test.sh` |
| Run one suite | `tools/test.sh -a res://tests/sample_2d_test.gd` |
| Check the frames against the golden frames | `tools/frames.sh check` |
| Check one scene's frames | `tools/frames.sh check sample_3d` |
| Make the golden frames again, after a change meant to look different | `tools/frames.sh bless` |
| Export for Linux and the web, to `build/linux/` and `build/web/` | `tools/export.sh` (or `tools/export.sh web`) |
| Serve the web export for a person to play | `godot-serve build/web 8060`, then publish port 8060 |
| Run the game on the desk's display | `godot-run --path .` |

`godot`, `godot-run` and `godot-serve` are the Godot plugin's. `godot --headless` imports, tests and exports and draws
nothing, so nothing that looks at pixels runs headless: the frame check records through `godot-run`. `GODOT` and
`GODOT_RUN` name other programs for the scripts, such as a downloaded binary.

## The frame check

`tools/frames.sh` records each scene named in `frames/scenes.cfg` with the movie writer at 30 frames a second for a
fixed number of frames, keeps the frames listed there, and compares them with `frames/golden/<kind>/<scene>/`, where
the kind is `gpu` or `software`: whichever the device Godot reported drawing on is. It says which kind it drew on. The
two kinds draw different pixels, so each has its own golden frames, and a frame from one is never compared with the
other's. A frame fails when more than 0.2% of its pixels differ by more than 16 of 255 in any channel; a failing frame
leaves `frames/out/<scene>/<frame>.diff.png`, the recorded frame darkened with the changed pixels in magenta. Look at
it before deciding whether the game is wrong or the golden frame is.

Frames are recorded at 640x360, which `project.godot` gives the movie writer through its `.movie` window overrides,
so golden frames stay small and software drawing stays quick.

- A change that is meant to look different is blessed in the same pull request, on every kind it can be: `bless`
  writes only the kind the desk drew on and refuses to write the other. Say in the pull request which kinds were
  blessed. A kind left stale fails its check until a desk of that kind blesses it.
- A scene added to the check is a line in `frames/scenes.cfg`, and its golden frames are blessed with it.
- Anything a recorded scene does must depend only on the frame count, never on wall-clock time or an unseeded random
  number, or the same frame differs from run to run. The movie writer's fixed rate makes `delta` the same every frame.
- `--kind` compares with the other kind's frames on purpose, to see how far the two differ; it does not make a check
  pass.

## Layout

- `scenes/`: the game. `sample_2d.tscn` (the main scene) and `sample_3d.tscn` are samples to be replaced; Tab switches
  between them. When they are replaced, replace their tests and their lines in `frames/scenes.cfg` with them.
- `tests/`: GdUnit4 suites, one per scene or script, named `*_test.gd`. GdUnit4 is vendored in `addons/gdUnit4` and is
  not edited here; it is updated by replacing the directory with a release's.
- `frames/`: the frame check's scenes and golden frames. It holds a `.gdignore`, so Godot never imports the PNGs.
- `tools/`: the scripts above, and `compare_frames.gd`, the comparison `frames.sh` runs headless.
- `export_presets.cfg`: `Linux` and `Web`. Exports are release exports only, the templates a desk carries.

## Renderer

The game uses Forward+, and its web export Compatibility (`rendering_method.web`), because Forward+ does not run in a
browser. Both draw on the card in a desk given the GPU. Something that must look the same in the browser is checked in
the browser, since the frame check draws with Forward+.

## The Godot release

The project is Godot 4.8 (`4.8-stable`), the release the Godot plugin installs by default.
`.github/workflows/tests.yml` downloads the same release as `GODOT_RELEASE`. Moving to another release moves the
plugin's setting, the workflow and `config/features` in `project.godot` together, and blesses the golden frames again.

## Working conventions

- Scenes and resources are text (`.tscn`, `.tres`), kept small enough that a reviewer reads the change. Godot writes a
  `.uid` file beside each script; commit it with the script.
- `.godot/`, `build/`, `reports/` and `frames/out/` are made by the commands and never committed.
- A pull request runs the headless tests in GitHub Actions. The frame check does not run there, since a runner has no
  display: run it in the desk, and say in the pull request on which kind it passed.
