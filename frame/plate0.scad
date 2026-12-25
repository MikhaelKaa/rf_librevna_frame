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

        // Material removal window: free space cutout (95 x 40 mm), X from 10 to 105, centered at [57.5, frame_d/2 + 45]
        // for now - position/orientation TBD.
        translate([10, frame_d / 2 + 45 - 20, -0.1])
            roundrect(95, 40, 5.0, plate_t + 0.2);

        // Material removal window #2: smaller cutout (130 x 25 mm), X from 10 to 140, centered at [75, frame_d/2 - 55]
        // for now - position/orientation TBD.
        translate([10, frame_d / 2 - 55 - 12.5, -0.1])
            roundrect(130, 25, 5.0, plate_t + 0.2);
    }

    // Pocket floors (lighter gray, offset +0.01 to avoid Z-fighting).
    // Hub and isolator pocket floors are cut by their wire windows so the through-holes stay open from above.
    color("#666666")
    difference() {
        translate([hub_x - 0.3, hub_y - 0.3, plate_t - recess_d + 0.01])
            cube([usbhub_l + 0.6, usbhub_w + 0.6, 0.1]);
        translate([hub_x + 7, hub_y + 7, plate_t - recess_d])
            roundrect(usbhub_l - 14, usbhub_w - 14, 5.0, 0.3);
    }
    difference() {
        translate([isol_x - 0.3, isol_y - 0.3, plate_t - recess_d + 0.01])
            cube([usbisol_w + 0.6, usbisol_l + 0.6, 0.1]);
        translate([isol_x + 7, isol_y + 7, plate_t - recess_d])
            roundrect(usbisol_w - 14, usbisol_l - 14, 5.0, 0.3);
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

// Standalone render: рисуем себя только если файл открыт напрямую,
// а не включён из main.scad (там флажок PLATE_INCLUDED = true).
if (is_undef(PLATE_INCLUDED))
    Plate0();
