// parts/collar.scad
// The tilted pot collar, plus the derived geometry that positions the
// ring (which the ghost pot and the assembly preview also need).
//
// Include via main.scad (expects config.scad and lib/dovetail.scad).

// ---------- derived values ----------

taper = (pot_top_d - pot_bottom_d) / 2 / pot_h;   // radius gain per mm

// bore sized to grip the pot at seat_depth, tapered to match it
inner_r_top = pot_bottom_d / 2 + taper * seat_depth + grip_clearance;
inner_r_bot = inner_r_top - taper * band_height;
outer_r     = inner_r_top + band_thickness;

// stand the ring off the wall far enough that the pot's bottom-back
// rim clears it by wall_clearance
standoff_auto = max(0,
    wall_clearance - plate_t - face_gap
    - (outer_r - pot_bottom_d / 2) * cos(tilt)
    + (seat_depth - band_height) * sin(tilt));
standoff = standoff_manual >= 0 ? standoff_manual : standoff_auto;

back_z  = outer_r * sin(tilt) + band_height * cos(tilt);
ring_ty = spine_t - face_gap - standoff - outer_r * cos(tilt);
ring_tz = 2 - back_z;

// lift so the flattened collar sits on the bed when printed
collar_lift = -(-ring_ty * sin(tilt) + ring_tz * cos(tilt));

echo(str("grip diameter at ring top: ", inner_r_top * 2, " mm"));
echo(str("standoff: ", standoff, " mm"));

// ---------- geometry ----------

// places children where the tilted ring lives
module ring_xform() {
    translate([0, ring_ty, ring_tz])
        rotate([tilt, 0, 0])
            children();
}

module collar_body() {
    // spine
    translate([-spine_w / 2, 0, 0])
        cube([spine_w, spine_t, dt_length]);

    // the ring, solid for now
    ring_xform()
        cylinder(h = band_height, r = outer_r);

    // web joining the spine to the ring, spanning the standoff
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
            // body, hard-clipped so it can never cross the plate face
            intersection() {
                collar_body();
                translate([-500, spine_t - 999, -500])
                    cube([1000, 999, 1000]);
            }
            // the tongue is the only thing allowed past that plane
            translate([0, spine_t, 0])
                dt_tongue(dt_length);
        }
        // pot-shaped punch: the pot's taper continued upward
        ring_xform()
            translate([0, 0, -1])
                cylinder(h = 140,
                         r1 = inner_r_bot - taper,
                         r2 = inner_r_bot + taper * 140);
    }
}

// collar in its printing orientation: ring flat on the bed
module collar_print() {
    translate([0, 0, collar_lift])
        rotate([-tilt, 0, 0])
            collar_piece();
}

// preview only: the pot, seated (excluded from render and export)
module ghost_pot() {
    %ring_xform()
        translate([0, 0, band_height - seat_depth])
            cylinder(h = pot_h, r1 = pot_bottom_d / 2, r2 = pot_top_d / 2);
}
