// KuZOOkA lift frame (two mirrored halves) and tray covers.
// One row of ten dispensers along the front, both trays side by side behind them. The dispensers lie face up: no head
// can drop out of the exit when they are lifted out, and the board closes the exits in the box. The spring button hangs free. The frame lifts everything
// so that the board lies on the covers and on the front wall and closes the box. No floor: the box is the floor.
include <heads.scad>
part = "all";      // left | right | cover_cards | cover_tokens | all | layout | packed | check*

// --- box and contents (mm) ---
HX = 142.8;        // half the length: 2 x 142.8 of 288 inside
FY = 190;          // width, 192 inside
top_z = 55;        // board lies here: 66 inside - 9 board and rulebooks - 2 for foam
disp = [23.3, 73.9, 44.2];                 // dispenser lying on its back, button out (model, all ten animals)
body_d = 20.9;     // front face to rear wall; spring, button and floor stick out behind it
tray_x = 130; tray_h = 28.1; cards_y = 98.5; tokens_y = 90;

// --- fit ---
w = 1.25;          // walls
gd = 0.4;          // dispenser play per side
gt = 0.5;          // tray play per side
cov = 1.2;         // cover plate
free = 1;          // dispensers stay this far below the board
rest_d = top_z - free - disp.z;
rest_t = top_z - cov - tray_h;
lip = 11;          // pocket walls above the resting height
pitch = (HX-w)/5;
rest_b = top_z - free - body_d;            // the rear wall rests here, on posts beside the spring
lip_d = 8;                                 // side guides above that
spring_w = 20;                             // spring, button and slider
post = [[4.5,w], [26,w], [48.2,w]];        // [height on the dispenser, width]: the first stops at its floor, the last at the spring pocket
cap_gap = 4.5;                             // press the cap end down: the dispenser tips over the last posts and its foot comes up
dy = w + cap_gap;                          // cap end of the dispensers
ty = cards_y + 2*gt;                       // tray pocket; the smaller token tray gets a stop
ty0 = FY - w - ty;                         // start of the tray pocket
px = tray_x + 2*gt;
echo(rest_dispenser=rest_d, rest_tray=rest_t, rest_body=rest_b, foot_gap=ty0-w-dy-disp.y, side_gap=pitch-disp.x, seam_gap=2*(HX-2*w-px));
$fn = 48;

// --- walls, printed standing: openings are diamonds, so nothing needs a bridge ---
module lattice(l, h, s=2.4) {
  k = max(1, round((h-6)/14)); P = (h-6)/k; r = P/2 - s*0.7071; n = max(1, round((l-6)/P)); Q = (l-6)/n;
  difference() {
    square([l, h]);
    if (h > 14) for (i=[0:2*n], j=[0:2*k-1]) if ((i+j)%2==1) intersection() {
      translate([3 + i*Q/2, 3 + j*P/2]) polygon([[-r*Q/P,0],[0,-r],[r*Q/P,0],[0,r]]);
      translate([3,3]) square([l-6, h-6]);
    }
  }
}
module foot(l) translate([0,-1.5,0]) cube([l, w+3, 0.4]);                          // wide first layers hold it on the bed
module wx(x,y,l,h) translate([x,y,0]) { translate([0,w,0]) rotate([90,0,0]) linear_extrude(w) lattice(l,h); foot(l); }
module wy(x,y,l,h) translate([x+w,y,0]) rotate([0,0,90]) { translate([0,w,0]) rotate([90,0,0]) linear_extrude(w) lattice(l,h); foot(l); }

