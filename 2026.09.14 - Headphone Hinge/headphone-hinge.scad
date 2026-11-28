include <BOSL2/std.scad>

$fa = $preview ? 3 : 1;
$fs = $preview ? 3 : 0.25;

preview_2d = false; // true: inspect the colored cross-section
// F5: show the computed mesh instead of live OpenCSG. ~1 s once (Manifold
// backend), then the view rotates smoothly. false = old live CSG preview.
preview_mesh = true;
on_end = 1; // 0: bend in XY; 1/2: stand on that main end

L = 19.4; // Length of the inside black segment
H = 3.4; // Depth below the black segment, was 3.1
W1 = 1.2; // Width of each bottom horizontal segment
W2 = 2.2; // Horizontal offset to the UNROUNDED roof/side junction
R = 70; // Radius of the large roof arc, was 90
r = 1; // Radius of each side/roof fillet
G = 1; // Minimum VERTICAL roof clearance over the black segment

bend_r = 95; // Radius at the outermost roof
bend_length = 73; // Length FOLLOWING that roof, between cuts

bend_angle = 30;

// Signed counterclockwise angles from the local outward radius.
// Zero means a radial cut.
cut_start = 0.517183;
cut_end = 21.952600;

// Measured along the SAME outer-roof reference as bend_length.
inner_slider_length = 46;
inner_slider_start = 0;

outer_slider_length = 50;
outer_slider_start = 0;

// ---------- Assembly / inspection ----------
part_view = "separated"; // [assembled, separated, main, cover]
part_spacing = 40; // Cover translation along final X in separated view, mm
slice_z = undef; // undef = off; otherwise keep only 0 <= world Z <= slice_z
main_color = "ivory";
cover_color = "#303238";

// ---------- Mating cover ----------
// Profile coordinates are the SAME X/Y coordinates as the white profile.
// The arc endpoints are locked to the OUTER corners of the white ears.
// Radius changes the curvature/depth, not the width or seating height.
cover_radius = 11.6; // OUTER circular radius; must be >= L/2 + W1
cover_wall = 1.0; // Nominal RADIAL thickness, added inward; rim stays fixed
cover_slider_clearance = 0.15; // Clearance at sliders ONLY; not the outside seam
cover_tongue_recess = 0.2; // Tongue top below the rim; 0 = flush, e.g. 0.3 = recessed
cover_wedge_width = 3.1; // Horizontal width from each OUTER arc edge, wall included

cover_end_length = 4.2; // Along the rack-base bend reference, from cut_start
cover_end_wall = 1.8; // Minimum radial thickness of the reinforcement's side walls
cover_end_flat_height = 3.2; // From OUTER arc's lowest midpoint up to the inside flat
cover_end_corner_r = 1.0; // Blend from the inside flat into the curved side walls; 0 = sharp

// ---------- Cover: opening and transverse cap at cut_end ----------
cover_top_cut_enabled = true;
cover_top_cut_depth = 12.9; // Straight inward offset of the back-cut plane, NOT arc length
cover_top_cut_width = 11.0; // Centred opening across the cover; leaves two side ears
cover_top_cut_angle_offset = 0; // Added to cut_end, degrees; e.g. -3 .. +3
// The tilted back plane is offset from the existing outer-roof end point.
// At zero offset it is exactly parallel to cut_end and 12.9 mm behind it.
cover_top_cap_enabled = true;
cover_top_cap_radius = 14; // Radius of the cap's EXPOSED INNER circular edge, in its plane
cover_top_cap_height = 5.7; // At centre: OUTER shell surface to the cap's INNER edge
cover_top_cap_thickness = 1.0; // Into the body, perpendicular to the back-cut plane
// The cap is at the BACK of the opening, not across the two free ear tips.
// Its outside is clipped to the unchanged cover surface.

// ---------- Cover: filled ears, locating pads and end screw tabs ----------
cover_ears_enabled = true; // Switch off to recover the previous open, thin ears
cover_ear_width = 4.2; // Nominal width from the cutout OUTWARD; shared by body and tab
// Can extend to the outer arc. Above the mating rim, only material that
// would collide with the main inside wall is trimmed by the ear envelope.
cover_ear_length = 11.6; // Screw face to the nominal locating-pin/surface-plane reference
// This sets the locating reference and inclination, not an independently cut pad.
// All ear material is continuous from cut_end to the BACK face of the cap.
// The filled support, working surface and screw tab share the opening's X edge.
cover_ear_main_clearance = 0.10; // Clearance to main-part walls and paired bosses
cover_ear_fill_recess = 0; // Lowers the common support/surface reference, not a separate layer

// Wider central opening only near the transverse CAP WALL. The original
// cover_top_cut_width remains unchanged near the screw ears. The widened
// segment occupies the last cover_ear_back_cut_length mm BEFORE the cap wall;
// it does not cut into the cap itself.

// TODO: Find mathcing param
cover_ear_back_cut_length = 9; // Measured forward from the cap's front face
cover_ear_back_cut_extra = 1.15; // EXTRA opening per side in that rear segment

// Photo-derived dimensions; adjust these independently after a trial fit.
cover_ear_tab_thickness = 1.5; // From cut_end inward; default leaves 0.1 mm to the main boss
cover_ear_tab_top_margin = 0.5; // MINIMUM material above head recess; checked, not a top-height setting
cover_ear_return_wall = 0.8; // INNER side return, beside the central cutout
cover_ear_return_length = 3.0; // Return length back from the free screw face
// The screw wall and inner return share ONE planar top, fitted under the main
// inner roof using cover_ear_main_clearance. Its angle is derived automatically
// from the bend and cover_ear_return_length; there is no independent return drop.

cover_ear_pad_height = 0.9; // Raises the ENTIRE filled working surface; NOT an added panel
cover_ear_pad_plane_inset = 0.7; // Inclination reference only; does not create an end step
// There is no separate pad solid. Its top is the top of the filled ear body.
// The inner side, screw face and cap-back face each use ONE common plane.

