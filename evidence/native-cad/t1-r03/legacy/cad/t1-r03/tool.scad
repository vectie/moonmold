// Original T1 tool adapter. Millimetres. Uses the included ROBOTIS frame;
// no vendor mesh or undisclosed gripper mounting pattern is embedded.
// Lower: existing T1 30 mm square M5 datum. Upper: factory 36 mm square M3.
// Separated faces avoid the intersecting bores of a single flat adapter.
$fn=80;
mode="tool";
tool_part="LOWER";
module square_pattern(p,d) {for(x=[-p/2,p/2],y=[-p/2,p/2]) translate([x,y]) circle(d=d);}
module profile() {offset(r=4) offset(delta=-4) square([60,60],center=true);}
module tool_lower() {
 difference() {
  linear_extrude(8) difference(){profile();square_pattern(30,5.5);square_pattern(52,3.4);circle(d=20);}
  translate([0,0,3]) linear_extrude(6) square_pattern(30,9.5);
 }
}
module tool_upper() {
 linear_extrude(4) difference(){profile();square_pattern(36,3.4);square_pattern(52,3.4);circle(d=20);}
}
module tool_post() {difference(){cylinder(d=8,h=10);cylinder(d=3.4,h=11);}}
module factory_frame_datum() {
 // Transparent dimensional datum only: 48 x42, base2.5, outer flange11.5.
 difference(){union(){translate([-24,-21,0]) cube([48,42,2.5]);
 for(x=[-24,21.5]) translate([x,-21,0]) cube([2.5,42,11.5]);}
 translate([0,0,-1]) cylinder(d=20,h=14);
 translate([0,0,-1]) linear_extrude(14) square_pattern(36,3);
 }
}
module tool_assembly() {
 color("#bcccd4") tool_lower();
 for(x=[-26,26],y=[-26,26]) translate([x,y,8]) color("#7b919a") tool_post();
 translate([0,0,18]) color("#bcccd4") tool_upper();
 // Frame shown upside down: stock tapped bosses face our upper plate.
 translate([0,0,22]) color([.5,.65,.75,.35]) factory_frame_datum();
}
if(mode=="tool") tool_assembly();
if(mode=="tool-part") {
 if(tool_part=="LOWER") tool_lower();
 if(tool_part=="UPPER") tool_upper();
 if(tool_part=="POST") tool_post();
}
