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

// ---------- drip tube arm ----------

tube_od        = 4;     // outside diameter of the drip tube: 3, 4 or 5
tube_reach     = 70;    // plate face to tube centreline
tube_grip      = 0.2;   // extra bore diameter over the tube
arm_tongue_len = 16;    // its share of the channel above the collar
arm_w          = 10;
arm_h          = 8;
clip_size      = 12;
clip_h         = 14;
slot_ratio     = 0.75;  // slot width as a fraction of tube OD

// ---------- rendering ----------

$fn = 128;