cover_ear_pin_from_outer = 3.4; // Outer rim to FAR edge of pin, includes pin diameter
cover_ear_pin_d = 1.2;
cover_ear_pin_height = 1; // Photo estimate, normal to the pad surface
cover_ear_pin_from_root = 1.8; // Nominal locating reference to pin CENTRE, along the surface
cover_ear_pin_hole_d = 1.46;
cover_ear_pin_hole_gap = 1.5; // Clear EDGE-to-EDGE gap along the pad, not centre pitch
cover_ear_pin_hole_depth = 4.0; // From working surface, through the upper material into the fill

// Sony service manual: the slider screws are 1.7 x 4.5 mm self-tapping.
cover_ear_screw_d = 2.0; // Through bore. Must CLEAR the 1.7 screw: if it cuts a thread
// in this 1 mm tab, its wedge splits the ear. Printed small holes shrink ~0.1-0.2 mm.
cover_ear_screw_head_d = 3.4; // Screw-head recess; +0.1 mm versus previous 3.2 mm
cover_ear_screw_head_depth = 0.5; // Shallow counterbore; +0.1 mm deeper than before
cover_ear_fn = 48;

cover_profile_view = "normal"; // With preview_2d: [normal, reinforcement, cap, ears]
cover_ear_section_depth = 7; // Actual ear section, measured inward normal to cut_end

cover_rack_width = 2.4;
cover_rack_height = 1.0; // Above the inner shell at the rack's centre X
// In the raw 2D profile, X increases to the right. This is the distance
// from the rack's LEFT edge to the arc's RIGHT outer edge (before mirroring).
cover_rack_from_right = 9;
cover_rack_mirror = false; // Flip the rack to the opposite side
cover_tooth_count = 11;
cover_tooth_d = 2;
cover_tooth_gap = 1; // TRUE clear arc distance between tooth footprints
cover_first_tooth_gap = 1; // Clear arc distance after the end reinforcement
cover_profile_fn = 180;
cover_tooth_fn = 64;
cover_fast_preview = true; // Coarser cross-section/teeth in F5; F6/STL full detail
// Bend tessellation stays matched to the white part even in fast preview.

// ---------- Cross-section dimensions ----------

slider_width = 2.7; // Projection inward from each inside wall

inner_slider_step = 1.5; // Depth from black line to TOP of L's foot
inner_slider_wall = 0.85; // Thickness of L's vertical leg
inner_slider_lip = 1; // Thickness of L's horizontal foot

outer_slider_wall = 0.8; // Thickness of reversed L's vertical leg
outer_slider_notch = 1.0; // Notch height BELOW existing ear bottom
outer_slider_depth = 5.2; // Black line to lowest hook tip
outer_slider_tip_r = 5; // Radius of curved diagonal, NOT bend radius

outer_slider_tip_width = slider_width - 0.2;

join_overlap = 0.02; // Small overlap at fixed attachments

// ---------- Screw bosses ----------

boss_hole_d = 1.4; // Paired bosses: plain round bore, grips fine as is
// MIDDLE boss only: 1.4 round was loose, 1.3 round split the boss. Keep the
// loose 1.4 bore and add crush ribs: the screw cuts its thread only into a few
// small ribs instead of expanding the whole ring.
// Tune the grip with boss_rib_d, not the bore.
third_boss_hole_d = 1.4;
boss_rib_d = 1.1; // Circle through the rib tips; smaller = tighter
boss_rib_count = 3;
boss_rib_r = 0.35; // Rounded rib radius
boss_outer_d = 3.2;
boss_outer_d2 = 4;
boss_fn = 48;

// two identical symmetric bosses
// A 4.5 mm screw seated in the 0.5 mm head recess reaches 5.0 mm past cut_end,
// i.e. 3.4 mm past the boss face (pair_boss_recess 1.6). 3.2 mm made it bottom
// out and jack the parts apart / crack the ear when tightened.
pair_boss_hole_depth = 4.0; // Blind depth from the unchanged open face
pair_boss_side_offset = 4.0; // center from nearest side edge
pair_boss_top_clear = 7; // from top edge to nearest boss edge
pair_boss_recess = 1.6; // mm inward from cut_end; 0 = flush
// Join each paired boss to its nearby side wall (the boss otherwise stands
// ~0.5 mm off the wall, a crevice the slicer cannot fill), so the wall backs
// the boss against splitting. The cover ears get a matching relief.
pair_boss_wall_web = true;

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
// 2D bore with inward rounded crush ribs. Used as a CUTTER outline.
module _ribbed_hole_2d(d) {
  assert(boss_rib_d > 0 && boss_rib_d < d, "Use 0 < boss_rib_d < bore.");
  assert(boss_rib_count >= 3 && boss_rib_r > 0);
  difference() {
    circle(d=d, $fn=boss_fn);
    for (i = [0:boss_rib_count - 1])
      rotate(90 + i * 360 / boss_rib_count)
        translate([boss_rib_d / 2 + boss_rib_r, 0])
          circle(r=boss_rib_r, $fn=24);
  }
}

module _ribbed_hole(h, d) {
  linear_extrude(height=h, convexity=4) _ribbed_hole_2d(d);
}

module _screw_hole(h, depth, d) {
  assert(d > 0);
  assert(depth > 0 && depth < h, "A blind hole needs 0 < depth < height.");
  translate([0, 0, h - depth])
    _ribbed_hole(depth + 0.02, d);
}

