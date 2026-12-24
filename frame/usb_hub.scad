// ============================================================
// USB Hub - 2x Type-C in + 1x Type-C out + 3x Type-A out
// Dimensions from docs/usb_hub.md
// Connectors on long faces (93 x 16), positions along X from edge
// ============================================================

show_preview = true;   // set to false before include in main.scad

// Body dimensions
usbhub_l = 93;     // mm, length (X axis) - longest dim
usbhub_w = 45.67;  // mm, width  (Y axis)
usbhub_h = 16;     // mm, height (Z axis)

// Connector opening sizes (for cable insertion)
typec_open_w = 8.48;   // Type-C opening width
typec_open_h = 2.76;   // Type-C opening height
typec_depth  = 5.68;   // Type-C cutout depth

typea_open_w = 12.7;   // Type-A opening width
typea_open_h = 5.27;   // Type-A opening height
typea_depth  = 10.0;   // Type-A cutout depth

// --- Input side (Y=0 face): 2x Type-C on opposite edges along X ---
// Height from bottom: 9.74 mm, each 18.5mm from its own edge of the 93mm face
hub_in_z = 9.74;
hub_dc_x   = 18.5;              // DC 5V, 18.5 from left edge (X=0)
hub_datain_x = usbhub_l - 18.5; // DATA IN, 18.5 from right edge (X=93)

// --- Output side (Y=usbhub_w face): 1x Type-C + 3x Type-A along X ---
out_z = hub_in_z;
hub_out_tc_x = usbhub_l - 16.5;
hub_out_ta1_x = 16.5;
hub_out_ta2_x = 36.5;
hub_out_ta3_x = 56.5;

module USBHub() {
    difference() {
        // Main body (aluminum)
        color("#C0C0C0")
            cube([usbhub_l, usbhub_w, usbhub_h]);

        typec_r = typec_open_h / 2;               // 1.38 mm radius
        typec_flat = typec_open_w - typec_open_h; // 5.72 mm flat middle section

        // --- Input side (Y=0): Type-C stadium cutouts extending +Y into body ---
        // DC 5V
        translate([hub_dc_x - typec_flat/2, -1, hub_in_z - typec_r])
            cube([typec_flat, typec_depth + 1, typec_open_h]);
        translate([hub_dc_x - typec_flat/2, -1, hub_in_z])
            rotate([-90, 0, 0]) cylinder(h = typec_depth + 1, r = typec_r);
        translate([hub_dc_x + typec_flat/2, -1, hub_in_z])
            rotate([-90, 0, 0]) cylinder(h = typec_depth + 1, r = typec_r);

        // DATA IN
        translate([hub_datain_x - typec_flat/2, -1, hub_in_z - typec_r])
            cube([typec_flat, typec_depth + 1, typec_open_h]);
        translate([hub_datain_x - typec_flat/2, -1, hub_in_z])
            rotate([-90, 0, 0]) cylinder(h = typec_depth + 1, r = typec_r);
        translate([hub_datain_x + typec_flat/2, -1, hub_in_z])
            rotate([-90, 0, 0]) cylinder(h = typec_depth + 1, r = typec_r);

        // --- Output side (Y=usbhub_w): Type-C stadium cutout extending -Y into body ---
        translate([hub_out_tc_x - typec_flat/2, usbhub_w - typec_depth, hub_in_z - typec_r])
            cube([typec_flat, typec_depth + 1, typec_open_h]);
        translate([hub_out_tc_x - typec_flat/2, usbhub_w + 1, hub_in_z])
            rotate([90, 0, 0]) cylinder(h = typec_depth + 1, r = typec_r);
        translate([hub_out_tc_x + typec_flat/2, usbhub_w + 1, hub_in_z])
            rotate([90, 0, 0]) cylinder(h = typec_depth + 1, r = typec_r);

        // --- Output side: 3x Type-A square cutouts extending -Y into body ---
        translate([hub_out_ta1_x - typea_open_w/2, usbhub_w - typea_depth, hub_in_z - typea_open_h/2])
            cube([typea_open_w, typea_depth + 1, typea_open_h]);

        translate([hub_out_ta2_x - typea_open_w/2, usbhub_w - typea_depth, hub_in_z - typea_open_h/2])
            cube([typea_open_w, typea_depth + 1, typea_open_h]);

        translate([hub_out_ta3_x - typea_open_w/2, usbhub_w - typea_depth, hub_in_z - typea_open_h/2])
            cube([typea_open_w, typea_depth + 1, typea_open_h]);
    }
}

// Standalone preview (suppressed when included from main.scad)
if (show_preview) USBHub();
