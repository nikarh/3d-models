include <BOSL2/std.scad>

$fa = 1;
$fs = 0.25;

preview_2d = false; // true: inspect the colored cross-section
on_end = 1; // 0: bend in XY; 1/2: stand on that main end

L = 19.4; // Length of the inside black segment
H = 3.3; // Depth below the black segment, was 3.1
W1 = 1.2; // Width of each bottom horizontal segment
W2 = 2.2; // Horizontal offset to the UNROUNDED roof/side junction
R = 100; // Radius of the large roof arc
r = 1; // Radius of each side/roof fillet
G = 1; // Minimum VERTICAL roof clearance over the black segment

bend_r = 85.444803; // Radius at the outermost roof
bend_length = 73; // Length FOLLOWING that roof, between cuts

bend_angle = 30;

// Signed counterclockwise angles from the local outward radius.
// Zero means a radial cut.
cut_start = 0.517183;
cut_end = 21.952600;

// Measured along the SAME outer-roof reference as bend_length.
inner_slider_length = 46;
inner_slider_start = 0;

outer_slider_length = 32;
outer_slider_start = 0;

// ---------- Cross-section dimensions ----------

slider_width = 2.7; // Projection inward from each inside wall

inner_slider_step = 1; // Depth from black line to TOP of L's foot
inner_slider_wall = 1.4; // Thickness of L's vertical leg
inner_slider_lip = 1; // Thickness of L's horizontal foot

outer_slider_wall = 0.8; // Thickness of reversed L's vertical leg
outer_slider_notch = 1.0; // Notch height BELOW existing ear bottom
outer_slider_depth = 5.2; // Black line to lowest hook tip
outer_slider_tip_r = 5; // Radius of curved diagonal, NOT bend radius

outer_slider_tip_width = slider_width - 0.2;

join_overlap = 0.02; // Small overlap at fixed attachments

// ---------- Screw bosses ----------

boss_hole_d = 1.2;
boss_outer_d = 3.2;
boss_fn = 48;

// two identical symmetric bosses
pair_boss_hole_depth = 3.2; // Blind depth from the unchanged open face
pair_boss_side_offset = 4.0; // center from nearest side edge
pair_boss_top_clear = 7; // from top edge to nearest boss edge
pair_boss_recess = 1.6; // mm inward from cut_end; 0 = flush

// No fixed paired-mount height: the ribs continue back to the roof.
// join_overlap supplies a small overlap into the inside roof surface.

// third boss
third_boss_h = 3.9;
third_boss_floor = 0.4;
third_boss_hole_depth = third_boss_h - third_boss_floor;
third_boss_left_offset = 9.8; // center from LEFT side edge
third_boss_far_edge_from_top = 25.0; // far edge of boss to top edge

third_boss_pad_t = 0.6;
third_boss_pad_len = 3.2;
third_boss_pad_w = 3.2;

assert(L > 0 && H > 0 && W1 > 0);
assert(G > 0, "G must be positive.");
assert(W2 >= W1, "Use W2 >= W1 for outward-sloping or vertical sides.");
assert(R > L / 2 + W2, "R must exceed half the unrounded outer span.");
assert(r > 0 && r < R, "Use 0 < r < R.");

// The minimum vertical clearance over -L/2 <= x <= L/2 is G.
// Position the circle so its upper branch passes through [L/2, G].
O = [0, G - sqrt(R * R - (L / 2) * (L / 2))];
apex = [0, O.y + R];

// Unrounded right-hand geometry: A -> B -> C -> D.
// W2 remains a horizontal offset, but D is no longer fixed at y=0.
A = [L / 2, 0];
B = [L / 2, -H];
C = [L / 2 + W1, -H];
D = [L / 2 + W2, O.y + sqrt(R * R - (L / 2 + W2) * (L / 2 + W2))];
assert(D.y > C.y, "The roof junction must be above the bottom; increase G.");

// Direction along C -> D, and its inward (left-hand) normal.
u = unit(D - C);
n = [-u.y, u.x];

// Fillet centre: offset side by r, and intersect with radius R-r.
centres = circle_line_intersection(
  r=R - r,
  cp=O,
  line=[C + r * n, D + r * n],
  bounded=true
);
assert(len(centres) > 0, "The fillet does not fit; reduce r.");

