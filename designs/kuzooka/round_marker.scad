// KuZOOkA round marker: zoo gate with two bars bent apart, black with white letters. Printed once, looks good.
// Two flat gate halves (letters up, one colour swap) stand back to back in the slot of the round base.
part = "all";     // plate_black | plate_white | all | check
base_d = 16.5;    // round-track circle: 17.46 mm inside (caliper)
base_h = 2;  slot = 1.4;   // base_h = half_t: black is finished before the white letters start
gate_w = 13; gate_h = 12; half_t = 2;
bar = 1.5;  sign_h = 5.4;  sign_w = 15.4;
letter = 0.6;     // raised letters, 3 layers
fit = 0.18;       // slot play per side (0.1 printed a bit tight in PLA)
$fn = 72;
function marker_h() = base_h + gate_h + sign_h;
module bent(s) for (i=[0:15]) hull() for (k=[i,i+1]) let(u=k/16)
  translate([s*(1.6 + 1.9*sin(180*u)) - bar/2, u*gate_h]) square([bar, 0.01]);
module gate2d() {
  translate([-gate_w/2, -slot]) square([gate_w, slot]);                             // foot, sits in the base
  for (s=[-1,1]) translate([s*(gate_w/2-1)-1, -0.1]) square([2, gate_h+0.2]);
  bent(-1); bent(1);
  translate([0,gate_h]) hull() { translate([-gate_w/2,0]) square([gate_w,0.01]); translate([-sign_w/2,1]) square([sign_w,sign_h-1.8]); translate([-sign_w/2+0.8,sign_h-0.01]) square([sign_w-1.6,0.01]); }
}
module half() linear_extrude(half_t) gate2d();
module letters() translate([0, gate_h+sign_h/2, half_t]) linear_extrude(letter) text("ZOO", size=3.8, font="Liberation Sans:style=Bold", halign="center", valign="center", spacing=1.05);
module base() difference() {
  union() { cylinder(d1=base_d-0.8, d2=base_d, h=0.4); translate([0,0,0.4]) cylinder(d=base_d, h=base_h-1); translate([0,0,base_h-0.6]) cylinder(d1=base_d, d2=base_d-1.2, h=0.6); }
  translate([-gate_w/2-fit, -half_t-fit, base_h-slot-0.1]) cube([gate_w+2*fit, 2*(half_t+fit), slot+1]);
}
module stand(a) rotate([0,0,a]) translate([0,-0.005,base_h]) rotate([90,0,0]) children();
module marker() { base(); for (a=[0,180]) stand(a) { half(); letters(); } }
if (part=="all") { color("dimgray") { base(); for (a=[0,180]) stand(a) half(); } color("white") for (a=[0,180]) stand(a) letters(); }
if (part=="plate_black") { for (x=[0,20]) translate([x,0,0]) half(); translate([42,8,0]) base(); }
if (part=="plate_white") for (x=[0,20]) translate([x,0,0]) letters();
if (part=="check") intersection() { base(); for (a=[0,180]) stand(a) half(); }
