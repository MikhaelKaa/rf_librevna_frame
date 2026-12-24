// ============================================================
// PLATE 2 - top plate, pocket for LibreVNA B_6L
// Module Plate2: renders the plate at Z=0 with tenon pockets.
// Shared parameters and geometry from main.scad (include).
// ============================================================

include <frame_params.scad>   // frame_w/d, plate_t, recess_d, post params, vna_x/vna_rim_f

module Plate2() {
    color("#333333")
    difference() {
        cube([frame_w, frame_d, plate_t]);

        // height = recess_d + 0.1: cutter extends above plate top (avoids Z-fighting)
        translate([vna_x, vna_rim_f, plate_t - recess_d])
            cube([librevna_w + 0.4, librevna_d + 0.4, recess_d + 0.1]);

        // Tenon pockets in the BOTTOM face for the plate0 support posts (same XY grid).
        // Plate2 has no rounded contour: pockets are trimmed at the plate edges.
        plate_post_pockets_trimmed();
    }
}

// Standalone preview: render Plate2 at Z=0
Plate2();