// Normally there is one intersection. For a very long side, take the upper one.
F =
  len(centres) == 1 ? centres[0]
  : centres[0].y > centres[1].y ? centres[0] : centres[1];

P = F - r * n; // Tangency to the straight blue side
Q = O + (F - O) * R / (R - r); // Tangency to the large red arc
// Keep the fillets outside the black segment, so G describes the roof.
assert(
  Q.x >= L / 2 && Q.y > O.y,
  "Fillet extends over the inside span; reduce r or increase W2."
);

fillet = arc(cp=F, points=[P, Q]);
roof = arc(cp=O, points=[Q, apex]);

right_half = concat(
  [A, B, C],
  fillet,
  // Omit duplicate Q and keep the symmetry-axis point exact.
  [for (i = [1:len(roof) - 1]) i == len(roof) - 1 ? apex : roof[i]]
);

// Begin with the black line, go around the right side, then mirror back.
// The starting point is not repeated; stroke()/polygon() close the path.
path = concat(
  [[-L / 2, 0]],
  right_half,
  [
    for (i = [len(right_half) - 2:-1:1]) [-right_half[i].x, right_half[i].y],
  ]
);

profile_depth = max([for (p = path) p.y]) - min([for (p = path) p.y]);

// assert(
//   abs(profile_depth - 4.566701552) < 0.01,
//   "This fit assumes G=1.0 and the earlier profile dimensions."
// );

// ---------- Construct the two left-side paths ----------

// Local X starts at the left inside wall and increases toward center.
// Y=0 remains the original black line.

_inner_bottom = inner_slider_step + inner_slider_lip;
_tooth_top = H + outer_slider_notch;
_tooth_drop = outer_slider_depth - _tooth_top;

assert(slider_width > 0 && slider_width < L / 2);
assert(inner_slider_wall > 0 && inner_slider_wall < slider_width);
assert(outer_slider_wall > 0 && outer_slider_wall < slider_width);
assert(inner_slider_step > 0 && inner_slider_lip > 0);
assert(
  _inner_bottom < H,
  "The upper L must end above the ear bottom."
);
assert(outer_slider_notch > 0 && _tooth_drop > 0);
assert(join_overlap > 0 && join_overlap < min(W1, inner_slider_lip));

// Keep the curved edge within its endpoint bounding box.
// Thus the specified width and total depth remain the actual extents.
assert(
  outer_slider_tip_r >= (slider_width * slider_width + _tooth_drop * _tooth_drop) / (2 * min(slider_width, _tooth_drop)),
  "Hook radius too small for this width/drop; increase outer_slider_tip_r."
);

// Minor clockwise circular arc, with exact endpoints.
function _slider_arc(p0, p1, radius, steps = 32) =
  let (v = p1 - p0, chord = norm(v)) assert(chord > 0 && radius >= chord / 2)
  let (
    cp = (p0 + p1) / 2 + sqrt(radius * radius - chord * chord / 4) * [v.y, -v.x] / chord,
    a0 = atan2(p0.y - cp.y, p0.x - cp.x),
    da = 2 * asin(chord / (2 * radius))
  ) [
      for (i = [0:steps]) i == 0 ? p0
      : i == steps ? p1
      : cp + radius * [
        cos(a0 - da * i / steps),
        sin(a0 - da * i / steps),
      ],
  ];

function _slider_at_left(p) =
  [for (v = p) [v.x - L / 2, v.y]];

// Upper L:
// vertical leg against the wall, horizontal foot pointing inward.
inner_slider_path = _slider_at_left(
  [
    [-join_overlap, join_overlap],
    [inner_slider_wall, join_overlap],
    [inner_slider_wall, -inner_slider_step],
    [slider_width, -inner_slider_step],
    [slider_width, -_inner_bottom],
    [-join_overlap, -_inner_bottom],
  ]
);

// Lower reversed L + curved hook.
// Still right-aligned at x=slider_width, but narrower by outer_slider_narrow.
outer_slider_path = _slider_at_left(
  concat(
    [
      [-join_overlap, -_inner_bottom + join_overlap],
      [slider_width, -_inner_bottom + join_overlap],
    ],

    _slider_arc(
      [slider_width, -outer_slider_depth],

      // Only this endpoint moves inward.
      [slider_width - outer_slider_tip_width, -_tooth_top],

      outer_slider_tip_r
    ),

    [
      [slider_width - outer_slider_wall, -_tooth_top],
      [slider_width - outer_slider_wall, -H],

      // Keep the original attachment against the main part.
      [-join_overlap, -H],
    ]
  )
);

