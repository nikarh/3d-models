include <BOSL2/std.scad>

$fa = $preview ? 3 : 1;
$fs = $preview ? 3 : 0.25;

preview_2d = false; // true: inspect the colored cross-section
on_end = 1; // 0: bend in XY; 1/2: stand on that main end

L = 19.4; // Length of the inside black segment
H = 3.4; // Depth below the black segment, was 3.1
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

// ---------- Assembly / inspection ----------
part_view = "separated"; // [assembled, separated, main, cover]
part_spacing = 40; // Cover translation along final X in separated view, mm
slice_z = undef; // undef = off; otherwise keep only 0 <= world Z <= slice_z
main_color = "ivory";
cover_color = "#303238";

// ---------- Mating cover: steps 1-4 ----------
// Profile coordinates are the SAME X/Y coordinates as the white profile.
// The arc endpoints are locked to the OUTER corners of the white ears.
// Radius changes the curvature/depth, not the width or seating height.
cover_radius = 11.3; // OUTER circular radius; must be >= L/2 + W1
cover_wall = 1.0; // Nominal RADIAL thickness, added inward; rim stays fixed
cover_slider_clearance = 0.2; // Clearance at sliders ONLY; not the outside seam
cover_tongue_recess = 0.2; // Tongue top below the rim; 0 = flush, e.g. 0.3 = recessed
cover_wedge_width = 2.9; // Horizontal width from each OUTER arc edge, wall included

cover_end_length = 4.2; // Along the rack-base bend reference, from cut_start
cover_end_wall = 1.4; // TOTAL radial end thickness; never used below cover_wall

cover_rack_width = 2.4;
cover_rack_height = 1.2; // Above the inner shell at the rack's centre X
// In the raw 2D profile, X increases to the right. This is the distance
// from the rack's LEFT edge to the arc's RIGHT outer edge (before mirroring).
cover_rack_from_right = 8;
cover_rack_mirror = false; // Flip the rack to the opposite side
cover_tooth_count = 13;
cover_tooth_d = 2;
cover_tooth_gap = 1; // TRUE clear arc distance between tooth footprints
cover_first_tooth_gap = 1; // Clear arc distance after the end reinforcement
cover_profile_fn = 180;
cover_tooth_fn = 64;
cover_fast_preview = true; // Coarser cross-section/teeth in F5; F6/STL full detail
// Bend tessellation stays matched to the white part even in fast preview.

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

// ---------- Mating cover: derived geometry ----------

// These settings affect the COVER ONLY. White-part geometry is unchanged.
_cover_profile_fn = $preview && cover_fast_preview ? min(72, cover_profile_fn) : cover_profile_fn;
_cover_tooth_fn = $preview && cover_fast_preview ? min(24, cover_tooth_fn) : cover_tooth_fn;
// Use the original bend resolution at the seam, also in fast preview.
_cover_bend_fn = 720;

_cover_seat_y = -H;
_cover_half_w = L / 2 + W1; // EXACT outer ear corner, not circle/plane intersection
_cover_r0 = bend_r - _roof_y;

assert(cover_radius >= _cover_half_w,
       str("A circular arc spanning ", 2 * _cover_half_w,
           " mm needs cover_radius >= ", _cover_half_w, " mm."));
assert(cover_wall > 0 && cover_wall < cover_radius,
       "Use 0 < cover_wall < cover_radius.");
assert(cover_end_wall > 0, "cover_end_wall must be positive.");

// A chord of fixed width at y=-H determines the centre for any valid radius.
// No independently adjustable centre: that would move the mating edges.
_cover_seat_dy = sqrt(max(0, cover_radius * cover_radius
                           - _cover_half_w * _cover_half_w));
_cover_center_y = _cover_seat_y + _cover_seat_dy;
_cover_inner_r = cover_radius - cover_wall;
_cover_end_wall = max(cover_wall, cover_end_wall);
_cover_half_angle = asin(_cover_half_w / cover_radius);
_cover_arc_steps = 2 * max(2, ceil(_cover_profile_fn * _cover_half_angle / 360));

