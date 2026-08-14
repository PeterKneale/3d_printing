// parts/mini_bracket.scad
// A shorter wall bracket on the same dovetail contract, for low-weight
// accessories (tube arms, labels, hooks). Same width and same screw
// spacing as the full bracket, so it shares the drilling pattern, but
// only two screws, side by side at mid-height either side of the
// channel.
//
// Load note: two screws and a shorter channel mean less tongue
// engagement, so hang light things here, not pots.
//
// Include via main.scad (expects config.scad and lib/dovetail.scad).

module mini_bracket() {
    difference() {
        translate([-plate_w / 2, 0, 0])
            cube([plate_w, plate_t, mini_plate_h]);

        // channel, open at the top
        translate([0, 0, mini_channel_floor])
            dt_channel(mini_plate_h);

        // one screw either side, same spacing as the full bracket
        for (x = [-plate_w / 2 + 10, plate_w / 2 - 10])
            translate([x, -1, mini_plate_h / 2])
                rotate([-90, 0, 0])
                    cylinder(h = plate_t + 2, r = screw_hole / 2);
    }
}

// mini bracket in its printing orientation: on its back, channel up
module mini_bracket_print() {
    translate([0, 0, plate_t])
        rotate([-90, 0, 0])
            mini_bracket();
}
