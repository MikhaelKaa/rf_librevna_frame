// ============================================================
// Модуль отрисовки гибких кабелей по кубической кривой Безье
// Trajectory: cubic Bezier, tube via hull() of sphere pairs
// No polyhedron; local $fn = 16 for fast F6 render
// ============================================================

function clamp(val, min_v, max_v) = min(max(val, min_v), max_v);

// Вычисление точки на кубической кривой Безье (t от 0 до 1)
function _bezier_pt(p0, p1, p2, p3, t) =
    pow(1 - t, 3) * p0 +
    3 * pow(1 - t, 2) * t * p1 +
    3 * (1 - t) * pow(t, 2) * p2 +
    pow(t, 3) * p3;

// Вспомогательный модуль: жесткий хвостовик вдоль вектора dir
module _cable_boot(pos, dir, len, diam) {
    rot_axis = cross([0, 0, 1], dir);
    rot_angle = acos(clamp(dot([0, 0, 1], dir), -1, 1));

    translate(pos)
    if (norm(rot_axis) > 0.0001) {
        rotate(a = rot_angle, v = rot_axis)
            cylinder(h = len, d = diam, $fn = 20);
    } else if (dir[2] < 0) {
        // dir строго вдоль -Z: переворот на 180 deg вокруг X
        rotate(180, [1, 0, 0])
            cylinder(h = len, d = diam, $fn = 20);
    } else {
        // dir строго вдоль +Z: цилиндр уже направлен верно
        cylinder(h = len, d = diam, $fn = 20);
    }
}

// Основной модуль кабеля
// p0, p3       - координаты [x,y,z] начала и конца (выход из разъемов)
// dir0, dir3   - векторы направления выхода из разъемов (нормаль разъема)
// pull0, pull3 - длина прямого участка перед изгибом (мм, 15..30)
// d            - диаметр провода (мм)
// boot_l       - длина жесткого хвостовика/термоусадки (мм, 0 = off)
// boot_d       - диаметр хвостовика (мм)
// cable_color  - цвет провода
// steps        - плавность кривой (25..40)
module flexible_cable(
    p0, p3,
    dir0 = [0, 1, 0],
    dir3 = [0, -1, 0],
    pull0 = 25,
    pull3 = 25,
    d = 3.5,
    boot_l = 10,
    boot_d = 5.5,
    cable_color = "#222222",
    steps = 30
) {
    // Нормализуем векторы и вычисляем контрольные точки Безье
    u0 = dir0 / norm(dir0);
    u3 = dir3 / norm(dir3);
    p1 = p0 + u0 * pull0;
    p2 = p3 + u3 * pull3;

    // 1. Гибкая часть провода: hull() пар сфер вдоль кривой
    color(cable_color)
    for (i = [0 : steps - 1]) {
        t1 = i / steps;
        t2 = (i + 1) / steps;
        hull() {
            translate(_bezier_pt(p0, p1, p2, p3, t1)) sphere(d = d, $fn = 16);
            translate(_bezier_pt(p0, p1, p2, p3, t2)) sphere(d = d, $fn = 16);
        }
    }

    // 2. Жесткие хвостовики (термоусадка / strain relief) в точках выхода
    if (boot_l > 0) {
        color("#111111") {
            _cable_boot(p0, u0, boot_l, boot_d);
            _cable_boot(p3, u3, boot_l, boot_d);
        }
    }
}
