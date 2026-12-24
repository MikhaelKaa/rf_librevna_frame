// ============================================================
// LibreVNA Frame - Main Assembly (v3)
// 3 plates with recessed pockets, components as separate modules
// Device files contain only parameters + modules; standalone previews live in previews.scad
// ============================================================

// Import device modules + dimensions
include <librevna_b6l.scad>   // librevna_w/d/h, module LibreVNA_B6L()
include <librecal.scad>       // librecal_w/d/h,  module LibreCAL()
include <usb_hub.scad>        // usbhub_l/w/h,    module USBHub()
include <usb_isolator.scad>   // usbisol_l/w/h,   module USBIsolator()
include <cable.scad>          // flexible_cable()
include <power_cable.scad>    // PowerPlug_TypeC, PowerPlug_Barrel + dims
include <data_cable.scad>     // DataPlug_TypeA, DataPlug_TypeC + dims

/* [Assembly] */
// Explode assembly (staircase view to see plate pockets)
exploded_view = false;

// Step between layers when exploded (mm)
explode_offset = 42; // [5:1:300]

/* [Components] */
// Show Plate 0 (bottom)
show_plate0 = true;

// Show Plate 1 (middle)
show_plate1 = true;

// Show Plate 2 (top)
show_plate2 = true;

// Show USB Hub
show_hub = true;

// Show USB Isolator
show_isol = true;

// Show LibreCAL
show_cal = true;

// Show LibreVNA B_6L
show_vna = true;

// Show cables (hub -> VNA power, hub -> VNA USB, hub -> LibreCAL USB)
show_cables = true;

/* [Hidden] */
z_shift = exploded_view ? explode_offset : 0;

e_plate0 = z_shift * 0;
e_hub    = z_shift * 1;
e_isol   = z_shift * 1;
e_plate1 = z_shift * 2;
e_cal    = z_shift * 3;
e_plate2 = z_shift * 4;
e_vna    = z_shift * 5;

// --- Frame parameters ---
plate_t   = 5.0;   // plate thickness (mm)
recess_d  = 2.0;   // component recess depth into plate (mm)
clearance = 0.5;   // gap above component before next plate (mm)

// --- Z positions: base (assembled) + explode offset per layer ---
base_plate0 = 0;
base_hub    = plate_t - recess_d;
base_isol   = plate_t - recess_d;

base_plate1 = plate_t + (usbhub_h - recess_d) + clearance;
base_cal    = base_plate1 + plate_t - recess_d;

base_plate2 = base_plate1 + plate_t + (librecal_h - recess_d) + clearance;
base_vna    = base_plate2 + plate_t - recess_d;

z_plate0 = base_plate0 + e_plate0;
z_hub    = base_hub + e_hub;
z_isol   = base_isol + e_isol;
z_plate1 = base_plate1 + e_plate1;
z_cal    = base_cal + e_cal;
z_plate2 = base_plate2 + e_plate2;
z_vna    = base_vna + e_vna;

// --- Frame footprint (see docs/layout.md, sized for LibreVNA B_6L + margin) ---
frame_w = 150;   // mm, width (X)
frame_d = 150;   // mm, depth (Y)

// --- Component positions (shared across plates) ---
vna_rim_f = 2.0;                          // LibreVNA front rim (mm), Y=0 side
vna_x     = (frame_w - librevna_w) / 2;   // LibreVNA centered X (= 14 mm)

// ============================================================
// PLATE 0 - bottom, pockets for USB Hub + Isolator
// ============================================================
// Plate 0 pocket positions (shared)
hub_x = 4;
hub_y = (frame_d - usbhub_w) / 2;
isol_x = hub_x + usbhub_l + 8;   // row total: 4+93+8+43 = 148 <= frame_w
isol_y = (frame_d - usbisol_w) / 2;

if (show_plate0) {
    color("#333333")
    difference() {
        cube([frame_w, frame_d, plate_t]);

        // height = recess_d + 0.1: cutter extends above plate top (avoids Z-fighting)
        translate([hub_x, hub_y, plate_t - recess_d])
            cube([usbhub_l + 0.4, usbhub_w + 0.4, recess_d + 0.1]);

        translate([isol_x, isol_y, plate_t - recess_d])
            cube([usbisol_l + 0.4, usbisol_w + 0.4, recess_d + 0.1]);
    }

    // Pocket floors (lighter gray, offset +0.01 to avoid Z-fighting)
    color("#666666")
    translate([hub_x, hub_y, plate_t - recess_d + 0.01])
        cube([usbhub_l + 0.4, usbhub_w + 0.4, 0.1]);
    translate([isol_x, isol_y, plate_t - recess_d + 0.01])
        cube([usbisol_l + 0.4, usbisol_w + 0.4, 0.1]);
}

// ============================================================
// PLATE 1 - middle, pocket for LibreCAL (rotated 90 deg, USB faces +X)
// After rotation: footprint is librecal_d x librecal_w in XY
// Aligned to front-left corner of LibreVNA above
// ============================================================
cal_x = vna_x;        // same X as LibreVNA (14 mm from left edge)
cal_y = vna_rim_f;    // same Y as LibreVNA (2 mm from front edge)

