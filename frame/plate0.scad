// ============================================================
// PLATE 0 - bottom plate, pockets for USB Hub + Isolator
// Module Plate0: renders the plate at Z=0 with support posts.
// Shared parameters and geometry come from frame_params.scad (include).
// ============================================================

include <frame_params.scad>   // frame_w/d, plate_t, recess_d, post params, pocket positions

module Plate0() {
    // render(convexity = 10): OpenCSG (F5 preview) needs the convexity hint at the
    // top level, otherwise the mesh of the difference() is dropped until F6.
    color("#333333")
    render(convexity = 10)
    difference() {
        plate_body(frame_corner_r);

        // height = recess_d + 0.1: cutter extends above plate top (avoids Z-fighting)
        translate([hub_x - 0.3, hub_y - 0.3, plate_t - recess_d])
            cube([usbhub_l + 0.6, usbhub_w + 0.6, recess_d + 0.1]);

        // Isolator rotated 90 deg: footprint is usbisol_w (X) x usbisol_l (Y)
        translate([isol_x - 0.3, isol_y - 0.3, plate_t - recess_d])
            cube([usbisol_w + 0.6, usbisol_l + 0.6, recess_d + 0.1]);

        // Wire window: under the USB Hub pocket, each side 7 mm smaller than the hub
        // footprint (usbhub_l x usbhub_w): [usbhub_l - 14] x [usbhub_w - 14], same center.
        translate([hub_x + 7, hub_y + 7, -0.1])
            roundrect(usbhub_l - 14, usbhub_w - 14, 5.0, plate_t + 0.2);

        // Wire window: under the USB Isolator pocket, each side 7 mm smaller than the
        // isolator footprint (usbisol_w x usbisol_l): [usbisol_w - 14] x [usbisol_l - 14], same center.
        translate([isol_x + 7, isol_y + 7, -0.1])
            roundrect(usbisol_w - 14, usbisol_l - 14, 5.0, plate_t + 0.2);

        // Material removal window: free-space cutout (95 x 40 mm).
        translate([10, frame_d / 2 + 45 - 20, -0.1])
            roundrect(95, 40, 5.0, plate_t + 0.2);

        // Material removal window #2: free-space cutout (130 x 25 mm).
        translate([10, frame_d / 2 - 55 - 12.5, -0.1])
            roundrect(130, 25, 5.0, plate_t + 0.2);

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

    // Pocket floors (lighter gray, offset +0.01 to avoid Z-fighting).
    // Hub and isolator pocket floors are cut by their wire windows so the through-holes stay open from above.
    color("#666666")
    difference() {
        translate([hub_x - 0.3, hub_y - 0.3, plate_t - recess_d + 0.01])
            cube([usbhub_l + 0.6, usbhub_w + 0.6, 0.1]);
        // cutter extends 0.1 below the pocket floor bottom face (avoids coplanar faces)
        translate([hub_x + 7, hub_y + 7, plate_t - recess_d - 0.1])
            roundrect(usbhub_l - 14, usbhub_w - 14, 5.0, 0.4);
    }
    difference() {
        translate([isol_x - 0.3, isol_y - 0.3, plate_t - recess_d + 0.01])
            cube([usbisol_w + 0.6, usbisol_l + 0.6, 0.1]);
        // cutter extends 0.1 below the pocket floor bottom face (avoids coplanar faces)
        translate([isol_x + 7, isol_y + 7, plate_t - recess_d - 0.1])
            roundrect(usbisol_w - 14, usbisol_l - 14, 5.0, 0.4);
    }

    // Support posts (round, d=5 mm): 4 corners + 2 per edge.
    // Corner posts inset by frame_corner_r to clear rounded plate corners;
    // inner posts at 1/4 and 3/4 of the full span for symmetric layout.
    // See post_positions / plate_posts() in frame_params.scad.
    // h = base_plate1 - plate_t: post body ends flush with the bottom face of
    // plate1/plate2; only the thin peg (peg_h) enters their bottom-face pockets.
    color("#333333")
    translate([0, 0, plate_t])
        plate_posts(base_plate1 - plate_t);
}

// Standalone render: only draw self when this file is opened directly,
// not when included from main.scad (which sets PLATE_INCLUDED = true).
if (is_undef(PLATE_INCLUDED))
    Plate0();
