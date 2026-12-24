// ============================================================
// LibreVNA Frame - Main Assembly (v3)
// 3 plates with recessed pockets, components as separate modules
// ============================================================

// Suppress standalone previews in device files
show_preview = false;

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

// --- Frame footprint (driven by largest component: LibreVNA B_6L) ---
frame_w = librevna_w;
frame_d = librevna_d;

// ============================================================
// PLATE 0 - bottom, pockets for USB Hub + Isolator
// ============================================================
difference() {
    cube([frame_w, frame_d, plate_t]);

    hub_x = 5;
    hub_y = (frame_d - usbhub_w) / 2;
    translate([hub_x, hub_y, plate_t - recess_d])
        cube([usbhub_l + 0.4, usbhub_w + 0.4, recess_d]);

    isol_x = hub_x + usbhub_l + 10;
    isol_y = (frame_d - usbisol_w) / 2;
    translate([isol_x, isol_y, plate_t - recess_d])
        cube([usbisol_l + 0.4, usbisol_w + 0.4, recess_d]);
}

// ============================================================
// PLATE 1 - middle, pocket for LibreCAL
// ============================================================
translate([0, 0, z_plate1])
difference() {
    cube([frame_w, frame_d, plate_t]);

    cal_x = (frame_w - librecal_w) / 2;
    cal_y = (frame_d - librecal_d) / 2;
    translate([cal_x, cal_y, plate_t - recess_d])
        cube([librecal_w + 0.4, librecal_d + 0.4, recess_d]);
}

// ============================================================
// PLATE 2 - top, pocket for LibreVNA B_6L
// ============================================================
translate([0, 0, z_plate2])
difference() {
    cube([frame_w, frame_d, plate_t]);

    vna_x = (frame_w - librevna_w) / 2;
    vna_y = (frame_d - librevna_d) / 2;
    translate([vna_x, vna_y, plate_t - recess_d])
        cube([librevna_w + 0.4, librevna_d + 0.4, recess_d]);
}

// ============================================================
// Components (placed via imported modules)
// ============================================================

translate([5, (frame_d - usbhub_w)/2, z_hub])
    USBHub();

translate([5 + usbhub_l + 10, (frame_d - usbisol_w)/2, z_isol])
    USBIsolator();

translate([(frame_w - librecal_w)/2, (frame_d - librecal_d)/2, z_cal])
    LibreCAL();

translate([(frame_w - librevna_w)/2, (frame_d - librevna_d)/2, z_vna])
    LibreVNA_B6L();


