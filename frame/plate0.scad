// ============================================================
// PLATE 0 - bottom plate, pockets for USB Hub + Isolator
// Module Plate0: renders the plate at Z=0 with support posts.
// Shared parameters and geometry from main.scad (include).
// ============================================================

include <frame_params.scad>   // frame_w/d, plate_t, recess_d, post params, pocket positions

module Plate0() {
    color("#333333")
    difference() {
        plate_body(frame_corner_r);

        // height = recess_d + 0.1: cutter extends above plate top (avoids Z-fighting)
        translate([hub_x, hub_y, plate_t - recess_d])
            cube([usbhub_l + 0.4, usbhub_w + 0.4, recess_d + 0.1]);

        // Isolator rotated 90 deg: footprint is usbisol_w (X) x usbisol_l (Y)
        translate([isol_x, isol_y, plate_t - recess_d])
            cube([usbisol_w + 0.4, usbisol_l + 0.4, recess_d + 0.1]);
    }

    // Pocket floors (lighter gray, offset +0.01 to avoid Z-fighting)
    color("#666666")
    translate([hub_x, hub_y, plate_t - recess_d + 0.01])
        cube([usbhub_l + 0.4, usbhub_w + 0.4, 0.1]);
    translate([isol_x, isol_y, plate_t - recess_d + 0.01])
        cube([usbisol_w + 0.4, usbisol_l + 0.4, 0.1]);

    // Support posts (round, d=5 mm): 4 corners + 2 per edge.
    // Centers on the outer perimeter: outer faces flush with all three plates;
    // corner posts trimmed by the plate contour (plate_2d) in frame_params.scad.
    // See post_positions / plate_posts() in frame_params.scad.
    // h = base_plate1 - plate_t + peg_h: the top peg_h of each post is a thin
    // positioning peg that enters the bottom-face pockets of plate1/plate2 by
    // peg_h; the post body itself ends flush with their bottom face.
    color("#333333")
    translate([0, 0, plate_t])
        plate_posts(base_plate1 - plate_t + peg_h);
}