module _slider_pair(p) {
  union() {
    polygon(p);
    mirror([1, 0, 0]) polygon(p);
  }
}

// ---------- Shared bending geometry ----------

// Crucially, reference ALL profiles to the ORIGINAL roof.
_roof_y = max([for (v = path) v.y]);

_all_ymin = min(
  [
    for (p = [path, inner_slider_path, outer_slider_path]) for (v = p) v.y,
  ]
);

_ir = bend_r - (_roof_y - _all_ymin);
_angle = bend_length / bend_r * 180 / PI;

assert(bend_r > 0 && _ir > 0 && _angle > 0 && _angle < 180);
assert(abs(cut_start) < 90 && abs(cut_end) < 90);
assert(
  bend_r * abs(sin(cut_start)) < _ir && bend_r * abs(sin(cut_end)) < _ir,
  "An end plane misses the deepest profile; reduce the cut angle/depth."
);
assert(on_end == 0 || on_end == 1 || on_end == 2);

// Extend the sweep enough to reach both angled cut planes,
// including where they intersect the deeper hook.
_ai = cut_start - asin(bend_r / _ir * sin(cut_start));
_bi = _angle + cut_end - asin(bend_r / _ir * sin(cut_end));

_lo = min(0, _ai) - 1;
_hi = max(_angle, _bi) + 1;

assert(
  _ai < _bi && _hi - _lo < 180,
  "End cuts overlap or span is too large."
);

_pa = [bend_r, 0, 0];
_pb = bend_r * [cos(_angle), sin(_angle), 0];

_na = [-sin(cut_start), cos(cut_start), 0];
_nb = [sin(_angle + cut_end), -cos(_angle + cut_end), 0];

assert(
  _na * (_pb - _pa) > 0 && _nb * (_pa - _pb) > 0,
  "End cuts overlap."
);

_box = 4 * (bend_r + max([for (v = path) abs(v.x)]) + 1);

// Keep the half-space toward normal n from the plane through cp.
module _slider_keep_side(n, cp = [0, 0, 0], enabled = true) {
  if (!enabled) {
    children();
  } else {
    intersection() {
      children();

      translate(cp)
        rotate([0, 0, atan2(n.y, n.x)])
          translate([0, -_box, -_box])
            cube([_box, 2 * _box, 2 * _box]);
    }
  }
}

// Same center, radial translation, and angular mesh for every profile.
module _slider_sweep() {
  rotate([0, 0, _lo])
    rotate_extrude(angle=_hi - _lo, convexity=12, $fn=720)
      translate([bend_r - _roof_y, 0])
        rotate(-90)
          children();
}

// Shorter features get radial cuts at their internal endpoints.
// The original angled base cuts are applied to everything afterward.
module _slider_span(length, start = 0) {
  assert(
    length >= 0 && start >= 0 && start + length <= bend_length + 1e-7,
    "Slider interval must fit inside bend_length."
  );

  a0 = start / bend_r * 180 / PI;
  a1 = (start + length) / bend_r * 180 / PI;

  if (length > 0)
    _slider_keep_side(
      [-sin(a0), cos(a0), 0],
      enabled=start > 1e-7
    )
      _slider_keep_side(
        [sin(a1), -cos(a1), 0],
        enabled=start + length < bend_length - 1e-7
      )
        _slider_sweep()
          children();
}

// Orient the WHOLE assembly using a main-part end, not a slider end.
module _slider_stand_on_end(which) {
  if (which == 0) {
    children();
  } else {
    cp = which == 1 ? _pa : _pb;
    n = which == 1 ? _na : _nb;

    rotate([0, -90, 0])
      rotate([0, 0, -atan2(n.y, n.x)])
        translate(-cp)
          children();
  }
}

// ---------- Boss helpers ----------
// The original mounting stations and lateral offsets are unchanged.
// Paired mounts have a semicircular underside and straight roof-side ribs.
// The lone mount is unchanged.
// All geometry here is in the pre-standing bend frame.

_xmin = min([for (v = path) v.x]);
_xmax = max([for (v = path) v.x]);

