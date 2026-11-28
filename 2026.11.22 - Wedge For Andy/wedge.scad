include <BOSL2/std.scad>

$fa = 1;
$fs = 0.25;

h = 23;
w = 262 - 14 - 68;
t = 100;

leg_w = 67.2;
leg_h = 8;

shift = 14;


diff() {
  wedge([t, w, h], center=true) {
    attach(BOTTOM, TOP) cuboid([t, w, 3]) {
        ymove(shift)
          ymove(-(w / 2 - leg_w / 2))
            attach(BOTTOM, TOP) cuboid([t, leg_w, leg_h]);
      }
  }

  hole_d = 5.2;
  cap_d = 10;
  padding_x = 10;
  padding_y = 30;

  shift_x = t / 2 - hole_d / 2;
  shift_y = w / 2 - hole_d / 2;

  tag("remove") move([shift_x - padding_x, shift_y - padding_y, 0])
      cyl(h=100, d=hole_d);
  tag("remove") move([-shift_x + padding_x, shift_y - padding_y, 0])
      cyl(h=100, d=hole_d);
  tag("remove") move([shift_x - padding_x, -shift_y + padding_y, 0])
      cyl(h=100, d=hole_d);
  tag("remove") move([-shift_x + padding_x, -shift_y + padding_y, 0])
      cyl(h=100, d=hole_d);


  shift_cap_x = t / 2 - hole_d / 2;
  shift_cap_y = w / 2 - hole_d / 2;

  tag("remove") move([shift_cap_x - padding_x, shift_cap_y - padding_y, 40])
      cyl(h=100, d=cap_d);
  tag("remove") move([-shift_cap_x + padding_x, shift_cap_y - padding_y, 40])
      cyl(h=100, d=cap_d);

  tag("remove") move([shift_cap_x - padding_x, -shift_cap_y + padding_y, 53])
      cyl(h=100, d=cap_d);
  tag("remove") move([-shift_cap_x + padding_x, -shift_cap_y + padding_y, 53])
      cyl(h=100, d=cap_d);
}