module half(cards) intersection() {
  translate([0,0,0]) cube([HX, FY, 100]);
  union() {
    // dispensers
    wx(0, 0, HX, top_z);                                                             // also carries the board
    for (i=[0:5]) { wy(i*pitch, 0, dy+disp.y-post[0][0], rest_b+lip_d); wy(i*pitch, 0, ty0, rest_d-2); }   // low at the foot: room for fingers
    for (y=[0.3, 0.75]) wx(0, y*ty0, HX, rest_d-2);                                  // ties, below the buttons
    for (i=[0:4], m=[0,1]) translate([i*pitch+w/2+pitch/2, 0, 0]) mirror([m,0,0]) for (p=post) translate([0, dy+disp.y-p[0]-p[1], 0]) {
      translate([spring_w/2+0.5, 0, 0]) cube([pitch/2-spring_w/2-0.5, p[1], rest_b]);
      translate([disp.x/2+gd, 0, 0]) cube([pitch/2-disp.x/2-gd, p[1], rest_b+lip_d]);
    }
    // tray
    wx(0, ty0-w, HX, rest_t+lip-3);
    wx(0, FY-w, HX, rest_t+lip-3);
    for (x=[0, w+px]) wy(x, ty0-w, ty+2*w, rest_t+lip-3);
    for (y=[0.45]) wx(0, ty0+y*ty, px+2*w, rest_t);
    for (x=[0.33, 0.67]) wy(x*px+w/2, ty0-w, ty+2*w, rest_t);
    if (!cards) wx(0, ty0 + tokens_y + 2*gt, px+2*w, rest_t+lip-3);                  // stop behind the smaller tray
  }
}

// --- covers: printed with the outside on the bed ---
sk = 12;           // skirt height including the plate
cg = 0.25;         // play per side, taken up by ridges
ts = 1.25;         // skirt
module rr(x,y,r) translate([r,r]) offset(r) square([x-2*r, y-2*r]);
animals = ["snake","eagle","parrot","elephant","seal","chameleon","monkey","rhino","sloth","lion"];
module zoo(pos) for (i=[0:len(pos)-1]) translate([tray_x - pos[i].x, pos[i].y]) mirror([1,0]) scale(0.85) polygon(head_pts(animals[i]));   // life-size x 0.85, smaller than any token
module cover(oy, pos) {
  o = cg + ts;
  difference() {
    translate([-o,-o,0]) linear_extrude(sk) rr(tray_x+2*o, oy+2*o, 3+o);
    translate([-cg,-cg,cov]) linear_extrude(sk) rr(tray_x+2*cg, oy+2*cg, 3+cg);
    translate([0,0,-1]) linear_extrude(cov+2) zoo(pos);
    for (y=[-10, oy-10]) translate([tray_x/2, y, cov+5]) rotate([-90,0,0]) linear_extrude(20) polygon([[-16,0],[16,0],[23,-10],[-23,-10]]);   // thumbs reach the tray here
  }
  for (x=[0.2, 0.8]) { ridge(x*tray_x, -cg, 0); ridge(x*tray_x, oy+cg, 180); }
  for (y=[0.25, 0.75]) { ridge(-cg, y*oy, -90); ridge(tray_x+cg, y*oy, 90); }
}
bite = 0.12;       // ridges are this much tighter than the tray, per side
module ridge(x,y,a) translate([x,y,cov]) rotate(a) hull() {
  translate([-1.5,-0.2,0]) cube([3, 0.1, sk-cov]);
  translate([-0.4,0,0]) cube([0.8, cg+bite, sk-cov-3]);
}
row = [for (i=[0:4]) 13+26*i];
pos_cards  = [for (i=[0:9]) [row[i%5], i<5 ? 27 : 71.5]];
pos_tokens = [for (i=[0:9]) i<5 ? [row[i], 19] : i==7 ? [65, 41] : [row[i-5], 70]];    // solid above the round marker
module cover_on(oy,pos) translate([tray_x,0,tray_h+cov]) rotate([0,180,0]) cover(oy,pos);

