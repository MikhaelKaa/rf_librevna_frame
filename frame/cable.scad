// ============================================================
// Flexible cable module rendered along a cubic Bezier curve
// Trajectory: cubic Bezier, tube via hull() of sphere pairs
// No polyhedron; local $fn = 16 for fast F6 render
// ============================================================

function clamp(val, min_v, max_v) = min(max(val, min_v), max_v);

// Point on a cubic Bezier curve (t from 0 to 1)
function _bezier_pt(p0, p1, p2, p3, t) =
    pow(1 - t, 3) * p0 +
    3 * pow(1 - t, 2) * t * p1 +
    3 * (1 - t) * pow(t, 2) * p2 +
    pow(t, 3) * p3;

// Helper module: rigid tail (strain relief) along vector dir
module _cable_boot(pos, dir, len, diam) {
    rot_axis = cross([0, 0, 1], dir);
    rot_angle = acos(clamp(dir[2], -1, 1));

    translate(pos)
    if (norm(rot_axis) > 0.0001) {
        rotate(a = rot_angle, v = rot_axis)
            cylinder(h = len, d = diam, $fn = 20);
    } else if (dir[2] < 0) {
        // dir strictly along -Z: flip 180 deg around X
        rotate(180, [1, 0, 0])
            cylinder(h = len, d = diam, $fn = 20);
    } else {
        // dir strictly along +Z: cylinder already points the right way
        cylinder(h = len, d = diam, $fn = 20);
    }
}

// Main cable module
// p0, p3       - [x,y,z] start and end points (exit from connectors)
// dir0, dir3   - exit direction vectors from the connectors (connector normal)
// pull0, pull3 - straight section length before the bend (mm, 15..30)
// d            - wire diameter (mm)
// boot_l       - rigid tail / heat-shrink length (mm, 0 = off)
// boot_d       - tail diameter (mm)
// cable_color  - wire color
// steps        - curve smoothness (25..40)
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
    // Normalize vectors and compute Bezier control points
    u0 = dir0 / norm(dir0);
    u3 = dir3 / norm(dir3);
    p1 = p0 + u0 * pull0;
    p2 = p3 + u3 * pull3;

    // 1. Flexible wire section: hull() of sphere pairs along the curve
    color(cable_color)
    for (i = [0 : steps - 1]) {
        t1 = i / steps;
        t2 = (i + 1) / steps;
        hull() {
            translate(_bezier_pt(p0, p1, p2, p3, t1)) sphere(d = d, $fn = 16);
            translate(_bezier_pt(p0, p1, p2, p3, t2)) sphere(d = d, $fn = 16);
        }
    }

    // 2. Rigid tails (heat-shrink / strain relief) at the exit points
    if (boot_l > 0) {
        color("#111111") {
            _cable_boot(p0, u0, boot_l, boot_d);
            _cable_boot(p3, u3, boot_l, boot_d);
        }
    }
}
