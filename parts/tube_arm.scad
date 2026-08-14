// parts/tube_arm.scad
// Drip-irrigation arm: a short tongue that stacks in the channel above
// the collar's tongue, an arm reaching out over the pot, and a C-clip
// that a soft tube pushes into sideways.
//
// Built in channel coordinates (tongue at y 0..dt_depth, base at z = 0)
// so it is already in its printing orientation: flat, no supports.
//
// Include via main.scad (expects config.scad and lib/dovetail.scad).

module tube_arm() {
    bar_len = tube_reach - clip_size / 2;
    difference() {
        union() {
            // short tongue, same joint as everything else
            dt_tongue(arm_tongue_len);
            // arm bar out to the clip
            translate([-arm_w / 2, -bar_len, 0])
                cube([arm_w, bar_len, arm_h]);
            // clip block around the tube position
            translate([-clip_size / 2, -(tube_reach + clip_size / 2), 0])
                cube([clip_size, clip_size, clip_h]);
        }
        // tube bore, vertical
        translate([0, -tube_reach, -1])
            cylinder(h = clip_h + 2, d = tube_od + tube_grip);
        // push-in slot from the front face to the bore
        translate([-tube_od * slot_ratio / 2, -(tube_reach + clip_size), -1])
            cube([tube_od * slot_ratio, clip_size, clip_h + 2]);
    }
}

// preview only: the drip tube running through the clip
module ghost_tube() {
    %translate([0, -tube_reach, -40])
        cylinder(h = 220, d = tube_od);
}
