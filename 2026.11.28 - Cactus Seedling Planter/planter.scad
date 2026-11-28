// Cactus seedling planter: a celled box that sits in a drainage tray.
// Three of them fit side by side in an IKEA BAGGEBO cabinet (inside ~450 x 260 mm).
//
// Every top-level variable can be overridden from the command line, e.g.
//   openscad -o box.stl  -D 'part="box"'  -D cols=5 -D rows=9 planter.scad
//   openscad -o tray.stl -D 'part="tray"' planter.scad
//
// Layout (Z from the tray bottom):
//   - tray: watertight, posts on its floor hold the box floor above the water. Only the
//     top `insert_depth` of the tray is taken by the box, the rest of `tray_h` is for water
//   - box: the lower part is narrower and drops into the tray (locating ribs keep it from
//     sliding), a 45 deg step widens it back to the tray's outer size `air_gap` above the
//     tray rim. Air goes in through that gap, down between box and tray walls and into the
//     space under the floor, so the drainage slots also let the roots breathe.

include <BOSL2/std.scad>

$fa = $preview ? 6 : 2;
$fs = $preview ? 1 : 0.25;

/* [Part] */
part = "assembly"; // [assembly, box, tray, section]

/* [Cabinet] */
cabinet_x = 450; // inside width the trays are laid out along
cabinet_y = 260; // inside depth
boxes_x = 3; // trays side by side along X
cabinet_gap = 2; // gap between trays and to the cabinet walls
max_y = 250; // printer bed limit for the long side

/* [Tray] */
tray_h = 20; // total outer height, raising it makes the water reservoir deeper
tray_wall_t = 1.6;
tray_floor_t = 1.6;
corner_r = 4; // outer corner radius of tray and box
insert_depth = 6; // how deep the box sits inside the tray
post_d = 5; // posts on the tray floor the box stands on
post_pitch = 30; // approximate spacing of the posts
post_inset = 8; // distance from post centres to the tray inner wall

/* [Box] */
soil_h = 60; // depth of soil (from top of the floor to the rim)
wall_t = 1.2; // outer box wall
floor_t = 1.6;
divider_t = 0.8;
divider_drop = 0; // lower the dividers below the rim by this much
cols = 4; // cells along X
rows = 7; // cells along Y

/* [Fit] */
side_gap = 2.5; // air gap between the narrow part of the box and the tray wall
fit_clearance = 0.5; // clearance between the locating ribs and the tray wall
air_gap = 3; // gap between the tray rim and the step of the box
step_angle = 45; // angle of the step from vertical (45 prints without supports)
rib_w = 4;
ribs_x = 2; // ribs on the front/back faces
ribs_y = 3; // ribs on the left/right faces

/* [Drainage] */
slot_w = 1.2; // slot width: narrow enough to hold gritty soil, wide enough not to clog
slot_pitch = 4; // centre to centre distance between slots
slot_margin = 2.5; // solid floor kept around the dividers and outer walls

// ---------------------------------------------------------------------------
// Derived sizes

eps = 0.01;

tray_x = (cabinet_x - (boxes_x + 1) * cabinet_gap) / boxes_x;
tray_y = min(cabinet_y - 2 * cabinet_gap, max_y);
tray_in = [tray_x - 2 * tray_wall_t, tray_y - 2 * tray_wall_t];
tray_in_h = tray_h - tray_floor_t;
standoff = tray_in_h - insert_depth; // box floor height above the tray floor = water depth

box_h = floor_t + soil_h;
box_z = tray_floor_t + standoff; // box bottom in tray coordinates
box_top = [tray_x, tray_y]; // upper part is flush with the tray outside
box_low = tray_in - 2 * [side_gap, side_gap]; // part that goes into the tray
step = tray_wall_t + side_gap; // how much the box widens at the step
step_z1 = tray_h + air_gap - box_z; // start of the step (box coordinates)
step_z2 = step_z1 + step / tan(step_angle); // end of the step
inner_shift = wall_t * tan(step_angle / 2); // keeps the slanted wall wall_t thick

inner_top = box_top - 2 * [wall_t, wall_t];
inner_low = box_low - 2 * [wall_t, wall_t];
cell = [
  (inner_top.x - (cols - 1) * divider_t) / cols,
  (inner_top.y - (rows - 1) * divider_t) / rows,
];

function clamp_r(r) = max(r, 0.5);

assert(step_z1 > floor_t + inner_shift, "box is too short below the step, increase insert_depth or air_gap");
assert(step_z2 + inner_shift < box_h, "soil_h is too small for the step");
assert(standoff > 1, "tray_h is too small for insert_depth");

echo(str("Tray ", tray_x, " x ", tray_y, " x ", tray_h, " mm"));
echo(str("Box  ", box_top.x, " x ", box_top.y, " x ", box_h, " mm, total stack ", box_z + box_h, " mm"));
echo(str("Grid ", cols, " x ", rows, " = ", cols * rows, " cells of ", cell.x, " x ", cell.y, " mm"));
echo(str("Soil per box ~", round(inner_top.x * inner_top.y * soil_h / 1e5) / 10, " L"));
echo(str("Tray holds ~", round(tray_in.x * tray_in.y * standoff / 1000), " ml (", standoff, " mm deep) before touching the box"));

// Grid options: for each column count, the row count giving the squarest cells
for (c = [2:8]) {
  cw = (inner_top.x - (c - 1) * divider_t) / c;
  r = max(1, round((inner_top.y + divider_t) / (cw + divider_t)));
  ch = (inner_top.y - (r - 1) * divider_t) / r;
  echo(str("  option ", c, " x ", r, " = ", c * r, " cells of ", round(cw * 10) / 10, " x ", round(ch * 10) / 10, " mm"));
}

