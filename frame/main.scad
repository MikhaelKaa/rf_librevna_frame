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

// Show cable: Power (hub port 1 Type-C -> VNA barrel jack)
show_cable_power = true;

// Show cable: Data VNA (hub port 2 Type-A #1 -> VNA USB Type-C)
show_cable_vna_usb = true;

// Show cable: Data LibreCAL (hub port 4 Type-A #3 -> LibreCAL USB Type-C)
show_cable_cal_usb = true;

// Show cable: Data Isolator (hub DATA IN Type-C -> USB Isolator output Type-A)
show_cable_isol = true;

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
plate_t    = 5.0;   // plate thickness (mm)
recess_d   = 2.0;   // component recess depth into plate (mm)
clearance  = 0.5;   // gap above component before next plate (mm)
frame_bot_r = 3.0;  // bottom plate corner radius (mm), vertical edges
frame_mid_r = 5.0;  // middle plate corner radius (mm), vertical edges

// Plate body: rounded rectangle (XY) extruded to plate_t, sized frame_w x frame_d from origin [0,0].
// Shrink the base square by cr on each side and shift it in by [cr, cr]
// so that offset(r=cr) expands it back out to exactly frame_w x frame_d.
module plate_body(cr) {
    // convexity = 10: declared on linear_extrude (not on offset) so the
    // boolean difference() with post pockets below does not emit a warning.
    linear_extrude(height = plate_t, center = false, convexity = 10)
        offset(r = cr, $fn = 32)
            translate([cr, cr])
                square([frame_w - 2 * cr, frame_d - 2 * cr], center = false);
}

// --- Support posts: along the bottom plate contour (5x5 mm), every 20 mm ---
post_w        = 5.0;   // post width (mm), both axes
post_step     = 20.0;  // spacing between posts (mm)
post_corner_r = 1.5;   // corner radius for posts (mm)

// Post-tenon / pocket fit:
// post_pocket_d - depth of the tenon recess cut into the BOTTOM face of plate1/plate2
//                (posts from plate0 enter these pockets, pinning the layers).
//                Must stay below plate_t so it never breaks through the top face.
// post_clear    - assembly clearance per side for 3D printing: pocket XY is
//                offset(r = post_clear) around the post contour.
post_pocket_d = 2.5;   // mm, tenon depth into upper plates (from bottom face)
post_clear    = 0.25;  // mm per side, fit clearance for printed parts

// Post with rounded vertical edges: shrink base square by post_corner_r, shift in, then offset out
module post(h) {
    linear_extrude(height = h, center = false)
        offset(r = post_corner_r, $fn = 16)
            translate([post_corner_r, post_corner_r])
                square([post_w - 2 * post_corner_r, post_w - 2 * post_corner_r], center = false);
}

// Posts on the two long edges (Y=0 and Y=max), X from 2 to frame_w-2 step 20:
//   x = 2, 22, ..., 142 -> 8 per edge (16 total)
// Posts on the two short edges (X=0 and X=max), Y from post_w+post_step to
// frame_d-post_w-post_step step 20 (corners already covered by long-edge posts):
//   y = 25, 45, ..., 125 -> 6 per edge (12 total)
module plate_posts(h) {
    for (x = [2:post_step:frame_w - 2]) {
        translate([x, 0, 0]) post(h);
        translate([x, frame_d - post_w, 0]) post(h);
    }
    for (y = [post_w + post_step:post_step:frame_d - post_w - post_step]) {
        translate([0, y, 0]) post(h);
        translate([frame_w - post_w, y, 0]) post(h);
    }
}

// Tenon pocket in the bottom face of plate1/plate2 for one support post.
// Same XY grid as plate_posts; XY is offset(r = post_clear) around the post
// contour (post_clear per side) so printed tenons slide into the pockets.
// The cutter starts at z = -0.1 (below the plate bottom face, avoids Z-fighting)
// and rises to z = post_pocket_d; it must stay below the top recess cutters
// (z >= plate_t - recess_d), so post_pocket_d < plate_t - recess_d is required.
module post_pocket() {
    linear_extrude(height = post_pocket_d + 0.1, center = false)
        offset(r = post_clear, $fn = 16)
            translate([post_corner_r, post_corner_r])
                square([post_w - 2 * post_corner_r, post_w - 2 * post_corner_r], center = false);
}

