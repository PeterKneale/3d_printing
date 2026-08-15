#!/usr/bin/env bash
# export_stls.sh
# Exports every printable part of the wall garden system to STL, in
# print orientation, into an stl/ output folder.
#
# Usage:
#   ./export_stls.sh              # all parts
#   ./export_stls.sh collar       # just one part
#   ./export_stls.sh collar bracket
#
# Run from the project folder (alongside main.scad).
# Requires: openscad on PATH. On macOS:
#   alias openscad=/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD

set -euo pipefail

model="main.scad"
outdir="stl"

all_parts=(collar bracket mini_bracket drip_catcher)

# ---------- checks ----------

command -v openscad >/dev/null || {
    echo "openscad not on PATH. On macOS try:" >&2
    echo '  alias openscad=/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD' >&2
    exit 1
}
[[ -f "$model" ]] || {
    echo "$model not found: run this from the project folder" >&2
    exit 1
}

# parts from the command line, or all of them
parts=("${@:-${all_parts[@]}}")

mkdir -p "$outdir"

# ---------- export ----------

for p in "${parts[@]}"; do
    out="${outdir}/${p}.stl"
    echo "exporting ${p} -> ${out}"
    openscad -o "$out" \
        -D "part=\"${p}\"" \
        -D 'print_ready=true' \
        -D 'show_pot=false' -D 'show_wall=false' -D 'show_tube=false' \
        "$model"
done

echo "done: $(ls "$outdir")"