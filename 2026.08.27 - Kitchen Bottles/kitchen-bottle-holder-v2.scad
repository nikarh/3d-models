include <BOSL2/std.scad>

$fa = $preview ? 1 : 1;
$fs = $preview ? 1 : 0.25;

plane = [128, 152, 5];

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
    tag("remove") back(b2 + 5) left(38) zcyl(d=49.2, h=40);
    tag("remove") back(b2 - 18) right(23) zcyl(d=79, h=40);
    
    *tag("remove") fwd(0) right(28) zcyl(d=67, h=40);
    *tag("remove") fwd(0) right(28) zcyl(d=67, h=40);
  }

*left((plane[0] + hir) / 2) ycyl(d=hir, h=100);
*right((plane[0] + hir) / 2) ycyl(d=hir, h=100);

fwd(50) left((plane[0] + hir) / 2) rot([90, 0, 0]) lock();
back(50) left((plane[0] + hir) / 2) rot([90, 0, 0]) lock();

fwd(50) right((plane[0] + hir) / 2) rot([90, hang - 180, 0]) lock();
back(50) right((plane[0] + hir) / 2) rot([90, hang - 180, 0]) lock();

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