// Root-to-opening directions, before _slider_stand_on_end(on_end).
// The pair opens toward the cut_end end; its axis is that plane's normal.
_pair_screw_axis = -_nb;

// After _slider_stand_on_end(1), this becomes exactly [0, 1, 0].
// It is fixed; it does NOT follow the roof at the mounting station.
_single_screw_axis = [-cos(cut_start), -sin(cut_start), 0];

// Translate to the SAME roof point as before, but orient local +Z along
// a supplied fixed direction instead of rotating with the local tangent.
module _at_screw_axis(s, x_profile, axis) {
  phi = s / bend_r * 180 / PI;
  rr = bend_r - _roof_y;
  assert(norm(axis) > 0 && abs(axis.z) < 1e-9,
         "Screw axis must be a nonzero vector in the original bend plane.");

  translate([rr * cos(phi), rr * sin(phi), -x_profile])
    rotate([0, 0, atan2(axis.y, axis.x)])
      rotate([0, 90, 0])
        children();
}

// Local +Z points toward the open end for BOTH kinds of mount.
// This root-based helper remains in use for the unchanged LONE mount.
// The paired mount below instead uses z=0 at its open face.
// Return either a solid body or a bore cutter; the final assembly
// subtracts all cutters AFTER the bodies are united with the shell.
module _screw_hole(h, depth, d) {
  assert(d > 0);
  assert(depth > 0 && depth < h, "A blind hole needs 0 < depth < height.");
  translate([0, 0, h - depth])
    cylinder(h=depth + 0.02, d=d, $fn=boss_fn);
}

// EDIT THIS MODULE to change BOTH of the identical paired mounts.
// Pair-local coordinates:
//   z=0: unchanged OPEN FACE; negative Z: back into the part.
//   +Y: rounded, exposed side; -Y: straight sides toward the roof.
//   X: across the part's width.
// The blank is intentionally oversized. _clip_pair_to_roof() trims it
// AFTER placement, leaving only cavity material plus a small roof overlap.
module pair_screw_mount(hole=false, od=boss_outer_d, hole_d=boss_hole_d) {
  assert(hole_d > 0 && hole_d < od);
  assert(pair_boss_hole_depth > 0);
  reach = 2 * bend_r;

  if (hole) {
    // Keep the original opening and blind-hole depth.
    translate([0, 0, -pair_boss_hole_depth])
      cylinder(h=pair_boss_hole_depth + 0.02, d=hole_d, $fn=boss_fn);
  } else {
    translate([0, 0, -reach])
      linear_extrude(height=reach, convexity=10)
        union() {
          // The rectangle covers the roof-facing half of this circle.
          // The cavity-facing half remains an exact semicircular outline
          // (represented by the usual $fn polygon approximation).
          circle(d=od, $fn=boss_fn);
          translate([-od / 2, -reach])
            square([od, reach]);
        }
  }
}

// Limit the PAIRED SOLIDS to the cavity plus join_overlap into the roof.
// The existing profile's inner roof is y=0 for -L/2 <= x <= L/2.
// The explicit mask uses the SAME bend center and angular mesh.
module _clip_pair_to_roof(enabled=true) {
  if (!enabled) {
    union() children();
  } else {
    rr = bend_r - _roof_y;
    assert(rr > 0.01 && join_overlap > 0 && join_overlap < G,
           "Roof overlap must be positive and smaller than the roof thickness.");

    intersection() {
      // Treat the supplied mount geometry as ONE Boolean operand.
      // Do not rely on implicit unions of for()/children().
      union() children();

      // Build the mask directly in rotate_extrude coordinates:
      // X = bend radius; Y = across-part position.
      // Stay strictly off the rotation axis to avoid sign/roundoff issues.
      // The 0.01 mm central bore is far away from these screw mounts.
      rotate([0, 0, _lo])
        rotate_extrude(angle=_hi - _lo, convexity=12, $fn=720)
          polygon(points=[
            [0.01,              -L / 2],
            [rr + join_overlap, -L / 2],
            [rr + join_overlap,  L / 2],
            [0.01,               L / 2]
          ]);
    }
  }
}

