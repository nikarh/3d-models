include <BOSL2/std.scad>

$fa = $preview ? 1 : 1;
$fs = $preview ? 1 : 0.25;

plane = [128, 155, 5];

hw = plane[2];
hir = 6.2;
hh = 16;
hang = 230; // 230, 210
hor = hir + hw;

diff() cuboid(plane, rounding=6, edges="Z") {
    b1 = plane[1] / 2 - 32;
    tag("remove") back(b1) left(31.4) cuboid([60, 60, 40], rounding=6, edges="Z");
    tag("remove") back(b1) right(31.4) cuboid([60, 60, 40], rounding=6, edges="Z");

    b2 = b1 - 61;
    tag("remove") back(b2 + 5) left(38) zcyl(d=50, h=40);
    tag("remove") back(b2 - 20.6) right(22.6) zcyl(d=79.8, h=40);
  }

*left((plane[0] + hir) / 2) ycyl(d=hir, h=100);
*right((plane[0] + hir) / 2) ycyl(d=hir, h=100);

fwd(54) left((plane[0] + hir) / 2) rot([90, 0, 0]) lock();
back(54) left((plane[0] + hir) / 2) rot([90, 0, 0]) lock();

fwd(54) right((plane[0] + hir) / 2) rot([90, hang - 180, 0]) lock();
back(54) right((plane[0] + hir) / 2) rot([90, hang - 180, 0]) lock();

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
