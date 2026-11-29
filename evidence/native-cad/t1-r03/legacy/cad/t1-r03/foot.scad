// R03 four-cell compression sole. Original T1 CAD; mm.
// Phidgets 3137 facts: body Ø25 x9; button projects2; 3x M3 depth5.
// Mounting slots cover the manufacturer STEP's nominal Ø20.50865 hole pattern.
// No vendor CAD is redistributed. Overload stop gap must be calibrated physically.
$fn=80;
mode="foot";
foot_part="UPPER";
cells=[for(x=[-38,162],y=[-50,50]) [x,y]];
guides=[for(x=[-58,182],y=[-26,26]) [x,y]];
stops=[for(x=[-58,182],y=[-62,62]) [x,y]];
module outline() {offset(r=10) offset(delta=-10) translate([-78,-75]) square([280,150]);}
module radial_slots() {
 for(a=[90:120:330]) rotate(a) hull() {
  translate([9.5,0]) circle(d=3.6);translate([11,0]) circle(d=3.6);
 }
}
module upper() {
 // Underside longitudinal ribs preserve the ankle's original Z=4 mating face.
 // Ribs stop before guide/stop axes; lower-plate nominal clearance is 2 mm.
 for(y=[-10,10,28]) translate([-45,y-6,-10]) cube([220,12,10]);
 linear_extrude(4) difference() {
  outline();
  for(p=cells) translate(p) radial_slots();
  for(p=guides) translate(p) circle(d=6); // finish Ø6 H7 for GFM-0506-04
  for(p=stops) translate(p) circle(d=5); // M6x1 tap, 4 usable
  for(x=[-15,20],y=[-50,-25]) translate([x,y]) circle(d=5.5);
 }
}
module lower() {
 difference() {
  union(){linear_extrude(3) outline();
   for(p=guides) translate([p[0],p[1],-7]) cylinder(d=12,h=7);}
  for(p=cells) translate([p[0],p[1],2]) cylinder(d=18.1,h=2); // seat HRC55+ pad Ø18x2, 1 deep
  for(p=guides) translate([p[0],p[1],-8]) cylinder(d=4.2,h=12); // M4 STI through; insert6, seated1 below top
 }
}
module guide_pin() {
 // 17-4PH H900. Ø5 g6 shoulder17; M4x0.7 threaded end5; headØ10x3.
 // Thread model uses nominal cylinder; tap/thread definitions are in machining notes.
 difference() {
  union(){cylinder(d=4,h=5);translate([0,0,5]) cylinder(d=5,h=17);
   translate([0,0,22]) cylinder(d=10,h=3);}
  translate([0,0,23]) cylinder(d=2.887,h=3,$fn=6); // AF2.5 tool socket
 }
}
module contact_pad() {cylinder(d=18,h=2);}
module stop_pin() {cylinder(d=6,h=25);}
module sensor_envelope() {
 cylinder(d=25,h=9);translate([0,0,9]) cylinder(d=2.54,h=2);
}
module foot_assembly() {
 color("#b4c8cf") upper();
 for(p=cells) translate([p[0],p[1],0]) rotate([180,0,0]) color("#516a74") sensor_envelope();
 color("#a8bdc4") translate([0,0,-15]) lower();
 for(p=cells) translate([p[0],p[1],-13]) color("#7c878d") contact_pad();
 for(p=guides) translate([p[0],p[1],-17]) color("#6d7d86") guide_pin();
 for(p=guides) translate([p[0],p[1],0]) color("#bba160") difference(){
  union(){cylinder(d=6,h=4);translate([0,0,4]) cylinder(d=10,h=.5);}
  cylinder(d=5.03,h=5);
 }
 // Four SBR70A pads 40x40x12. Boss-to-ground nominal clearance is 5 mm.
 for(x=[-38,162],y=[-50,50]) color("#2d3e47") translate([x-20,y-20,-27]) cube([40,40,12]);
 // M6x25 set screws adjusted to the commissioned gap, then locked with jam nuts.
 for(p=stops) color("#b9b0a1") translate([p[0],p[1],-11.9]) stop_pin();
}
if(mode=="foot") foot_assembly();
if(mode=="foot-part") {
 if(foot_part=="UPPER") upper();
 if(foot_part=="LOWER") lower();
 if(foot_part=="GUIDE") guide_pin();
 if(foot_part=="PAD") contact_pad();
}