// Tenon pockets along the contour (same grid as plate_posts), cut from z = -0.1.
module plate_post_pockets() {
    for (x = [2:post_step:frame_w - 2]) {
        translate([x, 0, -0.1]) post_pocket();
        translate([x, frame_d - post_w, -0.1]) post_pocket();
    }
    for (y = [post_w + post_step:post_step:frame_d - post_w - post_step]) {
        translate([0, y, -0.1]) post_pocket();
        translate([frame_w - post_w, y, -0.1]) post_pocket();
    }
}

// Plate2 is a plain cube (no rounded contour): trim the tenon pockets at its
// edges by intersecting with the plate footprint (slightly oversized in Z).
module plate_post_pockets_trimmed() {
    intersection() {
        cube([frame_w + 0.2, frame_d + 0.2, post_pocket_d + 0.3]);
        translate([0.1, 0.1, -0.1])
            plate_post_pockets();
    }
}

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
// Isolator rotated 90 deg: footprint in XY is usbisol_w x usbisol_l
hub_x = vna_x;   // left edge aligned with LibreVNA / LibreCAL (= 14)
hub_y = vna_rim_f + librevna_d - 20 - usbhub_w;   // output face 20mm short of LibreVNA back edge
isol_x = hub_x + usbhub_l + 8;   // row total: 14+93+8+27 = 142 <= frame_w
isol_y = hub_y + usbhub_w;  // Type-A output face (min Y after rot270) flush with hub output face (+Y)

if (show_plate0) {
    color("#333333")
    difference() {
        plate_body(frame_bot_r);

        // height = recess_d + 0.1: cutter extends above plate top (avoids Z-fighting)
        translate([hub_x, hub_y, plate_t - recess_d])
            cube([usbhub_l + 0.4, usbhub_w + 0.4, recess_d + 0.1]);

        // Isolator rotated 90 deg: footprint is usbisol_w (X) x usbisol_l (Y)
        translate([isol_x, isol_y, plate_t - recess_d])
            cube([usbisol_w + 0.4, usbisol_l + 0.4, recess_d + 0.1]);
    }

    // Pocket floors (lighter gray, offset +0.01 to avoid Z-fighting)
    color("#666666")
    translate([hub_x, hub_y, plate_t - recess_d + 0.01])
        cube([usbhub_l + 0.4, usbhub_w + 0.4, 0.1]);
    translate([isol_x, isol_y, plate_t - recess_d + 0.01])
        cube([usbisol_w + 0.4, usbisol_l + 0.4, 0.1]);
}

// --- Support posts along the contour (5x5 mm, every 20 mm) ---
// Stands on plate0 top; the top post_pocket_d of each post is a tenon that
// enters the bottom-face pockets of plate1/plate2. Kept OUTSIDE the show_plate0
// block: in OpenSCAD a module call inside an if() body is ignored (only its
// parameters are evaluated), so posts would not render there.
if (show_plate0) {
    color("#333333")
    translate([0, 0, plate_t])
        // h = base_plate1 - plate_t + post_pocket_d: the top part of each post
        // is a tenon that enters the bottom-face pockets of plate1 by post_pocket_d;
        // in exploded view it protrudes below plate1 by exactly post_clear*2 per side.
        plate_posts(base_plate1 - plate_t + post_pocket_d);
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
        plate_body(frame_mid_r);

        // height = recess_d + 0.1: cutter extends above plate top (avoids Z-fighting)
        translate([cal_x, cal_y, plate_t - recess_d])
            cube([librecal_d + 0.4, librecal_w + 0.4, recess_d + 0.1]);

        // Tenon pockets in the BOTTOM face for the plate0 support posts (same XY grid).
        // Cut from z = -0.1 up to post_pocket_d; stays below the top-face pocket cutters.
        plate_post_pockets();
    }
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

        // Tenon pockets in the BOTTOM face for the plate0 support posts (same XY grid).
        // Plate2 has no rounded contour: pockets are trimmed at the plate edges.
        plate_post_pockets_trimmed();
    }
}

