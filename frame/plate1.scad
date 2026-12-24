// ============================================================
// PLATE 1 - middle plate, pocket for LibreCAL (rotated 90 deg)
// Module Plate1: renders the plate at Z=0 with tenon pockets.
// Shared parameters and geometry from main.scad (include).
// ============================================================

include <frame_params.scad>   // frame_w/d, plate_t, recess_d, post params, cal_x/cal_y

module Plate1() {
    color("#333333")
    difference() {
        plate_body(frame_corner_r);

        // height = recess_d + 0.1: cutter extends above plate top (avoids Z-fighting)
        translate([cal_x, cal_y, plate_t - recess_d])
            cube([librecal_d + 0.4, librecal_w + 0.4, recess_d + 0.1]);

        // Tenon pockets in the BOTTOM face for the plate0 support posts (same XY grid).
        // Cut from z = -0.1 up to post_pocket_d; stays below the top-face pocket cutters.
        plate_post_pockets();
    }
}

// Standalone preview: render Plate1 at Z=0
Plate1();
