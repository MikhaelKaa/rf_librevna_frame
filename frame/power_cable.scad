// ============================================================
// LibreVNA power cable: Type-C <-> Barrel jack 3.5mm
// Plug modules for assembly + straight cable for preview
// Local axis of each plug: +Y = cable exit direction
// Origin: plug tip (connector entry)
// ============================================================

// --- Type-C side parameters ---
pc_plug_w    = 8.38;   // Type-C plug width (X)
pc_plug_h    = 2.4;    // Type-C plug height (Z)
pc_plug_l    = 7.0;    // plug length (Y)

pc_house_w   = 10.88;  // plug housing width (X)
pc_house_h   = 6.2;    // plug housing height (Z)
pc_house_l   = 15.37;  // housing length (Y)

taper_l      = 10.0;   // tail (strain relief) after the Type-C housing
cable_d      = 3.88;   // cable diameter

// --- Barrel Jack side parameters ---
bj_plug_d    = 3.5;    // barrel jack plug diameter
bj_plug_l    = 8.53;   // barrel jack plug length
bj_house_d   = 6.5;    // barrel jack housing diameter
bj_house_l   = 24.0;   // barrel jack housing length

// --- Overall length (for preview) ---
total_l      = 185.0;

// ============================================================
// Helper modules
// ============================================================

// Stadium cross-section (rounded rectangle), axis along +Y
module _stadium(w, h, len) {
    off_x = max(0, (w - h)) / 2;
    hull() {
        translate([-off_x, 0, 0]) rotate([-90, 0, 0]) cylinder(h=len, d=h, $fn=32);
        translate([ off_x, 0, 0]) rotate([-90, 0, 0]) cylinder(h=len, d=h, $fn=32);
    }
}

// Thin ring (cross-section) for hull transitions
module _ring(dia, y_pos) {
    translate([0, y_pos, 0]) rotate([-90, 0, 0]) cylinder(h=0.2, d=dia, $fn=32);
}

// ============================================================
// PowerPlug_TypeC() - Type-C plug + housing
// Origin: plug tip (connector entry)
// +Y: cable exit direction
// Cable exit point: y = pc_plug_l + pc_house_l + taper_l
// ============================================================
module PowerPlug_TypeC() {
    // Metal plug (from 0 to pc_plug_l)
    color("#999999")
        _stadium(pc_plug_w, pc_plug_h, pc_plug_l + 0.2);

    // Housing + tail (single body)
    color("#2a2a2a")
    union() {
        // Type-C housing (from pc_plug_l to pc_plug_l+pc_house_l)
        translate([0, pc_plug_l, 0])
            _stadium(pc_house_w, pc_house_h, pc_house_l);

        // Tail: smooth taper from housing to cable
        hull() {
            translate([0, pc_plug_l + pc_house_l - 0.2, 0])
                _stadium(pc_house_w, pc_house_h, 0.2);
            _ring(cable_d, pc_plug_l + pc_house_l + taper_l);
        }

        // Short cable section (tail)
        translate([0, pc_plug_l + pc_house_l - 0.2, 0])
            rotate([-90, 0, 0]) cylinder(h = taper_l + 0.4, d = cable_d, $fn=32);
    }
}

// ============================================================
// PowerPlug_Barrel() - barrel jack plug + housing
// Origin: plug tip (connector entry)
// +Y: cable exit direction
// Cable exit point: y = bj_plug_l + bj_house_l
// ============================================================
module PowerPlug_Barrel() {
    // Metal plug (from 0 to bj_plug_l)
    color("#999999")
        translate([0, -0.2, 0])
            rotate([-90, 0, 0]) cylinder(h = bj_plug_l + 0.4, d = bj_plug_d, $fn=32);

    // Barrel jack housing (from bj_plug_l to bj_plug_l+bj_house_l)
    color("#2a2a2a")
        translate([0, bj_plug_l - 0.2, 0])
            rotate([-90, 0, 0]) cylinder(h = bj_house_l + 0.4, d = bj_house_d, $fn=32);
}

// ============================================================
// PowerCable() - straight cable Type-C <-> Barrel jack (185mm)
// Axis along +Y, from 0 to total_l
// ============================================================
module PowerCable() {
    y_tc_exit = pc_plug_l + pc_house_l + taper_l;
    _straight_l = total_l - y_tc_exit - bj_plug_l - bj_house_l;

    PowerPlug_TypeC();

    // Straight cable section
    color("#2a2a2a")
        translate([0, y_tc_exit - 0.2, 0])
            rotate([-90, 0, 0]) cylinder(h = _straight_l + 0.4, d = cable_d, $fn=32);

    // Barrel jack side (tip outward in +Y, housing facing the cable)
    translate([0, total_l, 0])
        rotate([0, 0, 180])
            PowerPlug_Barrel();
}

