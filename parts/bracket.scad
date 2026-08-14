// parts/bracket.scad
// The wall plate with the dovetail channel: open at the top, floor at
// channel_floor, four corner screw holes.
//
// Include via main.scad (expects config.scad and lib/dovetail.scad).

module bracket() {
    difference() {
        translate([-plate_w / 2, 0, 0])
            cube([plate_w, plate_t, plate_h]);

        // channel, open at the top
        translate([0, 0, channel_floor])
            dt_channel(plate_h);

        // corner screw holes
        for (x = [-plate_w / 2 + 10, plate_w / 2 - 10],
             z = [12, plate_h - 12])
            translate([x, -1, z])
                rotate([-90, 0, 0])
                    cylinder(h = plate_t + 2, r = screw_hole / 2);
    }
}

// bracket in its printing orientation: on its back, channel up
module bracket_print() {
    translate([0, 0, plate_t])
        rotate([-90, 0, 0])
            bracket();
}
