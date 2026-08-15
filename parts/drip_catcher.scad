// parts/drip_catcher.scad
// A shallow dish that hangs in its own mini bracket below a pot and
// catches drainage. Drips leave the tilted pot at its lowest rim
// point, so the dish only spans from just off the wall to a little
// beyond that point. The basin floor is a shallow cone falling to a
// drain hole on the wall side, placed so the water free-falls onto
// the soil just inside the high rim of the pot below: dirty water
// feeds the next pot without ever touching its leaves, and there is
// no tube to block with dirt.
//
// Built in channel coordinates (tongue at y 0..dt_depth, base at
// z = 0) so it is already in its printing orientation: flat, dish up,
// no supports.
//
// Include via main.scad (expects config.scad, lib/dovetail.scad and
// parts/collar.scad, whose ring maths place the pots).

// ---------- derived values ----------

// the tilted pot's lowest rim point, in the frame of the bracket that
// carries it: where drips leave the pot above
drip_y = (ring_ty - spine_t)
       - (pot_bottom_d / 2) * cos(tilt)
       + (seat_depth - band_height) * sin(tilt);
drip_z = (ring_tz + channel_floor)
       - (pot_bottom_d / 2) * sin(tilt)
       - (seat_depth - band_height) * cos(tilt);

// the pot's highest rim point (mouth, wall side): the water from the
// drain should land just inside it on the pot below
pot_high_y = (ring_ty - spine_t)
           + (pot_top_d / 2) * cos(tilt)
           - (band_height - seat_depth + pot_h) * sin(tilt);

// dish extents, as distances out from the plate face: the back edge
// tucks 2 mm into the spine, the front edge clears the drip point by
// catcher_margin
dish_back_out  = spine_t - 2;
dish_front_out = -drip_y + catcher_margin + catcher_wall;
dish_out_r     = (dish_front_out - dish_back_out) / 2;
dish_r         = dish_out_r - catcher_wall;
catcher_reach  = dish_back_out + dish_out_r;  // plate face to dish centre

// the drain sits catcher_inset inside the lower pot's high rim,
// clamped so it stays inside the basin
sump_reach = min(max(-pot_high_y + catcher_inset,
                     catcher_reach - dish_r + catcher_drain_d / 2 + 4),
                 catcher_reach + dish_r - catcher_drain_d / 2 - 4);

// cone floor: apex over the drain, highest at the front rim
apex_z    = catcher_wall;
sump_rise = (dish_r + catcher_reach - sump_reach) * tan(catcher_slope);
dish_h    = apex_z + sump_rise + catcher_lip;

// z from this part's base up to the base of the bracket above, placing
// the dish rim catcher_drop below the pot's drip point
catcher_rise = catcher_drop + dish_h - drip_z;

echo(str("catcher drain: ", catcher_drain_d, " mm hole, ", sump_reach,
         " mm out from the wall, ", catcher_inset,
         " mm inside the lower pot's rim"));
echo(str("catcher: mount its mini bracket top ",
         catcher_rise + mini_channel_floor - mini_plate_h,
         " mm below the pot bracket's bottom edge"));

// ---------- geometry ----------

module catcher_body() {
    // spine backing the tongue, flush with the bracket face
    translate([-spine_w / 2, -spine_t, 0])
        cube([spine_w, spine_t, catcher_tongue_len]);

    // dish, solid; the basin is carved out in drip_catcher()
    translate([0, -catcher_reach, 0])
        cylinder(h = dish_h, r = dish_out_r);

    // brace from the spine down onto the dish's back wall
    hull() {
        translate([-spine_w / 2, -spine_t, 0])
            cube([spine_w, spine_t, catcher_tongue_len]);
        translate([-spine_w / 2, -(catcher_reach - dish_r) - 2, 0])
            cube([spine_w, catcher_wall + 2, dish_h]);
    }
}

module drip_catcher() {
    difference() {
        union() {
            // body, hard-clipped so it can never cross the plate face
            intersection() {
                catcher_body();
                translate([-500, -999, -500])
                    cube([1000, 999, 1000]);
            }
            // the tongue is the only thing allowed past that plane
            dt_tongue(catcher_tongue_len);
        }

        // basin: a shallow cone floor falling to the drain, so water
        // finds it from anywhere in the dish
        intersection() {
            translate([0, -catcher_reach, 0])
                cylinder(h = dish_h + 20, r = dish_r);
            translate([0, -sump_reach, apex_z])
                cylinder(h = 40, r1 = 0,
                         r2 = 40 / tan(max(catcher_slope, 0.1)));
        }

        // the drain hole itself
        translate([0, -sump_reach, -1])
            cylinder(h = apex_z + 4, d = catcher_drain_d);

        // drip ring: a groove around the hole's underside so water
        // detaches and falls, instead of creeping along the base
        translate([0, -sump_reach, 0])
            difference() {
                translate([0, 0, -1])
                    cylinder(h = 2.5, d = catcher_drain_d + 10);
                translate([0, 0, -2])
                    cylinder(h = 5, d = catcher_drain_d + 5);
            }
    }
}

// already modelled flat on the bed, dish up
module drip_catcher_print() {
    drip_catcher();
}

// preview only: the pot overhead, hung from a bracket whose base sits
// catcher_rise above this part's base, to eyeball the drip clearance
module ghost_pot_above() {
    translate([0, -spine_t, catcher_rise + channel_floor])
        ghost_pot();
}

// preview only: the water path, from the pot's drip edge into the
// dish and from the drain down toward the pot below's high side
module ghost_drip() {
    %translate([0, drip_y, catcher_wall])
        cylinder(h = catcher_drop + dish_h - catcher_wall, d = 3);
    %translate([0, -sump_reach, -100])
        cylinder(h = 100, d = 3);
}