// ---------------------------------------------------------------------------
// Helpers

module rrect(size, h, r, z = 0) {
  up(z) linear_extrude(h) rect(size, rounding=clamp_r(r));
}

// Solid with a narrow bottom, a slanted step and a wider top
module stepped(low, top, r_top, z0, z1, z2, z3) {
  r_low = r_top - (top.x - low.x) / 2;
  hull() {
    rrect(low, z1 - z0, r_low, z0);
  }
  hull() {
    rrect(low, eps, r_low, z1 - eps);
    rrect(top, eps, r_top, z2);
  }
  rrect(top, z3 - z2, r_top, z2);
}

// ---------------------------------------------------------------------------
// Box

module box() {
  difference() {
    union() {
      difference() {
        stepped(box_low, box_top, corner_r, 0, step_z1, step_z2, box_h);
        stepped(
          inner_low, inner_top, corner_r - wall_t,
          floor_t, step_z1 + inner_shift, step_z2 + inner_shift, box_h + 1
        );
      }

      // Dividers, clipped to the outer shape
      intersection() {
        stepped(box_low, box_top, corner_r, 0, step_z1, step_z2, box_h);
        union() {
          for (i = [1:1:cols - 1])
            right(-inner_top.x / 2 + i * (cell.x + divider_t) - divider_t / 2)
              cuboid([divider_t, inner_top.y + eps, box_h - divider_drop], anchor=BOTTOM);
          for (j = [1:1:rows - 1])
            back(-inner_top.y / 2 + j * (cell.y + divider_t) - divider_t / 2)
              cuboid([inner_top.x + eps, divider_t, box_h - divider_drop], anchor=BOTTOM);
        }
      }

      locating_ribs();
    }

    drainage_slots();
  }
}

// Ribs on the narrow part that centre the box in the tray. They end in the step so their
// tops have no overhang, and have a lead-in at the bottom.
module locating_ribs() {
  p = side_gap - fit_clearance;
  top = step_z1 + p * tan(step_angle);
  lead = min(p * 1.5, top / 2);

  module rib() {
    // grows outwards along +Y
    hull() {
      cuboid([rib_w, eps, top], anchor=BOTTOM + FWD);
      up(lead) cuboid([rib_w, p, top - lead], anchor=BOTTOM + FWD);
    }
  }

  for (s = [-1, 1]) {
    for (i = [0:1:ribs_x - 1])
      right((i - (ribs_x - 1) / 2) * box_low.x / ribs_x)
        back(s * (box_low.y / 2 - eps)) zrot(s > 0 ? 0 : 180) rib();
    for (j = [0:1:ribs_y - 1])
      back((j - (ribs_y - 1) / 2) * box_low.y / ribs_y)
        right(s * (box_low.x / 2 - eps)) zrot(s > 0 ? -90 : 90) rib();
  }
}

// Slots along Y in every cell, kept clear of the dividers and of the outer walls
module drainage_slots() {
  usable = cell - 2 * [slot_margin, slot_margin];
  n = max(1, floor((usable.x - slot_w) / slot_pitch) + 1);
  slot_l = usable.y - slot_w;

  // Built-in 2D shapes only: BOSL2's rounded cuboid is evaluated in script and with a few
  // hundred slots dominated the render time.
  down(floor_t) linear_extrude(floor_t * 3) intersection() {
      rect(inner_low - 2 * [slot_margin, slot_margin], rounding=clamp_r(corner_r - wall_t - slot_margin));
      for (i = [0:1:cols - 1], j = [0:1:rows - 1]) {
        cx = -inner_top.x / 2 + cell.x / 2 + i * (cell.x + divider_t);
        cy = -inner_top.y / 2 + cell.y / 2 + j * (cell.y + divider_t);
        for (k = [0:1:n - 1])
          translate([cx + (k - (n - 1) / 2) * slot_pitch, cy])
            hull() for (s = [-1, 1]) translate([0, s * (slot_l - slot_w) / 2]) circle(d=slot_w);
      }
    }
}

// ---------------------------------------------------------------------------
// Tray

module tray() {
  difference() {
    rrect([tray_x, tray_y], tray_h, corner_r);
    rrect(tray_in, tray_h, corner_r - tray_wall_t, tray_floor_t);
    // Lead-in chamfer on the inner rim
    up(tray_h - 1) hull() {
      rrect(tray_in, eps, corner_r - tray_wall_t);
      rrect(tray_in + [1, 1], eps, corner_r - tray_wall_t + 0.5, 1 + eps);
    }
  }

  // Posts the box floor rests on
  area = box_low - 2 * [post_inset, post_inset] + 2 * [side_gap, side_gap];
  nx = max(2, round(area.x / post_pitch) + 1);
  ny = max(2, round(area.y / post_pitch) + 1);
  up(tray_floor_t - eps)
    grid_copies(n=[nx, ny], size=area)
      cyl(d=post_d, h=standoff + eps, chamfer2=0.4, anchor=BOTTOM);
}

// ---------------------------------------------------------------------------

if (part == "box") {
  box();
} else if (part == "tray") {
  tray();
} else if (part == "section") {
  // Cut through the middle of a cell column to check the fit
  back_half(s=1000, y=-inner_top.y / 2 + cell.y / 2) {
    color("tan") tray();
    color("seagreen") up(box_z) box();
  }
} else {
  color("tan") tray();
  color("seagreen") up(box_z + 40) box();
}