if (show_plate1) {
    color("#333333")
    translate([0, 0, z_plate1])
    difference() {
        cube([frame_w, frame_d, plate_t]);

        // height = recess_d + 0.1: cutter extends above plate top (avoids Z-fighting)
        translate([cal_x, cal_y, plate_t - recess_d])
            cube([librecal_d + 0.4, librecal_w + 0.4, recess_d + 0.1]);
    }

    // Pocket floor (lighter gray, offset +0.01 to avoid Z-fighting)
    color("#666666")
    translate([cal_x, cal_y, z_plate1 + plate_t - recess_d + 0.01])
        cube([librecal_d + 0.4, librecal_w + 0.4, 0.1]);
}

// ============================================================
// PLATE 2 - top, pocket for LibreVNA B_6L
// Front rim = vna_rim_f; Port1/Port2 protrude over the front edge
// ============================================================
if (show_plate2) {
    color("#333333")
    translate([0, 0, z_plate2])
    difference() {
        cube([frame_w, frame_d, plate_t]);

        // height = recess_d + 0.1: cutter extends above plate top (avoids Z-fighting)
        translate([vna_x, vna_rim_f, plate_t - recess_d])
            cube([librevna_w + 0.4, librevna_d + 0.4, recess_d + 0.1]);
    }

    // Pocket floor (lighter gray, offset +0.01 to avoid Z-fighting)
    color("#666666")
    translate([vna_x, vna_rim_f, z_plate2 + plate_t - recess_d + 0.01])
        cube([librevna_w + 0.4, librevna_d + 0.4, 0.1]);
}

// ============================================================
// Components (placed via imported modules)
// ============================================================

if (show_hub)
    translate([4, (frame_d - usbhub_w)/2, z_hub])
        USBHub();

if (show_isol)
    translate([4 + usbhub_l + 8, (frame_d - usbisol_w)/2, z_isol])
        USBIsolator();

// Rotated 90 deg CCW: USB faces +X, SMA ports face +/-Y
// Front-left corner aligned to (cal_x, cal_y) = (vna_x, vna_rim_f)
if (show_cal)
    translate([cal_x + librecal_d/2, cal_y + librecal_w/2, z_cal])
        rotate([0, 0, 90])
            translate([-librecal_w/2, -librecal_d/2, 0])
                LibreCAL();

if (show_vna)
    translate([vna_x, vna_rim_f, z_vna])
        LibreVNA_B6L();

// ============================================================
// CABLES - flexible_cable() from cable.scad
// Hub output ports -> device input connectors (docs/cable_map.md)
// ============================================================

if (show_cables && show_hub && show_vna && show_cal) {
    // --- Cable 1: Power (hub port 1 Type-C -> VNA barrel jack 3.5mm) ---
    // Реальные штекеры из power_cable.scad + гибкий участок между хвостовиками.
    // Пластины пока не учитываются: кабель проходит сквозь плоскости plate1/plate2,
    // вырезы под него будут сделаны позже (TODO в docs/layout.md).

    // Type-C штекер: жало вставлено на глубину tc_depth внутрь порта хаба,
    // корпус снаружи выходной панели (+Y), кабель выходит наружу
    pc_tip_y  = hub_y + usbhub_w;                       // грань выходной панели хаба
    pc_exit   = [hub_x + hub_out_tc_x, pc_tip_y - tc_depth + (pc_plug_l + pc_house_l + taper_l), z_hub + hub_in_z];

    translate([hub_x + hub_out_tc_x, pc_tip_y - tc_depth, z_hub + hub_in_z])
        PowerPlug_TypeC();

    // Barrel jack штекер: жало вставлено на глубину power_depth внутрь гнезда VNA,
    // корпус снаружи задней панели (+Y), кабель выходит наружу
    bj_tip_y  = vna_rim_f + librevna_d;                 // задняя панель LibreVNA
    bj_exit   = [vna_x + power_x, bj_tip_y - power_depth + (bj_plug_l + bj_house_l), z_vna + power_z];

    translate([vna_x + power_x, bj_tip_y - power_depth, z_vna + power_z])
        PowerPlug_Barrel();

    // Гибкий участок между точками выхода кабеля из хвостовиков
    flexible_cable(
        p0 = pc_exit, dir0 = [0, 1, 0], pull0 = 25,
        p3 = bj_exit, dir3 = [0, 1, 0], pull3 = 25,
        d = cable_d,
        boot_l = 0,
        cable_color = "#222222"
    );

    // --- Cable 2: Data VNA (hub port 3 Type-A #2 -> VNA USB Type-C) ---
    flexible_cable(
        p0 = [hub_x + hub_out_ta2_x, hub_y + usbhub_w, z_hub + hub_in_z],
        p3 = [vna_x + usb_c_x, vna_rim_f + librevna_d, z_vna + usb_c_z],
        dir0 = [0, 1, 0],
        dir3 = [0, 1, 0],
        d = 3.88,
        boot_l = 12,
        boot_d = 6.5,
        cable_color = "#444444"
    );

    // --- Cable 3: Data LibreCAL (hub port 4 Type-A #3 -> LibreCAL USB Type-C) ---
    flexible_cable(
        p0 = [hub_x + hub_out_ta3_x, hub_y + usbhub_w, z_hub + hub_in_z],
        p3 = [cal_x + librecal_d, cal_y + librecal_w / 2, z_cal + typec_z],
        dir0 = [0, 1, 0],
        dir3 = [1, 0, 0],
        d = 3.88,
        boot_l = 12,
        boot_d = 6.5,
        cable_color = "#444444"
    );
}


