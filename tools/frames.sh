#!/usr/bin/env bash
# The frame check: records named scenes with Godot's movie writer through godot-run, at a fixed rate for a fixed number
# of frames so every run draws the same frames, and compares them with the golden frames kept for the kind of device
# they were drawn on, `gpu` or `software`, within a tolerance. The two kinds do not draw the same pixels, so each has
# its own golden frames, and the check says which kind it drew on.
#
#   tools/frames.sh check [scene...]   record, compare with the golden frames, exit 1 if any differs
#   tools/frames.sh bless [scene...]   record, and keep the frames as the golden frames for the kind drawn on
#
# Scenes are named in frames/scenes.cfg; with none given, every scene there is recorded. Options, before the command:
#
#   --kind gpu|software      compare with this kind's frames rather than the kind the device reported
#   --channel-tolerance N    how far, out of 255, a channel may differ before its pixel counts as changed (default 16)
#   --pixel-tolerance F      the fraction of a frame's pixels that may change before the frame fails (default 0.002)
#
# Frames are recorded at the size project.godot gives the movie writer (the `.movie` window overrides, 640x360), since
# golden frames compare only at one size. A recording that has not finished after a minute and ten seconds a frame,
# about ten times what software drawing takes, is stopped and fails.
#
# GODOT and GODOT_RUN name the programs, `godot` and `godot-run` unless set. Recordings and, for a frame that fails, an
# image of where it differs are written under frames/out/.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
godot=${GODOT:-godot}
godot_run=${GODOT_RUN:-godot-run}
fps=30
kind=''
channel_tolerance=16
pixel_tolerance=0.002

usage() { sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --kind) kind=$2; shift 2 ;;
    --channel-tolerance) channel_tolerance=$2; shift 2 ;;
    --pixel-tolerance) pixel_tolerance=$2; shift 2 ;;
    -h | --help) usage; exit 0 ;;
    *) break ;;
  esac
done
command=${1:-}
[ $# -gt 0 ] && shift
case "$command" in
  check | bless) ;;
  *) usage >&2; exit 2 ;;
esac
case "$kind" in
  '' | gpu | software) ;;
  *) echo "frames: the kind is gpu or software, not '$kind'" >&2; exit 2 ;;
esac

# The scenes asked for, as lines of frames/scenes.cfg.
scenes=$(grep -v -e '^#' -e '^[[:space:]]*$' "$root/frames/scenes.cfg")
if [ $# -gt 0 ]; then
  chosen=''
  for name in "$@"; do
    line=$(printf '%s\n' "$scenes" | awk -v n="$name" '$1 == n')
    if [ -z "$line" ]; then
      echo "frames: no scene named '$name' in frames/scenes.cfg" >&2
      exit 2
    fi
    chosen+="$line"$'\n'
  done
  scenes=$chosen
fi

# The device Godot drew on, from the line it prints when its renderer starts, such as
# "Vulkan 1.4.305 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 5080". Mesa's software rasterizers are
# software; anything else is the card.
device_kind() { # <log>
  local device
  device=$(grep -m1 -o 'Using Device #[0-9]*: .*' "$1" | sed 's/^Using Device #[0-9]*: //') || true
  if [ -z "$device" ]; then
    echo "frames: Godot did not say which device it drew on; its output is $1" >&2
    return 1
  fi
  case "$device" in
    *llvmpipe* | *lavapipe* | *softpipe* | *SwiftShader*) echo "software $device" ;;
    *) echo "gpu $device" ;;
  esac
}

failed=0
while read -r name scene count keep; do
  [ -n "$name" ] || continue
  out="$root/frames/out/$name"
  rm -rf "$out"
  mkdir -p "$out"
  echo "frames: recording $name ($scene, $count frames at $fps a second)"
  if ! timeout $((60 + count * 10)) "$godot_run" --path "$root" --fixed-fps "$fps" --quit-after "$count" \
    --write-movie "$out/frame.png" "$scene" > "$out/godot.log" 2>&1; then
    echo "frames: Godot failed recording $name; its output is $out/godot.log" >&2
    tail -n 20 "$out/godot.log" >&2
    exit 1
  fi
  read -r drawn device < <(device_kind "$out/godot.log")
  against=${kind:-$drawn}
  echo "frames: $name drew on $drawn ($device); comparing with the $against golden frames"
  golden="$root/frames/golden/$against/$name"

  pairs=()
  for index in ${keep//,/ }; do
    frame=$(printf 'frame%08d.png' "$index")
    if [ ! -f "$out/$frame" ]; then
      echo "frames: $name recorded no frame $index; record more frames in frames/scenes.cfg" >&2
      exit 1
    fi
    pairs+=("$golden/$frame" "$out/$frame")
  done

  if [ "$command" = bless ]; then
    if [ "$against" != "$drawn" ]; then
      echo "frames: $name drew on $drawn, so its frames are not $against golden frames; bless them on that kind" >&2
      exit 1
    fi
    rm -rf "$golden"
    mkdir -p "$golden"
    for ((i = 1; i < ${#pairs[@]}; i += 2)); do cp "${pairs[i]}" "$golden/"; done
    echo "frames: kept ${keep//,/, } as the $against golden frames of $name"
    continue
  fi

  if [ ! -d "$golden" ]; then
    echo "frames: $name has no $against golden frames; tools/frames.sh bless $name makes them" >&2
    failed=1
    continue
  fi
  if ! "$godot" --headless --path "$root" -s res://tools/compare_frames.gd -- \
    "$channel_tolerance" "$pixel_tolerance" "${pairs[@]}"; then
    failed=1
  fi
done <<< "$scenes"

if [ "$command" = check ]; then
  if [ "$failed" -ne 0 ]; then
    echo "frames: FAILED"
  else
    echo "frames: passed"
  fi
fi
exit "$failed"