// Exact chord endpoints prevent circle tessellation from shaving the rim.
// Sampling only the required arc is also cheaper than a full clipped circle.
_cover_outer_path = [
    for (i = [0:_cover_arc_steps])
        i == 0 ? [-_cover_half_w, _cover_seat_y] :
        i == _cover_arc_steps ? [_cover_half_w, _cover_seat_y] :
        let(a = -_cover_half_angle + 2 * _cover_half_angle * i / _cover_arc_steps)
            [cover_radius * sin(a), _cover_center_y - cover_radius * cos(a)]
];

// The tongue underside stays above the existing hook with running clearance.
// Recession lowers ONLY the tongue top; it does not move it into the hook.
_cover_lip_top_y = _cover_seat_y - cover_tongue_recess;
_cover_lip_bottom_y = _cover_seat_y - outer_slider_notch + cover_slider_clearance;
assert(cover_slider_clearance >= 0 && cover_tongue_recess >= 0);
assert(outer_slider_length <= 0 || _cover_lip_top_y > _cover_lip_bottom_y,
       str("Tongue recession must be less than ",
           outer_slider_notch - cover_slider_clearance,
           " mm with the current notch and clearance."));
assert(cover_wedge_width > 0 && cover_wedge_width < _cover_half_w);
assert(cover_end_length > 0 && cover_rack_width > 0 && cover_rack_height > 0);
assert(cover_tooth_count >= 1 && cover_tooth_count == floor(cover_tooth_count));
assert(cover_tooth_d > 0 && cover_tooth_gap >= 0 && cover_first_tooth_gap >= 0);
assert(cover_profile_fn >= 48 && cover_tooth_fn >= 16 && cover_tooth_fn % 4 == 0);

// Actual inside surface of the clipped cap. For a very shallow/thick cap,
// parts of the inside are the seating plane rather than the inner circle.
function _cover_inner_y(x) =
    abs(x) < _cover_inner_r
        ? min(_cover_seat_y,
              _cover_center_y - sqrt(max(0, _cover_inner_r * _cover_inner_r - x * x)))
        : _cover_seat_y;

_cover_rack_x = (cover_rack_mirror ? -1 : 1)
    * (_cover_half_w - cover_rack_from_right + cover_rack_width / 2);
_cover_rack_x0 = _cover_rack_x - cover_rack_width / 2;
_cover_rack_x1 = _cover_rack_x + cover_rack_width / 2;
assert(max(abs(_cover_rack_x0), abs(_cover_rack_x1)) < _cover_half_w,
       "The rack must fit inside the cover width.");

// Flat-topped rib with its foot embedded into the circular shell.
_cover_rack_top_y = _cover_inner_y(_cover_rack_x) + cover_rack_height;
_cover_rack_bottom_y = _cover_center_y - cover_radius;
assert(_cover_rack_top_y > max(_cover_inner_y(_cover_rack_x0),
                               _cover_inner_y(_cover_rack_x1)),
       "Rack too low to meet the shell across its full width.");

// Extending above the rim is NOT an invalid solid: the cavity continues
// into the white part. Allow radius experiments rather than asserting here.
// These are fit warnings, not claims that all radius/thickness combinations
// will clear the white rails, roof and (future) upper mounting features.
if (_cover_rack_top_y + cover_tooth_d / 2 >= _cover_seat_y)
    echo("COVER FIT: teeth rise above the cover rim; inspect assembled clearance.");
if (outer_slider_length > 0 && max([
    for (p = outer_slider_path) if (p.y < _cover_seat_y - 1e-7)
        norm(p - [0, _cover_center_y])
]) + cover_slider_clearance > cover_radius)
    echo("COVER FIT: this shallow arc exposes part of the white hook/pocket through the outer skin.");

// All NEW longitudinal distances use this actual rack-base bend radius.
// The wedges alone use the existing outer_slider_length/start reference.
_cover_rack_r = _cover_r0 + _cover_rack_top_y;
_cover_min_r = _cover_r0 + _cover_center_y - cover_radius;
assert(_cover_min_r > 0);
assert(bend_r * abs(sin(cut_start)) < _cover_min_r &&
       bend_r * abs(sin(cut_end)) < _cover_min_r,
       "An end plane misses the deeper cover; reduce the cut angle/depth.");

