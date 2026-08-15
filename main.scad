// main.scad
// Wall garden system: entry point. Open and render this file; pick
// what to see with the switches below (or override from the CLI with
// -D, which beats any assignment in these files).
//
//   openscad -o collar.stl -D 'part="collar"'       -D 'print_ready=true' main.scad
//   openscad -o dish.stl   -D 'part="drip_catcher"' -D 'print_ready=true' main.scad
//
// Layout of the project:
//   config.scad        every parameter, and nothing else
//   lib/dovetail.scad  the joint: tongue and channel, one source of truth
//   parts/*.scad       one file per printable part, each with its ghosts
//   main.scad          part selection, assembly preview, print plates

// ---------- what to render ----------

part        = "both";   // "collar" | "bracket" | "mini_bracket"
                        // | "drip_catcher" | "both"
print_ready = false;    // false = assembled preview, true = laid out flat
show_pot    = true;     // ghost pot in the preview
show_wall   = true;     // ghost wall behind the bracket
show_drip   = true;     // ghost water path through the drip catcher

// ---------- the system ----------

include <config.scad>
include <lib/dovetail.scad>
include <parts/collar.scad>
include <parts/bracket.scad>
include <parts/mini_bracket.scad>
include <parts/drip_catcher.scad>   // needs the collar's ring maths

echo(str("channel used: ", dt_length,
         " of ", plate_h - channel_floor, " mm"));
echo(str("mini channel used: ", catcher_tongue_len,
         " of ", mini_plate_h - mini_channel_floor, " mm"));

// ---------- assembled preview ----------

module assembly() {
    bracket();

    // collar seated on the channel floor
    translate([0, -spine_t, channel_floor]) {
        collar_piece();
        if (show_pot) ghost_pot();
    }

    // drip catcher in its own mini bracket, hung below the pot; the
    // ghost stream shows the water path down to the next pot's soil
    translate([0, 0, -catcher_rise]) {
        drip_catcher();
        translate([0, 0, -mini_channel_floor])
            mini_bracket();
        if (show_drip) ghost_drip();
    }

    if (show_wall)
        %translate([-150, plate_t, -260])
            cube([300, 3, 510]);
}

// ---------- dispatch ----------

if (part == "collar") {
    if (print_ready) collar_print();
    else { collar_piece(); if (show_pot) ghost_pot(); }
}
else if (part == "bracket") {
    if (print_ready) bracket_print();
    else bracket();
}
else if (part == "mini_bracket") {
    if (print_ready) mini_bracket_print();
    else mini_bracket();
}
else if (part == "drip_catcher") {
    if (print_ready) drip_catcher_print();
    else {
        drip_catcher();
        if (show_pot)  ghost_pot_above();
        if (show_drip) ghost_drip();
    }
}
else {
    if (print_ready) {
        collar_print();
        translate([outer_r + plate_w, 0, 0]) bracket_print();
        translate([outer_r + plate_w, plate_h + 15, 0]) mini_bracket_print();
        translate([0, catcher_reach + dish_out_r + 20, 0]) drip_catcher_print();
    } else {
        assembly();
    }
}