// EDIT THIS MODULE to change BOTH of the identical paired mounts.
// Pair-local coordinates:
//   z=0: unchanged OPEN FACE; negative Z: back into the part.
//   +Y: rounded, exposed side; -Y: straight sides toward the roof.
//   X: across the part's width.
// The blank is intentionally oversized. _clip_pair_to_roof() trims it
// AFTER placement, leaving only cavity material plus a small roof overlap.
// side: +1/-1 = direction of the nearby side wall along local X.
module pair_screw_mount(hole=false, od=boss_outer_d, hole_d=boss_hole_d, side=0) {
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
          // Web out to the side wall; _clip_pair_to_roof() trims it at the
          // wall's inner face, so it ends exactly on the wall.
          if (pair_boss_wall_web && side != 0)
            translate([side > 0 ? 0 : -reach, -reach])
              square([reach, reach]);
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
    od=boss_outer_d2,
    hole_d=third_boss_hole_d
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
            pair_screw_mount(hole=hole, side=sign(x_profile));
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
_cover_end_flat_height = max(cover_end_flat_height, _cover_end_wall);
_cover_end_flat_y = _cover_center_y - cover_radius + _cover_end_flat_height;
assert(cover_end_flat_height > 0 && cover_end_corner_r >= 0);
if (cover_end_flat_height < _cover_end_wall)
    echo("COVER END: flat height raised to the minimum wall thickness.");
if (_cover_end_flat_y >= _cover_seat_y)
    echo("COVER END: the flat reaches the rim; the end reinforcement closes the section.");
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

// Flatten only the INSIDE of the starting reinforcement. The exterior is
// still exactly the same sampled arc as the thin shell. Rounding the cavity
// retains the flat's specified Y coordinate and the side-wall radius.
module _cover_end_profile() {
    ri = cover_radius - _cover_end_wall;
    d = _cover_center_y - _cover_end_flat_y;
    cr = ri > 0 ? min(cover_end_corner_r, max(0, (ri + d) / 2 - 0.01)) : 0;
    difference() {
        _cover_outer_profile();
        if (ri > 0 && _cover_end_flat_y < _cover_seat_y) {
            if (cr > 0)
                offset(r=cr, $fn=_cover_profile_fn)
                    offset(delta=-cr)
                        _cover_end_cavity(ri);
            else
                _cover_end_cavity(ri);
        }
    }
}

module _cover_end_cavity(ri) {
    intersection() {
        translate([0, _cover_center_y]) circle(r=ri, $fn=_cover_profile_fn);
        translate([-_box, _cover_end_flat_y]) square([2 * _box, 2 * _box]);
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
            if (band) _cover_end_profile();
            else _cover_wall_profile();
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

// ---------- Cover: angled end opening and cap ----------
// Local coordinates for these two features:
//   X = across the cover (same handedness as the original 2D profile);
//   Y = along the tilted cut plane, inward from the outside of the cover;
//   Z = perpendicular to that plane, positive INTO the body.
// Origin remains _pb. All of this precedes the assembly's on_end transform.
_cover_top_angle = _angle + cut_end + cover_top_cut_angle_offset;
_cover_top_n = [sin(_cover_top_angle), -cos(_cover_top_angle), 0];
_cover_top_up = [cos(_cover_top_angle), sin(_cover_top_angle), 0];
_cover_top_pb_n = _pb * _cover_top_n;
_cover_top_pb_up = _pb * _cover_top_up;
_cover_top_plane_r = _cover_top_pb_n + cover_top_cut_depth;
_cover_top_active = cover_top_cut_enabled;

assert(cover_top_cut_width > 0 && cover_top_cut_width < 2 * _cover_half_w,
       "Opening width must leave some material on both sides.");
assert(cover_top_cut_depth > 0);
assert(abs(cut_end + cover_top_cut_angle_offset) < 90);
assert(!_cover_top_active ||
       (abs(_cover_top_plane_r) < _cover_min_r &&
        _cover_top_n * (_pa - _pb) > cover_top_cut_depth),
       "Back-cut plane lies beyond the cover; reduce its depth/angle.");
assert(cover_top_cap_radius >= _cover_half_w,
       "Cap's inner arc radius must span the cover half-width.");
assert(cover_top_cap_height > 0 && cover_top_cap_thickness > 0);
assert(!_cover_top_active || !cover_top_cap_enabled ||
       abs(_cover_top_plane_r + cover_top_cap_thickness) < _cover_min_r,
       "Cap extends beyond the cover bend; reduce depth or cap thickness.");

// Conservative angular bound: only nearby sections/teeth get a 3D cutter.
// The other 2D-profile sweeps retain their original lightweight CSG trees.
_cover_top_first_a = _cover_top_angle
    - asin(max(-1, min(1, _cover_top_plane_r / _cover_min_r)));

module _cover_top_frame() {
    multmatrix([
        [0, _cover_top_up.x, _cover_top_n.x, _pb.x],
        [0, _cover_top_up.y, _cover_top_n.y, _pb.y],
        [-1, 0, 0, 0],
        [0, 0, 0, 1]
    ]) children();
}

module _cover_top_opening() {
    _cover_top_frame()
        translate([-cover_top_cut_width / 2, -_box, -_box])
            cube([cover_top_cut_width, 2 * _box, _box + cover_top_cut_depth]);
}

module _cover_apply_top_opening(a1) {
    if (_cover_top_active && a1 >= _cover_top_first_a - 1e-7)
        difference() {
            children();
            _cover_top_opening();
        }
    else
        children();
}

// Intersect the theoretical swept cross-section with this actual tilted
// plane. Unlike copying the raw profile, this accounts for both the bend
// and cut angle when locating the cap's centre-height measurement.
function _cover_top_plane_y(profile_y, depth=cover_top_cut_depth) =
    sqrt(max(0, pow(_cover_r0 + profile_y, 2)
                   - pow(_cover_top_pb_n + depth, 2))) - _cover_top_pb_up;

_cover_cap_bottom_y = _cover_top_plane_y(_cover_center_y - cover_radius);
_cover_cap_inner_mid_y = _cover_cap_bottom_y + cover_top_cap_height;
_cover_cap_blank_bottom_y = min(_cover_cap_bottom_y,
    _cover_top_plane_y(_cover_center_y - cover_radius,
                      cover_top_cut_depth + cover_top_cap_thickness)) - 2 * join_overlap;
_cover_cap_steps = 2 * max(2, ceil(_cover_profile_fn
                        * asin(_cover_half_w / cover_top_cap_radius) / 360));
_cover_cap_half_angle = asin(_cover_half_w / cover_top_cap_radius);
_cover_cap_inner_path = [
    for (i=[0:_cover_cap_steps])
        let(a = -_cover_cap_half_angle + 2 * _cover_cap_half_angle * i / _cover_cap_steps)
        [i == 0 ? -_cover_half_w : i == _cover_cap_steps ? _cover_half_w :
             cover_top_cap_radius * sin(a),
         _cover_cap_inner_mid_y + cover_top_cap_radius * (1 - cos(a))]
];
if (_cover_top_active && cover_top_cap_enabled &&
    _cover_cap_inner_mid_y >= _cover_top_plane_y(_cover_seat_y))
    echo("COVER CAP: cap reaches the rim at centre; this setting closes the section.");

module _cover_cap_blank_profile() {
    polygon(concat(
        [[-_cover_half_w, _cover_cap_blank_bottom_y], [_cover_half_w, _cover_cap_blank_bottom_y]],
        [for (i=[len(_cover_cap_inner_path)-1:-1:0]) _cover_cap_inner_path[i]]
    ));
}

module _cover_cap_section_profile() {
    // For 2D inspection only. The actual 3D cap uses the common outer sweep
    // mesh as its envelope, avoiding a second differently faceted skin.
    intersection() {
        _cover_cap_blank_profile();
        polygon([for (p=_cover_outer_path) [p.x, _cover_top_plane_y(p.y)]]);
    }
}

module _cover_top_cap() {
    if (_cover_top_active && cover_top_cap_enabled)
        intersection() {
            _cover_top_frame()
                translate([0, 0, cover_top_cut_depth])
                    linear_extrude(height=cover_top_cap_thickness, convexity=4)
                        _cover_cap_blank_profile();
            // Matches the skin's original angular mesh AND original end cuts.
            _cover_section_sweep(_cover_lo, _cover_hi) _cover_outer_profile();
        }
}

// ---------- Cover: mounting ears ----------
// All ear details below use an END frame, independent of the optional tilt of
// the opening's back wall. X matches the original 2D profile; +Y points toward
// the main roof; +Z points INTO the body, exactly along _nb. Thus z=0 is cut_end.
// The existing paired screw axes and centres are reused, never re-measured.
_cover_ears_active = cover_ears_enabled && _cover_top_active;
_cover_ear_up = [cos(_angle + cut_end), sin(_angle + cut_end), 0];
_cover_ear_pb_up = _pb * _cover_ear_up;
_cover_ear_pb_n = _pb * _nb;
_cover_ear_pair_phi = _pair_boss_s / bend_r * 180 / PI;
_cover_ear_pair_root = _cover_r0 * [cos(_cover_ear_pair_phi), sin(_cover_ear_pair_phi), 0];
_cover_ear_screw_y = (_cover_ear_pair_root - _pb) * _cover_ear_up;
_cover_ear_front = 0; // EXACT cut_end plane, shared by shell, fill and screw face
_cover_ear_tab_back = _cover_ear_front + cover_ear_tab_thickness;
// Fill, surface and cap all terminate on this SAME back plane. The previous
// 12.9 / 13.3 / 13.9 mm independent ends created the visible staircase.
_cover_ear_back_depth = cover_top_cut_depth
    + (cover_top_cap_enabled ? cover_top_cap_thickness : 0);
_cover_ear_root = _cover_ear_front + cover_ear_length;
_cover_ear_pad_front = _cover_ear_tab_back + cover_ear_pad_plane_inset;
_cover_ear_fn = $preview && cover_fast_preview ? min(24, cover_ear_fn) : cover_ear_fn;

function _cover_ear_plane_y(profile_y, depth) =
    sqrt(max(0, pow(_cover_r0 + profile_y, 2) - pow(_cover_ear_pb_n + depth, 2)))
        - _cover_ear_pb_up;
function _cover_ear_rim_y(depth) =
    _cover_ear_plane_y(_cover_seat_y - cover_ear_fill_recess, depth);

// ONE straight top across the complete L, instead of a square screw-wall top
// and a separately lowered return. In this end frame, the white inner roof is
// y(z) = sqrt(r0^2 - (pb_n + z)^2) - pb_up. Use the chord of its clearance
// curve over the full return length: a chord remains INSIDE the circular
// cavity, unlike a tangent. Both walls use the very same affine function.
_cover_ear_top_z0 = _cover_ear_front;
_cover_ear_top_z1 = _cover_ear_front + max(cover_ear_tab_thickness, cover_ear_return_length);
// Inscribed-circle guard keeps the top inside the faceted clearance envelope,
// so that envelope cannot shave tiny non-coplanar patches from either wall.
// This is less than 0.001 mm radially at the default bend tessellation.
_cover_ear_top_mesh_da = (_cover_hi - _cover_lo) /
    max(1, floor(_cover_bend_fn * (_cover_hi - _cover_lo) / 360));
_cover_ear_top_r = (_cover_r0 - cover_ear_main_clearance)
    * cos(_cover_ear_top_mesh_da / 2) - 1e-5;
function _cover_ear_top_roof_y(depth) =
    sqrt(max(0, _cover_ear_top_r * _cover_ear_top_r
                - pow(_cover_ear_pb_n + depth, 2))) - _cover_ear_pb_up;
_cover_ear_top = _cover_ear_top_roof_y(_cover_ear_top_z0);
_cover_ear_top_slope = (_cover_ear_top_roof_y(_cover_ear_top_z1) - _cover_ear_top)
    / (_cover_ear_top_z1 - _cover_ear_top_z0);
function _cover_ear_top_y(depth) =
    _cover_ear_top + _cover_ear_top_slope * (depth - _cover_ear_top_z0);
// Anchor the complete ear to the opening, not to the screw centre. Otherwise
// rounding/clamping the tab position leaves a little shelf on the filled face.
// Only the HOLE is anchored to x_pair; the flat side is shared by all features.
_cover_ear_inner_x = cover_top_cut_width / 2;
_cover_ear_back_inner_x = _cover_ear_inner_x + cover_ear_back_cut_extra;
_cover_ear_back_cut_width = cover_top_cut_width + 2 * cover_ear_back_cut_extra;
// The wall the widened opening runs into is the FRONT FACE of the cap,
// at cover_top_cut_depth. The cap itself occupies the material behind it.
_cover_ear_back_cut_end = cover_top_cut_depth;
_cover_ear_back_cut_start = _cover_ear_back_cut_end - cover_ear_back_cut_length;
_cover_ear_outer_x = _cover_ear_inner_x + cover_ear_width;
_cover_ear_max_width = _cover_half_w - _cover_ear_inner_x;
_cover_ear_cavity_half_w = L / 2 - cover_ear_main_clearance;
// The full nominal width is allowed below the main-part seating plane.
// The upper tab/working surface must still fit in the actual cavity.
_cover_ear_usable_outer_x = min(_cover_ear_outer_x, _cover_ear_cavity_half_w);
function _cover_ear_center(x_pair) = _cover_ear_inner_x + cover_ear_width / 2;

// One straight working-surface plane. The filled material extends ALL THE WAY
// down from it to the arc; there is no cuboid resting on a second, shorter fill.
_cover_ear_pad_slope = (_cover_ear_rim_y(_cover_ear_root)
    - _cover_ear_rim_y(_cover_ear_pad_front)) / (_cover_ear_root - _cover_ear_pad_front);
_cover_ear_pad_scale = sqrt(1 + _cover_ear_pad_slope * _cover_ear_pad_slope);
_cover_ear_pad_length = (_cover_ear_root - _cover_ear_pad_front) * _cover_ear_pad_scale;
_cover_ear_pin_x = _cover_half_w - cover_ear_pin_from_outer + cover_ear_pin_d / 2;
_cover_ear_hole_v = cover_ear_pin_from_root + cover_ear_pin_d / 2
    + cover_ear_pin_hole_gap + cover_ear_pin_hole_d / 2;
// A generous lower blank limit; the shared exterior envelope trims it to the arc.
_cover_ear_blank_bottom = min(
    _cover_ear_plane_y(_cover_center_y - cover_radius, _cover_ear_front),
    _cover_ear_plane_y(_cover_center_y - cover_radius, _cover_ear_root)) - 1;

if (_cover_ears_active) {
    assert(cover_ear_width > 0 && cover_ear_length > 0);
    assert(cover_ear_main_clearance >= 0 && cover_ear_main_clearance < H &&
           _cover_ear_cavity_half_w > _cover_ear_inner_x,
           "Ear clearance consumes the space between the cutout and the main wall.");
    assert(cover_ear_width <= _cover_ear_max_width + 1e-7,
           str("cover_ear_width must be <= ", _cover_ear_max_width,
               " mm to stay inside the outer arc with this cutout width."));
    assert(cover_ear_back_cut_length > 0 &&
           cover_ear_back_cut_length < _cover_ear_back_cut_end,
           "Rear widened cut must be shorter than the distance from cut_end to the cap wall.");
    assert(cover_ear_back_cut_extra >= 0 &&
           _cover_ear_back_inner_x < _cover_ear_usable_outer_x,
           "Rear widened cut consumes the complete ear working surface.");
    assert(_cover_ear_tab_back <= pair_boss_recess - cover_ear_main_clearance + 1e-7,
           "The flush screw wall is too thick for the main boss recess/clearance.");
    assert(cover_ear_fill_recess >= 0 && cover_ear_fill_recess < H);
    assert(cover_ear_tab_thickness > cover_ear_screw_head_depth && cover_ear_screw_head_depth >= 0);
    assert(cover_ear_tab_top_margin >= 0 && cover_ear_screw_d > 0 &&
           cover_ear_screw_head_d >= cover_ear_screw_d);
    assert(_cover_ear_top_z1 > _cover_ear_top_z0 && _cover_ear_top_r > 0 &&
           max(abs(_cover_ear_pb_n + _cover_ear_top_z0),
               abs(_cover_ear_pb_n + _cover_ear_top_z1)) < _cover_ear_top_r,
           "The return extends beyond the main roof arc; reduce its length or clearance.");
    // Inspect the WHOLE head-pocket depth and tab thickness, not just z=0.
    // The slope is linear, so its minimum on each interval is at an endpoint.
    assert(min(_cover_ear_top_y(_cover_ear_front),
               _cover_ear_top_y(_cover_ear_front + cover_ear_screw_head_depth))
               >= _cover_ear_screw_y + cover_ear_screw_head_d / 2 + cover_ear_tab_top_margin,
           "The roof-fitting top leaves too little material above the head recess.");
    assert(min(_cover_ear_top_y(_cover_ear_front),
               _cover_ear_top_y(_cover_ear_tab_back))
               > _cover_ear_screw_y + cover_ear_screw_d / 2,
           "The sloped roof cut opens the shaft bore through the top of the tab.");
    assert(_cover_ear_root > _cover_ear_pad_front,
           "Ear length must leave room behind the screw tab for the pad.");
    assert(cover_ear_return_wall > 0 && cover_ear_return_wall < cover_ear_width);
    assert(cover_ear_return_length > cover_ear_tab_thickness &&
           cover_ear_return_length < cover_ear_length);
    assert(cover_ear_pad_height > 0 && cover_ear_pad_plane_inset >= 0);
    assert(cover_ear_pin_d > 0 && cover_ear_pin_height > 0 && cover_ear_pin_hole_d > 0 &&
           cover_ear_pin_hole_gap >= 0 && cover_ear_pin_hole_depth > 0 && cover_ear_fn >= 12);
    assert(cover_ear_pin_from_root - cover_ear_pin_d / 2 > 0 &&
           _cover_ear_hole_v + cover_ear_pin_hole_d / 2 < _cover_ear_pad_length,
           "Pin and hole must fit along the pad; adjust their root offset or pad length.");
    // Check actual usable material, not the nominal blank width. Increasing
    // width must not silently approve a counterbore or locating feature which
    // would be clipped by the main-wall clearance envelope.
    for (xp = [_pair_left_x, _pair_right_x]) {
        assert(abs(xp) - cover_ear_screw_head_d / 2 > _cover_ear_inner_x &&
               abs(xp) + cover_ear_screw_head_d / 2 < _cover_ear_usable_outer_x,
               "Screw-head recess must fit between the normal front cutout and the cleared outer side of the tab.");
        // The boss-relief cutter remains in charge of the mating shape. Ensure
        // it cannot erase the ENTIRE inner return beside the boss's straight rib.
        inner_web = abs(xp) - boss_outer_d / 2 - cover_ear_main_clearance - _cover_ear_inner_x;
        assert(inner_web > 0,
               "Main boss leaves no inner return: reduce cutout width or move the paired boss outward.");
        if (cover_ear_return_wall > inner_web)
            echo("COVER EARS: inner return is locally relieved to clear the main boss.");
    }
    pin_edge_r = max(cover_ear_pin_d, cover_ear_pin_hole_d) / 2;
    assert(_cover_ear_pin_x - pin_edge_r > _cover_ear_back_inner_x &&
           _cover_ear_pin_x + pin_edge_r < _cover_ear_usable_outer_x,
           "Pin/hole must fit inside the rear-widened working surface; adjust width, cut widening, or outer-edge offset.");
    if (_cover_ear_outer_x > _cover_ear_cavity_half_w + 1e-7)
        echo(str("COVER EARS: nominal width ", cover_ear_width,
                 " mm retained below the rim; only the upper outside material is trimmed for main-wall clearance."));
    if (_cover_ear_root > _cover_ear_back_depth)
        echo("COVER EARS: locating reference lies behind cap; check pin placement.");
}

// Inverse transform for an actual section through the finished solids.
module _cover_in_ear_frame() {
    multmatrix([
        [0, 0, -1, 0],
        [_cover_ear_up.x, _cover_ear_up.y, 0, -_cover_ear_pb_up],
        [_nb.x, _nb.y, 0, -_cover_ear_pb_n],
        [0, 0, 0, 1]
    ]) children();
}

module _cover_inspect_ear_section() {
    projection(cut=true)
        translate([0, 0, -cover_ear_section_depth])
            _cover_in_ear_frame() children();
}

module _cover_ear_frame() {
    multmatrix([
        [0, _cover_ear_up.x, _nb.x, _pb.x],
        [0, _cover_ear_up.y, _nb.y, _pb.y],
        [-1, 0, 0, 0],
        [0, 0, 0, 1]
    ]) children();
}

// Pad-local X = transverse (outward on either side), Y = toward the free tip,
// Z = outward normal of the flat pad. Reflected as a complete feature pair.
module _cover_ear_pad_frame(x_pair) {
    side = x_pair < 0 ? -1 : 1;
    sc = _cover_ear_pad_scale;
    m = _cover_ear_pad_slope;
    _cover_ear_frame()
        translate([side * _cover_ear_center(x_pair),
                   _cover_ear_rim_y(_cover_ear_root) - join_overlap, _cover_ear_root])
            multmatrix([
                [side, 0, 0, 0],
                [0, -m/sc, 1/sc, 0],
                [0, -1/sc, -m/sc, 0],
                [0, 0, 0, 1]
            ]) children();
}

// Solid circular-sided triangles, NOT a second rail or a thick hollow skin.
// The back wall follows cover_top_cut_angle_offset; the outside stays on the
// exact same sampled arc/sweep as the existing cover.
module _cover_ear_fill_profile() {
    // Flatten the two masks into one 2D region before the sweep. This avoids
    // depending on an implicit union of a for-loop inside an intersection.
    render(convexity=2) intersection() {
        _cover_outer_profile();
        // Explicit union: the two disjoint side masks form ONE operand
        // of the intersection with the circular envelope.
        union() {
            for (side = [-1, 1])
                scale([side, 1])
                    translate([cover_top_cut_width / 2, -_box])
                        square([_cover_half_w - cover_top_cut_width / 2 + join_overlap,
                                _box + _cover_seat_y - cover_ear_fill_recess]);
        }
    }
}

// Two common longitudinal planes for ALL added ear material. The cap-back
// plane follows its tilt; the screw face always remains on cut_end.
module _cover_ear_shared_ends() {
    _slider_keep_side(-_cover_top_n,
        _pb + _cover_top_n * _cover_ear_back_depth)
        _slider_keep_side(_nb, _pb)
            children();
}

module _cover_ear_filled_roots() {
    _cover_ear_shared_ends()
        _cover_section_sweep(_cover_lo, _cover_hi)
            _cover_ear_fill_profile();
}

// FULL-HEIGHT prism below the working surface, not a thin raised slab.
// Its X face coincides exactly with the opening and the upright screw wall.
// Clip the oversized bottom to the ORIGINAL curved exterior once, afterwards.
module _cover_ear_continuous_body(x_pair) {
    reach = 2 * (cover_radius + cover_top_cut_depth + cover_ear_length);
    _cover_ear_pad_frame(x_pair)
        translate([-cover_ear_width/2, -reach, -reach])
            cube([cover_ear_width, 2*reach, reach + cover_ear_pad_height]);
}

// Extrude a planar side profile across X. The only sloping edge is evaluated
// on the same top plane for BOTH the screw wall and the full-height return.
module _cover_ear_wall_strip(x0, width, length, start=0) {
    multmatrix([
        [0,0,1,x0],
        [0,1,0,0],
        [-1,0,0,0],
        [0,0,0,1]
    ])
        linear_extrude(height=width, convexity=2)
            polygon([
                [-(_cover_ear_front + start), _cover_ear_blank_bottom],
                [-(_cover_ear_front + start), _cover_ear_top_y(_cover_ear_front + start)],
                [-(_cover_ear_front + start + length),
                    _cover_ear_top_y(_cover_ear_front + start + length)],
                [-(_cover_ear_front + start + length), _cover_ear_blank_bottom]
            ]);
}

module _cover_ear_tabs() {
    for (xp = [_pair_left_x, _pair_right_x]) {
        side = xp < 0 ? -1 : 1;
        _cover_ear_frame()
            scale([side, 1, 1])
                union() {
                    // Screw face remains on cut_end; the TOP is acute rather
                    // than perpendicular to it. Existing bore axes do not move.
                    _cover_ear_wall_strip(_cover_ear_inner_x, cover_ear_width,
                                          cover_ear_tab_thickness);
                    // Inner wall follows the ACTUAL local cutout edge. It stays
                    // on the normal edge near the screw ears. Only the portion that
                    // reaches the rear widened segment moves outward with that cut.
                    if (min(cover_ear_return_length, _cover_ear_back_cut_start) > 0)
                        _cover_ear_wall_strip(_cover_ear_inner_x, cover_ear_return_wall,
                            min(cover_ear_return_length, _cover_ear_back_cut_start));
                    if (cover_ear_return_length > _cover_ear_back_cut_start)
                        _cover_ear_wall_strip(_cover_ear_back_inner_x, cover_ear_return_wall,
                            min(cover_ear_return_length, _cover_ear_back_cut_end)
                                - _cover_ear_back_cut_start,
                            _cover_ear_back_cut_start);
                }
    }
}

// This mask allows material ABOVE the black rim (toward the grey cavity), but
// never outside the curved black skin. It also leaves running roof clearance.
// The same sweep mesh prevents micro-slivers where new and existing skin meet.
module _cover_ear_envelope() {
    // Shared end planes are applied by _cover_ear_shared_ends().
    // Below y=-H, retain the COMPLETE original outer arc: this is the mating
    // shoulder, not a main-wall collision. Above it, the true main cavity has
    // sides at x=+/-L/2 and a roof at y=0. Apply clearance ONLY in that upper
    // region, so wider ear bodies are allowed without intersecting the main.
    // This does not narrow the inner cutout or move the inner return wall.
    _slider_keep_side(_na, _pa)
        rotate([0, 0, _cover_lo])
            rotate_extrude(angle=_cover_hi-_cover_lo, convexity=4, $fn=_cover_bend_fn)
                translate([_cover_r0, 0]) rotate(-90)
                    union() {
                        _cover_outer_profile();
                        translate([-_cover_ear_cavity_half_w, _cover_seat_y - join_overlap])
                            square([2*_cover_ear_cavity_half_w,
                                    -cover_ear_main_clearance - _cover_seat_y + join_overlap]);
                    }
}

// Relief for the ORIGINAL paired bodies, including their straight roof-side
// ribs, not just their circular ends. Starts behind the new tab's mating face.
module _cover_ear_boss_relief() {
    rr = boss_outer_d / 2 + cover_ear_main_clearance;
    _cover_ear_frame()
        for (xp = [_pair_left_x, _pair_right_x])
            translate([xp, _cover_ear_screw_y, _cover_ear_tab_back])
                linear_extrude(height=max(cover_ear_length, cover_top_cut_depth) + 5, convexity=4)
                    union() {
                        circle(r=rr, $fn=cover_ear_fn);
                        translate([-rr, 0]) square([2*rr, 2*cover_radius + G]);
                        // Matches pair_boss_wall_web: everything outboard
                        // of the boss axis and above it.
                        if (pair_boss_wall_web)
                            translate([xp > 0 ? 0 : -2*cover_radius,
                                       -cover_ear_main_clearance])
                                square([2*cover_radius, 2*cover_radius + G]);
                    }
}

// Widen ONLY the portion of the central opening nearest the cap wall.
// The screw-ear end keeps the normal cover_top_cut_width. The cutter runs
// from (cap wall - length) TO the cap's front face, but never through the cap.
module _cover_ear_back_cutout() {
    if (cover_ear_back_cut_extra > 0 && cover_ear_back_cut_length > 0)
        _cover_ear_frame()
            translate([-_cover_ear_back_cut_width/2, -_box,
                       _cover_ear_back_cut_start - join_overlap])
                cube([_cover_ear_back_cut_width, 2*_box,
                      cover_ear_back_cut_length + join_overlap]);
}

module _cover_ear_holes() {
    for (xp = [_pair_left_x, _pair_right_x]) {
        // The shaft bore and counterbore are coaxial with the ORIGINAL paired
        // holes, including changes to their station, side offset and cut_end.
        _cover_ear_frame()
            translate([xp, _cover_ear_screw_y, _cover_ear_front - join_overlap]) {
                cylinder(h=cover_ear_length + 2*join_overlap,
                         d=cover_ear_screw_d, $fn=cover_ear_fn);
                if (cover_ear_screw_head_depth > 0)
                    cylinder(h=cover_ear_screw_head_depth + join_overlap,
                             d=cover_ear_screw_head_d, $fn=cover_ear_fn);
            }
        // Small blind hole through the working surface INTO the solid fill. Its gap is
        // measured along the actual inclined working surface (not projected onto Z).
        _cover_ear_pad_frame(xp)
            translate([_cover_ear_pin_x - _cover_ear_center(xp), _cover_ear_hole_v,
                       cover_ear_pad_height - cover_ear_pin_hole_depth])
                cylinder(h=cover_ear_pin_hole_depth + join_overlap,
                         d=cover_ear_pin_hole_d, $fn=cover_ear_fn);
    }
}

// Return UNDRILLED added material. Final cutting happens after the cover
// skin, cap, fills, uprights and pins have been combined. Thus no old shell
// or cap can silently refill a small hole, shaft bore or screw-head recess.
module _cover_mounting_ears() {
    if (_cover_ears_active)
        union() {
            _cover_ear_filled_roots();
            _cover_ear_shared_ends()
                intersection() {
                    union() {
                        _cover_ear_tabs();
                        for (xp = [_pair_left_x, _pair_right_x])
                            _cover_ear_continuous_body(xp);
                    }
                    _cover_ear_envelope();
                }
            for (xp = [_pair_left_x, _pair_right_x])
                _cover_ear_pad_frame(xp)
                    translate([_cover_ear_pin_x - _cover_ear_center(xp), cover_ear_pin_from_root,
                               cover_ear_pad_height - join_overlap])
                        cylinder(h=cover_ear_pin_height + join_overlap,
                                 d=cover_ear_pin_d, $fn=_cover_ear_fn);
        }
}

// Conservative local bound keeps these cutters off the distant rack/rails.
// This also avoids multiplying every tooth's CSG tree in the interactive view.
_cover_ear_finish_a = _cover_top_angle - asin(max(-1, min(1,
    (_cover_top_pb_n + _cover_ear_back_depth + cover_ear_pin_hole_depth + 1)
    / _cover_min_r)));
function _cover_in_ear_region(a) = _cover_ears_active && a >= _cover_ear_finish_a;

module _cover_finish_ears() {
    if (_cover_ears_active)
        difference() {
            union() children();
            _cover_ear_back_cutout();
            _cover_ear_boss_relief();
            _cover_ear_holes();
        }
    else
        children();
}

module _cover_teeth(ear_region=false) {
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
        if (_cover_in_ear_region(a + _cover_tooth_half_a) == ear_region)
          _cover_apply_top_opening(a + _cover_tooth_half_a)
            rotate([0, 0, a])
            translate([_cover_tooth_center_r, 0, -_cover_rack_x1])
                linear_extrude(height=cover_rack_width, convexity=2)
                    polygon(tooth_profile);
    }
}

// The distant sections remain untouched and inexpensive to preview.
module _cover_shell_sections(ear_region=false) {
    for (i=[0:len(_cover_stations)-2]) {
        a0 = _cover_stations[i];
        a1 = _cover_stations[i+1];
        mid = (a0+a1)/2;
        overlap = i == 0 ? 0 : min(join_overlap / _cover_r0 * 180 / PI,
                                  (a0-_cover_stations[i-1])/4);
        if (_cover_in_ear_region(a1) == ear_region)
            _cover_apply_top_opening(a1)
                _cover_section_sweep(a0-overlap, a1)
                _cover_section_profile(
                    rail=_cover_has_rail(mid),
                    band=mid < _cover_band_end_a,
                    rack=mid >= _cover_band_end_a && mid < _cover_rack_end_a
                );
    }
}

module cover_part_bent() {
    union() {
        _cover_shell_sections(ear_region=false);
        _cover_teeth(ear_region=false);
        // ALL material near the ear goes through the SAME final subtraction.
        _cover_finish_ears()
            union() {
                _cover_shell_sections(ear_region=true);
                _cover_teeth(ear_region=true);
                _cover_top_cap();
                _cover_mounting_ears();
            }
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

module _preview_mesh() {
    if ($preview && preview_mesh) render(convexity=12) children();
    else children();
}

assert(cover_profile_view == "normal" || cover_profile_view == "reinforcement" ||
       cover_profile_view == "cap" || cover_profile_view == "ears", "Unknown cover_profile_view.");

if (preview_2d) {
    // The cap view is in the tilted back-cut plane, not the raw section plane.
    // Do not overlay an unrelated white cross-section onto that inspection view.
    if (_show_main && cover_profile_view != "cap") {
        if (cover_profile_view == "ears")
            color("gray") _cover_inspect_ear_section() main_part_bent();
        else {
            color("gray") polygon(path);
            color("royalblue") _slider_pair(inner_slider_path);
            color("deepskyblue") _slider_pair(outer_slider_path);
        }
    }
    if (_show_cover)
        translate([_cover_shift, 0])
            color(cover_color)
                render()
                    if (cover_profile_view == "cap")
                        translate([0, -_cover_cap_bottom_y])
                            _cover_cap_section_profile();
                    else if (cover_profile_view == "ears")
                        _cover_inspect_ear_section() cover_part_bent();
                    else if (cover_profile_view == "reinforcement")
                        _cover_section_profile(rail=_cover_has_rail(_cover_start_a + 1e-6),
                                               band=true, rack=false);
                    else
                        _cover_section_profile(rail=true, rack=true);
} else {
    // Clip AFTER positioning: the clipping height is final/world Z.
    // Keep colors on separate operands rather than on a Boolean union.
    if (_show_main)
        color(main_color)
            _preview_mesh()
                _world_z_slice()
                    _slider_stand_on_end(on_end)
                        main_part_bent();
    if (_show_cover)
        color(cover_color)
            _preview_mesh()
                _world_z_slice()
                    translate([_cover_shift, 0, 0])
                        _slider_stand_on_end(on_end)
                            cover_part_bent();
}