function _cover_cut_angle(radius, at_end=false) =
    at_end
        ? _angle + cut_end - asin(bend_r / radius * sin(cut_end))
        : cut_start - asin(bend_r / radius * sin(cut_start));

_cover_ai = _cover_cut_angle(_cover_min_r);
_cover_bi = _cover_cut_angle(_cover_min_r, true);
_cover_start_a = _cover_cut_angle(_cover_rack_r);
_cover_band_end_a = _cover_start_a + cover_end_length / _cover_rack_r * 180 / PI;

// A tooth's diameter is a CHORD of the rack-base circle. This correction
// makes the gap along that circle exactly the requested gap, not a Z step
// and not an approximation that treats a 2 mm chord as a 2 mm arc.
_cover_tooth_r = cover_tooth_d / 2;
assert(_cover_tooth_r < _cover_rack_r);
_cover_tooth_half_a = asin(_cover_tooth_r / _cover_rack_r);
_cover_pitch_a = 2 * _cover_tooth_half_a
    + cover_tooth_gap / _cover_rack_r * 180 / PI;
_cover_first_a = _cover_band_end_a
    + cover_first_tooth_gap / _cover_rack_r * 180 / PI
    + _cover_tooth_half_a;
_cover_rack_end_a = _cover_first_a
    + (cover_tooth_count - 1) * _cover_pitch_a + _cover_tooth_half_a;
// Put the diameter on the chord, so each genuine half-cylinder overlaps
// the rib instead of hovering above the curved rib on a tangent plane.
_cover_tooth_center_r = sqrt(_cover_rack_r * _cover_rack_r
                            - _cover_tooth_r * _cover_tooth_r);

assert(_cover_ai < _cover_bi);
assert(_cover_rack_end_a < min(_angle, _cover_bi),
       "End reinforcement and teeth do not fit before cut_end.");

module _cover_outer_profile() {
    polygon(_cover_outer_path);
}

// Thickness changes the inner circle ONLY, never the two outer rim corners.
// Inner rim need not sit entirely on the white ear: local slider pockets
// provide the required rail clearance instead of rejecting thicker walls.
module _cover_wall_profile(thickness=cover_wall) {
    difference() {
        _cover_outer_profile();
        if (thickness < cover_radius)
            translate([0, _cover_center_y])
                circle(r=cover_radius - thickness, $fn=_cover_profile_fn);
    }
}

// ONLY upper tongues; no filled side wedges below the white hook.
module _cover_wedge_profile() {
    if (_cover_lip_top_y > _cover_lip_bottom_y)
        intersection() {
            _cover_outer_profile();
            union() {
                translate([_cover_half_w - cover_wedge_width, _cover_lip_bottom_y])
                    square([cover_wedge_width + join_overlap,
                            _cover_lip_top_y - _cover_lip_bottom_y]);
                mirror([1, 0, 0])
                    translate([_cover_half_w - cover_wedge_width, _cover_lip_bottom_y])
                        square([cover_wedge_width + join_overlap,
                                _cover_lip_top_y - _cover_lip_bottom_y]);
            }
        }
}

// Recess the inward tongue material even where a thick wall/end band would
// otherwise refill it. Preserve the outer ear seating shoulders and seam.
// Limiting this relief to the side tongues leaves the central rack alone.
module _cover_tongue_relief() {
    if (cover_tongue_recess > 0 && cover_wedge_width > W1)
        for (side = [-1, 1])
            scale([side, 1])
                translate([_cover_half_w - cover_wedge_width, _cover_lip_top_y])
                    square([cover_wedge_width - W1,
                            cover_tongue_recess + join_overlap]);
}

