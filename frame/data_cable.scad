// ============================================================
// Датакабель: Type-C <-> USB Type-A, data_total_l мм
// Локальная ось каждого штекера: +Y = направление выхода кабеля
// Оригин: кончик штекера (вход в разъём)
// ============================================================

// --- Параметры Type-C сторона ---
dc_tc_plug_w   = 8.38;   // ширина штекера Type-C (X)
dc_tc_plug_h   = 2.4;    // высота штекера Type-C (Z)
dc_tc_plug_l   = 7.0;    // длина штекера (Y)

dc_tc_house_w  = 10.88;  // ширина корпуса штекера (X)
dc_tc_house_h  = 6.2;    // высота корпуса штекера (Z)
dc_tc_house_l  = 15.37;  // длина корпуса (Y)

dc_tc_taper_l  = 10.0;   // хвостовик после корпуса Type-C
dc_cable_d     = 3.88;   // диаметр кабеля

// --- Параметры USB Type-A сторона ---
ta_plug_w    = 12.0;   // ширина штекера Type-A (X)
ta_plug_h    = 4.55;   // высота штекера Type-A (Z)
ta_plug_l    = 10.0;   // длина металлической части (Y)

ta_house_w   = ta_plug_w + 1.5;   // ширина корпуса (X) = 13.5
ta_house_h   = ta_plug_h + 1.5;   // высота корпуса (Z) = 6.05
ta_house_l   = 17.0;             // длина корпуса (Y)

ta_taper_l   = 12.0;             // хвостовик после корпуса Type-A

// --- Длины кабелей (каждый свой) ---
data_total_l     = 200.0;   // хаб -> LibreVNA / LibreCAL (Cable 2, Cable 3 в main.scad)
data_iso_hub_l   = 300.0;   // изолятор <-> хаб (Cable 4 в main.scad), ~227 мм между концами + запас

// ============================================================
// Вспомогательные модули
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
// DataPlug_TypeC() - штекер Type-C + корпус (для датакабеля)
// Оригин: кончик штекера (вход в разъём)
// +Y: направление выхода кабеля
// Точка выхода кабеля: y = dc_tc_plug_l + dc_tc_house_l + dc_tc_taper_l = 32.37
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
// DataPlug_TypeA() - штекер USB Type-A + корпус (для датакабеля)
// Оригин: кончик штекера (вход в разъём)
// +Y: направление выхода кабеля
// Точка выхода кабеля: y = ta_plug_l + ta_house_l + ta_taper_l = 39.0
// ============================================================
module DataPlug_TypeA() {
    // Металлический штекер (прямоугольное сечение, без скруглений)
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
// DataCable() - прямой кабель Type-C <-> USB Type-A (data_total_l)
// Ось вдоль +Y, от 0 до data_total_l
// ============================================================
module DataCable() {
    y_tc_exit = dc_tc_plug_l + dc_tc_house_l + dc_tc_taper_l;   // 32.37
    y_ta_exit = ta_plug_l + ta_house_l + ta_taper_l;            // 39.0
    _straight_l = data_total_l - y_tc_exit - y_ta_exit;

    DataPlug_TypeC();

    color("#2a2a2a")
        translate([0, y_tc_exit - 0.2, 0])
            rotate([-90, 0, 0]) cylinder(h = _straight_l + 0.4, d = dc_cable_d, $fn=32);

    translate([0, data_total_l, 0])
        rotate([0, 0, 180])
            DataPlug_TypeA();
}