// ============================================================
// Components (placed via imported modules)
// ============================================================

if (show_hub)
    translate([hub_x, hub_y, z_hub])
        USBHub();

// Rotated 270 deg CCW (= -90): footprint is usbisol_w (X) x usbisol_l (Y)
if (show_isol)
    translate([isol_x + usbisol_w/2, isol_y + usbisol_l/2, z_isol])
        rotate([0, 0, 270])
            translate([-usbisol_l/2, -usbisol_w/2, 0])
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

// --- Cable 1: Power (hub port 1 Type-C -> VNA barrel jack 3.5mm) ---
if (show_cable_power) {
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

    // Гибкий участок: реальная длина кабеля минус хвостовики
    pc_flex_l = total_l - (pc_plug_l + pc_house_l + taper_l) - (bj_plug_l + bj_house_l);  // ~120mm
    pc_dist   = norm(bj_exit - pc_exit);
    pc_pull   = max(25, (pc_flex_l - pc_dist) / 2);

    flexible_cable(
        p0 = pc_exit, dir0 = [0, 1, 0], pull0 = pc_pull,
        p3 = bj_exit, dir3 = [0, 1, 0], pull3 = pc_pull,
        d = cable_d,
        boot_l = 0,
        cable_color = "#222222"
    );
}

// --- Cable 2: Data VNA (hub port 2 Type-A #1 -> VNA USB Type-C) ---
if (show_cable_vna_usb) {
    // Реальные штекеры из data_cable.scad + гибкий участок между хвостовиками.

    // Type-A штекер: жало вставлено на глубину typea_depth внутрь порта хаба,
    // корпус снаружи выходной панели (+Y), кабель выходит наружу
    da_ta_tip_y = hub_y + usbhub_w;                          // грань выходной панели хаба
    da_ta_exit  = [hub_x + hub_out_ta1_x, da_ta_tip_y - typea_depth + (ta_plug_l + ta_house_l + ta_taper_l), z_hub + hub_in_z];

    translate([hub_x + hub_out_ta1_x, da_ta_tip_y - typea_depth, z_hub + hub_in_z])
        DataPlug_TypeA();

    // Type-C штекер: жало вставлено на глубину tc_depth внутрь USB порта VNA,
    // корпус снаружи задней панели (+Y), кабель выходит наружу
    da_tc_tip_y = vna_rim_f + librevna_d;                    // задняя панель LibreVNA
    da_tc_exit  = [vna_x + usb_c_x, da_tc_tip_y - tc_depth + (dc_tc_plug_l + dc_tc_house_l + dc_tc_taper_l), z_vna + usb_c_z];

    translate([vna_x + usb_c_x, da_tc_tip_y - tc_depth, z_vna + usb_c_z])
        DataPlug_TypeC();

    // Гибкий участок: реальная длина кабеля минус хвостовики
    da_flex_l = data_total_l - (ta_plug_l + ta_house_l + ta_taper_l) - (dc_tc_plug_l + dc_tc_house_l + dc_tc_taper_l);  // ~129mm
    da_dist   = norm(da_tc_exit - da_ta_exit);
    da_pull   = max(25, (da_flex_l - da_dist) / 2);

    flexible_cable(
        p0 = da_ta_exit, dir0 = [0, 1, 0], pull0 = da_pull,
        p3 = da_tc_exit, dir3 = [0, 1, 0], pull3 = da_pull,
        d = dc_cable_d,
        boot_l = 0,
        cable_color = "#444444"
    );
}