module _cover_rack_profile() {
    intersection() {
        union() {
            _cover_outer_profile();
            // A shallow arc can put the rack above the rim. Keep its full
            // requested height rather than clipping it off and floating teeth.
            if (_cover_rack_top_y > _cover_seat_y)
                translate([-_cover_half_w, _cover_seat_y - join_overlap])
                    square([2 * _cover_half_w,
                            _cover_rack_top_y - _cover_seat_y + join_overlap]);
        }
        translate([_cover_rack_x0, _cover_rack_bottom_y])
            square([cover_rack_width, _cover_rack_top_y - _cover_rack_bottom_y]);
    }
}

// Clip BEFORE offsetting. The white attachment above y=-H is a seating
// face, not a pocket: offsetting that face used to recess the entire tongue.
module _cover_slider_profile(p) {
    offset(r=cover_slider_clearance, $fn=24)
        intersection() {
            _slider_pair(p);
            translate([-_box, -_box])
                square([2 * _box, _box + _cover_seat_y]);
        }
}


// Finish ALL slider booleans in 2D, before bending. The inner/upper white
// slider never reaches below -H (see the existing _inner_bottom < H assert).
module _cover_section_profile(rail=false, band=false, rack=false) {
    difference() {
        union() {
            _cover_wall_profile(band ? _cover_end_wall : cover_wall);
            if (rail) _cover_wedge_profile();
            if (rack) _cover_rack_profile();
        }
        if (rail) {
            _cover_slider_profile(outer_slider_path);
            _cover_tongue_relief();
        }
    }
}

// Split only where the section actually changes. Slider pockets are 2D:
// no 3D slider subtraction and no end cutters on every tooth.
function _cover_sorted_unique(v) = len(v) == 0 ? [] : concat(
    _cover_sorted_unique([for (x=v) if (x < v[0] - 1e-8) x]),
    [v[0]],
    _cover_sorted_unique([for (x=v) if (x > v[0] + 1e-8) x])
);

_cover_lo = min(_lo, _cover_ai - 0.1);
_cover_hi = max(_hi, _cover_bi + 0.1);
_cover_rail_a0 = outer_slider_start / bend_r * 180 / PI;
_cover_rail_a1 = (outer_slider_start + outer_slider_length) / bend_r * 180 / PI;
_cover_stations = _cover_sorted_unique(concat(
    [_cover_lo, _cover_band_end_a, _cover_rack_end_a, _cover_hi],
    outer_slider_length > 0 && outer_slider_start > 1e-7 ? [_cover_rail_a0] : [],
    outer_slider_length > 0 && outer_slider_start + outer_slider_length < bend_length - 1e-7
        ? [_cover_rail_a1] : []
));
_cover_max_r = _cover_r0 + max(_cover_seat_y, _cover_rack_top_y);
_cover_start_clip_max = max(_cover_cut_angle(_cover_min_r),
                            _cover_cut_angle(_cover_max_r));
_cover_end_clip_min = min(_cover_cut_angle(_cover_min_r, true),
                          _cover_cut_angle(_cover_max_r, true));

assert(outer_slider_length >= 0 && outer_slider_start >= 0 &&
       outer_slider_start + outer_slider_length <= bend_length + 1e-7,
       "Outer slider interval must fit inside bend_length.");

function _cover_has_rail(a) = outer_slider_length > 0 &&
    (outer_slider_start <= 1e-7 || a >= _cover_rail_a0) &&
    (outer_slider_start + outer_slider_length >= bend_length - 1e-7 ||
     a <= _cover_rail_a1);

module _cover_section_sweep(a0, a1) {
    // Share one angular mesh across adjoining sections. Cutting that mesh
    // avoids intersecting, slightly different faceted approximations of
    // the same shell, which can leave microscopic slivers in STL exports.
    _slider_keep_side(_na, _pa, enabled=a0 < _cover_start_clip_max)
        _slider_keep_side(_nb, _pb, enabled=a1 > _cover_end_clip_min)
            _slider_keep_side([-sin(a0), cos(a0), 0], enabled=a0 > _cover_lo)
                _slider_keep_side([sin(a1), -cos(a1), 0], enabled=a1 < _cover_hi)
                    rotate([0, 0, _cover_lo])
                        rotate_extrude(angle=_cover_hi-_cover_lo,
                                       convexity=4, $fn=_cover_bend_fn)
                            translate([_cover_r0, 0])
                                rotate(-90)
                                    children();
}

