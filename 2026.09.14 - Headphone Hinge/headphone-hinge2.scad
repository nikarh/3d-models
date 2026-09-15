// Append after your existing definition of path.
// Replace the old final polygon()/bend_profile() call and extrusion add-on.
// Keep the existing BOSL2 include and 2D base-profile construction.
// All dimensions in mm; angles in degrees.

bend_r      = 85.44480298;
bend_length = 73;
cut_start   = 0.51718279;
cut_end     = 21.95259959;
on_end      = 1;              // 0: bend in XY; 1/2: stand on main end
preview_2d  = false;

// Lengths and offsets use the SAME outer-roof reference as bend_length.
// Both features start at the first end by default.
inner_slider_length = 50;
inner_slider_start  = 0;
outer_slider_length = 35;
outer_slider_start  = 0;

// EXAMPLE cross-section dimensions; not measurements from the sketch.
slider_width        = 1.8;    // Projection inward from each inside wall
inner_slider_step   = 0.9;    // Depth from y=0 to top of the L's foot
inner_slider_wall   = 0.65;   // Thickness of the L's vertical leg
inner_slider_lip    = 0.65;   // Thickness of the L's horizontal foot
outer_slider_wall   = 0.65;   // Thickness of the reversed L's vertical leg
outer_slider_notch  = 0.8;    // Notch height below the existing ear bottom
outer_slider_depth  = 5.5;    // Total depth from y=0 to the hook tip
outer_slider_tip_r  = 4;      // Radius of the curved diagonal in cross-section
join_overlap        = 0.02;   // Small overlap at fixed attachments

// Geometry below uses left-wall-local x: x=0 at the wall, +x inward.
_inner_bottom = inner_slider_step + inner_slider_lip;
_tooth_top    = H + outer_slider_notch;
_tooth_drop   = outer_slider_depth - _tooth_top;

assert(slider_width > 0 && slider_width < L/2);
assert(inner_slider_wall > 0 && inner_slider_wall < slider_width);
assert(outer_slider_wall > 0 && outer_slider_wall < slider_width);
assert(inner_slider_step > 0 && inner_slider_lip > 0);
assert(_inner_bottom < H, "The upper L must end above the ear bottom.");
assert(outer_slider_notch > 0 && _tooth_drop > 0);
assert(join_overlap > 0 && join_overlap < min(W1, inner_slider_lip));

// This bound keeps the curved edge inside its endpoint bounding box,
// so slider_width and outer_slider_depth remain the actual extents.
assert(outer_slider_tip_r >=
       (slider_width*slider_width + _tooth_drop*_tooth_drop) /
       (2*min(slider_width, _tooth_drop)),
       "Hook radius too small for this width/drop; increase outer_slider_tip_r.");

// Minor clockwise circular arc, with exact endpoints.
function _slider_arc(p0, p1, radius, steps=32) =
    let(v = p1-p0, chord = norm(v))
    assert(chord > 0 && radius >= chord/2)
    let(cp = (p0+p1)/2 +
             sqrt(radius*radius-chord*chord/4) * [v.y,-v.x]/chord,
        a0 = atan2(p0.y-cp.y, p0.x-cp.x),
        da = 2*asin(chord/(2*radius)))
    [for (i=[0:steps])
        i==0 ? p0 : i==steps ? p1 :
        cp + radius*[cos(a0-da*i/steps), sin(a0-da*i/steps)]];

function _slider_at_left(p) = [for (v=p) [v.x-L/2, v.y]];

// Upper L: its vertical leg joins the wall/roof; its foot points inward.
inner_slider_path = _slider_at_left([
    [-join_overlap,       join_overlap],
    [inner_slider_wall,   join_overlap],
    [inner_slider_wall,  -inner_slider_step],
    [slider_width,       -inner_slider_step],
    [slider_width,       -_inner_bottom],
    [-join_overlap,      -_inner_bottom]
]);

// Reversed L + curved hook. The notch starts at y=-H.
outer_slider_path = _slider_at_left(concat(
    [[-join_overlap, -_inner_bottom+join_overlap],
     [slider_width,  -_inner_bottom+join_overlap]],
    _slider_arc(
        [slider_width, -outer_slider_depth],
        [0,            -_tooth_top],
        outer_slider_tip_r
    ),
    [[slider_width-outer_slider_wall, -_tooth_top],
     [slider_width-outer_slider_wall, -H],
     [-join_overlap,                 -H]]
));

