// ============================================================
// Standalone device previews (open this file directly in OpenSCAD)
// Device files contain only parameters + modules, no top-level geometry
// ============================================================

include <librevna_b6l.scad>   // module LibreVNA_B6L()
include <librecal.scad>       // module LibreCAL()
include <usb_hub.scad>        // module USBHub()
include <usb_isolator.scad>   // module USBIsolator()
include <power_cable.scad>    // module PowerCable(), PowerPlug_TypeC(), PowerPlug_Barrel()
include <data_cable.scad>     // module DataCable(), PowerPlug_TypeA()

PLATE_INCLUDED = true;   // сообщаем плитам: "включены из previews.scad, себя не рисуйте"

include <plate0.scad>         // module Plate0() - bottom plate with pockets for USB Hub + Isolator
include <plate1.scad>         // module Plate1() - middle plate with pocket for LibreCAL
include <plate2.scad>         // module Plate2() - top plate with pocket for LibreVNA B_6L

gap   = 15;             // gap between items (mm)
row_y = frame_d + 35;   // Y start of the device row

// --- Row 1: plates, side by side (Z = 0) ---
Plate0();
translate([frame_w + gap, 0, 0])         Plate1();
translate([2 * (frame_w + gap), 0, 0])   Plate2();

// --- Row 2: devices and cables (resting on Z = 0 plane) ---
x_vna   = 0;
x_cal   = x_vna  + librevna_w + gap;
x_hub   = x_cal  + librecal_w + gap;
x_isol  = x_hub  + usbhub_l   + gap;
x_pcab  = x_isol + usbisol_l  + gap + 10; // extra margin for Type-C plug width
x_dcab  = x_pcab + 25;                    // cables run along Y, only ~11mm wide in X

translate([x_vna, row_y, 0]) LibreVNA_B6L();
translate([x_cal, row_y, 0]) LibreCAL();
translate([x_hub, row_y, 0]) USBHub();

// Isolator rotated 180 deg: rotate about its far corner to stay in positive quadrant
translate([x_isol + usbisol_l, row_y + usbisol_w, 0])
    rotate([0, 0, 180])
        USBIsolator();

// Cables: centered on Z at half plug-house height so they rest on the table (Z = 0)
translate([x_pcab, row_y, pc_house_h / 2]) PowerCable();
translate([x_dcab, row_y, dc_tc_house_h / 2]) DataCable();
