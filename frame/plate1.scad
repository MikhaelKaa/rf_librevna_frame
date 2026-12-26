// ============================================================
// PLATE 1 - middle plate, pocket for LibreCAL (rotated 90 deg)
// Module Plate1: renders the plate at Z=0 with tenon pockets.
// Shared parameters and geometry come from frame_params.scad (include).
// ============================================================

include <frame_params.scad>   // frame_w/d, plate_t, recess_d, post params, cal_x/cal_y

module Plate1() {
    // render(convexity = 10): OpenCSG (F5 preview) needs the convexity hint at the
    // top level, otherwise the mesh of the difference() is dropped until F6.
    color("#333333")
    render(convexity = 10)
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

        // Wire window: 70 x 60 mm through-cut with rounded corners (r = 5).
        // Width matches the cable window on plate2 above; left edge kept at x=19
        // so the gap to the frame's left edge is unchanged (extends toward +X).
        translate([19, 80, -0.1])
            roundrect(70, 60, 5.0, plate_t + 0.2);

        // Wire window #2: rotated 90 deg (30 x 80 mm), centered at [frame_w/2 + 40, frame_d/2].
        // Purpose: lightening cutout (reduces printed material weight).
        translate([frame_w / 2 + 40, frame_d / 2, -0.1])
            rotate([0, 0, 90])
                translate([-80 / 2, -cable_win_d / 2, 0])
                    roundrect(80, cable_win_d, 5.0, plate_t + 0.2);

        // Wire window #3: under the LibreCAL pocket (rotated footprint librecal_d x librecal_w),
        // each side 7 mm smaller: [librecal_d - 14] x [librecal_w - 14], same center as the pocket.
        translate([cal_x + 7, cal_y + 7, -0.1])
            roundrect(librecal_d - 14, librecal_w - 14, 5.0, plate_t + 0.2);

        // --- Stack strap slots: through-slots for tie-down strap binding all plates ---
        // 3 x 24 mm, centered on the edge, 2 mm from plate edge (left/right/back).
        strap_w = 3.0;   // mm, slot width (perpendicular to edge)
        strap_l = 24.0;  // mm, slot length (along edge)
        strap_edge_gap = 2.0;  // mm, gap from plate edge to nearest slot edge

        // Left and right: long axis along Y, shifted 24 mm toward front (Y=0)
        for (side = [-1, 1]) {
            sx = (side == -1) ? strap_edge_gap : frame_w - strap_edge_gap - strap_w;
            translate([sx, frame_d / 2 - 24 - strap_l / 2, -0.1])
                cube([strap_w, strap_l, plate_t + 0.2]);
        }

        // Back: long axis along X, shifted 15 mm left from center
        sy = frame_d - strap_edge_gap - strap_w;
        translate([frame_w / 2 - 15 - strap_l / 2, sy, -0.1])
            cube([strap_l, strap_w, plate_t + 0.2]);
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

// Standalone render: only draw self when this file is opened directly,
// not when included from main.scad (which sets PLATE_INCLUDED = true).
if (is_undef(PLATE_INCLUDED))
    Plate1();
