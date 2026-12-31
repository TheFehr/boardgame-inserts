// KuZOOkA token tray: 15 small stars (3 x 5), 5 big stars, 1 megaphone, round marker.
include <stars.scad>
use <round_marker.scad>
part = "tray";         // tray | check | all
t = 2.1;               // thickness of every token
n = 5;                 // stars per stack
gap = 0.6;             // per side
H = 28.1;              // same height as the stacked card trays
OX = 130; OY = 90;
d_star = n*t + 1;      // well depths
d_mega = t + 0.8;
small = [[23,24],[65,24],[107,24]];  big = [29,63];  meg = [100,63];  gate = [63.5,63];
gate_size = [16.5, 20.2];  // round marker: base diameter, height
$fn = 72;

module oval(g=0) scale([(mega.x+2*g)/(mega.y+2*g), 1]) circle(d=mega.y+2*g);
module cut(d) translate([0,0,H-d]) linear_extrude(d+1) children();
module digit(s,size,d) translate([0,0,H-d-0.6]) linear_extrude(1) text(s, size=size, font="Liberation Sans:style=Bold", halign="center", valign="center");
module tray() difference() {
  linear_extrude(H) translate([3,3]) offset(3) square([OX-6, OY-6]);
  for (p=small) translate(p) { cut(d_star) { offset(gap) polygon(star1); for (s=[-1,1]) translate([s*10.5,-1]) circle(7.5); } digit("1", 8, d_star); }
  translate(big) { cut(d_star) { offset(gap) polygon(star5); for (s=[-1,1]) translate([s*15,-2]) circle(9); } digit("5", 12, d_star); }
  translate(meg) { cut(d_mega) oval(gap); cut(8) for (s=[-1,1]) translate([s*18,0]) circle(8); }   // finger dips on both sides
  translate(gate) { cut(gate_size.y + 0.8) circle(d=gate_size.x + 1.2); cut(12) for (s=[-1,1]) translate([0,s*9]) circle(7); }
}
module tokens() {
  for (p=small) translate([p.x,p.y,H-d_star+0.01]) linear_extrude(n*t) polygon(star1);
  translate([big.x,big.y,H-d_star+0.01]) linear_extrude(n*t) polygon(star5);
  translate([meg.x,meg.y,H-d_mega+0.01]) linear_extrude(t) oval();
  translate([gate.x,gate.y,H-gate_size.y-0.79]) marker();
}
if (part=="tray") tray();
if (part=="check") intersection() { tray(); tokens(); }   // must be empty
if (part=="all") { color("firebrick") tray(); color("gold") tokens(); }
