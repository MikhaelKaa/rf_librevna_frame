// ============================================================
// LibreVNA Rev. B_6L - 4x SMA + USB Type-C + Power
// Material: aluminum
// Dimensions from docs/librevna_b6l.md
// Coordinate system: X=width, Y=depth(front-back), Z=thickness(up)
// Front panel = face at y=0 (connectors protrude in -Y)
// Back panel  = face at y=librevna_d (connectors protrude in +Y)
// ============================================================

show_preview = true;   // set to false before include in main.scad

// Body dimensions (rounded values)
librevna_w = 122;    // mm, width (X axis)
librevna_d = 99;     // mm, depth  (Y axis), front-to-back
librevna_h = 15;     // mm, thickness (Z axis)

// --- Front panel SMA (Port1, Port2): face y=0, protrude in -Y ---
sma_f_base_w = 9.45;   // base width (X)
sma_f_base_h = 7.88;   // base height (Z)
sma_f_base_d = 1.75;   // base protrusion beyond face (Y)
sma_f_cyl_d  = 6.48;   // cylinder diameter at thread
sma_f_cyl_h  = 7.82;   // cylinder length beyond base

// Front SMA positions: X along panel, Z centered in thickness
sma_f1_x = 12.5;                    // Port1: 12.5mm from left edge
sma_f2_x = librevna_w - 12.5;      // Port2: 12.5mm from right edge (= 109.5)
sma_f_z  = librevna_h / 2;          // 7.5mm from bottom (spec: mid-thickness)

// --- Back panel SMA (IN, OUT): face y=librevna_d, protrude in +Y ---
sma_b_base_s = 6.42;   // base square side
sma_b_base_t = 1.7;    // base protrusion beyond face (Y)
sma_b_cyl_d  = 6.24;   // cylinder diameter at thread
sma_b_cyl_h  = 7.84;   // cylinder length beyond base

// Back SMA positions: X from right edge, Z centered in thickness
sma_b_in_x  = librevna_w - 11;      // IN: 11mm from right (from spec)
sma_b_out_x = librevna_w - 27;      // OUT: 27mm from right (from spec)
sma_b_z     = librevna_h / 2;       // centered in thickness

// --- USB Type-C (back panel, face y=librevna_d) ---
typec_open_w = 8.48;   // stadium width (X)
typec_open_h = 2.76;   // stadium height (Z)
typec_depth  = 5.68;   // cutout depth into body (Y)
usb_c_x      = 64.26;  // from left edge (from spec)
usb_c_z      = 9.18;   // center height from bottom plane (from spec)

// --- Power connector DC barrel jack 3.5x1.35 (back panel, face y=librevna_d) ---
power_od    = 3.5;     // outer plug diameter (mm)
power_depth = 8.0;     // cutout depth into body (Y)
power_x     = 50.0;    // from left edge (from spec)
power_z     = 10.25;   // center height from bottom plane (from spec)

module LibreVNA_B6L() {
    difference() {
        // Main body - aluminum
        color("#C0C0C0")
            cube([librevna_w, librevna_d, librevna_h]);

        // --- USB Type-C cutout: back face (y=librevna_d), stadium extending into body ---
        typec_r = typec_open_h / 2;
        typec_flat = typec_open_w - typec_open_h;

        // Flat center of stadium
        translate([usb_c_x - typec_flat/2, librevna_d - typec_depth, usb_c_z - typec_r])
            cube([typec_flat, typec_depth + 0.5, typec_open_h]);
        // Left semicircle end
        translate([usb_c_x - typec_flat/2, librevna_d - typec_depth, usb_c_z])
            rotate([-90, 0, 0]) cylinder(h = typec_depth + 0.5, r = typec_r);
        // Right semicircle end
        translate([usb_c_x + typec_flat/2, librevna_d - typec_depth, usb_c_z])
            rotate([-90, 0, 0]) cylinder(h = typec_depth + 0.5, r = typec_r);

        // --- Power connector cutout: back face (y=librevna_d), circular hole ---
        translate([power_x, librevna_d - power_depth, power_z])
            rotate([-90, 0, 0]) cylinder(h = power_depth + 0.5, r = power_od / 2);
    }

    // --- Front SMA Port1: base + cylinder protruding in -Y from front face (y=0) ---
    sma_f_r = sma_f_cyl_d / 2;
    translate([sma_f1_x - sma_f_base_w/2, -sma_f_base_d, sma_f_z - sma_f_base_h/2])
        cube([sma_f_base_w, sma_f_base_d, sma_f_base_h]);
    translate([sma_f1_x, -sma_f_base_d, sma_f_z])
        rotate([90, 0, 0]) cylinder(h = sma_f_cyl_h + 0.5, r = sma_f_r);

    // --- Front SMA Port2: base + cylinder protruding in -Y from front face (y=0) ---
    translate([sma_f2_x - sma_f_base_w/2, -sma_f_base_d, sma_f_z - sma_f_base_h/2])
        cube([sma_f_base_w, sma_f_base_d, sma_f_base_h]);
    translate([sma_f2_x, -sma_f_base_d, sma_f_z])
        rotate([90, 0, 0]) cylinder(h = sma_f_cyl_h + 0.5, r = sma_f_r);

    // --- Back SMA IN: base + cylinder protruding in +Y from back face (y=librevna_d) ---
    sma_b_r = sma_b_cyl_d / 2;
    translate([sma_b_in_x - sma_b_base_s/2, librevna_d, sma_b_z - sma_b_base_s/2])
        cube([sma_b_base_s, sma_b_base_t, sma_b_base_s]);
    translate([sma_b_in_x, librevna_d + sma_b_base_t, sma_b_z])
        rotate([-90, 0, 0]) cylinder(h = sma_b_cyl_h + 0.5, r = sma_b_r);

    // --- Back SMA OUT: base + cylinder protruding in +Y from back face (y=librevna_d) ---
    translate([sma_b_out_x - sma_b_base_s/2, librevna_d, sma_b_z - sma_b_base_s/2])
        cube([sma_b_base_s, sma_b_base_t, sma_b_base_s]);
    translate([sma_b_out_x, librevna_d + sma_b_base_t, sma_b_z])
        rotate([-90, 0, 0]) cylinder(h = sma_b_cyl_h + 0.5, r = sma_b_r);
}

// Standalone preview (suppressed when included from main.scad)
if (show_preview) LibreVNA_B6L();
