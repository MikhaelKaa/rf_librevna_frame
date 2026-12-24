// ============================================================
// Кабель питания LibreVNA: Type-C <-> Barrel jack 3.5mm
// Модули штекеров для сборки + прямой кабель для preview
// Локальная ось каждого штекера: +Y = направление выхода кабеля
// Оригин: кончик штекера (вход в разъём)
// ============================================================

// --- Параметры Type-C сторона ---
pc_plug_w    = 8.38;   // ширина штекера Type-C (X)
pc_plug_h    = 2.4;    // высота штекера Type-C (Z)
pc_plug_l    = 7.0;    // длина штекера (Y)

pc_house_w   = 10.88;  // ширина корпуса штекера (X)
pc_house_h   = 6.2;    // высота корпуса штекера (Z)
pc_house_l   = 15.37;  // длина корпуса (Y)

taper_l      = 10.0;   // хвостовик (strain relief) после корпуса Type-C
cable_d      = 3.88;   // диаметр кабеля

// --- Параметры Barrel Jack сторона ---
bj_plug_d    = 3.5;    // диаметр штекера barrel jack
bj_plug_l    = 8.53;   // длина штекера barrel jack
bj_house_d   = 6.5;    // диаметр корпуса barrel jack
bj_house_l   = 24.0;   // длина корпуса barrel jack

// --- Общая длина (для preview) ---
total_l      = 185.0;

// ============================================================
// Вспомогательные модули
// ============================================================

// Stadium-сечение (скругленный прямоугольник), ось вдоль +Y
module _stadium(w, h, len) {
    off_x = max(0, (w - h)) / 2;
    hull() {
        translate([-off_x, 0, 0]) rotate([-90, 0, 0]) cylinder(h=len, d=h, $fn=32);
        translate([ off_x, 0, 0]) rotate([-90, 0, 0]) cylinder(h=len, d=h, $fn=32);
    }
}

// Тонкое кольцо (сечение) для hull-переходов
module _ring(dia, y_pos) {
    translate([0, y_pos, 0]) rotate([-90, 0, 0]) cylinder(h=0.2, d=dia, $fn=32);
}

// ============================================================
// PowerPlug_TypeC() - штекер Type-C + корпус
// Оригин: кончик штекера (вход в разъём)
// +Y: направление выхода кабеля
// Точка выхода кабеля: y = pc_plug_l + pc_house_l + taper_l
// ============================================================
module PowerPlug_TypeC() {
    // Металлический штекер (от 0 до pc_plug_l)
    color("#999999")
        _stadium(pc_plug_w, pc_plug_h, pc_plug_l + 0.2);

    // Корпус + хвостовик (единое тело)
    color("#2a2a2a")
    union() {
        // Корпус Type-C (от pc_plug_l до pc_plug_l+pc_house_l)
        translate([0, pc_plug_l, 0])
            _stadium(pc_house_w, pc_house_h, pc_house_l);

        // Хвостовик: плавное сужение от корпуса к кабелю
        hull() {
            translate([0, pc_plug_l + pc_house_l - 0.2, 0])
                _stadium(pc_house_w, pc_house_h, 0.2);
            _ring(cable_d, pc_plug_l + pc_house_l + taper_l);
        }

        // Короткий участок кабеля (хвостовик)
        translate([0, pc_plug_l + pc_house_l - 0.2, 0])
            rotate([-90, 0, 0]) cylinder(h = taper_l + 0.4, d = cable_d, $fn=32);
    }
}

// ============================================================
// PowerPlug_Barrel() - штекер barrel jack + корпус
// Оригин: кончик штекера (вход в разъём)
// +Y: направление выхода кабеля
// Точка выхода кабеля: y = bj_plug_l + bj_house_l
// ============================================================
module PowerPlug_Barrel() {
    // Металлический штекер (от 0 до bj_plug_l)
    color("#999999")
        translate([0, -0.2, 0])
            rotate([-90, 0, 0]) cylinder(h = bj_plug_l + 0.4, d = bj_plug_d, $fn=32);

    // Корпус barrel jack (от bj_plug_l до bj_plug_l+bj_house_l)
    color("#2a2a2a")
        translate([0, bj_plug_l - 0.2, 0])
            rotate([-90, 0, 0]) cylinder(h = bj_house_l + 0.4, d = bj_house_d, $fn=32);
}

// ============================================================
// PowerCable() - прямой кабель Type-C <-> Barrel jack (185mm)
// Ось вдоль +Y, от 0 до total_l
// ============================================================
module PowerCable() {
    y_tc_exit = pc_plug_l + pc_house_l + taper_l;   // 32.37
    _straight_l = total_l - y_tc_exit - bj_plug_l - bj_house_l;
    // _straight_l = 185 - 32.37 - 8.53 - 24 = 120.1mm

    PowerPlug_TypeC();

    // Прямой участок кабеля
    color("#2a2a2a")
        translate([0, y_tc_exit - 0.2, 0])
            rotate([-90, 0, 0]) cylinder(h = _straight_l + 0.4, d = cable_d, $fn=32);

    // Barrel jack сторона (жало наружу в +Y, корпус навстречу кабелю)
    translate([0, total_l, 0])
        rotate([0, 0, 180])
            PowerPlug_Barrel();
}

