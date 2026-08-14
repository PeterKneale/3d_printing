// pot_collar_v5.scad
// Two-piece wall-mounted planter collar with a configurable tilt.
//
// v5 changes:
//  1. The ring bore is now computed from the pot's taper. You describe the
//     pot (bottom diameter, top diameter, height) and how deep it should
//     hang below the ring (`seat_depth`), and the bore comes out right.
//     The bore is also tapered to match the pot for full-surface grip.
//  2. The collar now stands the ring off the wall automatically so the
//     pot's bottom-back edge clears the wall by `wall_clearance` mm. The
//     web stretches to span the longer arm.
//  3. A ghost pot (and a ghost wall) can be shown in the preview to test
//     collisions. They use the % modifier, so they appear in F5 preview
//     but are excluded from F6 render and STL export. Not printable,
//     purely for checking.
//
// Look at the console after F5: it echoes the computed grip diameter,
// the standoff and the achieved wall clearance.

// ---------- what to render ----------

part        = "both";   // "collar" | "bracket" | "both"
print_ready = false;    // false = assembled preview (use this to check fit)
show_pot    = true;     // ghost pot in the preview
show_wall   = true;     // ghost wall behind the bracket

// ---------- the pot (mm) ----------

pot_bottom_d = 110;
pot_top_d    = 120;
pot_h        = 120;

seat_depth     = 70;    // how much pot hangs below the ring's TOP edge
grip_clearance = 0.2;   // radial slack in the bore; note: every extra
                        // 0.1 mm lets this taper sit ~2.4 mm deeper

// ---------- collar and tilt ----------

tilt           = 30;    // how far the pot leans down-and-out
band_height    = 15;
band_thickness = 4;
wall_clearance = 5;     // minimum gap between pot and wall
standoff_manual = -1;   // -1 = auto-compute from wall_clearance

// dovetail joint
dt_narrow = 16;
dt_wide   = 24;
dt_depth  = 6;
dt_length = 50;
fit       = 0.3;        // dovetail sliding clearance per side

// spine
spine_w = 30;
spine_t = 6;

// wall plate
plate_w       = 60;
plate_h       = 80;
plate_t       = 10;
screw_hole    = 4.5;
channel_floor = 12;

face_gap = 0.5;         // gap between collar body and bracket face

$fn = 128;

// ---------- derived values ----------

taper = (pot_top_d - pot_bottom_d) / 2 / pot_h;   // radius gain per mm

// bore sized to grip the pot at seat_depth below its rim contact
inner_r_top = pot_bottom_d / 2 + taper * seat_depth + grip_clearance;
inner_r_bot = inner_r_top - taper * band_height;
outer_r     = inner_r_top + band_thickness;

// standoff so the pot's bottom-back rim clears the wall
standoff_auto = max(0,
    wall_clearance - plate_t - face_gap
    - (outer_r - pot_bottom_d / 2) * cos(tilt)
    + (seat_depth - band_height) * sin(tilt));
standoff = standoff_manual >= 0 ? standoff_manual : standoff_auto;

back_z  = outer_r * sin(tilt) + band_height * cos(tilt);
ring_ty = spine_t - face_gap - standoff - outer_r * cos(tilt);
ring_tz = 2 - back_z;

collar_lift = -(-ring_ty * sin(tilt) + ring_tz * cos(tilt));

echo(str("grip diameter at ring top: ", inner_r_top * 2, " mm"));
echo(str("standoff: ", standoff, " mm"));
echo(str("wall clearance achieved: ",
    plate_t + face_gap + standoff
    + (outer_r - pot_bottom_d / 2) * cos(tilt)
    - (seat_depth - band_height) * sin(tilt), " mm"));

// ---------- shared shapes ----------

module dt_profile(extra = 0, depth_extra = 0) {
    polygon([
        [-(dt_narrow / 2 + extra), 0],
        [  dt_narrow / 2 + extra , 0],
        [  dt_wide   / 2 + extra , dt_depth + depth_extra],
        [-(dt_wide   / 2 + extra), dt_depth + depth_extra]
    ]);
}

module ring_xform() {
    translate([0, ring_ty, ring_tz])
        rotate([tilt, 0, 0])
            children();
}

// ---------- collar piece ----------

module collar_body() {
    translate([-spine_w / 2, 0, 0])
        cube([spine_w, spine_t, dt_length]);

    ring_xform()
        cylinder(h = band_height, r = outer_r);

    // web spans from the spine to the ring, however far the standoff is
    hull() {
        translate([-spine_w / 2, 0, 0])
            cube([spine_w, spine_t, 14]);
        ring_xform()
            translate([-spine_w / 2, inner_r_bot, 0])
                cube([spine_w, outer_r - inner_r_bot, band_height]);
    }
}

module collar_piece() {
    difference() {
        union() {
            intersection() {
                collar_body();
                translate([-500, spine_t - 999, -500])
                    cube([1000, 999, 1000]);
            }
            translate([0, spine_t, 0])
                linear_extrude(dt_length)
                    dt_profile();
        }
        // pot-shaped punch: the pot's taper continued upward, so the
        // web can never block the pot going in or sitting lower
        ring_xform()
            translate([0, 0, -1])
                cylinder(h = 140,
                         r1 = inner_r_bot - taper,
                         r2 = inner_r_bot + taper * 140);
    }
}

// ghost pot, seated in the ring (preview only, excluded from export)
module ghost_pot() {
    %ring_xform()
        translate([0, 0, band_height - seat_depth])
            cylinder(h = pot_h, r1 = pot_bottom_d / 2, r2 = pot_top_d / 2);
}

// ---------- wall bracket (unchanged) ----------

module bracket() {
    difference() {
        translate([-plate_w / 2, 0, 0])
            cube([plate_w, plate_t, plate_h]);

        translate([0, 0, channel_floor])
            linear_extrude(plate_h)
                dt_profile(extra = fit, depth_extra = 0.3);

        for (x = [-plate_w / 2 + 10, plate_w / 2 - 10],
             z = [12, plate_h - 12])
            translate([x, -1, z])
                rotate([-90, 0, 0])
                    cylinder(h = plate_t + 2, r = screw_hole / 2);
    }
}

// ---------- layout ----------

module collar_out() {
    if (print_ready)
        translate([0, 0, collar_lift])
            rotate([-tilt, 0, 0])
                collar_piece();
    else {
        collar_piece();
        if (show_pot) ghost_pot();
    }
}

module bracket_out() {
    if (print_ready)
        translate([0, 0, plate_t])
            rotate([-90, 0, 0])
                bracket();
    else
        bracket();
}

if (part == "collar") collar_out();
else if (part == "bracket") bracket_out();
else {
    if (print_ready) {
        collar_out();
        translate([outer_r + plate_w, 0, 0]) bracket_out();
    } else {
        // assembled: collar seated in the channel, ghosts for testing
        bracket();
        translate([0, -spine_t, channel_floor]) {
            collar_piece();
            if (show_pot) ghost_pot();
        }
        if (show_wall)
            %translate([-150, plate_t, -150])
                cube([300, 3, 400]);
    }
}
