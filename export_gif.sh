#!/usr/bin/env bash
# render_swing.sh
# Renders an OpenSCAD model from a sweeping camera arc and builds a
# ping-pong (left-right swing) GIF with ffmpeg. Intermediate frames go
# in a local temp folder that is cleaned up on exit.
#
# Usage:
#   ./render_swing.sh                 # defaults below
#   ./render_swing.sh mymodel.scad my.gif
#
# Requires: openscad, ffmpeg (brew install ffmpeg)

set -euo pipefail

# ---------- inputs ----------

model="${1:-main.scad}"
out="${2:-preview.gif}"

# model parameters passed through to OpenSCAD
scad_args=(-D 'part="both"' -D 'print_ready=false' -D 'show_pot=false' -D 'show_wall=false')

# ---------- image ----------

img_w=800
img_h=600

# ---------- camera ----------

# look-at point (model coordinates, mm). Adjust to the model's centre
# so the swing pivots around the product, not the origin.
look_x=0
look_y=-60
look_z=-40

# pitch: degrees looking down at the model (90 = side-on, 60 = from above)
rot_x=60
rot_y=0

# yaw sweep: non-uniform steps, dense at the ends so the camera eases
# into each turnaround instead of snapping
yaws=(10 11 13 14 16 18 20 22 26 32 39 45 50 55 60 65 70 75 80 85 90 95 100 105 110 115 120 125 130 135 140 145 150 153 155 157 158)

# camera distance, mm. Bigger = zoomed out
dist=950

# GIF frame rate
fps=12

# ---------- checks ----------

command -v openscad >/dev/null || {
    echo "openscad not on PATH. On macOS try:" >&2
    echo '  alias openscad=/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD' >&2
    exit 1
}
command -v ffmpeg >/dev/null || {
    echo "ffmpeg not found: brew install ffmpeg" >&2
    exit 1
}
[[ -f "$model" ]] || { echo "model not found: $model" >&2; exit 1; }

tmpdir="$(mktemp -d ./swing_frames.XXXXXX)"
trap 'rm -rf "$tmpdir"' EXIT

# ---------- render ----------

echo "rendering ${#yaws[@]} frames of $model into $tmpdir ..."

i=0
for yaw in "${yaws[@]}"; do
    frame="$(printf '%s/frame_%03d.png' "$tmpdir" "$i")"
    openscad -o "$frame" \
        --imgsize="${img_w},${img_h}" \
        --camera="${look_x},${look_y},${look_z},${rot_x},${rot_y},${yaw},${dist}" \
        "${scad_args[@]}" \
        "$model"
    echo "  frame $i (yaw ${yaw})"
    i=$((i + 1))
done

n=${#yaws[@]}
last=$((n - 1))

# ---------- assemble ----------

# One filtergraph does everything:
#   split            duplicate the stream: one copy forward, one to reverse
#   reverse + trim   keep only the reversed copy's middle frames (drop its
#                    first and last) so neither turnaround doubles a frame:
#                    0..N, then N-1..1, then loop cleanly back to 0
#   concat           forward sweep then reversed middle = ping-pong
#   split + palette  optimised 256-colour palette to avoid banding
echo "building $out ..."
ffmpeg -v error -framerate "$fps" -i "$tmpdir/frame_%03d.png" \
    -filter_complex "\
        [0:v]split[fwd][tmp];\
        [tmp]reverse,trim=start_frame=1:end_frame=${last},setpts=PTS-STARTPTS[rev];\
        [fwd][rev]concat=n=2:v=1,split[g1][g2];\
        [g1]palettegen=stats_mode=diff[pal];\
        [g2][pal]paletteuse" \
    -loop 0 -y "$out"

echo "done: $out ($((2 * n - 2)) frames)"