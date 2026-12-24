// ============================================================
// flexible_cable - standalone preview (open this file in OpenSCAD)
// Demo: cables between LibreVNA B_6L ports and USB hub Type-C inputs
// dir0/dir3 = outward normal of each connector face; pull = straight run before bend
// ============================================================

include <cable.scad>
include <librevna_b6l.scad>   // reference dimensions + port positions
include <usb_hub.scad>        // reference dimensions + port positions
include <power_cable.scad>    // module PowerCable()

$fn = 32;

// --- Reference bodies (context only) ---
translate([0, 0, 0])
    color("#C0C0C0") cube([librevna_w, librevna_d, librevna_h]);   // VNA at origin

hub_origin = [4, (150 - usbhub_w)/2, 3.0];
translate(hub_origin)
    color("#888888") cube([usbhub_l, usbhub_w, usbhub_h]);          // USB hub below

// --- Connector exit points + outward face normals ---
// VNA front SMA Port1: face Y=0, protrudes -Y -> normal [0,-1,0]
vna_port1 = [sma_f1_x, -(sma_f_base_d + sma_f_cyl_h), sma_f_z];

// Hub DC input Type-C: face Y=hub_origin[1], opening faces -Y -> normal [0,-1,0]
hub_dc    = [hub_origin[0] + hub_dc_x,     hub_origin[1], hub_origin[2] + hub_in_z];

// VNA back USB Type-C: face Y=librevna_d, protrudes +Y -> normal [0,+1,0]
vna_usbc  = [usb_c_x, librevna_d + tc_depth, usb_c_z];

// Hub output Type-C: face Y=hub_origin[1]+usbhub_w, opening faces +Y -> normal [0,+1,0]
hub_out   = [hub_origin[0] + hub_out_tc_x, hub_origin[1] + usbhub_w, hub_origin[2] + out_z];

// --- Cable 1: VNA front Port1 (-Y) -> Hub DC input (-Y) ---
flexible_cable(
    p0 = vna_port1, dir0 = [0, -1, 0], pull0 = 30,
    p3 = hub_dc,    dir3 = [0, -1, 0], pull3 = 25,
    d = 4.5, boot_l = 12, boot_d = 7, cable_color = "#222222"
);

// --- Cable 2: VNA back USB-C (+Y) -> Hub output Type-C (+Y) ---
flexible_cable(
    p0 = vna_usbc, dir0 = [0, 1, 0], pull0 = 30,
    p3 = hub_out,  dir3 = [0, 1, 0], pull3 = 25,
    d = 4.5, boot_l = 12, boot_d = 7, cable_color = "#3a3a3a"
);

// --- Cable 3: short SMA jumper on VNA back (IN -> OUT), both +Y ---
vna_in  = [sma_b_in_x,  librevna_d + sma_b_base_t + sma_b_cyl_h, sma_b_z];
vna_out = [sma_b_out_x, librevna_d + sma_b_base_t + sma_b_cyl_h, sma_b_z];

flexible_cable(
    p0 = vna_in,  dir0 = [0, 1, 0], pull0 = 25,
    p3 = vna_out, dir3 = [0, 1, 0], pull3 = 25,
    d = 6.0, boot_l = 10, boot_d = 9, cable_color = "#4a4a4a"
);

// --- Cable 4: Power cable (Type-C -> Barrel jack) ---
translate([0, -80, 0])
    PowerCable();

