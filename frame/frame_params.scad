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

// Rounded rectangle (XY), size w x d from origin [0,0], corner radius r.
// Extruded to height h (center = false). Used for through-cut windows etc.
module roundrect(w, d, r, h) {
    linear_extrude(height = h, center = false, convexity = 10)
        offset(r = r, $fn = 32)
            translate([r, r])
                square([w - 2 * r, d - 2 * r], center = false);
}

// --- Support posts: round, 4 corners + 2 per edge, evenly spaced along each side ---
post_d        = 5.0;   // post diameter (mm)

// Post peg / pocket fit:
peg_d         = 2.8;   // mm, thin positioning peg on top of each post
peg_h         = 2.0;   // mm, peg height (= depth into upper plate bottom face)
post_clear    = 0.4;   // mm per side, assembly clearance for printed parts

// Posts sit flush with the outer edges of the plate: centers on the perimeter,
// so each post spans [c - post_d/2, c + post_d/2] and its outer face lands exactly
// on x = 0 / y = 0 / x = frame_w / y = frame_d. Corner posts are inset by
// frame_corner_r along each edge so they clear the rounded plate corners;
// inner posts at 1/4 and 3/4 of the full span for symmetric layout.
module post(h) {
    cylinder(h = h, r = post_d / 2, $fn = 32);
}

// Thin positioning peg on top of a post: enters the upper plate bottom face by peg_h.
// Corner posts shift the peg center inward (peg_corner_inset per axis) so the
// cylindrical peg stays fully inside the corner area and does not cross the edge.
module post_peg(peg_shift = [0, 0]) {
    translate([peg_shift[0], peg_shift[1], 0])
        cylinder(h = peg_h, r = peg_d / 2, $fn = 32);
}

// Post + thin peg as one unit: both centered at [0,0] (or shifted for corners).
module post_with_peg(h, peg_shift = [0, 0]) {
    post(h);
    translate([0, 0, h]) post_peg(peg_shift);
}

// Post positions (XY), one shared list for posts on plate0 and peg pockets in
// the bottom faces of plate1/plate2: 4 corners + 2 per edge, evenly spaced.
// Each side has 3 posts total (corner-to-corner span divided into 3 equal gaps).
post_positions = [
    // Front edge (Y=0): corner posts inset by frame_corner_r, two inner posts at 1/3 and 2/3 of the usable span
    [frame_corner_r, post_d / 2],                                                                                          // front-left corner
    [frame_w / 4, post_d / 2],                                                                                             // front inner-1
    [3 * frame_w / 4, post_d / 2],                                                                                        // front inner-2
    [frame_w - frame_corner_r, post_d / 2],                                                                                // front-right corner
    // Back edge (Y=frame_d): same layout
    [frame_corner_r, frame_d - post_d / 2],                                                                                // back-left corner
    [frame_w / 4, frame_d - post_d / 2],                                                                                   // back inner-1
    [3 * frame_w / 4, frame_d - post_d / 2],                                                                               // back inner-2
    [frame_w - frame_corner_r, frame_d - post_d / 2],                                                                      // back-right corner
    // Left edge (X=0): two posts at 1/4 and 3/4 of the span between corners
    [post_d / 2, frame_d / 4],                                                                                             // left inner-1
    [post_d / 2, 3 * frame_d / 4],                                                                                        // left inner-2
    // Right edge (X=frame_w): two posts at 1/4 and 3/4 of the span between corners
    [frame_w - post_d / 2, frame_d / 4],                                                                                   // right inner-1
    [frame_w - post_d / 2, 3 * frame_d / 4]                                                                                // right inner-2
];

// Peg shift for the four corner posts: moved inward from the plate corner so the
// thin peg stays fully inside the post area.
peg_corner_inset = 0.5;   // mm per axis, inset of corner peg center from the post outer edge

function is_corner(p) = (p[0] == frame_corner_r || p[0] == frame_w - frame_corner_r) && (p[1] == post_d / 2 || p[1] == frame_d - post_d / 2);

