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
        translate([vna_x - 0.3, vna_rim_f - 0.3, plate_t - recess_d])
            cube([librevna_w + 0.6, librevna_d + 0.6, recess_d + 0.1]);

        // Thin peg pockets in the BOTTOM face for the plate0 support posts (same XY grid).
        plate_post_pockets();

        // Thin peg pockets in the TOP face for the plate1 support posts (same grid as
        // plate0, minus front inner-1 which hits the LibreCAL pocket on plate1).
        // Cut from z = plate_t - 0.3 up to plate_t + 0.1; stays above the bottom-face cutters.
        translate([0, 0, plate_t])
            plate1_post_pockets();

        // Wire window: same through-cut as in plate1 (40 x 30 mm, rounded corners r = 5),
        // centered at [frame_w/2 - 20, frame_d/2 + 50] for now - position/orientation TBD.
        translate([frame_w / 2 - 20 - cable_win_w / 2, frame_d / 2 + 50 - cable_win_d / 2, -0.1])
            roundrect(cable_win_w, cable_win_d, 5.0, plate_t + 0.2);

        // Wire window: under the LibreVNA pocket (footprint librevna_w x librevna_d),
        // each side 7 mm smaller than the VNA footprint: [librevna_w - 14] x [librevna_d - 14], same center.
        translate([vna_x + 7, vna_rim_f + 7, -0.1])
            roundrect(librevna_w - 14, librevna_d - 14, 5.0, plate_t + 0.2);
    }
}

// Standalone render: рисуем себя только если файл открыт напрямую,
// а не включён из main.scad (там флажок PLATE_INCLUDED = true).
if (is_undef(PLATE_INCLUDED))
    Plate2();
