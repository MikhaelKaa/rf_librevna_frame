// ============================================================
// LibreCAL - 4x SMA + USB Type-C
// Dimensions from docs/librecal.md
// ============================================================

include <typec.scad>   // tc_open_w, tc_open_h, tc_depth

// Render quality: smooth circles for Type-C / SMA cutouts and connectors
$fn = 64;

// Body dimensions
librecal_w = 60;     // mm, width (X axis)
librecal_d = 73.5;   // mm, depth  (Y axis) - SMA side length
librecal_h = 14.56;  // mm, height (Z axis)

// SMA connector geometry (from docs/librecal.md)
sma_thread_d = 6.27;  // diameter at thread
sma_height   = 6.9;   // protrusion length

// SMA positions along the 73.5mm side, measured from edge opposite USB Type-C (Y=librecal_d)
sma_pos1 = librecal_d - 11;   // 62.5 mm from Y=0
sma_pos2 = librecal_d - 26;   // 47.5 mm from Y=0

// SMA vertical center: 5.4 mm from bottom (docs/librecal.md)
sma_z = 5.4;

// Type-C opening (on end face Y=0, centered in X): tc_open_w/tc_open_h/tc_depth from typec.scad
typec_z      = 4.62;   // center height from bottom (docs/librecal.md)

module LibreCAL() {
    difference() {
        color("#E0E0E0")
            cube([librecal_w, librecal_d, librecal_h]);

        // --- USB Type-C cutout: face Y=0, stadium shape extending +Y into body ---
        // Stadium as hull of two end cylinders: single convex body, no seam artifacts
        typec_r = tc_open_h / 2;
        typec_flat = tc_open_w - tc_open_h;
        tc_cx = librecal_w / 2;

        hull() {
            translate([tc_cx - typec_flat/2, -1, typec_z])
                rotate([-90, 0, 0]) cylinder(h = tc_depth + 1, r = typec_r);
            translate([tc_cx + typec_flat/2, -1, typec_z])
                rotate([-90, 0, 0]) cylinder(h = tc_depth + 1, r = typec_r);
        }
    }

    // --- SMA on face X=0 (PORT1, PORT3): protruding in -X direction ---
    sma_r = sma_thread_d / 2;
    translate([0, sma_pos1, sma_z])
        rotate([0, -90, 0]) cylinder(h = sma_height + 0.5, r = sma_r);
    translate([0, sma_pos2, sma_z])
        rotate([0, -90, 0]) cylinder(h = sma_height + 0.5, r = sma_r);

    // --- SMA on face X=librecal_w (PORT2, PORT4): protruding in +X direction ---
    translate([librecal_w, sma_pos1, sma_z])
        rotate([0, 90, 0]) cylinder(h = sma_height + 0.5, r = sma_r);
    translate([librecal_w, sma_pos2, sma_z])
        rotate([0, 90, 0]) cylinder(h = sma_height + 0.5, r = sma_r);
}

