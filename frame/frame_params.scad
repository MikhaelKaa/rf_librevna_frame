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
frame_corner_r = 5.0; // unified corner radius for all plates (mm), vertical edges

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

// --- Support posts: round, 4 corners + 2 per edge, evenly spaced along each side ---
post_d        = 5.0;   // post diameter (mm)

// Post peg / pocket fit:
peg_d         = 2.0;   // mm, round peg diameter on top of each post
peg_h         = 2.0;   // mm, peg height (= depth into upper plate bottom face)
post_clear    = 0.15;  // mm per side, fit clearance for printed parts

// Posts sit flush with the outer edges of the plate (no margin). The corner posts
// are inset by frame_corner_r along each edge so they clear the rounded plate corners.
module post(h) {
    cylinder(h = h, r = post_d / 2, $fn = 32);
}

// Round peg on top of a post: enters the upper plate bottom face by peg_h.
module post_peg() {
    translate([0, 0, 0])
        cylinder(h = peg_h, r = peg_d / 2, $fn = 32);
}

// Post + round peg as one unit: both centered at [0,0], so they can never drift apart.
module post_with_peg(h) {
    post(h);
    translate([0, 0, h]) post_peg();
}

// Post positions (XY), one shared list for posts on plate0 and peg pockets in
// the bottom faces of plate1/plate2: 4 corners + 2 per edge, evenly spaced.
// Each side has 3 posts total (corner-to-corner span divided into 3 equal gaps).
post_positions = [
    // Front edge (Y=0): corner posts inset by frame_corner_r, two inner posts at 1/3 and 2/3 of the usable span
    [frame_corner_r, post_d / 2],                                                                                          // front-left corner
    [frame_corner_r + (frame_w - 2 * frame_corner_r) / 3, post_d / 2],                                                     // front inner-1
    [frame_corner_r + 2 * (frame_w - 2 * frame_corner_r) / 3, post_d / 2],                                                 // front inner-2
    [frame_w - post_d - frame_corner_r, post_d / 2],                                                                       // front-right corner
    // Back edge (Y=frame_d-post_d): same layout
    [frame_corner_r, frame_d - post_d / 2],                                                                           // back-left corner
    [frame_corner_r + (frame_w - 2 * frame_corner_r) / 3, frame_d - post_d / 2],                                      // back inner-1
    [frame_corner_r + 2 * (frame_w - 2 * frame_corner_r) / 3, frame_d - post_d / 2],                                  // back inner-2
    [frame_w - post_d - frame_corner_r, frame_d - post_d / 2],                                                        // back-right corner
    // Left edge (X=0): two posts at 1/3 and 2/3 of the usable span between corners
    [post_d / 2, frame_corner_r + (frame_d - 2 * frame_corner_r) / 3],                                                     // left inner-1
    [post_d / 2, frame_corner_r + 2 * (frame_d - 2 * frame_corner_r) / 3],                                                 // left inner-2
    // Right edge (X=frame_w-post_d): two posts at 1/3 and 2/3 of the usable span between corners
    [frame_w - post_d / 2, frame_corner_r + (frame_d - 2 * frame_corner_r) / 3],                                      // right inner-1
    [frame_w - post_d / 2, frame_corner_r + 2 * (frame_d - 2 * frame_corner_r) / 3]                                   // right inner-2
];

module plate_posts(h) {
    for (p = post_positions)
        translate([p[0], p[1], 0]) post_with_peg(h);
}

// Round peg pockets in the upper plate bottom face: same XY grid as plate_posts().
module post_peg_pocket() {
    translate([0, 0, -0.1])
        cylinder(h = peg_h + 0.1, r = peg_d / 2 + post_clear, $fn = 32);
}

module plate_post_pockets() {
    for (p = post_positions)
        translate([p[0], p[1], 0]) post_peg_pocket();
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
