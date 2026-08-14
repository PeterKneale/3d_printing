// main.scad
// Wall garden system: entry point. Open and render this file; pick
// what to see with the switches below (or override from the CLI with
// -D, which beats any assignment in these files).
//
//   openscad -o collar.stl  -D 'part="collar"'   -D 'print_ready=true' main.scad
//   openscad -o bracket.stl -D 'part="bracket"'  -D 'print_ready=true' main.scad
//   openscad -o arm.stl     -D 'part="tube_arm"' -D 'print_ready=true' main.scad
//
// Layout of the project:
//   config.scad        every parameter, and nothing else
//   lib/dovetail.scad  the joint: tongue and channel, one source of truth
//   parts/*.scad       one file per printable part, each with its ghosts
//   main.scad          part selection, assembly preview, print plates

// ---------- what to render ----------

part        = "both";   // "collar" | "bracket" | "mini_bracket" | "tube_arm" | "both"
print_ready = false;    // false = assembled preview, true = laid out flat
show_pot    = true;     // ghost pot in the preview
show_wall   = true;     // ghost wall behind the bracket
show_tube   = true;     // ghost drip tube through the arm

// ---------- the system ----------

include <config.scad>
include <lib/dovetail.scad>
include <parts/collar.scad>
include <parts/bracket.scad>
include <parts/mini_bracket.scad>
include <parts/tube_arm.scad>

echo(str("channel used: ", dt_length + arm_tongue_len,
         " of ", plate_h - channel_floor, " mm"));

// ---------- assembled preview ----------

module assembly() {
    bracket();

    // collar seated on the channel floor
    translate([0, -spine_t, channel_floor]) {
        collar_piece();
        if (show_pot) ghost_pot();
    }

    // tube arm stacked on the collar's tongue
    translate([0, 0, channel_floor + dt_length]) {
        tube_arm();
        if (show_tube) ghost_tube();
    }

    if (show_wall)
        %translate([-150, plate_t, -150])
            cube([300, 3, 400]);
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
else if (part == "tube_arm") {
    tube_arm();
    if (!print_ready && show_tube) ghost_tube();
}
else {
    if (print_ready) {
        collar_print();
        translate([outer_r + plate_w, 0, 0]) bracket_print();
        translate([outer_r + plate_w, plate_h + 15, 0]) mini_bracket_print();
        translate([-(outer_r + 60), 0, 0]) tube_arm();
    } else {
        assembly();
    }
}