module _cover_teeth() {
    // One convex 2D outline per tooth, including the buried root. This
    // replaces a cylinder/box intersection plus another 3D union per tooth.
    n = _cover_tooth_fn / 2;
    tooth_profile = concat(
        [[-join_overlap, -_cover_tooth_r]],
        [for (j=[0:n])
            _cover_tooth_r * [cos(-90 + 180*j/n), sin(-90 + 180*j/n)]],
        [[-join_overlap, _cover_tooth_r]]
    );
    for (i = [0:cover_tooth_count - 1]) {
        a = _cover_first_a + i * _cover_pitch_a;
        rotate([0, 0, a])
            translate([_cover_tooth_center_r, 0, -_cover_rack_x1])
                linear_extrude(height=cover_rack_width, convexity=2)
                    polygon(tooth_profile);
    }
}

// No notch, mounting holes, or other step-5 upper-end features yet.
module cover_part_bent() {
    union() {
        for (i=[0:len(_cover_stations)-2]) {
            a0 = _cover_stations[i];
            a1 = _cover_stations[i+1];
            mid = (a0+a1)/2;
            // A small joining overlap avoids coplanar-only section joints.
            // Keep it below one quarter of the preceding section's length.
            overlap = i == 0 ? 0 : min(join_overlap / _cover_r0 * 180 / PI,
                                       (a0-_cover_stations[i-1])/4);
            _cover_section_sweep(a0-overlap, a1)
                _cover_section_profile(
                    rail=_cover_has_rail(mid),
                    band=mid < _cover_band_end_a,
                    rack=mid >= _cover_band_end_a && mid < _cover_rack_end_a
                );
        }
        // These already lie between the end planes, so leave them alone.
        _cover_teeth();
    }
}

// Original white-part geometry, moved into a module without alteration.
module main_part_bent() {
    _slider_keep_side(_na, _pa)
        _slider_keep_side(_nb, _pb)
            difference() {
                union() {
                    _slider_sweep() polygon(path);
                    _slider_span(inner_slider_length, inner_slider_start)
                        _slider_pair(inner_slider_path);
                    _slider_span(outer_slider_length, outer_slider_start)
                        _slider_pair(outer_slider_path);
                    _all_bosses();
                }
                _all_bosses(hole=true);
            }
}

// ---------- Display / final solids ----------

assert(part_view == "assembled" || part_view == "separated" ||
       part_view == "main" || part_view == "cover", "Unknown part_view.");
assert(part_spacing > 0);
assert(is_undef(slice_z) || (is_num(slice_z) && slice_z >= 0),
       "slice_z must be undef (off) or a nonnegative height.");

_show_main = part_view != "cover";
_show_cover = part_view != "main";
_cover_shift = part_view == "separated" ? part_spacing : 0;

module _world_z_slice() {
    if (is_undef(slice_z)) {
        children();
    } else if (slice_z > 0) {
        extent = _box + part_spacing;
        intersection() {
            union() children();
            translate([-extent, -extent, 0])
                cube([2 * extent, 2 * extent, slice_z]);
        }
    }
}

if (preview_2d) {
    // Nominal rail/rack cross-section, as in the original profile view.
    // Use slice_z in 3D to inspect actual end reinforcement and teeth.
    if (_show_main) {
        color("gray") polygon(path);
        color("royalblue") _slider_pair(inner_slider_path);
        color("deepskyblue") _slider_pair(outer_slider_path);
    }
    if (_show_cover)
        translate([_cover_shift, 0])
            color(cover_color)
                render() _cover_section_profile(rail=true, rack=true);
} else {
    // Clip AFTER positioning: the clipping height is final/world Z.
    // Keep colors on separate operands rather than on a Boolean union.
    if (_show_main)
        color(main_color)
            _world_z_slice()
                _slider_stand_on_end(on_end)
                    main_part_bent();
    if (_show_cover)
        color(cover_color)
            _world_z_slice()
                translate([_cover_shift, 0, 0])
                    _slider_stand_on_end(on_end)
                        cover_part_bent();
}
