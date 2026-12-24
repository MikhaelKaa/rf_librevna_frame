// ============================================================
// USB Hub - 2x Type-C in + 1x Type-C out + 3x Type-A out
// Dimensions from docs/usb_hub.md
// Connectors on long faces (93 x 16), positions along X from edge
// ============================================================

include <typec.scad>   // tc_open_w, tc_open_h, tc_depth

// Render quality: smooth circles for Type-C cutouts and connectors
$fn = 64;

// Body dimensions
usbhub_l = 93;     // mm, length (X axis) - longest dim
usbhub_w = 45.67;  // mm, width  (Y axis)
usbhub_h = 16;     // mm, height (Z axis)

// Type-A opening sizes (for cable insertion)
typea_open_w = 12.7;   // Type-A opening width
typea_open_h = 5.27;   // Type-A opening height
typea_depth  = 10.0;   // Type-A cutout depth

// --- Input side (Y=0 face): 2x Type-C on opposite edges along X ---
// Height from bottom: 9.74 mm, each 18.5mm from its own edge of the 93mm face
hub_in_z = 9.74;
hub_dc_x   = usbhub_l - 18.5; // DC 5V, 18.5 from right edge (X=93)
hub_datain_x = 18.5;          // DATA IN, 18.5 from left edge (X=0)

// --- Output side (Y=usbhub_w face): 1x Type-C + 3x Type-A along X ---
out_z = hub_in_z;
hub_out_tc_x = 16.5;   // Type-C, X=16.5 (right edge when viewed from outside)
hub_out_ta1_x = 36.5;  // Type-A #1, next after Type-C
hub_out_ta2_x = 56.5;  // Type-A #2
hub_out_ta3_x = 76.5;  // Type-A #3, X=93-16.5 (left edge)

// --- Подсветка портов (для проверки перепутанных мест) ---
// true = вставить цветные блоки внутрь каждого разъёма
hub_port_markers = true;

module USBHub() {
    difference() {
        // Main body (aluminum)
        color("#C0C0C0")
            cube([usbhub_l, usbhub_w, usbhub_h]);

        typec_r = tc_open_h / 2;               // 1.38 mm radius
        typec_flat = tc_open_w - tc_open_h;    // 5.72 mm flat middle section

        // --- Input side (Y=0): Type-C stadium cutouts extending +Y into body ---
        // Stadiums as hull of two end cylinders: single convex body per opening
        // DC 5V
        hull() {
            translate([hub_dc_x - typec_flat/2, -1, hub_in_z])
                rotate([-90, 0, 0]) cylinder(h = tc_depth + 1, r = typec_r);
            translate([hub_dc_x + typec_flat/2, -1, hub_in_z])
                rotate([-90, 0, 0]) cylinder(h = tc_depth + 1, r = typec_r);
        }

        // DATA IN
        hull() {
            translate([hub_datain_x - typec_flat/2, -1, hub_in_z])
                rotate([-90, 0, 0]) cylinder(h = tc_depth + 1, r = typec_r);
            translate([hub_datain_x + typec_flat/2, -1, hub_in_z])
                rotate([-90, 0, 0]) cylinder(h = tc_depth + 1, r = typec_r);
        }

        // --- Output side (Y=usbhub_w): Type-C stadium cutout extending -Y into body ---
        hull() {
            translate([hub_out_tc_x - typec_flat/2, usbhub_w + 1, hub_in_z])
                rotate([90, 0, 0]) cylinder(h = tc_depth + 1, r = typec_r);
            translate([hub_out_tc_x + typec_flat/2, usbhub_w + 1, hub_in_z])
                rotate([90, 0, 0]) cylinder(h = tc_depth + 1, r = typec_r);
        }

        // --- Output side: 3x Type-A square cutouts extending -Y into body ---
        translate([hub_out_ta1_x - typea_open_w/2, usbhub_w - typea_depth, hub_in_z - typea_open_h/2])
            cube([typea_open_w, typea_depth + 1, typea_open_h]);

        translate([hub_out_ta2_x - typea_open_w/2, usbhub_w - typea_depth, hub_in_z - typea_open_h/2])
            cube([typea_open_w, typea_depth + 1, typea_open_h]);

        translate([hub_out_ta3_x - typea_open_w/2, usbhub_w - typea_depth, hub_in_z - typea_open_h/2])
            cube([typea_open_w, typea_depth + 1, typea_open_h]);
    }

    // --- Цветные блоки внутри вырезов (включаются флагом hub_port_markers) ---
    if (hub_port_markers) {
        // Входной торец (Y=0): DC 5V = красный, DATA IN = синий
        color("#FF3030") translate([hub_dc_x - tc_open_w/2, 0.5, hub_in_z - tc_open_h/2]) cube([tc_open_w, tc_depth, tc_open_h]);
        color("#3060FF") translate([hub_datain_x - tc_open_w/2, 0.5, hub_in_z - tc_open_h/2]) cube([tc_open_w, tc_depth, tc_open_h]);

        // Выходной торец (Y=usbhub_w): Type-C = зелёный, Type-A #1..#3 = жёлтый/оранжевый/пурпурный
        color("#30C030") translate([hub_out_tc_x - tc_open_w/2, usbhub_w - tc_depth, hub_in_z - tc_open_h/2]) cube([tc_open_w, tc_depth, tc_open_h]);
        color("#FFD000") translate([hub_out_ta1_x - typea_open_w/2, usbhub_w - typea_depth, hub_in_z - typea_open_h/2]) cube([typea_open_w, typea_depth, typea_open_h]);
        color("#FF8000") translate([hub_out_ta2_x - typea_open_w/2, usbhub_w - typea_depth, hub_in_z - typea_open_h/2]) cube([typea_open_w, typea_depth, typea_open_h]);
        color("#C030C0") translate([hub_out_ta3_x - typea_open_w/2, usbhub_w - typea_depth, hub_in_z - typea_open_h/2]) cube([typea_open_w, typea_depth, typea_open_h]);
    }
}

