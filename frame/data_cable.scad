// ============================================================
// Data cable: Type-C <-> USB Type-A, data_total_l mm
// Local axis of each plug: +Y = cable exit direction
// Origin: plug tip (connector entry)
// ============================================================

// --- Type-C side parameters ---
dc_tc_plug_w   = 8.38;   // Type-C plug width (X)
dc_tc_plug_h   = 2.4;    // Type-C plug height (Z)
dc_tc_plug_l   = 7.0;    // plug length (Y)

dc_tc_house_w  = 10.88;  // plug housing width (X)
dc_tc_house_h  = 6.2;    // plug housing height (Z)
dc_tc_house_l  = 15.37;  // housing length (Y)

dc_tc_taper_l  = 10.0;   // tail after the Type-C housing
dc_cable_d     = 3.88;   // cable diameter

// --- USB Type-A side parameters ---
ta_plug_w    = 12.0;   // Type-A plug width (X)
ta_plug_h    = 4.55;   // Type-A plug height (Z)
ta_plug_l    = 10.0;   // metal part length (Y)

ta_house_w   = ta_plug_w + 1.5;   // housing width (X) = 13.5
ta_house_h   = ta_plug_h + 1.5;   // housing height (Z) = 6.05
ta_house_l   = 17.0;             // housing length (Y)

ta_taper_l   = 12.0;             // tail after the Type-A housing

// --- Cable lengths (each its own) ---
data_total_l     = 200.0;   // hub -> LibreVNA / LibreCAL (Cable 2, Cable 3 in main.scad)
data_iso_hub_l   = 300.0;   // isolator <-> hub (Cable 4 in main.scad), ~227 mm between ends + margin

// ============================================================
// Helper modules
// ============================================================

module _dc_stadium(w, h, len) {
    off_x = max(0, (w - h)) / 2;
    hull() {
        translate([-off_x, 0, 0]) rotate([-90, 0, 0]) cylinder(h=len, d=h, $fn=32);
        translate([ off_x, 0, 0]) rotate([-90, 0, 0]) cylinder(h=len, d=h, $fn=32);
    }
}

module _dc_ring(dia, y_pos) {
    translate([0, y_pos, 0]) rotate([-90, 0, 0]) cylinder(h=0.2, d=dia, $fn=32);
}

// ============================================================
// DataPlug_TypeC() - Type-C plug + housing (for data cable)
// Origin: plug tip (connector entry)
// +Y: cable exit direction
// Cable exit point: y = dc_tc_plug_l + dc_tc_house_l + dc_tc_taper_l
// ============================================================
module DataPlug_TypeC() {
    color("#999999")
        _dc_stadium(dc_tc_plug_w, dc_tc_plug_h, dc_tc_plug_l + 0.2);

    color("#2a2a2a")
    union() {
        translate([0, dc_tc_plug_l, 0])
            _dc_stadium(dc_tc_house_w, dc_tc_house_h, dc_tc_house_l);

        hull() {
            translate([0, dc_tc_plug_l + dc_tc_house_l - 0.2, 0])
                _dc_stadium(dc_tc_house_w, dc_tc_house_h, 0.2);
            _dc_ring(dc_cable_d, dc_tc_plug_l + dc_tc_house_l + dc_tc_taper_l);
        }

        translate([0, dc_tc_plug_l + dc_tc_house_l - 0.2, 0])
            rotate([-90, 0, 0]) cylinder(h = dc_tc_taper_l + 0.4, d = dc_cable_d, $fn=32);
    }
}

// ============================================================
// DataPlug_TypeA() - USB Type-A plug + housing (for data cable)
// Origin: plug tip (connector entry)
// +Y: cable exit direction
// Cable exit point: y = ta_plug_l + ta_house_l + ta_taper_l
// ============================================================
module DataPlug_TypeA() {
    // Metal plug (rectangular cross-section, no rounding)
    color("#999999")
        translate([-ta_plug_w/2, 0, -ta_plug_h/2])
            cube([ta_plug_w, ta_plug_l + 0.2, ta_plug_h]);

    color("#2a2a2a")
    union() {
        translate([0, ta_plug_l, 0])
            _dc_stadium(ta_house_w, ta_house_h, ta_house_l);

        hull() {
            translate([0, ta_plug_l + ta_house_l - 0.2, 0])
                _dc_stadium(ta_house_w, ta_house_h, 0.2);
            _dc_ring(dc_cable_d, ta_plug_l + ta_house_l + ta_taper_l);
        }

        translate([0, ta_plug_l + ta_house_l - 0.2, 0])
            rotate([-90, 0, 0]) cylinder(h = ta_taper_l + 0.4, d = dc_cable_d, $fn=32);
    }
}

// ============================================================
// DataCable() - straight cable Type-C <-> USB Type-A (data_total_l)
// Axis along +Y, from 0 to data_total_l
// ============================================================
module DataCable() {
    y_tc_exit = dc_tc_plug_l + dc_tc_house_l + dc_tc_taper_l;
    y_ta_exit = ta_plug_l + ta_house_l + ta_taper_l;
    _straight_l = data_total_l - y_tc_exit - y_ta_exit;

    DataPlug_TypeC();

    color("#2a2a2a")
        translate([0, y_tc_exit - 0.2, 0])
            rotate([-90, 0, 0]) cylinder(h = _straight_l + 0.4, d = dc_cable_d, $fn=32);

    translate([0, data_total_l, 0])
        rotate([0, 0, 180])
            DataPlug_TypeA();
}
