// KuZOOkA animal-head dispenser: magazine + push slider + cap.
// Press the button at the back: the bottom head comes out the front. Let go: the long leaf spring
// pulls the slider back and the next head drops. No metal parts.
include <heads.scad>
animal = "elephant"; // snake eagle parrot elephant seal chameleon monkey rhino sloth lion
part = "all";      // body | slider | lever | cap | rest | all | check*
pull = 0;          // slider position for "all"/"check": 0 = in, 1 = out

// --- measured (mm) ---
head_w = head_wh(animal).x;   // side to side in the magazine (scan)
head_d = head_wh(animal).y;   // front to back (scan)
head_t_min = 4.8;  // caliper, 5 heads: 4.8 - 5.2
head_t_max = 5.2;
heads = 12;

// --- fit ---
gap = 0.6;         // per side around a head
wall = 2.6;
base = 1.6;
exit_h = head_t_max + 0.5;
sl_h = head_t_min - 0.4;       // slider must stay below the next head
cap_plug = 2.5; cap_t = 2;

W = head_w + 2*gap;  D = head_d + 2*gap;
OW = 23.3;  OD = 20.9;                   // same outside for every animal (the elephant is the largest)
ws = (OW-W)/2;                           // side walls
wr = OD - wall - D;                      // rear wall takes up the rest, the front wall stays thin
H = base + sl_h + heads*head_t_max + 1 + cap_plug;
front_rest = max(0.5, 4.6-wr);                             // slider stops this far short of the front
stroke = D - front_rest + 0.2;
roof = 4;                                // flat top of the gable over the exit and the rear opening
shelf = 5.8 + stroke + 1;                // floor continues behind the body and guides the slider
rail = 1.4;
recess = 1.2;                            // silhouette depth, leaves wall-recess = 1.4 mm
rhomb = 3.2;                             // fill gauge openings, corner to corner
sil_z = H - 10.7;                        // centre of the silhouette
tp_h = 0.2;                              // funnel above the exit: step = one print layer, each grows by the same amount (45 degrees)
tp_z = base + exit_h + 0.1;              // on a layer boundary
tp_w = ceil((W/2 - roof/2)/tp_h) + 1;    // from this step on the front and rear walls are closed above their gables
tp_n = tp_w + 25;
bev = 1.2;                               // bevel around the head-shaped opening at the top rim
// --- lever: leaf spring + button, drawn in the plane y/z, printed lying on its side ---
lw = 20;           // width
leaf_t = 1.4;
preload = 1;       // spring rests this far behind the point where a head drops
zb = H - 3;        // top of the pocket block on the rear wall
pk = [-3.7, -1.3]; // pocket for the tongue (y)
blk = -5.3;        // rear face of the pocket block
yl = blk - 0.5 - leaf_t/2;   // leaf centre line when pressed (straight)
zpad = 24;         // leaf ends here, button below
zth = 13;          // thumb
bead = [-4.3, 9];  // slider bead (y, z) when pressed
bead_d = 3; slot_w = 3.5;
a_ = zb - zpad;  l_ = zb - zth;
c_ = l_*a_*a_/2 - a_*a_*a_/6 + (zpad-bead.y)*(l_*a_ - a_*a_/2);    // movement at the bead per unit of bending
theta = function(d) d/c_*(l_*a_ - a_*a_/2)*180/PI;
strain = (stroke+preload)/c_*l_*leaf_t/2;
$fn = 48; cfn = 16;
echo(strain_percent=strain*100, press_N=1700*lw*pow(leaf_t,3)/12*(stroke+preload)/c_, tilt=theta(stroke), depth=OD-blk+0.5+leaf_t+stroke);
echo(outer=[OW, OD, H + cap_t], stroke=stroke);

module head(s=1) scale(s) polygon(head_pts(animal));
// Almost symmetrical heads fit either way round: the channel takes both outlines. The others would get too much play.
both_ways = animal=="monkey";
turned = false;                          // checks only: heads put in the other way round
module head_in() { mirror([1,0]) head(); if (both_ways) head(); }

module rbox(x,y,z,r=2) linear_extrude(z) translate([r,r]) offset(r) square([x-2*r,y-2*r]);

