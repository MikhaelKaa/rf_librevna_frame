// ============================================================
// PLATE 2 - top plate, pocket for LibreVNA B_6L
// Module Plate2: renders the plate at Z=0 with tenon pockets.
// Shared parameters and geometry come from frame_params.scad (include).
// ============================================================

include <frame_params.scad>   // frame_w/d, plate_t, recess_d, post params, vna_x/vna_rim_f

module Plate2() {
    // render(convexity = 10): OpenCSG (F5 preview) needs the convexity hint at the
    // top level, otherwise the mesh of the difference() is dropped until F6.
    color("#333333")
    render(convexity = 10)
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

        // Wire window: 40 x 30 mm through-cut with rounded corners (r = 5),
        // centered at [frame_w/2 - 20, frame_d/2 + 50].
        translate([frame_w / 2 - 20 - cable_win_w / 2, frame_d / 2 + 50 - cable_win_d / 2, -0.1])
            roundrect(cable_win_w, cable_win_d, 5.0, plate_t + 0.2);

        // Wire window: under the LibreVNA pocket (footprint librevna_w x librevna_d),
        // each side 7 mm smaller than the VNA footprint: [librevna_w - 14] x [librevna_d - 14], same center.
        translate([vna_x + 7, vna_rim_f + 7, -0.1])
            roundrect(librevna_w - 14, librevna_d - 14, 5.0, plate_t + 0.2);

        // --- Strapping slots: 4 through-slots for tie-down straps (izolenta) ---
        // Slot size: 4 mm wide (X) x 24 mm long (Y), through the full plate thickness.
        // Position: 1 mm gap from LibreVNA body edge, two per side (left/right).
        // Y centers at 1/4 and 3/4 of LibreVNA depth for even distribution.
        strap_slot_w = 3.0;   // mm, slot width along X
        strap_slot_l = 24.0;  // mm, slot length along Y
        strap_gap    = 1.0;   // mm, gap from VNA body edge to nearest slot edge

        for (side = [-1, 1]) {
            // side = -1: left of VNA, side = +1: right of VNA
            sx = (side == -1) ? vna_x - strap_gap - strap_slot_w : vna_x + librevna_w + strap_gap;
            for (frac = [0.25, 0.75]) {
                sy_center = vna_rim_f + frac * librevna_d;
                translate([sx, sy_center - strap_slot_l / 2, -0.1])
                    cube([strap_slot_w, strap_slot_l, plate_t + 0.2]);
            }
        }

        // --- Stack strap slots: through-slots for tie-down strap binding all plates ---
        // 3 x 24 mm, centered on the edge, 2 mm from plate edge (left/right/back).
        stack_strap_w = 3.0;   // mm, slot width (perpendicular to edge)
        stack_strap_l = 24.0;  // mm, slot length (along edge)
        stack_edge_gap = 2.0;  // mm, gap from plate edge to nearest slot edge

        // Left and right: long axis along Y, shifted 24 mm toward front (Y=0)
        for (side = [-1, 1]) {
            sx = (side == -1) ? stack_edge_gap : frame_w - stack_edge_gap - stack_strap_w;
            translate([sx, frame_d / 2 - 24 - stack_strap_l / 2, -0.1])
                cube([stack_strap_w, stack_strap_l, plate_t + 0.2]);
        }

        // Back: long axis along X, shifted 15 mm left from center
        sy = frame_d - stack_edge_gap - stack_strap_w;
        translate([frame_w / 2 - 15 - stack_strap_l / 2, sy, -0.1])
            cube([stack_strap_l, stack_strap_w, plate_t + 0.2]);
    }
}

// Standalone render: only draw self when this file is opened directly,
// not when included from main.scad (which sets PLATE_INCLUDED = true).
if (is_undef(PLATE_INCLUDED))
    Plate2();
