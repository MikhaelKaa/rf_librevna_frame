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

LibreVNA_B6L();
translate([140, 0, 0]) LibreCAL();
translate([220, 0, 0]) USBHub();
translate([374, 0, 0]) rotate([0, 0, 180]) USBIsolator();
translate([450, 0, 0]) PowerCable();
translate([680, 0, 0]) DataCable();
