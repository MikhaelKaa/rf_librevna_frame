// ============================================================
// PLATE 2 - top plate, pocket for LibreVNA B_6L
// Module Plate2: renders the plate at Z=0 with tenon pockets.
// Shared parameters and geometry from main.scad (include).
// ============================================================

include <frame_params.scad>   // frame_w/d, plate_t, recess_d, post params, vna_x/vna_rim_f

module Plate2() {
    color("#333333")
    difference() {
        plate_body(frame_corner_r);

        // height = recess_d + 0.1: cutter extends above plate top (avoids Z-fighting)
        translate([vna_x, vna_rim_f, plate_t - recess_d])
            cube([librevna_w + 0.4, librevna_d + 0.4, recess_d + 0.1]);

        // Thin peg pockets in the BOTTOM face for the plate0 support posts (same XY grid).
        plate_post_pockets();

        // Thin peg pockets in the TOP face for the plate1 support posts (same grid as
        // plate0, minus front inner-1 which hits the LibreCAL pocket on plate1).
        // Cut from z = plate_t - 0.3 up to plate_t + 0.1; stays above the bottom-face cutters.
        translate([0, 0, plate_t])
            plate1_post_pockets();
    }
}
