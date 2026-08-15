// config.scad
// Every user-facing parameter for the wall garden system, and nothing
// else. This is the one place that knows the numbers. Include it only
// from main.scad so each variable is assigned exactly once.

// ---------- the pot (mm) ----------

pot_bottom_d = 110;
pot_top_d    = 120;
pot_h        = 120;

seat_depth     = 70;    // how much pot hangs below the ring's TOP edge
grip_clearance = 0.2;   // radial slack in the bore; every extra 0.1 mm
                        // lets this taper sit ~2.4 mm deeper

// ---------- collar and tilt ----------

tilt           = 30;    // how far the pot leans down-and-out
band_height    = 15;
band_thickness = 4;
wall_clearance = 5;     // minimum gap between pot and wall
standoff_manual = -1;   // -1 = auto-compute from wall_clearance

// spine: the block on the collar's back that carries the tongue
spine_w = 30;
spine_t = 6;

face_gap = 0.5;         // gap between collar body and bracket face

// ---------- dovetail joint ----------

dt_narrow = 16;         // tongue width at its mouth
dt_wide   = 24;         // tongue width at its tip (against the plate)
dt_depth  = 6;
dt_length = 50;         // the collar's tongue
fit       = 0.3;        // sliding clearance per side; tune per printer

// ---------- wall bracket ----------

plate_w       = 60;
plate_h       = 80;
plate_t       = 10;     // must exceed dt_depth
screw_hole    = 4.5;    // clears a 4 mm screw
channel_floor = 12;     // channel starts this far up

// ---------- mini bracket ----------
// shares plate_w, plate_t and screw_hole with the full bracket

mini_plate_h       = 40;
mini_channel_floor = 8;    // usable channel = mini_plate_h - this

// ---------- drip catcher ----------
// hangs in its own mini bracket below a pot, catches its drainage at
// the drip edge and drops it through a drain hole onto the soil at
// the high edge of the pot below, keeping dirty water off the leaves

catcher_margin     = 15;  // dish extends this far beyond the pot's
                          // drip edge (drips leave at the lowest point)
catcher_wall       = 3;   // dish wall and floor thickness
catcher_lip        = 8;   // freeboard above the floor's high (front) edge
catcher_slope      = 3;   // degrees of floor fall toward the drain
catcher_tongue_len = 32;  // fills the mini bracket's channel exactly
catcher_drain_d    = 8;   // drain hole; generous so dirt cannot block it
catcher_inset      = 10;  // water drops this far inside the lower pot's
                          // high rim
catcher_drop       = 25;  // dish rim this far below the pot's lowest
                          // drip point (sets the preview and the echoed
                          // mounting distance)

// ---------- rendering ----------

$fn = 128;
