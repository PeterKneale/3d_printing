# Wall Garden

A parametric OpenSCAD system for a wall-mounted hanging garden. Tapered
plant pots sit in tilted collars that slide into wall brackets via a
dovetail cleat. The dovetail is a shared contract: any accessory with a
matching tongue hangs on any bracket.

![Assembled preview](preview.gif)

## Parts

| Part | File | What it does |
|------|------|--------------|
| Bracket | `parts/bracket.scad` | Screws to the wall, carries a 68 mm dovetail channel |
| Collar | `parts/collar.scad` | Tilted ring that grips the pot, 50 mm tongue |
| Mini bracket | `parts/mini_bracket.scad` | Short 32 mm channel for light accessories |
| Drip catcher | `parts/drip_catcher.scad` | Dish that hangs in a mini bracket below a pot and drops drainage onto the soil of the pot below |

The full bracket and mini bracket share screw - [Wall Garden](#wall-garden)

## Requirements

- [OpenSCAD](https://openscad.org/) 2021.01 or newer
- `ffmpeg` (only for the GIF export)

On macOS the OpenSCAD binary lives inside the app bundle, so the
scripts expect it on your PATH:

```bash
alias openscad=/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD
```

## Usage

Open `main.scad` in OpenSCAD. It is the only file you open or render.
Pick what to see with the switches at the top:

```openscad
part        = "both";   // "collar" | "bracket" | "mini_bracket"
                        // | "drip_catcher" | "both"
print_ready = false;    // false = assembled preview, true = laid out flat
show_pot    = true;     // ghost pot in the preview
show_wall   = true;     // ghost wall behind the bracket
show_drip   = true;     // ghost water path through the drip catcher
```

Ghost geometry (pot, wall, water) appears in the preview only and is
never exported.

### Customising

Every user-facing parameter lives in `config.scad`, grouped and
commented with units. The ones you are most likely to touch:

- `pot_bottom_d`, `pot_top_d`, `pot_h`: your pot's dimensions. The
  collar bore is computed from the taper, so measure the real pot.
- `tilt`: how far the pot leans down and out (default 30 degrees).
- `fit`: dovetail sliding clearance per side (default 0.3 mm). Tune it
  by reprinting just the bracket, which is small and fast. Rattly: 0.2.
  Tight: 0.4.
To chain pots, hang a drip catcher in a mini bracket below each pot.
Drips leave the tilted pot at its lowest rim point, so the dish spans
from just off the wall to `catcher_margin` beyond that point, and its
cone floor falls to a generous drain hole placed so the water drops
straight onto the soil just inside the high rim of the pot below.
Dirty drainage feeds the next pot without landing on its leaves, and
there is no tube to block with dirt. The render echoes how far below
the pot's bracket to mount the mini bracket.

### Exporting

```bash
./export_stl.sh                  # all parts to stl/, in print orientation
./export_stl.sh bracket          # one part (the fit-tuning loop)
./export_png.sh                  # still render to preview.png
./export_gif.sh                  # turntable GIF to preview.gif
```

Or drive OpenSCAD directly. CLI `-D` overrides beat any assignment in
the files, including config:

```bash
openscad -o collar.stl -D 'part="collar"' -D 'print_ready=true' main.scad
```

## Printing

Designed for a 0.4 mm nozzle FDM printer (developed on a Bambu Lab
P2S). Every part exports in print orientation.

- **Bracket and mini bracket:** on their backs, channel up, no
  supports. The dovetail flank overhang is about 34 degrees.
- **Collar:** ring flat, spine leaning 30 degrees. Needs tree supports
  on the build plate only, solely under the tongue's tail end.
- **Drip catcher:** modelled in print orientation, flat with the dish
  up, no supports.
- 4 to 5 walls, 15 to 30 percent infill.
- **Material:** PLA for prototypes only. PETG minimum outdoors, ASA for
  long UV exposure.

The dovetail is strong in straight-down pull. Long horizontal reach
levers the tongue out of the channel, so load-bearing accessories want
the full 50 mm tongue. The mini bracket is light duty only.

## Project layout

```
main.scad          entry point: part selection, assembly preview, print plates
config.scad        every user-facing parameter, and nothing else
lib/dovetail.scad  the joint: tongue and channel, one source of truth
parts/*.scad       one file per printable part, plus its preview ghosts
export_stl.sh      batch STL export, all parts or a named subset
export_png.sh      still camera render
export_gif.sh      ping-pong turntable GIF (needs ffmpeg)
stl/               generated output, not source, safe to delete
```

Only `main.scad` includes anything. Part files reference config
variables as globals, so open and render `main.scad`, never a part file
directly. See `AGENTS.md` for design rules and geometry invariants if
you want to modify or extend the system.
