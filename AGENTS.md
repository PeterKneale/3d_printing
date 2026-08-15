# AGENTS.md — Wall Garden Parametric System

## What this project is

A parametric OpenSCAD system for a wall-mounted hanging garden, printed on
a Bambu Lab P2S. Tapered plant pots sit in tilted collars that slide into
wall brackets via a dovetail cleat. The dovetail is a shared contract: any
accessory with a matching tongue hangs on any bracket. Current accessories
are a mini bracket for light items and a drip catcher that hangs in a mini
bracket below a pot and drops its drainage onto the soil at the high edge
of the pot below, keeping dirty water off the leaves.

## Layout

```
main.scad          entry point. The ONLY file you open or render.
                   Part selection, assembled preview, print plates.
config.scad        every user-facing parameter, and nothing else.
lib/dovetail.scad  the joint: dt_profile(), dt_tongue(len), dt_channel(len).
parts/*.scad       one file per printable part, plus its ghost helpers.
export_stls.sh     batch STL export, all parts or a named subset.
render_swing.sh    ping-pong turntable GIF via openscad CLI + ffmpeg.
stl/               generated output, not source. Safe to delete.
```

## Hard rules

1. **Single include chain.** Only main.scad includes anything. Part files
   reference config variables as globals and must carry the header comment
   "Include via main.scad". Never add `include` to a part file: double
   inclusion causes reassignment warnings.
2. **The joint has one source of truth.** All tongues come from
   `dt_tongue()`, all channels from `dt_channel()`. Never inline a
   dovetail polygon anywhere else. Changing `fit` in config must retune
   every part at once.
3. **Every part ships in print orientation.** Each part exposes a
   `<name>_print()` module that lays it flat on z = 0, self-supporting
   where possible. The one allowed exception is documented below.
4. **Ghosts use `%`.** Preview-only geometry (pot, wall, tube) uses the
   `%` modifier so it appears in F5 but is excluded from F6 and export.
   New accessories bring their own ghosts.
5. **New parameters go in config.scad**, grouped and commented with units.
   Derived values live at the top of the part file that consumes them.
6. **Adding a part** = new `parts/<name>.scad` + config group + one
   include line and one dispatch branch in main.scad + one word in the
   `all_parts` array in export_stls.sh.

## Geometry invariants (hard-won, do not regress)

- **Nothing but the tongue may cross the bracket-face plane**
  (y = spine_t in the collar's frame). The collar body is hard-clipped by
  an `intersection()`; keep that clip. History: v3 shipped with the tilted
  ring bulging 4 mm past this plane and jammed in the channel.
- **The standoff is computed, not guessed.** `standoff_auto` in
  parts/collar.scad keeps the pot's bottom-back rim `wall_clearance` mm
  off the wall at any tilt. If you touch the ring placement maths, verify
  against the ghost pot and wall in the assembled preview.
- **The bore is sized from the pot's taper** at `seat_depth`, and it is
  tapered to match. Sensitivity: every 0.1 mm of radial clearance lets
  the default taper seat ~2.4 mm deeper.
- **Channel budget.** The full bracket's channel is
  `plate_h - channel_floor` = 68 mm. The collar's tongue uses 50, leaving
  18 for anything stacking above it. The echo in main.scad reports usage;
  keep it accurate.
- **Load direction.** The dovetail is strong in straight-down pull. Long
  horizontal reach levers the tongue's top out of the channel, so
  load-bearing accessories want the full 50 mm tongue, never the 16 mm
  stacker. Mini bracket (32 mm channel, two screws) is light duty only.
- **The drip catcher's water path is derived, not guessed.** The dish
  spans from the spine to catcher_margin past the pot's drip edge, and
  the drain hole sits catcher_inset inside the lower pot's high rim,
  both computed in parts/drip_catcher.scad from the collar's ring
  maths. The basin floor is a cone apexing at the drain so the dish
  empties fully; the drip ring groove in the underside makes water
  detach there instead of creeping along the base. The echo reports
  the mini bracket mounting distance below the pot's bracket.

## Printing knowledge

- Bracket and mini bracket: on their backs, channel up, no supports.
  Dovetail flank overhang is ~34 degrees, safe.
- Collar: ring flat, spine leaning 30 degrees. Needs tree supports, on
  build plate only, solely under the tongue's tail end.
- Drip catcher: modelled in print orientation already, flat with the
  dish up, no supports. The only bridge is the small drip ring groove
  in the underside, which prints fine.
- 4 to 5 walls, 15 to 30 percent infill. PLA for prototypes only. PETG
  minimum outdoors, ASA for long UV exposure (rural NSW sun).
- `fit` = 0.3 per side is the starting dovetail clearance. Tune by
  reprinting the bracket only (small, fast). Rattly: 0.2. Tight: 0.4.

## Commands

```bash
./export_stls.sh                 # all parts to stl/
./export_stls.sh bracket         # one part (the fit-tuning loop)
./render_swing.sh                # marketing GIF of the assembly
openscad -o x.stl -D 'part="collar"' -D 'print_ready=true' main.scad
```

CLI `-D` overrides are applied last and beat any assignment in the files,
including config. On macOS the binary is
`/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD`.

## Verification (no unit tests, but not nothing)

- F5 is a preview with hatched subtraction ghosts and z-fighting; it lies.
  F6 is the real mesh. Never judge geometry from F5.
- After geometry changes: render the assembled preview
  (`part="both"`, `print_ready=false`) and check, side-on: daylight
  between ring and bracket face, ghost pot clear of the ghost wall, ghost
  tube landing inside the pot mouth.
- Then render `print_ready=true` and check every part sits flat on z = 0
  with nothing below the bed.
- Watch the `echo()` output: grip diameter, standoff, channel usage.
- Target compatibility: OpenSCAD 2021.01 stable syntax (MakerWorld's
  Parametric Model Maker runs that release). Manifold-backend nightlies
  are fine for local speed but do not use post-2021 language features.

## Backlog

1. Optional gussets between collar spine and ring for stiffness at
   higher tilts or heavier pots.
2. Mini collar variant (shorter dt_length) sized to the mini bracket for
   herb pots.
3. MakerWorld publication: flatten the include chain into a single file,
   add Customizer annotations, wrap plates in mw_plate_N() and the
   preview in mw_assembly_view(). Keep the multi-file layout as the
   source of truth and generate the flat file, don't hand-maintain two.
4. Makefile with per-part targets so `make -j4` parallelises exports and
   only rebuilds parts whose sources changed.

## Context that saves rediscovery

- Owner: Peter (GitHub: peterkneale). Printer: Bambu P2S, 0.4 hardened
  steel nozzle, textured PEI plate, AMS. Bambu Studio for slicing.
- Pots: tapered, default 110 mm bottom, 120 mm top, 120 mm high.
- The drip chain is tube-free by design: an earlier tube-drain version
  was rejected because dirt blocks small tubes. Water free-falls from
  the catcher's 8 mm hole instead. Keep drain openings generous.
- The full brackets and mini brackets share screw x-spacing (±20 mm from
  centre) deliberately, so one drilling jig does both. Preserve this.
