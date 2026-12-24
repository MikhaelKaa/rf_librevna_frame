// ============================================================
// USB Isolator (WeAct USB2.0 480M/12M/1.5Mbits 3W)
// Dimensions from docs/usb_isolator.md
// Input : Type-C on X=0 face, centered
// Output: Type-A on X=44 face, centered
// ============================================================

include <typec.scad>   // tc_open_w, tc_open_h, tc_depth

$fn = 64;

usbisol_l = 44;    // mm, length (X axis)
usbisol_w = 29;    // mm, width  (Y axis)
usbisol_h = 12.5;  // mm, height (Z axis)

// Type-A opening sizes
typea_open_w = 12.7;   // Type-A opening width (along Y)
typea_open_h = 5.27;   // Type-A opening height (along Z)
typea_depth  = 10.0;   // Type-A cutout depth into body

// Connector positions (center of each face)
usbisol_in_pos  = [0, usbisol_w/2, usbisol_h/2];        // Type-C input, X=0 face
usbisol_out_pos = [usbisol_l, usbisol_w/2, usbisol_h/2]; // Type-A output, X=44 face

module USBIsolator() {
    difference() {
        color("#C0C0C0")
            cube([usbisol_l, usbisol_w, usbisol_h]);

        // --- Input: Type-C stadium cutout on X=0 face, extending +X into body ---
        typec_r = tc_open_h / 2;               // 1.38 mm radius
        typec_flat = tc_open_w - tc_open_h;    // 5.72 mm flat middle section

        hull() {
            translate([-1, usbisol_in_pos[1] - typec_flat/2, usbisol_in_pos[2]])
                rotate([0, 90, 0]) cylinder(h = tc_depth + 1, r = typec_r);
            translate([-1, usbisol_in_pos[1] + typec_flat/2, usbisol_in_pos[2]])
                rotate([0, 90, 0]) cylinder(h = tc_depth + 1, r = typec_r);
        }

        // --- Output: Type-A rectangular cutout on X=44 face, extending -X into body ---
        translate([usbisol_l - typea_depth, usbisol_out_pos[1] - typea_open_w/2, usbisol_out_pos[2] - typea_open_h/2])
            cube([typea_depth + 1, typea_open_w, typea_open_h]);
    }
}

