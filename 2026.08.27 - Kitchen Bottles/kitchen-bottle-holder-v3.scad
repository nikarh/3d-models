include <BOSL2/std.scad>

$fa = $preview ? 1 : 1;
$fs = $preview ? 1 : 0.25;

plane = [128, 64, 5];

hw = plane[2];
hir = 6.2;
hh = 16;
hang = 230; // 230, 210
hor = hir + hw;

eps = 0.01;

hndl = [35, 25, 40];
hndl_r = 6;
hndl_diff = 3;
hndl_uh = 2;
hndl_u = [hndl[0] + hndl_diff, hndl[1] + hndl_diff, hndl_uh + eps * 2];
hndl_u_r = hndl_r + hndl_diff / 2;

diff() cuboid(plane, rounding=6, edges="Z") {
    b1 = plane[1] / 2 - 32;
    tag("remove") back(b1) left(30) zcyl(d=55, h=40);

    tag("remove") back(b1) right(31.4)
          cuboid(hndl, rounding=hndl_r, edges="Z");
    tag("remove") up((plane[2] - hndl_uh) / 2 + eps) back(b1) right(31.4)
            cuboid(hndl_u, rounding=hndl_u_r, edges="Z");
  }

left((plane[0] + hir) / 2) rot([90, 0, 0]) lock();
right((plane[0] + hir) / 2) rot([90, hang - 180, 0]) lock();

tol = 0;
box_w = 1;
box_out = [hndl[0], hndl[1], 67];
box_in = [hndl[0] - box_w, hndl[1] - box_w, box_out[2]];
box_in_r = hndl_r - box_w / 2;

box_u_out = [hndl[0] + hndl_diff - tol, hndl[1] + hndl_diff - tol, hndl_uh];
box_u_out_r = hndl_r + hndl_diff / 2 - tol / 2;

right (100) diff() cuboid(box_out, rounding=hndl_r, edges="Z") {

    attach(TOP) down(0.1)
      cuboid(box_u_out, rounding=hndl_u_r, edges="Z");

    tag("remove")
      up(box_w) cuboid(box_in, rounding=box_in_r, edges="Z");
  }

module lock() {
  intersection() {
    tube(id=hir, od=hor, h=hh, irounding=0, orounding=1);
    pie_slice(
      h=hh + 0.1,
      d=hor + 0.1,
      ang=hang,
      center=true
    );
  }
}