// --- Plate 1 posts: same grid, minus positions that hit the LibreCAL pocket ---
// LibreCAL footprint on plate1 (rotated 90 deg): X [cal_x, cal_x + librecal_d] = [14, 87.5],
// Y [cal_y, cal_y + librecal_w] = [2, 62]. A post conflicts if its body (r = post_d/2)
// intersects that rectangle: X in [11.5, 90] AND Y in [-0.5, 64.5]. Only front inner-1
// (37.5, 2.5) satisfies both; all other positions clear the pocket on at least one axis.
plate1_post_positions = [
    [frame_corner_r, post_d / 2],                                                                                          // front-left corner
    [3 * frame_w / 4, post_d / 2],                                                                                        // front inner-2 (X=112.5 > cal_x + librecal_d)
    [frame_w - frame_corner_r, post_d / 2],                                                                               // front-right corner
    [frame_corner_r, frame_d - post_d / 2],                                                                               // back-left corner
    [frame_w / 4, frame_d - post_d / 2],                                                                                   // back inner-1 (Y=147.5 > cal_y + librecal_w)
    [3 * frame_w / 4, frame_d - post_d / 2],                                                                               // back inner-2
    [frame_w - frame_corner_r, frame_d - post_d / 2],                                                                      // back-right corner
    [post_d / 2, frame_d / 4],                                                                                             // left inner-1 (X=2.5 < cal_x)
    [post_d / 2, 3 * frame_d / 4],                                                                                        // left inner-2
    [frame_w - post_d / 2, frame_d / 4],                                                                                  // right inner-1 (X=147.5 > cal_x + librecal_d)
    [frame_w - post_d / 2, 3 * frame_d / 4]                                                                               // right inner-2
];

// Peg shift for the four corner posts kept on plate1 (all four corners are in the list).
function is_plate1_corner(p) = (p[0] == frame_corner_r || p[0] == frame_w - frame_corner_r) && (p[1] == post_d / 2 || p[1] == frame_d - post_d / 2);

// Peg shift vector for a plate1 post position: inward by peg_corner_inset on both
// axes for corner posts, [0,0] otherwise.
function plate1_peg_shift_for(p) = is_plate1_corner(p) ? [sign(frame_w / 2 - p[0]) * peg_corner_inset, sign(frame_d / 2 - p[1]) * peg_corner_inset] : [0, 0];

// Plate 1 posts + thin pegs (same layout as plate_posts(), minus front inner-1).
module plate1_posts(h) {
    for (p = plate1_post_positions)
        translate([p[0], p[1], 0]) post_with_peg(h, plate1_peg_shift_for(p));
}

// Blind peg pockets in the plate2 bottom face: same XY grid as plate1_posts().
module plate1_peg_pocket(peg_shift = [0, 0]) {
    translate([peg_shift[0], peg_shift[1], -0.1])
        cylinder(h = peg_h + 0.3, r = peg_d / 2 + post_clear, $fn = 32);
}

module plate1_post_pockets() {
    for (p = plate1_post_positions)
        translate([p[0], p[1], 0]) plate1_peg_pocket(plate1_peg_shift_for(p));
}

// Peg shift vector for a given post position: inward by peg_corner_inset on both
// axes for corner posts, [0,0] otherwise.
function peg_shift_for(p) = is_corner(p) ? [sign(frame_w / 2 - p[0]) * peg_corner_inset, sign(frame_d / 2 - p[1]) * peg_corner_inset] : [0, 0];

// Plate outline (XY), same rounded rectangle as plate_body() but flat.
module plate_2d(cr) {
    offset(r = cr, $fn = 32)
        translate([cr, cr])
            square([frame_w - 2 * cr, frame_d - 2 * cr], center = false);
}

// All posts + thin pegs, no CSG trim (fast render). Outer faces stay flush with
// the plate edges; corner posts are inset by frame_corner_r to clear rounded corners.
module plate_posts(h) {
    for (p = post_positions)
        translate([p[0], p[1], 0]) post_with_peg(h, peg_shift_for(p));
}

// Blind pocket in the upper plate bottom face: same XY grid as plate_posts().
// Depth = peg_h + 0.3 (guaranteed entry after printing), radius = peg_d/2 + post_clear.
module post_peg_pocket(peg_shift = [0, 0]) {
    translate([peg_shift[0], peg_shift[1], -0.1])
        cylinder(h = peg_h + 0.3, r = peg_d / 2 + post_clear, $fn = 32);
}

module plate_post_pockets() {
    for (p = post_positions)
        translate([p[0], p[1], 0]) post_peg_pocket(peg_shift_for(p));
}

// --- Z positions: base (assembled) ---
base_plate0 = 0;
base_hub    = plate_t - recess_d;
base_isol   = plate_t - recess_d;

base_plate1 = plate_t + (usbhub_h - recess_d) + clearance;
base_cal    = base_plate1 + plate_t - recess_d;

base_plate2 = base_plate1 + plate_t + (librecal_h - recess_d) + clearance;
base_vna    = base_plate2 + plate_t - recess_d;

// --- Plate 1 wire window: single through-cut for the cables running between
// hub output face and LibreCAL / LibreVNA connectors (see docs/cable_map.md).
cable_win_w = 40.0;   // mm, window width along X
cable_win_d = 30.0;   // mm, window depth along Y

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
