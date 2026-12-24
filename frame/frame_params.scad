// ============================================================
// Frame parameters and shared modules (no assembly)
// Included by main.scad and plate0/1/2.scad
// ============================================================

include <librevna_b6l.scad>   // librevna_w/d/h, module LibreVNA_B6L()
include <librecal.scad>       // librecal_w/d/h,  module LibreCAL()
include <usb_hub.scad>        // usbhub_l/w/h,    module USBHub()
include <usb_isolator.scad>   // usbisol_l/w/h,   module USBIsolator()

// --- Frame parameters ---
plate_t     = 5.0;   // plate thickness (mm)
recess_d    = 2.0;   // component recess depth into plate (mm)
clearance   = 0.5;   // gap above component before next plate (mm)
frame_bot_r = 3.0;   // bottom plate corner radius (mm), vertical edges
frame_mid_r = 5.0;   // middle plate corner radius (mm), vertical edges

// --- Frame footprint (see docs/layout.md, sized for LibreVNA B_6L + margin) ---
frame_w = 150;   // mm, width (X)
frame_d = 150;   // mm, depth (Y)

// Plate body: rounded rectangle (XY) extruded to plate_t, sized frame_w x frame_d from origin [0,0].
module plate_body(cr) {
    linear_extrude(height = plate_t, center = false, convexity = 10)
        offset(r = cr, $fn = 32)
            translate([cr, cr])
                square([frame_w - 2 * cr, frame_d - 2 * cr], center = false);
}

// --- Support posts: along the bottom plate contour (5x5 mm), every 20 mm ---
post_w        = 5.0;   // post width (mm), both axes
post_step     = 20.0;  // spacing between posts (mm)
post_corner_r = 1.5;   // corner radius for posts (mm)

// Post-tenon / pocket fit:
post_pocket_d = 2.5;   // mm, tenon depth into upper plates (from bottom face)
post_clear    = 0.25;  // mm per side, fit clearance for printed parts

module post(h) {
    linear_extrude(height = h, center = false)
        offset(r = post_corner_r, $fn = 16)
            translate([post_corner_r, post_corner_r])
                square([post_w - 2 * post_corner_r, post_w - 2 * post_corner_r], center = false);
}

module plate_posts(h) {
    for (x = [2:post_step:frame_w - 2]) {
        translate([x, 0, 0]) post(h);
        translate([x, frame_d - post_w, 0]) post(h);
    }
    for (y = [post_w + post_step:post_step:frame_d - post_w - post_step]) {
        translate([0, y, 0]) post(h);
        translate([frame_w - post_w, y, 0]) post(h);
    }
}

module post_pocket() {
    linear_extrude(height = post_pocket_d + 0.1, center = false)
        offset(r = post_clear, $fn = 16)
            translate([post_corner_r, post_corner_r])
                square([post_w - 2 * post_corner_r, post_w - 2 * post_corner_r], center = false);
}

module plate_post_pockets() {
    for (x = [2:post_step:frame_w - 2]) {
        translate([x, 0, -0.1]) post_pocket();
        translate([x, frame_d - post_w, -0.1]) post_pocket();
    }
    for (y = [post_w + post_step:post_step:frame_d - post_w - post_step]) {
        translate([0, y, -0.1]) post_pocket();
        translate([frame_w - post_w, y, -0.1]) post_pocket();
    }
}

module plate_post_pockets_trimmed() {
    intersection() {
        cube([frame_w + 0.2, frame_d + 0.2, post_pocket_d + 0.3]);
        translate([0.1, 0.1, -0.1])
            plate_post_pockets();
    }
}

// --- Z positions: base (assembled) ---
base_plate0 = 0;
base_hub    = plate_t - recess_d;
base_isol   = plate_t - recess_d;

base_plate1 = plate_t + (usbhub_h - recess_d) + clearance;
base_cal    = base_plate1 + plate_t - recess_d;

base_plate2 = base_plate1 + plate_t + (librecal_h - recess_d) + clearance;
base_vna    = base_plate2 + plate_t - recess_d;

// --- Component positions (shared across plates) ---
vna_rim_f = 2.0;                          // LibreVNA front rim (mm), Y=0 side
vna_x     = (frame_w - librevna_w) / 2;   // LibreVNA centered X (= 14 mm)

// Plate 0 pocket positions (shared)
hub_x = vna_x;   // left edge aligned with LibreVNA / LibreCAL (= 14)
hub_y = vna_rim_f + librevna_d - 20 - usbhub_w;   // output face 20mm short of LibreVNA back edge
isol_x = hub_x + usbhub_l + 8;   // row total: 14+93+8+27 = 142 <= frame_w
isol_y = hub_y + usbhub_w;  // Type-A output face (min Y after rot270) flush with hub output face (+Y)

// Plate 1 pocket position: LibreCAL rotated 90 deg, footprint librecal_d x librecal_w
cal_x = vna_x;        // same X as LibreVNA (14 mm from left edge)
cal_y = vna_rim_f;    // same Y as LibreVNA (2 mm from front edge)
