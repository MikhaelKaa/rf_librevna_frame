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
        translate([cal_x - 0.3, cal_y - 0.3, plate_t - recess_d])
            cube([librecal_d + 0.6, librecal_w + 0.6, recess_d + 0.1]);

        // Thin peg pockets in the BOTTOM face for the plate0 support posts (same XY grid).
        // Cut from z = -0.1 up to peg_h + 0.3; stays below the top-face pocket cutter.
        plate_post_pockets();

        // Thin peg pockets in the TOP face for the plate1 support posts (same grid as
        // plate0, minus front inner-1 which hits the LibreCAL pocket on this plate).
        // Cut from z = plate_t - 0.3 up to plate_t + 0.1; stays above the bottom-face cutters.
        translate([0, 0, plate_t])
            plate1_post_pockets();

        // Wire window: 56 x 60 mm through-cut with rounded corners (r = 5),
        // X [19..75], Y [80..140] - expanded toward zero from original 40x30.
        translate([19, 80, -0.1])
            roundrect(56, 60, 5.0, plate_t + 0.2);

        // Wire window #2: rotated 90 deg (30 x 80 mm), centered at [frame_w/2 + 40, frame_d/2],
        // X [100..130], Y [35..115] - doubled in length along Y.
        translate([frame_w / 2 + 40, frame_d / 2, -0.1])
            rotate([0, 0, 90])
                translate([-80 / 2, -cable_win_d / 2, 0])
                    roundrect(80, cable_win_d, 5.0, plate_t + 0.2);

        // Wire window #3: under the LibreCAL pocket (rotated footprint librecal_d x librecal_w),
        // each side 7 mm smaller: [librecal_d - 14] x [librecal_w - 14], same center as the pocket.
        translate([cal_x + 7, cal_y + 7, -0.1])
            roundrect(librecal_d - 14, librecal_w - 14, 5.0, plate_t + 0.2);
    }

    // Support posts (round, d=5 mm): same perimeter grid as plate0, minus front inner-1
    // which would intersect the LibreCAL pocket (see frame_params.scad).
    // h = gap between plate1 top and plate2 bottom:
    //   base_plate2 - (base_plate1 + plate_t) = (librecal_h - recess_d) + clearance.
    // Post body ends flush with the bottom face of plate2; only the thin peg (peg_h)
    // enters its bottom-face pockets.
    color("#333333")
    translate([0, 0, plate_t])
        plate1_posts(base_plate2 - base_plate1 - plate_t);
}

// Standalone render: рисуем себя только если файл открыт напрямую,
// а не включён из main.scad (там флажок PLATE_INCLUDED = true).
if (is_undef(PLATE_INCLUDED))
    Plate1();