module _slider_pair(p) {
    union() {
        polygon(p);
        mirror([1,0,0]) polygon(p);
    }
}

// ONE shared radial reference, including for the shorter profiles.
_roof_y = max([for (v=path) v.y]);
_all_ymin = min([for (p=[path,inner_slider_path,outer_slider_path])
                    for (v=p) v.y]);
_ir = bend_r - (_roof_y-_all_ymin);
_angle = bend_length / bend_r * 180 / PI;

assert(bend_r > 0 && _ir > 0 && _angle > 0 && _angle < 180);
assert(abs(cut_start)<90 && abs(cut_end)<90);
assert(bend_r*abs(sin(cut_start)) < _ir &&
       bend_r*abs(sin(cut_end)) < _ir,
       "An end plane misses the deepest profile; reduce the cut angle/depth.");
assert(on_end==0 || on_end==1 || on_end==2);

// Oversweep to reach both angled cuts, including at the hook's radius.
_ai = cut_start - asin(bend_r/_ir * sin(cut_start));
_bi = _angle + cut_end - asin(bend_r/_ir * sin(cut_end));
_lo = min(0, _ai)-1;
_hi = max(_angle, _bi)+1;
assert(_ai < _bi && _hi-_lo < 180, "End cuts overlap or span is too large.");

_pa = [bend_r,0,0];
_pb = bend_r*[cos(_angle),sin(_angle),0];
_na = [-sin(cut_start),cos(cut_start),0];
_nb = [sin(_angle+cut_end),-cos(_angle+cut_end),0];
assert(_na*(_pb-_pa)>0 && _nb*(_pa-_pb)>0, "End cuts overlap.");
_box = 4*(bend_r + max([for (v=path) abs(v.x)]) + 1);

// Retain the half-space toward normal n from the plane through cp.
module _slider_keep_side(n, cp=[0,0,0], enabled=true) {
    if (!enabled) children();
    else intersection() {
        children();
        translate(cp)
            rotate([0,0,atan2(n.y,n.x)])
                translate([0,-_box,-_box])
                    cube([_box,2*_box,2*_box]);
    }
}

// Same center, profile translation and angular mesh for every profile.
module _slider_sweep() {
    rotate([0,0,_lo])
        rotate_extrude(angle=_hi-_lo, convexity=12, $fn=720)
            translate([bend_r-_roof_y,0])
                rotate(-90)
                    children();
}

// Shorter features terminate on radial planes inside the base.
// Shared base-end planes are applied to the complete assembly below.
module _slider_span(length, start=0) {
    assert(length>=0 && start>=0 && start+length<=bend_length+1e-7,
           "Slider interval must fit inside bend_length.");
    a0 = start / bend_r * 180 / PI;
    a1 = (start+length) / bend_r * 180 / PI;
    if (length>0)
        _slider_keep_side([-sin(a0),cos(a0),0], enabled=start>1e-7)
            _slider_keep_side([sin(a1),-cos(a1),0],
                              enabled=start+length<bend_length-1e-7)
                _slider_sweep() children();
}

module _slider_stand_on_end(which) {
    if (which==0) children();
    else {
        cp = which==1 ? _pa : _pb;
        n  = which==1 ? _na : _nb;
        rotate([0,-90,0])
            rotate([0,0,-atan2(n.y,n.x)])
                translate(-cp)
                    children();
    }
}

if (preview_2d) {
    color("gray") polygon(path);
    color("royalblue") _slider_pair(inner_slider_path);
    color("deepskyblue") _slider_pair(outer_slider_path);
} else {
    _slider_stand_on_end(on_end)
        _slider_keep_side(_na, _pa)
            _slider_keep_side(_nb, _pb)
                union() {
                    _slider_sweep() polygon(path);
                    _slider_span(inner_slider_length, inner_slider_start)
                        _slider_pair(inner_slider_path);
                    _slider_span(outer_slider_length, outer_slider_start)
                        _slider_pair(outer_slider_path);
                }
}
