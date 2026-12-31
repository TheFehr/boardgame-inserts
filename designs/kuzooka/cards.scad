// KuZOOkA card trays: deep bottom tray + thin animal-card tray that sits on it.
part = "all";      // bottom | top | all | check

// --- measured (mm), unsleeved ---
card = [59.5, 91];     // scan
play_h = 18;           // play cards
bonus_h = 8.5;         // bonus + level + difficulty
animal_h = 3.5;        // animal cards, per language

// --- fit ---
gap = 0.75;            // per side around the cards
spare = 1.5;           // free height above each stack
mid = 2;               // wall between the two wells
wall = 3;              // outer wall of the bottom tray
lip = 1.2; lip_h = 3;  // rim that holds the top tray
play = 0.2;            // gap between rim and top tray, per side
floor_b = 2; floor_t = 1.6;
notch = 24;            // finger notch width

wx = card.x + 2*gap;  wy = card.y + 2*gap;
OX = 2*wall + 2*wx + mid;  OY = 2*wall + wy;
z_rim = floor_b + play_h + spare;          // the top tray rests here
top_h = floor_t + animal_h + spare;
$fn = 64;
echo(footprint=[OX, OY], bottom_h=z_rim+lip_h, total_h=z_rim+top_h);

module rr(x,y,z,r) linear_extrude(z) translate([r,r]) offset(r) square([x-2*r, y-2*r]);
module well(i,z) translate([wall + i*(wx+mid), wall, z]) cube([wx, wy, 60]);
module finger(i) translate([wall + i*(wx+mid) + wx/2, 0, -1]) linear_extrude(60) {   // open at the front, reaches under the cards
  translate([-notch/2, -1]) square([notch, wall + 9]);
  translate([0, wall + 8]) circle(d=notch);
}
module label(t,z,i) translate([wall + i*(wx+mid) + wx/2, wall + wy*0.6, z-0.6]) linear_extrude(1)
  text(t, size=16, font="Liberation Sans:style=Bold", halign="center", valign="center");

module bottom() difference() {
  rr(OX, OY, z_rim + lip_h, 3);
  translate([lip, lip, z_rim]) rr(OX-2*lip, OY-2*lip, 10, 3-lip);                  // seat for the top tray
  well(0, floor_b);
  well(1, z_rim - spare - bonus_h);                                                  // raised floor
  for (i=[0,1]) finger(i);
  translate([-1, OY/2-16, z_rim]) cube([OX+2, 32, 10]);                              // gaps to grab the top tray
}
module top() difference() {
  o = lip + play;
  translate([o,o,0]) rr(OX-2*o, OY-2*o, top_h, 3-o);
  for (i=[0,1]) { well(i, floor_t); finger(i); }
  label("DE", floor_t, 0); label("EN", floor_t, 1);
}
if (part=="bottom") bottom();
if (part=="top") top();
if (part=="all") { color("slategray") bottom(); color("orange") translate([0,0,z_rim+25]) top(); }
if (part=="check") intersection() { bottom(); translate([0,0,z_rim+0.01]) top(); }   // must be empty