// The channel follows the head's outline, so heads cannot twist or tip over. It reaches up to the
// rim, so a head can be lined up while it is still held. Only the exit level (slider, sliding head) is
// rectangular. Above it the material grows inwards from
// the side walls only: the front and rear walls are open there, a ledge on them would start in mid-air.
module chan(o=0) translate([OW/2, wr+D/2]) intersection() {
  square([W, D], center=true);
  offset(gap+o, $fn=cfn) head_in();
}
module outline(o) translate([OW/2, wr+D/2]) offset(o, $fn=cfn) head_in();
module grow(i) intersection() {          // material i steps above the exit level
  union() {
    if (i>0) offset(delta=tp_h) grow(i-1);
    else for (x=[-5, ws+W]) translate([x, -5]) square([ws+5+(x<0?0:5), OD+10]);
    if (i>=tp_w) for (y=[-5, wr+D]) translate([-5, y]) square([OW+10, y<0 ? wr+5 : 10]);
  }
  difference() { translate([-5,-5]) square([OW+10, OD+10]); chan(); }
}
module magazine() {
  translate([ws, wr, base]) cube([W, D, exit_h+0.1]);                   // exit level
  for (i=[1:tp_n]) translate([0,0,tp_z+(i-1)*tp_h-0.05]) linear_extrude(tp_h+0.05) intersection() { translate([ws, wr]) square([W, D]); offset(delta=0.03) offset(delta=-0.02) difference() { translate([ws-1, wr-1]) square([W+2, D+2]); chan(); grow(i); } }
  translate([0,0,base+1]) linear_extrude(H) chan();
  for (i=[1:bev/tp_h]) translate([0,0,H-bev+(i-1)*tp_h]) linear_extrude(tp_h + (i==bev/tp_h ? 1 : 0.05)) outline(gap+i*tp_h);   // bevel at the rim
}

// y = 0 is the rear face, the front face is y = OD
module gable(y0, l, h) translate([OW/2, y0+l, base]) rotate([90,0,0]) linear_extrude(l)     // 45 degree roof: no bridge
  polygon([[-W/2,0],[W/2,0],[W/2,h],[roof/2,h+W/2-roof/2],[-roof/2,h+W/2-roof/2],[-W/2,h]]);
module tail() {       // floor with side rails behind the body
  translate([0,-shelf,0]) rbox(OW, shelf+4, base);
  for (x=[0, OW-rail]) translate([x, -shelf+2, 0]) cube([rail, shelf, base+2]);
}
module body() { shell(); tail(); }
module shell() difference() {
  union() {
    rbox(OW, OD, H);
    hull() { translate([0, blk, zb-12]) rbox(OW, 8, 12, 1.5); translate([2, 0, zb-12+1.2*blk]) cube([OW-4, 2, 1]); }   // pocket block, grows out of the wall
  }
  translate([OW/2-lw/2-0.2, pk[0], zb-9.5]) cube([lw+0.4, pk[1]-pk[0], 20]);
  magazine();
  gable(wr + D - 0.5, wall + 2, exit_h);                              // exit at the front
  gable(blk - 1, wr - blk + 1.5, sl_h + 0.3);                         // slider opening at the rear
  translate([-1, blk-1, zb]) cube([OW+2, -blk+1, 10]);
  // life-size silhouette recessed into the front wall; the channel behind it stays closed
  translate([OW/2, OD+1, sil_z]) rotate([90,0,0]) linear_extrude(recess+1) mirror([1,0]) head();
  // fill gauge: one rhombus per head for heads 3 to 9, the gable shows the lowest two, lower than a head is thick
  for (i=[2:8]) translate([OW/2, OD+1, base+sl_h+3.9+5*i]) rotate([90,0,0]) linear_extrude(wall+8) circle(d=rhomb, $fn=4);
}

module ridge() translate([ws, OD-0.4, base]) rotate([90,0,90]) linear_extrude(W) polygon([[0,-0.1],[-0.8,0.4],[-1.2,0.4],[-2.2,-0.1]]);  // keeps the next head from sliding out

module slider() {  // drawn in the pushed-in position
  sw = W - 0.8;
  z = base + 0.1;
  yb = wr + D - front_rest;
  translate([OW/2 - sw/2, -1, z]) cube([sw, 1 + yb, sl_h - 0.1]);
  translate([OW/2-lw/2, bead.x-1.5, z]) cube([lw, -0.2-bead.x+1.5, 2.2]);          // plate, runs between the rails, stops against the rear wall
  translate([OW/2-lw/2, bead.x-0.8, z]) cube([lw, 1.6, bead.y-z]);                  // upright with a bead for the lever
  translate([OW/2-lw/2, bead.x, bead.y]) rotate([0,90,0]) cylinder(d=bead_d, h=lw);
}