// Separate geometry for the lone mount: ONLY a cylinder, no pad.
// Lone mount: circular cylinder, unchanged open face and blind hole.
// Local z=0 remains the original mounting reference.
// The open face remains at z=third_boss_h.
module single_screw_mount(
    hole=false,
    od=boss_outer_d,
    hole_d=boss_hole_d
) {
    assert(hole_d > 0 && hole_d < od);
    assert(third_boss_h > 0);

    // Oversized construction length, trimmed after placement.
    reach = 2 * bend_r;

    if (hole) {
        // The bore is NOT extended or moved.
        _screw_hole(third_boss_h, third_boss_hole_depth, hole_d);
    } else {
        // Extend only backward; the open face stays at third_boss_h.
        translate([0, 0, -reach])
            cylinder(
                h=reach + third_boss_h,
                d=od,
                $fn=boss_fn
            );
    }
}
_pair_boss_s = bend_length - (pair_boss_top_clear + boss_outer_d / 2);
_pair_left_x = _xmin + pair_boss_side_offset;
_pair_right_x = _xmax - pair_boss_side_offset;

_third_boss_s = bend_length - (third_boss_far_edge_from_top - boss_outer_d / 2);
_third_boss_x = _xmin + third_boss_left_offset;

assert(_pair_boss_s - boss_outer_d / 2 >= 0, "pair boss extends past top edge.");
assert(_pair_boss_s + boss_outer_d / 2 <= bend_length, "pair boss too deep into the part.");

assert(_third_boss_s - boss_outer_d / 2 >= 0, "third boss extends past top edge.");
assert(_third_boss_s + boss_outer_d / 2 <= bend_length, "third boss too deep into the part.");

assert(_pair_left_x - boss_outer_d / 2 >= _xmin, "left pair boss clips past side edge.");
assert(_pair_right_x + boss_outer_d / 2 <= _xmax, "right pair boss clips past side edge.");
assert(_third_boss_x - boss_outer_d / 2 >= _xmin, "third boss clips past left edge.");
assert(_third_boss_x + boss_outer_d / 2 <= _xmax, "third boss clips past right edge.");

module _all_bosses(hole=false) {
  assert(pair_boss_recess >= 0,
         "pair_boss_recess must be nonnegative.");
  assert(max(abs(_pair_left_x), abs(_pair_right_x)) + boss_outer_d / 2 < L / 2,
         "Paired mounts must fit within the width of the inner roof.");

  // Preserve the previous hole axes and their projected positions.
  phi = _pair_boss_s / bend_r * 180 / PI;
  rr = bend_r - _roof_y;
  root = [rr * cos(phi), rr * sin(phi), 0];
  root_depth = _nb * (root - _pb);

  // The paired module now uses z=0 at its OPEN FACE, rather than its root.
  // This is algebraically the SAME open-face position as before:
  // root + old_shift + old_pair_boss_h * _pair_screw_axis.
  shift = (pair_boss_recess - root_depth) * _nb;

  // Trim only the added paired solids; keep their bore cutters unchanged.
  union() {
    for (x_profile = [_pair_left_x, _pair_right_x])
      // Clip each mount separately, in the shared bend frame.
      _clip_pair_to_roof(enabled=!hole)
        translate(shift)
          _at_screw_axis(_pair_boss_s, x_profile, _pair_screw_axis)
            pair_screw_mount(hole=hole);
  }

  // Lone mount: identical position, orientation, cylinder and bore.
// Clip the cylinder AFTER placing it in the shared bend coordinates.
// Leave its hole cutter unclipped.
_clip_pair_to_roof(enabled=!hole)
    _at_screw_axis(
        _third_boss_s,
        -_third_boss_x,
        _single_screw_axis
    )
        single_screw_mount(hole=hole);
}

// ---------- Display / final solid ----------

if (preview_2d) {
  color("gray")
    polygon(path);

  color("royalblue")
    _slider_pair(inner_slider_path);

  color("deepskyblue")
    _slider_pair(outer_slider_path);
} else {
  _slider_stand_on_end(on_end)
    _slider_keep_side(_na, _pa)
      _slider_keep_side(_nb, _pb)
        difference() {
          union() {
            _slider_sweep()
              polygon(path);

            _slider_span(inner_slider_length, inner_slider_start)
              _slider_pair(inner_slider_path);

            _slider_span(outer_slider_length, outer_slider_start)
              _slider_pair(outer_slider_path);

            _all_bosses();
          }

          // Drill after union so intersecting shell material cannot
          // refill the bores. The original end cuts still trim everything.
          _all_bosses(hole=true);
        }
}
