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

        // Thin peg pockets in the BOTTOM face for the plate0 support posts (same XY grid).
        // Cut from z = -0.1 up to peg_h + 0.3; stays below the top-face pocket cutter.
        plate_post_pockets();

        // Thin peg pockets in the TOP face for the plate1 support posts (same grid as
        // plate0, minus front inner-1 which hits the LibreCAL pocket on this plate).
        // Cut from z = plate_t - 0.3 up to plate_t + 0.1; stays above the bottom-face cutters.
        translate([0, 0, plate_t])
            plate1_post_pockets();

        // Wire window: single 40 x 30 mm through-cut with rounded corners (r = 5),
        // centered at [frame_w/2 - 20, frame_d/2 + 50] for now - position/orientation TBD.
        translate([frame_w / 2 - 20 - cable_win_w / 2, frame_d / 2 + 50 - cable_win_d / 2, -0.1])
            roundrect(cable_win_w, cable_win_d, 5.0, plate_t + 0.2);

        // Wire window #2: rotated 90 deg (30 x 40 mm), centered at [frame_w/2 + 40, frame_d/2]
        // for now - position/orientation TBD.
        translate([frame_w / 2 + 40, frame_d / 2, -0.1])
            rotate([0, 0, 90])
                translate([-cable_win_w / 2, -cable_win_d / 2, 0])
                    roundrect(cable_win_w, cable_win_d, 5.0, plate_t + 0.2);

        // Wire window #3: under the LibreCAL pocket (rotated footprint librecal_d x librecal_w),
        // each side 7 mm smaller: [librecal_d - 14] x [librecal_w - 14], same center as the pocket.
        translate([cal_x + 7, cal_y + 7, -0.1])
            roundrect(librecal_d - 14, librecal_w - 14, 5.0, plate_t + 0.2);
    }

    // Support posts (round, d=5 mm): same perimeter grid as plate0, minus front inner-1
    // which would intersect the LibreCAL pocket (see frame_params.scad).
    // h = base_plate2 - base_plate1: post body ends flush with the bottom face of
    // plate2; only the thin peg (peg_h) enters its top-face pockets.
    color("#333333")
    translate([0, 0, plate_t])
        plate1_posts(base_plate2 - base_plate1);
}

// Standalone render: рисуем себя только если файл открыт напрямую,
// а не включён из main.scad (там флажок PLATE_INCLUDED = true).
if (is_undef(PLATE_INCLUDED))
    Plate1();