// centre line of the leaf when the bead is d behind its pressed position
function leaf(d,n=24) = let(k=d/c_, ds=a_/n) [for (i=0, p=[yl,zb], t=0; i<=n; i=i+1, t=k*(l_*(i-0.5)*ds - pow((i-0.5)*ds,2)/2)*180/PI, p=p+ds*[-sin(t),-cos(t)]) p];
module lever2d(d) {
  P = leaf(d);  n = len(P)-1;
  translate([pk[0]+0.1, zb-9]) square([pk[1]-pk[0]-0.2, 9.5]);                       // tongue
  hull() for (y=[yl-leaf_t/2+1.2, pk[1]-1.3]) translate([y, zb+1.55]) square([2.4,2.3], center=true); // bridge over the pocket wall
  translate([yl-leaf_t/2, zb-0.01]) square([leaf_t, 1]);
  translate([yl-leaf_t/2, zb]) polygon([[0.5,0.6],[leaf_t+0.5,0.6],[leaf_t,-0.01]]);
  for (i=[0:n-1]) hull() { translate(P[i]) circle(d=leaf_t, $fn=16); translate(P[i+1]) circle(d=leaf_t, $fn=16); }
  translate(P[n]) rotate(-theta(d)) translate([-yl,-zpad]) pad2d();
}
module pad2d() difference() {           // button, in the pressed position
  union() {
    hull() { translate([yl, zpad-0.4]) circle(d=leaf_t); translate([-8.6+1.4, zpad-5]) circle(1.4); translate([-8.6+1.4, 5.8]) circle(1.4); translate([yl+0.5, 5.4]) circle(1); translate([yl+0.2,zpad-5]) circle(0.5); }
    hull() { translate([-1.7, 5.4]) circle(0.7); translate([-1.7, 14]) circle(0.7); translate([-7, 16.5]) circle(1); translate([-7, 5.4]) circle(0.7); }
  }
  translate(bead) rotate(theta(stroke)/2) hull() { circle(d=slot_w); translate([0,-9]) circle(d=slot_w); translate([0,2.4]) circle(d=slot_w); }
}
module lever2d_print() linear_extrude(lw) lever2d(stroke+preload);   // free shape
module lever(d=0) translate([OW/2-lw/2,0,0]) rotate([90,0,90]) linear_extrude(lw) lever2d(d);

module plug2d(o) offset(r=2) offset(delta=-2) outline(o);               // the head without its thin parts
module cap(ribs=true) {
  rbox(OW, OD, cap_t);
  translate([OW/2-lw/2, pk[0]-0.8, 0]) cube([lw, 6, cap_t]);           // holds the lever's tongue down
  translate([0,0,cap_t]) linear_extrude(cap_plug) plug2d(gap-0.25);
  if (ribs) for (k=[0:4]) translate([0,0,cap_t]) linear_extrude(cap_plug-k*0.2) intersection() {   // friction ribs, tapered at the tip
    plug2d(gap+0.1-(4-k)*0.08);
    translate([OW/2, wr+D/2]) for (w=[0:60:120]) rotate(w) square([60, 1.2], center=true);
  }
}

flip = true;       // false only to prove that check_cap notices an unmirrored lid
module cap_print(ribs=true) if (flip) translate([OW,0,0]) mirror([1,0,0]) cap(ribs); else cap(ribs);   // as printed, plug up: mirrored, because it is turned over to go on
module cap_on(ribs=true) translate([OW,0,cap_t]) rotate([0,180,0]) cap_print(ribs);                   // the printed part really turned over, never mirrored
module heads_stack(z0, t=head_t_max, n=heads, dy=0, a=0) for (i=[0:n-1])
  translate([OW/2, wr+D/2+(i==0?dy:0), z0+i*t+0.02]) linear_extrude(t-0.04) rotate(a) mirror([turned?0:1,0]) head();

if (part=="body") { body(); ridge(); }
if (part=="lever") lever2d_print();
if (part=="slider") translate([0,0,-base-0.1]) slider();
if (part=="cap") cap_print();
if (part=="rest") { translate([0,-stroke,0]) slider(); lever(stroke); body(); translate([0,0,H]) cap_on(); }   // assembled, button out; frame.scad imports this
if (part=="all") { color("slategray") body(); ridge(); color("orange") { translate([0,-pull*stroke,0]) slider(); lever(pull*stroke); }
  color("plum") heads_stack(pull==1 ? base : base+sl_h);
  color("slategray") translate([0,0,H+8]) cap_on(); }
// every volume below must be empty
if (part=="check") { intersection() { body(); translate([0,-pull*stroke,0]) slider(); } }
if (part=="check_heads") intersection() { union(){ body(); translate([0,-pull*stroke,0]) slider(); } heads_stack(pull==1 ? base : base+sl_h); }
if (part=="check_eject") intersection() { union() { body(); ridge(); } translate([0,0,0.4]) hull(){ heads_stack(base,n=1); heads_stack(base,n=1,dy=D); } }
if (part=="check_lever") intersection() { lever(pull*stroke); union() { body(); translate([0,-pull*stroke,0]) slider(); translate([0,0,H]) cap_on(); } }
if (part=="check_cap") intersection() { body(); translate([0,0,H+0.01]) cap_on(ribs=false); }
if (part=="check_ridge") intersection() { ridge(); union() { slider(); heads_stack(base,n=1); } }
if (part=="check_creep") intersection() { body(); translate([0,pull,0]) heads_stack(base+sl_h, n=1); }   // must NOT be empty: pressing must not drag the next head out (pull = shift in mm)
// must NOT be empty: twisted heads hit the wall
twist = 12;
if (part=="check_twist") intersection() { body(); heads_stack(base+sl_h, a=twist); }
if (part=="check_wall") intersection() { magazine(); translate([0, OD-recess-1.39, sil_z-7.6]) cube([OW, 10, 15.2]); }   // must be empty: channel stays 1.39 mm behind the recess
