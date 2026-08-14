// lib/dovetail.scad
// The one place that knows the joint. Every accessory that hangs on a
// bracket gets its tongue from here, and the bracket gets its channel
// from here, so a tolerance change propagates everywhere at once.
//
// Coordinate convention: the mouth of the trapezoid is at y = 0 and the
// wide end at y = dt_depth, i.e. +y points into the wall plate. Tongues
// and channels extrude upward in +z.
//
// Include via main.scad (expects dt_* and fit from config.scad).

// cross-section; `extra` grows it for the female side's clearance
module dt_profile(extra = 0, depth_extra = 0) {
    polygon([
        [-(dt_narrow / 2 + extra), 0],
        [  dt_narrow / 2 + extra , 0],
        [  dt_wide   / 2 + extra , dt_depth + depth_extra],
        [-(dt_wide   / 2 + extra), dt_depth + depth_extra]
    ]);
}

// male tongue for accessories
module dt_tongue(length) {
    linear_extrude(length)
        dt_profile();
}

// female channel cutter for the bracket, with the sliding clearance
// baked in. Subtract it from a plate; it extrudes `length` upward.
module dt_channel(length) {
    linear_extrude(length)
        dt_profile(extra = fit, depth_extra = 0.3);
}