// --- Cable 3: Data LibreCAL (hub port 4 Type-A #3 -> LibreCAL USB Type-C) ---
if (show_cable_cal_usb) {
    // Реальные штекеры из data_cable.scad + гибкий участок между хвостовиками.

    // Type-A штекер: жало вставлено на глубину typea_depth внутрь порта хаба,
    // корпус снаружи выходной панели (+Y), кабель выходит наружу
    cal_ta_tip_y = hub_y + usbhub_w;                              // грань выходной панели хаба
    cal_ta_exit  = [hub_x + hub_out_ta3_x, cal_ta_tip_y - typea_depth + (ta_plug_l + ta_house_l + ta_taper_l), z_hub + hub_in_z];

    translate([hub_x + hub_out_ta3_x, cal_ta_tip_y - typea_depth, z_hub + hub_in_z])
        DataPlug_TypeA();

    // Type-C штекер: жало вставлено на глубину tc_depth внутрь USB порта LibreCAL,
    // корпус снаружи грани (+X), кабель выходит наружу
    cal_tc_tip_x = cal_x + librecal_d;                            // грань с USB портом LibreCAL
    cal_tc_exit  = [cal_tc_tip_x - tc_depth + (dc_tc_plug_l + dc_tc_house_l + dc_tc_taper_l), cal_y + librecal_w / 2, z_cal + typec_z];

    translate([cal_tc_tip_x - tc_depth, cal_y + librecal_w / 2, z_cal + typec_z])
        rotate([0, 0, -90])
            DataPlug_TypeC();

    // Гибкий участок: реальная длина кабеля минус хвостовики
    cal_flex_l = data_total_l - (ta_plug_l + ta_house_l + ta_taper_l) - (dc_tc_plug_l + dc_tc_house_l + dc_tc_taper_l);  // ~129mm
    cal_dist   = norm(cal_tc_exit - cal_ta_exit);
    cal_pull   = max(25, (cal_flex_l - cal_dist) / 2);

    flexible_cable(
        p0 = cal_ta_exit, dir0 = [0, 1, 0], pull0 = cal_pull,
        p3 = cal_tc_exit, dir3 = [1, 0, 0], pull3 = cal_pull,
        d = dc_cable_d,
        boot_l = 0,
        cable_color = "#444444"
    );
}

// --- Cable 4: Data Isolator (hub DATA IN Type-C -> USB Isolator output Type-A) ---
if (show_cable_isol) {
    // 1. Type-C на входе хаба (грань y = hub_y, жало заходит внутрь в +Y, корпус торчит в -Y)
    iso_tc_len  = dc_tc_plug_l + dc_tc_house_l + dc_tc_taper_l;
    iso_tc_tip  = [hub_x + hub_datain_x, hub_y + tc_depth, z_hub + hub_in_z];
    iso_tc_exit = iso_tc_tip + [0, -iso_tc_len, 0];

    translate(iso_tc_tip)
        rotate([0, 0, 180])
            DataPlug_TypeC();

    // 2. Type-A на изоляторе (грань y = isol_y, жало заходит внутрь в +Y, корпус торчит в -Y)
    iso_ta_len  = ta_plug_l + ta_house_l + ta_taper_l;
    iso_ta_tip  = [isol_x + usbisol_w / 2, isol_y + typea_depth, z_isol + usbisol_h / 2];
    iso_ta_exit = iso_ta_tip + [0, -iso_ta_len, 0];

    translate(iso_ta_tip)
        rotate([0, 0, 180])
            DataPlug_TypeA();

    // 3. Гибкий провод: оба конца выходят в -Y (dir = [0, -1, 0])
    iso_flex_l = data_total_l - iso_ta_len - iso_tc_len;
    iso_dist   = norm(iso_tc_exit - iso_ta_exit);
    iso_pull   = max(25, (iso_flex_l - iso_dist) / 2);

    flexible_cable(
        p0 = iso_ta_exit, dir0 = [0, -1, 0], pull0 = iso_pull,
        p3 = iso_tc_exit, dir3 = [0, -1, 0], pull3 = iso_pull,
        d = dc_cable_d,
        boot_l = 0,
        cable_color = "#444444"
    );
}