tilt = 0;          // checks: dispenser tipped by pressing its cap end
fulc = 49.45;
module at_disp(i) translate([w/2+(i+0.5)*pitch-disp.x/2, dy+disp.y, rest_b]) rotate([90,0,0]) translate([0,0,fulc]) rotate([tilt,0,0]) translate([0,0,-fulc]) children();
module at_tray() translate([w+gt, ty0+gt, rest_t]) children();
module dispensers(a) for (i=[0:4]) at_disp(i) import(str("../../build/kuzooka/frame/", a[i], "_rest.stl"));   // not in the repo, see README: Rebuild
A = ["elephant","seal","chameleon","parrot","lion"];  B = ["rhino","eagle","snake","monkey","sloth"];
module trays(cards) at_tray() if (cards) { import("stl/cards_bottom.stl"); translate([0,0,21.5]) import("stl/cards_top.stl"); } else import("stl/tokens_tray.stl");
module covers(cards) at_tray() if (cards) cover_on(cards_y,pos_cards); else cover_on(tokens_y,pos_tokens);
module right_side() translate([2*HX,0,0]) mirror([1,0,0]) children();

if (part=="left") half(true);
if (part=="right") translate([HX,0,0]) mirror([1,0,0]) half(false);
if (part=="cover_cards") cover(cards_y, pos_cards);
if (part=="cover_tokens") cover(tokens_y, pos_tokens);
// the right half is mirrored; its contents are turned, not mirrored (all outsides are symmetrical boxes for the frame)
if (part=="all" || part=="layout") {
  color("firebrick") half(true);  color("darkred") right_side() half(false);
  if (part=="all") {
    color("limegreen") dispensers(A);
    for (i=[0:4]) translate([2*HX-w-(2*i+1)*pitch,0,0]) color("gold") at_disp(i) import(str("../../build/kuzooka/frame/", B[i], "_rest.stl"));
    color("salmon") { trays(true); translate([2*HX-2*w-2*gt-tray_x,0,0]) trays(false); }
    color("tomato") { covers(true); translate([2*HX-2*w-2*gt-tray_x,0,0]) covers(false); }
  }
}
// packed box for the website, one file per colour
show = "frame";    // frame | trays | covers | red | yellow | green
red = ["lion","sloth","monkey"];  yellow = ["snake","eagle","rhino"];  green = ["elephant","seal","chameleon","parrot"];
if (part=="packed") {
  dx = 2*HX-2*w-2*gt-tray_x;  c = show=="red" ? red : show=="yellow" ? yellow : show=="green" ? green : [];
  if (show=="frame") { half(true); right_side() half(false); }
  if (show=="trays") { trays(true); translate([dx,0,0]) trays(false); }
  if (show=="covers") { covers(true); translate([dx,0,0]) covers(false); }
  for (i=[0:4], a=c) {
    if (A[i]==a) at_disp(i) import(str("../../build/kuzooka/frame/", a, "_rest.stl"));
    if (B[i]==a) translate([2*HX-w-(2*i+1)*pitch,0,0]) at_disp(i) import(str("../../build/kuzooka/frame/", a, "_rest.stl"));
  }
}
// must be empty
if (part=="check_left") intersection() { half(true); union() { dispensers(A); trays(true); covers(true); } }
if (part=="check_right") intersection() { right_side() half(false); union() {
  for (i=[0:4]) translate([2*HX-w-(2*i+1)*pitch,0,0]) at_disp(i) import(str("../../build/kuzooka/frame/", B[i], "_rest.stl"));
  translate([2*HX-2*w-2*gt-tray_x,0,0]) { trays(false); covers(false); } } }
if (part=="check_top") intersection() { union() { half(true); dispensers(A); trays(true); covers(true); trays(false); covers(false); } translate([-5,-5,top_z+0.01]) cube([400,300,50]); }
// must be empty at tilt = 0 ... 8: tipping a dispenser out touches neither frame nor neighbour
if (part=="check_tip") intersection() { half(true); at_disp(2) import("../../build/kuzooka/frame/elephant_rest.stl"); }
// must be empty: covers miss the trays except for the friction ridges (bite = 0)
if (part=="check_covers") intersection() { union() { trays(true); translate([300,0,0]) trays(false); } translate([0,0,0.02]) union() { covers(true); translate([300,0,0]) covers(false); } }
