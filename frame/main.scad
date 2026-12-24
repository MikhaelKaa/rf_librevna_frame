// ============================================================
// LibreVNA Frame - Main Assembly (v3)
// 3 plates with recessed pockets, components as separate modules
// Device files contain only parameters + modules; standalone previews live in previews.scad
// ============================================================

// Import device modules + dimensions
include <librevna_b6l.scad>   // librevna_w/d/h, module LibreVNA_B6L()
include <librecal.scad>       // librecal_w/d/h,  module LibreCAL()
include <usb_hub.scad>        // usbhub_l/w/h,    module USBHub()
include <usb_isolator.scad>   // usbisol_l/w/h,   module USBIsolator()

// --- Frame parameters ---
plate_t   = 5.0;   // plate thickness (mm)
recess_d  = 2.0;   // component recess depth into plate (mm)
clearance = 0.5;   // gap above component before next plate (mm)

// --- Z positions ---
z_plate0 = 0;
z_hub    = z_plate0 + plate_t - recess_d;
z_isol   = z_plate0 + plate_t - recess_d;

z_plate1 = z_plate0 + plate_t + (usbhub_h - recess_d) + clearance;
z_cal    = z_plate1 + plate_t - recess_d;

z_plate2 = z_plate1 + plate_t + (librecal_h - recess_d) + clearance;
z_vna    = z_plate2 + plate_t - recess_d;

// --- Frame footprint (see docs/layout.md, sized for LibreVNA B_6L + margin) ---
frame_w = 150;   // mm, width (X)
frame_d = 150;   // mm, depth (Y)

// --- Component positions (shared across plates) ---
vna_rim_f = 2.0;                          // LibreVNA front rim (mm), Y=0 side
vna_x     = (frame_w - librevna_w) / 2;   // LibreVNA centered X (= 14 mm)

// ============================================================
// PLATE 0 - bottom, pockets for USB Hub + Isolator
// ============================================================
difference() {
    cube([frame_w, frame_d, plate_t]);

    hub_x = 4;
    hub_y = (frame_d - usbhub_w) / 2;
    translate([hub_x, hub_y, plate_t - recess_d])
        cube([usbhub_l + 0.4, usbhub_w + 0.4, recess_d]);

    isol_x = hub_x + usbhub_l + 8;   // row total: 4+93+8+43 = 148 <= frame_w
    isol_y = (frame_d - usbisol_w) / 2;
    translate([isol_x, isol_y, plate_t - recess_d])
        cube([usbisol_l + 0.4, usbisol_w + 0.4, recess_d]);
}

// ============================================================
// PLATE 1 - middle, pocket for LibreCAL (rotated 90 deg, USB faces +X)
// After rotation: footprint is librecal_d x librecal_w in XY
// Aligned to front-left corner of LibreVNA above
// ============================================================
cal_x = vna_x;        // same X as LibreVNA (14 mm from left edge)
cal_y = vna_rim_f;    // same Y as LibreVNA (2 mm from front edge)

translate([0, 0, z_plate1])
difference() {
    cube([frame_w, frame_d, plate_t]);

    translate([cal_x, cal_y, plate_t - recess_d])
        cube([librecal_d + 0.4, librecal_w + 0.4, recess_d]);
}

// ============================================================
// PLATE 2 - top, pocket for LibreVNA B_6L
// Front rim = vna_rim_f; Port1/Port2 protrude over the front edge
// ============================================================
translate([0, 0, z_plate2])
difference() {
    cube([frame_w, frame_d, plate_t]);

    translate([vna_x, vna_rim_f, plate_t - recess_d])
        cube([librevna_w + 0.4, librevna_d + 0.4, recess_d]);
}

// ============================================================
// Components (placed via imported modules)
// ============================================================

translate([4, (frame_d - usbhub_w)/2, z_hub])
    USBHub();

translate([4 + usbhub_l + 8, (frame_d - usbisol_w)/2, z_isol])
    USBIsolator();

// Rotated 90 deg CCW: USB faces +X, SMA ports face +/-Y
// Front-left corner aligned to (cal_x, cal_y) = (vna_x, vna_rim_f)
translate([cal_x + librecal_d/2, cal_y + librecal_w/2, z_cal])
    rotate([0, 0, 90])
        translate([-librecal_w/2, -librecal_d/2, 0])
            LibreCAL();

translate([vna_x, vna_rim_f, z_vna])
    LibreVNA_B6L();


